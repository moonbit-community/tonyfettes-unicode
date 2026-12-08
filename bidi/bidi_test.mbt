///|
/// Unit tests for the Unicode Bidirectional Algorithm

///|
test "detect_direction: pure LTR text" {
  inspect(@bidi.detect_direction("Hello World"), content="LTR")
}

///|
test "detect_direction: pure RTL text (Hebrew)" {
  // Hebrew: Shalom
  inspect(
    @bidi.detect_direction("\u{05E9}\u{05DC}\u{05D5}\u{05DD}"),
    content="RTL",
  )
}

///|
test "detect_direction: pure RTL text (Arabic)" {
  // Arabic: Marhaba (Hello)
  inspect(
    @bidi.detect_direction("\u{0645}\u{0631}\u{062D}\u{0628}\u{0627}"),
    content="RTL",
  )
}

///|
test "detect_direction: mixed starts with LTR" {
  inspect(
    @bidi.detect_direction("Hello \u{05E9}\u{05DC}\u{05D5}\u{05DD}"),
    content="LTR",
  )
}

///|
test "detect_direction: mixed starts with RTL" {
  inspect(
    @bidi.detect_direction("\u{05E9}\u{05DC}\u{05D5}\u{05DD} Hello"),
    content="RTL",
  )
}

///|
test "detect_direction: empty string" {
  inspect(@bidi.detect_direction(""), content="LTR")
}

///|
test "detect_direction: numbers only" {
  // Numbers are weak types, should default to LTR
  inspect(@bidi.detect_direction("12345"), content="LTR")
}

///|
test "requires_bidi: pure LTR" {
  inspect(@bidi.requires_bidi("Hello World"), content="false")
}

///|
test "requires_bidi: contains RTL" {
  inspect(
    @bidi.requires_bidi("Hello \u{05E9}\u{05DC}\u{05D5}\u{05DD}"),
    content="true",
  )
}

///|
test "requires_bidi: contains Arabic" {
  inspect(@bidi.requires_bidi("\u{0627}\u{0644}\u{0639}"), content="true")
}

///|
test "process: pure LTR text" {
  let result = @bidi.process("abc")
  inspect(result.base_level, content="0")
  @debug.debug_inspect(result.levels, content="[0, 0, 0]")
}

///|
test "process: pure RTL text (Hebrew)" {
  // Hebrew letters: alef, bet, gimel
  let result = @bidi.process("\u{05D0}\u{05D1}\u{05D2}")
  inspect(result.base_level, content="1")
  // All RTL characters should be at level 1
  @debug.debug_inspect(result.levels, content="[1, 1, 1]")
}

///|
test "process: mixed LTR and RTL" {
  // "ABC" followed by Hebrew alef, bet, gimel
  let result = @bidi.process("ABC\u{05D0}\u{05D1}\u{05D2}")
  inspect(result.base_level, content="0")
  // LTR at level 0, RTL at level 1
  @debug.debug_inspect(result.levels, content="[0, 0, 0, 1, 1, 1]")
}

///|
test "reorder: pure LTR" {
  let result = @bidi.process("abc")
  let order = @bidi.reorder(result)
  // LTR text should remain in logical order
  @debug.debug_inspect(order, content="[0, 1, 2]")
}

///|
test "reorder: pure RTL" {
  // Hebrew letters
  let result = @bidi.process("\u{05D0}\u{05D1}\u{05D2}")
  let order = @bidi.reorder(result)
  // RTL text should be reversed
  @debug.debug_inspect(order, content="[2, 1, 0]")
}

///|
test "reorder: mixed text" {
  // "ab" followed by Hebrew alef, bet
  let result = @bidi.process("ab\u{05D0}\u{05D1}")
  let order = @bidi.reorder(result)
  // LTR stays, RTL reversed
  @debug.debug_inspect(order, content="[0, 1, 3, 2]")
}

///|
test "reorder_string: pure LTR" {
  let result = @bidi.process("abc")
  inspect(@bidi.reorder_string(result), content="abc")
}

///|
test "reorder_string: pure RTL" {
  // Hebrew alef, bet, gimel -> gimel, bet, alef visually
  let result = @bidi.process("\u{05D0}\u{05D1}\u{05D2}")
  inspect(@bidi.reorder_string(result), content="\u{05D2}\u{05D1}\u{05D0}")
}

