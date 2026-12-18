import '../core/security/app_lock_controller.dart';

/// Where the lock state sends the user, or `null` to stay (P2-T2).
///
/// While locked, only the lock area (`/lock…`), `/wipe`, `/key-unreadable` and
/// its restore screen can be shown; once unlocked, the lock screens lead back
/// to `/home`.
String? lockRedirect(AppLockState state, String location) {
  // These screens work both locked and unlocked.
  final standalone =
      location == '/wipe' ||
      location == '/key-unreadable' ||
      location == '/key-unreadable/restore';
  final inLockArea =
      location == '/lock' || location.startsWith('/lock/') || standalone;
  if (state.phase == LockPhase.locked) return inLockArea ? null : '/lock';
  if (inLockArea && !standalone) return '/home';
  return null;
}
