import 'package:health_journal/core/crypto/secure_key_value_store.dart';

/// An in-memory [SecureKeyValueStore] for tests. It can be told to fail.
class MemoryStore implements SecureKeyValueStore {
  /// The stored values.
  final Map<String, String> data = {};

  /// When set, every read throws it.
  Object? readError;

  /// When set, every write throws it.
  Object? writeError;

  @override
  Future<String?> read(String key) async {
    final error = readError;
    if (error != null) throw error;
    return data[key];
  }

  @override
  Future<void> write(String key, String value) async {
    final error = writeError;
    if (error != null) throw error;
    data[key] = value;
  }

  @override
  Future<void> delete(String key) async => data.remove(key);

  @override
  Future<void> deleteAll() async => data.clear();
}
