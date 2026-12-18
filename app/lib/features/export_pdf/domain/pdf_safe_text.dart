/// The PDF-safe characters of `02_FEATURES.md` §13.1 (D-39), as inclusive
/// code-point ranges: the bundled Noto Sans draws them with no shaping.
const List<(int, int)> _safeRanges = [
  (0x09, 0x0A),
  (0x20, 0x7E),
  (0xA0, 0xFF),
  (0x2010, 0x2015),
  (0x2018, 0x2019),
  (0x201C, 0x201D),
  (0x2022, 0x2022),
  (0x2026, 0x2026),
  (0x2192, 0x2192),
  (0x20B9, 0x20B9),
];

/// Whether every code point of [s] is in the PDF-safe list. A text unit that
/// is not safe is drawn as an image as a whole. An empty string is safe.
bool isPdfSafe(String s) => s.runes.every(_isSafeCodePoint);

bool _isSafeCodePoint(int codePoint) =>
    _safeRanges.any((range) => codePoint >= range.$1 && codePoint <= range.$2);
