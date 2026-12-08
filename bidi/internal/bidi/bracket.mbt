///|
/// Bidi_Paired_Bracket lookup for UAX #9 N0 rule
/// Generated from BidiBrackets.txt

///|
/// Bidi_Paired_Bracket_Type values
#derive(Debug, Eq)
pub(all) enum BracketType {
  Open // Opening paired bracket
  Close // Closing paired bracket
  None // Not a paired bracket
}

///|
#deprecated("Use `Debug::to_repr` instead", skip_current_package=true)
#doc(hidden)
pub extend BracketType with Debug::{to_repr}

///|
#deprecated("Use `==` instead", skip_current_package=true)
#doc(hidden)
pub extend BracketType with Eq::{equal}

///|
#deprecated("Use `!=` instead", skip_current_package=true)
#doc(hidden)
pub extend BracketType with Eq::{not_equal}

///|
#deprecated("Use `Show::to_string` instead", skip_current_package=true)
#doc(hidden)
pub extend BracketType with Show::{to_string}

///|
#deprecated("Use `Show::output` instead", skip_current_package=true)
#doc(hidden)
pub extend BracketType with Show::{output}

///|
pub impl Show for BracketType with fn output(self, logger) {
  logger.write_string(
    match self {
      Open => "Open"
      Close => "Close"
      None => "None"
    },
  )
}

///|
/// Convert a BracketType ordinal, below 3, to the enum value.
///
/// A constructor without arguments is its ordinal on every backend. A
/// `match` or a table would cost a jump table or a load on wasm, wasm-gc
/// and JS, slower there than the trie lookup itself.
fn bracket_type_from_ordinal(ordinal : Int32) -> BracketType = "%identity"

///|
/// Code points of paired brackets
let bracket_code_points : ReadOnlyArray[Int32] = [
  0x0028, 0x0029, 0x005B, 0x005D, 0x007B, 0x007D, 0x0F3A, 0x0F3B, 0x0F3C, 0x0F3D,
  0x169B, 0x169C, 0x2045, 0x2046, 0x207D, 0x207E, 0x208D, 0x208E, 0x2308, 0x2309,
  0x230A, 0x230B, 0x2329, 0x232A, 0x2768, 0x2769, 0x276A, 0x276B, 0x276C, 0x276D,
  0x276E, 0x276F, 0x2770, 0x2771, 0x2772, 0x2773, 0x2774, 0x2775, 0x27C5, 0x27C6,
  0x27E6, 0x27E7, 0x27E8, 0x27E9, 0x27EA, 0x27EB, 0x27EC, 0x27ED, 0x27EE, 0x27EF,
  0x2983, 0x2984, 0x2985, 0x2986, 0x2987, 0x2988, 0x2989, 0x298A, 0x298B, 0x298C,
  0x298D, 0x298E, 0x298F, 0x2990, 0x2991, 0x2992, 0x2993, 0x2994, 0x2995, 0x2996,
  0x2997, 0x2998, 0x29D8, 0x29D9, 0x29DA, 0x29DB, 0x29FC, 0x29FD, 0x2E22, 0x2E23,
  0x2E24, 0x2E25, 0x2E26, 0x2E27, 0x2E28, 0x2E29, 0x2E55, 0x2E56, 0x2E57, 0x2E58,
  0x2E59, 0x2E5A, 0x2E5B, 0x2E5C, 0x2E62, 0x2E63, 0x3008, 0x3009, 0x300A, 0x300B,
  0x300C, 0x300D, 0x300E, 0x300F, 0x3010, 0x3011, 0x3014, 0x3015, 0x3016, 0x3017,
  0x3018, 0x3019, 0x301A, 0x301B, 0xFE59, 0xFE5A, 0xFE5B, 0xFE5C, 0xFE5D, 0xFE5E,
  0xFF08, 0xFF09, 0xFF3B, 0xFF3D, 0xFF5B, 0xFF5D, 0xFF5F, 0xFF60, 0xFF62, 0xFF63,
]

