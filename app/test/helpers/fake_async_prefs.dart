import 'package:shared_preferences/shared_preferences.dart';

/// An in-memory stand-in for the few `SharedPreferencesAsync` methods the
/// pending-stop store uses.
class FakeAsyncPrefs implements SharedPreferencesAsync {
  /// The stored strings, by key.
  final Map<String, Object> values = {};

  @override
  Future<String?> getString(String key) async {
    final value = values[key];
    if (value != null && value is! String) throw StateError('not a string');
    return value as String?;
  }

  @override
  Future<void> setString(String key, String value) async => values[key] = value;

  @override
  Future<Set<String>> getKeys({Set<String>? allowList}) async =>
      values.keys.toSet();

  @override
  Future<void> remove(String key) async => values.remove(key);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}
