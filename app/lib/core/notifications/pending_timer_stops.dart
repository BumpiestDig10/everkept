import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Every pending stop lives under its own key `pending_timer_stop.<recordId>`
/// (`06_SECURITY.md` §6, owner Q-79). One key per stop, never one shared list:
/// the notification's background isolate and the app write at the same time,
/// and two writers of one list can overwrite each other.
const String pendingStopKeyPrefix = 'pending_timer_stop.';

/// A Stop that was pressed on a timer notification. It holds what the
/// background code knows: which record, when, and in which zone. No health
/// content, only random ids (`06` §6).
final class PendingStop {
  /// Creates a pending stop. [recordType] is `activity` or `symptom`.
  const PendingStop({
    required this.recordType,
    required this.recordId,
    required this.endUtcMs,
    this.tzId,
  });

  /// Reads the stored text; `null` when it is not a valid pending stop.
  static PendingStop? tryParse(String? text) {
    if (text == null) return null;
    final Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException {
      return null;
    }
    if (json is! Map<String, dynamic>) return null;
    final type = json['recordType'];
    final id = json['recordId'];
    final end = json['endUtcMs'];
    final zone = json['tzId'];
    if (type != 'activity' && type != 'symptom') return null;
    if (id is! String || id.isEmpty) return null;
    if (end is! int || end <= 0) return null;
    if (zone != null && zone is! String) return null;
    return PendingStop(
      recordType: type as String,
      recordId: id,
      endUtcMs: end,
      tzId: zone as String?,
    );
  }

  /// `activity` or `symptom`.
  final String recordType;

  /// The id of the record that was running.
  final String recordId;

  /// The moment Stop was pressed, in milliseconds since the epoch (UTC).
  final int endUtcMs;

  /// The IANA zone the phone was in when Stop was pressed, or `null` when it
  /// could not be read (the display zone is used then).
  final String? tzId;

  /// The key this stop is stored under.
  String get key => '$pendingStopKeyPrefix$recordId';

  /// The stored text, `{recordType, recordId, endUtcMs, tzId}` as JSON.
  String encode() => jsonEncode({
    'recordType': recordType,
    'recordId': recordId,
    'endUtcMs': endUtcMs,
    'tzId': tzId,
  });
}

/// One stored key and what it held: [stop] is `null` when the text is not a
/// valid pending stop (UT-TIMER-08).
final class PendingStopEntry {
  /// Creates an entry.
  const PendingStopEntry(this.key, this.stop);

  /// The full `shared_preferences` key.
  final String key;

  /// The stop, or `null` for a malformed entry.
  final PendingStop? stop;
}

/// Where the pending stops are kept. The background code of a notification
/// button only adds to it; it never opens the database (`09` P9-T2).
abstract interface class PendingStopStore {
  /// Stores [stop] under its own key. A second Stop for the same record
  /// leaves the first one (the first press is the real end).
  Future<void> add(PendingStop stop);

  /// Every `pending_timer_stop.` key with what it holds, valid or not.
  Future<List<PendingStopEntry>> readAll();

  /// Removes exactly these [keys]; a stop added meanwhile stays.
  Future<void> remove(Iterable<String> keys);
}

/// [PendingStopStore] in `shared_preferences` through `SharedPreferencesAsync`
/// (not the legacy `SharedPreferences`, DEP-04). It also works in the
/// background isolate of a notification button.
class PrefsPendingStopStore implements PendingStopStore {
  /// Creates the store.
  PrefsPendingStopStore([SharedPreferencesAsync? prefs])
    : _prefs = prefs ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _prefs;

  @override
  Future<void> add(PendingStop stop) async {
    if (PendingStop.tryParse(await _prefs.getString(stop.key)) != null) return;
    await _prefs.setString(stop.key, stop.encode());
  }

  @override
  Future<List<PendingStopEntry>> readAll() async {
    final keys = [
      for (final key in await _prefs.getKeys())
        if (key.startsWith(pendingStopKeyPrefix)) key,
    ];
    return [
      for (final key in keys)
        PendingStopEntry(key, PendingStop.tryParse(await _readText(key))),
    ];
  }

  Future<String?> _readText(String key) async {
    try {
      return await _prefs.getString(key);
    } on Object {
      // A value of another type under our key counts as malformed.
      return null;
    }
  }

  @override
  Future<void> remove(Iterable<String> keys) async {
    for (final key in keys) {
      await _prefs.remove(key);
    }
  }
}
