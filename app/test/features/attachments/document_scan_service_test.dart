import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/features/attachments/data/document_scan_service.dart';
import 'package:health_journal/features/attachments/domain/attachment_label.dart';
import 'package:health_journal/features/attachments/domain/pending_attachment.dart';
import 'package:health_journal/features/attachments/domain/scan_page.dart';

import 'attachment_test_support.dart';

ScanPage _page(int width, int height, {int turns = 0}) => ScanPage(
  photo: PendingAttachment(
    id: 'p$width-$height',
    label: AttachmentLabel.other,
    fileName: 'x.jpg',
    mimeType: 'image/jpeg',
    bytes: jpegBytes(width, height),
    sha256Hex: '',
  ),
  quarterTurns: turns,
);

void main() {
  final clock = FakeClock(DateTime(2026, 11, 18, 9, 7));
  final service = DocumentScanService(clock: clock, runner: inlineRunner);

  test('UT-ATT-07 three images make a PDF of 3 A4 pages in the chosen '
      'order and rotation', () async {
    final pending = await service.buildPdf([
      _page(600, 400),
      _page(300, 500, turns: 1),
      _page(200, 200),
    ]);
    expect(pending.mimeType, 'application/pdf');
    expect(pending.pageCount, 3);
    expect(pdfPageCount(pending.bytes), 3);
    expect(pending.bytes.sublist(0, 5), '%PDF-'.codeUnits);
    // Every page is A4 (595.28 × 841.89 pt).
    final text = String.fromCharCodes(pending.bytes);
    expect(
      RegExp(r'/MediaBox\[0 0 595\.27\d+ 841\.88\d+\]').allMatches(text),
      hasLength(3),
    );
    // Order as given; the second photo was turned once, so it is 500 × 300.
    expect(scanPdfPageImages(pending.bytes), [
      (600, 400),
      (500, 300),
      (200, 200),
    ]);
  });

  test(
    'UT-ATT-07 a different order and rotations come out in that order',
    () async {
      final pending = await service.buildPdf([
        _page(200, 200),
        _page(600, 400, turns: 2),
        _page(300, 500, turns: 3),
        _page(300, 500, turns: 4),
      ]);
      expect(pdfPageCount(pending.bytes), 4);
      expect(scanPdfPageImages(pending.bytes), [
        (200, 200),
        (600, 400), // a half turn keeps the size
        (500, 300), // three quarter turns swap it
        (300, 500), // four quarter turns are no turn
      ]);
    },
  );

  test('the attachment gets a date name, the label and a SHA-256', () async {
    final pending = await service.buildPdf([
      _page(100, 100),
    ], label: AttachmentLabel.report);
    expect(pending.fileName, 'Scan_20261118_0907.pdf');
    expect(pending.label, AttachmentLabel.report);
    expect(pending.sha256Hex, hasLength(64));
    expect(pending.thumbnailJpeg, isNull);
    expect(pending.id, hasLength(36));
  });

  test('1 to 20 pages only', () async {
    expect(() => service.buildPdf([]), throwsArgumentError);
    expect(
      () => service.buildPdf([for (var i = 0; i < 21; i++) _page(50, 50)]),
      throwsArgumentError,
    );
    final twenty = await service.buildPdf([
      for (var i = 0; i < 20; i++) _page(50, 50),
    ]);
    expect(twenty.pageCount, 20);
  });

  test('the default runner works across a real isolate', () async {
    final real = DocumentScanService(clock: clock);
    final pending = await real.buildPdf([_page(120, 80, turns: 1)]);
    expect(scanPdfPageImages(pending.bytes), [(80, 120)]);
  });
}
