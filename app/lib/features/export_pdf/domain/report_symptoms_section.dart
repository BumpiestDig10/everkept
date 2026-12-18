import '../../symptoms/domain/symptom.dart';
import '../../timeline/domain/timeline_item.dart';
import '../../timeline/domain/timeline_summaries.dart';
import 'plan_context.dart';
import 'report_plan.dart';

/// The line types that put a symptom into the report: the symptom itself, its
/// end, and every timed remedy, relief or custom-section entry (a symptom that
/// began before the window still shows when an entry falls inside it).
const Set<TimelineRecordType> _symptomTypes = {
  TimelineRecordType.symptom,
  TimelineRecordType.symptomEnd,
  TimelineRecordType.symptomRemedy,
  TimelineRecordType.symptomRelief,
  TimelineRecordType.symptomCustom,
};

/// Writes the symptoms section (`02_FEATURES.md` §13 item 5): every symptom
/// with a line in the window, with its remedies, relief entries and custom
/// sections.
void writeSymptomsSection(PlanContext c) {
  final texts = c.texts;
  c.pageBreak();
  c.heading(ReportSection.symptoms, 1, texts.sectionSymptoms);
  final byId = {for (final s in c.input.records.symptoms) s.id: s};
  final ids = [
    for (final id in c.idsOfTypes(_symptomTypes))
      if (byId.containsKey(id)) id,
  ];
  if (ids.isEmpty) {
    c.line(texts.nothingRecorded, indentPt: kPlanIndentPt);
    return;
  }
  for (final id in ids) {
    final content = byId[id]!.content;
    c.heading(ReportSection.symptoms, 2, _title(c, id, content));
    c.field(texts.fieldBodyArea, content.bodyArea);
    final severity = content.severity;
    c.field(texts.fieldSeverity, severity == null ? null : '$severity / 10');
    final start = content.start;
    c.field(texts.fieldNoticed, start == null ? null : c.time(start));
    final end = content.end;
    if (content.isOngoing) {
      c.field(texts.fieldStatus, texts.ongoing);
    } else if (end != null) {
      c.field(texts.fieldWentAway, c.time(end));
    }
    _entries(c, texts.fieldRemedies, content.remedies);
    _entries(c, texts.fieldRelief, content.relief);
    for (final section in content.sections) {
      final name = section.name?.trim() ?? '';
      _entries(c, name.isEmpty ? texts.untitledSection : name, section.entries);
    }
    c.field(texts.fieldNotes, content.notes);
    c.attachmentNames(id);
  }
}

/// The title of a symptom: its own timeline line when it has one in the
/// window, otherwise the same words the timeline would use.
String _title(PlanContext c, String id, SymptomInput content) {
  final own = c.appearance(id)?.item;
  if (own != null && own.recordType == TimelineRecordType.symptom) {
    return own.line;
  }
  return symptomText(c.texts, content).full;
}

/// One line per entry of a list: `label: text · time`.
void _entries(PlanContext c, String label, List<SymptomEntryInput> entries) {
  for (final entry in entries) {
    if (entry.isBlank) continue;
    final text = entry.text?.trim() ?? '';
    final time = entry.time;
    c.field(
      label,
      [
        text.isEmpty ? c.texts.entryNoText : text,
        if (time != null) c.time(time),
      ].join(' · '),
    );
  }
}
