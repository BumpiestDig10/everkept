import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/features/attachments/data/attachments_repository.dart';
import 'package:health_journal/features/doctor_visits/data/doctor_visits_repository.dart';
import 'package:health_journal/features/doctor_visits/domain/doctor_visit.dart';
import 'package:health_journal/features/food/data/food_repository.dart';
import 'package:health_journal/features/food/domain/food_entry.dart';
import 'package:health_journal/features/timeline/domain/timeline_records.dart';

import '../../../core/db/seed.dart';
import '../../../core/db/test_db.dart';
import 'timeline_test_data.dart';

const _day = '2026-11-15';

void main() {
  late TestDb t;
  late DriftFoodRepository food;
  late DriftDoctorVisitsRepository visits;
  final clock = FakeClock(DateTime.utc(2026, 11, 15, 12));

  setUp(() async {
    t = await TestDb.create();
    await addProfile(t.db, 'p1');
    food = DriftFoodRepository(
      t.db,
      clock,
      DriftAttachmentsRepository(t.db, clock),
    );
    visits = DriftDoctorVisitsRepository(
      t.db,
      clock,
      DriftAttachmentsRepository(t.db, clock),
    );
  });
  tearDown(() => t.dispose());

  /// The records the way the timeline will load them: through the
  /// repositories' `listInWindow`, with a wide window around [_day].
  Future<TimelineRecords> load() async {
    final from = DateTime.utc(2026, 11, 8).millisecondsSinceEpoch;
    final to = DateTime.utc(2026, 11, 23).millisecondsSinceEpoch;
    return TimelineRecords(
      food: await food.listInWindow(
        'p1',
        fromUtcMs: from,
        toUtcMs: to,
        fromDate: '2026-11-08',
        toDate: '2026-11-22',
      ),
      visits: await visits.listInWindow(
        'p1',
        fromUtcMs: from,
        toUtcMs: to,
        fromDate: '2026-11-08',
        toDate: '2026-11-22',
      ),
    );
  }

  test('UT-TL-10 deleted records and the records of a deleted profile are '
      'left out', () async {
    final keptId = await food.create(
      'p1',
      FoodEntryInput(description: 'Tea', start: at(_day, 8, 0)),
    );
    final goneFood = await food.create(
      'p1',
      FoodEntryInput(description: 'Coffee', start: at(_day, 9, 0)),
    );
    final goneVisit = await visits.create(
      'p1',
      DoctorVisitInput(hospitalName: 'City Hospital', start: at(_day, 10, 0)),
    );
    expect(
      linesOf(buildTimeline(await load()), _day),
      hasLength(3),
      reason: 'all three are there before anything is deleted',
    );

    await food.softDelete(goneFood);
    await visits.softDelete(goneVisit);

    final timeline = buildTimeline(await load());
    expect(linesOf(timeline, _day), ['~8:00 AM IST · Food/drink: Tea']);
    expect(timeline.items.single.recordId, keptId);

    await t.db.profilesDao.softDelete('p1', clock.now().millisecondsSinceEpoch);

    expect(buildTimeline(await load()).items, isEmpty);
  });
}
