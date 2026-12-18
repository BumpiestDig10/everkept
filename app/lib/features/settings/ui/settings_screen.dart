import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/security/app_lock_controller.dart';
import '../../../core/security/biometric_support.dart';
import '../../../core/logging/log.dart';
import '../../../core/security/secure_window.dart';
import '../../../core/time/time_providers.dart';
import '../providers.dart';
import 'notification_settings.dart';
import '../../../l10n/app_localizations.dart';
import '../../lock/ui/turn_fingerprint_on.dart';
import '../../lock/ui/lock_error_text.dart';
import '../../lock/ui/turn_lock_off.dart';
import 'notifications_switch.dart';

/// The `/settings` screen. Phase 2 has three sections: App lock, Screen
/// (block screenshots) and Your data (erase all data). Later phases add the
/// other rows of `02_FEATURES.md` §11.
class SettingsScreen extends ConsumerWidget {
  /// Creates the screen.
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final lock = ref.watch(appLockProvider);
    final blocked = ref.watch(secureWindowProvider);
    final fingerprint =
        ref.watch(fingerprintAvailabilityProvider).value ??
        FingerprintAvailability.none;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(texts.settings_title)),
      body: ListView(
        children: [
          _Heading(texts.settings_appLockSection),
          SwitchListTile(
            title: Text(texts.settings_appLockSwitch),
            subtitle: Text(texts.settings_appLockSubtitle),
            value: lock.lockOn,
            onChanged: (on) => on
                ? context.push('/settings/lock/setup')
                : _turnOff(context, ref),
          ),
          if (lock.lockOn) ...[
            ListTile(
              title: Text(texts.settings_changePin),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/settings/lock/change'),
            ),
            if (fingerprint != FingerprintAvailability.none ||
                lock.biometricAvailable)
              // A phone that refuses the fingerprint key shows the switch off
              // and not tappable, with the reason (D-43, Q-26). A switch that
              // is already on stays usable so it can be turned off.
              if (fingerprint == FingerprintAvailability.refused &&
                  !lock.biometricAvailable)
                SwitchListTile(
                  title: Text(texts.settings_fingerprintSwitch),
                  subtitle: Text(texts.lockSetup_fingerprintUnsupported),
                  value: false,
                  onChanged: null,
                )
              else
                SwitchListTile(
                  title: Text(texts.settings_fingerprintSwitch),
                  value: lock.biometricAvailable,
                  onChanged: (on) => on
                      ? turnFingerprintOn(context, ref)
                      : _fingerprintOff(context, ref),
                ),
          ],
          const Divider(),
          _Heading(texts.settings_screenSection),
          SwitchListTile(
            title: Text(texts.settings_blockScreenshots),
            subtitle: Text(texts.settings_blockScreenshotsHint),
            // Until the stored value is read, show the default (on).
            value: blocked.value ?? true,
            onChanged: blocked.isLoading
                ? null
                : (on) => _guard(context, ref, () async {
                    await ref
                        .read(secureWindowProvider.notifier)
                        .setEnabled(on);
                  }),
          ),
          const Divider(),
          _Heading(texts.settings_timeSection),
          ListTile(
            title: Text(texts.settings_timeFormat),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: SegmentedButton<bool>(
                segments: [
                  ButtonSegment(
                    value: false,
                    label: Text(texts.settings_timeFormat12),
                  ),
                  ButtonSegment(
                    value: true,
                    label: Text(texts.settings_timeFormat24),
                  ),
                ],
                selected: {ref.watch(use24HourProvider).value ?? false},
                onSelectionChanged: (selection) =>
                    _setTimeFormat(context, ref, selection.first),
              ),
            ),
          ),
          const Divider(),
          const NotificationSettings(),
          const NotificationsSwitch(),
          const Divider(),
          const Divider(),
          _Heading(texts.settings_journalSection),
          ListTile(
            title: Text(texts.profiles_manage),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/more/profiles'),
          ),
          ListTile(
            title: Text(texts.labels_title),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/settings/labels'),
          ),
          ListTile(
            title: Text(texts.bin_title),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/more/bin'),
          ),
          const Divider(),
          _Heading(texts.settings_dataSection),
          ListTile(
            title: Text(texts.settings_backup),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/more/backup'),
          ),
          ListTile(
            title: Text(texts.settings_restore),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/more/restore'),
          ),
          ListTile(
            title: Text(
              texts.settings_eraseAll,
              style: TextStyle(color: scheme.error),
            ),
            trailing: Icon(Icons.chevron_right, color: scheme.error),
            onTap: () => context.push('/wipe'),
          ),
        ],
      ),
    );
  }

  Future<void> _turnOff(BuildContext context, WidgetRef ref) async {
    final result = await turnLockOff(context, ref);
    if (result is LockOffFailed && context.mounted) {
      _show(context, lockErrorText(AppLocalizations.of(context), result.error));
    }
  }

  Future<void> _setTimeFormat(
    BuildContext context,
    WidgetRef ref,
    bool use24Hour,
  ) async {
    final failed = AppLocalizations.of(context).error_generic;
    try {
      await ref.read(setUse24HourProvider)(use24Hour);
    } on Object catch (error) {
      Log.e('settings', 'E-GEN-901', error);
      if (context.mounted) _show(context, failed);
    }
  }

  Future<void> _fingerprintOff(BuildContext context, WidgetRef ref) =>
      _guard(context, ref, () async {
        await ref.read(appLockProvider.notifier).disableBiometric();
      });

  Future<void> _guard(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function() action,
  ) async {
    try {
      await action();
    } on AppError catch (error) {
      if (context.mounted) {
        _show(context, lockErrorText(AppLocalizations.of(context), error));
      }
    }
  }

  void _show(BuildContext context, String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall
            ?.copyWith(color: Theme.of(context).colorScheme.primary),
      ),
    );
  }
}
