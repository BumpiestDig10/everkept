/// The two notification channels of the app (P9-T1, `09_PHASES.md`).
enum NotificationChannel {
  /// Running timers: low importance, silent.
  timers,

  /// Reminders: default importance.
  reminders,
}

/// How a scheduled notification repeats (P9-T3).
enum NotificationRepeat {
  /// It fires once (the rolling water window, D-42).
  none,

  /// It fires every day at the same wall-clock time.
  daily,

  /// It fires every week on the weekday of its first fire date.
  weekly,
}

/// What the user did with a notification: tapped it, or pressed an action.
final class NotificationTap {
  /// Creates a tap. [actionId] is `null` for a tap on the notification.
  const NotificationTap({this.payload, this.actionId});

  /// The payload the notification was posted with (no health content).
  final String? payload;

  /// The id of the pressed action button, or `null`.
  final String? actionId;
}

/// The ongoing notification of one running timer (F-23).
final class TimerNotification {
  /// Creates the notification description.
  const TimerNotification({
    required this.id,
    required this.title,
    required this.payload,
    this.body,
    this.startUtcMs,
  });

  /// The OS notification id.
  final int id;

  /// The title ("Timer running" unless details are on, PD-11).
  final String title;

  /// The second line, or `null`.
  final String? body;

  /// What a tap or the Stop action hands back (`NotificationPayload`).
  final String payload;

  /// The timer's start in UTC milliseconds. When set, the notification shows
  /// Android's ticking counter from that moment (only with "Show details in
  /// notifications" on, Q-83); `null` shows no counter and no time.
  final int? startUtcMs;
}

/// A notification that the OS shows later, once or repeating (F-24..F-26).
final class ScheduledNotification {
  /// Creates the scheduled notification.
  const ScheduledNotification({
    required this.id,
    required this.title,
    required this.payload,
    required this.zoneId,
    required this.localDate,
    required this.minute,
    required this.repeat,
    required this.exact,
    this.body,
  });

  /// The OS notification id (`reminder_notifications`, `05` §2.10).
  final int id;

  /// The title.
  final String title;

  /// The second line, or `null`.
  final String? body;

  /// What a tap hands back.
  final String payload;

  /// The IANA zone whose wall clock [localDate] and [minute] belong to (the
  /// phone's current zone: reminders follow local wall-clock time).
  final String zoneId;

  /// The first fire date, `YYYY-MM-DD`.
  final String localDate;

  /// The wall-clock minute of the day (0–1439).
  final int minute;

  /// How it repeats.
  final NotificationRepeat repeat;

  /// True for exact timing (the user allowed "Alarms & reminders", PD-12),
  /// false for inexact timing.
  final bool exact;
}

/// The one door to the phone's notification system (`04_ARCHITECTURE.md` §1).
/// The real implementation wraps `flutter_local_notifications`; tests use a
/// fake. Nothing else in the app talks to the plugin.
abstract interface class NotificationGateway {
  /// Starts the plugin and creates the two channels. [onTap] receives every
  /// tap and action press while the app is running.
  Future<void> initialize({required void Function(NotificationTap) onTap});

  /// Whether the phone lets the app show notifications right now. Check it
  /// every time a feature needs it: the user can revoke it any time
  /// (`07_PERMISSIONS.md` §5).
  Future<bool> areNotificationsAllowed();

  /// Asks Android for the notification permission (Android 13+; on older
  /// versions it is granted). Returns whether it is granted afterwards. Only
  /// call it after the in-app explanation (`07` §5).
  Future<bool> requestNotificationsPermission();

  /// The Android version (`Build.VERSION.SDK_INT`). 33 (Android 13) and newer
  /// have the permission dialog.
  Future<int> androidSdkVersion();

  /// Opens Android's notification page for this app (Android 12 or older,
  /// `07` §5 rule 5). Returns whether a page could be opened.
  Future<bool> openAppNotificationSettings();

  /// Whether exact alarms are allowed right now ("Alarms & reminders").
  Future<bool> canScheduleExact();

  /// Opens the system "Alarms & reminders" screen (PD-12). Returns whether
  /// exact alarms are allowed afterwards.
  Future<bool> requestExactAlarms();

  /// Shows (or replaces) the ongoing notification of a running timer, with a
  /// Stop action. Does nothing when notifications are not allowed.
  Future<void> showTimer(TimerNotification notification);

  /// Schedules a reminder notification.
  Future<void> schedule(ScheduledNotification notification);

  /// Cancels the notification with [id], shown or scheduled.
  Future<void> cancel(int id);

  /// Cancels every notification of the app (the wipe, `06` §2.4).
  Future<void> cancelAll();

  /// The ids of the scheduled (pending) notifications.
  Future<Set<int>> pendingIds();

  /// The ids of the notifications shown right now.
  Future<Set<int>> activeIds();

  /// The payload of the notification that started the app, or `null`.
  Future<String?> launchPayload();
}
