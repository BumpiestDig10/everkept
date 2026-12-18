import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/app/app.dart';
import 'package:health_journal/core/db/app_boot.dart';
import 'package:health_journal/core/db/app_database.dart';
import 'package:health_journal/core/files/temp_files.dart';
import 'package:health_journal/core/security/app_lock_controller.dart';
import 'package:health_journal/core/security/lockout_policy.dart';
import 'package:health_journal/core/security/security_providers.dart';
import 'package:health_journal/core/time/clock.dart';
import 'package:health_journal/core/time/zone_change_detector.dart';
import 'package:health_journal/features/reminders/data/reminder_scheduler.dart';
import 'package:health_journal/features/reminders/providers.dart';

import '../helpers/memory_store.dart';
import '../helpers/onboarding_overrides.dart';

class _FakeDb extends Fake implements AppDatabase {
  @override
  Future<void> close() async {}
}

/// Counts the plans without touching a database or the plugin.
class _CountingScheduler extends Fake implements ReminderScheduler {
  int runs = 0;

  @override
  Future<void> rescheduleAll() async => runs++;
}

/// A zone check that can be told to find a changed zone; it counts its runs.
class _Zone extends FakeZoneChange {
  bool changeOnNextCheck = false;

  @override
  Future<void> check() async {
    await super.check();
    if (changeOnNextCheck) {
      changeOnNextCheck = false;
      state = const ZoneChange(from: 'Asia/Kolkata', to: 'America/New_York');
    }
  }
}

/// The real lock controller with two test-only ways to change its phase, so
/// the test needs no PIN, vault or database file.
class _TestLock extends AppLockController {
  _TestLock(this._db);

  final AppDatabase _db;

  void lockNow() => state = state.copyWith(
    phase: LockPhase.locked,
    lockOn: true,
    clearDatabase: true,
  );

  void unlockNow() => state = AppLockState(
    phase: LockPhase.unlocked,
    lockOn: true,
    biometricAvailable: false,
    database: _db,
  );
}

void main() {
  late FakeClock clock;
  late _FakeDb db;
  late Directory dir;
  late _CountingScheduler scheduler;
  late _Zone zone;

  setUp(() {
    clock = FakeClock(DateTime.utc(2026, 11, 17, 10));
    db = _FakeDb();
    dir = Directory.systemTemp.createTempSync('hj_life_rem_test');
    scheduler = _CountingScheduler();
    zone = _Zone();
  });
  tearDown(() => dir.deleteSync(recursive: true));

  Future<ProviderContainer> pump(WidgetTester tester) async {
    final boot = BootReady(db);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          bootResultProvider.overrideWithValue(boot),
          ...onboardedOverrides(zone: zone),
          appLockProvider.overrideWith(() => _TestLock(db)),
          reminderSchedulerProvider.overrideWithValue(scheduler),
          lockoutPolicyProvider.overrideWithValue(
            LockoutPolicy(store: MemoryStore(), clock: clock),
          ),
          tempFilesProvider.overrideWithValue(TempFiles(dir)),
          clockProvider.overrideWithValue(clock),
        ],
        child: App(boot: boot),
      ),
    );
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(tester.element(find.byType(App)));
  }

  Future<void> resume(WidgetTester tester) async {
    for (final s in const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pumpAndSettle();
  }

  testWidgets('UT-REM-15 a resume with the zone changed plans the reminders '
      'once', (tester) async {
    await pump(tester);
    expect(scheduler.runs, 1); // the start, unlocked
    zone.changeOnNextCheck = true;
    await resume(tester);
    expect(zone.checks, 2);
    expect(scheduler.runs, 2);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('UT-REM-15 a resume with the same zone does not plan them', (
    tester,
  ) async {
    await pump(tester);
    expect(scheduler.runs, 1);
    await resume(tester);
    await resume(tester);
    expect(zone.checks, 3);
    expect(scheduler.runs, 1);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('UT-REM-15 a zone change seen while locked plans nothing; the '
      'unlock plans them', (tester) async {
    final container = await pump(tester);
    final lock = container.read(appLockProvider.notifier) as _TestLock;
    expect(scheduler.runs, 1);
    expect(zone.checks, 1);

    lock.lockNow();
    await tester.pumpAndSettle();
    zone.changeOnNextCheck = true;
    await resume(tester);
    // Locked: the zone is not even read, and nothing is planned.
    expect(zone.checks, 1);
    expect(scheduler.runs, 1);

    lock.unlockNow();
    await tester.pumpAndSettle();
    // The unlock plans, and its zone check finds the change.
    expect(zone.checks, 2);
    expect(scheduler.runs, greaterThanOrEqualTo(2));
    await tester.pumpWidget(const SizedBox());
  });
}
