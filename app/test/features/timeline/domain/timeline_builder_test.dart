import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/time/time_bucket.dart';
import 'package:health_journal/features/activities/domain/activity.dart';
import 'package:health_journal/features/doctor_visits/domain/doctor_visit.dart';
import 'package:health_journal/features/food/domain/food_entry.dart';
import 'package:health_journal/features/medicines/domain/dose.dart';
import 'package:health_journal/features/medicines/domain/medicine.dart';
import 'package:health_journal/features/symptoms/domain/symptom.dart';
import 'package:health_journal/features/timeline/domain/timeline_category.dart';
import 'package:health_journal/features/timeline/domain/timeline_item.dart';
import 'package:health_journal/features/timeline/domain/timeline_records.dart';

import 'timeline_test_data.dart';

const _day = '2026-11-15';

void main() {
  group('TimelineBuilder', () {
    test('UT-TL-01 the owner example day comes out in exactly that order', () {
      // Created in the opposite order of their times.
      final records = TimelineRecords(
        activities: [
          activityRecord(
            'wake',
            ActivityInput(type: ActivityType.wakeUp, start: at(_day, 8, 0)),
            createdMs: created(9),
          ),
          activityRecord(
            'bath',
            ActivityInput(type: ActivityType.bathroom, start: at(_day, 8, 20)),
            createdMs: created(7),
          ),
          activityRecord(
            'run',
            ActivityInput(
              type: ActivityType.run,
              start: at(_day, 9, 0),
              end: at(_day, 10, 0),
            ),
            createdMs: created(5),
          ),
          activityRecord(
            'sleep',
            ActivityInput(type: ActivityType.sleep, start: at(_day, 22, 30)),
            createdMs: created(1),
          ),
        ],
        food: [
          foodRecord(
            'coffee',
            FoodEntryInput(
              description: 'Coffee',
              category: FoodCategory.drink,
              start: at(_day, 8, 10),
            ),
            createdMs: created(8),
          ),
          foodRecord(
            'breakfast',
            FoodEntryInput(
              description: 'Breakfast',
              category: FoodCategory.meal,
              start: at(_day, 8, 30),
            ),
            createdMs: created(6),
          ),
          foodRecord(
            'lunch',
            FoodEntryInput(
              description: 'Rice and dal',
              category: FoodCategory.meal,
              start: at(_day, 13, 0),
            ),
            createdMs: created(3),
          ),
        ],
        doses: [
          doseRecord(
            'meds',
            DoseInput(
              start: at(_day, 8, 45),
              items: const [
                DoseItemInput(
                  medicineId: 'm1',
                  amount: '1 tablet',
                  actualFoodRelation: FoodRelation.beforeFood,
                ),
                DoseItemInput(
                  medicineId: 'm2',
                  isSubstitute: true,
                  replacedMedicineIds: ['m3'],
                ),
              ],
            ),
            names: const ['Pan-D 40 mg', 'Calpol 650'],
            replaced: const [
              [],
              [DoseReplaced(medicineId: 'm3', name: 'Dolo 650')],
            ],
            createdMs: created(4),
          ),
        ],
        visits: [
          visitRecord(
            'visit',
            DoctorVisitInput(
              reasonType: VisitReasonType.generalCheckup,
              hospitalName: 'City Hospital',
              doctorName: 'Dr. Test',
              start: at(_day, 15, 0),
            ),
            createdMs: created(2),
          ),
        ],
      );

      final timeline = buildTimeline(records);

      expect(linesOf(timeline, _day), [
        '~8:00 AM IST · Activity: Wake up',
        '~8:10 AM IST · Food/drink: Coffee (Drink)',
        '~8:20 AM IST · Activity: Bathroom',
        '~8:30 AM IST · Food/drink: Breakfast (Meal)',
        '~8:45 AM IST · Medicines: Pan-D 40 mg (1 tablet, before food); '
            'Calpol 650 (instead of: Dolo 650)',
        '~9:00 AM IST · Activity: Run · until ~10:00 AM IST',
        '~1:00 PM IST · Food/drink: Rice and dal (Meal)',
        '~3:00 PM IST · Doctor visit: City Hospital · Dr. Test '
            '(General check-up)',
        '~10:30 PM IST · Activity: Sleep',
      ]);
    });

    test('UT-TL-02 records created in another order are sorted by time', () {
      final records = TimelineRecords(
        food: [
          foodRecord(
            'c',
            FoodEntryInput(description: 'Dinner', start: at(_day, 20, 0)),
            createdMs: created(1),
          ),
          foodRecord(
            'a',
            FoodEntryInput(description: 'Tea', start: at(_day, 8, 0)),
            createdMs: created(3),
          ),
          foodRecord(
            'b',
            FoodEntryInput(description: 'Lunch', start: at(_day, 13, 0)),
            createdMs: created(2),
          ),
        ],
      );

      final lines = linesOf(buildTimeline(records), _day);

      expect(lines, [
        '~8:00 AM IST · Food/drink: Tea',
        '~1:00 PM IST · Food/drink: Lunch',
        '~8:00 PM IST · Food/drink: Dinner',
      ]);
    });

    test('UT-TL-03 a bucket sits at its start with the "sometime in" label; '
        'after a zone change at the converted start with the range', () {
      final records = TimelineRecords(
        food: [
          foodRecord(
            'tea',
            FoodEntryInput(
              description: 'Tea',
              start: inBucket(_day, TimeBucket.morning),
            ),
          ),
          foodRecord(
            'toast',
            FoodEntryInput(description: 'Toast', start: at(_day, 8, 30)),
            createdMs: created(2),
          ),
        ],
      );

      final home = buildTimeline(records);
      expect(linesOf(home, _day), [
        'sometime in the morning · Food/drink: Tea',
        '~8:30 AM IST · Food/drink: Toast',
      ]);

      final abroad = buildTimeline(
        records,
        start: '2026-11-14',
        length: 2,
        zone: newYork,
      );
      expect(linesOf(abroad, '2026-11-14'), [
        'sometime between ~9:30 PM and ~1:29 AM EST (15 Nov) · '
            'Food/drink: Tea',
        '~10:00 PM EST · Food/drink: Toast',
      ]);
      expect(linesOf(abroad, '2026-11-15'), isEmpty);
    });

    test('UT-TL-04 lines with the same time are ordered by type (PD-04), '
        'then by creation time', () {
      final time = at(_day, 8, 0);
      final records = TimelineRecords(
        visits: [
          visitRecord(
            'v',
            DoctorVisitInput(hospitalName: 'City Hospital', start: time),
            createdMs: created(1),
          ),
        ],
        symptoms: [
          symptomRecord(
            's',
            SymptomInput(description: 'Cough', start: time),
            createdMs: created(2),
          ),
        ],
        doses: [doseRecord('d', DoseInput(start: time), createdMs: created(3))],
        food: [
          foodRecord(
            'f1',
            FoodEntryInput(description: 'Tea', start: time),
            createdMs: created(5),
          ),
          foodRecord(
            'f2',
            FoodEntryInput(description: 'Biscuit', start: time),
            createdMs: created(4),
          ),
        ],
        activities: [
          activityRecord(
            'a',
            ActivityInput(type: ActivityType.walk, start: time),
            createdMs: created(6),
          ),
        ],
      );

      final lines = linesOf(buildTimeline(records), _day);

      expect(lines, [
        '~8:00 AM IST · Activity: Walk',
        '~8:00 AM IST · Food/drink: Biscuit',
        '~8:00 AM IST · Food/drink: Tea',
        '~8:00 AM IST · Took medicine (not specified)',
        '~8:00 AM IST · Symptom: Cough',
        '~8:00 AM IST · Doctor visit: City Hospital',
      ]);
    });

    test('UT-TL-05 sleep 23:00 to 07:00 shows "→ next day" and then as '
        'continued', () {
      final records = TimelineRecords(
        activities: [
          activityRecord(
            'sleep',
            ActivityInput(
              type: ActivityType.sleep,
              start: at(_day, 23, 0),
              end: at('2026-11-16', 7, 0),
            ),
          ),
        ],
      );

      final timeline = buildTimeline(records, length: 2);

      expect(linesOf(timeline, _day), [
        '~11:00 PM IST · Activity: Sleep · → next day ~7:00 AM IST',
      ]);
      expect(linesOf(timeline, '2026-11-16'), [
        '(continued) Sleep · until ~7:00 AM IST',
      ]);
      final continued = timeline.days[1].items.single;
      expect(continued.continued, isTrue);
      expect(continued.recordId, 'sleep');
    });

    test('UT-TL-06 a 1-week window has exactly 7 day groups, empty ones '
        'included', () {
      final records = TimelineRecords(
        food: [
          foodRecord(
            'f',
            FoodEntryInput(description: 'Tea', start: at('2026-11-17', 8, 0)),
          ),
        ],
      );

      final timeline = buildTimeline(records, start: '2026-11-15', length: 7);

      expect(timeline.days.map((d) => d.date), [
        '2026-11-15',
        '2026-11-16',
        '2026-11-17',
        '2026-11-18',
        '2026-11-19',
        '2026-11-20',
        '2026-11-21',
      ]);
      expect(timeline.days.where((d) => d.items.isEmpty), hasLength(6));
    });

    test('UT-TL-07 a 30-day window is 30 groups, across a month end', () {
      final timeline = buildTimeline(
        const TimelineRecords(),
        start: '2026-11-15',
        length: 30,
      );

      expect(timeline.days, hasLength(30));
      expect(timeline.days.first.date, '2026-11-15');
      expect(timeline.days.last.date, '2026-12-14');
    });

    test('UT-TL-08 a category filter leaves out the unticked types', () {
      final time = at(_day, 8, 0);
      final records = TimelineRecords(
        visits: [visitRecord('v', DoctorVisitInput(start: time))],
        doses: [doseRecord('d', DoseInput(start: time))],
        food: [foodRecord('f', FoodEntryInput(start: time))],
        activities: [activityRecord('a', ActivityInput(start: time))],
        symptoms: [symptomRecord('s', SymptomInput(start: time))],
      );

      TimelineRecordType only(Set<TimelineCategory> c) =>
          buildTimeline(records, categories: c).items.single.recordType;

      expect(buildTimeline(records).items, hasLength(5));
      expect(
        only({TimelineCategory.doctorVisits}),
        TimelineRecordType.doctorVisit,
      );
      expect(
        only({TimelineCategory.medicines}),
        TimelineRecordType.medicineDose,
      );
      expect(only({TimelineCategory.food}), TimelineRecordType.food);
      expect(only({TimelineCategory.activities}), TimelineRecordType.activity);
      expect(only({TimelineCategory.symptoms}), TimelineRecordType.symptom);
      expect(buildTimeline(records, categories: {}).items, isEmpty);
      final withoutFood = buildTimeline(
        records,
        categories: TimelineCategory.all..remove(TimelineCategory.food),
      );
      expect(withoutFood.items, hasLength(4));
      expect(
        withoutFood.items.any((i) => i.recordType == TimelineRecordType.food),
        isFalse,
      );
    });

    test('UT-TL-09 a symptom gives its start, every timed entry and its end '
        'as separate lines; untimed entries sit inside its own line', () {
      final records = TimelineRecords(
        symptoms: [
          symptomRecord(
            'head',
            SymptomInput(
              description: 'Headache',
              severity: 6,
              start: at(_day, 11, 0),
              end: at(_day, 13, 0),
              remedies: [
                SymptomEntryInput(
                  text: 'breathing exercise',
                  time: at(_day, 11, 15),
                ),
                SymptomEntryInput(text: 'slept', time: at(_day, 12, 0)),
              ],
              relief: [
                SymptomEntryInput(
                  text: 'a little better',
                  time: at(_day, 11, 40),
                ),
                const SymptomEntryInput(text: 'gone mostly'),
              ],
              sections: [
                SymptomSectionInput(
                  name: 'Triggers',
                  entries: [
                    SymptomEntryInput(
                      text: 'bright screen',
                      time: at(_day, 10, 50),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      );

      final timeline = buildTimeline(records);

      expect(linesOf(timeline, _day), [
        '~10:50 AM IST · Triggers: bright screen (for: Headache)',
        '~11:00 AM IST · Symptom: Headache (severity 6) · '
            'Relief: gone mostly',
        '~11:15 AM IST · Symptom remedy: breathing exercise '
            '(for: Headache)',
        '~11:40 AM IST · Symptom relief: a little better (for: Headache)',
        '~12:00 PM IST · Symptom remedy: slept (for: Headache)',
        '~1:00 PM IST · Headache went away',
      ]);
      expect(timeline.items.map((i) => i.recordType), [
        TimelineRecordType.symptomCustom,
        TimelineRecordType.symptom,
        TimelineRecordType.symptomRemedy,
        TimelineRecordType.symptomRelief,
        TimelineRecordType.symptomRemedy,
        TimelineRecordType.symptomEnd,
      ]);
      expect(timeline.items.every((i) => i.recordId == 'head'), isTrue);
    });

    test('UT-TL-11 records made in other zones are grouped and sorted in the '
        'display zone, by instant', () {
      final records = TimelineRecords(
        food: [
          foodRecord(
            'ist',
            FoodEntryInput(description: 'Tea', start: at(_day, 8, 0)),
          ),
          foodRecord(
            'est',
            FoodEntryInput(
              description: 'Dinner',
              start: at('2026-11-14', 22, 0, zone: newYork),
            ),
            createdMs: created(2),
          ),
          foodRecord(
            'late',
            FoodEntryInput(description: 'Snack', start: at(_day, 22, 0)),
            createdMs: created(3),
          ),
        ],
      );

      final timeline = buildTimeline(records, zone: london);

      // 8:00 IST = 02:30 UTC; 22:00 EST on 14 Nov = 03:00 UTC on 15 Nov.
      expect(linesOf(timeline, _day), [
        '~2:30 AM GMT · Food/drink: Tea',
        '~3:00 AM GMT · Food/drink: Dinner',
        '~4:30 PM GMT · Food/drink: Snack',
      ]);
    });

    test('UT-TL-12 a running record shows "ongoing" and no end', () {
      final records = TimelineRecords(
        activities: [
          activityRecord(
            'run',
            ActivityInput(
              type: ActivityType.run,
              start: at(_day, 6, 2, live: true),
              isOngoing: true,
            ),
          ),
        ],
        symptoms: [
          symptomRecord(
            'head',
            SymptomInput(
              description: 'Headache',
              start: at(_day, 7, 0, live: true),
              isOngoing: true,
            ),
          ),
        ],
      );

      final timeline = buildTimeline(records);

      expect(linesOf(timeline, _day), [
        '~6:02 AM IST · Activity: Run · ongoing',
        '~7:00 AM IST · Symptom: Headache · ongoing',
      ]);
      expect(timeline.items.every((i) => i.isOngoing), isTrue);
      expect(timeline.items.every((i) => i.until == null), isTrue);
    });

    test('UT-TL-13 a dose line shows items, amounts, food relation and '
        '"instead of" text', () {
      final records = TimelineRecords(
        doses: [
          doseRecord(
            'd1',
            DoseInput(
              start: at(_day, 9, 0),
              items: const [
                DoseItemInput(
                  medicineId: 'm1',
                  amount: '5 ml',
                  actualFoodRelation: FoodRelation.afterFood,
                  isSubstitute: true,
                  replacedMedicineIds: ['m2'],
                ),
                DoseItemInput(isSubstitute: true),
                DoseItemInput(amount: '1'),
              ],
            ),
            names: const ['Syrup X 100 mg', null, null],
            replaced: const [
              [
                DoseReplaced(medicineId: 'm2', name: 'Syrup Y'),
                DoseReplaced(name: 'Syrup Z'),
              ],
              [],
              [],
            ],
            createdMs: created(1),
          ),
          doseRecord('d2', DoseInput(start: at(_day, 10, 0))),
        ],
      );

      expect(linesOf(buildTimeline(records), _day), [
        '~9:00 AM IST · Medicines: Syrup X 100 mg (5 ml, after food, '
            'instead of: Syrup Y, Syrup Z (deleted)); '
            'Medicine not specified (substitute); '
            'Medicine not specified (1)',
        '~10:00 AM IST · Took medicine (not specified)',
      ]);
    });

    test('UT-TL-14 only the records of the selected profile are used', () {
      final records = TimelineRecords(
        food: [
          foodRecord(
            'a',
            FoodEntryInput(description: 'Tea', start: at(_day, 8, 0)),
          ),
          foodRecord(
            'b',
            FoodEntryInput(description: 'Coffee', start: at(_day, 9, 0)),
            profile: 'p2',
          ),
        ],
        symptoms: [
          symptomRecord(
            'c',
            SymptomInput(description: 'Cough', start: at(_day, 10, 0)),
            profile: 'p2',
          ),
        ],
      );

      expect(linesOf(buildTimeline(records), _day), [
        '~8:00 AM IST · Food/drink: Tea',
      ]);
      expect(linesOf(buildTimeline(records, profile: 'p2'), _day), [
        '~9:00 AM IST · Food/drink: Coffee',
        '~10:00 AM IST · Symptom: Cough',
      ]);
    });

    test('UT-TL-16 a date-only record sits in the top block of its date, '
        '"time not known"', () {
      final records = TimelineRecords(
        food: [
          foodRecord(
            'timed',
            FoodEntryInput(description: 'Lunch', start: at(_day, 13, 0)),
            createdMs: created(1),
          ),
          foodRecord(
            'tea',
            FoodEntryInput(description: 'Tea', start: onDate(_day)),
            createdMs: created(9),
          ),
        ],
      );

      final timeline = buildTimeline(records);

      expect(linesOf(timeline, _day), [
        'time not known · Food/drink: Tea',
        '~1:00 PM IST · Food/drink: Lunch',
      ]);
      expect(
        timeline.days.single.items.first.placement,
        TimelinePlacement.dateOnly,
      );
    });

    test('UT-TL-17 a record with no times sits in the top block of the day '
        'it was created, "Recorded at …"', () {
      // 10:12 UTC on 15 Nov = 3:42 PM IST.
      final madeAt = DateTime.utc(2026, 11, 15, 10, 12).millisecondsSinceEpoch;
      final records = TimelineRecords(
        food: [
          foodRecord(
            'timed',
            FoodEntryInput(description: 'Lunch', start: at(_day, 13, 0)),
          ),
          foodRecord(
            'biscuits',
            const FoodEntryInput(description: 'Biscuits'),
            createdMs: madeAt,
          ),
          foodRecord('empty', const FoodEntryInput(), createdMs: madeAt + 1),
        ],
      );

      final timeline = buildTimeline(records);

      expect(linesOf(timeline, _day), [
        'Recorded at 3:42 PM IST · Food/drink: Biscuits',
        'Recorded at 3:42 PM IST · Food/drink (not specified)',
        '~1:00 PM IST · Food/drink: Lunch',
      ]);
      expect(
        timeline.days.single.items.first.placement,
        TimelinePlacement.untimed,
      );
    });

    test('UT-TL-18 an end-only record sits at its end with "(start not '
        'recorded)"; a start-only record shows no end', () {
      final records = TimelineRecords(
        symptoms: [
          symptomRecord(
            'head',
            SymptomInput(description: 'Headache', end: at(_day, 16, 0)),
          ),
          symptomRecord(
            'cough',
            SymptomInput(description: 'Cough', start: at(_day, 11, 0)),
          ),
        ],
        activities: [
          activityRecord(
            'sleep',
            ActivityInput(type: ActivityType.sleep, end: at(_day, 7, 0)),
          ),
          activityRecord(
            'walk',
            ActivityInput(type: ActivityType.walk, start: at(_day, 18, 0)),
          ),
        ],
      );

      final timeline = buildTimeline(records);

      expect(linesOf(timeline, _day), [
        '~7:00 AM IST · Activity: Sleep (start not recorded)',
        '~11:00 AM IST · Symptom: Cough',
        '~4:00 PM IST · Headache went away (start not recorded)',
        '~6:00 PM IST · Activity: Walk',
      ]);
      final endOnly = timeline.items.where((i) => i.endOnly);
      expect(endOnly, hasLength(2));
      expect(endOnly.every((i) => i.at!.sortUtcMs != null), isTrue);
    });

    test('UT-TL-19 the top block holds date-only and untimed lines together '
        'by creation time, then continued lines, then timed lines', () {
      final madeAt = DateTime.utc(2026, 11, 16, 3, 0).millisecondsSinceEpoch;
      final records = TimelineRecords(
        activities: [
          activityRecord(
            'sleep',
            ActivityInput(
              type: ActivityType.sleep,
              start: at(_day, 23, 0),
              end: at('2026-11-16', 7, 0),
            ),
          ),
        ],
        food: [
          foodRecord(
            'timed',
            FoodEntryInput(description: 'Tea', start: at('2026-11-16', 6, 0)),
          ),
          foodRecord(
            'untimed',
            const FoodEntryInput(description: 'Untimed'),
            createdMs: madeAt + 2000,
          ),
          foodRecord(
            'dateonly',
            FoodEntryInput(
              description: 'Date only',
              start: onDate('2026-11-16'),
            ),
            createdMs: madeAt + 1000,
          ),
        ],
      );

      final timeline = buildTimeline(records, length: 2);

      expect(linesOf(timeline, '2026-11-16'), [
        'time not known · Food/drink: Date only',
        'Recorded at 8:30 AM IST · Food/drink: Untimed',
        '(continued) Sleep · until ~7:00 AM IST',
        '~6:00 AM IST · Food/drink: Tea',
      ]);
    });

    test('UT-TL-20 after a zone change 8:00 AM IST on 15 Nov shows on 14 Nov '
        'at ~9:30 PM EST; the stored time is unchanged', () {
      final stored = at(_day, 8, 0);
      final records = TimelineRecords(
        activities: [
          activityRecord(
            'walk',
            ActivityInput(type: ActivityType.walk, start: stored),
          ),
        ],
      );

      final abroad = buildTimeline(
        records,
        start: '2026-11-14',
        length: 2,
        zone: newYork,
      );
      expect(linesOf(abroad, '2026-11-14'), ['~9:30 PM EST · Activity: Walk']);
      expect(linesOf(abroad, '2026-11-15'), isEmpty);
      expect(abroad.days.first.items.single.at, stored);

      final home = buildTimeline(records, start: '2026-11-14', length: 2);
      expect(linesOf(home, '2026-11-15'), ['~8:00 AM IST · Activity: Walk']);
    });

    test('UT-TL-21 an untimed record created 23:50 IST on 15 Nov shows on '
        '15 Nov in IST and at 1:20 PM on 15 Nov in New York', () {
      // 23:50 IST = 18:20 UTC.
      final madeAt = DateTime.utc(2026, 11, 15, 18, 20).millisecondsSinceEpoch;
      final records = TimelineRecords(
        food: [
          foodRecord(
            'f',
            const FoodEntryInput(description: 'Biscuits'),
            createdMs: madeAt,
          ),
        ],
      );

      expect(linesOf(buildTimeline(records), _day), [
        'Recorded at 11:50 PM IST · Food/drink: Biscuits',
      ]);
      expect(linesOf(buildTimeline(records, zone: newYork), _day), [
        'Recorded at 1:20 PM EST · Food/drink: Biscuits',
      ]);
    });
  });
}
