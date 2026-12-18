import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/features/export_pdf/domain/export_size_estimate.dart';
import 'package:health_journal/features/export_pdf/domain/report_plan.dart';

const _mb = 1024 * 1024;

ReportAttachmentSlot _slot(String id, int size, {bool pdf = false}) =>
    ReportAttachmentSlot(
      attachmentId: id,
      fileName: id,
      mimeType: pdf ? 'application/pdf' : 'image/jpeg',
      sizeBytes: size,
      dataMissing: false,
      caption: const TextUnit(
        id: 'c',
        text: 'c',
        style: ReportTextStyle.muted,
        widthPt: 100,
      ),
    );

void main() {
  test('UT-PDF-15 an image counts its stored size; a PDF 1 MB per page, or '
      'its stored size when the page count is unknown', () {
    final slots = [
      _slot('image', 3 * _mb),
      _slot('pdf', 40 * _mb, pdf: true),
      _slot('unknown', 7 * _mb, pdf: true),
      _slot('nulled', 5 * _mb, pdf: true),
    ];

    expect(
      estimateAttachmentBytes(slots, {
        // An image's page count is never used.
        'image': 9,
        'pdf': 2,
        'nulled': null,
        // Not in the report: it does not count.
        'elsewhere': 500,
      }),
      (3 + 2 + 7 + 5) * _mb,
    );
    expect(estimateAttachmentBytes(const [], {'elsewhere': 500}), 0);
  });

  test('UT-PDF-15 exactly 100 MB gives no warning; above it the size is '
      'rounded up to a whole MB', () {
    expect(largeExportWarningMegabytes(0), isNull);
    expect(largeExportWarningMegabytes(100 * _mb), isNull);
    expect(largeExportWarningMegabytes(100 * _mb + 1), 101);
    expect(largeExportWarningMegabytes(101 * _mb), 101);
    expect(largeExportWarningMegabytes(250 * _mb + 5), 251);
  });
}
