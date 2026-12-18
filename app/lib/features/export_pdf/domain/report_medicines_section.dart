import '../../../core/time/local_date.dart';
import '../../medicines/domain/medicine.dart';
import 'plan_context.dart';
import 'report_plan.dart';

/// The medicine courses the report shows (`02_FEATURES.md` §13 item 4): the
/// courses of the profile whose dates overlap the window, or that have a dose
/// in the window, or that are active with no dates at all (EC-MED-05). A
/// course with only a start date is open-ended; one with only an end date has
/// always run. Sorted by name, A to Z.
List<Medicine> coursesInReport(PlanContext c) {
  final taken = c.medicinesTakenInWindow;
  final shown = [
    for (final medicine in c.input.medicines)
      if (medicine.profileId == c.input.profile.id &&
          _inWindow(medicine, c.fromDate, c.toDate, taken))
        medicine,
  ];
  shown.sort((a, b) {
    final byName = c
        .medicineTitle(a)
        .toLowerCase()
        .compareTo(c.medicineTitle(b).toLowerCase());
    return byName != 0 ? byName : a.createdUtcMs.compareTo(b.createdUtcMs);
  });
  return shown;
}

bool _inWindow(Medicine m, String from, String to, Set<String> taken) {
  if (taken.contains(m.id)) return true;
  final start = m.content.courseStartDate;
  final end = m.content.courseEndDate;
  if (start == null && end == null) {
    return m.content.status == MedicineStatus.active;
  }
  final startsInTime = start == null || LocalDate.compare(start, to) <= 0;
  final endsInTime = end == null || LocalDate.compare(end, from) >= 0;
  return startsInTime && endsInTime;
}

/// Writes the medicines section: each course with its schedule and food
/// relations.
void writeMedicinesSection(PlanContext c) {
  final texts = c.texts;
  c.pageBreak();
  c.heading(ReportSection.medicines, 1, texts.sectionMedicines);
  final courses = coursesInReport(c);
  if (courses.isEmpty) {
    c.line(texts.nothingRecorded, indentPt: kPlanIndentPt);
    return;
  }
  for (final medicine in courses) {
    final content = medicine.content;
    c.heading(ReportSection.medicines, 2, c.medicineTitle(medicine));
    final form = content.form;
    c.field(
      texts.fieldForm,
      form == null ? null : texts.medicineFormName(form),
    );
    c.field(texts.fieldAmountPerDose, content.doseAmount);
    final prescribed = content.isPrescribed;
    c.field(
      texts.fieldPrescribed,
      prescribed == null ? null : (prescribed ? texts.yes : texts.no),
    );
    final visitId = content.prescribedVisitId;
    c.field(
      texts.fieldPrescribedAtVisit,
      visitId == null ? null : c.input.visitLabels[visitId],
    );
    c.field(texts.fieldCourse, _course(c, content));
    c.field(texts.fieldStatus, texts.medicineStatusName(content.status));
    for (final row in content.schedule) {
      c.field(texts.fieldSchedule, _scheduleRow(c, row));
    }
    c.field(texts.fieldNotes, content.notes);
    c.attachmentNames(medicine.id);
  }
}

String? _course(PlanContext c, MedicineInput content) {
  final start = content.courseStartDate;
  final end = content.courseEndDate;
  if (start != null && end != null) {
    return c.texts.dateRange(c.date(start), c.date(end));
  }
  if (start != null) return c.texts.dateFrom(c.date(start));
  if (end != null) return c.texts.until(c.date(end));
  return null;
}

/// One schedule row: the daily time or bucket, the doctor's food instruction
/// and the amount, separated by " · ". A schedule time has no zone.
String _scheduleRow(PlanContext c, ScheduleTimeInput row) {
  final minute = row.minute;
  final bucket = row.bucket;
  final relation = row.foodRelation;
  final amount = row.amountOverride?.trim();
  return [
    if (minute != null) c.format.clockText(minute),
    if (bucket != null) c.texts.sometimeIn(c.texts.bucketName(bucket)),
    if (relation != null) c.texts.foodRelationName(relation),
    if (amount != null && amount.isNotEmpty) amount,
  ].join(' · ');
}
