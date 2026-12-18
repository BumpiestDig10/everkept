import 'dart:async';
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/notifications/notification_texts.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/core/time/zone_ref.dart';
import 'package:health_journal/features/activities/domain/activity.dart';
import 'package:health_journal/features/timers/data/running_timers_source.dart';
import 'package:health_journal/features/timers/data/timer_notification_sync.dart';
import 'package:health_journal/features/timers/data/timer_service.dart';
import 'package:health_journal/features/timers/domain/timer_models.dart';
import 'package:health_journal/l10n/app_localizations.dart';

import '../../core/db/seed.dart';
import '../../core/db/test_db.dart';
import '../../helpers/fake_notification_gateway.dart';
import '../../helpers/wait_until.dart';

void main() {
  test('UT-REM-17 the timer sync posts nothing while Notifications is off, '
      'and posts the running timers again when it is on', () async {
    final t = await TestDb.create();
    await addProfile(t.db, 'p1');
    final gateway = FakeNotificationGateway();
    final app = lookupAppLocalizations(const Locale('en'));
    final details = StreamController<bool>.broadcast();
    final enabled = StreamController<bool>.broadcast();
    final service = TimerService(
      t.db,
      FakeClock(DateTime.utc(2026, 11, 18, 3, 30)),
      () async => ZoneRef.iana('Asia/Kolkata'),
    );
    final sync = TimerNotificationSync(
      gateway: gateway,
      texts: NotificationTexts.from(app),
      names: app,
      timers: watchAllRunningTimers(t.db),
      showDetails: details.stream,
      enabled: enabled.stream,
    )..start();
    addTearDown(() async {
      await sync.dispose();
      await details.close();
      await enabled.close();
      await t.dispose();
    });
    details.add(false);

    final id = await service.start(
      TimerRecordType.activity,
      const TimerInput(profileId: 'p1', activityType: ActivityType.run),
    );
    final nid = timerNotificationId(id);
    await waitUntil(() => gateway.shown.containsKey(nid), what: 'the post');

    enabled.add(false);
    await waitUntil(() => gateway.shown.isEmpty, what: 'the cancel');

    // A timer that starts while off is not posted.
    await service.stop(TimerRecordType.activity, id);
    final second = await service.start(
      TimerRecordType.activity,
      const TimerInput(profileId: 'p1', activityType: ActivityType.walk),
    );
    await sync.settled();
    expect(gateway.shown, isEmpty);

    enabled.add(true);
    await waitUntil(
      () => gateway.shown.containsKey(timerNotificationId(second)),
      what: 'the post after on',
    );
  });
}
