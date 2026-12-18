import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../time/zone_ref.dart';
import 'notification_gateway.dart';
import 'notification_payload.dart';
import 'notification_texts.dart';

/// The Android id of the "Timers" channel.
const String timersChannelId = 'hj_timers';

/// The Android id of the "Reminders" channel.
const String remindersChannelId = 'hj_reminders';

/// The small icon of every notification: the white bell drawable
/// `ic_stat_notify` (P9-T1b); `res/raw/keep.xml` keeps it in release builds.
const String _notificationIcon = 'ic_stat_notify';

/// How a timer notification looks (F-23): ongoing, silent, with a Stop button.
/// Its lock-screen visibility is `private` (PD-11, UT-NOT-02): on a locked
/// phone Android hides the content.
@visibleForTesting
AndroidNotificationDetails timerNotificationDetails(
  NotificationTexts texts, {
  int? startUtcMs,
}) => AndroidNotificationDetails(
  timersChannelId,
  texts.timersChannelName,
  channelDescription: texts.timersChannelDescription,
  importance: Importance.low,
  priority: Priority.low,
  ongoing: true,
  autoCancel: false,
  silent: true,
  onlyAlertOnce: true,
  // Android's own ticking counter from the start, only when asked for
  // (details on, Q-83); otherwise no time at all.
  showWhen: startUtcMs != null,
  when: startUtcMs,
  usesChronometer: startUtcMs != null,
  visibility: NotificationVisibility.private,
  actions: <AndroidNotificationAction>[
    AndroidNotificationAction(
      stopActionId,
      texts.stopAction,
      showsUserInterface: false,
      cancelNotification: true,
    ),
  ],
);

/// How a reminder notification looks (F-24..F-26): default importance, and
/// `private` on the lock screen like every notification (PD-11, UT-NOT-02).
@visibleForTesting
AndroidNotificationDetails reminderNotificationDetails(
  NotificationTexts texts,
) => AndroidNotificationDetails(
  remindersChannelId,
  texts.remindersChannelName,
  channelDescription: texts.remindersChannelDescription,
  importance: Importance.defaultImportance,
  priority: Priority.defaultPriority,
  visibility: NotificationVisibility.private,
  category: AndroidNotificationCategory.reminder,
);

/// The wall-clock moment of [request] in its zone.
@visibleForTesting
tz.TZDateTime scheduledMoment(ScheduledNotification request) {
  initTimeZoneDatabase();
  final parts = request.localDate.split('-');
  return tz.TZDateTime(
    tz.getLocation(request.zoneId),
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
    request.minute ~/ 60,
    request.minute % 60,
  );
}

/// The real [NotificationGateway], on `flutter_local_notifications` 23.
class PluginNotificationGateway implements NotificationGateway {
  /// Creates the gateway. [backgroundHandler] receives a pressed action
  /// button while the app is closed or in the background; it must be a
  /// top-level function (it runs in its own isolate, `09_PHASES.md` P9-T2).
  PluginNotificationGateway({
    required this._texts,
    this._backgroundHandler,
    FlutterLocalNotificationsPlugin? plugin,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final NotificationTexts _texts;
  final DidReceiveBackgroundNotificationResponseCallback? _backgroundHandler;
  final FlutterLocalNotificationsPlugin _plugin;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<void> initialize({
    required void Function(NotificationTap) onTap,
  }) async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(_notificationIcon),
      ),
      onDidReceiveNotificationResponse: (response) => onTap(
        NotificationTap(payload: response.payload, actionId: response.actionId),
      ),
      onDidReceiveBackgroundNotificationResponse: _backgroundHandler,
    );
    final android = _android;
    if (android == null) return;
    await android.createNotificationChannel(
      AndroidNotificationChannel(
        timersChannelId,
        _texts.timersChannelName,
        description: _texts.timersChannelDescription,
        importance: Importance.low,
        playSound: false,
        enableVibration: false,
        showBadge: false,
      ),
    );
    await android.createNotificationChannel(
      AndroidNotificationChannel(
        remindersChannelId,
        _texts.remindersChannelName,
        description: _texts.remindersChannelDescription,
        importance: Importance.defaultImportance,
      ),
    );
  }

  @override
  Future<bool> areNotificationsAllowed() async =>
      await _android?.areNotificationsEnabled() ?? false;

  @override
  Future<bool> requestNotificationsPermission() async {
    await _android?.requestNotificationsPermission();
    return areNotificationsAllowed();
  }

  static const MethodChannel _device = MethodChannel(
    'com.healthjournal.app/device',
  );

  @override
  Future<int> androidSdkVersion() async =>
      (await _device.invokeMethod<int>('sdkInt'))!;

  @override
  Future<bool> openAppNotificationSettings() async =>
      await _android?.openAppNotificationSettings() ?? false;

  @override
  Future<bool> canScheduleExact() async =>
      await _android?.canScheduleExactNotifications() ?? false;

  @override
  Future<bool> requestExactAlarms() async {
    await _android?.requestExactAlarmsPermission();
    return canScheduleExact();
  }

  @override
  Future<void> showTimer(TimerNotification notification) async {
    if (!await areNotificationsAllowed()) return;
    await _plugin.show(
      id: notification.id,
      title: notification.title,
      body: notification.body,
      notificationDetails: NotificationDetails(
        android: timerNotificationDetails(
          _texts,
          startUtcMs: notification.startUtcMs,
        ),
      ),
      payload: notification.payload,
    );
  }

  @override
  Future<void> schedule(ScheduledNotification notification) =>
      _plugin.zonedSchedule(
        id: notification.id,
        title: notification.title,
        body: notification.body,
        scheduledDate: scheduledMoment(notification),
        notificationDetails: NotificationDetails(
          android: reminderNotificationDetails(_texts),
        ),
        androidScheduleMode: notification.exact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
        payload: notification.payload,
        matchDateTimeComponents: switch (notification.repeat) {
          NotificationRepeat.none => null,
          NotificationRepeat.daily => DateTimeComponents.time,
          NotificationRepeat.weekly => DateTimeComponents.dayOfWeekAndTime,
        },
      );

  @override
  Future<void> cancel(int id) => _plugin.cancel(id: id);

  @override
  Future<void> cancelAll() => _plugin.cancelAll();

  @override
  Future<Set<int>> pendingIds() async => {
    for (final request in await _plugin.pendingNotificationRequests())
      request.id,
  };

  @override
  Future<Set<int>> activeIds() async => {
    for (final active in await _plugin.getActiveNotifications()) ?active.id,
  };

  @override
  Future<String?> launchPayload() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details == null || !details.didNotificationLaunchApp) return null;
    return details.notificationResponse?.payload;
  }
}
