import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logging/log.dart';
import '../../../core/notifications/notification_providers.dart';
import '../../../l10n/app_localizations.dart';

/// The "Notifications" section of Settings: "Show details in notifications"
/// (PD-11). Off by default, notifications only say that something is on;
/// turning it on first shows a warning.
class NotificationSettings extends ConsumerWidget {
  /// Creates the section.
  const NotificationSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final on = ref.watch(showNotificationDetailsProvider).value ?? false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Text(
            texts.settings_notifSection,
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(color: Theme.of(context).colorScheme.primary),
          ),
        ),
        SwitchListTile(
          title: Text(texts.settings_notifDetailsSwitch),
          subtitle: Text(texts.settings_notifDetailsHint),
          value: on,
          onChanged: (value) => _set(context, ref, value),
        ),
      ],
    );
  }

  Future<void> _set(BuildContext context, WidgetRef ref, bool value) async {
    final texts = AppLocalizations.of(context);
    if (value) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(texts.settings_notifDetailsWarnTitle),
          content: Text(texts.settings_notifDetailsWarnBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(texts.settings_notifDetailsWarnCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(texts.settings_notifDetailsWarnConfirm),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }
    try {
      await ref.read(setShowNotificationDetailsProvider)(value);
    } on Object catch (error) {
      Log.e('settings', 'E-GEN-901', error);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(texts.error_generic)));
      }
    }
  }
}
