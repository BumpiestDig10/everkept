import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/features/attachments/domain/pdf_protection.dart';

Uint8List _bytes(String text) => Uint8List.fromList(latin1.encode(text));

void main() {
  test('UT-ATT-14 a PDF with an /Encrypt entry counts as protected, one '
      'without it does not', () {
    // The reference form and the inline dictionary form.
    expect(
      isProtectedPdf(
        _bytes('%PDF-1.7 trailer << /Root 1 0 R /Encrypt 12 0 R >>'),
      ),
      isTrue,
    );
    expect(
      isProtectedPdf(
        _bytes('%PDF-1.7 trailer << /Encrypt << /Filter /Standard >> >>'),
      ),
      isTrue,
    );
    expect(
      isProtectedPdf(_bytes('%PDF-1.4 trailer << /Root 1 0 R >>')),
      isFalse,
    );
    // The word alone, with no entry after it, is not an encryption entry.
    expect(isProtectedPdf(_bytes('%PDF-1.4 /Encrypt')), isFalse);
    expect(isProtectedPdf(Uint8List(0)), isFalse);
  });
}
