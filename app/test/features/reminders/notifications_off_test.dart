import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/notifications/notification_texts.dart';
import 'package:health_journal/core/time/clock.dart';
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

  test('UT-REM-17 off cancels everything and empties the ids; reminders '
      'keep their own on/off; on plans them again', () async {
    final id = await repo.create(
      const ReminderInput(
        profileId: 'p1',
        type: ReminderType.sleep,
        minute: 22 * 60,
        weekdaysMask: Weekdays.every,
      ),
    );
    expect(gateway.scheduled, isNotEmpty);
    expect(await t.db.remindersDao.allNotifications(), isNotEmpty);

    await t.db.settingsDao.set('notif_enabled', '0');
    await scheduler.rescheduleAll();
    expect(gateway.calls, contains('cancelAll'));
    expect(gateway.scheduled, isEmpty);
    expect(await t.db.remindersDao.allNotifications(), isEmpty);
    expect((await t.db.remindersDao.byId(id))!.enabled, isTrue);

    // While off, a new reminder or another plan schedules nothing.
    await repo.create(
      const ReminderInput(
        profileId: 'p1',
        type: ReminderType.food,
        minute: 12 * 60,
        weekdaysMask: Weekdays.every,
      ),
    );
    await scheduler.rescheduleAll();
    expect(gateway.scheduled, isEmpty);
    expect(await t.db.remindersDao.allNotifications(), isEmpty);

    await t.db.settingsDao.set('notif_enabled', '1');
    await scheduler.rescheduleAll();
    expect(gateway.scheduled, hasLength(2));
    expect(await t.db.remindersDao.allNotifications(), hasLength(2));
  });
}
