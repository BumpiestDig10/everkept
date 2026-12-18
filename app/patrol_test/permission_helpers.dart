import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/main.dart' as app;
import 'package:material_ui/material_ui.dart';
import 'package:patrol/patrol.dart';

/// What IT-12 and IT-13 share (owner Q-97). Every case starts on a fresh app:
/// Patrol clears the app's data between tests.

const String timerExplanation =
    'Show running timers in the notification shade?';
const String reminderExplanation = 'Allow reminders?';
const String timerOff =
    'Notifications are off, so the timer shows only in the app. Turn them on '
    'in Android Settings, under Apps, Everkept, Notifications, then in '
    "this app's Settings.";
const String reminderOff =
    'Notifications are off, so the reminder was saved switched off. Turn them '
    'on in Android Settings, under Apps, Everkept, Notifications, then '
    "in this app's Settings.";
const String blockedNote = 'Android is blocking notifications for Everkept.';
const String remindersBanner = 'Notifications are off for Everkept.';

/// Starts the app and goes through the first-run screens to Today. First
/// checks that this is Android 13 or newer with notifications neither allowed
/// nor refused: not allowed now, and Android's dialog still to come (the cases
/// that press [Allow] expect it).
Future<void> startFreshApp(PatrolIntegrationTester $) async {
  expect(await $.platform.android.getOsVersion(), greaterThanOrEqualTo(33));
  final android = FlutterLocalNotificationsPlugin()
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()!;
  expect(await android.areNotificationsEnabled(), isFalse);
  await app.main();
  await $('I understand').tap();
  await $(TextField).at(0).enterText('Test');
  await $('Continue').scrollTo().tap();
  await $('Skip for now').scrollTo().tap();
  await $('Start activity now').waitUntilVisible();
}

/// Starts a "Starting now" activity of [type] from Today.
Future<void> startActivity(PatrolIntegrationTester $, String type) async {
  await $('Start activity now').scrollTo().tap();
  await $(find.widgetWithText(ListTile, type)).tap();
}

/// Closes the "Timer started" pop-up.
Future<void> closeTimerPopup(PatrolIntegrationTester $) async {
  await $('OK').tap();
}

/// Whether Android's permission dialog comes up.
Future<bool> permissionDialog(PatrolIntegrationTester $) => $.platform.mobile
    .isPermissionDialogVisible(timeout: const Duration(seconds: 5));

Future<void> openMore(PatrolIntegrationTester $, String entry) async {
  await $('More').tap();
  await $(entry).tap();
}

/// The Notifications switch of Settings (Settings must be open).
Future<SwitchListTile> notificationsSwitch(PatrolIntegrationTester $) async {
  final tile = $(find.widgetWithText(SwitchListTile, 'Notifications'));
  await tile.scrollTo();
  return $.tester.widget<SwitchListTile>(tile.finder);
}
