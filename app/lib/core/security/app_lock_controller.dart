import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../crypto/hkdf.dart';
import '../crypto/master_key_vault.dart';
import '../crypto/pin_sealed_key.dart';
import '../db/app_boot.dart';
import '../db/app_database.dart';
import '../errors/app_error.dart';
import '../logging/log.dart';
import '../notifications/notification_providers.dart'
    show notificationGatewayProvider;
import 'app_lock_state.dart';
import 'secure_window.dart';
import 'security_providers.dart';

export 'app_lock_state.dart';

/// The open/locked state of the journal (`04_ARCHITECTURE.md` §5).
///
/// Unlocked means the database is open and the master key is in memory. Locking
/// closes the database, zeroes the key buffer, empties the temp folder and
/// clears [databaseProvider], which invalidates every provider built on it.
class AppLockController extends Notifier<AppLockState> {
  Uint8List? _sessionKey;

  /// The master key buffer of the open session (tests check it is zeroed).
  @visibleForTesting
  Uint8List? get sessionKeyForTest => _sessionKey;

  @override
  AppLockState build() {
    final boot = ref.watch(bootResultProvider);
    return switch (boot) {
      BootReady(:final database) => AppLockState(
        phase: LockPhase.unlocked,
        lockOn: false,
        biometricAvailable: false,
        database: database,
      ),
      BootLocked(:final biometricAvailable) => AppLockState(
        phase: LockPhase.locked,
        lockOn: true,
        biometricAvailable: biometricAvailable,
      ),
      BootFatal() => const AppLockState(
        phase: LockPhase.locked,
        lockOn: false,
        biometricAvailable: false,
      ),
    };
  }

  /// Records that the lock was switched on or off, or that fingerprint unlock
  /// was switched on or off (called by the settings flows).
  void setLockSettings({
    required bool lockOn,
    required bool biometricAvailable,
  }) {
    state = state.copyWith(
      lockOn: lockOn,
      biometricAvailable: lockOn && biometricAvailable,
    );
  }

  /// Unlocks with [pin]. A running lockout wait is respected, a wrong PIN is
  /// counted (`06` §3).
  Future<UnlockResult> unlockWithPin(String pin) async {
    final read = await _readKeyWithPin(pin);
    final key = read.key;
    if (key == null) return read;
    return _open(key);
  }

  /// Unlocks with the fingerprint (allowed during a PIN wait, `06` §2.5).
  Future<UnlockResult> unlockWithBiometric() async {
    final read = await _readKeyWithBiometric();
    final key = read.key;
    if (key == null) return read;
    return _open(key);
  }

  /// A fresh unlock for a settings change (`06` §2.4 "Fresh unlock"): checks
  /// the PIN like a normal unlock (wrong PINs count towards the lockout) and
  /// returns the key it read in [UnlockResult.key]. It does not touch the open
  /// session. The caller passes the key on and the controller zeroes it.
  Future<UnlockResult> freshUnlockWithPin(String pin) async {
    final read = await _readKeyWithPin(pin);
    if (read.key != null) await ref.read(lockoutPolicyProvider).recordSuccess();
    return read;
  }

  /// A fresh unlock with the fingerprint; see [freshUnlockWithPin].
  Future<UnlockResult> freshUnlockWithBiometric() async {
    final read = await _readKeyWithBiometric();
    if (read.key != null) await ref.read(lockoutPolicyProvider).recordSuccess();
    return read;
  }

  /// Turns the app lock on with [pin]. Returns how the fingerprint step ended
  /// (null when it was not asked for); a cancelled, unsupported or failed
  /// fingerprint step does not stop the lock from turning on (`06` §2.4,
  /// Q-18, D-43). Throws [AppError] (E-KEY-202 …).
  Future<BiometricOutcome?> enableLock(
    String pin, {
    required bool withBiometric,
  }) async {
    final bio = await ref
        .read(masterKeyVaultProvider)
        .enableLock(pin, withBiometric: withBiometric);
    setLockSettings(
      lockOn: true,
      biometricAvailable: bio == BiometricOutcome.success,
    );
    return bio;
  }

  /// Turns fingerprint unlock on. [freshKey] must come from a fresh unlock; it
  /// is zeroed afterwards. Returns how it ended: [BiometricOutcome.success]
  /// when it is on now, `cancelled` when the user closed the prompt,
  /// `unsupported` on a phone that refuses the key (D-43).
  Future<BiometricOutcome> enableBiometric(Uint8List freshKey) async {
    final BiometricOutcome outcome;
    try {
      outcome = await ref
          .read(masterKeyVaultProvider)
          .enableBiometric(freshKey);
    } finally {
      freshKey.fillRange(0, freshKey.length, 0);
    }
    if (outcome == BiometricOutcome.success) {
      setLockSettings(lockOn: state.lockOn, biometricAvailable: true);
      state = state.copyWith(offerFingerprint: false);
    }
    return outcome;
  }

