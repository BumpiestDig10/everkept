import 'dart:ui';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';

import '../logging/log.dart';
import '../time/clock.dart';
import 'notification_payload.dart';
import 'pending_timer_stops.dart';
import 'timer_stop_recorder.dart';

Future<String?> _deviceZoneId() async =>
    (await FlutterTimezone.getLocalTimezone()).identifier;

/// Runs when a button of a notification is pressed: in the plugin's own
/// isolate, also while the app is open (an action without `showsUserInterface`
/// always runs here). That isolate has no encrypted database, so this only
/// records the Stop (`06_SECURITY.md` §6). The plugin cancels the notification
/// itself, because the Stop action says so.
@pragma('vm:entry-point')
Future<void> hjNotificationBackground(NotificationResponse response) async {
  if (response.actionId != stopActionId) return;
  final payload = NotificationPayload.parse(response.payload);
  if (payload is! TimerPayload) return;
  try {
    // A fresh isolate has no plugins registered yet.
    DartPluginRegistrant.ensureInitialized();
    await recordTimerStop(
      store: PrefsPendingStopStore(),
      payload: payload,
      clock: const SystemClock(),
      readZoneId: _deviceZoneId,
    );
  } on Object catch (error) {
    Log.e('notifications', 'E-NOT-702', error);
  }
}
