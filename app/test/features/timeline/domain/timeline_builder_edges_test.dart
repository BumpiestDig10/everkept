import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/features/activities/domain/activity.dart';
import 'package:health_journal/features/food/domain/food_entry.dart';
import 'package:health_journal/features/symptoms/domain/symptom.dart';
import 'package:health_journal/features/timeline/domain/timeline_builder.dart';
import 'package:health_journal/features/timeline/domain/timeline_category.dart';
import 'package:health_journal/features/timeline/domain/timeline_records.dart';

import 'english_timeline_texts.dart';
import 'timeline_test_data.dart';

const _day = '2026-11-15';

void main() {
  group('TimelineBuilder edges (defaults of P6-T1, see PROGRESS.md)', () {
    test('a date-only start with a clock end sits in the top block of the '
        'start date and shows its end', () {
      final records = TimelineRecords(
        food: [
          foodRecord(
            'f',
            FoodEntryInput(
              description: 'Tea',
              start: onDate(_day),
              end: at(_day, 16, 0),
            ),
          ),
        ],
      );

      expect(linesOf(buildTimeline(records), _day), [
        'time not known · Food/drink: Tea · until ~4:00 PM IST',
      ]);
    });

    test('EC-TIME-05 a symptom that began before the window shows a '
        'continued line on every day up to its end, and no more', () {
      final records = TimelineRecords(
        symptoms: [
          symptomRecord(
            's',
            SymptomInput(
              description: 'Headache',
              start: at('2026-09-15', 8, 0),
              end: at('2026-11-17', 10, 0),
            ),
          ),
        ],
      );

      final timeline = buildTimeline(records, length: 7);

      expect(linesOf(timeline, '2026-11-15'), [
        '(continued) Headache · until ~10:00 AM IST (17 Nov)',
      ]);
      expect(linesOf(timeline, '2026-11-16'), [
        '(continued) Headache · until ~10:00 AM IST (17 Nov)',
      ]);
      expect(linesOf(timeline, '2026-11-17'), [
        '(continued) Headache · until ~10:00 AM IST',
        '~10:00 AM IST · Headache went away',
      ]);
      expect(linesOf(timeline, '2026-11-18'), isEmpty);
    });

    test('an end two or more days later reads "→ time (date)" and is '
        'continued on each day', () {
      final records = TimelineRecords(
        food: [
          foodRecord(
            'f',
            FoodEntryInput(
              description: 'Dinner',
              start: at(_day, 22, 0),
              end: at('2026-11-17', 7, 0),
            ),
          ),
        ],
      );

      final timeline = buildTimeline(records, length: 3);

      expect(linesOf(timeline, _day), [
        '~10:00 PM IST · Food/drink: Dinner · → ~7:00 AM IST (17 Nov)',
      ]);
      expect(linesOf(timeline, '2026-11-16'), [
        '(continued) Dinner · until ~7:00 AM IST (17 Nov)',
      ]);
      expect(linesOf(timeline, '2026-11-17'), [
        '(continued) Dinner · until ~7:00 AM IST',
      ]);
    });

    test('the 24-hour setting reaches every time label', () {
      final records = TimelineRecords(
        activities: [
          activityRecord(
            'w',
            ActivityInput(
              type: ActivityType.walk,
              start: at(_day, 8, 0),
              end: at(_day, 9, 5),
            ),
          ),
        ],
      );

      expect(linesOf(buildTimeline(records, use24Hour: true), _day), [
        '~08:00 IST · Activity: Walk · until ~09:05 IST',
      ]);
    });

    test('a symptom entry with only a date, or no time, is listed inside the '
        'symptom line; an entry with only a time says "(no description)"', () {
      final records = TimelineRecords(
        symptoms: [
          symptomRecord(
            's',
            SymptomInput(
              description: 'Cough',
              bodyArea: 'chest',
              start: at(_day, 9, 0),
              remedies: [
                SymptomEntryInput(text: 'steam', time: onDate(_day)),
                const SymptomEntryInput(text: 'honey'),
              ],
              sections: [
                const SymptomSectionInput(
                  entries: [SymptomEntryInput(text: 'cold air')],
                ),
              ],
            ),
          ),
          symptomRecord(
            't',
            SymptomInput(
              start: at(_day, 10, 0),
              relief: [SymptomEntryInput(time: at(_day, 10, 30))],
            ),
            createdMs: created(2),
          ),
        ],
      );

      expect(linesOf(buildTimeline(records), _day), [
        '~9:00 AM IST · Symptom: Cough (chest) · '
            'Remedies: steam, honey; Untitled section: cold air',
        '~10:00 AM IST · Symptom (not described)',
        '~10:30 AM IST · Symptom relief: (no description)',
      ]);
    });

    test('lines outside the window are dropped', () {
      final records = TimelineRecords(
        food: [
          foodRecord(
            'before',
            FoodEntryInput(description: 'Old', start: at('2026-11-14', 8, 0)),
          ),
          foodRecord(
            'after',
            FoodEntryInput(
              description: 'Future',
              start: at('2026-11-16', 8, 0),
            ),
          ),
        ],
      );

      expect(buildTimeline(records).items, isEmpty);
    });

    test('a window shorter than 1 day is refused', () {
      expect(
        () => TimelineBuilder(texts: const EnglishTimelineTexts()).build(
          records: const TimelineRecords(),
          profileId: 'p1',
          startDate: _day,
          lengthDays: 0,
          categories: TimelineCategory.all,
          displayZone: ist,
        ),
        throwsArgumentError,
      );
    });
  });
}