  /// Turns fingerprint unlock off (best effort for the fingerprint store,
  /// `06` §2.1).
  Future<void> disableBiometric() async {
    await ref.read(masterKeyVaultProvider).disableBiometric();
    setLockSettings(lockOn: state.lockOn, biometricAvailable: false);
  }

  /// Replaces the PIN. [freshKey] must come from a fresh unlock; it is zeroed
  /// afterwards.
  Future<void> changePin(String newPin, Uint8List freshKey) async {
    try {
      await ref.read(masterKeyVaultProvider).changePin(newPin, freshKey);
    } finally {
      freshKey.fillRange(0, freshKey.length, 0);
    }
  }

  /// Turns the app lock off. [freshKey] must come from a fresh unlock; it is
  /// zeroed afterwards.
  Future<void> disableLock(Uint8List freshKey) async {
    try {
      await ref.read(masterKeyVaultProvider).disableLock(freshKey);
    } finally {
      freshKey.fillRange(0, freshKey.length, 0);
    }
    setLockSettings(lockOn: false, biometricAvailable: false);
  }

  /// Forgot PIN (D-09): sets [newPin] after a fingerprint read of the master
  /// key, then opens the journal with that key. A cancelled or unusable
  /// fingerprint leaves everything as it was.
  Future<UnlockResult> resetPinWithBiometric(String newPin) async {
    final UnlockResult result;
    try {
      final reset = await ref
          .read(masterKeyVaultProvider)
          .resetPinWithBiometric(newPin);
      final key = reset.key;
      if (reset.outcome == BiometricOutcome.success && key != null) {
        return await _open(key);
      }
      if (reset.outcome == BiometricOutcome.invalidated) {
        await _fingerprintInvalidated();
      }
      result = UnlockResult(switch (reset.outcome) {
        BiometricOutcome.cancelled => UnlockOutcome.cancelled,
        BiometricOutcome.invalidated => UnlockOutcome.invalidated,
        _ => UnlockOutcome.unavailable,
      });
    } on AppError catch (error) {
      return UnlockResult(UnlockOutcome.failed, error: error);
    }
    return result;
  }

  /// Erases everything (F-28, `06_SECURITY.md` §2.4): closes the database,
  /// deletes the database file and its `-wal`, `-shm` and `-journal` files,
  /// empties both secure stores, clears the small preferences, deletes the
  /// temp folder, and then starts again as on a first launch (new key, new
  /// empty encrypted database, unlocked, lock off). Throws [AppError].
  Future<void> wipeAll() async {
    try {
      // First of all, every scheduled and shown notification goes, while the
      // database still exists (owner Q-81). A failure is only logged.
      try {
        await ref.read(notificationGatewayProvider).cancelAll();
      } on Object catch (error) {
        Log.e('notifications', 'E-NOT-707', error);
      }
      final database = state.database;
      final key = _sessionKey;
      _sessionKey = null;
      state = state.copyWith(phase: LockPhase.locked, clearDatabase: true);
      key?.fillRange(0, key.length, 0);
      await _closeForWipe(database);

      final file = await ref.read(databaseFileProvider)();
      for (final suffix in const ['', '-wal', '-shm', '-journal']) {
        final part = File('${file.path}$suffix');
        if (await part.exists()) await part.delete();
      }
      final vault = ref.read(masterKeyVaultProvider);
      await vault.wipe();
      await ref.read(smallPrefsProvider).clear();
      await _applyDefaultScreenSetting();
      final temp = ref.read(tempFilesProvider);
      if (await temp.root.exists()) await temp.root.delete(recursive: true);

      final boot = await bootApp(
        vault: vault,
        temp: temp,
        databaseFile: ref.read(databaseFileProvider),
        openDatabase: ref.read(databaseOpenerProvider),
      );
      switch (boot) {
        case BootReady(:final database):
          state = AppLockState(
            phase: LockPhase.unlocked,
            lockOn: false,
            biometricAvailable: false,
            database: database,
          );
        case BootFatal(:final error):
          throw error;
        case BootLocked():
          throw const AppError.unexpected();
      }
    } on AppError {
      rethrow;
    } on Object catch (error) {
      Log.e('wipe', 'E-GEN-901', error);
      throw const AppError.unexpected();
    }
  }

  /// How long `close()` may take before [_closeForWipe] closes the connection
  /// itself.
  static const Duration _closeLimit = Duration(milliseconds: 500);

  /// Closes [database] before the wipe deletes its files (P9-T10, Q-89).
  ///
  /// drift's `close()` first closes every query stream and waits until each
  /// listener got "done", and only then closes the connection. A paused
  /// listener never gets it, and Riverpod pauses the streams of the screens
  /// under the erase screen, so `close()` can stay waiting for ever. After
  /// [_closeLimit] the connection is closed directly; the streams go when
  /// their providers are dropped.
  Future<void> _closeForWipe(AppDatabase? database) async {
    if (database == null) return;
    final closed = await database
        .close()
        .then((_) => true)
        .timeout(_closeLimit, onTimeout: () => false);
    if (!closed) await database.executor.close();
  }

