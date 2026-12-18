import '../../timeline/domain/timeline_item.dart';
import 'plan_context.dart';
import 'report_plan.dart';

/// Writes the sections of a report without the timeline (`02_FEATURES.md`
/// §13 item 2a, owner Q-55): the records that would otherwise appear only on
/// the timeline get their own section, each with the records that have a line
/// in the window, oldest first, with all their fields and, without the
/// appendix, the names of their attachments.
void writeDosesSection(PlanContext c) {
  final byId = {for (final d in c.input.records.doses) d.id: d};
  _write(
    c,
    ReportSection.doses,
    c.texts.sectionDoses,
    c.idsOfTypes({TimelineRecordType.medicineDose}),
    (id) => byId[id]?.content.notes,
    byId.containsKey,
  );
}

/// Writes the Food & drink section.
void writeFoodSection(PlanContext c) {
  final byId = {for (final f in c.input.records.food) f.id: f};
  _write(
    c,
    ReportSection.food,
    c.texts.sectionFood,
    c.idsOfTypes({TimelineRecordType.food}),
    (id) => byId[id]?.content.notes,
    byId.containsKey,
  );
}

/// Writes the Activities section.
void writeActivitiesSection(PlanContext c) {
  final byId = {for (final a in c.input.records.activities) a.id: a};
  _write(
    c,
    ReportSection.activities,
    c.texts.sectionActivities,
    c.idsOfTypes({TimelineRecordType.activity}),
    (id) => byId[id]?.content.notes,
    byId.containsKey,
  );
}

void _write(
  PlanContext c,
  ReportSection section,
  String title,
  List<String> candidateIds,
  String? Function(String id) notes,
  bool Function(String id) exists,
) {
  c.pageBreak();
  c.heading(section, 1, title);
  final ids = candidateIds.where(exists).toList();
  if (ids.isEmpty) {
    c.line(c.texts.nothingRecorded, indentPt: kPlanIndentPt);
    return;
  }
  for (final id in ids) {
    c.heading(section, 2, c.appearance(id)!.item.line);
    c.field(c.texts.fieldNotes, notes(id));
    c.attachmentNames(id);
  }
}
