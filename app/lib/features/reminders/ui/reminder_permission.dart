import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/notifications/notification_permission.dart';
import '../../../core/notifications/notification_providers.dart';
import '../../../core/security/security_providers.dart';
import '../../../l10n/app_localizations.dart';
import 'notification_answer.dart';

/// Makes sure Android lets the app show notifications before a reminder is
/// switched on or saved, just in time (`07_PERMISSIONS.md` §5): the state is
/// checked first, the in-app explanation comes next, and only [Allow] opens
/// Android's dialog. Returns true when notifications are allowed. A "no" is
/// never asked in a loop: the explanation says how to change it later.
Future<bool> askReminderPermission(BuildContext context, WidgetRef ref) async {
  // True for [Allow], false for [Not now], null when closed without either.
  bool? answer;
  final outcome = await ensureNotificationPermission(
    ref.read(notificationGatewayProvider),
    explain: () async {
      answer = await _explain(context);
      await rememberNotificationsAsked(ref);
      return answer ?? false;
    },
    guard: ref.read(externalActivityGuardProvider),
  );
  final granted = outcome == NotificationPermissionOutcome.granted;
  if (granted && answer == true) await switchNotificationsOn(ref);
  return granted;
}

Future<bool?> _explain(BuildContext context) {
  final texts = AppLocalizations.of(context);
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(texts.notif_permReminderTitle),
      content: Text(texts.notif_permReminderBody),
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
