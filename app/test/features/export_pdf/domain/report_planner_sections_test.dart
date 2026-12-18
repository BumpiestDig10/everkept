import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/time/time_bucket.dart';
import 'package:health_journal/features/doctor_visits/domain/doctor_visit.dart';
import 'package:health_journal/features/export_pdf/domain/report_plan.dart';
import 'package:health_journal/features/food/domain/food_entry.dart';
import 'package:health_journal/features/medicines/domain/dose.dart';
import 'package:health_journal/features/medicines/domain/medicine.dart';
import 'package:health_journal/features/symptoms/domain/symptom.dart';
import 'package:health_journal/features/timeline/domain/timeline_records.dart';

import '../../timeline/domain/timeline_test_data.dart';

import 'report_planner_test_data.dart';

void main() {
  group('ReportPlanner sections', () {
    test('every text unit has a unique id and a width inside the page', () {
      final records = TimelineRecords(
        food: [
          foodRecord(
            'f1',
            FoodEntryInput(description: 'Lunch', start: at(reportDay, 13, 0)),
          ),
        ],
      );
      final plan = planReport(
        records: records,
        attachments: {
          'f1': [reportAttachment('x1', 'lunch.jpg')],
        },
      );
      final ids = [for (final u in plan.units) u.id];
      expect(ids.toSet(), hasLength(ids.length));
      for (final unit in plan.units) {
        expect(unit.widthPt, greaterThan(0));
        expect(unit.widthPt, lessThanOrEqualTo(ReportPage.contentWidthPt));
      }
      // The attachment name is indented under its timeline line.
      final names = plan.elements.whereType<ReportText>().firstWhere(
        (e) => e.unit.text == 'Attachments: lunch.jpg',
      );
      expect(names.indentPt, 24);
      expect(names.unit.widthPt, ReportPage.contentWidthPt - 24);
    });

    test('the visits section shows every field of a visit', () {
      final records = TimelineRecords(
        visits: [
          visitRecord(
            'v1',
            DoctorVisitInput(
              reasonType: VisitReasonType.symptoms,
              reasonText: 'Headache for 3 days',
              hospitalName: 'City Hospital',
              doctorName: 'Dr Test',
              start: at(reportDay, 10, 0),
              end: at(reportDay, 10, 30),
              notes: 'Bring the old report',
              linkedSymptomIds: const ['s9', 'gone'],
            ),
          ),
        ],
      );
      final texts = unitTexts(
        planReport(
          records: records,
          symptomNames: {'s9': 'Headache'},
          medicines: [
            medicineRecord(
              'm1',
              const MedicineInput(
                name: 'Medicine A',
                strength: '650 mg',
                prescribedVisitId: 'v1',
              ),
            ),
          ],
        ),
      );
      expect(texts, contains('Reason: Symptoms · Headache for 3 days'));
      expect(texts, contains('Hospital / clinic: City Hospital'));
      expect(texts, contains('Doctor: Dr Test'));
      expect(texts, contains('Visit time: ~10:00 AM IST – ~10:30 AM IST'));
      expect(texts, contains('Linked symptoms: Headache'));
      expect(texts, contains('Medicines prescribed: Medicine A 650 mg'));
      expect(texts, contains('Notes: Bring the old report'));
    });

    test('a visit with nothing filled in is listed as not specified', () {
      final records = TimelineRecords(
        visits: [visitRecord('v1', const DoctorVisitInput())],
      );
      final texts = unitTexts(planReport(records: records));
      expect(
        texts.where((t) => t.contains('Doctor visit (not specified)')),
        hasLength(2),
      );
    });

    test('the medicines section follows the overlap rule of §13', () {
      Medicine med(String id, MedicineInput base, {String profile = 'p1'}) =>
          medicineRecord(
            id,
            base,
            profile: profile,
            createdMs: created(id.length),
          );
      final plan = planReport(
        start: '2026-11-15',
        length: 1,
        records: TimelineRecords(
          doses: [
            doseRecord(
              'd1',
              DoseInput(
                start: at(reportDay, 8, 0),
                items: const [DoseItemInput(medicineId: 'dosed')],
              ),
              names: const ['Dosed med'],
            ),
          ],
        ),
        medicines: [
          med(
            'overlap',
            const MedicineInput(
              name: 'Overlapping',
              courseStartDate: '2026-11-10',
              courseEndDate: '2026-11-20',
            ),
          ),
          med(
            'openstart',
            const MedicineInput(
              name: 'Open ended',
              courseStartDate: '2026-11-01',
            ),
          ),
          med(
            'ended',
            const MedicineInput(
              name: 'Finished',
              courseStartDate: '2026-10-01',
              courseEndDate: '2026-11-14',
            ),
          ),
          med(
            'future',
            const MedicineInput(
              name: 'Starts later',
              courseStartDate: '2026-11-16',
            ),
          ),
          med('undated', const MedicineInput(name: 'Undated active')),
          med(
            'undatedstopped',
            const MedicineInput(
              name: 'Undated stopped',
              status: MedicineStatus.stopped,
            ),
          ),
          med(
            'dosed',
            const MedicineInput(
              name: 'Dosed med',
              courseStartDate: '2026-01-01',
              courseEndDate: '2026-01-31',
            ),
          ),
          med(
            'other',
            const MedicineInput(name: 'Other profile'),
            profile: 'p2',
          ),
        ],
      );
      final titles = [
        for (final e in plan.elements)
          if (e is ReportHeading &&
              e.section == ReportSection.medicines &&
              e.level == 2)
            e.unit.text,
      ];
      expect(titles, [
        'Dosed med',
        'Open ended',
        'Overlapping',
        'Undated active',
      ]);
    });

    test('a medicine shows its fields, course dates and schedule rows', () {
      final plan = planReport(
        medicines: [
          medicineRecord(
            'm1',
            const MedicineInput(
              name: 'Medicine A',
              strength: '650 mg',
              form: MedicineForm.tablet,
              doseAmount: '1 tablet',
              isPrescribed: true,
              prescribedVisitId: 'v1',
              courseStartDate: '2026-11-10',
              courseEndDate: '2026-11-20',
              status: MedicineStatus.active,
              notes: 'With water',
              schedule: [
                ScheduleTimeInput(
                  minute: 480,
                  foodRelation: FoodRelation.afterFood,
                ),
                ScheduleTimeInput(
                  bucket: TimeBucket.night,
                  foodRelation: FoodRelation.beforeFood,
                  amountOverride: '2 tablets',
                ),
              ],
            ),
          ),
        ],
        visitLabels: {'v1': '10 Nov 2026 · City Hospital'},
      );
      final texts = unitTexts(plan);
      expect(texts, contains('Medicine A 650 mg'));
      expect(texts, contains('Form: Tablet'));
      expect(texts, contains('Amount per dose: 1 tablet'));
      expect(texts, contains('Prescribed by a doctor: Yes'));
      expect(
        texts,
        contains('Prescribed at visit: 10 Nov 2026 · City Hospital'),
      );
      expect(texts, contains('Course: 10 Nov 2026 – 20 Nov 2026'));
      expect(texts, contains('Status: Active'));
      expect(texts, contains('Schedule: 8:00 AM · after food'));
      expect(
        texts,
        contains('Schedule: sometime in the night · before food · 2 tablets'),
      );
      expect(texts, contains('Notes: With water'));
    });

    test('the symptoms section lists remedies, relief and custom sections, '
        'and a symptom whose entry falls inside the window', () {
      final records = TimelineRecords(
        symptoms: [
          symptomRecord(
            's1',
            SymptomInput(
              description: 'Headache',
              bodyArea: 'Head',
              severity: 6,
              start: at(reportDay, 11, 0),
              end: at(reportDay, 13, 0),
              notes: 'After a long day',
              remedies: [
                SymptomEntryInput(text: 'Rest', time: at(reportDay, 11, 15)),
                const SymptomEntryInput(text: 'Water'),
              ],
              relief: [
                SymptomEntryInput(
                  text: 'A bit better',
                  time: at(reportDay, 11, 40),
                ),
              ],
              sections: [
                SymptomSectionInput(
                  name: 'Triggers',
                  entries: [
                    SymptomEntryInput(
                      text: 'Bright screen',
                      time: at(reportDay, 10, 50),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Started three days before the window, no end: only its remedy
          // entry is timed inside the window.
          symptomRecord(
            's2',
            SymptomInput(
              description: 'Cough',
              start: at('2026-11-12', 9, 0),
              remedies: [
                SymptomEntryInput(text: 'Honey', time: at(reportDay, 20, 0)),
              ],
            ),
          ),
        ],
      );
      final texts = unitTexts(planReport(records: records));
      expect(texts, contains('Where on the body: Head'));
      expect(texts, contains('Severity: 6 / 10'));
      expect(texts, contains('Noticed at: ~11:00 AM IST'));
      expect(texts, contains('Went away at: ~1:00 PM IST'));
      expect(texts, contains('Remedies taken: Rest · ~11:15 AM IST'));
      expect(texts, contains('Remedies taken: Water'));
      expect(texts, contains('Relief noticed: A bit better · ~11:40 AM IST'));
      expect(texts, contains('Triggers: Bright screen · ~10:50 AM IST'));
      expect(texts, contains('Notes: After a long day'));
      expect(texts, contains('Remedies taken: Honey · ~8:00 PM IST'));
      // The cough began before the window; it still has its own title line.
      expect(texts.where((t) => t.contains('Cough')), isNotEmpty);
    });

    test('an ongoing symptom says so', () {
      final records = TimelineRecords(
        symptoms: [
          symptomRecord(
            's1',
            SymptomInput(
              description: 'Headache',
              start: at(reportDay, 11, 0, live: true),
              isOngoing: true,
            ),
          ),
        ],
      );
      expect(
        unitTexts(planReport(records: records)),
        contains('Status: ongoing'),
      );
    });

    test('a date-only visit time shows "time not known" in its fields', () {
      final records = TimelineRecords(
        visits: [
          visitRecord(
            'v1',
            DoctorVisitInput(
              hospitalName: 'City Hospital',
              start: onDate(reportDay),
            ),
          ),
        ],
      );
      expect(
        unitTexts(planReport(records: records)),
        contains('Visit time: time not known'),
      );
    });
  });
}
