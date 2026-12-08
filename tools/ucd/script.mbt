///|
/// Number of bits holding a Script ordinal in the packed high ranges.
const ScriptBits : Int32 = 8

///|
/// Enum constructor for a Script value: the value name without its
/// underscores, so that `Old_Italic` becomes `OldItalic`.
fn script_constructor(value : String) -> String {
  value.replace_all(old="_", new="")
}

///|
/// The Script value of every code point, and the values occurring in
/// `Scripts.txt` in dictionary order, which is the order of the `Script`
/// enum.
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
  (names, sorted)
}

///|
/// Emit Script data from `Scripts.txt` as a two-level BMP trie and
/// three-level trie for planes 1-3, with packed ranges for the remaining
/// planes.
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
/// Emit the `Script` enum and the `script` lookup of the root package,
/// which reads the ordinals `emit_script` stores.
///
/// The enum lists the values occurring in `Scripts.txt` in dictionary order.
pub fn emit_script_enum(content : String) -> String raise {
  let (_, sorted) = parse_scripts(content)
  let out = @emitter.Emitter::new()
  out.write_file_header("Script values and lookup", "Scripts.txt")
  out.write_enum(
    type_name="Script",
    doc=[
      "Unicode Script values", "See UAX #24: https://www.unicode.org/reports/tr24/",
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
      #|/// Script identifies the writing system a character belongs to, as assigned
      #|/// in `Scripts.txt` (UAX #24): `Common` for characters shared across scripts,
      #|/// `Inherited` for marks that inherit the script of their base character, and
      #|/// `Unknown` for unassigned, surrogate, and private-use code points. This is
      #|/// the single-valued `Script` property, not `Script_Extensions`.
      #|pub fn script(c : Char) -> Script {
      #|  ordinal_to_script(@script.lookup_script(c))
      #|}
      #|
    ),
  )
  out.finish()
}
