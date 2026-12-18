import 'package:flutter/foundation.dart';

import '../db/app_database.dart';
import '../errors/app_error.dart';
import 'lockout_policy.dart';

/// Whether the journal is open.
enum LockPhase {
  /// The database is closed and the key is gone from memory.
  locked,

  /// The database is open.
  unlocked,
}

/// What the lock controller knows (`04_ARCHITECTURE.md` §5).
@immutable
final class AppLockState {
  /// Creates a state.
  const AppLockState({
    required this.phase,
    required this.lockOn,
    required this.biometricAvailable,
    this.database,
    this.offerFingerprint = false,
  });

  /// Locked or unlocked.
  final LockPhase phase;

  /// True when the app lock (PIN) is switched on.
  final bool lockOn;

  /// True when fingerprint unlock is switched on.
  final bool biometricAvailable;

  /// The open database, or `null` while locked.
  final AppDatabase? database;

  /// True after fingerprint unlock was turned off because the phone's
  /// fingerprints changed: the app offers to turn it on again after the next
  /// unlock (`06` §2.4).
  final bool offerFingerprint;

  /// A copy with the given changes; [clearDatabase] removes the database.
  AppLockState copyWith({
    LockPhase? phase,
    bool? lockOn,
    bool? biometricAvailable,
    AppDatabase? database,
    bool? offerFingerprint,
    bool clearDatabase = false,
  }) => AppLockState(
    phase: phase ?? this.phase,
    lockOn: lockOn ?? this.lockOn,
    biometricAvailable: biometricAvailable ?? this.biometricAvailable,
    database: clearDatabase ? null : (database ?? this.database),
    offerFingerprint: offerFingerprint ?? this.offerFingerprint,
  );
}

/// How an unlock attempt ended.
enum UnlockOutcome {
  /// The journal is open.
  success,

  /// The PIN was wrong; the failure was counted.
  wrongPin,

  /// A wait is running; nothing was tried.
  lockedOut,

  /// The user cancelled the fingerprint prompt.
  cancelled,

  /// The fingerprint key is permanently unusable (`06` §2.4).
  invalidated,

  /// The fingerprint is not available right now.
  unavailable,

  /// The key or the database could not be read (E-KEY-201, E-DB-101 …).
  failed,
}

/// The result of an unlock attempt.
final class UnlockResult {
  /// Creates a result.
  const UnlockResult(this.outcome, {this.lockout, this.error, this.key});

  /// How it ended.
  final UnlockOutcome outcome;

  /// The lockout state after a wrong PIN or when a wait is running.
  final LockoutStatus? lockout;

  /// The master key read by a fresh unlock; `null` otherwise. Whoever takes
  /// it must zero it after use.
  final Uint8List? key;

  /// The error behind [UnlockOutcome.failed].
  final AppError? error;
}
