import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/logging/log.dart';
import '../../../core/notifications/notification_providers.dart';
import '../../../core/security/app_lock_controller.dart' show databaseProvider;
import '../providers.dart';

/// What both notification explanations (timer and reminder) do once they are
/// closed. A failure is only logged: the timer or reminder goes on.

/// From now on "not allowed" counts as a block (owner Q-94), also when the
/// explanation was closed without a button (Q-95).
Future<void> rememberNotificationsAsked(WidgetRef ref) async {
  try {
    await ref.read(databaseProvider).settingsDao.set(notifAskedKey, '1');
  } on Object catch (error) {
    Log.e('notifications', 'E-NOT-704', error);
  }
}

/// [Allow] ended with notifications allowed: the app's own switch goes On and
/// the reminders are planned (owner Q-93).
Future<void> switchNotificationsOn(WidgetRef ref) async {
  try {
    await ref.read(setNotificationsEnabledProvider)(true);
  } on Object catch (error) {
    Log.e('notifications', 'E-NOT-704', error);
  }
}
