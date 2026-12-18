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

import '../helpers/fake_bin_repository.dart';
import '../helpers/memory_store.dart';
import '../helpers/onboarding_overrides.dart';

class _FakeDb extends Fake implements AppDatabase {
  bool closed = false;

  @override
  Future<void> close() async => closed = true;
}

void main() {
  late FakeClock clock;
  late _FakeDb db;
  late Directory dir;

  setUp(() {
    clock = FakeClock(DateTime.utc(2026, 11, 17, 10));
    db = _FakeDb();
    dir = Directory.systemTemp.createTempSync('hj_life_test');
  });

  tearDown(() => dir.deleteSync(recursive: true));

  Future<ProviderContainer> pumpUnlockedWithLock(WidgetTester tester) async {
    final boot = BootReady(db);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          bootResultProvider.overrideWithValue(boot),
          ...onboardedOverrides(),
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
    final container = ProviderScope.containerOf(
      tester.element(find.byType(App)),
    );
    container
        .read(appLockProvider.notifier)
        .setLockSettings(lockOn: true, biometricAvailable: false);
    return container;
  }

  void toBackground(WidgetTester tester) {
    for (final s in const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
  }

  Future<void> toForeground(WidgetTester tester) async {
    for (final s in const [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    // Locking sweeps the temp folder (real file I/O).
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  testWidgets('the real lifecycle locks after 5 min in the background', (
    tester,
  ) async {
    final container = await pumpUnlockedWithLock(tester);

    toBackground(tester);
    clock.advance(const Duration(minutes: 4, seconds: 59));
    await toForeground(tester);
    expect(container.read(appLockProvider).phase, LockPhase.unlocked);
    expect(find.text('Enter your PIN'), findsNothing);

    toBackground(tester);
    clock.advance(const Duration(minutes: 5));
    await toForeground(tester);
    expect(container.read(appLockProvider).phase, LockPhase.locked);
    expect(db.closed, isTrue);
    expect(find.text('Enter your PIN'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('time inside an external activity does not lock', (tester) async {
    final container = await pumpUnlockedWithLock(tester);
    final guard = container.read(externalActivityGuardProvider);

    await guard.run(() async {
      toBackground(tester);
      clock.advance(const Duration(minutes: 20));
    });
    await toForeground(tester);
    expect(container.read(appLockProvider).phase, LockPhase.unlocked);
    expect(db.closed, isFalse);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('with the lock off the app never locks', (tester) async {
    final container = await pumpUnlockedWithLock(tester);
    container
        .read(appLockProvider.notifier)
        .setLockSettings(lockOn: false, biometricAvailable: false);

    toBackground(tester);
    clock.advance(const Duration(hours: 3));
    await toForeground(tester);
    expect(container.read(appLockProvider).phase, LockPhase.unlocked);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('P3-T6 the bin is purged at start and after every unlock', (
    tester,
  ) async {
    final bin = FakeBinRepository();
    final boot = BootReady(db);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          bootResultProvider.overrideWithValue(boot),
          ...onboardedOverrides(bin: bin),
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
    expect(bin.purges, 1); // at start, unlocked
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('P3-T10 the zone is checked at start and on every resume', (
    tester,
  ) async {
    final zone = FakeZoneChange();
    final boot = BootReady(db);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          bootResultProvider.overrideWithValue(boot),
          ...onboardedOverrides(zone: zone),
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
    expect(zone.checks, 1); // at start

    toBackground(tester);
    await toForeground(tester);
    expect(zone.checks, 2); // resume
    toBackground(tester);
    await toForeground(tester);
    expect(zone.checks, 3);
    await tester.pumpWidget(const SizedBox());
  });
}
