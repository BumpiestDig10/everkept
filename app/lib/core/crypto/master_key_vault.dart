import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';

import '../errors/app_error.dart';
import '../logging/log.dart';
import 'pin_kdf.dart';
import 'pin_sealed_key.dart';
import 'secure_key_value_store.dart';

/// Where the master key lives (`06_SECURITY.md` §2).
enum VaultState {
  /// Nothing stored yet: first launch.
  uninitialised,

  /// The lock is off: the master key is in the plain slot P0.
  unlockedNoLock,

  /// The lock is on: the master key is sealed with a PIN (slot P1).
  lockedPin,
}

/// The vault state plus whether fingerprint unlock is switched on.
final class VaultStatus {
  /// Creates a status.
  const VaultStatus(this.state, {this.biometricAvailable = false});

  /// The state.
  final VaultState state;

  /// True when slot B exists (`bio_enabled` is set).
  final bool biometricAvailable;
}

/// How a biometric read or write ended.
enum BiometricOutcome {
  /// It worked.
  success,

  /// The user cancelled the prompt.
  cancelled,

  /// The key is permanently unusable (new fingerprint enrolled, screen lock
  /// removed, key missing).
  invalidated,

  /// Temporarily not possible (lockout, hardware busy, nothing enrolled).
  unavailable,

  /// The phone's Keystore refuses the fingerprint key before any prompt is
  /// shown (D-43, `06` §2.1): fingerprint unlock is not available on it.
  unsupported,
}

/// The result of reading the master key through the biometric slot.
final class BiometricUnlockResult {
  /// Creates a result; [key] is set only for [BiometricOutcome.success].
  const BiometricUnlockResult(this.outcome, [this.key]);

  /// How it ended.
  final BiometricOutcome outcome;

  /// The master key on success.
  final Uint8List? key;
}

final RegExp _stackFrame = RegExp(r'^\s+at\s');

/// Sorts an error thrown by the biometric store into an outcome.
BiometricOutcome classifyBiometricError(Object error) {
  final message = error is PlatformException
      ? (error.message ?? '')
      : error.toString();
  final details = error is PlatformException ? '${error.details}' : '';
  final code = RegExp(r'Biometric authentication error \[(\d+)\]')
      .firstMatch(message)
      ?.group(1);
  // BiometricPrompt: 5 = ERROR_CANCELED, 10 = ERROR_USER_CANCELED,
  // 13 = ERROR_NEGATIVE_BUTTON.
  if (code != null && const {'5', '10', '13'}.contains(code)) {
    return BiometricOutcome.cancelled;
  }
  // Stack-frame lines (whitespace, then "at") are ignored: a frame such as
  // `getInvalidKeyException` must not look like an exception (Q-26).
  final all = [message, details]
      .expand((text) => text.split('\n'))
      .where((line) => !_stackFrame.hasMatch(line))
      .join('\n');
  const permanent = [
    'KeyPermanentlyInvalidatedException',
    'Key permanently invalidated',
    'InvalidKeyException',
    'UnrecoverableKeyException',
  ];
  if (permanent.any(all.contains)) return BiometricOutcome.invalidated;
  // The Keystore refused the key at `Cipher.init`, so no prompt was shown
  // (D-43, owner Q-25).
  const refused = ['UserNotAuthenticatedException', 'Migration failed'];
  if (refused.any(all.contains)) return BiometricOutcome.unsupported;
  return BiometricOutcome.unavailable;
}

/// Holds the master key in its slots and moves it between them
/// (`06_SECURITY.md` §2.2–2.4). Every transition writes the new slot first,
/// verifies it, and only then deletes the old one.
///
/// Vault-store read failures become [AppError] E-KEY-201 and are never
/// treated as "no key"; write failures become E-KEY-202.
class MasterKeyVault {
  /// Creates a vault over a plain [vault] store and a biometric [bio] store.
  MasterKeyVault({
    required this._vault,
    required this._bio,
    Random? random,
    this._pinParams = PinKdfParams.standard,
  }) : _random = random ?? Random.secure();

  static const String _vaultVersion = 'vault_version';
  static const String _mkPlain = 'mk_plain';
  static const String _mkPin = 'mk_pin';
  static const String _bioEnabled = 'bio_enabled';
  static const String _mkBio = 'mk_bio';
  static const List<String> _lockoutKeys = [
    'lock_fail_count',
    'lock_until_utc_ms',
    'lock_last_fail_utc_ms',
  ];

