import 'package:health_journal/features/activities/domain/activity.dart';
import 'package:health_journal/features/attachments/domain/attachment_label.dart';
import 'package:health_journal/features/doctor_visits/domain/doctor_visit.dart';
import 'package:health_journal/features/export_pdf/domain/report_input.dart';
import 'package:health_journal/features/export_pdf/domain/report_plan.dart';
import 'package:health_journal/features/export_pdf/domain/report_planner.dart';
import 'package:health_journal/features/food/domain/food_entry.dart';
import 'package:health_journal/features/medicines/domain/dose.dart';
import 'package:health_journal/features/medicines/domain/medicine.dart';
import 'package:health_journal/features/profiles/domain/profile_rules.dart';
import 'package:health_journal/features/symptoms/domain/symptom.dart';
import 'package:health_journal/features/timeline/domain/timeline_category.dart';
import 'package:health_journal/features/timeline/domain/timeline_records.dart';

import '../../timeline/domain/timeline_test_data.dart';
import 'english_report_texts.dart';

const reportDay = '2026-11-15';

/// 16 Nov 2026, 14:30 in India (09:00 UTC).
final int generatedMs = DateTime.utc(2026, 11, 16, 9).millisecondsSinceEpoch;

const reportProfile = Profile(
  id: 'p1',
  name: 'Test Person',
  dateOfBirth: '1990-03-12',
  doctorNotes: 'Allergic to nothing known',
);

Medicine medicineRecord(
  String id,
  MedicineInput content, {
  String profile = 'p1',
  int? createdMs,
}) => Medicine(
  id: id,
  profileId: profile,
  content: content,
  createdUtcMs: createdMs ?? created(1),
  updatedUtcMs: createdMs ?? created(1),
);

ReportAttachment reportAttachment(
  String id,
  String name, {
  AttachmentLabel label = AttachmentLabel.other,
  String mime = 'image/jpeg',
}) => ReportAttachment(
  id: id,
  fileName: name,
  label: label,
  mimeType: mime,
  sizeBytes: 1000,
);

ReportPlan planReport({
  TimelineRecords records = const TimelineRecords(),
  List<Medicine> medicines = const [],
  Set<TimelineCategory>? categories,
  String start = reportDay,
  int length = 1,
  bool includeAttachments = false,
  bool includeTimeline = true,
  Map<String, List<ReportAttachment>> attachments = const {},
  Map<String, String> visitLabels = const {},
  Map<String, String> symptomNames = const {},
  Profile profile = reportProfile,
}) {
  final cats = categories ?? TimelineCategory.all;
  return const ReportPlanner().plan(
    ReportInput(
      profile: profile,
      timeline: buildTimeline(
        records,
        start: start,
        length: length,
        categories: cats,
      ),
      records: records,
      medicines: medicines,
      categories: cats,
      includeAttachments: includeAttachments,
      includeTimeline: includeTimeline,
      zone: ist,
      generatedAtUtcMs: generatedMs,
      texts: const EnglishReportTexts(),
      attachmentsByRecord: attachments,
      visitLabels: visitLabels,
      symptomNames: symptomNames,
    ),
  );
}

List<String> unitTexts(ReportPlan plan) => [for (final u in plan.units) u.text];

TimelineRecords mixedRecords() => TimelineRecords(
  visits: [
    visitRecord(
      'v1',
      DoctorVisitInput(
        hospitalName: 'City Hospital',
        start: at(reportDay, 10, 0),
      ),
    ),
  ],
  doses: [
    doseRecord(
      'd1',
      DoseInput(
        start: at(reportDay, 8, 45),
        notes: 'Chemist had no Medicine A',
        items: const [DoseItemInput(medicineId: 'm1', amount: '1 tablet')],
      ),
      names: const ['Medicine A'],
    ),
  ],
  food: [
    // No time at all, created on 15 Nov: it counts on that day.
    foodRecord(
      'f1',
      const FoodEntryInput(description: 'Biscuits', notes: 'Plain'),
    ),
    foodRecord(
      'f2',
      FoodEntryInput(description: 'Lunch', start: at(reportDay, 13, 0)),
      createdMs: created(5),
    ),
  ],
  activities: [
    // Runs past midnight: one entry, on its start day.
    activityRecord(
      'a1',
      ActivityInput(
        type: ActivityType.sleep,
        start: at(reportDay, 23, 0),
        end: at('2026-11-16', 7, 0),
        notes: 'Slept well',
      ),
    ),
  ],
  symptoms: [
    symptomRecord(
      's1',
      SymptomInput(description: 'Headache', start: at(reportDay, 11, 0)),
    ),
  ],
);

List<String> sectionHeadings(ReportPlan plan, ReportSection section) => [
  for (final e in plan.elements)
    if (e is ReportHeading && e.section == section && e.level == 2) e.unit.text,
];
