import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/notifications/notification_gateway.dart';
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

/// The time-of-day part of UT-REM-16 and UT-REPO-13 (owner Q-86).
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

  for (final type in [
    ReminderType.food,
    ReminderType.sleep,
    ReminderType.exercise,
  ]) {
    test('UT-REM-16 a ${type.key} reminder with a time of day fires at the '
        'start of every period', () async {
      for (final bucket in TimeBucket.values) {
        final id = await repo.create(
          ReminderInput(profileId: 'p1', type: type, bucket: bucket),
        );
        final fired = gateway.scheduled.values
            .where((s) => s.repeat == NotificationRepeat.daily)
            .map((s) => s.minute)
            .toSet();
        expect(fired, {bucket.startMinute}, reason: bucket.key);
        await repo.delete(id);
      }
    });
  }

  test('UT-REPO-13 a time of day is stored as bucket with minute NULL, and '
      'back to a clock time the other way round', () async {
    final id = await repo.create(
      const ReminderInput(
        profileId: 'p1',
        type: ReminderType.food,
        bucket: TimeBucket.afternoon,
      ),
    );
    var row = (await repo.byId(id))!;
    expect(row.bucket, 'afternoon');
    expect(row.minute, isNull);
    expect(gateway.scheduled.values.single.minute, 720);

    await repo.update(
      id,
      const ReminderInput(
        profileId: 'p1',
        type: ReminderType.food,
        minute: 13 * 60 + 30,
      ),
    );
    row = (await repo.byId(id))!;
    expect(row.bucket, isNull);
    expect(row.minute, 13 * 60 + 30);
    // One alarm only: the old one went with the old time.
    expect(gateway.scheduled.values.single.minute, 13 * 60 + 30);

    await repo.update(
      id,
      const ReminderInput(
        profileId: 'p1',
        type: ReminderType.food,
        bucket: TimeBucket.night,
      ),
    );
    row = (await repo.byId(id))!;
    expect(row.bucket, 'night');
    expect(row.minute, isNull);
    expect(gateway.scheduled.values.single.minute, 1200);
  });

  test('UT-REPO-13 both or neither of minute and bucket is refused', () async {
    for (final input in [
      const ReminderInput(
        profileId: 'p1',
        type: ReminderType.sleep,
        minute: 600,
        bucket: TimeBucket.morning,
      ),
      const ReminderInput(profileId: 'p1', type: ReminderType.sleep),
    ]) {
      await expectLater(
        repo.create(input),
        throwsA(
          isA<ReminderRefused>().having(
            (e) => e.problem,
            'problem',
            ReminderProblem.minuteMissing,
          ),
        ),
      );
    }
    expect(await t.db.remindersDao.list('p1'), isEmpty);
  });
}
