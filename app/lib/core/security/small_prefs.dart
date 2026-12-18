import 'package:shared_preferences/shared_preferences.dart';

/// The few non-sensitive flags that live outside the encrypted database
/// (`06_SECURITY.md` §6). Only booleans and strings without health content.
abstract interface class SmallPrefs {
  /// The boolean stored under [key], or `null`.
  Future<bool?> getBool(String key);

  /// Stores [value] under [key].
  Future<void> setBool(String key, bool value);

  /// Deletes every stored flag (part of the wipe, `06` §2.4).
  Future<void> clear();
}

/// [SmallPrefs] backed by `SharedPreferencesAsync`, the API that the plugin's
/// README recommends instead of the legacy `SharedPreferences` (DEP-04).
class AsyncSmallPrefs implements SmallPrefs {
  /// Creates the store.
  AsyncSmallPrefs() : _prefs = SharedPreferencesAsync();

  final SharedPreferencesAsync _prefs;

  @override
  Future<bool?> getBool(String key) => _prefs.getBool(key);

  @override
  Future<void> setBool(String key, bool value) => _prefs.setBool(key, value);

  @override
  Future<void> clear() => _prefs.clear();
}
