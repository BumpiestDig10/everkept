import '../crypto/secure_key_value_store.dart';
import '../errors/app_error.dart';
import '../time/clock.dart';

/// The lockout state after a check: how many wrong PINs in a row and how long
/// the keypad must stay disabled.
final class LockoutStatus {
  /// Creates a status.
  const LockoutStatus({required this.failCount, required this.remaining});

  /// No failures and no wait.
  static const LockoutStatus clear = LockoutStatus(
    failCount: 0,
    remaining: Duration.zero,
  );

  /// Consecutive wrong PINs since the last success.
  final int failCount;

  /// The wait left before the next try; [Duration.zero] when none.
  final Duration remaining;

  /// Whether the keypad must be disabled now.
  bool get isLocked => remaining > Duration.zero;
}

/// The wrong-PIN lockout (D-11, `06_SECURITY.md` §3). It never wipes data.
///
/// The state lives in the vault store under `lock_fail_count`,
/// `lock_until_utc_ms` and `lock_last_fail_utc_ms`, so it survives restarts.
/// The vault clears the same three keys when the lock is turned off or the PIN
/// is reset with the fingerprint.
class LockoutPolicy {
  /// Creates the policy over the vault [store] and a [clock].
  LockoutPolicy({required this._store, required this._clock});

  static const String _failCountKey = 'lock_fail_count';
  static const String _untilKey = 'lock_until_utc_ms';
  static const String _lastFailKey = 'lock_last_fail_utc_ms';

  final SecureKeyValueStore _store;
  final Clock _clock;

  /// The wait that follows the [failures]-th wrong PIN in a row.
  ///
  /// Failures 1 to 4 have no wait; 5 gives 30 s, 6 gives 1 min, 7 gives 5 min,
  /// 8 gives 15 min and 9 or more give 1 h.
  static Duration waitAfterFailures(int failures) {
    if (failures < 5) return Duration.zero;
    return switch (failures) {
      5 => const Duration(seconds: 30),
      6 => const Duration(minutes: 1),
      7 => const Duration(minutes: 5),
      8 => const Duration(minutes: 15),
      _ => const Duration(hours: 1),
    };
  }

  /// Reads the stored state. If the device clock went backwards since the last
  /// failure, the wait starts again from now (`06` §3).
  Future<LockoutStatus> status() async {
    final count = await _readInt(_failCountKey) ?? 0;
    if (count <= 0) return LockoutStatus.clear;
    final now = _nowMs();
    var until = await _readInt(_untilKey) ?? 0;
    final lastFail = await _readInt(_lastFailKey);
    if (lastFail != null && now < lastFail) {
      until = now + waitAfterFailures(count).inMilliseconds;
      await _write(_untilKey, '$until');
      await _write(_lastFailKey, '$now');
    }
    final left = until - now;
    return LockoutStatus(
      failCount: count,
      remaining: left > 0 ? Duration(milliseconds: left) : Duration.zero,
    );
  }

  /// Counts one more wrong PIN and starts the wait that goes with the new
  /// count.
  Future<LockoutStatus> recordFailure() async {
    final count = (await _readInt(_failCountKey) ?? 0) + 1;
    final now = _nowMs();
    final wait = waitAfterFailures(count);
    await _write(_failCountKey, '$count');
    await _write(_lastFailKey, '$now');
    await _write(_untilKey, '${now + wait.inMilliseconds}');
    return LockoutStatus(failCount: count, remaining: wait);
  }

  /// Resets the counters after a successful PIN or fingerprint unlock.
  Future<void> recordSuccess() async {
    for (final key in const [_failCountKey, _untilKey, _lastFailKey]) {
      try {
        await _store.delete(key);
      } on Object {
        throw const AppError.keyWriteFailed();
      }
    }
  }

  int _nowMs() => _clock.now().toUtc().millisecondsSinceEpoch;

  Future<int?> _readInt(String key) async {
    final String? raw;
    try {
      raw = await _store.read(key);
    } on Object {
      throw const AppError.keyUnreadable();
    }
    return raw == null ? null : int.tryParse(raw);
  }

  Future<void> _write(String key, String value) async {
    try {
      await _store.write(key, value);
    } on Object {
      throw const AppError.keyWriteFailed();
    }
  }
}
