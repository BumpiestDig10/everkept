import '../../timeline/domain/timeline_item.dart';
import 'plan_context.dart';
import 'report_plan.dart';

/// The record types whose attachment names sit under their timeline line:
/// the records that have no section of their own in the report. Visits,
/// symptoms and medicine courses list their names in their sections.
const Set<TimelineRecordType> _namesUnderLine = {
  TimelineRecordType.activity,
  TimelineRecordType.food,
  TimelineRecordType.medicineDose,
};

/// Writes the timeline exactly as `02_FEATURES.md` §12 shows it (`13` item 2):
/// a heading per day, its lines in order, "Nothing recorded" for an empty
/// day.
void writeTimelineSection(PlanContext c) {
  c.heading(ReportSection.timeline, 1, c.texts.sectionTimeline);
  for (final day in c.input.timeline.days) {
    c.heading(ReportSection.timeline, 2, c.dayHeading(day.date));
    if (day.items.isEmpty) {
      c.line(c.texts.nothingRecorded, indentPt: kPlanIndentPt);
      continue;
    }
    for (final item in day.items) {
      c.line(item.line, indentPt: kPlanIndentPt);
      if (!item.continued && _namesUnderLine.contains(item.recordType)) {
        c.attachmentNames(item.recordId, indentPt: kPlanDeepIndentPt);
      }
    }
  }
}