  final SecureKeyValueStore _vault;
  final SecureKeyValueStore _bio;
  final Random _random;
  final PinKdfParams _pinParams;

  /// The current state. If both the plain and the PIN slot exist (an
  /// interrupted transition), the PIN slot wins and nothing is deleted
  /// (`06` §2.4, Q-18); [finishInterruptedTransition] cleans up after a
  /// successful unlock.
  Future<VaultStatus> state() async {
    final pin = await _read(_mkPin);
    if (pin != null) {
      final bio = await _read(_bioEnabled) == '1';
      return VaultStatus(VaultState.lockedPin, biometricAvailable: bio);
    }
    final plain = await _read(_mkPlain);
    if (plain != null) return const VaultStatus(VaultState.unlockedNoLock);
    return const VaultStatus(VaultState.uninitialised);
  }

  /// First launch: creates the master key, stores it in slot P0, reads it back
  /// and returns it.
  Future<Uint8List> createInitial() async {
    final mk = Uint8List.fromList(
      List<int>.generate(32, (_) => _random.nextInt(256)),
    );
    await _write(_mkPlain, base64Encode(mk));
    if (await _read(_mkPlain) != base64Encode(mk)) {
      throw const AppError.keyWriteFailed();
    }
    await _write(_vaultVersion, '1');
    return mk;
  }

  /// Reads the master key from slot P0 (lock off).
  Future<Uint8List> unlockPlain() async {
    final stored = await _read(_mkPlain);
    if (stored == null) throw const AppError.keyUnreadable();
    return _decodeKey(stored);
  }

  /// Opens slot P1 with [pin]. Throws [WrongPin] for a wrong PIN.
  Future<Uint8List> unlockWithPin(String pin) async {
    final stored = await _read(_mkPin);
    if (stored == null) throw const AppError.keyUnreadable();
    final PinSealedKey sealed;
    try {
      sealed = PinSealedKey.decode(stored);
    } on InvalidSealedKey {
      throw const AppError.keyUnreadable();
    }
    return sealed.unseal(pin);
  }

  /// Reads the master key from slot B (shows the biometric prompt). Without
  /// `bio_enabled` there is no slot B, so the biometric store is not called
  /// (`06` §2.1, owner Q-22) and the result is `invalidated`.
  Future<BiometricUnlockResult> unlockWithBiometric() async {
    if (await _read(_bioEnabled) != '1') {
      return const BiometricUnlockResult(BiometricOutcome.invalidated);
    }
    final String? stored;
    try {
      stored = await _bio.read(_mkBio);
    } on Object catch (error) {
      return BiometricUnlockResult(classifyBiometricError(error));
    }
    if (stored == null) {
      return const BiometricUnlockResult(BiometricOutcome.invalidated);
    }
    return BiometricUnlockResult(BiometricOutcome.success, _decodeKey(stored));
  }

  /// Turns the lock on: seals the master key from slot P0 with [pin], then, if
  /// [withBiometric], tries to add slot B, then deletes slot P0.
  ///
  /// Returns how the biometric step ended, or null when [withBiometric] is
  /// false. A cancelled, unsupported or failed biometric step does not stop the
  /// lock from being enabled.
  Future<BiometricOutcome?> enableLock(
    String pin, {
    required bool withBiometric,
  }) async {
    final mk = await unlockPlain();
    await _writePinSlot(mk, pin);
    BiometricOutcome? bio;
    if (withBiometric) bio = await enableBiometric(mk);
    await _delete(_mkPlain);
    return bio;
  }

  /// Turns the lock off. The caller has just unlocked the app and passes the
  /// master key [mk].
  Future<void> disableLock(Uint8List mk) async {
    await _write(_mkPlain, base64Encode(mk));
    if (await _read(_mkPlain) != base64Encode(mk)) {
      throw const AppError.keyWriteFailed();
    }
    await disableBiometric();
    await _delete(_mkPin);
    await _resetLockoutCounters();
  }

  /// Replaces the PIN. The caller has just unlocked the app and passes [mk].
  Future<void> changePin(String newPin, Uint8List mk) =>
      _writePinSlot(mk, newPin);

