/// Search-only folding for the current English/Arabic catalogue.
///
/// Never apply this to the stored/displayed Quran text. Future language bundles
/// need locale-specific normalization and test corpora before publication.
String normalizeSearchText(String input) {
  final output = StringBuffer();
  for (final rune in input.toLowerCase().runes) {
    if (_isArabicMark(rune) || _isBidiControl(rune) || rune == 0x0640) continue;
    // Common Arabic orthographic forms users often omit in search queries.
    final folded = switch (rune) {
      0x0622 || 0x0623 || 0x0625 || 0x0671 => 0x0627, // alef variants
      0x0649 || 0x06CC => 0x064A, // alef maksura / Persian or Urdu yeh
      0x06A9 => 0x0643, // keheh
      0x2018 || 0x2019 || 0x02BC => 0x0027,
      _ => rune,
    };
    output.writeCharCode(folded);
  }
  return output.toString().trim().replaceAll(RegExp(r'\s+'), ' ');
}

bool _isArabicMark(int rune) =>
    (rune >= 0x0610 && rune <= 0x061A) ||
    (rune >= 0x064B && rune <= 0x065F) ||
    rune == 0x0670 ||
    (rune >= 0x06D6 && rune <= 0x06ED);

bool _isBidiControl(int rune) =>
    rune == 0x061C ||
    (rune >= 0x200E && rune <= 0x200F) ||
    (rune >= 0x202A && rune <= 0x202E) ||
    (rune >= 0x2066 && rune <= 0x2069);
