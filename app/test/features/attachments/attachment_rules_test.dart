import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/features/attachments/domain/attachment_error.dart';
import 'package:health_journal/features/attachments/domain/attachment_label.dart';
import 'package:health_journal/features/attachments/domain/attachment_rules.dart';
import 'package:health_journal/features/attachments/domain/pending_attachment.dart';

import 'attachment_test_support.dart';

void main() {
  group('AttachmentRules.detectType', () {
    test('finds JPEG, PNG, WebP and PDF from the first bytes', () {
      expect(
        AttachmentRules.detectType(jpegBytes(8, 8)),
        AttachmentFileType.jpeg,
      );
      expect(
        AttachmentRules.detectType(pngBytes(8, 8)),
        AttachmentFileType.png,
      );
      expect(
        AttachmentRules.detectType(webpBytes(8, 8)),
        AttachmentFileType.webp,
      );
      expect(AttachmentRules.detectType(fakePdf(100)), AttachmentFileType.pdf);
    });

    test('a PDF may start with a few bytes of junk, within 1024', () {
      final withJunk = Uint8List.fromList([
        ...List.filled(500, 0x20),
        ...'%PDF-1.7'.codeUnits,
      ]);
      expect(AttachmentRules.detectType(withJunk), AttachmentFileType.pdf);
      final tooLate = Uint8List.fromList([
        ...List.filled(1100, 0x20),
        ...'%PDF-1.7'.codeUnits,
      ]);
      expect(AttachmentRules.detectType(tooLate), isNull);
    });

    test('everything else is not accepted', () {
      expect(AttachmentRules.detectType(Uint8List(0)), isNull);
      expect(
        AttachmentRules.detectType(Uint8List.fromList([0xFF, 0xD8])),
        isNull,
      );
      expect(
        AttachmentRules.detectType(
          Uint8List.fromList('RIFF....WAVE'.codeUnits),
        ),
        isNull,
      );
    });

    test('the stored type of WebP is JPEG', () {
      expect(AttachmentFileType.webp.storedMimeType, 'image/jpeg');
      expect(AttachmentFileType.webp.storedExtension, 'jpg');
      expect(AttachmentFileType.pdf.isImage, isFalse);
    });
  });

  group('file names', () {
    test('folders and control characters are removed', () {
      expect(
        AttachmentRules.cleanFileName(r'C:\Users\x\report.pdf', fallback: 'f'),
        'report.pdf',
      );
      expect(
        AttachmentRules.cleanFileName('a/b/c.png', fallback: 'f'),
        'c.png',
      );
      expect(
        AttachmentRules.cleanFileName('bad\u0000na\nme.pdf', fallback: 'f'),
        'badname.pdf',
      );
      expect(
        AttachmentRules.cleanFileName('  ', fallback: 'fallback.pdf'),
        'fallback.pdf',
      );
      expect(
        AttachmentRules.cleanFileName('', fallback: 'fallback.pdf'),
        'fallback.pdf',
      );
    });

    test('a long name is cut to 120 characters and keeps its extension', () {
      final long = '${'a' * 200}.pdf';
      final cut = AttachmentRules.cleanFileName(long, fallback: 'f');
      expect(cut.runes.length, 120);
      expect(cut.endsWith('.pdf'), isTrue);
      final noExt = AttachmentRules.cleanFileName('b' * 300, fallback: 'f');
      expect(noExt.runes.length, 120);
    });

    test('Hindi names are kept and counted in characters', () {
      const hindi = 'रिपोर्ट.pdf';
      expect(AttachmentRules.cleanFileName(hindi, fallback: 'f'), hindi);
      final cut = AttachmentRules.cleanFileName(
        '${'र' * 150}.pdf',
        fallback: 'f',
      );
      expect(cut.runes.length, 120);
    });

    test('withExtension replaces or adds an extension', () {
      expect(AttachmentRules.withExtension('a.webp', 'jpg'), 'a.jpg');
      expect(
        AttachmentRules.withExtension('holiday photo', 'jpg'),
        'holiday photo.jpg',
      );
      expect(AttachmentRules.withExtension('a.b.webp', 'jpg'), 'a.b.jpg');
    });
  });

  test('the limits are those of PD-10', () {
    expect(AttachmentRules.maxFileBytes, 50 * 1024 * 1024);
    expect(AttachmentRules.maxPerRecord, 20);
    expect(AttachmentRules.maxCameraLongSide, 2560);
    expect(AttachmentRules.jpegQuality, 85);
    expect(AttachmentRules.thumbnailMaxSide, 320);
    expect(AttachmentRules.maxFileNameLength, 120);
  });

  group('AttachmentError', () {
    test('codes follow 04 §8', () {
      expect(
        const AttachmentError(AttachmentErrorKind.tooLarge).code,
        'E-ATT-401',
      );
      expect(
        const AttachmentError(AttachmentErrorKind.imageTooLarge).code,
        'E-ATT-401',
      );
      expect(
        const AttachmentError(AttachmentErrorKind.unsupportedType).code,
        'E-ATT-402',
      );
      expect(
        const AttachmentError(AttachmentErrorKind.readFailed).code,
        'E-ATT-403',
      );
      expect(
        const AttachmentError(AttachmentErrorKind.cameraUnavailable).code,
        isNull,
      );
    });
  });

  group('AttachmentLabel', () {
    test('keys match the database CHECK and round-trip', () {
      expect(AttachmentLabel.values.map((l) => l.key), [
        'report',
        'prescription',
        'medicine_strip',
        'photo',
        'other',
      ]);
      for (final label in AttachmentLabel.values) {
        expect(AttachmentLabel.fromKey(label.key), label);
      }
      expect(AttachmentLabel.fromKey('nonsense'), AttachmentLabel.other);
    });

    test('UT-ATT-12 each record type offers its labels in menu order', () {
      expect(AttachmentLabel.forOwner('doctor_visit'), [
        AttachmentLabel.report,
        AttachmentLabel.prescription,
        AttachmentLabel.other,
      ]);
      expect(AttachmentLabel.forOwner('medicine'), [
        AttachmentLabel.medicineStrip,
        AttachmentLabel.prescription,
        AttachmentLabel.other,
      ]);
      for (final owner in [
        'medicine_dose',
        'food_entry',
        'activity',
        'symptom',
      ]) {
        expect(AttachmentLabel.forOwner(owner), [AttachmentLabel.other]);
      }
    });
  });

  test('PendingAttachment.copyWith changes only label and name', () {
    final pending = PendingAttachment(
      id: 'id-1',
      label: AttachmentLabel.other,
      fileName: 'a.pdf',
      mimeType: 'application/pdf',
      bytes: fakePdf(40),
      sha256Hex: 'ab',
      pageCount: 3,
    );
    final changed = pending.copyWith(
      label: AttachmentLabel.report,
      fileName: 'b.pdf',
    );
    expect(changed.label, AttachmentLabel.report);
    expect(changed.fileName, 'b.pdf');
    expect(changed.id, 'id-1');
    expect(changed.bytes, same(pending.bytes));
    expect(changed.pageCount, 3);
    expect(changed.isPdf, isTrue);
    expect(changed.sizeBytes, 40);
  });
}
