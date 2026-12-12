///|
let targets : Array[String] = ["wasm-gc", "wasm", "js"]

///|
async fn run(
  program : String,
  args : Array[String],
  cwd~ : String = ".",
) -> @process.ProcessResult {
  let result = @process.run(program, args, cwd~, stdout=Collect, stderr=Collect)
  guard result.exit_code == 0 else {
    fail(
      "\{program} \{args.join(" ")} failed (\{result.exit_code})\n\{result.stderr_text()}\n\{result.stdout_text()}",
    )
  }
  result
}

///|
async fn output(program : String, args : Array[String]) -> String {
  run(program, args).stdout_text().trim().to_owned()
}

///|
#derive(ToJson)
priv struct Size {
  raw : Int32
  gzip : Int32
  above_baseline : Int32
}

///|
type Measurements = Map[String, Map[String, Size]]

///|
async fn measure(cases : Array[Probe], revision : String?) -> Measurements {
  let root = @fs.tmpdir(prefix="unicode-size")
  defer @fs.remove(root, recursive=true)
  match revision {
    Some(sha) => {
      let archive = "\{root}/source.tar"
      let dirs = output(
        "git",
        ["ls-tree", "-d", "--name-only", sha, "--", ..modules.keys().collect()],
      )
      guard !dirs.is_empty() else { fail("No Unicode modules found in \{sha}") }
      ignore(
        run(
          "git",
          [
            "archive",
            "--format=tar",
            "-o",
            archive,
            sha,
            "--",
            ..dirs.split("\n").map(d => d.to_owned()).collect(),
          ],
        ),
      )
      ignore(run("tar", ["-xf", archive, "-C", root]))
    }
    None => ignore(run("cp", ["-R", ..modules.keys().collect(), root]))
  }
  let active = prepare(root, cases, base=revision is Some(_))
  let packages = active.map(p => "probes/\{p.name}")
  let results : Measurements = Map([])
  for target in targets {
    println("Building \{target} (\{active.length()} probes)")
    ignore(
      run(
        "moon",
        ["build", "--release", "--target", target, ..packages],
        cwd=root,
      ),
    )
    let dir = "_build/\{target}/release/build/local/size"
    let extension = if target == "js" { "js" } else { "wasm" }
    let sizes : Map[String, Size] = Map([])
    for probe in active {
      let name = probe.name
      let file = "\{dir}/\{name}/\{name}.\{extension}"
      let raw = @fs.file_size("\{root}/\{file}").to_int()
      let gzip = run("gzip", ["-9", "-n", "-c", file], cwd=root)
        .stdout_binary()
        .length()
      let above_baseline = if probe.group == "baseline" {
        0
      } else {
        raw - sizes[probe.baseline()].raw
      }
      sizes[name] = { raw, gzip, above_baseline, }
    }
    results[target] = sizes
  }
  results
}

///|
async fn main {
  let groups = modules.keys().collect()
  let matches = @argparse.Command(
    "size",
    about="Measure linked Unicode API sizes in bytes",
    options=[
      @argparse.OptionArg(
        "base",
        long="base",
        about="Compare the working tree with this Git revision",
      ),
      @argparse.OptionArg(
        "group",
        long="group",
        about="Limit to one module: \{groups.join(", ")}",
      ),
    ],
  ).parse()
  guard @fs.exists("moon.work") && @fs.exists("bench/size/moon.pkg") else {
    fail("Run this from the repository root")
  }
  let cases = probes()
  if matches.values.get("group") is Some([group, ..]) {
    guard groups.contains(group) else {
      fail("Unknown group \{group}, choose from \{groups.join(", ")}")
    }
    cases.retain(p => p.group == "baseline" || p.group == group)
  }
  let base = match matches.values.get("base") {
    Some([rev, ..]) =>
      Some(
        output("git", [
          "rev-parse",
          "--verify",
          "--end-of-options",
          "\{rev}^{commit}",
        ]),
      )
    _ => None
  }
  let head = output("git", ["rev-parse", "HEAD"])
  let dirty = !output("git", ["status", "--porcelain"]).is_empty()
  let toolchain = output("moon", ["version", "--all"])
  // BSD gzip writes its version to stderr, GNU gzip to stdout.
  let version = run("gzip", ["--version"])
  let gzip = (version.stdout_text() + version.stderr_text()).trim().to_owned()
  println("Working tree \{head}")
  let current = measure(cases, None)
  let previous = match base {
    Some(sha) => {
      println("Base \{sha}")
      Some(measure(cases, Some(sha)))
    }
    None => None
  }
  report(
    cases,
    {
      head,
      dirty,
      base,
      toolchain,
      gzip,
      profile: "release",
      probe_version: 1,
    },
    current,
    previous,
  )
}
