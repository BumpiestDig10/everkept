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
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/core/time/time_providers.dart';
import 'package:health_journal/core/time/zone_ref.dart';
import 'package:health_journal/core/notifications/notification_providers.dart';
import 'package:health_journal/core/notifications/pending_timer_stops.dart';
import 'package:health_journal/core/security/app_lock_controller.dart';
import 'package:health_journal/core/security/lockout_policy.dart';
import 'package:health_journal/core/security/secure_window.dart';
import 'package:health_journal/core/security/security_providers.dart';
import 'package:health_journal/features/activities/domain/activity.dart';
import 'package:health_journal/features/reminders/providers.dart';
import 'package:health_journal/features/timers/data/timer_notification_sync.dart';
import 'package:health_journal/features/timers/domain/timer_models.dart';
import 'package:health_journal/features/timers/notification_providers.dart';
import 'package:health_journal/features/timers/data/timer_service.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/seed.dart';
import '../../helpers/fake_async_prefs.dart';
import '../../helpers/fake_notification_gateway.dart';
import '../../helpers/fake_platform.dart';
import '../../helpers/memory_store.dart';
import '../../helpers/onboarding_overrides.dart';

/// The real lock controller with test-only ways to lock and unlock, so the
/// test needs no PIN or vault.
class _Lock extends AppLockController {
  _Lock(this._first);

  final AppDatabase _first;

  @override
  AppLockState build() => AppLockState(
    phase: LockPhase.unlocked,
    lockOn: true,
    biometricAvailable: false,
    database: _first,
  );

  void lockNow() =>
      state = state.copyWith(phase: LockPhase.locked, clearDatabase: true);

  void unlockNow(AppDatabase db) =>
      state = state.copyWith(phase: LockPhase.unlocked, database: db);
}

class _FixedZone extends DisplayZoneController {
  @override
  Future<ZoneRef> build() async => ZoneRef.iana('Asia/Kolkata');
}

void main() {
  testWidgets('UT-NOT-05 the running timer\'s notification returns after '
      'Settings → Notifications off and on, also after a lock and unlock', (
    tester,
  ) async {
    // One file, opened twice: the unlock opens the journal again.
    final dir = Directory.systemTemp.createTempSync('hj_timer_return');
    final file = File('${dir.path}/journal.db');
    final db = AppDatabase(NativeDatabase(file));
    await addProfile(db, 'p0');
    final gateway = FakeNotificationGateway();
    addTearDown(() => dir.deleteSync(recursive: true));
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
    final id =
        await TimerService(
          db,
          FakeClock(DateTime.utc(2026, 12, 16, 10)),
          () async => ZoneRef.iana('Asia/Kolkata'),
        ).start(
          TimerRecordType.activity,
          const TimerInput(profileId: 'p0', activityType: ActivityType.walk),
        );
    Future<void> settle() async {
      for (var i = 0; i < 10; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    await settle();
    final nid = timerNotificationId(id);
    expect(gateway.shown.keys, contains(nid), reason: 'posted at the start');

    Future<void> offAndOn() async {
      unawaited(
        GoRouter.of(tester.element(find.byType(NavigationBar)))
            .push('/settings'),
      );
      await tester.pumpAndSettle();
      final master = find.widgetWithText(SwitchListTile, 'Notifications');
      await tester.scrollUntilVisible(
        master,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(master);
      await tester.pumpAndSettle();
      await tester.tap(master);
      await settle();
      expect(gateway.shown, isEmpty);

      await tester.tap(master);
      await settle();
      expect(gateway.shown.keys, contains(nid), reason: 'posted again');
    }

    await offAndOn();

    final lock = ProviderScope.containerOf(
      tester.element(find.byType(App)),
    ).read(appLockProvider.notifier) as _Lock;
    lock.lockNow();
    await settle();
    await tester.pumpAndSettle();
    final reopened = AppDatabase(NativeDatabase(file));
    lock.unlockNow(reopened);
    await tester.pumpAndSettle();
    await settle();

    await offAndOn();
    await tester.pumpWidget(const SizedBox());
    // drift drops a cancelled stream on a zero-length timer.
    await tester.pump(const Duration(milliseconds: 1));
    unawaited(db.close());
    unawaited(reopened.close());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('UT-NOT-05 with Android\'s setting off nothing counts as shown; '
      'allowed again, the switch stays Off until it is turned on', (
    tester,
  ) async {
    final dir = Directory.systemTemp.createTempSync('hj_timer_allowed');
    addTearDown(() => dir.deleteSync(recursive: true));
    final db = AppDatabase(NativeDatabase.memory());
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
    // Android 12: a block counts without having asked first (Q-94).
    final gateway = FakeNotificationGateway(allowed: false)..sdk = 32;
    final boot = BootReady(db);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          bootResultProvider.overrideWithValue(boot),
          ...onboardedOverrides(),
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
    Future<void> settle() async {
      for (var i = 0; i < 10; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    Future<void> leaveAndReturn({required bool allowed}) async {
      for (final state in const [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await settle();
      gateway.allowed = allowed;
      for (final state in const [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await settle();
    }

    await tester.pumpAndSettle();
    final id =
        await TimerService(
          db,
          FakeClock(DateTime.utc(2026, 12, 16, 10)),
          () async => ZoneRef.iana('Asia/Kolkata'),
        ).start(
          TimerRecordType.activity,
          const TimerInput(profileId: 'p0', activityType: ActivityType.walk),
        );
    await settle();
    expect(gateway.shown, isEmpty);

    gateway.calls.clear();
    await leaveAndReturn(allowed: true);
    final nid = timerNotificationId(id);
    // The app's switch went Off with the block and stays Off (Q-93, Q-94).
    expect(gateway.shown, isEmpty);
    expect(gateway.scheduled, isEmpty);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(App)),
    );
    unawaited(container.read(setNotificationsEnabledProvider)(true));
    await settle();
    expect(gateway.shown.keys, contains(nid), reason: 'posted once on');
    expect(
      gateway.calls.where((call) => call.startsWith('schedule:')),
      isNotEmpty,
      reason: 'the reminders are planned again',
    );

    // Off and on in one visit: Android dropped the notification, and the app
    // never saw the setting off.
    gateway.shown.clear();
    await leaveAndReturn(allowed: true);
    expect(gateway.shown.keys, contains(nid), reason: 'posted again');

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 1));
    unawaited(db.close());
    await tester.pump(const Duration(milliseconds: 1));
  });
}