  /// The fingerprint key can no longer be used (a new fingerprint was enrolled
  /// or all were removed, `06` §2.4): turns fingerprint unlock off through the
  /// vault (flag first, the fingerprint store best effort) and remembers to
  /// offer it again after the next unlock.
  Future<void> _fingerprintInvalidated() async {
    final wasOn = state.biometricAvailable;
    await ref.read(masterKeyVaultProvider).disableBiometric();
    state = state.copyWith(
      biometricAvailable: false,
      offerFingerprint: wasOn ? true : null,
    );
  }

  /// Call when the offer to turn fingerprint unlock on again was shown.
  void dismissFingerprintOffer() {
    state = state.copyWith(offerFingerprint: false);
  }

  /// After a wipe the stored screenshot setting is gone, so the window goes
  /// back to the default (blocked). A failure here must not undo the wipe.
  Future<void> _applyDefaultScreenSetting() async {
    try {
      ref.invalidate(secureWindowProvider);
      await ref.read(secureWindowProvider.future);
    } on Object catch (error) {
      Log.e('wipe', 'E-GEN-901', error);
    }
  }

  Future<UnlockResult> _readKeyWithPin(String pin) async {
    final policy = ref.read(lockoutPolicyProvider);
    final wait = await policy.status();
    if (wait.isLocked) {
      return UnlockResult(UnlockOutcome.lockedOut, lockout: wait);
    }
    // Debug-only timing of the Argon2id unlock, duration only (`06` §2.3). The
    // owner checks the real figure with MT-LOCK-10 on a release build.
    final watch = Stopwatch()..start();
    try {
      final key = await ref.read(masterKeyVaultProvider).unlockWithPin(pin);
      return UnlockResult(UnlockOutcome.success, key: key);
    } on WrongPin {
      final after = await policy.recordFailure();
      return UnlockResult(UnlockOutcome.wrongPin, lockout: after);
    } on AppError catch (error) {
      return UnlockResult(UnlockOutcome.failed, error: error);
    } finally {
      Log.d('lock', 'PIN unlock took ${watch.elapsedMilliseconds} ms');
    }
  }

  Future<UnlockResult> _readKeyWithBiometric() async {
    final result = await ref.read(masterKeyVaultProvider).unlockWithBiometric();
    final key = result.key;
    if (result.outcome == BiometricOutcome.success && key != null) {
      return UnlockResult(UnlockOutcome.success, key: key);
    }
    if (result.outcome == BiometricOutcome.invalidated) {
      await _fingerprintInvalidated();
    }
    return UnlockResult(switch (result.outcome) {
      BiometricOutcome.cancelled => UnlockOutcome.cancelled,
      BiometricOutcome.invalidated => UnlockOutcome.invalidated,
      _ => UnlockOutcome.unavailable,
    });
  }

  /// Locks the journal: clears the state first (so every dependent provider
  /// drops the database), zeroes the key, closes the database and sweeps the
  /// temp folder. Does nothing when already locked or when the lock is off.
  Future<void> lock() async {
    if (state.phase == LockPhase.locked || !state.lockOn) return;
    final database = state.database;
    final key = _sessionKey;
    _sessionKey = null;
    state = state.copyWith(phase: LockPhase.locked, clearDatabase: true);
    key?.fillRange(0, key.length, 0);
    await database?.close();
    await ref.read(tempFilesProvider).sweep();
  }

  Future<UnlockResult> _open(Uint8List mk) async {
    AppDatabase? database;
    try {
      final passphrase = dbPassphraseHex(await deriveDbKey(mk));
      final file = await ref.read(databaseFileProvider)();
      database = await ref.read(databaseOpenerProvider)(file, passphrase);
      await ref.read(lockoutPolicyProvider).recordSuccess();
      await ref.read(masterKeyVaultProvider).finishInterruptedTransition(mk);
    } on AppError catch (error) {
      mk.fillRange(0, mk.length, 0);
      await database?.close();
      return UnlockResult(UnlockOutcome.failed, error: error);
    }
    _sessionKey = mk;
    state = state.copyWith(phase: LockPhase.unlocked, database: database);
    return const UnlockResult(UnlockOutcome.success);
  }
}

/// The lock state of the app.
final appLockProvider = NotifierProvider<AppLockController, AppLockState>(
  AppLockController.new,
);

/// The open database. It throws while the journal is locked, and every
/// provider that watches it is rebuilt or dropped when the lock closes it.
final databaseProvider = Provider<AppDatabase>((ref) {
  final database = ref.watch(appLockProvider.select((s) => s.database));
  if (database == null) throw StateError('The journal is locked.');
  return database;
});
