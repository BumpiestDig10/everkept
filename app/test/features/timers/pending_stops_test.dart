import 'dart:async';
import 'dart:isolate';
import 'dart:ui' show IsolateNameServer;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/notifications/notification_payload.dart';
import 'package:health_journal/core/notifications/notification_providers.dart';
import 'package:health_journal/core/notifications/pending_stop_applier.dart';
import 'package:health_journal/core/notifications/pending_timer_stops.dart';
import 'package:health_journal/core/notifications/timer_stop_recorder.dart';
import 'package:health_journal/core/security/app_lock_controller.dart'
    show databaseProvider;
import 'package:health_journal/core/security/security_providers.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/core/time/time_providers.dart';
import 'package:health_journal/core/time/zone_ref.dart';
import 'package:health_journal/features/activities/domain/activity.dart';
import 'package:health_journal/features/timers/data/timer_service.dart';
import 'package:health_journal/features/timers/domain/timer_models.dart';
import 'package:health_journal/features/timers/notification_providers.dart';

import '../../core/db/seed.dart';
import '../../core/db/test_db.dart';
import '../../helpers/fake_async_prefs.dart';
import '../../helpers/fake_notification_gateway.dart';
import '../../helpers/wait_until.dart';

class _FixedZone extends DisplayZoneController {
  @override
  Future<ZoneRef> build() async => ZoneRef.iana('Asia/Kolkata');
}

// 9:00 AM on 18 Nov 2026 in Asia/Kolkata.
final DateTime _nineAm = DateTime.utc(2026, 11, 18, 3, 30);

PendingStop _stop(String id, DateTime end, {String? zone = 'Asia/Kolkata'}) =>
    PendingStop(
      recordType: 'activity',
      recordId: id,
      endUtcMs: end.millisecondsSinceEpoch,
      tzId: zone,
    );

