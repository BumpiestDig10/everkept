/// The A4 page of the report (PD-15) in PDF points (1 pt = 1/72 inch).
abstract final class ReportPage {
  /// The page width: 210 mm.
  static const double widthPt = 595.275590551;

  /// The page height: 297 mm.
  static const double heightPt = 841.88976378;

  /// The margin on every side.
  static const double marginPt = 40;

  /// The width of the text area.
  static const double contentWidthPt = widthPt - 2 * marginPt;
}

/// How a piece of report text looks: size, weight and colour. The builder and
/// the text-image rasterizer both use it, so a text drawn as an image looks
/// like the text around it (`02_FEATURES.md` §13.1).
final class ReportTextStyle {
  /// Creates a style. [colorArgb] is `0xAARRGGBB`.
  const ReportTextStyle({
    required this.sizePt,
    this.bold = false,
    this.colorArgb = 0xFF000000,
  });

  /// The report title.
  static const ReportTextStyle title = ReportTextStyle(sizePt: 20, bold: true);

  /// A section heading.
  static const ReportTextStyle heading = ReportTextStyle(
    sizePt: 14,
    bold: true,
  );

  /// A day heading or the title of one record.
  static const ReportTextStyle subheading = ReportTextStyle(
    sizePt: 11,
    bold: true,
  );

  /// Normal text.
  static const ReportTextStyle body = ReportTextStyle(sizePt: 10);

  /// Small grey text: captions, attachment names, the disclaimer.
  static const ReportTextStyle muted = ReportTextStyle(
    sizePt: 9,
    colorArgb: 0xFF555555,
  );

  /// The font size in points.
  final double sizePt;

  /// True for bold.
  final bool bold;

  /// The colour, `0xAARRGGBB`.
  final int colorArgb;

  @override
  bool operator ==(Object other) =>
      other is ReportTextStyle &&
      other.sizePt == sizePt &&
      other.bold == bold &&
      other.colorArgb == colorArgb;

  @override
  int get hashCode => Object.hash(sizePt, bold, colorArgb);
}

/// One separate piece of text the report places on a page: a timeline line, a
/// field value such as "Notes: …", a heading or a caption (`02_FEATURES.md`
/// §13.1). A unit with an unsafe character is drawn as an image as a whole.
final class TextUnit {
  /// Creates a unit.
  const TextUnit({
    required this.id,
    required this.text,
    required this.style,
    required this.widthPt,
  });

  /// A unique id inside one plan; slices of a rasterized unit refer to it.
  final String id;

  /// The text.
  final String text;

  /// Size, weight and colour.
  final ReportTextStyle style;

  /// The width available to the text in the PDF, in points.
  final double widthPt;
}

/// The parts of the report, in page order (`02_FEATURES.md` §13).
enum ReportSection {
  /// The title block and the patient's details.
  header,

  /// The day-by-day timeline.
  timeline,

  /// Every doctor visit with all its fields.
  doctorVisits,

  /// The medicine courses.
  medicines,

  /// Every medicine dose (only when the timeline is left out, Q-55).
  doses,

  /// Every food and drink entry (only when the timeline is left out).
  food,

  /// Every activity (only when the timeline is left out).
  activities,

  /// Every symptom with its lists.
  symptoms,

  /// The attachments, one slot each.
  appendix,
}

/// One thing the report places on a page, in order.
sealed class ReportElement {
  const ReportElement();
}

/// A heading: the title ([level] 0), a section ([level] 1) or a sub-heading
/// such as a day or one record ([level] 2).
final class ReportHeading extends ReportElement {
  /// Creates a heading of [section].
  const ReportHeading({
    required this.section,
    required this.level,
    required this.unit,
  });

  /// The section the heading belongs to.
  final ReportSection section;

  /// 0 title, 1 section heading, 2 sub-heading.
  final int level;

  /// The heading text.
  final TextUnit unit;
}

/// A text unit placed with an indent from the left margin.
final class ReportText extends ReportElement {
  /// Creates a text element.
  const ReportText({required this.unit, this.indentPt = 0});

  /// The text.
  final TextUnit unit;

  /// The distance from the left margin; the unit's width already excludes it.
  final double indentPt;
}

/// A place in the appendix for one attachment (`02_FEATURES.md` §13 item 6):
/// the builder puts the attachment's pages here, under its [caption].
final class ReportAttachmentSlot extends ReportElement {
  /// Creates a slot.
  const ReportAttachmentSlot({
    required this.attachmentId,
    required this.fileName,
    required this.mimeType,
    required this.sizeBytes,
    required this.dataMissing,
    required this.caption,
  });

  /// The attachment's id.
  final String attachmentId;

  /// The attachment's file name.
  final String fileName;

  /// `image/jpeg`, `image/png` or `application/pdf`.
  final String mimeType;

  /// The stored size in bytes (used to warn before a large export).
  final int sizeBytes;

  /// True when the data is missing (restored from a backup without them).
  final bool dataMissing;

  /// The caption: file name, label, record and date. A text unit like any
  /// other, because a file name may be in Hindi.
  final TextUnit caption;

  /// True for a PDF.
  bool get isPdf => mimeType == 'application/pdf';
}

/// A hint to start a new page here (before a section).
final class ReportPageBreak extends ReportElement {
  /// Creates the hint.
  const ReportPageBreak();
}

/// The report as an ordered list of elements (`02_FEATURES.md` §13). Pure
/// data: the rasterizer reads its [units], the builder lays it out.
final class ReportPlan {
  /// Creates a plan.
  const ReportPlan({required this.elements, required this.footerPattern});

  /// The elements in page order.
  final List<ReportElement> elements;

  /// The footer of every page with the placeholders `{page}` and `{pages}`,
  /// for example `Page {page} of {pages} · Generated by Everkept`.
  final String footerPattern;

  /// Every text unit of the plan, in page order, captions included.
  Iterable<TextUnit> get units sync* {
    for (final element in elements) {
      switch (element) {
        case ReportHeading(:final unit):
          yield unit;
        case ReportText(:final unit):
          yield unit;
        case ReportAttachmentSlot(:final caption):
          yield caption;
        case ReportPageBreak():
          break;
      }
    }
  }

  /// The sections that appear in the plan, in order.
  List<ReportSection> get sections => [
    for (final element in elements)
      if (element is ReportHeading && element.level <= 1) element.section,
  ];

  /// The attachment slots of the appendix, in order.
  Iterable<ReportAttachmentSlot> get slots =>
      elements.whereType<ReportAttachmentSlot>();
}