///|
/// Paired bracket for each code point
let paired_brackets : ReadOnlyArray[Int32] = [
  0x0029, 0x0028, 0x005D, 0x005B, 0x007D, 0x007B, 0x0F3B, 0x0F3A, 0x0F3D, 0x0F3C,
  0x169C, 0x169B, 0x2046, 0x2045, 0x207E, 0x207D, 0x208E, 0x208D, 0x2309, 0x2308,
  0x230B, 0x230A, 0x232A, 0x2329, 0x2769, 0x2768, 0x276B, 0x276A, 0x276D, 0x276C,
  0x276F, 0x276E, 0x2771, 0x2770, 0x2773, 0x2772, 0x2775, 0x2774, 0x27C6, 0x27C5,
  0x27E7, 0x27E6, 0x27E9, 0x27E8, 0x27EB, 0x27EA, 0x27ED, 0x27EC, 0x27EF, 0x27EE,
  0x2984, 0x2983, 0x2986, 0x2985, 0x2988, 0x2987, 0x298A, 0x2989, 0x298C, 0x298B,
  0x2990, 0x298F, 0x298E, 0x298D, 0x2992, 0x2991, 0x2994, 0x2993, 0x2996, 0x2995,
  0x2998, 0x2997, 0x29D9, 0x29D8, 0x29DB, 0x29DA, 0x29FD, 0x29FC, 0x2E23, 0x2E22,
  0x2E25, 0x2E24, 0x2E27, 0x2E26, 0x2E29, 0x2E28, 0x2E56, 0x2E55, 0x2E58, 0x2E57,
  0x2E5A, 0x2E59, 0x2E5C, 0x2E5B, 0x2E63, 0x2E62, 0x3009, 0x3008, 0x300B, 0x300A,
  0x300D, 0x300C, 0x300F, 0x300E, 0x3011, 0x3010, 0x3015, 0x3014, 0x3017, 0x3016,
  0x3019, 0x3018, 0x301B, 0x301A, 0xFE5A, 0xFE59, 0xFE5C, 0xFE5B, 0xFE5E, 0xFE5D,
  0xFF09, 0xFF08, 0xFF3D, 0xFF3B, 0xFF5D, 0xFF5B, 0xFF60, 0xFF5F, 0xFF63, 0xFF62,
]

///|
/// `BracketType` ordinal of each code point
let bracket_types : ReadOnlyArray[Int32] = [
  0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0,
  1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1,
  0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0,
  1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1,
  0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1,
]

///|
pub fn bracket_type(c : Char) -> BracketType {
  let idx = find_bracket_index(c.to_int())
  if idx < 0 {
    None
  } else {
    bracket_type_from_ordinal(bracket_types[idx])
  }
}

///|
pub fn paired_bracket(c : Char) -> Char? {
  let idx = find_bracket_index(c.to_int())
  if idx < 0 {
    Option::None
  } else {
    Some(paired_brackets[idx].unsafe_to_char())
  }
}

///|
pub fn is_open_bracket(c : Char) -> Bool {
  bracket_type(c) == Open
}

///|
pub fn is_close_bracket(c : Char) -> Bool {
  bracket_type(c) == Close
}

///|
pub fn is_bracket_pair(open : Char, close : Char) -> Bool {
  if paired_bracket(open) is Some(pair) {
    pair == close && bracket_type(open) == Open
  } else {
    false
  }
}

///|
/// Index of `key` in the sorted array `bracket_code_points`, or -1 if it is absent.
fn find_bracket_index(key : Int32) -> Int32 {
  let mut left = 0
  let mut right = bracket_code_points.length() - 1
  while left <= right {
    let mid = (left + right) / 2
    let value = bracket_code_points[mid]
    if key < value {
      right = mid - 1
    } else if key > value {
      left = mid + 1
    } else {
      return mid
    }
  }
  -1
}
