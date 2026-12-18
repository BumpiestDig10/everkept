import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui' as ui;

import '../../../core/logging/log.dart';
import 'export_failure.dart';
import 'export_rasterizer.dart';
import 'pdf_page_jpeg.dart';
import '../../attachments/domain/pdf_protection.dart';
import '../../attachments/domain/stored_attachment.dart';
import '../domain/attached_page_limit.dart';
import '../domain/report_appendix.dart';
import '../domain/report_plan.dart';
import '../domain/report_texts.dart';

/// Reads the attachments of a plan's slots and turns them into appendix pages:
/// an image as it is stored, a PDF's pages as JPEG pictures at 150 dpi
/// (Q-64). Pages are asked from the renderer [pagesPerRequest] at a time, so
/// rendered pages never pile up (EC-EXP-01). It runs on the UI isolate,
/// because `dart:ui` and the PDF renderer need it.
///
/// No more than [maxAttachedPdfPages] pages of attached PDFs are made. They
/// are counted before any is made: a stored page count is used where there is
/// one; the other PDFs are rendered tiny once, as the attachment viewer does,
/// because the renderer has no way to only count.
class AttachmentAppendixLoader {
  /// Creates a loader; [load] reads one stored attachment.
  const AttachmentAppendixLoader({
    required this._load,
    this._rasterizer = const PrintingExportRasterizer(),
  });

  /// The resolution of attached PDF pages (`09_PHASES.md` P7-T6).
  static const double dpi = 150;

  /// The resolution of the pass that only counts pages.
  static const double countDpi = 4;

  /// How many pages are asked from the renderer at once.
  static const int pagesPerRequest = 4;

  final Future<StoredAttachment?> Function(String id) _load;
  final ExportRasterizer _rasterizer;

  /// The appendix pages of every slot of [plan]. An attachment that can't be
  /// included gets its caption-only page; running out of memory is passed on.
  /// [pageCounts] holds the stored page counts by attachment id. Throws
  /// [TooManyAttachedPages], having made no page, when the attached PDFs have
  /// more than [maxAttachedPdfPages] pages.
  Future<ReportAppendix> load(
    ReportPlan plan,
    ReportTexts texts, [
    Map<String, int?> pageCounts = const {},
  ]) async {
    final counts = await _countPages(plan, pageCounts);
    return {
      for (final slot in plan.slots)
        slot.attachmentId: appendixPagesFor(
          slot,
          await _read(slot, counts[slot.attachmentId]),
          texts,
        ),
    };
  }

  /// The page count of every attached PDF that can be read.
  Future<Map<String, int>> _countPages(
    ReportPlan plan,
    Map<String, int?> stored,
  ) async {
    final pdfs = [
      for (final slot in plan.slots)
        if (slot.isPdf && !slot.dataMissing) slot.attachmentId,
    ];
    final counts = <String, int>{for (final id in pdfs) id: ?stored[id]};
    var total = counts.values.fold(0, (sum, count) => sum + count);
    for (final id in pdfs) {
      if (total > maxAttachedPdfPages) break;
      if (counts.containsKey(id)) continue;
      final count = await _count(id);
      if (count == null) continue;
      counts[id] = count;
      total += count;
    }
    if (total > maxAttachedPdfPages) throw const TooManyAttachedPages();
    return counts;
  }

  /// The pages of one PDF, or `null` when it can't be read; it then gets its
  /// caption-only page.
  Future<int?> _count(String id) async {
    try {
      final bytes = (await _load(id))?.bytes;
      if (bytes == null || bytes.isEmpty) return null;
      return await _rasterizer.raster(bytes, dpi: countDpi).length;
    } on OutOfMemoryError {
      rethrow;
    } catch (error) {
      Log.e('pdf', 'attachment pages not counted', error);
      return null;
    }
  }

  /// The [count] pages of [pdf] as JPEG files, a few at a time.
  Future<List<Uint8List>> _pdfPages(Uint8List pdf, int count) async {
    final images = <Uint8List>[];
    for (var first = 0; first < count; first += pagesPerRequest) {
      final end = first + pagesPerRequest < count
          ? first + pagesPerRequest
          : count;
      await for (final page in _rasterizer.raster(
        pdf,
        pages: [for (var i = first; i < end; i++) i],
        dpi: dpi,
      )) {
        images.add(await pdfPageJpeg(page));
      }
      if (images.length != end) throw StateError('a page is missing');
    }
    return images;
  }

  Future<AttachmentContent> _read(
    ReportAttachmentSlot slot,
    int? pageCount,
  ) async {
    const unreadable = AttachmentNotIncluded(AttachmentProblem.unreadable);
    if (slot.dataMissing) return unreadable;
    Uint8List? bytes;
    try {
      bytes = (await _load(slot.attachmentId))?.bytes;
      if (bytes == null || bytes.isEmpty) return unreadable;
      if (!slot.isPdf) {
        await _checkDecodes(bytes);
        return AttachmentImages([bytes]);
      }
      if (pageCount != null && pageCount > 0) {
        return AttachmentImages(await _pdfPages(bytes, pageCount));
      }
    } on OutOfMemoryError {
      rethrow;
    } on RemoteError catch (error) {
      // From the JPEG isolate.
      if (isIsolateOutOfMemory(error)) rethrow;
      Log.e('pdf', 'attachment not included', error);
    } catch (error) {
      Log.e('pdf', 'attachment not included', error);
    }
    return bytes != null && slot.isPdf && isProtectedPdf(bytes)
        ? const AttachmentNotIncluded(AttachmentProblem.protectedFile)
        : unreadable;
  }

  static Future<void> _checkDecodes(Uint8List image) async {
    final codec = await ui.instantiateImageCodec(image);
    try {
      (await codec.getNextFrame()).image.dispose();
    } finally {
      codec.dispose();
    }
  }
}
