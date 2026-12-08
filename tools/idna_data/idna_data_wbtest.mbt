///|
test "parse and emit IDNA mapping data" {
  let source = emit_mapping(
    (
      #|0041; mapped; 0061
      #|0053; mapped; 0073
      #|0061..007A; valid;
      #|00DF; deviation; 0073 0073
      #|017F; mapped; 0073
      #|200C..200D; deviation;
      #|
    ),
  )
  for
    expected in [
      "let idna_bmp_index : Bytes", "let idna_bmp_leaf : ReadOnlyArray[Int]", "let idna_supp_top : Bytes",
      // Unlisted code points are disallowed, including everything above the trie.
       "let idna_high_ranges : ReadOnlyArray[Int] = [\n  0x200004,\n]",
      // The empty mapping, "a", "s" shared by U+0053 and U+017F, and "ss".
       "let idna_mapping_offsets : ReadOnlyArray[Int] = [\n  0,\n  0,\n  1,\n  2,\n  4,\n]",
      "let idna_mapping_data : ReadOnlyArray[Int] = [\n  0x0061,\n  0x0073,\n  0x0073,\n  0x0073,\n]",
      "#deprecated(\"Use `==` instead\", skip_current_package=true)\n#doc(hidden)\npub extend IdnaStatus with Eq::{equal}",
      "#deprecated(\"Use `!=` instead\", skip_current_package=true)\n#doc(hidden)\npub extend IdnaStatus with Eq::{not_equal}",
      "#deprecated(\"Use `Show::to_string` instead\", skip_current_package=true)\n#doc(hidden)\npub extend IdnaStatus with Show::{to_string}",
      "#deprecated(\"Use `Show::output` instead\", skip_current_package=true)\n#doc(hidden)\npub extend IdnaStatus with Show::{output}",
      "pub fn lookup_idna_entry(c : Char) -> IdnaEntry", "pub fn IdnaEntry::status(self : IdnaEntry) -> IdnaStatus",
      "pub fn IdnaEntry::write_mapping(self : IdnaEntry, output : StringBuilder) -> Unit",
    ] {
    guard source.contains(expected) else {
      fail("Generated source is missing: \{expected}")
    }
  }
}

///|
test "IDNA ranges above the trie are packed and merged" {
  let source = emit_mapping(
    (
      #|3FFFE..4FFFD; disallowed
      #|4FFFE..4FFFF; disallowed
      #|E0100..E01EF; ignored
      #|E01F0..E0FFF; disallowed
      #|F0000..F0001; valid
      #|
    ),
  )
  // Disallowed from U+40000, ignored from U+E0100, disallowed from U+E01F0
  // through the unlisted gap, valid from U+F0000, disallowed from U+F0002.
  let expected = "let idna_high_ranges : ReadOnlyArray[Int] = [\n  0x200004,\n  0x700801,\n  0x700F84,\n  0x780000,\n  0x780014,\n]"
  guard source.contains(expected) else {
    fail("Unexpected high ranges in generated source")
  }
}

///|
test "IDNA mappings above the trie are rejected" {
  try emit_mapping("40000; mapped; 0061\n") catch {
    Failure::Failure(message) =>
      assert_true(
        message.contains("IDNA value at 0x40000 does not fit in 3 bits"),
      )
    error => raise error
  } noraise {
    _ => fail("expected a mapping above the trie to be rejected")
  }
}
