import '../../timeline/domain/timeline_category.dart';
import 'plan_context.dart';
import 'report_plan.dart';

/// Writes the header of the report (`02_FEATURES.md` §13 item 1): app name,
/// profile name, date of birth and "Notes for doctor" if set, the date range,
/// the categories, when it was generated, the zone, and the disclaimer.
void writeHeaderSection(PlanContext c) {
  final texts = c.texts;
  final profile = c.input.profile;
  c.heading(ReportSection.header, 0, texts.reportTitle);
  c.line(texts.profileLine(profile.name), style: ReportTextStyle.subheading);
  final birth = profile.dateOfBirth;
  if (birth != null && birth.isNotEmpty) {
    c.line(texts.dateOfBirthLine(c.date(birth)));
  }
  final notes = profile.doctorNotes?.trim();
  if (notes != null && notes.isNotEmpty) {
    c.line(texts.doctorNotesLine(notes));
  }
  c.line(
    c.input.timeline.lengthDays == 1
        ? texts.periodOneDay(c.date(c.fromDate))
        : texts.periodLine(c.date(c.fromDate), c.date(c.toDate)),
  );
  final names = [
    for (final category in TimelineCategory.values)
      if (c.input.categories.contains(category)) texts.categoryName(category),
  ];
  if (names.isNotEmpty) c.line(texts.categoriesLine(names.join(', ')));
  final made = c.converter.convertInstant(c.input.generatedAtUtcMs);
  c.line(
    texts.generatedLine(
      '${c.date(made.localDate)} ${c.format.clockText(made.minute)} '
      '${c.format.zoneLabel(c.input.zone, made.utcMs)}',
    ),
  );
  c.line(
    texts.timesShownIn(
      c.format.zoneLabel(c.input.zone, c.input.generatedAtUtcMs),
      c.input.zone.id,
    ),
  );
  c.line(texts.disclaimer, style: ReportTextStyle.muted);
}
