import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/logging/log.dart';
import '../core/notifications/notification_providers.dart'
    show notifAskedKey, notifEnabledKey, notificationGatewayProvider;
import '../core/notifications/notification_permission.dart';
import '../core/security/app_lock_controller.dart';
import '../core/security/external_activity_guard.dart';
import '../core/security/secure_window.dart';
import '../core/security/security_providers.dart';
import '../core/time/clock.dart';
import '../core/time/time_providers.dart';
import '../features/recycle_bin/providers.dart';
import '../features/reminders/providers.dart';
import '../features/timers/notification_providers.dart';

/// Decides when the app locks itself after time in the background
/// (D-10, `04_ARCHITECTURE.md` §5). Pure logic, so tests drive it with a
/// `FakeClock`.
class AutoLockTracker {
  /// Creates the tracker. [lockOn] says whether the app lock is on and [lock]
  /// locks the journal.
  AutoLockTracker({
    required this._clock,
    required this._guard,
    required this._lockOn,
    required this._lock,
  });

  /// How long the app may stay in the background before it locks.
  static const Duration limit = Duration(minutes: 5);

  final Clock _clock;
  final ExternalActivityGuard _guard;
  final bool Function() _lockOn;
  final Future<void> Function() _lock;

  DateTime? _backgroundedAt;

  /// The app went to the background (paused or hidden). Time in a screen that
  /// the app opened itself does not count, so nothing is stored then.
  void onBackground() {
    if (!_lockOn() || _guard.active) return;
    _backgroundedAt ??= _clock.now();
  }

  /// The app came back. Locks when it was away for [limit] or longer. The
  /// stored time is always cleared.
  Future<void> onForeground() async {
    final at = _backgroundedAt;
    _backgroundedAt = null;
    if (at == null || !_lockOn()) return;
    if (_clock.now().difference(at) >= limit) await _lock();
  }
}

/// Mounted once above the router. Feeds Android's lifecycle changes to an
/// [AutoLockTracker].
class AppLifecycleHost extends ConsumerStatefulWidget {
  /// Creates the host around [child].
  const AppLifecycleHost({super.key, required this.child});

  /// The app below.
  final Widget child;

  @override
  ConsumerState<AppLifecycleHost> createState() => _AppLifecycleHostState();
}

