import '../../timeline/domain/timeline_item.dart';
import 'plan_context.dart';
import 'report_plan.dart';

/// Writes the doctor visits section (`02_FEATURES.md` §13 item 3): every
/// visit that has a line in the window, with all its fields.
void writeVisitsSection(PlanContext c) {
  final texts = c.texts;
  c.pageBreak();
  c.heading(ReportSection.doctorVisits, 1, texts.sectionVisits);
  final byId = {for (final v in c.input.records.visits) v.id: v};
  final ids = [
    for (final id in c.idsOfTypes({TimelineRecordType.doctorVisit}))
      if (byId.containsKey(id)) id,
  ];
  if (ids.isEmpty) {
    c.line(texts.nothingRecorded, indentPt: kPlanIndentPt);
    return;
  }
  for (final id in ids) {
    final visit = byId[id]!;
    final content = visit.content;
    c.heading(ReportSection.doctorVisits, 2, c.appearance(id)!.item.line);
    final type = content.reasonType;
    final reason = [
      if (type != null) texts.visitReasonName(type),
      if (content.reasonText?.trim().isNotEmpty ?? false)
        content.reasonText!.trim(),
    ].join(' · ');
    c.field(texts.fieldReason, reason);
    c.field(texts.fieldHospital, content.hospitalName);
    c.field(texts.fieldDoctor, content.doctorName);
    c.field(texts.fieldVisitTime, c.timeSpan(content.start, content.end));
    c.field(
      texts.fieldLinkedSymptoms,
      [
        for (final symptomId in content.linkedSymptomIds)
          ?c.input.symptomNames[symptomId],
      ].join(', '),
    );
    c.field(
      texts.fieldMedicinesPrescribed,
      [
        for (final medicine in c.input.medicines)
          if (medicine.content.prescribedVisitId == id)
            c.medicineTitle(medicine),
      ].join(', '),
    );
    c.field(texts.fieldNotes, content.notes);
    c.attachmentNames(id);
  }
}
