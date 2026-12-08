///|
/// Script values and lookup
/// Generated from Scripts.txt

///|
/// Unicode Script values
/// See UAX #24: https://www.unicode.org/reports/tr24/
#derive(Debug, Eq)
pub(all) enum Script {
  Adlam // Adlam
  Ahom // Ahom
  AnatolianHieroglyphs // Anatolian_Hieroglyphs
  Arabic // Arabic
  Armenian // Armenian
  Avestan // Avestan
  Balinese // Balinese
  Bamum // Bamum
  BassaVah // Bassa_Vah
  Batak // Batak
  Bengali // Bengali
  BeriaErfe // Beria_Erfe
  Bhaiksuki // Bhaiksuki
  Bopomofo // Bopomofo
  Brahmi // Brahmi
  Braille // Braille
  Buginese // Buginese
  Buhid // Buhid
  CanadianAboriginal // Canadian_Aboriginal
  Carian // Carian
  CaucasianAlbanian // Caucasian_Albanian
  Chakma // Chakma
  Cham // Cham
  Cherokee // Cherokee
  Chorasmian // Chorasmian
  Common // Common
  Coptic // Coptic
  Cuneiform // Cuneiform
  Cypriot // Cypriot
  CyproMinoan // Cypro_Minoan
  Cyrillic // Cyrillic
  Deseret // Deseret
  Devanagari // Devanagari
  DivesAkuru // Dives_Akuru
  Dogra // Dogra
  Duployan // Duployan
  EgyptianHieroglyphs // Egyptian_Hieroglyphs
  Elbasan // Elbasan
  Elymaic // Elymaic
  Ethiopic // Ethiopic
  Garay // Garay
  Georgian // Georgian
  Glagolitic // Glagolitic
  Gothic // Gothic
  Grantha // Grantha
  Greek // Greek
  Gujarati // Gujarati
  GunjalaGondi // Gunjala_Gondi
  Gurmukhi // Gurmukhi
  GurungKhema // Gurung_Khema
  Han // Han
  Hangul // Hangul
  HanifiRohingya // Hanifi_Rohingya
  Hanunoo // Hanunoo
  Hatran // Hatran
  Hebrew // Hebrew
  Hiragana // Hiragana
  ImperialAramaic // Imperial_Aramaic
  Inherited // Inherited
  InscriptionalPahlavi // Inscriptional_Pahlavi
  InscriptionalParthian // Inscriptional_Parthian
  Javanese // Javanese
  Jurchen // Jurchen
  Kaithi // Kaithi
  Kannada // Kannada
  Katakana // Katakana
  Kawi // Kawi
  KayahLi // Kayah_Li
  Kharoshthi // Kharoshthi
  KhitanSmallScript // Khitan_Small_Script
  Khmer // Khmer
  Khojki // Khojki
  Khudawadi // Khudawadi
  KiratRai // Kirat_Rai
  Lao // Lao
  Latin // Latin
  Lepcha // Lepcha
  Limbu // Limbu
  LinearA // Linear_A
  LinearB // Linear_B
  Lisu // Lisu
  Lycian // Lycian
  Lydian // Lydian
  Mahajani // Mahajani
  Makasar // Makasar
  Malayalam // Malayalam
  Mandaic // Mandaic
  Manichaean // Manichaean
  Marchen // Marchen
  MasaramGondi // Masaram_Gondi
  Medefaidrin // Medefaidrin
  MeeteiMayek // Meetei_Mayek
  MendeKikakui // Mende_Kikakui
  MeroiticCursive // Meroitic_Cursive
  MeroiticHieroglyphs // Meroitic_Hieroglyphs
  Miao // Miao
  Modi // Modi
  Mongolian // Mongolian
  Mro // Mro
  Multani // Multani
  Myanmar // Myanmar
  Nabataean // Nabataean
  NagMundari // Nag_Mundari
  Nandinagari // Nandinagari
  NewTaiLue // New_Tai_Lue
  Newa // Newa
  Nko // Nko
  Nushu // Nushu
  NyiakengPuachueHmong // Nyiakeng_Puachue_Hmong
  Ogham // Ogham
  OlChiki // Ol_Chiki
  OlOnal // Ol_Onal
  OldHungarian // Old_Hungarian
  OldItalic // Old_Italic
  OldNorthArabian // Old_North_Arabian
  OldPermic // Old_Permic
  OldPersian // Old_Persian
  OldSogdian // Old_Sogdian
  OldSouthArabian // Old_South_Arabian
  OldTurkic // Old_Turkic
  OldUyghur // Old_Uyghur
  Oriya // Oriya
  Osage // Osage
  Osmanya // Osmanya
  PahawhHmong // Pahawh_Hmong
  Palmyrene // Palmyrene
  PauCinHau // Pau_Cin_Hau
  PhagsPa // Phags_Pa
  Phoenician // Phoenician
  ProtoCuneiform // Proto_Cuneiform
  PsalterPahlavi // Psalter_Pahlavi
  Rejang // Rejang
  Runic // Runic
  Samaritan // Samaritan
  Saurashtra // Saurashtra
  Seal // Seal
  Sharada // Sharada
  Shavian // Shavian
  Siddham // Siddham
  Sidetic // Sidetic
  SignWriting // SignWriting
  Sinhala // Sinhala
  Sogdian // Sogdian
  SoraSompeng // Sora_Sompeng
  Soyombo // Soyombo
  Sundanese // Sundanese
  Sunuwar // Sunuwar
  SylotiNagri // Syloti_Nagri
  Syriac // Syriac
  Tagalog // Tagalog
  Tagbanwa // Tagbanwa
  TaiLe // Tai_Le
  TaiTham // Tai_Tham
  TaiViet // Tai_Viet
  TaiYo // Tai_Yo
  Takri // Takri
  Tamil // Tamil
  Tangsa // Tangsa
  Tangut // Tangut
  Telugu // Telugu
  Thaana // Thaana
  Thai // Thai
  Tibetan // Tibetan
  Tifinagh // Tifinagh
  Tirhuta // Tirhuta
  Todhri // Todhri
  TolongSiki // Tolong_Siki
  Toto // Toto
  TuluTigalari // Tulu_Tigalari
  Ugaritic // Ugaritic
  Unknown // Unknown
  Vai // Vai
  Vithkuqi // Vithkuqi
  Wancho // Wancho
  WarangCiti // Warang_Citi
  Yezidi // Yezidi
  Yi // Yi
  ZanabazarSquare // Zanabazar_Square
}

