import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/core/time/time_bucket.dart';
import 'package:health_journal/features/attachments/data/attachments_repository.dart';
import 'package:health_journal/features/medicines/data/medicines_repository.dart';
import 'package:health_journal/features/medicines/domain/medicine.dart';
import 'package:health_journal/features/medicines/domain/medicine_rules.dart';

import '../../../core/db/seed.dart';
import '../../../core/db/test_db.dart';

void main() {
  late TestDb t;
  late DriftMedicinesRepository meds;
  final clock = FakeClock(DateTime.utc(2026, 11, 18, 12));

  setUp(() async {
    t = await TestDb.create();
    await addProfile(t.db, 'p1');
    meds = DriftMedicinesRepository(
      t.db,
      clock,
      DriftAttachmentsRepository(t.db, clock),
    );
  });
  tearDown(() => t.dispose());

  Future<List<String>> scheduleIds(String medicineId) async => [
    for (final r in await t.db.medicinesDao.scheduleOf(medicineId)) r.id,
  ];

  Future<List<String>> reminderTimeIds() async => [
    for (final r in await t.db.select(t.db.reminders).get())
      if (r.scheduleTimeId != null) r.scheduleTimeId!,
  ];

  Future<MedicineInput> inputOf(String id) async =>
      (await meds.byId(id))!.content;

  MedicineInput withSchedule(
    MedicineInput base,
    List<ScheduleTimeInput> schedule, {
    String? name,
    String? notes,
  }) => MedicineInput(
    name: name ?? base.name,
    strength: base.strength,
    notes: notes ?? base.notes,
    schedule: schedule,
  );

  test('UT-REPO-12 editing only the notes or the name keeps every row id and '
      'every reminder', () async {
    final id = await meds.create(
      'p1',
      const MedicineInput(
        name: 'A',
        schedule: [
          ScheduleTimeInput(minute: 480, remind: true),
          ScheduleTimeInput(minute: 1200, remind: true),
        ],
      ),
    );
    final before = await scheduleIds(id);
    final remindersBefore = await reminderTimeIds();
    expect(remindersBefore.toSet(), before.toSet());

    final loaded = await inputOf(id);
    expect(loaded.schedule.map((r) => r.remind), [true, true]);
    await meds.update(id, withSchedule(loaded, loaded.schedule, notes: 'n'));
    await meds.update(id, withSchedule(loaded, loaded.schedule, name: 'B'));
    expect(await scheduleIds(id), before);
    expect((await reminderTimeIds()).toSet(), before.toSet());
    expect(await t.db.select(t.db.reminders).get(), hasLength(2));
  });

  test(
    'UT-REPO-12 changing a row\'s clock time keeps its id and reminder',
    () async {
      final id = await meds.create(
        'p1',
        const MedicineInput(
          schedule: [ScheduleTimeInput(minute: 480, remind: true)],
        ),
      );
      final before = await scheduleIds(id);
      final loaded = await inputOf(id);
      await meds.update(
        id,
        withSchedule(loaded, [
          ScheduleTimeInput(
            id: loaded.schedule.single.id,
            minute: 540,
            remind: true,
          ),
        ]),
      );
      expect(await scheduleIds(id), before);
      expect(await reminderTimeIds(), before);
      expect((await inputOf(id)).schedule.single.minute, 540);
    },
  );

  test('UT-REPO-12 a removed row\'s reminder is deleted; a row changed to a '
      'time of day keeps it, one changed to no time loses it', () async {
    final id = await meds.create(
      'p1',
      const MedicineInput(
        schedule: [
          ScheduleTimeInput(minute: 480, remind: true),
          ScheduleTimeInput(minute: 600, remind: true),
          ScheduleTimeInput(minute: 900, remind: true),
        ],
      ),
    );
    final rows = (await inputOf(id)).schedule;
    final keep = rows[0];
    await meds.update(
      id,
      MedicineInput(
        schedule: [
          ScheduleTimeInput(id: keep.id, minute: 480, remind: true),
          ScheduleTimeInput(
            id: rows[1].id,
            bucket: TimeBucket.evening,
            remind: true,
          ),
          // the third row is removed
        ],
      ),
    );
    final left = await scheduleIds(id);
    expect(left, hasLength(2));
    expect((await reminderTimeIds()).toSet(), {keep.id, rows[1].id});
    // To "not set": the row keeps only a food relation.
    await meds.update(
      id,
      MedicineInput(
        schedule: [
          ScheduleTimeInput(id: keep.id, foodRelation: FoodRelation.afterFood),
        ],
      ),
    );
    expect(await reminderTimeIds(), isEmpty);
    expect(await scheduleIds(id), [keep.id]);
    // A time of day can have a reminder; saving one with no time is refused.
    await meds.update(
      id,
      MedicineInput(
        schedule: [
          ScheduleTimeInput(
            id: keep.id,
            bucket: TimeBucket.lateNight,
            remind: true,
          ),
        ],
      ),
    );
    expect(await reminderTimeIds(), [keep.id]);
  });

  test('UT-REPO-12 Remind me creates one reminder per row, a second save no '
      'duplicate; off sets enabled to 0 and on again to 1', () async {
    final id = await meds.create(
      'p1',
      const MedicineInput(schedule: [ScheduleTimeInput(minute: 480)]),
    );
    expect(await reminderTimeIds(), isEmpty); // Remind me was off

    Future<void> save(bool remind) async {
      final row = (await inputOf(id)).schedule.single;
      await meds.update(
        id,
        MedicineInput(
          schedule: [
            ScheduleTimeInput(id: row.id, minute: 480, remind: remind),
          ],
        ),
      );
    }

    await save(true);
    await save(true);
    var reminders = await t.db.select(t.db.reminders).get();
    expect(reminders, hasLength(1));
    expect(reminders.single.reminderType, 'medicine');
    expect(reminders.single.weekdaysMask, 127);
    expect(reminders.single.profileId, 'p1');
    expect(reminders.single.enabled, isTrue);
    expect((await inputOf(id)).schedule.single.remind, isTrue);

    await save(false);
    reminders = await t.db.select(t.db.reminders).get();
    expect(reminders.single.enabled, isFalse);
    expect((await inputOf(id)).schedule.single.remind, isFalse);

    await save(true);
    reminders = await t.db.select(t.db.reminders).get();
    expect(reminders, hasLength(1));
    expect(reminders.single.enabled, isTrue);
  });

  test('UT-REPO-12 Remind me on a row with no time is refused; a time of day '
      'is accepted', () {
    final check = MedicineRules.check(
      const MedicineInput(
        schedule: [
          ScheduleTimeInput(foodRelation: FoodRelation.afterFood, remind: true),
        ],
      ),
    );
    expect(check.isValid, isFalse);
    expect(
      MedicineRules.check(
        const MedicineInput(
          schedule: [
            ScheduleTimeInput(bucket: TimeBucket.morning, remind: true),
          ],
        ),
      ).isValid,
      isTrue,
    );
    expect(
      MedicineRules.check(
        const MedicineInput(
          schedule: [ScheduleTimeInput(minute: 480, remind: true)],
        ),
      ).isValid,
      isTrue,
    );
  });

  test('UT-REPO-12 it all happens in one transaction: a failure leaves the '
      'schedule and the reminders as before', () async {
    final id = await meds.create(
      'p1',
      const MedicineInput(
        schedule: [ScheduleTimeInput(minute: 480, remind: true)],
      ),
    );
    final before = await scheduleIds(id);
    // The first row is changed, then the second one fails its CHECK
    // (minute 1440): the first change must be rolled back too.
    final first = (await inputOf(id)).schedule.single;
    await expectLater(
      meds.update(
        id,
        MedicineInput(
          schedule: [
            ScheduleTimeInput(id: first.id, minute: 999),
            const ScheduleTimeInput(minute: 1440, remind: true),
          ],
        ),
      ),
      throwsA(anything),
    );
    expect(await scheduleIds(id), before);
    expect((await t.db.medicinesDao.scheduleOf(id)).single.minute, 480);
    expect(await reminderTimeIds(), before);
    expect((await t.db.select(t.db.reminders).get()).single.enabled, isTrue);
  });
}
