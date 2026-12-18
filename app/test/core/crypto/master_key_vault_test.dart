import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/crypto/master_key_vault.dart';
import 'package:health_journal/core/crypto/pin_kdf.dart';
import 'package:health_journal/core/crypto/pin_sealed_key.dart';
import 'package:health_journal/core/crypto/secure_key_value_store.dart';
import 'package:health_journal/core/errors/app_error.dart';

/// An in-memory store that can be told to fail.
class FakeStore implements SecureKeyValueStore {
  final Map<String, String> data = {};
  Object? readError;
  Object? Function(String key)? writeError;

  @override
  Future<String?> read(String key) async {
    final error = readError;
    if (error != null) throw error;
    return data[key];
  }

  @override
  Future<void> write(String key, String value) async {
    final error = writeError?.call(key);
    if (error != null) throw error;
    data[key] = value;
  }

  @override
  Future<void> delete(String key) async => data.remove(key);

  @override
  Future<void> deleteAll() async => data.clear();
}

PlatformException bioError(String message, [String? details]) =>
    PlatformException(
      code: 'Exception encountered',
      message: message,
      details: details,
    );

void main() {
  late FakeStore vaultStore;
  late FakeStore bioStore;
  late MasterKeyVault vault;
  const fast = PinKdfParams(m: 64, t: 1, p: 1);

  setUp(() {
    vaultStore = FakeStore();
    bioStore = FakeStore();
    vault = MasterKeyVault(vault: vaultStore, bio: bioStore, pinParams: fast);
  });

  test('UT-VAULT-01 first launch creates mk_plain only', () async {
    expect((await vault.state()).state, VaultState.uninitialised);
    final mk = await vault.createInitial();
    expect(mk.length, 32);
    expect(vaultStore.data.keys.toSet(), {'mk_plain', 'vault_version'});
    expect(vaultStore.data['vault_version'], '1');
    expect(bioStore.data, isEmpty);
    expect((await vault.state()).state, VaultState.unlockedNoLock);
    expect(await vault.unlockPlain(), mk);
  });

  test('UT-VAULT-02 enableLock writes mk_pin and deletes mk_plain', () async {
    final mk = await vault.createInitial();
    final bio = await vault.enableLock('1234', withBiometric: false);
    expect(bio, isNull);
    expect(vaultStore.data.containsKey('mk_pin'), isTrue);
    expect(vaultStore.data.containsKey('mk_plain'), isFalse);
    expect(bioStore.data, isEmpty);
    final status = await vault.state();
    expect(status.state, VaultState.lockedPin);
    expect(status.biometricAvailable, isFalse);
    expect(await vault.unlockWithPin('1234'), mk);
    await expectLater(vault.unlockWithPin('9999'), throwsA(isA<WrongPin>()));
  });

  test('UT-VAULT-03 enableLock with biometrics writes mk_bio', () async {
    final mk = await vault.createInitial();
    final bio = await vault.enableLock('1234', withBiometric: true);
    expect(bio, BiometricOutcome.success);
    expect(bioStore.data.containsKey('mk_bio'), isTrue);
    expect(vaultStore.data['bio_enabled'], '1');
    expect((await vault.state()).biometricAvailable, isTrue);
    final result = await vault.unlockWithBiometric();
    expect(result.outcome, BiometricOutcome.success);
    expect(result.key, mk);
  });

  test(
    'UT-VAULT-03 a cancelled or failed fingerprint step keeps the lock on',
    () async {
      for (final message in [
        'Biometric authentication error [10]: x',
        'BIOMETRIC_UNAVAILABLE: hardware busy',
      ]) {
        vaultStore.data.clear();
        bioStore.data.clear();
        await vault.createInitial();
        bioStore.writeError = (_) => bioError(message);
        final bio = await vault.enableLock('1234', withBiometric: true);
        expect(bio, isNot(BiometricOutcome.success));
        expect(vaultStore.data.containsKey('mk_pin'), isTrue);
        expect(vaultStore.data.containsKey('mk_plain'), isFalse);
        expect(vaultStore.data.containsKey('bio_enabled'), isFalse);
        expect(bioStore.data, isEmpty);
        expect((await vault.state()).state, VaultState.lockedPin);
      }
    },
  );

  test('UT-VAULT-04 a failing mk_pin write leaves mk_plain in place', () async {
    final mk = await vault.createInitial();
    vaultStore.writeError = (key) => key == 'mk_pin' ? Exception('disk') : null;
    await expectLater(
      vault.enableLock('1234', withBiometric: false),
      throwsA(isA<AppError>().having((e) => e.code, 'code', 'E-KEY-202')),
    );
    expect(vaultStore.data.containsKey('mk_plain'), isTrue);
    expect(vaultStore.data.containsKey('mk_pin'), isFalse);
    expect(await vault.unlockPlain(), mk);
    expect((await vault.state()).state, VaultState.unlockedNoLock);
  });

  test(
    'UT-VAULT-05 disableLock restores mk_plain, deletes lock slots',
    () async {
      final mk = await vault.createInitial();
      await vault.enableLock('1234', withBiometric: true);
      vaultStore.data['lock_fail_count'] = '6';
      vaultStore.data['lock_until_utc_ms'] = '5';
      vaultStore.data['lock_last_fail_utc_ms'] = '4';
      await vault.disableLock(mk);
      expect(vaultStore.data.keys.toSet(), {'mk_plain', 'vault_version'});
      expect(bioStore.data, isEmpty);
      expect((await vault.state()).state, VaultState.unlockedNoLock);
      expect(await vault.unlockPlain(), mk);
    },
  );

  test('UT-VAULT-06 changePin: old PIN fails, new works, MK same', () async {
    final mk = await vault.createInitial();
    await vault.enableLock('1234', withBiometric: false);
    final before = vaultStore.data['mk_pin'];
    await vault.changePin('567890', mk);
    expect(vaultStore.data['mk_pin'], isNot(before));
    await expectLater(vault.unlockWithPin('1234'), throwsA(isA<WrongPin>()));
    expect(await vault.unlockWithPin('567890'), mk);
  });

  test('UT-VAULT-07 resetPinWithBiometric works without the old PIN', () async {
    final mk = await vault.createInitial();
    await vault.enableLock('1234', withBiometric: true);
    vaultStore.data['lock_fail_count'] = '7';
    final result = await vault.resetPinWithBiometric('567890');
    expect(result.outcome, BiometricOutcome.success);
    expect(await vault.unlockWithPin('567890'), mk);
    await expectLater(vault.unlockWithPin('1234'), throwsA(isA<WrongPin>()));
    expect(vaultStore.data.containsKey('lock_fail_count'), isFalse);
  });

  test('resetPinWithBiometric returns the failure, changes nothing', () async {
    await vault.createInitial();
    await vault.enableLock('1234', withBiometric: true);
    bioStore.readError = bioError('Biometric authentication error [13]: x');
    final result = await vault.resetPinWithBiometric('567890');
    expect(result.outcome, BiometricOutcome.cancelled);
    expect(await vault.unlockWithPin('1234'), isNotNull);
  });

  test('UT-VAULT-08 wipe removes all keys from both stores', () async {
    await vault.createInitial();
    await vault.enableLock('1234', withBiometric: true);
    await vault.wipe();
    expect(vaultStore.data, isEmpty);
    expect(bioStore.data, isEmpty);
    expect((await vault.state()).state, VaultState.uninitialised);
  });

  test('UT-VAULT-09 invalidation and cancel are told apart', () async {
    await vault.createInitial();
    await vault.enableLock('1234', withBiometric: true);

    bioStore.readError = bioError(
      'Key permanently invalidated',
      'android.security.keystore.KeyPermanentlyInvalidatedException',
    );
    expect(
      (await vault.unlockWithBiometric()).outcome,
      BiometricOutcome.invalidated,
    );

    bioStore.readError = bioError(
      'Biometric authentication error [10]: Cancel',
    );
    expect(
      (await vault.unlockWithBiometric()).outcome,
      BiometricOutcome.cancelled,
    );

    bioStore.readError = bioError('BIOMETRIC_UNAVAILABLE: hardware busy');
    expect(
      (await vault.unlockWithBiometric()).outcome,
      BiometricOutcome.unavailable,
    );

    bioStore.readError = null;
    bioStore.data.remove('mk_bio');
    expect(
      (await vault.unlockWithBiometric()).outcome,
      BiometricOutcome.invalidated,
    );
  });

  test('UT-VAULT-14 REG-MT-LOCK-16-1 stack frames are ignored', () {
    const frames =
        '\tat android.security.keystore2.KeyStoreCryptoOperationUtils'
        '.getInvalidKeyException(KeyStoreCryptoOperationUtils.java:128)\n'
        '\tat javax.crypto.Cipher.init(Cipher.java:1162)';
    PlatformException e(String message, String details) =>
        bioError(message, details);
    expect(
      classifyBiometricError(
        e(
          'Migration failed after algorithm change (x). Enable '
              'resetOnError=true or call deleteAll().',
          'java.lang.Exception: Migration failed after algorithm change x\n'
              '$frames\n'
              'Caused by: android.security.keystore.'
              'UserNotAuthenticatedException: User not authenticated',
        ),
      ),
      BiometricOutcome.unsupported,
    );
    expect(
      classifyBiometricError(
        e(
          'Authentication failed',
          'java.lang.Exception: x\n$frames\n'
              'Caused by: android.security.keystore.'
              'KeyPermanentlyInvalidatedException: Key permanently invalidated',
        ),
      ),
      BiometricOutcome.invalidated,
    );
    expect(
      classifyBiometricError(e('Authentication failed', 'x\n$frames')),
      BiometricOutcome.unavailable,
    );
  });

  test(
    'UT-VAULT-13 classifyBiometricError and the unsupported outcome',
    () async {
      PlatformException e(String message, [String? details]) =>
          bioError(message, details);
      expect(
        classifyBiometricError(
          e('Authentication failed', 'UserNotAuthenticatedException: x'),
        ),
        BiometricOutcome.unsupported,
      );
      expect(
        classifyBiometricError(e('Migration failed: User not authenticated')),
        BiometricOutcome.unsupported,
      );
      for (final code in ['5', '10', '13']) {
        expect(
          classifyBiometricError(
            e('Biometric authentication error [$code]: x'),
          ),
          BiometricOutcome.cancelled,
        );
      }
      expect(
        classifyBiometricError(
          e(
            'Key permanently invalidated',
            'KeyPermanentlyInvalidatedException',
          ),
        ),
        BiometricOutcome.invalidated,
      );
      expect(
        classifyBiometricError(e('BIOMETRIC_UNAVAILABLE: hardware busy')),
        BiometricOutcome.unavailable,
      );

      await vault.createInitial();
      bioStore.writeError = (_) => e('x', 'UserNotAuthenticatedException');
      final mk = await vault.unlockPlain();
      expect(await vault.enableBiometric(mk), BiometricOutcome.unsupported);
      expect(vaultStore.data.containsKey('bio_enabled'), isFalse);
      final bio = await vault.enableLock('1234', withBiometric: true);
      expect(bio, BiometricOutcome.unsupported);
      expect(vaultStore.data.containsKey('mk_pin'), isTrue);
      expect(vaultStore.data.containsKey('bio_enabled'), isFalse);
      expect((await vault.state()).state, VaultState.lockedPin);
    },
  );

  test('disableBiometric deletes mk_bio and bio_enabled', () async {
    await vault.createInitial();
    await vault.enableLock('1234', withBiometric: true);
    await vault.disableBiometric();
    expect(bioStore.data, isEmpty);
    expect(vaultStore.data.containsKey('bio_enabled'), isFalse);
    expect((await vault.state()).biometricAvailable, isFalse);
  });

  test('UT-VAULT-11 interrupted transition: state deletes nothing', () async {
    final mk = await vault.createInitial();
    await vault.enableLock('1234', withBiometric: false);
    final other = Uint8List.fromList(List<int>.filled(32, 9));

    // Only one slot present: finish does nothing.
    await vault.finishInterruptedTransition(mk);
    expect(vaultStore.data.containsKey('mk_pin'), isTrue);
    expect(vaultStore.data.containsKey('mk_plain'), isFalse);

    // Both slots: state() is lockedPin and deletes nothing.
    vaultStore.data['mk_plain'] = base64Encode(mk);
    expect((await vault.state()).state, VaultState.lockedPin);
    expect(vaultStore.data.containsKey('mk_plain'), isTrue);
    expect(vaultStore.data.containsKey('mk_pin'), isTrue);

    // A different key deletes nothing.
    await vault.finishInterruptedTransition(other);
    expect(vaultStore.data.containsKey('mk_plain'), isTrue);

    // The same key deletes mk_plain only.
    await vault.finishInterruptedTransition(mk);
    expect(vaultStore.data.containsKey('mk_plain'), isFalse);
    expect(vaultStore.data.containsKey('mk_pin'), isTrue);

    // Only mk_plain present: nothing happens.
    vaultStore.data.remove('mk_pin');
    vaultStore.data['mk_plain'] = base64Encode(mk);
    await vault.finishInterruptedTransition(mk);
    expect(vaultStore.data.containsKey('mk_plain'), isTrue);
  });

  test(
    'UT-VAULT-11 a write failure raises E-KEY-202, slots stay intact',
    () async {
      final mk = await vault.createInitial();
      await vault.enableLock('1234', withBiometric: false);
      final pinBefore = vaultStore.data['mk_pin'];
      vaultStore.writeError = (_) => Exception('disk');
      await expectLater(
        vault.changePin('567890', mk),
        throwsA(isA<AppError>().having((e) => e.code, 'code', 'E-KEY-202')),
      );
      await expectLater(
        vault.disableLock(mk),
        throwsA(isA<AppError>().having((e) => e.code, 'code', 'E-KEY-202')),
      );
      vaultStore.writeError = null;
      expect(vaultStore.data['mk_pin'], pinBefore);
      expect(vaultStore.data.containsKey('mk_plain'), isFalse);
      expect(await vault.unlockWithPin('1234'), mk);
    },
  );

  test(
    'UT-VAULT-10 real store options; a vault read error is E-KEY-201',
    () async {
      final vaultMap = vaultAndroidOptions.toMap();
      expect(vaultMap['storageNamespace'], 'hj_vault');
      expect(vaultMap['resetOnError'], 'false');

      final bioMap = bioAndroidOptions(
        promptTitle: 'Test title',
        promptCancel: 'Test cancel',
      ).toMap();
      expect(bioMap['storageNamespace'], 'hj_bio');
      expect(bioMap['resetOnError'], 'false');
      expect(bioMap['requireBiometricsPerOperation'], 'true');
      expect(bioMap['enforceBiometrics'], 'true');
      expect(
        bioMap['biometricType'],
        AndroidBiometricType.strongBiometricOnly.name,
      );
      expect(bioMap['biometricPromptTitle'], 'Test title');
      expect(bioMap['biometricPromptNegativeButton'], 'Test cancel');

      vaultStore.readError = PlatformException(code: 'x');
      await expectLater(
        vault.state(),
        throwsA(isA<AppError>().having((e) => e.code, 'code', 'E-KEY-201')),
      );
      await expectLater(
        vault.unlockPlain(),
        throwsA(
          isA<AppError>().having(
            (e) => e.kind,
            'kind',
            AppErrorKind.keyUnreadable,
          ),
        ),
      );
    },
  );

  test('a missing or corrupt slot is E-KEY-201, never "no key"', () async {
    await expectLater(vault.unlockPlain(), throwsA(isA<AppError>()));
    await expectLater(vault.unlockWithPin('1234'), throwsA(isA<AppError>()));
    vaultStore.data['mk_plain'] = 'not base64!!';
    await expectLater(vault.unlockPlain(), throwsA(isA<AppError>()));
    vaultStore.data['mk_pin'] = '{bad';
    await expectLater(vault.unlockWithPin('1234'), throwsA(isA<AppError>()));
    expect(const AppError.keyUnreadable().toString(), 'AppError(E-KEY-201)');
  });

  group('UT-VAULT-12 the biometric store is only used with bio_enabled', () {
    late _ThrowingStore throwing;
    late MasterKeyVault safe;

    setUp(() {
      throwing = _ThrowingStore();
      safe = MasterKeyVault(vault: vaultStore, bio: throwing, pinParams: fast);
    });

    test('without bio_enabled nothing calls the bio store', () async {
      final mk = await safe.createInitial();
      expect(
        (await safe.unlockWithBiometric()).outcome,
        BiometricOutcome.invalidated,
      );
      await safe.disableBiometric();
      await safe.enableLock('1234', withBiometric: false);
      await safe.disableLock(mk);
      expect(throwing.calls, 0);
    });

    test(
      'wipe calls the bio deleteAll even without bio_enabled (Q-28)',
      () async {
        await safe.createInitial();
        expect(vaultStore.data.containsKey('bio_enabled'), isFalse);
        await safe.wipe();
        expect(vaultStore.data, isEmpty);
        expect(throwing.calls, 1);
      },
    );

    test('with bio_enabled the failing bio delete is ignored', () async {
      final mk = await safe.createInitial();
      await safe.enableLock('1234', withBiometric: false);
      vaultStore.data['bio_enabled'] = '1';
      await safe.disableBiometric();
      expect(vaultStore.data.containsKey('bio_enabled'), isFalse);
      expect(throwing.calls, 1);

      vaultStore.data['bio_enabled'] = '1';
      await safe.disableLock(mk);
      expect(vaultStore.data.containsKey('bio_enabled'), isFalse);
      expect(vaultStore.data.containsKey('mk_pin'), isFalse);
      expect((await safe.state()).state, VaultState.unlockedNoLock);
      expect(throwing.calls, 2);
    });

    test('with bio_enabled wipe empties the vault store anyway', () async {
      await safe.createInitial();
      vaultStore.data['bio_enabled'] = '1';
      await safe.wipe();
      expect(vaultStore.data, isEmpty);
      expect(throwing.calls, 1);
    });

    test('an unreadable flag does not stop the wipe', () async {
      await safe.createInitial();
      vaultStore.readError = StateError('boom');
      await safe.wipe();
      vaultStore.readError = null;
      expect(vaultStore.data, isEmpty);
    });
  });

  group('UT-VAULT-15 the biometric store is cleared with deleteAll (Q-28)', () {
    late _RecordingStore recording;
    late MasterKeyVault recorded;

    setUp(() {
      recording = _RecordingStore();
      recorded = MasterKeyVault(
        vault: vaultStore,
        bio: recording,
        pinParams: fast,
      );
    });

    test('enableBiometric calls deleteAll before writing mk_bio', () async {
      final mk = await recorded.createInitial();
      expect(await recorded.enableBiometric(mk), BiometricOutcome.success);
      expect(recording.log, ['deleteAll', 'write:mk_bio']);
      expect(vaultStore.data['bio_enabled'], '1');
    });

    test('a failing deleteAll does not stop the write', () async {
      final mk = await recorded.createInitial();
      recording.failDeleteAll = true;
      expect(await recorded.enableBiometric(mk), BiometricOutcome.success);
      expect(recording.log, ['deleteAll', 'write:mk_bio']);
      expect(vaultStore.data['bio_enabled'], '1');
    });

    test('enableLock with biometrics shows the same order', () async {
      await recorded.createInitial();
      final bio = await recorded.enableLock('1234', withBiometric: true);
      expect(bio, BiometricOutcome.success);
      expect(recording.log, ['deleteAll', 'write:mk_bio']);
      expect(vaultStore.data['bio_enabled'], '1');
    });

    test('disableBiometric uses deleteAll, never delete', () async {
      final mk = await recorded.createInitial();
      await recorded.enableBiometric(mk);
      recording.log.clear();
      await recorded.disableBiometric();
      expect(recording.log, ['deleteAll']);
      expect(vaultStore.data.containsKey('bio_enabled'), isFalse);
    });
  });
}

/// A biometric store that records the order of its calls.
class _RecordingStore implements SecureKeyValueStore {
  final List<String> log = [];
  bool failDeleteAll = false;

  @override
  Future<String?> read(String key) async {
    log.add('read:$key');
    return null;
  }

  @override
  Future<void> write(String key, String value) async {
    log.add('write:$key');
  }

  @override
  Future<void> delete(String key) async {
    log.add('delete:$key');
  }

  @override
  Future<void> deleteAll() async {
    log.add('deleteAll');
    if (failDeleteAll) {
      throw PlatformException(code: 'Exception encountered', message: 'boom');
    }
  }
}

/// A biometric store that throws on every call and counts the calls.
class _ThrowingStore implements SecureKeyValueStore {
  int calls = 0;

  Never _fail() {
    calls++;
    throw PlatformException(code: 'Exception encountered', message: 'boom');
  }

  @override
  Future<String?> read(String key) async => _fail();

  @override
  Future<void> write(String key, String value) async => _fail();

  @override
  Future<void> delete(String key) async => _fail();

  @override
  Future<void> deleteAll() async => _fail();
}
