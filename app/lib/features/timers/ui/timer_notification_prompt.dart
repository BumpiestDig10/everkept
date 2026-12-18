import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logging/log.dart';
import '../../../core/notifications/notification_permission.dart';
import '../../../core/notifications/notification_providers.dart';
import '../../../core/security/app_lock_controller.dart' show databaseProvider;
import '../../../core/security/security_providers.dart';
import '../../../l10n/app_localizations.dart';
import '../../reminders/ui/notification_answer.dart';
import '../notification_providers.dart';

bool _asking = false;

/// Asks for the notification permission the first time a timer runs, just in
/// time (`07_PERMISSIONS.md` §5): the in-app explanation comes first and only
/// [Allow] opens Android's dialog. The state is checked every time; the
/// explanation is shown once. With [started] (a timer that was just started)
/// and notifications still off, a later call shows the message that says how
/// to turn them on. The timers work either way.
Future<void> askTimerNotificationPermission(
  BuildContext context,
  WidgetRef ref, {
  bool started = false,
}) async {
  if (_asking) return;
  _asking = true;
  try {
    final gateway = ref.read(notificationGatewayProvider);
    if (await gateway.areNotificationsAllowed()) return;
    final settings = ref.read(databaseProvider).settingsDao;
    if (await settings.get(timerNotifPromptedKey) == '1') {
      // Explained before: every later start while still blocked says so
      // (owner Q-93).
      if (started && context.mounted) {
        _showOff(
          ScaffoldMessenger.of(context),
          AppLocalizations.of(context).notif_permTimerDenied,
        );
      }
      return;
    }
    await settings.set(timerNotifPromptedKey, '1');
    if (!context.mounted) return;
    // Kept now: the screen may be gone after the visit to Android Settings.
    final messenger = ScaffoldMessenger.of(context);
    final denied = AppLocalizations.of(context).notif_permTimerDenied;
    // True for [Allow], false for [Not now], null when closed without either.
    bool? answer;
    final outcome = await ensureNotificationPermission(
      gateway,
      explain: () async {
        answer = await _explain(context);
        await rememberNotificationsAsked(ref);
        return answer ?? false;
      },
      guard: ref.read(externalActivityGuardProvider),
    );
    if (outcome == NotificationPermissionOutcome.granted) {
      if (answer == true) await switchNotificationsOn(ref);
      ref.read(timerNotificationSyncProvider).refresh();
    } else if (outcome == NotificationPermissionOutcome.denied ||
        answer == null) {
      // Closing the explanation without a button is a denial (Q-95).
      _showOff(messenger, denied);
    }
  } on Object catch (error) {
    Log.e('notifications', 'E-NOT-704', error);
  } finally {
    _asking = false;
  }
}

void _showOff(ScaffoldMessengerState messenger, String text) {
  if (messenger.mounted) {
    messenger.showSnackBar(SnackBar(content: Text(text)));
  }
}

Future<bool?> _explain(BuildContext context) {
  final texts = AppLocalizations.of(context);
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(texts.notif_permTitle),
      content: Text(texts.notif_permBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(texts.notif_permNotNow),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(texts.notif_permAllow),
        ),
      ],
    ),
  );
}
