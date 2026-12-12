///|
fn delta(value : Int32) -> String {
  if value > 0 {
    "+\{value}"
  } else {
    value.to_string()
  }
}

///|
priv struct About {
  head : String
  dirty : Bool
  base : String?
  toolchain : String
  gzip : String
  profile : String
  probe_version : Int32
}

///|
async fn report(
  cases : Array[Probe],
  about : About,
  current : Measurements,
  previous : Measurements?,
) -> Unit {
  let rows : Map[String, Json] = Map([])
  let md = StringBuilder()
  md.write_string("# Linked size in bytes\n")
  let state = if about.dirty { " (working tree modified)" } else { "" }
  md.write_string("\nHead `\{about.head}`\{state}\n")
  if about.base is Some(sha) {
    md.write_string("\nBase `\{sha}`\n")
  }
  for target in targets {
    md.write_string("\n## \{target}\n\n")
    if previous is Some(_) {
      md.write_string(
        "| API | Base | Head | Δ | Base gzip | Head gzip | Δ gzip | Head − baseline |\n|---|---:|---:|---:|---:|---:|---:|---:|\n",
      )
    } else {
      md.write_string(
        "| API | Raw | gzip | Raw − baseline |\n|---|---:|---:|---:|\n",
      )
    }
    let entries : Map[String, Json] = Map([])
    for probe in cases {
      let key = "\{probe.group}/\{probe.name}"
      let head = current[target][probe.name]
      let base = match previous {
        Some(results) => results[target].get(probe.name)
        None => None
      }
      entries[key] = {
        "head": Json(head),
        "base": base.map(value => Json(value)).unwrap_or(Json::null()),
        "baseline": Json("baseline/\{probe.baseline()}"),
      }
      md.write_string("| \{key} | ")
      match base {
        Some(old) =>
          md.write_string(
            "\{old.raw} | \{head.raw} | \{delta(head.raw - old.raw)} | \{old.gzip} | \{head.gzip} | \{delta(head.gzip - old.gzip)} | ",
          )
        None if previous is Some(_) =>
          md.write_string(
            "N/A | \{head.raw} | N/A | N/A | \{head.gzip} | N/A | ",
          )
        None => md.write_string("\{head.raw} | \{head.gzip} | ")
      }
      md.write_string("\{head.above_baseline} |\n")
    }
    rows[target] = Json(entries)
  }
  let data : Json = {
    "schema": 1,
    "about": {
      "head": Json(about.head),
      "dirty": Json(about.dirty),
      "base": about.base.map(sha => Json(sha)).unwrap_or(Json::null()),
      "toolchain": Json(about.toolchain),
      "gzip": Json(about.gzip),
      "profile": Json(about.profile),
      "probe_version": Json(about.probe_version),
    },
    "cases": Json(rows),
  }
  let path = if previous is Some(_) {
    "_build/size/compare"
  } else {
    "_build/size/report"
  }
  @fs.mkdir("_build/size", recursive=true, allow_existing=true)
  @fs.write_text("\{path}.json", data.stringify(indent=2) + "\n")
  @fs.write_text("\{path}.md", md.to_string())
  println(md.to_string())
  println("Saved \{path}.md and \{path}.json")
}
