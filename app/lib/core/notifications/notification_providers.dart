import 'dart:ui' show Locale;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../security/app_lock_controller.dart' show databaseProvider;
import 'noop_notification_gateway.dart';
import 'notification_gateway.dart';
import 'notification_texts.dart';

/// The settings key of "Show details in notifications" (PD-11, `05` §2.11):
/// `1` shows details, anything else (the default) keeps the text generic.
const String notifShowDetailsKey = 'notif_show_details';

/// The settings key of the master switch (`05` §2.11, owner Q-86): `0` = no
/// reminder or timer notification at all; missing = `1`.
const String notifEnabledKey = 'notif_enabled';

/// The settings key that says the app has asked for notifications once: an
/// explanation (timer or reminder) was answered (`02` §15, owner Q-94).
const String notifAskedKey = 'notif_asked';

/// True while notifications are on in Settings (the default). Needs the open
/// database.
final notificationsEnabledProvider = StreamProvider<bool>(
  (ref) => ref
      .watch(databaseProvider)
      .settingsDao
      .watch(notifEnabledKey)
      .map((value) => value != '0'),
);

/// The notification gateway. `main.dart` overrides it with the real one; the
/// default does nothing, so tests need no override.
final notificationGatewayProvider = Provider<NotificationGateway>(
  (ref) => const NoopNotificationGateway(),
);

/// The notification texts (English only, D-35), read from the ARB file.
final notificationTextsProvider = Provider<NotificationTexts>(
  (ref) => NotificationTexts.from(lookupAppLocalizations(const Locale('en'))),
);

/// True when the user turned "Show details in notifications" on (PD-11).
/// Needs the open database.
final showNotificationDetailsProvider = StreamProvider<bool>(
  (ref) => ref
      .watch(databaseProvider)
      .settingsDao
      .watch(notifShowDetailsKey)
      .map((value) => value == '1'),
);

/// Writes the setting "Show details in notifications".
final setShowNotificationDetailsProvider =
    Provider<Future<void> Function(bool)>((ref) {
      final settings = ref.watch(databaseProvider).settingsDao;
      return (on) => settings.set(notifShowDetailsKey, on ? '1' : '0');
    });

/// The settings key that remembers that the notification permission was
/// explained once (`1`): the explanation is not shown again, nothing loops
/// (`07_PERMISSIONS.md` §5). Reviewable default, see `PROGRESS.md` P9-T2.
const String timerNotifPromptedKey = 'timer_notif_prompted';
