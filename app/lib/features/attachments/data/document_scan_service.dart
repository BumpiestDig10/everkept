import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:uuid/uuid.dart';

import '../../../core/time/clock.dart';
import '../domain/attachment_error.dart';
import '../domain/attachment_label.dart';
import '../domain/attachment_rules.dart';
import '../domain/pending_attachment.dart';
import '../domain/scan_page.dart';
import 'attachment_service.dart';
import 'scan_pdf_builder.dart';

/// Turns the pages of a scanned document into one PDF attachment (F-11).
class DocumentScanService {
  /// Creates the service. [runner] defaults to `Isolate.run` (C-10).
  DocumentScanService({
    required this._clock,
    Uuid? uuid,
    AttachmentTaskRunner? runner,
  }) : _uuid = uuid ?? const Uuid(),
       _runner = runner ?? _runInIsolate;

  final Clock _clock;
  final Uuid _uuid;
  final AttachmentTaskRunner _runner;

  /// Builds the PDF of [pages] (1 to 20, in the order given, each with its
  /// rotation) as a [PendingAttachment] with the label [label]. Nothing is
  /// written to the database.
  Future<PendingAttachment> buildPdf(
    List<ScanPage> pages, {
    AttachmentLabel label = AttachmentLabel.other,
  }) async {
    if (pages.isEmpty || pages.length > AttachmentRules.maxScanPages) {
      throw ArgumentError.value(pages.length, 'pages', 'must be 1 to 20');
    }
    final input = [
      for (final page in pages)
        ScanPdfPage(jpeg: page.photo.bytes, quarterTurns: page.quarterTurns),
    ];
    final Uint8List bytes;
    try {
      bytes = await _build(input, _runner);
    } on Object {
      throw const AttachmentError(AttachmentErrorKind.readFailed);
    }
    final hash = await Sha256().hash(bytes);
    return PendingAttachment(
      id: _uuid.v4(),
      label: label,
      fileName: _fileName(),
      mimeType: 'application/pdf',
      bytes: bytes,
      sha256Hex: [
        for (final b in hash.bytes) b.toRadixString(16).padLeft(2, '0'),
      ].join(),
      pageCount: pages.length,
    );
  }

  String _fileName() {
    final now = _clock.now();
    String two(int n) => n.toString().padLeft(2, '0');
    return 'Scan_${now.year}${two(now.month)}${two(now.day)}_'
        '${two(now.hour)}${two(now.minute)}.pdf';
  }
}

Future<R> _runInIsolate<R>(FutureOr<R> Function() task) => Isolate.run(task);

// A top-level function so the closure sent to the isolate holds only the
// pages, never the service.
Future<Uint8List> _build(
  List<ScanPdfPage> pages,
  AttachmentTaskRunner runner,
) => runner(() => buildScanPdf(pages));