  /// Forgot PIN (D-09): reads the master key through slot B, then seals it with
  /// [newPin] and resets the lockout counters.
  Future<BiometricUnlockResult> resetPinWithBiometric(String newPin) async {
    final result = await unlockWithBiometric();
    final mk = result.key;
    if (result.outcome != BiometricOutcome.success || mk == null) {
      return result;
    }
    await _writePinSlot(mk, newPin);
    await _resetLockoutCounters();
    return result;
  }

  /// Writes slot B for the unlocked master key [mk] (shows the biometric
  /// prompt) and sets `bio_enabled`. It first clears the biometric store, best
  /// effort and without a prompt, so every setup starts with a fresh key
  /// (`06` §2.1, owner Q-28).
  Future<BiometricOutcome> enableBiometric(Uint8List mk) async {
    await _bestEffortBio(_bio.deleteAll);
    try {
      await _bio.write(_mkBio, base64Encode(mk));
    } on Object catch (error) {
      return classifyBiometricError(error);
    }
    await _write(_bioEnabled, '1');
    return BiometricOutcome.success;
  }

  /// Deletes `bio_enabled` and then, best effort, the whole biometric store
  /// (`deleteAll`, which also removes a dead key). The biometric store is only
  /// called when `bio_enabled` was set, and a failing delete there is ignored:
  /// without the flag a leftover `mk_bio` is never read (`06` §2.1, owner Q-22
  /// and Q-28).
  Future<void> disableBiometric() async {
    final wasOn = await _read(_bioEnabled) == '1';
    await _delete(_bioEnabled);
    if (wasOn) await _bestEffortBio(_bio.deleteAll);
  }

  /// Call after every successful PIN or fingerprint unlock with the unlocked
  /// key [mk]. If an interrupted transition left both `mk_pin` and `mk_plain`,
  /// deletes `mk_plain` only when it decodes to the same key as [mk]; with
  /// any other combination it does nothing.
  Future<void> finishInterruptedTransition(Uint8List mk) async {
    if (await _read(_mkPin) == null) return;
    final plain = await _read(_mkPlain);
    if (plain == null) return;
    final Uint8List stored;
    try {
      stored = base64Decode(plain);
    } on FormatException {
      return;
    }
    if (_same(stored, mk)) await _delete(_mkPlain);
  }

  /// Deletes every key (wipe, `06` §2.4). The vault store is emptied first;
  /// then the biometric store is always cleared, best effort, whatever
  /// `bio_enabled` said, so no fingerprint key is left behind (`06` §2.1,
  /// owner Q-22 and Q-28).
  Future<void> wipe() async {
    await _vault.deleteAll();
    await _bestEffortBio(_bio.deleteAll);
  }

  Future<void> _bestEffortBio(Future<void> Function() action) async {
    try {
      await action();
    } on Object catch (error) {
      Log.e('vault', 'E-KEY-202', error);
    }
  }

  Future<void> _writePinSlot(Uint8List mk, String pin) async {
    final sealed = await PinSealedKey.seal(
      mk: mk,
      pin: pin,
      params: _pinParams,
      random: _random,
    );
    await _write(_mkPin, sealed.encode());
    final stored = await _read(_mkPin);
    if (stored == null) throw const AppError.keyWriteFailed();
    try {
      final back = await PinSealedKey.decode(stored).unseal(pin);
      if (!_same(back, mk)) throw const AppError.keyWriteFailed();
    } on WrongPin {
      throw const AppError.keyWriteFailed();
    } on InvalidSealedKey {
      throw const AppError.keyWriteFailed();
    }
  }

  Future<void> _resetLockoutCounters() async {
    for (final key in _lockoutKeys) {
      await _delete(key);
    }
  }

  Uint8List _decodeKey(String stored) {
    try {
      final bytes = base64Decode(stored);
      if (bytes.length == 32) return bytes;
    } on FormatException {
      // Falls through to the error below.
    }
    throw const AppError.keyUnreadable();
  }

  bool _same(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  Future<String?> _read(String key) async {
    try {
      return await _vault.read(key);
    } on Object {
      throw const AppError.keyUnreadable();
    }
  }

  Future<void> _write(String key, String value) async {
    try {
      await _vault.write(key, value);
    } on Object {
      throw const AppError.keyWriteFailed();
    }
  }

  Future<void> _delete(String key) async {
    try {
      await _vault.delete(key);
    } on Object {
      throw const AppError.keyWriteFailed();
    }
  }
}
