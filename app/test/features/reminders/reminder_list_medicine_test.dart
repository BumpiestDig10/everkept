import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/notifications/notification_gateway.dart';
import 'package:health_journal/core/notifications/notification_payload.dart';
import 'package:health_journal/core/notifications/notification_texts.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/core/time/time_bucket.dart';
import 'package:health_journal/core/time/zone_ref.dart';
import 'package:health_journal/features/reminders/data/notification_route_resolver.dart';
import 'package:health_journal/features/reminders/data/reminder_scheduler.dart';
import 'package:health_journal/features/reminders/data/reminders_repository.dart';
import 'package:health_journal/features/reminders/domain/reminder_models.dart';
import 'package:health_journal/l10n/app_localizations.dart';

import '../../core/db/seed.dart';
import '../../core/db/test_db.dart';
import '../../helpers/fake_notification_gateway.dart';

/// Medicine reminders made in Reminders (owner Q-86): UT-REM-16 (the list
/// part), UT-REM-18, UT-REM-19 and the list part of UT-REPO-13.
void main() {
  late TestDb t;
  late FakeNotificationGateway gateway;
  late ReminderScheduler scheduler;
  late RemindersRepository repo;

  setUp(() async {
    final clock = FakeClock(DateTime.utc(2026, 11, 18, 1, 30));
    t = await TestDb.create();
    await addProfile(t.db, 'p1');
    gateway = FakeNotificationGateway();
    scheduler = ReminderScheduler(
      db: t.db,
      gateway: gateway,
      clock: clock,
      zone: () async => ZoneRef.iana('Asia/Kolkata'),
      texts: NotificationTexts.from(lookupAppLocalizations(const Locale('en'))),
    );
    repo = RemindersRepository(t.db, clock, scheduler);
  });
  tearDown(() => t.dispose());

  Future<void> medicine(
    String id,
    String name, {
    String status = 'active',
    bool binned = false,
  }) => t.db.customStatement(
    'INSERT INTO medicines (id, profile_id, created_utc_ms, updated_utc_ms, '
    'deleted_utc_ms, name, name_norm, status) VALUES (?, ?, 1, 1, ?, ?, ?, ?)',
    [id, 'p1', binned ? 5 : null, name, name.toLowerCase(), status],
  );

  Future<String> listReminder(
    List<String> medicines, {
    int? minute = 600,
    TimeBucket? bucket,
    int mask = Weekdays.every,
    bool enabled = true,
  }) => repo.create(
    ReminderInput(
      profileId: 'p1',
      type: ReminderType.medicine,
      medicineIds: medicines,
      minute: bucket == null ? minute : null,
      bucket: bucket,
      weekdaysMask: mask,
      enabled: enabled,
    ),
  );

  Future<void> detailsOn() async {
    await t.db.settingsDao.set('notif_show_details', '1');
    await scheduler.rescheduleAll();
  }

  group('UT-REM-16 list medicine reminders', () {
    test('one daily alarm for all its medicines: "Take A, B" with details '
        'on, the generic text off', () async {
      await medicine('a', 'Medicine A');
      await medicine('b', 'Medicine B');
      await listReminder(['a', 'b']);
      final s = gateway.scheduled.values.single;
      expect(s.repeat, NotificationRepeat.daily);
      expect(s.minute, 600);
      expect(s.title, 'Everkept reminder');
      expect(NotificationPayload.parse(s.payload), isA<ReminderPayload>());
      await detailsOn();
      expect(
        gateway.scheduled.values.single.title,
        'Take Medicine A, Medicine B',
      );
    });

    test('a time of day fires at its start; one alarm per chosen weekday, '
        'all counted', () async {
      await medicine('a', 'Medicine A');
      await listReminder(['a'], bucket: TimeBucket.evening, mask: 0x15);
      final alarms = gateway.scheduled.values.toList();
      expect(alarms, hasLength(3));
      expect({for (final a in alarms) a.minute}, {960});
      expect({for (final a in alarms) a.repeat}, {NotificationRepeat.weekly});
      final plan = await scheduler.planWith();
      expect(plan.count, 3);
    });

    test('a stopped or binned medicine is left out of the text; with none '
        'left nothing is planned', () async {
      await medicine('a', 'Medicine A');
      await medicine('b', 'Medicine B', status: 'stopped');
      await medicine('c', 'Medicine C', binned: true);
      await listReminder(['a', 'b', 'c']);
      await detailsOn();
      expect(gateway.scheduled.values.single.title, 'Take Medicine A');
      await t.db.customStatement(
        "UPDATE medicines SET status = 'stopped' WHERE id = 'a'",
      );
      await scheduler.rescheduleAll();
      expect(gateway.scheduled, isEmpty);
      expect(await t.db.remindersDao.allNotifications(), isEmpty);
    });
  });

  group('UT-REM-18 a medicine of a list reminder goes away', () {
    Future<void> bin(String id) async {
      await t.db.customStatement(
        'UPDATE medicines SET deleted_utc_ms = 9 WHERE id = ?',
        [id],
      );
      await ReminderScheduler.onOwnerDeleted(
        t.db,
        ReminderOwner.medicine,
        id,
        10,
      );
    }

    Future<bool> enabled(String id) async =>
        (await t.db.remindersDao.byId(id))!.enabled;

    test('with other medicines left it stays on and leaves it out; the last '
        'one switches it off, and a restore does not switch it on', () async {
      await medicine('a', 'Medicine A');
      await medicine('b', 'Medicine B');
      final id = await listReminder(['a', 'b']);
      await bin('a');
      expect(await enabled(id), isTrue);
      await scheduler.rescheduleAll();
      await detailsOn();
      expect(gateway.scheduled.values.single.title, 'Take Medicine B');
      await bin('b');
      expect(await enabled(id), isFalse);
      await scheduler.rescheduleAll();
      expect(gateway.scheduled, isEmpty);
      await t.db.customStatement('UPDATE medicines SET deleted_utc_ms = NULL');
      expect(await enabled(id), isFalse);
    });

    test('erasing the medicine for good removes its row', () async {
      await medicine('a', 'Medicine A');
      await medicine('b', 'Medicine B');
      final id = await listReminder(['a', 'b']);
      await t.db.customStatement("DELETE FROM medicines WHERE id = 'a'");
      expect(await repo.medicineIdsOf(id), ['b']);
    });
  });

  group('UT-REM-19 tapping a list medicine reminder', () {
    test('opens Log a dose with one item per medicine still there and the '
        'time now; none left → null', () async {
      await medicine('a', 'Medicine A');
      await medicine('b', 'Medicine B');
      await medicine('c', 'Medicine C', binned: true);
      final id = await listReminder(['a', 'b', 'c']);
      final payload = ReminderPayload(id);
      expect(
        await resolveNotificationRoute(t.db, payload),
        '/records/doses/new?medicine=a&medicine=b&now=1',
      );
      await t.db.customStatement('UPDATE medicines SET deleted_utc_ms = 9');
      expect(await resolveNotificationRoute(t.db, payload), isNull);
    });
  });

  group('UT-REPO-13 list medicine reminders', () {
    test('saves its medicines in order, an edit replaces them; the picker '
        'lists the ones not in the bin, stopped ones marked', () async {
      await medicine('a', 'Medicine A');
      await medicine('b', 'Medicine B', status: 'stopped');
      await medicine('c', 'Medicine C');
      await medicine('d', 'Medicine D', binned: true);
      final id = await listReminder(['c', 'a']);
      expect(await repo.medicineIdsOf(id), ['c', 'a']);
      await repo.update(
        id,
        const ReminderInput(
          profileId: 'p1',
          type: ReminderType.medicine,
          medicineIds: ['b'],
          minute: 700,
        ),
      );
      expect(await repo.medicineIdsOf(id), ['b']);
      final pickable = await repo.pickableMedicinesOf('p1');
      expect([for (final m in pickable) m.id], ['a', 'b', 'c']);
      expect([for (final m in pickable) m.stopped], [false, true, false]);
    });

    test('no medicine ticked, both or neither of minute and bucket are '
        'refused', () async {
      await medicine('a', 'Medicine A');
      for (final (input, problem) in [
        (
          const ReminderInput(
            profileId: 'p1',
            type: ReminderType.medicine,
            minute: 600,
          ),
          ReminderProblem.noMedicine,
        ),
        (
          const ReminderInput(
            profileId: 'p1',
            type: ReminderType.medicine,
            medicineIds: ['a'],
          ),
          ReminderProblem.minuteMissing,
        ),
        (
          const ReminderInput(
            profileId: 'p1',
            type: ReminderType.medicine,
            medicineIds: ['a'],
            minute: 600,
            bucket: TimeBucket.morning,
          ),
          ReminderProblem.minuteMissing,
        ),
      ]) {
        await expectLater(
          repo.create(input),
          throwsA(
            isA<ReminderRefused>().having((e) => e.problem, 'problem', problem),
          ),
        );
      }
      expect(await t.db.remindersDao.list('p1'), isEmpty);
    });
  });
}
