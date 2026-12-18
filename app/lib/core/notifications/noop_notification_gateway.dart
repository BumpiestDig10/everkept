import 'notification_gateway.dart';

/// A [NotificationGateway] that does nothing: nothing is shown or scheduled,
/// and it reports the permission as given so that no screen test shows the
/// permission explanation. It is the default of `notificationGatewayProvider`, so a screen
/// test needs no override; `main.dart` replaces it with the real gateway.
class NoopNotificationGateway implements NotificationGateway {
  /// Creates the gateway.
  const NoopNotificationGateway();

  @override
  Future<void> initialize({
    required void Function(NotificationTap) onTap,
  }) async {}

  @override
  Future<bool> areNotificationsAllowed() async => true;

  @override
  Future<bool> requestNotificationsPermission() async => false;

  @override
  Future<int> androidSdkVersion() async => 33;

  @override
  Future<bool> openAppNotificationSettings() async => false;

  @override
  Future<bool> canScheduleExact() async => false;

  @override
  Future<bool> requestExactAlarms() async => false;

  @override
  Future<void> showTimer(TimerNotification notification) async {}

  @override
  Future<void> schedule(ScheduledNotification notification) async {}

  @override
  Future<void> cancel(int id) async {}

  @override
  Future<void> cancelAll() async {}

  @override
  Future<Set<int>> pendingIds() async => const {};

  @override
  Future<Set<int>> activeIds() async => const {};

  @override
  Future<String?> launchPayload() async => null;
}
