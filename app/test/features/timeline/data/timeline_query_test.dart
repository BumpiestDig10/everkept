import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/features/activities/data/activities_repository.dart';
import 'package:health_journal/features/activities/domain/activity.dart';
import 'package:health_journal/features/attachments/data/attachments_repository.dart';
import 'package:health_journal/features/doctor_visits/data/doctor_visits_repository.dart';
import 'package:health_journal/features/food/data/food_repository.dart';
import 'package:health_journal/features/food/domain/food_entry.dart';
import 'package:health_journal/features/medicines/data/doses_repository.dart';
import 'package:health_journal/features/symptoms/data/symptoms_repository.dart';
import 'package:health_journal/features/symptoms/domain/symptom.dart';
import 'package:health_journal/features/timeline/data/timeline_query.dart';
import 'package:health_journal/features/timeline/domain/timeline_builder.dart';
import 'package:health_journal/features/timeline/domain/timeline_category.dart';
import 'package:health_journal/features/timeline/domain/timeline_records.dart';
import 'package:health_journal/features/timeline/domain/timeline_window.dart';

import '../../../core/db/seed.dart';
import '../../../core/db/test_db.dart';
import '../domain/english_timeline_texts.dart';
import '../domain/timeline_test_data.dart';

void main() {
  group('timelineWindow', () {
    test('the first and last display-zone dates and the instants of the '
        'first 00:00 and the day after the last 00:00 minus 1 ms', () {
      final w = timelineWindow('2026-11-15', 7, ist);

      expect(w.fromDate, '2026-11-15');
      expect(w.toDate, '2026-11-21');
      // 00:00 IST on 15 Nov = 18:30 UTC on 14 Nov.
      expect(
        w.fromUtcMs,
        DateTime.utc(2026, 11, 14, 18, 30).millisecondsSinceEpoch,
      );
      expect(
        w.toUtcMs,
        DateTime.utc(2026, 11, 21, 18, 30).millisecondsSinceEpoch - 1,
      );
    });

    test('a window across a time change is computed on dates, not '
        'milliseconds (EC-TIME-11)', () {
      // New York falls back on 1 Nov 2026: the day is 25 hours long.
      final w = timelineWindow('2026-11-01', 1, newYork);

      expect(w.fromDate, '2026-11-01');
      expect(w.toDate, '2026-11-01');
      expect(w.fromUtcMs, DateTime.utc(2026, 11, 1, 4).millisecondsSinceEpoch);
      expect(
        w.toUtcMs,
        DateTime.utc(2026, 11, 2, 5).millisecondsSinceEpoch - 1,
      );
    });
  });

  group('TimelineQuery', () {
    late TestDb t;
    late TimelineQuery query;
    late DriftFoodRepository food;
    late DriftSymptomsRepository symptoms;
    late DriftActivitiesRepository activities;
    final clock = FakeClock(DateTime.utc(2026, 11, 15, 12));

    setUp(() async {
      t = await TestDb.create();
      await addProfile(t.db, 'p1');
      await addProfile(t.db, 'p2', name: 'Other Person');
      final att = DriftAttachmentsRepository(t.db, clock);
      food = DriftFoodRepository(t.db, clock, att);
      symptoms = DriftSymptomsRepository(t.db, clock, att);
      activities = DriftActivitiesRepository(t.db, clock, att);
      query = TimelineQuery(
        t.db,
        visits: DriftDoctorVisitsRepository(t.db, clock, att),
        doses: DriftDosesRepository(t.db, clock, att),
        food: food,
        activities: activities,
        symptoms: symptoms,
      );
    });
    tearDown(() => t.dispose());

    Future<List<String>> lines(
      int length, {
      Set<TimelineCategory>? categories,
      String start = '2026-11-15',
      String profile = 'p1',
    }) async {
      final timeline = await query.run(
        profileId: profile,
        startDate: start,
        lengthDays: length,
        categories: categories ?? TimelineCategory.all,
        displayZone: ist,
        texts: const EnglishTimelineTexts(),
      );
      return [for (final item in timeline.items) item.line];
    }

    test('loads the window of the profile, including a symptom that began '
        'earlier and a record that runs into the window', () async {
      await food.create(
        'p1',
        FoodEntryInput(description: 'Tea', start: at('2026-11-15', 8, 0)),
      );
      await food.create(
        'p1',
        FoodEntryInput(description: 'Far away', start: at('2026-10-01', 8, 0)),
      );
      await food.create(
        'p2',
        FoodEntryInput(description: 'Other', start: at('2026-11-15', 9, 0)),
      );
      await activities.create(
        'p1',
        ActivityInput(
          type: ActivityType.sleep,
          start: at('2026-11-14', 23, 0),
          end: at('2026-11-15', 7, 0),
        ),
      );
      await symptoms.create(
        'p1',
        SymptomInput(
          description: 'Cough',
          start: at('2026-11-10', 9, 0),
          remedies: [
            SymptomEntryInput(text: 'honey', time: at('2026-11-15', 11, 0)),
          ],
        ),
      );

      expect(await lines(1), [
        '(continued) Sleep · until ~7:00 AM IST',
        '~8:00 AM IST · Food/drink: Tea',
        '~11:00 AM IST · Symptom remedy: honey (for: Cough)',
      ]);
    });

    test('reads only the ticked categories', () async {
      await food.create(
        'p1',
        FoodEntryInput(description: 'Tea', start: at('2026-11-15', 8, 0)),
      );
      await activities.create(
        'p1',
        ActivityInput(type: ActivityType.walk, start: at('2026-11-15', 9, 0)),
      );

      expect(await lines(1, categories: {TimelineCategory.food}), [
        '~8:00 AM IST · Food/drink: Tea',
      ]);
    });

    test('a 30-day window is built in the background and gives the same '
        'lines as building it directly', () async {
      await food.create(
        'p1',
        FoodEntryInput(description: 'Tea', start: at('2026-11-20', 8, 0)),
      );
      await food.create(
        'p1',
        FoodEntryInput(description: 'Lunch', start: at('2026-12-10', 13, 0)),
      );

      final viaQuery = await lines(30);
      final records = await query.load(
        profileId: 'p1',
        startDate: '2026-11-15',
        lengthDays: 30,
        categories: TimelineCategory.all,
        displayZone: ist,
      );
      final direct = buildTimeline(records, length: 30);

      expect(viaQuery, [for (final i in direct.items) i.line]);
      expect(viaQuery, hasLength(2));
    });
  });

  test('UT-TL-15 30 days x 40 items a day build in under 500 ms', () {
    final food = [
      for (var d = 0; d < 30; d++)
        for (var n = 0; n < 40; n++)
          foodRecord(
            'f-$d-$n',
            FoodEntryInput(
              description: 'Item $n',
              start: at(
                '2026-11-${(15 + d % 15).toString().padLeft(2, '0')}',
                n % 24,
                n,
              ),
            ),
            createdMs: created(d * 40 + n),
          ),
    ];
    final builder = TimelineBuilder(texts: const EnglishTimelineTexts());
    final records = TimelineRecords(food: food);
    final watch = Stopwatch()..start();

    final timeline = builder.build(
      records: records,
      profileId: 'p1',
      startDate: '2026-11-15',
      lengthDays: 30,
      categories: TimelineCategory.all,
      displayZone: ist,
    );

    watch.stop();
    expect(timeline.days, hasLength(30));
    expect(timeline.items.length, greaterThan(1000));
    expect(watch.elapsedMilliseconds, lessThan(500));
  });
}
