import 'package:health_journal/core/notifications/notification_gateway.dart';

/// A [NotificationGateway] that records everything and shows nothing.
class FakeNotificationGateway implements NotificationGateway {
  /// Creates the fake. [allowed] is the notification permission it reports.
  FakeNotificationGateway({this.allowed = true, this.exactAllowed = false});

  /// What [areNotificationsAllowed] says; [requestNotificationsPermission]
  /// sets it to [grantOnRequest].
  bool allowed;

  /// What [canScheduleExact] says; [requestExactAlarms] sets it to
  /// [grantExactOnRequest].
  bool exactAllowed;

  /// What the system dialog answers when asked.
  bool grantOnRequest = true;

  /// What the "Alarms & reminders" screen ends with.
  bool grantExactOnRequest = true;

  /// How often the system dialog was requested.
  int permissionRequests = 0;

  /// What [androidSdkVersion] says.
  int sdk = 33;

  /// How often Android's notification page was opened.
  int settingsOpens = 0;

  /// How often the "Alarms & reminders" screen was opened.
  int exactRequests = 0;

  /// The onTap handler handed to [initialize].
  void Function(NotificationTap)? onTap;

  /// What [launchPayload] returns.
  String? launch;

  /// The timer notifications shown now, by id.
  final Map<int, TimerNotification> shown = {};

  /// The scheduled notifications, by id.
  final Map<int, ScheduledNotification> scheduled = {};

  /// Every call that changed something, in order, for example `show:12`.
  final List<String> calls = [];

  /// Simulates the user tapping a notification or pressing a button.
  void tap(NotificationTap tap) => onTap?.call(tap);

  @override
  Future<void> initialize({
    required void Function(NotificationTap) onTap,
  }) async {
    this.onTap = onTap;
    calls.add('initialize');
  }

  @override
  Future<bool> areNotificationsAllowed() async => allowed;

  @override
  Future<bool> requestNotificationsPermission() async {
    permissionRequests++;
    allowed = grantOnRequest;
    return allowed;
  }

  @override
  Future<int> androidSdkVersion() async => sdk;

  @override
  Future<bool> openAppNotificationSettings() async {
    settingsOpens++;
    return true;
  }

  @override
  Future<bool> canScheduleExact() async => exactAllowed;

  @override
  Future<bool> requestExactAlarms() async {
    exactRequests++;
    exactAllowed = grantExactOnRequest;
    return exactAllowed;
  }

  @override
  Future<void> showTimer(TimerNotification notification) async {
    if (!allowed) return;
    calls.add('show:${notification.id}');
    shown[notification.id] = notification;
  }

  @override
  Future<void> schedule(ScheduledNotification notification) async {
    calls.add('schedule:${notification.id}');
    scheduled[notification.id] = notification;
  }

  @override
  Future<void> cancel(int id) async {
    calls.add('cancel:$id');
    shown.remove(id);
    scheduled.remove(id);
  }

  @override
  Future<void> cancelAll() async {
    calls.add('cancelAll');
    shown.clear();
    scheduled.clear();
  }

  @override
  Future<Set<int>> pendingIds() async => scheduled.keys.toSet();

  @override
  Future<Set<int>> activeIds() async => shown.keys.toSet();

  @override
  Future<String?> launchPayload() async => launch;
}
