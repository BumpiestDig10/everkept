import 'package:health_journal/core/security/secure_window.dart';
import 'package:health_journal/core/security/small_prefs.dart';

/// In-memory [SmallPrefs] that counts clears.
class FakePrefs implements SmallPrefs {
  /// Creates the store with optional [initial] values.
  FakePrefs([Map<String, bool>? initial]) : values = {...?initial};

  /// The stored flags.
  final Map<String, bool> values;

  /// How often [clear] was called.
  int clears = 0;

  @override
  Future<bool?> getBool(String key) async => values[key];

  @override
  Future<void> setBool(String key, bool value) async => values[key] = value;

  @override
  Future<void> clear() async {
    clears++;
    values.clear();
  }
}

/// A [SecureWindowGateway] that records every call and can be told to fail.
class FakeSecureWindow implements SecureWindowGateway {
  /// Every value passed to [setSecure], in order.
  final List<bool> calls = [];

  /// When set, [setSecure] throws it.
  Object? error;

  @override
  Future<void> setSecure(bool secure) async {
    final e = error;
    if (e != null) throw e;
    calls.add(secure);
  }
}
