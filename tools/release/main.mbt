///|
async fn find_project_root() -> String {
  if @fs.exists("moon.work") && @fs.exists("tools/moon.mod") {
    "."
  } else if @fs.exists("../moon.work") && @fs.exists("moon.mod") {
    ".."
  } else {
    raise ReleaseError(
      "Run the release tool from the repository root or tools directory",
    )
  }
}

///|
async fn[X] wait_with_heartbeat(
  description : StringView,
  action : async () -> X,
) -> X {
  let mut result : X? = None
  @async.with_task_group(group => {
    group.spawn_bg(no_wait=true, () => {
      for ;; {
        @async.sleep(10000)
        println("    Still waiting for \{description}...")
      }
    })
    result = Some(action())
  })
  guard result is Some(value) else {
    // Unreachable: a raising action propagates out of the task group.
    raise ReleaseError("The heartbeat action returned no result")
  }
  value
}

///|
async fn run_checked(
  root : StringView,
  program : StringView,
  arguments : ArrayView[String],
  description : StringView,
) -> Unit {
  println("==> \{description}")
  let result = @process.run(
    program,
    arguments,
    cwd=root,
    stdout=Inherit,
    stderr=Inherit,
  )
  guard result.exit_code == 0 else {
    raise ReleaseError(
      "\{description} failed with exit status \{result.exit_code}",
    )
  }
  println("    Completed successfully")
}

///|
async fn run_publish_dry_run(
  root : StringView,
  release_module : ReleaseModule,
  version : String,
) -> Unit {
  let package_name = "moonbit-community/\{release_module.name}"
  let description = "Dry-running \{package_name}@\{version}"
  println("==> \{description}")
  // `moon publish` validates the archive in a fresh directory, so it must be
  // allowed to install registry dependencies there.
  println("    $ moon -C \{release_module.directory} publish --dry-run")
  let output = wait_with_heartbeat(description, () => {
    @process.run(
      "moon",
      ["-C", release_module.directory, "publish", "--dry-run"],
      cwd=root,
      stdout=Collect,
      stderr=DuplicateStdout,
    )
  })
  let status = output.exit_code
  // `moon` reports failures on stderr; `DuplicateStdout` merges it into the
  // collected stdout, so one buffer holds both streams in their order.
  let output_text = @utf8.decode_lossy(output.stdout_binary())
  println(output_text.trim_end())
  guard publish_dry_run_succeeded(status, output_text, package_name, version) else {
    raise ReleaseError("\{description} failed with exit status \{status}")
  }
  println("    Dry-run accepted with exit status \{status}")
}

///|
async fn ensure_clean_worktree(root : StringView) -> Unit {
  println("==> Checking that the Git worktree is clean")
  let output = @process.run(
    "git",
    ["status", "--porcelain=v1"],
    cwd=root,
    // Only the porcelain lines are inspected; git's own diagnostics belong on
    // the terminal, as they were before the migration.
    stderr=Inherit,
    stdout=Collect,
  )
  let status = output.exit_code
  guard status == 0 else {
    raise ReleaseError("git status failed with exit status \{status}")
  }
  let changes = @utf8.decode_lossy(output.stdout_binary()).trim()
  guard changes == "" else {
    raise ReleaseError(
      "The Git worktree must be clean before this operation:\n\{changes}",
    )
  }
  println("    Git worktree is clean")
}

///|
async fn update_published_versions(root : StringView, version : String) -> Unit {
  let updates : Array[(String, String)] = []
  let mut previous_version : String? = None
  for release_module in published_modules {
    let path = release_module.manifest_path()
    let source = @fs.read_text("\{root}/\{path}")
    let current_version = manifest_version(source, path)
    if previous_version is Some(expected) {
      guard current_version == expected else {
        raise ReleaseError(
          "Published module versions are inconsistent: \{path} has \{current_version}, expected \{expected}",
        )
      }
    } else {
      previous_version = Some(current_version)
    }
    updates.push((path, replace_manifest_version(source, path, version)))
  }
  guard previous_version is Some(current_version) else {
    raise ReleaseError("No published modules are configured")
  }
  guard current_version != version else {
    raise ReleaseError("Published modules are already at version \{version}")
  }
  for update in updates {
    @fs.write_text("\{root}/\{update.0}", update.1, permission=0o644)
  }
}

///|
async fn verify_published_versions(root : StringView) -> String {
  let versions : Array[(String, String)] = []
  for release_module in published_modules {
    let path = release_module.manifest_path()
    let source = @fs.read_text("\{root}/\{path}")
    let actual_version = manifest_version(source, path)
    versions.push((path, actual_version))
  }
  let version = release_version_from_manifests(versions)
  println("==> Verifying published module versions")
  for manifest in versions {
    let (path, actual_version) = manifest
    println("    \{path}: \{actual_version}")
  }
  version
}

