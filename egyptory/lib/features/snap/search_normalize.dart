/// OWNER: Rana Ali. Folds a place name for search: lower case, no Latin
/// accents, no Arabic diacritics (tashkeel) or tatweel, and one form of
/// alef / yaa / taa marbuta, so "karnak", "Karnák", "معبد الكرنك" and
/// "مَعبد الكَرنك" all match.
String foldForSearch(String s) {
  final b = StringBuffer();
  for (final rune in s.toLowerCase().runes) {
    // Arabic tashkeel (U+064B..U+065F), superscript alef (U+0670), tatweel (U+0640).
    if ((rune >= 0x064B && rune <= 0x065F) || rune == 0x0670 || rune == 0x0640) continue;
    final ch = String.fromCharCode(rune);
    b.write(_fold[ch] ?? ch);
  }
  return b.toString();
}

/// True when every word of [query] appears in [text] (both folded).
bool searchMatches(String text, String query) {
  final t = foldForSearch(text);
  final words = foldForSearch(query).split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  return words.isNotEmpty && words.every(t.contains);
}

const Map<String, String> _fold = {
  // Arabic letter forms.
  'أ': 'ا', 'إ': 'ا', 'آ': 'ا', 'ٱ': 'ا',
  'ى': 'ي', 'ئ': 'ي',
  'ؤ': 'و',
  'ة': 'ه',
  // Latin accents.
  'á': 'a', 'à': 'a', 'â': 'a', 'ä': 'a', 'ã': 'a', 'å': 'a', 'ā': 'a',
  'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', 'ē': 'e',
  'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i', 'ī': 'i',
  'ó': 'o', 'ò': 'o', 'ô': 'o', 'ö': 'o', 'õ': 'o', 'ō': 'o',
  'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u', 'ū': 'u',
  'ç': 'c', 'ñ': 'n', 'ḥ': 'h', 'ṣ': 's', 'ṭ': 't', 'ḍ': 'd', 'ẓ': 'z',
  // Punctuation that varies in names ("el-Khalili", "Abu Haggag's").
  '-': ' ', '\'': '', '’': '', '`': '',
};
