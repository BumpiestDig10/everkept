import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/font_licenses.dart';
import 'core/crypto/master_key_vault.dart';
import 'core/crypto/secure_key_value_store.dart';
import 'core/db/app_boot.dart';
import 'core/db/app_database.dart';
import 'core/files/temp_files.dart';
import 'core/logging/log.dart';
import 'core/notifications/notification_background.dart';
import 'core/notifications/notification_gateway.dart' show NotificationTap;
import 'core/notifications/notification_providers.dart';
import 'core/notifications/notification_taps.dart';
import 'core/notifications/notification_texts.dart';
import 'core/notifications/plugin_notification_gateway.dart';
import 'core/security/lockout_policy.dart';
import 'core/security/security_providers.dart';
import 'core/time/clock.dart';
import 'features/backup/data/picker_cache.dart';
import 'l10n/app_localizations.dart';

/// Starts the app: opens the vault and the encrypted database, then shows the
/// first screen (`04_ARCHITECTURE.md` §4).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();
  // No screen exists yet, so the fingerprint prompt texts are read directly.
  final texts = lookupAppLocalizations(const Locale('en'));
  final vaultStore = PluginKeyValueStore.vault();
  final vault = MasterKeyVault(
    vault: vaultStore,
    bio: PluginKeyValueStore.bio(
      promptTitle: texts.bio_promptTitle,
      promptCancel: texts.bio_promptCancel,
    ),
  );
  final taps = NotificationTaps();
  final notifications = PluginNotificationGateway(
    texts: NotificationTexts.from(texts),
    backgroundHandler: hjNotificationBackground,
  );
  try {
    await notifications.initialize(onTap: taps.add);
    // The app may have been started by a tap on a notification (PD-26).
    final launch = await notifications.launchPayload();
    if (launch != null) taps.add(NotificationTap(payload: launch));
  } on Object catch (error) {
    // Notifications are a convenience: a failure here must not stop the app.
    Log.e('notifications', 'E-NOT-701', error);
  }
  final temp = await TempFiles.create();
  final boot = await bootApp(
    vault: vault,
    temp: temp,
    databaseFile: defaultDatabaseFile,
  );
  // A picker copy left by a killed flow goes before any screen (Q-77).
  await clearPickerCache();
  runApp(
    ProviderScope(
      overrides: [
        bootResultProvider.overrideWithValue(boot),
        masterKeyVaultProvider.overrideWithValue(vault),
        lockoutPolicyProvider.overrideWithValue(
          LockoutPolicy(store: vaultStore, clock: const SystemClock()),
        ),
        tempFilesProvider.overrideWithValue(temp),
        notificationGatewayProvider.overrideWithValue(notifications),
        notificationTapsProvider.overrideWithValue(taps),
      ],
      child: App(boot: boot),
    ),
  );
}
