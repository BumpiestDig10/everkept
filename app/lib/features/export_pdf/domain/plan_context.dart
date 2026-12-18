import 'package:intl/intl.dart';

import '../../../core/time/display_converter.dart';
import '../../../core/time/event_time.dart';
import '../../../core/time/local_date.dart';
import '../../../core/time/time_format.dart';
import '../../medicines/domain/medicine.dart';
import '../../timeline/domain/timeline_item.dart';
import 'report_input.dart';
import 'report_plan.dart';
import 'report_texts.dart';

/// The indent of the lines under a day or a record title.
const double kPlanIndentPt = 12;

/// The indent of the attachment names under a timeline line.
const double kPlanDeepIndentPt = 24;

/// Where a record first shows in the timeline: its day and its line.
final class RecordAppearance {
  /// Creates the value.
  const RecordAppearance({required this.date, required this.item});

  /// The day, `YYYY-MM-DD`, in the display zone.
  final String date;

  /// The line; the record's own line when it has one in the window,
  /// otherwise its first "continued" or entry line.
  final TimelineItem item;
}

/// The state of one planning run: the input, the elements written so far and
/// the helpers every section uses (formatting, text units, lookups). Pure
/// Dart.
final class PlanContext {
  /// Creates the context for [input].
  PlanContext(this.input)
    : converter = DisplayConverter(input.zone),
      format = TimeFormat(
        texts: input.texts,
        use24Hour: input.use24Hour,
        dateLocale: input.dateLocale,
      ) {
    _collectAppearances();
  }

  /// What the report is planned from.
  final ReportInput input;

  /// Converts stored times to the display zone.
  final DisplayConverter converter;

  /// The one formatter of every time in the report.
  final TimeFormat format;

  /// The elements written so far, in page order.
  final List<ReportElement> elements = [];

  final Map<String, RecordAppearance> _appearances = {};
  final List<String> _appearanceOrder = [];
  int _nextUnit = 0;

  /// The words of the report.
  ReportTexts get texts => input.texts;

  /// The first date of the window, `YYYY-MM-DD`.
  String get fromDate => input.timeline.startDate;

  /// The last date of the window, `YYYY-MM-DD`.
  String get toDate => LocalDate.addDays(
    input.timeline.startDate,
    input.timeline.lengthDays - 1,
  );

  /// The record ids that have a line in the window, in the order they first
  /// show on the timeline.
  List<String> get recordIds => List.unmodifiable(_appearanceOrder);

  /// Where record [id] first shows, or `null` when it has no line.
  RecordAppearance? appearance(String id) => _appearances[id];

  /// The record ids whose first line has one of the [types], in timeline
  /// order. A symptom counts through any of its lines (its entries may fall
  /// in the window when it started earlier).
  List<String> idsOfTypes(Set<TimelineRecordType> types) => [
    for (final entry in _allLines.entries)
      if (entry.value.any((line) => types.contains(line.recordType))) entry.key,
  ];

  final Map<String, List<TimelineItem>> _allLines = {};

  void _collectAppearances() {
    for (final day in input.timeline.days) {
      for (final item in day.items) {
        (_allLines[item.recordId] ??= []).add(item);
        final known = _appearances[item.recordId];
        if (known == null) {
          _appearances[item.recordId] = RecordAppearance(
            date: day.date,
            item: item,
          );
          _appearanceOrder.add(item.recordId);
        } else if (known.item.continued && !item.continued) {
          _appearances[item.recordId] = RecordAppearance(
            date: day.date,
            item: item,
          );
        }
      }
    }
  }

  /// The ids of the medicines taken in a dose that has a line in the window.
  Set<String> get medicinesTakenInWindow {
    final doseIds = idsOfTypes({TimelineRecordType.medicineDose}).toSet();
    return {
      for (final dose in input.records.doses)
        if (doseIds.contains(dose.id))
          for (final item in dose.content.items)
            if (item.medicineId != null) item.medicineId!,
    };
  }

  // --- Writing.

  /// A new text unit of [text] with [style], [indentPt] in from the margin.
  TextUnit unit(String text, ReportTextStyle style, {double indentPt = 0}) =>
      TextUnit(
        id: 'u${++_nextUnit}',
        text: text,
        style: style,
        widthPt: ReportPage.contentWidthPt - indentPt,
      );

  /// Writes a heading.
  void heading(ReportSection section, int level, String text) {
    final style = switch (level) {
      0 => ReportTextStyle.title,
      1 => ReportTextStyle.heading,
      _ => ReportTextStyle.subheading,
    };
    elements.add(
      ReportHeading(section: section, level: level, unit: unit(text, style)),
    );
  }

  /// Writes a line of text.
  void line(
    String text, {
    ReportTextStyle style = ReportTextStyle.body,
    double indentPt = 0,
  }) {
    elements.add(
      ReportText(
        unit: unit(text, style, indentPt: indentPt),
        indentPt: indentPt,
      ),
    );
  }

  /// Writes "label: value" under a record.
  void field(String label, String? value, {double indentPt = kPlanIndentPt}) {
    final text = value?.trim();
    if (text == null || text.isEmpty) return;
    line(texts.field(label, text), indentPt: indentPt);
  }

  /// Writes the "Attachments: a.jpg, b.pdf" line of record [id] when the
  /// report has no appendix (`02_FEATURES.md` §13: without the checkbox each
  /// record lists only its attachment names).
  void attachmentNames(String id, {double indentPt = kPlanIndentPt}) {
    if (input.includeAttachments) return;
    final attachments = input.attachmentsByRecord[id] ?? const [];
    if (attachments.isEmpty) return;
    line(
      texts.field(
        texts.fieldAttachments,
        attachments.map((a) => a.fileName).join(', '),
      ),
      style: ReportTextStyle.muted,
      indentPt: indentPt,
    );
  }

  /// Asks for a new page before the next element.
  void pageBreak() => elements.add(const ReportPageBreak());

  // --- Formatting.

  /// A date such as `15 Nov 2026` (PD-23).
  String date(String ymd) =>
      DateFormat('d MMM y', input.dateLocale).format(DateTime.parse(ymd));

  /// A day heading such as `Sun, 15 Nov 2026`.
  String dayHeading(String ymd) =>
      DateFormat('EEE, d MMM y', input.dateLocale).format(DateTime.parse(ymd));

  /// The label of a stored time in the display zone.
  String time(EventTime time) => format.eventTime(time, converter);

  /// The label of a start and an end that are both optional: both, only the
  /// start, only the end, or `null`.
  String? timeSpan(EventTime? start, EventTime? end) {
    if (start != null && end != null) {
      return texts.timeRange(time(start), time(end));
    }
    if (start != null) return time(start);
    if (end != null) return texts.until(time(end));
    return null;
  }

  /// The main line of a medicine: name and strength, or "Unnamed medicine"
  /// (D-40).
  String medicineTitle(Medicine medicine) {
    final parts = [
      medicine.content.name?.trim(),
      medicine.content.strength?.trim(),
    ].whereType<String>().where((s) => s.isNotEmpty);
    return parts.isEmpty ? texts.unnamedMedicine : parts.join(' ');
  }

  /// A creation instant as a date in the display zone.
  String createdDate(int createdUtcMs) =>
      date(converter.convertInstant(createdUtcMs).localDate);
}
