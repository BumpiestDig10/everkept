import 'package:drift/drift.dart' show Variable;
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/notifications/notification_gateway.dart';
import 'package:health_journal/core/notifications/notification_payload.dart';
import 'package:health_journal/core/notifications/notification_texts.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/core/time/time_bucket.dart';
import 'package:health_journal/core/time/zone_ref.dart';
import 'package:health_journal/features/reminders/data/reminder_scheduler.dart';
import 'package:health_journal/features/reminders/data/reminders_repository.dart';
import 'package:health_journal/features/reminders/domain/reminder_models.dart';
import 'package:health_journal/l10n/app_localizations.dart';

import '../../core/db/seed.dart';
import '../../core/db/test_db.dart';
import '../../helpers/fake_notification_gateway.dart';

void main() {
  late TestDb t;
  late FakeNotificationGateway gateway;
  late FakeClock clock;
  late ReminderScheduler scheduler;
  late RemindersRepository repo;
  var zone = ZoneRef.iana('Asia/Kolkata');
  final texts = NotificationTexts.from(
    lookupAppLocalizations(const Locale('en')),
  );

  // 7:00 AM on 18 Nov 2026 in Asia/Kolkata.
  final sevenAm = DateTime.utc(2026, 11, 18, 1, 30);

  setUp(() async {
    zone = ZoneRef.iana('Asia/Kolkata');
    clock = FakeClock(sevenAm);
    t = await TestDb.create();
    await addProfile(t.db, 'p1');
    gateway = FakeNotificationGateway();
    scheduler = ReminderScheduler(
      db: t.db,
      gateway: gateway,
      clock: clock,
      zone: () async => zone,
      texts: texts,
    );
    repo = RemindersRepository(t.db, clock, scheduler);
  });
  tearDown(() => t.dispose());

  Future<String> addMedicineTime({
    required String id,
    int? minute = 480,
    String? bucket,
    String status = 'active',
  }) async {
    await t.db.customStatement(
      'INSERT OR IGNORE INTO medicines (id, profile_id, created_utc_ms, '
      "updated_utc_ms, name, strength, status) VALUES ('m1', 'p1', 1, 1, "
      "'Medicine A', '650 mg', '$status')",
    );
    await t.db.customStatement(
      'INSERT INTO medicine_schedule_times (id, medicine_id, time_kind, '
      'minute, bucket) VALUES (?, ?, ?, ?, ?)',
      [
        id,
        'm1',
        bucket != null ? 'bucket' : 'approx',
        bucket == null ? minute : null,
        bucket,
      ],
    );
    return id;
  }

  ReminderInput water({
    int start = 8 * 60,
    int end = 10 * 60,
    int interval = 30,
    int mask = Weekdays.every,
  }) => ReminderInput(
    profileId: 'p1',
    type: ReminderType.water,
    windowStartMinute: start,
    windowEndMinute: end,
    intervalMinutes: interval,
    weekdaysMask: mask,
  );

  Future<Set<int>> tableIds() async => {
    for (final r in await t.db.remindersDao.allNotifications())
      r.notificationId,
  };

  group('reminder scheduling', () {
    test('UT-REM-01 a medicine reminder at 8:00 daily is one daily schedule '
        'at 08:00', () async {
      await addMedicineTime(id: 'st1');
      await repo.create(
        const ReminderInput(
          profileId: 'p1',
          type: ReminderType.medicine,
          scheduleTimeId: 'st1',
        ),
      );
      final s = gateway.scheduled.values.single;
      expect(s.repeat, NotificationRepeat.daily);
      expect(s.minute, 480);
      expect(s.zoneId, 'Asia/Kolkata');
      expect(s.localDate, '2026-11-18'); // 8:00 is still ahead at 7:00
      expect(NotificationPayload.parse(s.payload), isA<ReminderPayload>());
    });

    test(
      'UT-REM-01 text is generic; with Show details it names the medicine',
      () async {
        await addMedicineTime(id: 'st1');
        await repo.create(
          const ReminderInput(
            profileId: 'p1',
            type: ReminderType.medicine,
            scheduleTimeId: 'st1',
          ),
        );
        expect(gateway.scheduled.values.single.title, 'Everkept reminder');
        expect(gateway.scheduled.values.single.body, isNull);
        await t.db.settingsDao.set('notif_show_details', '1');
        await scheduler.rescheduleAll();
        expect(gateway.scheduled.values.single.title, 'Take Medicine A');
        expect(gateway.scheduled.values.single.body, '650 mg');
      },
    );

    test('UT-REM-02 a time-of-day schedule time fires at the start of its '
        'bucket, every bucket', () async {
      var n = 0;
      for (final bucket in TimeBucket.values) {
        final id = await addMedicineTime(id: 'b${n++}', bucket: bucket.key);
        await repo.create(
          ReminderInput(
            profileId: 'p1',
            type: ReminderType.medicine,
            scheduleTimeId: id,
          ),
        );
      }
      final minutes = [for (final s in gateway.scheduled.values) s.minute]
        ..sort();
      expect(minutes, [for (final b in TimeBucket.values) b.startMinute]);
      expect(minutes, [0, 240, 480, 720, 960, 1200]);
      expect(
        gateway.scheduled.values.every((s) => s.repeat.name == 'daily'),
        isTrue,
      );
    });

    test(
      'UT-REM-02 a schedule time with no time cannot have a reminder',
      () async {
        await addMedicineTime(id: 'st1');
        await t.db.customStatement(
          'INSERT INTO medicine_schedule_times (id, medicine_id) '
          "VALUES ('st2', 'm1')",
        );
        await expectLater(
          repo.create(
            const ReminderInput(
              profileId: 'p1',
              type: ReminderType.medicine,
              scheduleTimeId: 'st2',
            ),
          ),
          throwsA(
            isA<ReminderRefused>().having(
              (e) => e.problem,
              'problem',
              ReminderProblem.medicineNeedsClockTime,
            ),
          ),
        );
        expect(await t.db.remindersDao.list('p1'), isEmpty);
        expect(gateway.scheduled, isEmpty);
      },
    );

    test('UT-REM-03 water every 30 minutes 08:00–10:00 has five slots per '
        'active day', () async {
      await repo.create(water());
      final today = [
        for (final s in gateway.scheduled.values)
          if (s.localDate == '2026-11-18') s.minute,
      ]..sort();
      expect(today, [480, 510, 540, 570, 600]);
    });

    test(
      'UT-REM-04 Mon/Wed/Fri gives three weekly schedules per time',
      () async {
        await repo.create(
          const ReminderInput(
            profileId: 'p1',
            type: ReminderType.food,
            minute: 13 * 60,
            weekdaysMask: 1 | 4 | 16,
          ),
        );
        final all = gateway.scheduled.values.toList();
        expect(all, hasLength(3));
        expect(all.every((s) => s.repeat == NotificationRepeat.weekly), isTrue);
        final rows = await t.db.remindersDao.allNotifications();
        expect(rows.map((r) => r.weekday).toSet(), {0, 2, 4});
        // 18 Nov 2026 is a Wednesday (weekday 2): 13:00 is still ahead today.
        expect(
          all.firstWhere((s) => s.localDate == '2026-11-18').minute,
          13 * 60,
        );
      },
    );

    test(
      'UT-REM-05 exact only with the setting on and the permission',
      () async {
        await repo.create(
          const ReminderInput(
            profileId: 'p1',
            type: ReminderType.sleep,
            minute: 22 * 60,
          ),
        );
        expect(gateway.scheduled.values.single.exact, isFalse);
        gateway.exactAllowed = true;
        await scheduler.rescheduleAll();
        expect(gateway.scheduled.values.single.exact, isFalse); // setting off
        await scheduler.setPrecise(true);
        expect(gateway.scheduled.values.single.exact, isTrue);
        gateway.exactAllowed = false; // revoked later (EC-NOT-02)
        await scheduler.rescheduleAll();
        expect(gateway.scheduled.values.single.exact, isFalse);
      },
    );

    test(
      'UT-REM-06 a zone change keeps the wall-clock time in the new zone',
      () async {
        await repo.create(
          const ReminderInput(
            profileId: 'p1',
            type: ReminderType.exercise,
            minute: 18 * 60 + 30,
          ),
        );
        expect(gateway.scheduled.values.single.zoneId, 'Asia/Kolkata');
        zone = ZoneRef.iana('America/New_York');
        await scheduler.rescheduleAll();
        final s = gateway.scheduled.values.single;
        expect(s.zoneId, 'America/New_York');
        expect(s.minute, 18 * 60 + 30);
      },
    );

    test('UT-REM-07 disabling a reminder cancels its notifications', () async {
      final id = await repo.create(water());
      expect(gateway.scheduled, isNotEmpty);
      gateway.calls.clear();
      await repo.setEnabled(id, false);
      expect(gateway.scheduled, isEmpty);
      expect(gateway.calls.where((c) => c.startsWith('cancel:')), isNotEmpty);
      expect(await tableIds(), isEmpty);
      expect((await t.db.remindersDao.byId(id))!.enabled, isFalse);
      await repo.setEnabled(id, true);
      expect(gateway.scheduled, isNotEmpty);
    });

    test('UT-REM-08 notification ids are unique and persistent', () async {
      await repo.create(water());
      final first = await tableIds();
      expect(first.length, gateway.scheduled.length);
      expect(first.every((id) => id >= 1 && id < 0x40000000), isTrue);
      await scheduler.rescheduleAll();
      expect(await tableIds(), first); // the same ids after another run
      await repo.create(
        const ReminderInput(
          profileId: 'p1',
          type: ReminderType.sleep,
          minute: 22 * 60,
        ),
      );
      final both = await tableIds();
      expect(both.length, first.length + 1);
      expect(both.containsAll(first), isTrue);
      expect(gateway.scheduled.keys.toSet(), both);
    });
  });

  group('the water window', () {
    test(
      'UT-REM-10 only slots up to now + 36 h are scheduled, single',
      () async {
        await repo.create(water(start: 6 * 60, end: 22 * 60, interval: 60));
        final until = sevenAm.add(const Duration(hours: 36));
        expect(gateway.scheduled, isNotEmpty);
        for (final s in gateway.scheduled.values) {
          expect(s.repeat, NotificationRepeat.none);
          final at = zone.resolveLocal(s.localDate, s.minute).utcMs;
          expect(at, greaterThan(sevenAm.millisecondsSinceEpoch));
          expect(at, lessThanOrEqualTo(until.millisecondsSinceEpoch));
        }
        // 08:00..22:00 today (15 slots) and 06:00..19:00 tomorrow (14 slots).
        expect(gateway.scheduled.length, 15 + 14);
        expect(
          await t.db.settingsDao.get(waterWindowUntilKey),
          '${until.millisecondsSinceEpoch}',
        );
      },
    );

    test('UT-REM-11 the last slot says to open the app', () async {
      await repo.create(water(start: 6 * 60, end: 22 * 60, interval: 60));
      final ordered = gateway.scheduled.values.toList()
        ..sort(
          (a, b) => zone
              .resolveLocal(a.localDate, a.minute)
              .utcMs
              .compareTo(zone.resolveLocal(b.localDate, b.minute).utcMs),
        );
      expect(ordered.last.title, 'Open Everkept to keep water reminders going');
      for (final s in ordered.take(ordered.length - 1)) {
        expect(s.title, 'Everkept reminder');
      }
    });

    test('UT-REM-12 re-planning on open keeps one alarm per slot, no '
        'duplicate ids', () async {
      await repo.create(water(start: 6 * 60, end: 22 * 60, interval: 60));
      final firstIds = Set<int>.of(gateway.scheduled.keys);
      clock.set(sevenAm.add(const Duration(hours: 5))); // the app opens at noon
      await scheduler.rescheduleAll();
      final ids = await tableIds();
      expect(gateway.scheduled.keys.toSet(), ids);
      expect(ids.length, gateway.scheduled.length);
      // Slots that passed are gone, the window moved on.
      expect(firstIds.difference(ids), isNotEmpty);
      final until = sevenAm.add(const Duration(hours: 41));
      expect(
        await t.db.settingsDao.get(waterWindowUntilKey),
        '${until.millisecondsSinceEpoch}',
      );
      final last = gateway.scheduled.values.where(
        (s) => s.title.startsWith('Open Everkept'),
      );
      expect(last, hasLength(1));
    });

    test('UT-REM-13 the window shrinks to fit the budget and saving is '
        'refused when even 12 hours do not fit', () async {
      for (var i = 0; i < 4; i++) {
        await repo.create(water(start: 0, end: 1439, interval: 15));
      }
      // 4 reminders * 4 slots an hour: a 36 h window would be 576 alarms.
      final shrunk = await scheduler.planWith();
      expect(shrunk.waterWindowHours, lessThan(36));
      expect(shrunk.waterWindowHours, greaterThanOrEqualTo(12));
      expect(shrunk.count, lessThanOrEqualTo(450));
      expect(gateway.scheduled.length, lessThanOrEqualTo(450));
      expect(
        await t.db.settingsDao.get(waterWindowUntilKey),
        '${sevenAm.millisecondsSinceEpoch + shrunk.waterWindowHours * 3600000}',
      );
      // Up to 9 such reminders fit with 12 hours (48 slots each = 432).
      for (var i = 4; i < 9; i++) {
        await repo.create(water(start: 0, end: 1439, interval: 15));
      }
      await expectLater(
        repo.create(water(start: 0, end: 1439, interval: 15)),
        throwsA(
          isA<ReminderRefused>()
              .having(
                (e) => e.problem,
                'problem',
                ReminderProblem.tooManyAlarms,
              )
              .having((e) => e.count, 'count', greaterThan(450)),
        ),
      );
      expect(await t.db.remindersDao.list('p1'), hasLength(9));
    });

    test('UT-REM-14 the interval is in minutes: 15 and 120 are accepted, 14 '
        'and 121 refused; 30 is stored in interval_hours', () async {
      for (final ok in [15, 120]) {
        await repo.create(water(interval: ok));
      }
      for (final bad in [14, 121]) {
        await expectLater(
          repo.create(water(interval: bad)),
          throwsA(
            isA<ReminderRefused>().having(
              (e) => e.problem,
              'problem',
              ReminderProblem.intervalOutOfRange,
            ),
          ),
        );
      }
      final id = await repo.create(water(interval: 30));
      final raw = await t.db
          .customSelect(
            'SELECT interval_hours FROM reminders WHERE id = ?',
            variables: [Variable<String>(id)],
          )
          .getSingle();
      expect(raw.read<int>('interval_hours'), 30);
      expect((await t.db.remindersDao.byId(id))!.intervalMinutes, 30);
    });

    test('UT-REM-14 rescheduleAll cancels a pending alarm that is not in '
        'reminder_notifications and keeps the others', () async {
      await repo.create(water());
      final kept = Set<int>.of(gateway.scheduled.keys);
      gateway.scheduled[900001] = const ScheduledNotification(
        id: 900001,
        title: 'stray',
        payload: 'reminder:gone',
        zoneId: 'Asia/Kolkata',
        localDate: '2026-11-19',
        minute: 480,
        repeat: NotificationRepeat.daily,
        exact: false,
      );
      await scheduler.rescheduleAll();
      expect(gateway.scheduled.containsKey(900001), isFalse);
      expect(gateway.scheduled.keys.toSet(), kept);
    });

    test('UT-REM-14 a schedule time that goes takes its reminder, and its '
        'alarm is cancelled at the next run', () async {
      await addMedicineTime(id: 'st1');
      await repo.create(
        const ReminderInput(
          profileId: 'p1',
          type: ReminderType.medicine,
          scheduleTimeId: 'st1',
        ),
      );
      expect(gateway.scheduled, hasLength(1));
      await t.db.customStatement(
        "DELETE FROM medicine_schedule_times WHERE id = 'st1'",
      );
      await scheduler.rescheduleAll();
      expect(gateway.scheduled, isEmpty);
    });
  });
}