///|
test "bidi_class: ASCII letters" {
  inspect(@bidi.bidi_class('A'), content="L")
  inspect(@bidi.bidi_class('z'), content="L")
}

///|
test "bidi_class: Hebrew letters" {
  inspect(@bidi.bidi_class('\u{05D0}'), content="R") // Alef
  inspect(@bidi.bidi_class('\u{05EA}'), content="R") // Tav
}

///|
test "bidi_class: Arabic letters" {
  inspect(@bidi.bidi_class('\u{0627}'), content="AL") // Alif
  inspect(@bidi.bidi_class('\u{0628}'), content="AL") // Ba
}

///|
test "bidi_class: unassigned code points use block defaults" {
  inspect(@bidi.bidi_class('\u{0590}'), content="R")
  inspect(@bidi.bidi_class('\u{070E}'), content="AL")
}

///|
test "bidi_class: supplementary planes" {
  inspect(@bidi.bidi_class('\u{10800}'), content="R")
  inspect(@bidi.bidi_class('\u{1E900}'), content="R")
  inspect(@bidi.bidi_class('\u{1F600}'), content="ON")
  inspect(@bidi.bidi_class('\u{20000}'), content="L")
  // The last code points looked up in the trie, then the packed ranges.
  inspect(@bidi.bidi_class('\u{3FFFD}'), content="L")
  inspect(@bidi.bidi_class('\u{3FFFF}'), content="BN")
  inspect(@bidi.bidi_class('\u{40000}'), content="L")
  inspect(@bidi.bidi_class('\u{E0001}'), content="BN")
  inspect(@bidi.bidi_class('\u{E0100}'), content="NSM")
  inspect(@bidi.bidi_class('\u{E01F0}'), content="BN")
  inspect(@bidi.bidi_class('\u{E1000}'), content="L")
  inspect(@bidi.bidi_class('\u{10FFFD}'), content="L")
  inspect(@bidi.bidi_class('\u{10FFFF}'), content="BN")
}

///|
test "bidi_class: European numbers" {
  inspect(@bidi.bidi_class('0'), content="EN")
  inspect(@bidi.bidi_class('9'), content="EN")
}

///|
test "bidi_class: Arabic-Indic digits" {
  inspect(@bidi.bidi_class('\u{0660}'), content="AN") // Arabic-Indic 0
  inspect(@bidi.bidi_class('\u{0669}'), content="AN") // Arabic-Indic 9
}

///|
test "bidi_class: common separators" {
  inspect(@bidi.bidi_class(','), content="CS")
  inspect(@bidi.bidi_class('.'), content="CS")
}

///|
test "bidi_class: whitespace" {
  inspect(@bidi.bidi_class(' '), content="WS")
}

///|
test "get_mirrored: parentheses at RTL level" {
  inspect(@bidi.get_mirrored('(', 1), content=")")
  inspect(@bidi.get_mirrored(')', 1), content="(")
}

///|
test "get_mirrored: parentheses at LTR level" {
  inspect(@bidi.get_mirrored('(', 0), content="(")
  inspect(@bidi.get_mirrored(')', 0), content=")")
}

///|
test "get_mirrored: angle brackets" {
  inspect(@bidi.get_mirrored('<', 1), content=">")
  inspect(@bidi.get_mirrored('>', 1), content="<")
}

///|
test "Direction::level" {
  inspect(@bidi.Direction::LTR.level(), content="0")
  inspect(@bidi.Direction::RTL.level(), content="1")
}

///|
test "direction_from_level: even levels" {
  inspect(@bidi.direction_from_level(0), content="LTR")
  inspect(@bidi.direction_from_level(2), content="LTR")
  inspect(@bidi.direction_from_level(4), content="LTR")
}

///|
test "direction_from_level: odd levels" {
  inspect(@bidi.direction_from_level(1), content="RTL")
  inspect(@bidi.direction_from_level(3), content="RTL")
  inspect(@bidi.direction_from_level(5), content="RTL")
}

///|
test "process: numbers in LTR context" {
  let result = @bidi.process("abc123def")
  // All should be at level 0 (EN promoted to L at LTR level)
  @debug.debug_inspect(result.levels, content="[0, 0, 0, 0, 0, 0, 0, 0, 0]")
}

