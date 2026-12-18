import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/app/lifecycle.dart';
import 'package:health_journal/core/crypto/master_key_vault.dart';
import 'package:health_journal/core/crypto/pin_kdf.dart';
import 'package:health_journal/core/db/app_boot.dart';
import 'package:health_journal/core/db/app_database.dart';
import 'package:health_journal/core/files/temp_files.dart';
import 'package:health_journal/core/security/app_lock_controller.dart';
import 'package:health_journal/core/security/external_activity_guard.dart';
import 'package:health_journal/core/security/lockout_policy.dart';
import 'package:health_journal/core/security/security_providers.dart';
import 'package:health_journal/core/time/clock.dart';

import '../../helpers/memory_store.dart';

class _FakeDb extends Fake implements AppDatabase {
  bool closed = false;

  @override
  Future<void> close() async => closed = true;
}

void main() {
  group('auto-lock tracker', () {
    late FakeClock clock;
    late ExternalActivityGuard guard;
    late bool lockOn;
    late int locks;
    late AutoLockTracker tracker;

    setUp(() {
      clock = FakeClock(DateTime.utc(2026, 11, 17, 10));
      guard = ExternalActivityGuard();
      lockOn = true;
      locks = 0;
      tracker = AutoLockTracker(
        clock: clock,
        guard: guard,
        lockOn: () => lockOn,
        lock: () async => locks++,
      );
    });

    test('UT-LOCK-07 4 min 59 s does not lock, 5 min 0 s does', () async {
      tracker.onBackground();
      clock.advance(const Duration(minutes: 4, seconds: 59));
      await tracker.onForeground();
      expect(locks, 0);

      tracker.onBackground();
      clock.advance(const Duration(minutes: 5));
      await tracker.onForeground();
      expect(locks, 1);
    });

    test('UT-LOCK-07 the stored time is cleared on every return', () async {
      tracker.onBackground();
      clock.advance(const Duration(minutes: 1));
      await tracker.onForeground();
      clock.advance(const Duration(minutes: 30));
      await tracker.onForeground();
      expect(locks, 0);
    });

    test('UT-LOCK-07 paused then hidden keep the first time', () async {
      tracker.onBackground();
      clock.advance(const Duration(minutes: 3));
      tracker.onBackground();
      clock.advance(const Duration(minutes: 2));
      await tracker.onForeground();
      expect(locks, 1);
    });

    test(
      'UT-LOCK-08 20 min inside an external activity does not lock',
      () async {
        await guard.run(() async {
          tracker.onBackground();
          clock.advance(const Duration(minutes: 20));
        });
        await tracker.onForeground();
        expect(locks, 0);
        expect(guard.active, isFalse);
      },
    );

    test('UT-LOCK-08 the guard is cleared when the action throws', () async {
      await expectLater(
        guard.run<void>(() async => throw StateError('x')),
        throwsStateError,
      );
      expect(guard.active, isFalse);
    });

    test('UT-LOCK-09 with the lock off nothing ever locks', () async {
      lockOn = false;
      tracker.onBackground();
      clock.advance(const Duration(hours: 2));
      await tracker.onForeground();
      expect(locks, 0);
    });
  });

  group('AppLockController', () {
    late MemoryStore vaultStore;
    late MasterKeyVault vault;
    late FakeClock clock;
    late Directory tempDir;
    late _FakeDb openedDb;
    late ProviderContainer container;

    setUp(() async {
      vaultStore = MemoryStore();
      vault = MasterKeyVault(
        vault: vaultStore,
        bio: MemoryStore(),
        pinParams: const PinKdfParams(m: 64, t: 1, p: 1),
      );
      clock = FakeClock(DateTime.utc(2026, 11, 17, 10));
      tempDir = Directory.systemTemp.createTempSync('hj_lock_test');
      openedDb = _FakeDb();
      await vault.createInitial();
      await vault.enableLock('1234', withBiometric: false);
      container = ProviderContainer(
        overrides: [
          bootResultProvider.overrideWithValue(
            const BootLocked(biometricAvailable: false),
          ),
          masterKeyVaultProvider.overrideWithValue(vault),
          lockoutPolicyProvider.overrideWithValue(
            LockoutPolicy(store: vaultStore, clock: clock),
          ),
          tempFilesProvider.overrideWithValue(TempFiles(tempDir)),
          clockProvider.overrideWithValue(clock),
          databaseFileProvider.overrideWithValue(
            () async => File('${tempDir.path}/unused.db'),
          ),
          databaseOpenerProvider.overrideWithValue((file, key) async {
            expect(key, hasLength(64));
            return openedDb;
          }),
        ],
      );
    });

    tearDown(() {
      container.dispose();
      tempDir.deleteSync(recursive: true);
    });

    AppLockController controller() => container.read(appLockProvider.notifier);

    test('a locked start stays locked with no database', () {
      final state = container.read(appLockProvider);
      expect(state.phase, LockPhase.locked);
      expect(state.lockOn, isTrue);
      expect(state.database, isNull);
    });

    test(
      'the right PIN opens the database and the wrong one is counted',
      () async {
        final wrong = await controller().unlockWithPin('9999');
        expect(wrong.outcome, UnlockOutcome.wrongPin);
        expect(wrong.lockout?.failCount, 1);
        expect(container.read(appLockProvider).phase, LockPhase.locked);

        final ok = await controller().unlockWithPin('1234');
        expect(ok.outcome, UnlockOutcome.success);
        final state = container.read(appLockProvider);
        expect(state.phase, LockPhase.unlocked);
        expect(state.database, same(openedDb));
        expect(container.read(databaseProvider), same(openedDb));
        final policy = container.read(lockoutPolicyProvider);
        expect((await policy.status()).failCount, 0);
      },
    );

    test(
      'five wrong PINs start a wait and the keypad attempt is refused',
      () async {
        for (var i = 0; i < 5; i++) {
          await controller().unlockWithPin('0000');
        }
        final refused = await controller().unlockWithPin('1234');
        expect(refused.outcome, UnlockOutcome.lockedOut);
        expect(refused.lockout?.remaining, const Duration(seconds: 30));
        clock.advance(const Duration(seconds: 31));
        final ok = await controller().unlockWithPin('1234');
        expect(ok.outcome, UnlockOutcome.success);
      },
    );

    test(
      'UT-LOCK-10 locking closes the DB, zeroes the key and drops providers',
      () async {
        await controller().unlockWithPin('1234');
        final key = controller().sessionKeyForTest!;
        expect(key.any((b) => b != 0), isTrue);
        var builds = 0;
        final dependent = Provider<int>((ref) {
          ref.watch(databaseProvider);
          return ++builds;
        });
        expect(container.read(dependent), 1);
        File('${tempDir.path}/leftover.tmp').writeAsStringSync('x');

        await controller().lock();

        expect(openedDb.closed, isTrue);
        expect(key.every((b) => b == 0), isTrue);
        expect(controller().sessionKeyForTest, isNull);
        expect(container.read(appLockProvider).phase, LockPhase.locked);
        expect(container.read(appLockProvider).database, isNull);
        expect(() => container.read(dependent), throwsA(anything));
        expect(builds, 1);
        expect(tempDir.listSync(), isEmpty);
      },
    );

    test('lock does nothing when the lock is switched off', () async {
      await controller().unlockWithPin('1234');
      controller().setLockSettings(lockOn: false, biometricAvailable: false);
      await controller().lock();
      expect(container.read(appLockProvider).phase, LockPhase.unlocked);
      expect(openedDb.closed, isFalse);
    });
  });
}
