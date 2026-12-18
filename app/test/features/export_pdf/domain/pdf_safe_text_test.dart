import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/features/export_pdf/domain/pdf_safe_text.dart';

void main() {
  test('UT-PDF-08 Latin text is safe; other scripts, emoji and combining '
      'accents are not', () {
    expect(isPdfSafe('Paracetamol 650 mg, after food — ₹30 … °C'), isTrue);
    expect(isPdfSafe('सिर दर्द और बुखार'), isFalse);
    expect(isPdfSafe('Dolo 650 सुबह'), isFalse);
    expect(isPdfSafe('தலைவலி'), isFalse);
    expect(isPdfSafe('درد'), isFalse);
    expect(isPdfSafe('🙂'), isFalse);
    // "e" followed by U+0301 (combining acute accent).
    expect(isPdfSafe('é'), isFalse);
  });

  test('UT-PDF-09 code points are checked, not UTF-16 units', () {
    const emoji = '\u{1F642}';
    expect(emoji.length, 2, reason: 'a surrogate pair');
    expect(isPdfSafe('Fine $emoji today'), isFalse);
    expect(isPdfSafe(''), isTrue);
  });

  test('UT-PDF-10 every boundary of the safe list', () {
    bool safe(int codePoint) => isPdfSafe(String.fromCharCode(codePoint));
    const safeCodePoints = [
      0x09, 0x0A, 0x20, 0x7E, 0xA0, 0xFF, 0x2010, 0x2015, 0x2018, 0x2019, //
      0x201C, 0x201D, 0x2022, 0x2026, 0x2192, 0x20B9,
    ];
    const unsafeCodePoints = [
      0x08, 0x0B, 0x0D, 0x1F, 0x7F, 0x9F, 0x100, 0x200F, 0x2016, 0x2017, //
      0x201A, 0x201B, 0x201E, 0x2021, 0x2023, 0x2025, 0x2027, 0x2191, //
      0x2193, 0x20B8, 0x20BA,
    ];
    for (final codePoint in safeCodePoints) {
      expect(
        safe(codePoint),
        isTrue,
        reason: 'U+${codePoint.toRadixString(16)}',
      );
    }
    for (final codePoint in unsafeCodePoints) {
      expect(
        safe(codePoint),
        isFalse,
        reason: 'U+${codePoint.toRadixString(16)}',
      );
    }
  });
}
