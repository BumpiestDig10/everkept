import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logging/log.dart';
import '../../../core/notifications/notification_permission.dart';
import '../../../core/notifications/notification_providers.dart';
import '../../../core/security/security_providers.dart';
import '../../../l10n/app_localizations.dart';
import '../../reminders/providers.dart';

/// The "Notifications" master switch of Settings (owner Q-86, WT-SET-03):
/// off cancels every reminder and timer notification, on plans them again.
/// It never changes a reminder's own on/off.
class NotificationsSwitch extends ConsumerWidget {
  /// Creates the switch.
  const NotificationsSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final on = ref.watch(notificationsEnabledProvider).value ?? true;
    // While Android blocks the app's notifications the switch is Off and
    // cannot be turned on (owner Q-93).
    final blocked = ref.watch(notificationsBlockedProvider).value ?? false;
    final tile = SwitchListTile(
      title: Text(texts.settings_notifMasterSwitch),
      subtitle: Text(texts.settings_notifMasterHint),
      value: !blocked && on,
      onChanged: blocked
          ? null
          : (value) async {
              try {
                await ref.read(setNotificationsEnabledProvider)(value);
              } on Object catch (error) {
                Log.e('settings', 'E-GEN-901', error);
                if (context.mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(texts.error_generic)));
                }
              }
            },
    );
    if (!blocked) return tile;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        tile,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(texts.settings_notifBlockedNote),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: TextButton(
            onPressed: () => _openAndroidSettings(context, ref),
            child: Text(texts.settings_notifBlockedButton),
          ),
        ),
      ],
    );
  }

  Future<void> _openAndroidSettings(BuildContext context, WidgetRef ref) async {
    try {
      await visitNotificationSettings(
        ref.read(notificationGatewayProvider),
        guard: ref.read(externalActivityGuardProvider),
      );
      if (context.mounted) ref.invalidate(notificationsAllowedProvider);
    } on Object catch (error) {
      Log.e('settings', 'E-GEN-901', error);
    }
  }
}
