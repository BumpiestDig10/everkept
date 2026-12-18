import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:health_journal/app/app.dart';
import 'package:health_journal/core/db/app_boot.dart';
import 'package:health_journal/core/db/app_database.dart';
import 'package:health_journal/core/files/temp_files.dart';
import 'package:health_journal/core/notifications/notification_providers.dart';
import 'package:health_journal/core/notifications/pending_timer_stops.dart';
import 'package:health_journal/core/security/app_lock_controller.dart';
import 'package:health_journal/core/security/lockout_policy.dart';
import 'package:health_journal/core/security/secure_window.dart';
import 'package:health_journal/core/security/security_providers.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/core/time/time_providers.dart';
import 'package:health_journal/core/time/zone_ref.dart';
import 'package:health_journal/features/activities/domain/activity.dart';
import 'package:health_journal/features/timers/data/timer_service.dart';
import 'package:health_journal/features/timers/domain/timer_models.dart';
import 'package:health_journal/features/timers/notification_providers.dart';
import 'package:material_ui/material_ui.dart';

import '../core/db/seed.dart';
import '../helpers/fake_async_prefs.dart';
import '../helpers/fake_notification_gateway.dart';
import '../helpers/fake_platform.dart';
import '../helpers/memory_store.dart';
import '../helpers/onboarding_overrides.dart';

class _FixedZone extends DisplayZoneController {
  @override
  Future<ZoneRef> build() async => ZoneRef.iana('Asia/Kolkata');
}

/// The real lock controller with test-only ways to lock and unlock.
class _Lock extends AppLockController {
  _Lock(this._db);

  final AppDatabase _db;

  @override
  AppLockState build() => AppLockState(
    phase: LockPhase.unlocked,
    lockOn: true,
    biometricAvailable: false,
    database: _db,
  );

  void lockNow() =>
      state = state.copyWith(phase: LockPhase.locked, clearDatabase: true);

  void unlockNow() =>
      state = state.copyWith(phase: LockPhase.unlocked, database: _db);
}

void main() {
  late AppDatabase db;
  late FakeNotificationGateway gateway;
  late Directory dir;

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  // Android 12 unless a case says otherwise: there a block needs no "asked".
  Future<void> start(
    WidgetTester tester, {
    required bool allowed,
    int sdk = 32,
  }) async {
    dir = Directory.systemTemp.createTempSync('hj_block');
    addTearDown(() => dir.deleteSync(recursive: true));
    db = AppDatabase(NativeDatabase.memory());
    await addProfile(db, 'p0');
    await db
        .into(db.reminders)
        .insert(
          RemindersCompanion.insert(
            id: 'r1',
            profileId: 'p0',
            reminderType: 'sleep',
            minute: const Value(22 * 60),
            createdUtcMs: 1,
            updatedUtcMs: 1,
          ),
        );
    gateway = FakeNotificationGateway(allowed: allowed)..sdk = sdk;
    final boot = BootReady(db);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          bootResultProvider.overrideWithValue(boot),
          ...onboardedOverrides(),
          appLockProvider.overrideWith(() => _Lock(db)),
          lockoutPolicyProvider.overrideWithValue(
            LockoutPolicy(
              store: MemoryStore(),
              clock: FakeClock(DateTime.utc(2026, 12, 16, 10)),
            ),
          ),
          pendingStopStoreProvider.overrideWithValue(
            PrefsPendingStopStore(FakeAsyncPrefs()),
          ),
          notificationGatewayProvider.overrideWithValue(gateway),
          displayZoneProvider.overrideWith(_FixedZone.new),
          tempFilesProvider.overrideWithValue(TempFiles(dir)),
          secureWindowGatewayProvider.overrideWithValue(FakeSecureWindow()),
        ],
        child: App(boot: boot),
      ),
    );
    await tester.pumpAndSettle();
    await settle(tester);
  }

  Future<void> leaveAndReturn(
    WidgetTester tester, {
    required bool allowed,
  }) async {
    for (final state in const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    gateway.allowed = allowed;
    for (final state in const [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await settle(tester);
  }

  Future<void> expectOff(WidgetTester tester) async {
    expect(
      await tester.runAsync(() => db.settingsDao.get(notifEnabledKey)),
      '0',
    );
    expect(gateway.scheduled, isEmpty);
    final row = await tester.runAsync(() => db.remindersDao.byId('r1'));
    expect(row!.enabled, isTrue, reason: 'the reminder keeps its own switch');
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 1));
    unawaited(db.close());
    await tester.pump(const Duration(milliseconds: 1));
  }

  testWidgets('UT-NOT-07 blocked at start: the switch is stored Off; allowed '
      'again it stays Off', (tester) async {
    await start(tester, allowed: false);
    await expectOff(tester);
    await leaveAndReturn(tester, allowed: true);
    await expectOff(tester);
    await finish(tester);
  });

  testWidgets('UT-NOT-07 blocked at a return: the switch goes Off and the '
      'alarms are cancelled', (tester) async {
    await start(tester, allowed: true);
    expect(gateway.scheduled, isNotEmpty);
    await leaveAndReturn(tester, allowed: false);
    await expectOff(tester);
    expect(gateway.calls, contains('cancelAll'));
    await finish(tester);
  });

  testWidgets('UT-NOT-07 blocked at an unlock: the switch goes Off', (
    tester,
  ) async {
    await start(tester, allowed: true);
    final lock = ProviderScope.containerOf(
      tester.element(find.byType(App)),
    ).read(appLockProvider.notifier) as _Lock;
    lock.lockNow();
    await settle(tester);
    gateway.allowed = false;
    lock.unlockNow();
    await tester.pumpAndSettle();
    await settle(tester);
    await expectOff(tester);
    await finish(tester);
  });

  testWidgets('UT-NOT-07 Android 13, not asked yet: nothing changes; once the '
      'explanation is answered, a block turns the switch Off', (tester) async {
    await start(tester, allowed: false, sdk: 33);
    Future<String?> stored() =>
        tester.runAsync<String?>(() => db.settingsDao.get(notifEnabledKey));
    expect(await stored(), isNull, reason: 'the switch keeps its value');
    expect(gateway.scheduled, isNotEmpty);

    unawaited(
      GoRouter.of(tester.element(find.byType(NavigationBar)))
          .push('/more/reminders/new?type=food'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await settle(tester);
    await tester.tap(find.text('Not now'));
    await settle(tester);
    await leaveAndReturn(tester, allowed: false);
    await expectOff(tester);
    await finish(tester);
  });

  testWidgets('UT-NOT-07 [Allow] that ends allowed turns the switch On, plans '
      'the reminders and posts the timer', (tester) async {
    await start(tester, allowed: false);
    await expectOff(tester);
    await tester.runAsync(
      () =>
          TimerService(
            db,
            FakeClock(DateTime.utc(2026, 12, 16, 10)),
            () async => ZoneRef.iana('Asia/Kolkata'),
          ).start(
            TimerRecordType.activity,
            const TimerInput(profileId: 'p0', activityType: ActivityType.walk),
          ),
    );
    await settle(tester);
    await tester.tap(find.text('Allow'));
    await settle(tester);
    await leaveAndReturn(tester, allowed: true);
    expect(
      await tester.runAsync<String?>(() => db.settingsDao.get(notifEnabledKey)),
      '1',
    );
    expect(gateway.scheduled, isNotEmpty);
    expect(gateway.shown, isNotEmpty);
    await finish(tester);
  });
}
