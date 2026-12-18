import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/security/app_lock_controller.dart';
import 'fresh_unlock_screen.dart';

/// How [turnLockOff] ended.
sealed class TurnLockOffResult {
  const TurnLockOffResult();
}

/// The lock is off now.
final class LockTurnedOff extends TurnLockOffResult {
  /// Creates the result.
  const LockTurnedOff();
}

/// The user backed out of the PIN or fingerprint check.
final class LockOffCancelled extends TurnLockOffResult {
  /// Creates the result.
  const LockOffCancelled();
}

/// The vault could not be changed; nothing was changed (E-KEY-202 ...).
final class LockOffFailed extends TurnLockOffResult {
  /// Creates the result with the [error].
  const LockOffFailed(this.error);

  /// The error to show with `lockErrorText`.
  final AppError error;
}

/// Turns the app lock off. It first asks for a fresh PIN or fingerprint and
/// passes the key of that unlock to the vault, never the session key
/// (`06_SECURITY.md` §2.4, Q-18). The Settings screen calls it (P2-T6).
Future<TurnLockOffResult> turnLockOff(
  BuildContext context,
  WidgetRef ref,
) async {
  final key = await FreshUnlockScreen.ask(context);
  if (key == null) return const LockOffCancelled();
  try {
    await ref.read(appLockProvider.notifier).disableLock(key);
    return const LockTurnedOff();
  } on AppError catch (error) {
    return LockOffFailed(error);
  }
}