void main() {
  late TestDb t;
  late FakeAsyncPrefs prefs;
  late PrefsPendingStopStore store;
  late FakeClock clock;
  late TimerService service;
  final kolkata = ZoneRef.iana('Asia/Kolkata');

  setUp(() async {
    clock = FakeClock(_nineAm);
    t = await TestDb.create();
    await addProfile(t.db, 'p1');
    prefs = FakeAsyncPrefs();
    store = PrefsPendingStopStore(prefs);
    service = TimerService(t.db, clock, () async => kolkata);
  });
  tearDown(() async {
    IsolateNameServer.removePortNameMapping(pendingStopPortName);
    await t.dispose();
  });

  Future<String> startRun() => service.start(
    TimerRecordType.activity,
    const TimerInput(profileId: 'p1', activityType: ActivityType.run),
  );

  PendingStopApplier applier() => PendingStopApplier(
    store: store,
    apply: (stop) => applyPendingStop(service, stop, () async => kolkata),
  );

  group('pending stops', () {
    test('UT-TIMER-06 a pending stop is applied with its recorded time and '
        'zone', () async {
      final id = await startRun();
      clock.set(DateTime.utc(2026, 11, 18, 8)); // the app opens at 1:30 PM
      await store.add(
        _stop(id, DateTime.utc(2026, 11, 18, 4), zone: 'America/New_York'),
      );
      await applier().run();
      final row = (await t.db.activitiesDao.byId(id))!;
      expect(row.isOngoing, isFalse);
      expect(row.endKind, 'live');
      expect(row.endTzId, 'America/New_York');
      // 04:00 UTC is 11:00 PM on 17 Nov in New York (UTC-5).
      expect(row.endLocalDate, '2026-11-17');
      expect(row.endMinute, 23 * 60);
      expect(
        row.endSortUtcMs,
        DateTime.utc(2026, 11, 18, 4).millisecondsSinceEpoch,
      );
      expect(await store.readAll(), isEmpty);
    });

    test('UT-TIMER-06 a stop without a zone uses the display zone', () async {
      final id = await startRun();
      await store.add(_stop(id, DateTime.utc(2026, 11, 18, 4), zone: null));
      await applier().run();
      final row = (await t.db.activitiesDao.byId(id))!;
      expect(row.endTzId, 'Asia/Kolkata');
      expect(row.endMinute, 9 * 60 + 30);
    });

    test('UT-TIMER-07 a stop for a record already stopped or gone is '
        'discarded', () async {
      final stopped = await startRun();
      await service.stop(TimerRecordType.activity, stopped);
      final before = (await t.db.activitiesDao.byId(stopped))!;
      await store.add(_stop(stopped, DateTime.utc(2026, 11, 18, 9)));
      await store.add(_stop('gone', DateTime.utc(2026, 11, 18, 9)));
      await applier().run();
      final after = (await t.db.activitiesDao.byId(stopped))!;
      expect(after.endSortUtcMs, before.endSortUtcMs);
      expect(after.updatedUtcMs, before.updatedUtcMs);
      expect(await store.readAll(), isEmpty);
    });

    test('UT-TIMER-08 a malformed entry is removed without a crash and the '
        'others still apply', () async {
      final id = await startRun();
      prefs.values['${pendingStopKeyPrefix}x1'] = 'not json';
      prefs.values['${pendingStopKeyPrefix}x2'] = '{"recordType":"food"}';
      prefs.values['${pendingStopKeyPrefix}x3'] = '[1,2]';
      prefs.values['${pendingStopKeyPrefix}x4'] = 5;
      prefs.values['unrelated'] = 'stays';
      await store.add(_stop(id, DateTime.utc(2026, 11, 18, 4)));
      await applier().run();
      expect((await t.db.activitiesDao.byId(id))!.isOngoing, isFalse);
      expect(prefs.values.keys, ['unrelated']);
    });

    test(
      'UT-TIMER-09 several stops apply in the order of their time',
      () async {
        final order = <String>[];
        await store.add(_stop('c', DateTime.utc(2026, 11, 18, 6)));
        await store.add(_stop('a', DateTime.utc(2026, 11, 18, 4)));
        await store.add(_stop('b', DateTime.utc(2026, 11, 18, 5)));
        await PendingStopApplier(
          store: store,
          apply: (stop) async {
            order.add(stop.recordId);
            return true;
          },
        ).run();
        expect(order, ['a', 'b', 'c']);
        expect(await store.readAll(), isEmpty);
      },
    );

    test('UT-TIMER-16 a stop written during a run is not lost: the run '
        'removes only the keys it read and the next run applies it', () async {
      final gate = Completer<void>();
      final applied = <String>[];
      final applier = PendingStopApplier(
        store: store,
        apply: (stop) async {
          applied.add(stop.recordId);
          await gate.future;
          return true;
        },
      );
      await store.add(_stop('first', DateTime.utc(2026, 11, 18, 4)));
      final run = applier.run();
      await Future<void>.delayed(Duration.zero);
      await store.add(_stop('second', DateTime.utc(2026, 11, 18, 5)));
      gate.complete();
      await run;
      expect(applied, ['first']);
      expect(
        (await store.readAll()).single.key,
        '${pendingStopKeyPrefix}second',
      );
      await applier.run();
      expect(applied, ['first', 'second']);
      expect(await store.readAll(), isEmpty);
    });

    test('UT-TIMER-16 a trigger during a run makes it go once more', () async {
      final gate = Completer<void>();
      final applied = <String>[];
      final applier = PendingStopApplier(
        store: store,
        apply: (stop) async {
          applied.add(stop.recordId);
          await gate.future;
          return true;
        },
      );
      await store.add(_stop('first', DateTime.utc(2026, 11, 18, 4)));
      final run = applier.run();
      await Future<void>.delayed(Duration.zero);
      await store.add(_stop('second', DateTime.utc(2026, 11, 18, 5)));
      final again = applier.run();
      gate.complete();
      await Future.wait([run, again]);
      expect(applied, ['first', 'second']);
      expect(await store.readAll(), isEmpty);
    });

    test('UT-TIMER-16 a second Stop for the same record leaves one entry, '
        'the first', () async {
      await store.add(_stop('r', DateTime.utc(2026, 11, 18, 4)));
      await store.add(_stop('r', DateTime.utc(2026, 11, 18, 9)));
      final entries = await store.readAll();
      expect(entries, hasLength(1));
      expect(
        entries.single.stop!.endUtcMs,
        DateTime.utc(2026, 11, 18, 4).millisecondsSinceEpoch,
      );
    });

    test('UT-TIMER-16 two triggers at once apply each stop once', () async {
      var count = 0;
      final applier = PendingStopApplier(
        store: store,
        apply: (stop) async {
          count++;
          await Future<void>.delayed(const Duration(milliseconds: 5));
          return true;
        },
      );
      await store.add(_stop('a', DateTime.utc(2026, 11, 18, 4)));
      await store.add(_stop('b', DateTime.utc(2026, 11, 18, 5)));
      await Future.wait([applier.run(), applier.run()]);
      expect(count, 2);
    });

    test('a stop that fails to apply is kept for the next run', () async {
      var fail = true;
      final applier = PendingStopApplier(
        store: store,
        apply: (stop) async {
          if (fail) throw StateError('db busy');
          return true;
        },
      );
      await store.add(_stop('a', DateTime.utc(2026, 11, 18, 4)));
      await applier.run();
      expect(await store.readAll(), hasLength(1));
      fail = false;
      await applier.run();
      expect(await store.readAll(), isEmpty);
    });
  });

  group('the Stop handler and the open app', () {
    const payload = TimerPayload(recordType: 'activity', recordId: 'r1');

    Future<void> press() => recordTimerStop(
      store: store,
      payload: payload,
      clock: clock,
      readZoneId: () async => 'Asia/Kolkata',
    );

    test('UT-TIMER-15 with no port registered the handler still writes the '
        'entry without an error', () async {
      await press();
      final entries = await store.readAll();
      expect(entries.single.key, '${pendingStopKeyPrefix}r1');
      expect(entries.single.stop!.tzId, 'Asia/Kolkata');
    });

    test(
      'UT-TIMER-15 a zone that cannot be read is recorded as none',
      () async {
        await recordTimerStop(
          store: store,
          payload: payload,
          clock: clock,
          readZoneId: () async => throw StateError('no zone'),
        );
        expect((await store.readAll()).single.stop!.tzId, isNull);
      },
    );

    test('UT-TIMER-15 the handler messages the registered port', () async {
      final port = ReceivePort();
      IsolateNameServer.registerPortWithName(
        port.sendPort,
        pendingStopPortName,
      );
      final message = port.first;
      await press();
      expect(await message, 'r1');
      port.close();
    });

    test('UT-TIMER-15 open: a message applies the stop at once; locked: '
        'nothing applies until the unlock', () async {
      final id = await startRun();
      final gateway = FakeNotificationGateway();
      ProviderContainer open() => ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(t.db),
          clockProvider.overrideWithValue(clock),
          displayZoneProvider.overrideWith(_FixedZone.new),
          notificationGatewayProvider.overrideWithValue(gateway),
          pendingStopStoreProvider.overrideWithValue(store),
        ],
      );
      final press1 = recordTimerStop(
        store: store,
        payload: TimerPayload(recordType: 'activity', recordId: id),
        clock: FakeClock(DateTime.utc(2026, 11, 18, 4)),
        readZoneId: () async => 'Asia/Kolkata',
      );

      // Locked: no container, so no port; the entry waits.
      await press1;
      expect((await t.db.activitiesDao.byId(id))!.isOngoing, isTrue);
      expect(await store.readAll(), hasLength(1));

      // Unlock: the applier runs and applies it.
      final unlocked = open();
      addTearDown(unlocked.dispose);
      await unlocked.read(pendingStopApplierProvider).run();
      expect((await t.db.activitiesDao.byId(id))!.isOngoing, isFalse);

      // Open: a second timer's Stop reaches the app by message.
      final id2 = await service.start(
        TimerRecordType.activity,
        const TimerInput(profileId: 'p1', activityType: ActivityType.walk),
      );
      await recordTimerStop(
        store: store,
        payload: TimerPayload(recordType: 'activity', recordId: id2),
        clock: FakeClock(DateTime.utc(2026, 11, 18, 5)),
        readZoneId: () async => 'Asia/Kolkata',
      );
      await waitUntil(
        () async => !(await t.db.activitiesDao.byId(id2))!.isOngoing,
        what: 'the stop to be applied',
      );
      expect((await t.db.activitiesDao.byId(id2))!.isOngoing, isFalse);
      expect(await store.readAll(), isEmpty);
    });
  });
}
