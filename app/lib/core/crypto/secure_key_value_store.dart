import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// A small key-value store for secrets (the vault's view of secure storage).
abstract interface class SecureKeyValueStore {
  /// The value of [key], or `null` when absent. May throw.
  Future<String?> read(String key);

  /// Stores [value] under [key].
  Future<void> write(String key, String value);

  /// Deletes [key].
  Future<void> delete(String key);

  /// Deletes everything in this store.
  Future<void> deleteAll();
}

/// Options of the plain vault store (`06_SECURITY.md` §2.1, owner Q-17).
const AndroidOptions vaultAndroidOptions = AndroidOptions(
  storageNamespace: 'hj_vault',
  resetOnError: false,
);

/// Options of the biometric store (`06_SECURITY.md` §2.1, owner Q-17).
AndroidOptions bioAndroidOptions({
  required String promptTitle,
  required String promptCancel,
}) => AndroidOptions.biometric(
  storageNamespace: 'hj_bio',
  enforceBiometrics: true,
  biometricType: AndroidBiometricType.strongBiometricOnly,
  requireBiometricsPerOperation: true,
  resetOnError: false,
  biometricPromptTitle: promptTitle,
  biometricPromptNegativeButton: promptCancel,
);

/// [SecureKeyValueStore] backed by `flutter_secure_storage`.
class PluginKeyValueStore implements SecureKeyValueStore {
  /// Wraps [storage].
  const PluginKeyValueStore(this._storage);

  /// The plain vault store.
  factory PluginKeyValueStore.vault() => const PluginKeyValueStore(
    FlutterSecureStorage(aOptions: vaultAndroidOptions),
  );

  /// The biometric-bound store with the given prompt texts.
  factory PluginKeyValueStore.bio({
    required String promptTitle,
    required String promptCancel,
  }) => PluginKeyValueStore(
    FlutterSecureStorage(
      aOptions: bioAndroidOptions(
        promptTitle: promptTitle,
        promptCancel: promptCancel,
      ),
    ),
  );

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);

  @override
  Future<void> deleteAll() => _storage.deleteAll();
}
