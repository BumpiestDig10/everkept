import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../domain/pdf_export_error.dart';
import '../domain/pdf_safe_text.dart';
import '../domain/rasterized_slice.dart';
import '../domain/report_appendix.dart';
import '../domain/report_plan.dart';
import 'report_fonts.dart';

/// Step 3 of the PDF: lays the plan out on A4 pages with the `pdf` package,
/// off the UI thread (C-10). A PDF-safe unit is PDF text in Noto Sans, with
/// Noto Sans Symbols of the same weight as its fallback (Q-58); any other unit
/// is its images from the rasterizer (D-39).
///
/// In the appendix every attachment page is its own PDF page: the caption,
/// then the picture scaled to the rest of the page, or the reason there is
/// none. The first one shares its page with the "Attachments" heading.
class ReportBuilder {
  /// Creates a builder.
  const ReportBuilder();

  /// Builds the PDF of [plan]. [appendix] must hold the pages of every
  /// attachment slot, so that none is left out silently. Throws
  /// [PdfExportError] E-PDF-503, and returns no bytes, if a text that is not
  /// PDF-safe would be written as PDF text.
  Future<Uint8List> build({
    required ReportPlan plan,
    required List<RasterizedSlice> slices,
    required ReportFonts fonts,
    ReportAppendix appendix = const {},
  }) {
    if (plan.slots.any((s) => appendix[s.attachmentId]?.isEmpty ?? true)) {
      throw StateError('An attachment slot has no appendix pages.');
    }
    return _buildOffUiThread(plan, slices, fonts, appendix);
  }

  /// The same layout on the calling isolate, so a test can see what the `pdf`
  /// package prints (a missing glyph is only reported that way). The app uses
  /// [build].
  @visibleForTesting
  Future<Uint8List> buildOnThisIsolate({
    required ReportPlan plan,
    required List<RasterizedSlice> slices,
    required ReportFonts fonts,
  }) => _Layout(plan, slices, fonts, const {}).save();

  // Static, so the isolate's closure captures only these plain values.
  static Future<Uint8List> _buildOffUiThread(
    ReportPlan plan,
    List<RasterizedSlice> slices,
    ReportFonts fonts,
    ReportAppendix appendix,
  ) => Isolate.run(() => _Layout(plan, slices, fonts, appendix).save());
}

/// A picture scaled to the box it gets. While the package splits the content
/// into pages the height is unbounded and this takes no room, so a tall
/// picture is not measured at its own size; the page's free height is given to
/// it afterwards.
class _FittedPicture extends pw.Image {
  _FittedPicture(super.image) : super(alignment: pw.Alignment.topCenter);

  @override
  void layout(
    pw.Context context,
    pw.BoxConstraints constraints, {
    bool parentUsesSize = false,
  }) {
    if (!constraints.hasBoundedHeight) {
      box = PdfRect.zero;
      return;
    }
    super.layout(context, constraints, parentUsesSize: parentUsesSize);
  }
}

class _Layout {
  _Layout(
    this.plan,
    List<RasterizedSlice> slices,
    ReportFonts fonts,
    this.appendix,
  ) : _regular = pw.Font.ttf(fonts.regular),
      _bold = pw.Font.ttf(fonts.bold),
      _symbolsRegular = pw.Font.ttf(fonts.symbolsRegular),
      _symbolsBold = pw.Font.ttf(fonts.symbolsBold) {
    for (final slice in slices) {
      (_slices[slice.unitId] ??= []).add(slice);
    }
    for (final list in _slices.values) {
      list.sort((a, b) => a.sliceIndex.compareTo(b.sliceIndex));
    }
  }

  /// Far more pages than any report needs; the package's default is 20.
  static const int _maxPages = 100000;

  final ReportPlan plan;
  final ReportAppendix appendix;
  bool _appendixStarted = false;
  final pw.Font _regular;
  final pw.Font _bold;
  final pw.Font _symbolsRegular;
  final pw.Font _symbolsBold;
  final Map<String, List<RasterizedSlice>> _slices = {};

  Future<Uint8List> save() {
    final document = pw.Document()
      ..addPage(
        pw.MultiPage(
          pageFormat: const PdfPageFormat(
            ReportPage.widthPt,
            ReportPage.heightPt,
            marginAll: ReportPage.marginPt,
          ),
          maxPages: _maxPages,
          footer: _footer,
          build: (_) => [
            for (final element in plan.elements) ..._widgets(element),
          ],
        ),
      );
    return document.save();
  }

  List<pw.Widget> _widgets(ReportElement element) => switch (element) {
    ReportHeading(:final unit, :final level) => _placed(
      unit,
      topPt: level == 0 ? 0 : (level == 1 ? 10 : 6),
    ),
    ReportText(:final unit, :final indentPt) => _placed(unit, leftPt: indentPt),
    ReportPageBreak() => [pw.NewPage()],
    ReportAttachmentSlot(:final attachmentId) => [
      for (final page in appendix[attachmentId]!) ..._appendixPage(page),
    ],
  };

  List<pw.Widget> _appendixPage(AppendixPage page) {
    final first = !_appendixStarted;
    _appendixStarted = true;
    final image = page.image;
    final note = page.note;
    return [
      // The first one stays under the "Attachments" heading.
      if (!first) pw.NewPage(),
      ..._placed(page.caption),
      if (note != null) ..._placed(note),
      if (image != null)
        // Takes the rest of the page; the picture keeps its shape.
        pw.Expanded(child: _FittedPicture(pw.MemoryImage(image))),
    ];
  }

  /// The widgets of one unit: its text, or one image per slice, so a page can
  /// break between two slices.
  List<pw.Widget> _placed(
    TextUnit unit, {
    double topPt = 0,
    double leftPt = 0,
  }) {
    final slices = _slices[unit.id];
    // Without slices an unsafe unit reaches the safety net of _text.
    final parts = isPdfSafe(unit.text) || slices == null
        ? [_text(unit.text, unit.style, span: true)]
        : [
            for (final slice in slices)
              pw.Image(
                pw.MemoryImage(slice.pngBytes),
                width: slice.widthPt,
                height: slice.heightPt,
                fit: pw.BoxFit.fill,
              ),
          ];
    return [
      for (var i = 0; i < parts.length; i++)
        pw.Padding(
          padding: pw.EdgeInsets.only(
            left: leftPt,
            top: i == 0 ? topPt : 0,
            bottom: i == parts.length - 1 ? 3 : 0,
          ),
          child: parts[i],
        ),
    ];
  }

  /// The only place that makes PDF text, with the safety net in front of it
  /// (`02_FEATURES.md` §13.1): unsafe text means no file at all.
  pw.Widget _text(String text, ReportTextStyle style, {bool span = false}) {
    if (!isPdfSafe(text)) {
      throw const PdfExportError(PdfExportErrorKind.unsafeTextInPdf);
    }
    return pw.Text(
      text,
      overflow: span ? pw.TextOverflow.span : null,
      style: pw.TextStyle(
        font: style.bold ? _bold : _regular,
        fontFallback: [style.bold ? _symbolsBold : _symbolsRegular],
        fontSize: style.sizePt,
        color: PdfColor.fromInt(style.colorArgb),
      ),
    );
  }

  pw.Widget _footer(pw.Context context) => pw.Container(
    alignment: pw.Alignment.center,
    padding: const pw.EdgeInsets.only(top: 8),
    child: _text(
      plan.footerPattern
          .replaceAll('{page}', '${context.pageNumber}')
          .replaceAll('{pages}', '${context.pagesCount}'),
      ReportTextStyle.muted,
    ),
  );
}
