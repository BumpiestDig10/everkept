import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'notification_gateway.dart';

/// Collects the taps on notifications until the app can act on them. A tap
/// can arrive while the journal is locked or before any screen exists (the
/// app was started by it), so it is held here until `take` hands it over
/// (P9-T5, PD-26).
class NotificationTaps extends ChangeNotifier {
  final List<NotificationTap> _pending = <NotificationTap>[];

  /// Records a tap and tells the listeners.
  void add(NotificationTap tap) {
    _pending.add(tap);
    notifyListeners();
  }

  /// True while a tap is waiting.
  bool get hasPending => _pending.isNotEmpty;

  /// Hands over the oldest waiting tap, or `null`.
  NotificationTap? take() => _pending.isEmpty ? null : _pending.removeAt(0);
}

/// The taps on notifications. `main.dart` overrides it with the instance the
/// gateway feeds.
final notificationTapsProvider = Provider<NotificationTaps>((ref) {
  final taps = NotificationTaps();
  ref.onDispose(taps.dispose);
  return taps;
});
