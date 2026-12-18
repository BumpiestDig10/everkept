import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/db/app_database.dart';
import '../../../core/logging/log.dart';
import '../../../core/notifications/notification_payload.dart';
import '../../../core/notifications/notification_taps.dart';
import '../../../core/security/app_lock_controller.dart' show databaseProvider;
import '../../../l10n/app_localizations.dart';
import '../data/notification_route_resolver.dart';

/// Where a tap on a notification goes; tests override it.
final notificationRouteResolverProvider =
    Provider<Future<String?> Function(NotificationPayload)>((ref) {
      final AppDatabase db = ref.read(databaseProvider);
      return (payload) => resolveNotificationRoute(db, payload);
    });

/// Opens the screen a tapped notification is about (PD-26, P9-T5). It sits
/// in the shell of the unlocked app, so while the journal is locked a tap
/// waits in [NotificationTaps], and after the unlock the lock screen has led
/// back to the app and the tap is handled here. A tap on something that is
/// gone opens the home screen with "This item no longer exists" (EC-NOT-08).
class NotificationTapHost extends ConsumerStatefulWidget {
  /// Creates the host around [child].
  const NotificationTapHost({super.key, required this.child});

  /// The app below.
  final Widget child;

  @override
  ConsumerState<NotificationTapHost> createState() =>
      _NotificationTapHostState();
}

class _NotificationTapHostState extends ConsumerState<NotificationTapHost> {
  late final NotificationTaps _taps;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _taps = ref.read(notificationTapsProvider);
    _taps.addListener(_drain);
    // The app may have been started by the tap.
    WidgetsBinding.instance.addPostFrameCallback((_) => _drain());
  }

  @override
  void dispose() {
    _taps.removeListener(_drain);
    super.dispose();
  }

  Future<void> _drain() async {
    if (_busy || !mounted) return;
    _busy = true;
    try {
      while (mounted && _taps.hasPending) {
        final tap = _taps.take();
        // A pressed button (Stop) is handled by the background handler.
        if (tap == null || tap.actionId != null) continue;
        final payload = NotificationPayload.parse(tap.payload);
        if (payload == null) continue;
        await _open(payload);
      }
    } on Object catch (error) {
      Log.e('notifications', 'E-NOT-706', error);
    } finally {
      _busy = false;
    }
  }

  Future<void> _open(NotificationPayload payload) async {
    final route = await ref.read(notificationRouteResolverProvider)(payload);
    if (!mounted) return;
    final router = GoRouter.of(context);
    if (route == null) {
      router.go('/home');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).notif_itemMissing)),
      );
      return;
    }
    if (route == '/home') {
      router.go('/home');
    } else {
      await router.push<Object?>(route);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
