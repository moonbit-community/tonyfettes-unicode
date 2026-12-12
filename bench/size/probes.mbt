///|
/// Directory names in the source tree and their published module names.
let modules : Map[String, String] = {
  "ucd": "unicode-data",
  "normalization": "unicode-normalization",
  "casefold": "unicode-casefold",
  "segmentation": "unicode-segmentation",
  "bidi": "unicode-bidi",
  "idna": "unicode-idna",
  "punycode": "punycode",
}

///|
priv enum Signature {
  Character
  Predicate
  Text
}

///|
priv struct Probe {
  group : String
  name : String
  signature : Signature
  body : String
}

///|
fn Probe::baseline(self : Probe) -> String {
  match self.signature {
    Character => "char"
    Predicate => "predicate"
    Text => "text"
  }
}

///|
fn probes() -> Array[Probe] {
  let cases : Array[Probe] = []
  fn add(group : String, name : String, signature : Signature, body : String) {
    cases.push({ group, name, signature, body, })
  }
  add("baseline", "char", Character, "x == '!'")
  add("baseline", "predicate", Predicate, "x.is_empty()")
  add("baseline", "text", Text, "x")
  add("ucd", "is_punctuation", Character, "@u.is_punctuation(x)")
  add(
    "ucd",
    "general_category",
    Character,
    "@u.general_category(x).group() is @u.GeneralCategoryGroup::P",
  )
  add("ucd", "script", Character, "@u.script(x) is @u.Script::Latin")
  add("ucd", "is_alphabetic", Character, "@u.is_alphabetic(x)")
  for name in ["uppercase", "lowercase"] {
    add("ucd", name, Text, "@u.\{name}(x)")
  }
  for name in ["nfc", "nfd", "nfkc", "nfkd"] {
    add("normalization", name, Text, "@u.\{name}(x)")
  }
  for name in ["case_fold", "canonical_case_fold", "nfkc_casefold"] {
    add("casefold", name, Text, "@u.\{name}(x)")
  }
  for name in ["graphemes", "words", "sentences", "line_breaks"] {
    add("segmentation", name, Text, "@u.\{name}(x).next().to_owned()")
  }
  add("bidi", "requires_bidi", Predicate, "@u.requires_bidi(x)")
  add("bidi", "process", Text, "@u.reorder_string(@u.process(x))")
  for name in ["encode", "decode"] {
    add("punycode", name, Text, "@u.\{name}(x) catch { _ => x }")
  }
  for name in ["to_ascii", "to_unicode"] {
    add("idna", name, Text, "@u.\{name}(x) catch { _ => x }")
  }
  cases
}

///|
/// Only consult the committed interface on the base side. A working tree's
/// interface can be stale. Build errors in available probes must propagate.
async fn prepare(
  root : String,
  cases : Array[Probe],
  base~ : Bool,
) -> Array[Probe] {
  let members = ["probes"]
  let imports : Array[String] = []
  let interfaces : Map[String, String] = Map([])
  for group, module_name in modules {
    if @fs.exists("\{root}/\{group}/moon.mod") {
      members.push(group)
      imports.push("\"moonbit-community/\{module_name}@0.0.0\"")
      if base {
        interfaces[group] = @fs.read_text("\{root}/\{group}/pkg.generated.mbti")
      }
    } else if !base {
      fail("Missing module \{group}")
    }
  }
  @fs.write_text(
    "\{root}/moon.work",
    "members = \{Json(members).stringify()}\n",
  )
  @fs.mkdir("\{root}/probes")
  let manifest =
    $|name = "local/size"
    $|version = "0.0.0"
    $|import { \{imports.join(", ")} }
    $|
  @fs.write_text("\{root}/probes/moon.mod", manifest)
  let available = []
  for probe in cases {
    let { group, name, signature, body, } = probe
    let mut pkg = "pkgtype(kind: \"foreign_library\")\n"
    if group != "baseline" {
      if base {
        guard interfaces.get(group) is Some(api) &&
          api.contains("pub fn \{name}(") else {
          println("Unavailable in base: \{group}/\{name}")
          continue
        }
      }
      pkg = "import { \"moonbit-community/\{modules[group]}\" @u }\n" + pkg
    }
    let ty = match signature {
      Character => "(x : Char) -> Bool"
      Predicate => "(x : String) -> Bool"
      Text => "(x : String) -> String"
    }
    let path = "\{root}/probes/\{name}"
    @fs.mkdir(path)
    @fs.write_text("\{path}/moon.pkg", pkg)
    let source =
      $|#export_name("probe")
      $|pub fn probe\{ty} { \{body} }
      $|
    @fs.write_text("\{path}/main.mbt", source)
    available.push(probe)
  }
  available
}
