import 'dart:async';
import 'dart:ui' show Locale;

import 'package:drift/drift.dart' show Variable;
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/notifications/notification_gateway.dart';
import 'package:health_journal/core/notifications/notification_payload.dart';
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
  late TestDb t;
  late TimerService service;
  late FakeNotificationGateway gateway;
  late FakeClock clock;
  late StreamController<bool> details;
  late TimerNotificationSync sync;
  final zone = ZoneRef.iana('Asia/Kolkata');
  final app = lookupAppLocalizations(const Locale('en'));

  Future<void> startSync() async {
    sync = TimerNotificationSync(
      gateway: gateway,
      texts: NotificationTexts.from(app),
      names: app,
      timers: watchAllRunningTimers(t.db),
      showDetails: details.stream,
    )..start();
    details.add(false);
  }

  setUp(() async {
    clock = FakeClock(DateTime.utc(2026, 11, 18, 3, 30));
    t = await TestDb.create();
    await addProfile(t.db, 'p1');
    await addProfile(t.db, 'p2');
    service = TimerService(t.db, clock, () async => zone);
    gateway = FakeNotificationGateway();
    details = StreamController<bool>.broadcast();
  });
  tearDown(() async {
    await sync.dispose();
    await details.close();
    await t.dispose();
  });

  Future<String> start({
    String profile = 'p1',
    ActivityType type = ActivityType.run,
  }) => service.start(
    TimerRecordType.activity,
    TimerInput(profileId: profile, activityType: type),
  );

  test('P9-T2 sync: a timer that starts is posted, generic text, with a '
      'Stop payload; its stop cancels it', () async {
    await startSync();
    final id = await start();
    final nid = timerNotificationId(id);
    await waitUntil(() => gateway.shown.containsKey(nid), what: 'the post');
    final shown = gateway.shown[nid]!;
    expect(shown.title, 'Timer running');
    expect(shown.body, isNull);
    expect(NotificationPayload.parse(shown.payload), isA<TimerPayload>());
    expect(nid & timerNotificationIdBit, isNot(0));

    await service.stop(TimerRecordType.activity, id);
    await waitUntil(() => gateway.shown.isEmpty, what: 'the cancel');
  });

  test('P9-T2 sync: timers still running are posted again when the app '
      'starts, and a stale one is cancelled', () async {
    final id = await start();
    final stale = timerNotificationId('long-gone');
    gateway.shown[stale] = TimerNotification(
      id: stale,
      title: 'old',
      payload: 'timer:activity:long-gone',
    );
    await startSync();
    await waitUntil(
      () => gateway.shown.containsKey(timerNotificationId(id)),
      what: 'the re-post',
    );
    expect(gateway.shown.containsKey(stale), isFalse);
  });

  test('P9-T2 sync: Show details puts the name in the text', () async {
    await startSync();
    final id = await start(type: ActivityType.walk);
    final nid = timerNotificationId(id);
    await waitUntil(() => gateway.shown.containsKey(nid), what: 'the post');
    details.add(true);
    await waitUntil(
      () => gateway.shown[nid]?.title == app.activity_typeWalk,
      what: 'the detailed text',
    );
    expect(gateway.shown[nid]!.body, 'Timer running');
  });

  test('UT-NOT-04 the counter starts at the record start, only with '
      'Show details on, and a Restart moves it', () async {
    await startSync();
    final id = await start();
    final nid = timerNotificationId(id);
    await waitUntil(() => gateway.shown.containsKey(nid), what: 'the post');
    final startMs = clock.now().toUtc().millisecondsSinceEpoch;
    expect(gateway.shown[nid]!.startUtcMs, isNull);

    details.add(true);
    await waitUntil(
      () => gateway.shown[nid]?.startUtcMs == startMs,
      what: 'the counter from the start',
    );

    clock.set(DateTime.utc(2026, 11, 18, 4, 30));
    await service.restart(TimerRecordType.activity, id);
    await waitUntil(
      () =>
          gateway.shown[nid]?.startUtcMs ==
          DateTime.utc(2026, 11, 18, 4, 30).millisecondsSinceEpoch,
      what: 'the counter after a Restart',
    );

    details.add(false);
    await waitUntil(
      () => gateway.shown[nid]?.startUtcMs == null,
      what: 'no counter with details off',
    );
  });

  test('P9-T2 sync: a restart posts the notification again; stop and start '
      'new cancels the old one and posts the new one', () async {
    await startSync();
    final id = await start();
    final nid = timerNotificationId(id);
    await waitUntil(() => gateway.shown.containsKey(nid), what: 'the post');
    gateway.calls.clear();
    clock.set(DateTime.utc(2026, 11, 18, 4, 30));
    await service.restart(TimerRecordType.activity, id);
    await waitUntil(
      () => gateway.calls.contains('show:$nid'),
      what: 'the update',
    );

    await service.stopAndStartNew(
      TimerRecordType.activity,
      const TimerInput(profileId: 'p1', activityType: ActivityType.run),
      stoppedId: id,
      saveStopped: () async {
        clock.set(DateTime.utc(2026, 11, 18, 5, 30));
        await service.stop(TimerRecordType.activity, id);
      },
    );
    await waitUntil(
      () => gateway.shown.length == 1 && !gateway.shown.containsKey(nid),
      what: 'the old one gone and the new one up',
    );
  });

  test('P9-T2 sync: no permission: nothing is shown; refresh after the '
      'user allows posts it', () async {
    gateway.allowed = false;
    await startSync();
    final id = await start();
    await sync.settled();
    expect(gateway.shown, isEmpty);
    gateway.allowed = true;
    sync.refresh();
    await waitUntil(
      () => gateway.shown.containsKey(timerNotificationId(id)),
      what: 'the post after the permission',
    );
  });

  test('P9-T2 sync: timers of every profile get a notification; a deleted '
      'profile or a bin record gets none (EC-TIMER-05)', () async {
    await startSync();
    final a = await start(profile: 'p1');
    final b = await start(profile: 'p2', type: ActivityType.yoga);
    await waitUntil(() => gateway.shown.length == 2, what: 'both posted');
    await t.db.customUpdate(
      'UPDATE activities SET deleted_utc_ms = 1 WHERE id = ?',
      variables: [Variable<String>(a)],
      updates: {t.db.activities},
    );
    await waitUntil(
      () => !gateway.shown.containsKey(timerNotificationId(a)),
      what: 'the binned one cancelled',
    );
    expect(gateway.shown.containsKey(timerNotificationId(b)), isTrue);
    await t.db.customUpdate(
      'UPDATE profiles SET deleted_utc_ms = 1 WHERE id = ?',
      variables: [const Variable<String>('p2')],
      updates: {t.db.profiles},
    );
    await waitUntil(() => gateway.shown.isEmpty, what: 'profile deleted');
  });
}
