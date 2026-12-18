import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/features/activities/data/activities_repository.dart';
import 'package:health_journal/features/attachments/data/attachments_repository.dart';
import 'package:health_journal/features/attachments/domain/attachment_label.dart';
import 'package:health_journal/features/attachments/ui/attachment_label_texts.dart';
import 'package:health_journal/features/doctor_visits/data/doctor_visits_repository.dart';
import 'package:health_journal/features/doctor_visits/domain/doctor_visit.dart';
import 'package:health_journal/features/export_pdf/data/export_request.dart';
import 'package:health_journal/features/export_pdf/data/report_builder.dart';
import 'package:health_journal/features/export_pdf/data/report_data_loader.dart';
import 'package:health_journal/features/export_pdf/data/report_fonts.dart';
import 'package:health_journal/features/export_pdf/data/text_unit_rasterizer.dart';
import 'package:health_journal/features/export_pdf/domain/report_planner.dart';
import 'package:health_journal/features/export_pdf/ui/arb_report_texts.dart';
import 'package:health_journal/features/food/data/food_repository.dart';
import 'package:health_journal/features/food/domain/food_entry.dart';
import 'package:health_journal/features/medicines/data/doses_repository.dart';
import 'package:health_journal/features/medicines/data/medicines_repository.dart';
import 'package:health_journal/features/medicines/domain/medicine.dart';
import 'package:health_journal/features/profiles/data/profiles_repository.dart';
import 'package:health_journal/features/symptoms/data/symptoms_repository.dart';
import 'package:health_journal/features/symptoms/domain/symptom.dart';
import 'package:health_journal/features/timeline/data/timeline_query.dart';
import 'package:health_journal/features/timeline/domain/timeline_category.dart';
import 'package:health_journal/features/timeline/ui/arb_timeline_texts.dart';
import 'package:health_journal/l10n/app_localizations_en.dart';

import '../../../core/db/seed.dart';
import '../../../core/db/test_db.dart';
import '../../timeline/domain/timeline_test_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TestDb t;
  setUp(() async => t = await TestDb.create());
  tearDown(() => t.dispose());

  test('the report data of a 30-day window: records, attachment names and '
      'page counts, linked records, none from the bin; and a PDF is made from '
      'it', () async {
    final db = t.db;
    final clock = FakeClock(DateTime.utc(2026, 11, 17, 4, 30));
    final attachments = DriftAttachmentsRepository(db, clock);
    final visits = DriftDoctorVisitsRepository(db, clock, attachments);
    final medicines = DriftMedicinesRepository(db, clock, attachments);
    final doses = DriftDosesRepository(db, clock, attachments);
    final food = DriftFoodRepository(db, clock, attachments);
    final activities = DriftActivitiesRepository(db, clock, attachments);
    final symptoms = DriftSymptomsRepository(db, clock, attachments);
    await addProfile(db, 'p1');

    final symptom = await symptoms.create(
      'p1',
      SymptomInput(description: 'Headache', start: at('2026-11-16', 9, 0)),
    );
    final binned = await symptoms.create(
      'p1',
      const SymptomInput(description: 'Binned'),
    );
    final visit = await visits.create(
      'p1',
      DoctorVisitInput(
        doctorName: 'Dr. A',
        start: at('2026-11-16', 11, 0),
        linkedSymptomIds: [symptom, binned],
      ),
    );
    await symptoms.softDelete(binned);
    final oldVisit = await visits.create(
      'p1',
      const DoctorVisitInput(doctorName: 'Dr. Gone'),
    );
    await visits.softDelete(oldVisit);
    final linked = await medicines.create(
      'p1',
      MedicineInput(name: 'Medicine A', prescribedVisitId: visit),
    );
    await medicines.create(
      'p1',
      MedicineInput(name: 'Medicine B', prescribedVisitId: oldVisit),
    );
    final meal = await food.create(
      'p1',
      FoodEntryInput(description: 'दाल → rice', start: at('2026-11-15', 13, 0)),
    );
    await addAttachment(db, 'att-1', 'p1', foodOwnerType, meal);

    final texts = AppLocalizationsEn();
    final loader = ReportDataLoader(
      db: db,
      query: TimelineQuery(
        db,
        visits: visits,
        doses: doses,
        food: food,
        activities: activities,
        symptoms: symptoms,
      ),
      profiles: DriftProfilesRepository(db, clock),
      medicines: medicines,
      visits: visits,
      symptoms: symptoms,
    );
    final data = await loader.load(
      ExportRequest(
        profileId: 'p1',
        startDate: '2026-10-19',
        lengthDays: 30,
        categories: TimelineCategory.all,
        includeTimeline: true,
        includeAttachments: false,
        zone: ist,
        generatedAtUtcMs: clock.now().millisecondsSinceEpoch,
        // Long windows send these words to another isolate.
        texts: ArbReportTexts(
          texts,
          base: ArbTimelineTexts(texts),
          labelNames: {
            for (final label in AttachmentLabel.values)
              label: attachmentLabelText(texts, label),
          },
        ),
        visitLabel: (v) => 'visit of ${v.doctorName}',
      ),
    );

    final input = data.input;
    expect(input.profile.name, 'Test Person');
    expect(input.timeline.days, hasLength(30));
    expect(input.medicines, hasLength(2));
    expect(input.attachmentsByRecord.keys, [meal]);
    expect(input.attachmentsByRecord[meal]!.single.fileName, 'photo.jpg');
    expect(data.pageCounts, {'att-1': null});
    expect(input.visitLabels, {visit: 'visit of Dr. A'});
    expect(input.symptomNames, {symptom: 'Headache'});
    expect(input.medicines.map((m) => m.id), contains(linked));

    final plan = const ReportPlanner().plan(input);
    final words = plan.units.map((u) => u.text).join('\n');
    expect(words, contains('Prescribed at visit: visit of Dr. A'));
    expect(words, isNot(contains('Dr. Gone')));
    expect(words, isNot(contains('Binned')));
    final slices = await const TextUnitRasterizer().rasterize(plan.units);
    final Uint8List pdf = await const ReportBuilder().build(
      plan: plan,
      slices: slices,
      fonts: await ReportFonts.load(rootBundle),
    );
    expect(latin1.decode(pdf.sublist(0, 5)), '%PDF-');
  });
}
