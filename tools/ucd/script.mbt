///|
/// Number of bits holding a Script ordinal in the value trie.
///
/// Scripts.txt has fewer than 2^8 scripts today, so one byte per code point
/// suffices; raise this when Unicode adds enough scripts to need two.
const ScriptBits : Int32 = 8

///|
/// Enum constructor for a Script value: the value name without its
/// underscores, so that `Old_Italic` becomes `OldItalic`.
fn script_constructor(value : String) -> String {
  value.replace_all(old="_", new="")
}

///|
/// The Script value of every code point, and the values occurring in
/// `Scripts.txt` together with its default `Unknown`, in dictionary order,
/// which is the order of the `Script` enum.
fn parse_scripts(content : String) -> (FixedArray[String], Array[String]) raise {
  let names = @parsing.parse_enumerated_property(content, default="Unknown")
  let distinct : Map[String, Unit] = Map([])
  for name in names {
    distinct[name] = ()
  }
  let sorted = distinct.keys().collect()
  sorted.sort_by(dictionary_order)
  guard sorted.length() <= 1 << ScriptBits else {
    fail("Script values do not fit in \{ScriptBits} bits")
  }
  let constructors : Map[String, Unit] = Map([])
  for name in sorted {
    let identifier = script_constructor(name)
    guard constructors.get(identifier) is None else {
      fail("Script values share the constructor \{identifier}")
    }
    constructors[identifier] = ()
  }
  (names, sorted)
}

///|
/// Emit Script data from `Scripts.txt` as a three-level trie for planes 0-3,
/// with packed ranges for the remaining planes.
pub fn emit_script(content : String) -> String raise {
  let (names, sorted) = parse_scripts(content)
  let ordinals : Map[String, Int32] = Map([])
  for ordinal, name in sorted {
    ordinals[name] = ordinal
  }
  let values = FixedArray::makei(names.length(), cp => ordinals[names[cp]])
  let out = @emitter.Emitter::new()
  out.write_file_header("Script lookup data", "Scripts.txt")
  write_enumerated_trie(
    out,
    property="Script",
    prefix="script",
    enum_name="Script",
    value_count=sorted.length(),
    value_bits=ScriptBits,
    values,
  )
  out.finish()
}

///|
/// Emit the `Script` enum and the `script` lookup of the root package, which
/// reads the ordinals `emit_script` stores.
///
/// The enum lists the values occurring in `Scripts.txt` plus `Unknown` in
/// dictionary order.
pub fn emit_script_enum(content : String) -> String raise {
  let (_, sorted) = parse_scripts(content)
  let out = @emitter.Emitter::new()
  out.write_file_header("Script values and lookup", "Scripts.txt")
  out.write_enum(
    type_name="Script",
    doc=[
      "Unicode Script values", "See UAX #24: https://www.unicode.org/reports/tr24/#Script",
    ],
    converter="ordinal_to_script",
    values=sorted.map(name => @emitter.EnumValue::{
      name: script_constructor(name),
      comment: name,
    }),
  )
  out.write(
    (
      #|///|
      #|/// Get the Script for a character.
      #|///
      #|/// Script is the writing system a character belongs to. Characters
      #|/// shared by many scripts, such as ASCII digits, punctuation, and
      #|/// symbols, are Common; combining marks that take the script of the
      #|/// character before them are Inherited; unassigned code points are
      #|/// Unknown.
      #|///
      #|/// This is the Script property, not Script_Extensions: U+30FC
      #|/// KATAKANA-HIRAGANA PROLONGED SOUND MARK is Common here, although its
      #|/// Script_Extensions cover Hiragana and Katakana.
      #|pub fn script(c : Char) -> Script {
      #|  ordinal_to_script(@script.lookup_script(c))
      #|}
      #|
    ),
  )
  out.finish()
}