///|
#deprecated("Use `Debug::to_repr` instead", skip_current_package=true)
#doc(hidden)
pub extend Script with Debug::{to_repr}

///|
#deprecated("Use `==` instead", skip_current_package=true)
#doc(hidden)
pub extend Script with Eq::{equal}

///|
#deprecated("Use `!=` instead", skip_current_package=true)
#doc(hidden)
pub extend Script with Eq::{not_equal}

///|
#deprecated("Use `Show::to_string` instead", skip_current_package=true)
#doc(hidden)
pub extend Script with Show::{to_string}

///|
#deprecated("Use `Show::output` instead", skip_current_package=true)
#doc(hidden)
pub extend Script with Show::{output}

///|
pub impl Show for Script with fn output(self, logger) {
  logger.write_string(
    match self {
      Adlam => "Adlam"
      Ahom => "Ahom"
      AnatolianHieroglyphs => "AnatolianHieroglyphs"
      Arabic => "Arabic"
      Armenian => "Armenian"
      Avestan => "Avestan"
      Balinese => "Balinese"
      Bamum => "Bamum"
      BassaVah => "BassaVah"
      Batak => "Batak"
      Bengali => "Bengali"
      BeriaErfe => "BeriaErfe"
      Bhaiksuki => "Bhaiksuki"
      Bopomofo => "Bopomofo"
      Brahmi => "Brahmi"
      Braille => "Braille"
      Buginese => "Buginese"
      Buhid => "Buhid"
      CanadianAboriginal => "CanadianAboriginal"
      Carian => "Carian"
      CaucasianAlbanian => "CaucasianAlbanian"
      Chakma => "Chakma"
      Cham => "Cham"
      Cherokee => "Cherokee"
      Chorasmian => "Chorasmian"
      Common => "Common"
      Coptic => "Coptic"
      Cuneiform => "Cuneiform"
      Cypriot => "Cypriot"
      CyproMinoan => "CyproMinoan"
      Cyrillic => "Cyrillic"
      Deseret => "Deseret"
      Devanagari => "Devanagari"
      DivesAkuru => "DivesAkuru"
      Dogra => "Dogra"
      Duployan => "Duployan"
      EgyptianHieroglyphs => "EgyptianHieroglyphs"
      Elbasan => "Elbasan"
      Elymaic => "Elymaic"
      Ethiopic => "Ethiopic"
      Garay => "Garay"
      Georgian => "Georgian"
      Glagolitic => "Glagolitic"
      Gothic => "Gothic"
      Grantha => "Grantha"
      Greek => "Greek"
      Gujarati => "Gujarati"
      GunjalaGondi => "GunjalaGondi"
      Gurmukhi => "Gurmukhi"
      GurungKhema => "GurungKhema"
      Han => "Han"
      Hangul => "Hangul"
      HanifiRohingya => "HanifiRohingya"
      Hanunoo => "Hanunoo"
      Hatran => "Hatran"
      Hebrew => "Hebrew"
      Hiragana => "Hiragana"
      ImperialAramaic => "ImperialAramaic"
      Inherited => "Inherited"
      InscriptionalPahlavi => "InscriptionalPahlavi"
      InscriptionalParthian => "InscriptionalParthian"
      Javanese => "Javanese"
      Jurchen => "Jurchen"
      Kaithi => "Kaithi"
      Kannada => "Kannada"
      Katakana => "Katakana"
      Kawi => "Kawi"
      KayahLi => "KayahLi"
      Kharoshthi => "Kharoshthi"
      KhitanSmallScript => "KhitanSmallScript"
      Khmer => "Khmer"
      Khojki => "Khojki"
      Khudawadi => "Khudawadi"
      KiratRai => "KiratRai"
      Lao => "Lao"
      Latin => "Latin"
      Lepcha => "Lepcha"
      Limbu => "Limbu"
      LinearA => "LinearA"
      LinearB => "LinearB"
      Lisu => "Lisu"
      Lycian => "Lycian"
      Lydian => "Lydian"
      Mahajani => "Mahajani"
      Makasar => "Makasar"
      Malayalam => "Malayalam"
      Mandaic => "Mandaic"
      Manichaean => "Manichaean"
      Marchen => "Marchen"
      MasaramGondi => "MasaramGondi"
      Medefaidrin => "Medefaidrin"
      MeeteiMayek => "MeeteiMayek"
      MendeKikakui => "MendeKikakui"
      MeroiticCursive => "MeroiticCursive"
      MeroiticHieroglyphs => "MeroiticHieroglyphs"
      Miao => "Miao"
      Modi => "Modi"
      Mongolian => "Mongolian"
      Mro => "Mro"
      Multani => "Multani"
      Myanmar => "Myanmar"
      Nabataean => "Nabataean"
      NagMundari => "NagMundari"
      Nandinagari => "Nandinagari"
      NewTaiLue => "NewTaiLue"
      Newa => "Newa"
      Nko => "Nko"
      Nushu => "Nushu"
      NyiakengPuachueHmong => "NyiakengPuachueHmong"
      Ogham => "Ogham"
      OlChiki => "OlChiki"
      OlOnal => "OlOnal"
      OldHungarian => "OldHungarian"
      OldItalic => "OldItalic"
      OldNorthArabian => "OldNorthArabian"
      OldPermic => "OldPermic"
      OldPersian => "OldPersian"
      OldSogdian => "OldSogdian"
      OldSouthArabian => "OldSouthArabian"
      OldTurkic => "OldTurkic"
      OldUyghur => "OldUyghur"
      Oriya => "Oriya"
      Osage => "Osage"
      Osmanya => "Osmanya"
      PahawhHmong => "PahawhHmong"
      Palmyrene => "Palmyrene"
      PauCinHau => "PauCinHau"
      PhagsPa => "PhagsPa"
      Phoenician => "Phoenician"
      ProtoCuneiform => "ProtoCuneiform"
      PsalterPahlavi => "PsalterPahlavi"
      Rejang => "Rejang"
      Runic => "Runic"
      Samaritan => "Samaritan"
      Saurashtra => "Saurashtra"
      Seal => "Seal"
      Sharada => "Sharada"
      Shavian => "Shavian"
      Siddham => "Siddham"
      Sidetic => "Sidetic"
      SignWriting => "SignWriting"
      Sinhala => "Sinhala"
      Sogdian => "Sogdian"
      SoraSompeng => "SoraSompeng"
      Soyombo => "Soyombo"
      Sundanese => "Sundanese"
      Sunuwar => "Sunuwar"
      SylotiNagri => "SylotiNagri"
      Syriac => "Syriac"
      Tagalog => "Tagalog"
      Tagbanwa => "Tagbanwa"
      TaiLe => "TaiLe"
      TaiTham => "TaiTham"
      TaiViet => "TaiViet"
      TaiYo => "TaiYo"
      Takri => "Takri"
      Tamil => "Tamil"
      Tangsa => "Tangsa"
      Tangut => "Tangut"
      Telugu => "Telugu"
      Thaana => "Thaana"
      Thai => "Thai"
      Tibetan => "Tibetan"
      Tifinagh => "Tifinagh"
      Tirhuta => "Tirhuta"
      Todhri => "Todhri"
      TolongSiki => "TolongSiki"
      Toto => "Toto"
      TuluTigalari => "TuluTigalari"
      Ugaritic => "Ugaritic"
      Unknown => "Unknown"
      Vai => "Vai"
      Vithkuqi => "Vithkuqi"
      Wancho => "Wancho"
      WarangCiti => "WarangCiti"
      Yezidi => "Yezidi"
      Yi => "Yi"
      ZanabazarSquare => "ZanabazarSquare"
    },
  )
}

///|
/// Convert a Script ordinal, below 178, to the enum value.
///
/// A constructor without arguments is its ordinal on every backend. A
/// `match` or a table would cost a jump table or a load on wasm, wasm-gc
/// and JS, slower there than the trie lookup itself.
fn ordinal_to_script(ordinal : Int32) -> Script = "%identity"

///|
/// Get the Script for a character.
///
/// Script identifies the writing system a character belongs to, as assigned
/// in `Scripts.txt` (UAX #24): `Common` for characters shared across scripts,
/// `Inherited` for marks that inherit the script of their base character, and
/// `Unknown` for unassigned, surrogate, and private-use code points. This is
/// the single-valued `Script` property, not `Script_Extensions`.
pub fn script(c : Char) -> Script {
  ordinal_to_script(@script.lookup_script(c))
}
