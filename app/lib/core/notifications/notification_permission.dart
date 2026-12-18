import 'dart:async';

import 'package:flutter/widgets.dart' show AppLifecycleListener;

import '../security/external_activity_guard.dart';
import 'notification_gateway.dart';

/// How a request for the notification permission ended.
enum NotificationPermissionOutcome {
  /// Notifications are allowed (already, or the user just allowed them).
  granted,

  /// The user answered "Not now" to the in-app explanation, so Android was
  /// not asked.
  declined,

  /// Android was asked and the answer was no (or it no longer asks because
  /// the user chose "Don't ask again").
  denied,
}

/// Makes sure notifications are allowed, just in time (`07_PERMISSIONS.md` §5):
///
/// 1. the state is checked first, every time (the user can revoke it any time);
/// 2. only when it is off, [explain] shows the in-app explanation with
///    [Allow] and [Not now] and returns true for [Allow];
/// 3. only [Allow] triggers the system dialog. Android 12 or older has none:
///    [Allow] opens Android's notification page for the app, and the state is
///    read again when the app is back (owner Q-89). That visit is wrapped in
///    [guard], so it does not count towards the auto-lock.
///
/// Nothing loops: a "no" is returned as [NotificationPermissionOutcome.denied]
/// and the caller shows the text that says how to turn notifications on in
/// Android Settings. The feature that needed it degrades; the app is never
/// blocked.
Future<NotificationPermissionOutcome> ensureNotificationPermission(
  NotificationGateway gateway, {
  required Future<bool> Function() explain,
  ExternalActivityGuard? guard,
}) async {
  if (await gateway.areNotificationsAllowed()) {
    return NotificationPermissionOutcome.granted;
  }
  if (!await explain()) return NotificationPermissionOutcome.declined;
  final bool allowed;
  if (await gateway.androidSdkVersion() > 32) {
    allowed = await gateway.requestNotificationsPermission();
  } else {
    allowed = await visitNotificationSettings(gateway, guard: guard);
  }
  return allowed
      ? NotificationPermissionOutcome.granted
      : NotificationPermissionOutcome.denied;
}

/// True when Android blocks the app's notifications. On Android 13 or newer a
/// fresh install has them off until the app asks, so until it has [asked]
/// once, "not allowed" means "not asked yet" (owner Q-94).
Future<bool> notificationsBlocked(
  NotificationGateway gateway, {
  required Future<bool> Function() asked,
}) async {
  if (await gateway.areNotificationsAllowed()) return false;
  return await gateway.androidSdkVersion() <= 32 || await asked();
}

/// Opens Android's notification page for the app, waits until the app is back
/// and returns whether notifications are allowed then. The visit does not
/// count towards the auto-lock ([guard]).
Future<bool> visitNotificationSettings(
  NotificationGateway gateway, {
  ExternalActivityGuard? guard,
}) => (guard ?? ExternalActivityGuard()).run(() => _visit(gateway));

Future<bool> _visit(NotificationGateway gateway) async {
  final back = Completer<void>();
  // Listening before the page opens, so the return is never missed.
  final listener = AppLifecycleListener(
    onResume: () {
      if (!back.isCompleted) back.complete();
    },
  );
  try {
    if (await gateway.openAppNotificationSettings()) await back.future;
  } finally {
    listener.dispose();
  }
  return gateway.areNotificationsAllowed();
}