///|
test "process: numbers in RTL context" {
  // Hebrew text with numbers
  let result = @bidi.process("\u{05D0}123\u{05D1}")
  inspect(result.base_level, content="1")
  // Hebrew at level 1, numbers at level 2 (EN in RTL context)
  @debug.debug_inspect(result.levels, content="[1, 2, 2, 2, 1]")
}

///|
test "process: force LTR" {
  // Hebrew text forced to LTR direction
  let result = @bidi.process(
    "\u{05D0}\u{05D1}\u{05D2}",
    direction=@bidi.Direction::LTR,
  )
  inspect(result.base_level, content="0")
}

///|
test "process: force RTL" {
  // English text forced to RTL direction
  let result = @bidi.process("ABC", direction=@bidi.Direction::RTL)
  inspect(result.base_level, content="1")
}

///|
/// Resolved classes of a paragraph, as text.
fn resolved(text : String, direction : @bidi.Direction) -> String {
  let classes = @bidi.process(text, direction~).resolved_classes
  classes.map(bc => Show::to_string(bc)).join(" ")
}

///|
test "weak types: European terminators around European numbers" {
  // W5: terminators before and after a number join it; W7 then makes the
  // whole run L after an L.
  inspect(resolved("a$$1$", LTR), content="L L L L L")
  // After an R the run stays EN.
  inspect(resolved("\u{05D0}$$1$", RTL), content="R EN EN EN EN")
  // W6: terminators that touch no number become ON, which N1 resolves.
  inspect(resolved("\u{05D0}$$\u{05D1}", RTL), content="R R R R")
}

///|
test "weak types: separators between numbers" {
  // W4: one separator between two numbers of the same kind joins them.
  inspect(resolved("\u{05D0}1,2+3", RTL), content="R EN EN EN EN EN")
  // Two separators in a row do not.
  inspect(resolved("\u{05D0}1,,2", RTL), content="R EN R R EN")
  // W2 and W4: after AL the digits are AN, and only a CS joins two ANs.
  inspect(resolved("\u{0627}1,2+3", RTL), content="R AN AN AN R AN")
}

///|
test "weak types: NSM takes the type before it" {
  inspect(resolved("\u{0627}\u{0300}1\u{0300}", RTL), content="R R AN AN")
  // After an isolate initiator it becomes ON, which N1 then resolves.
  inspect(resolved("a\u{2066}\u{0300}b\u{2069}", LTR), content="L L L L L")
}

///|
test "bracket pairs: strong types of nested pairs count for the outer pair" {
  // The only strong type inside the outer pair is inside the inner one.
  inspect(resolved("\u{05D0}([a])", RTL), content="R R R L R R")
  inspect(resolved("a([\u{05D0}])\u{05D1}", LTR), content="L L L R L L R")
  // An unmatched opening bracket inside a pair is ignored.
  inspect(resolved("\u{05D0}(a[)", RTL), content="R R L R R")
}

///|
test "bracket pairs: marks after a resolved bracket follow it" {
  inspect(
    resolved("\u{05D0}(a)\u{0300}\u{0300}b", RTL),
    content="R R L R R R L",
  )
  inspect(resolved("\u{05D0}(\u{0300}a)", RTL), content="R R R L R")
}

///|
test "explicit formatting: a lone PDF or PDI still takes the general path" {
  inspect(resolved("a\u{202C}\u{05D0}", LTR), content="L BN R")
  inspect(resolved("a\u{2069}\u{05D0}", LTR), content="L L R")
  @debug.debug_inspect(
    @bidi.process("a\u{202C}\u{05D0}", direction=LTR).levels,
    content="[0, 0, 1]",
  )
}

///|
test "requires_bidi: finds a character at every offset of a block" {
  for
    marker in [
      "\u{05D0}", "\u{0627}", "\u{202B}", "\u{2067}", "\u{10800}", "\u{1E900}",
    ] {
    for before in 0..<48 {
      for after in [0, 1, 7, 8, 9] {
        let prefix = "a".repeat(before)
        let suffix = "z".repeat(after)
        assert_true(@bidi.requires_bidi(prefix + marker + suffix))
        // Characters above the block limit that need no bidi processing.
        assert_false(@bidi.requires_bidi(prefix + "世😀" + suffix))
      }
    }
  }
}