class _AppLifecycleHostState extends ConsumerState<AppLifecycleHost>
    with WidgetsBindingObserver {
  late final AutoLockTracker _tracker;

  // What Android's notification setting said the last time it was looked at.
  bool _notificationsAllowed = true;

  @override
  void initState() {
    super.initState();
    _tracker = AutoLockTracker(
      clock: ref.read(clockProvider),
      guard: ref.read(externalActivityGuardProvider),
      lockOn: () => ref.read(appLockProvider).lockOn,
      lock: () => ref.read(appLockProvider.notifier).lock(),
    );
    WidgetsBinding.instance.addObserver(this);
    // Reading the screenshot setting applies the stored value to the window
    // (`04_ARCHITECTURE.md` §4 step 3).
    ref.read(secureWindowProvider);
    // Items that have been in the bin for more than 7 days are erased when
    // the app starts unlocked and after every unlock, that is, whenever the
    // database becomes available (PD-22, P3-T6).
    ref.listenManual(appLockProvider.select((s) => s.database), (
      previous,
      database,
    ) {
      if (database != null) {
        // One step later (P9-T10, Q-91): inside this listener Riverpod has not
        // yet marked `databaseProvider` as changed, so after a lock and unlock
        // a read here still gets the "journal is locked" error.
        scheduleMicrotask(() {
          if (!mounted) return;
          _purgeBin();
          _checkZone();
          _applyPendingStops();
          _rescheduleReminders();
          unawaited(_checkNotifications(resumed: true));
        });
      }
    }, fireImmediately: true);
    // A change of the phone's time zone, seen at resume, moves the reminders
    // to the same wall-clock times in the new zone (P9-T3, UT-REM-06).
    ref.listenManual(zoneChangeProvider, (previous, change) {
      if (change != null) _rescheduleReminders();
    });
  }

  /// Compares the phone's time zone with the stored one (F-30, P3-T10).
  /// It needs the open database, so it waits while the journal is locked;
  /// the unlock runs it.
  void _checkZone() {
    if (ref.read(appLockProvider).phase != LockPhase.unlocked) return;
    ref.read(zoneChangeProvider.notifier).check();
  }

  /// Applies the Stops pressed on timer notifications (P9-T2, Q-79). Reading
  /// the provider also starts the timer notifications. It needs the open
  /// database, so it waits while locked; the unlock runs it.
  void _applyPendingStops() {
    if (ref.read(appLockProvider).phase != LockPhase.unlocked) return;
    try {
      unawaited(ref.read(pendingStopApplierProvider).run());
    } on Object catch (error) {
      Log.e('notifications', 'E-NOT-703', error);
    }
  }

  /// Plans every reminder again (P9-T3). It needs the open database, so it
  /// waits while locked; the unlock runs it.
  void _rescheduleReminders() {
    if (ref.read(appLockProvider).phase != LockPhase.unlocked) return;
    try {
      unawaited(ref.read(reminderSchedulerProvider).rescheduleAll());
    } on Object catch (error) {
      Log.e('reminders', 'E-NOT-705', error);
    }
  }

  /// Android's own notification setting can change while the app is away
  /// (P9-T10, EC-NOT-15). It is read when the app leaves, when it comes back
  /// and after the journal opens. While Android blocks notifications the app's
  /// own switch is set Off (owner Q-93). Back with notifications allowed, the running timers are posted
  /// again (Android drops what was shown when they are turned off); if they
  /// were off before, the reminders are planned again too.
  Future<void> _checkNotifications({required bool resumed}) async {
    try {
      final allowed = await ref
          .read(notificationGatewayProvider)
          .areNotificationsAllowed();
      // The way back also passes `hidden`, so leaving only ever records
      // "off"; the resume records "allowed" again.
      if (!resumed) {
        if (!allowed) _notificationsAllowed = false;
        return;
      }
      final wasAllowed = _notificationsAllowed;
      _notificationsAllowed = allowed;
      if (!mounted) return;
      ref.invalidate(notificationsAllowedProvider);
      if (ref.read(appLockProvider).phase != LockPhase.unlocked) return;
      if (!allowed) {
        await _switchNotificationsOffIfBlocked();
        return;
      }
      ref.read(timerNotificationSyncProvider).refresh();
      if (!wasAllowed) _rescheduleReminders();
    } on Object catch (error) {
      Log.e('notifications', 'E-NOT-704', error);
    }
  }

  /// Stores the Notifications switch Off, which cancels the alarms and the
  /// timer notifications. Each reminder keeps its own on/off.
  /// Until the app has asked once, Android 13 or newer is not a block (Q-94).
  Future<void> _switchNotificationsOffIfBlocked() async {
    final settings = ref.read(databaseProvider).settingsDao;
    final blocked = await notificationsBlocked(
      ref.read(notificationGatewayProvider),
      asked: () async => await settings.get(notifAskedKey) == '1',
    );
    if (!blocked || !mounted) return;
    if (await settings.get(notifEnabledKey) == '0' || !mounted) return;
    await ref.read(setNotificationsEnabledProvider)(false);
  }

  Future<void> _purgeBin() async {
    try {
      await ref.read(binRepositoryProvider).purgeExpired();
    } on Object catch (error) {
      Log.e('bin', 'E-GEN-901', error);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        _tracker.onBackground();
        unawaited(_checkNotifications(resumed: false));
      case AppLifecycleState.resumed:
        _tracker.onForeground();
        _checkZone();
        _applyPendingStops();
        unawaited(_checkNotifications(resumed: true));
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        break;
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