///|
async fn prepare_release(root : StringView, version : String) -> Unit {
  validate_release_version(version)
  ensure_clean_worktree(root)
  update_published_versions(root, version)
  run_checked(
    root,
    "moon",
    ["work", "sync"],
    "Synchronizing workspace versions",
  )
  run_checked(root, "moon", ["fmt"], "Formatting the workspace")
  run_checked(root, "moon", ["info"], "Refreshing generated interfaces")
  run_checked(
    root,
    "moon",
    ["check", "tools/release", "--target", "native"],
    "Checking the native release tool",
  )
  run_checked(
    root,
    "moon",
    ["test", "tools/release", "--target", "native"],
    "Testing the native release tool",
  )
  run_checked(root, "moon", ["check"], "Checking the workspace")
  run_checked(root, "moon", ["test"], "Testing the workspace")
  for release_module in published_modules {
    run_checked(
      root,
      "moon",
      ["-C", release_module.directory, "package", "--list", "--frozen"],
      "Listing moonbit-community/\{release_module.name}@\{version}",
    )
  }
  println("==> Preparation completed without publishing or dry-running")
  println(
    "Release \{version} is prepared. Review and commit the manifest changes,",
  )
  println("push the branch, then publish it with the publish-package workflow")
  println("or run the following command from this checkout:")
  println("moon run --target native tools/release -- publish --execute")
}

///|
async fn publish_release(root : StringView) -> Unit {
  println(
    "No registry changes will be made until every preflight check passes.",
  )
  ensure_clean_worktree(root)
  let version = verify_published_versions(root)
  println("Publishing release \{version}")
  run_checked(root, "moon", ["whoami"], "Checking mooncakes.io login")
  // Check the modules that can be validated before anything is published
  // first, so a rejected archive cannot leave a partial release behind.
  println("==> Dry-running the modules that do not depend on this release")
  for release_module in preflight_modules() {
    run_publish_dry_run(root, release_module, version)
  }
  println("==> All preflight checks passed; starting module publication")
  for index, release_module in published_modules {
    println(
      "==> [\{index + 1}/\{published_modules.length()}] Releasing moonbit-community/\{release_module.name}@\{version}",
    )
    if release_module.requires_published_dependencies {
      run_checked(
        root,
        "moon",
        ["-C", release_module.directory, "update"],
        "Refreshing the registry for moonbit-community/\{release_module.name}@\{version}",
      )
      run_publish_dry_run(root, release_module, version)
    }
    println(
      "==> Publishing moonbit-community/\{release_module.name}@\{version}",
    )
    println("    $ moon -C \{release_module.directory} publish")
    // `@process` keeps its default graceful cancellation handler (SIGTERM,
    // five seconds): an interrupted publish must be able to stop on its own
    // mid-request.
    let result = @process.run(
      "moon",
      ["-C", release_module.directory, "publish"],
      cwd=root,
    )
    let status = result.exit_code
    guard status == 0 else {
      raise ReleaseError(
        "Publishing moonbit-community/\{release_module.name}@\{version} failed with exit status \{status}. The modules published before it stay at \{version}: resolve the problem and release the whole set again at a new version.",
      )
    }
    println("    Published moonbit-community/\{release_module.name}@\{version}")
  }
  println("Published all modules for version \{version}")
}

///|
async fn run_cli() -> Unit {
  let command = @argparse.Command(
    "unicode-release",
    about="Prepare and publish the Unicode workspace modules",
    subcommand_required=true,
    subcommands=[
      Command(
        "prepare",
        about="Bump versions and validate the workspace without publishing or dry-running",
        options=[
          OptionArg(
            "version",
            long="version",
            about="Release version in MAJOR.MINOR.PATCH form",
            required=true,
          ),
        ],
      ),
      Command("publish", about="Publish all modules in dependency order", flags=[
        FlagArg(
          "execute",
          long="execute",
          about="Confirm the irreversible publication step",
          required=true,
        ),
      ]),
    ],
  )
  let matches = command.parse()
  let root = find_project_root()
  match matches.subcommand {
    Some(("prepare", child)) => {
      guard child.values.get("version") is Some([version]) else {
        raise ReleaseError("Missing required --version option")
      }
      prepare_release(root, version)
    }
    Some(("publish", child)) => {
      guard child.flags.get("execute").unwrap_or(false) else {
        raise ReleaseError("Publication requires the explicit --execute flag")
      }
      publish_release(root)
    }
    Some((name, _)) => raise ReleaseError("Unknown release command \{name}")
    None => raise ReleaseError("A release command is required")
  }
}

///|
async fn main {
  run_cli() catch {
    ReleaseError(message) => fail(message)
    error => raise error
  }
}