///|
test "requires_bidi: no character below the Hebrew block needs it" {
  for cp in 0..<0x590 {
    let c = cp.unsafe_to_char()
    let class = @bidi.bidi_class(c)
    guard !class.is_strong_rtl() && !class.is_explicit() else {
      fail("code point \{cp} requires bidi processing")
    }
  }
  assert_true(@bidi.bidi_class('\u{0590}').is_strong_rtl())
}

///|
/// Reference reorder_string built directly from reorder() + get_mirrored().
fn reference_reorder_string(para : @bidi.BidiParagraph) -> String {
  let sb = StringBuilder()
  for i in @bidi.reorder(para) {
    sb.write_char(@bidi.get_mirrored(para.chars[i], para.levels[i]))
  }
  sb.to_string()
}

///|
test "reorder_string: matches reference across fast paths and edge cases" {
  let cases : Array[(String, @bidi.Direction?)] = [
    ("", None),
    ("\u{200B}\u{202A}\u{202C}", None),
    ("Hello world 123", None),
    ("abc 😀 𝒜𝒷 xyz", None),
    ("a\u{200B}b\u{200B}c", None),
    ("a \u{0660}\u{0661} b", None),
    ("a \u{05D0}\u{05D1} b \u{05D2}\u{05D3} c", None),
    ("a \u{05D0}\u{200B}\u{05D1} b", None),
    ("a (\u{05D0}) [\u{05D1}] {\u{05D2}} <\u{05D3}>", None),
    ("\u{05D0} (123) \u{05D1}", None),
    // BMP <-> supplementary mirroring (U+221D <-> U+1DB10)
    ("\u{05D0}\u{221D}\u{05D1}", None),
    ("\u{05D0}\u{1DB10}\u{05D1}", None),
    ("a \u{05D0}\u{221D}\u{05D1} b", Some(LTR)),
    ("a \u{05D0}\u{1DB10}\u{05D1} b", Some(LTR)),
    // Supplementary in isolated LTR/RTL runs
    ("a 😀 \u{10800}\u{10801} 𝒜𝒷 b", Some(LTR)),
    ("\u{10800}\u{10801} 😀 123 \u{10802}", None),
    // Explicit isolates & embeddings & overrides
    (
      "abc \u{2067}\u{05E9}\u{05DC}\u{05D5}\u{05DD} (x) 12\u{2069} def \u{202B}\u{05E2}\u{05D1}\u{05E8}\u{05D9}\u{05EA}\u{202C} ",
      None,
    ),
    ("\u{202E}abc(1)\u{202C}", Some(LTR)),
    ("\u{2068}\u{05D0} 123\u{2069} abc", None),
    // Leading isolate skipped by P2/P3
    ("\u{2066}\u{05D0}\u{2069}abc", None),
    ("\u{2069}\u{05D0}abc", None),
    // Separators (S/B) and trailing whitespace (L1)
    ("\u{05D0}  \t  \u{05D1}  ", Some(LTR)),
    ("\u{05D0}  \n  \u{05D1}  ", Some(RTL)),
    // Nested brackets
    ("a (b [c {d} \u{05D0}] 1) \u{05D1} ", None),
  ]
  for entry in cases {
    let (input, direction) = entry
    let para = @bidi.process(input, direction?)
    assert_eq(@bidi.reorder_string(para), reference_reorder_string(para))
  }
}

///|
test "reorder_string: U+221D mirrors to U+1DB10 and back" {
  let rtl1 = @bidi.process("\u{05D0}\u{221D}\u{05D1}")
  inspect(@bidi.reorder_string(rtl1), content="\u{05D1}\u{1DB10}\u{05D0}")
  let rtl2 = @bidi.process("\u{05D0}\u{1DB10}\u{05D1}")
  inspect(@bidi.reorder_string(rtl2), content="\u{05D1}\u{221D}\u{05D0}")
}

///|
test "process: P2/P3 skips isolates and handles lone PDI" {
  inspect(@bidi.process("\u{2066}\u{05D0}\u{2069}a").base_level, content="0")
  inspect(@bidi.process("\u{2066}a\u{2069}\u{05D0}").base_level, content="1")
  inspect(@bidi.process("\u{2069}\u{05D0}a").base_level, content="1")
  inspect(@bidi.process("123 !@#").base_level, content="0")
}
