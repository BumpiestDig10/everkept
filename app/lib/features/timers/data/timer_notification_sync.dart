import 'dart:async';

import '../../../core/logging/log.dart';
import '../../../core/notifications/notification_gateway.dart';
import '../../../core/notifications/notification_payload.dart';
import '../../../core/notifications/notification_texts.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/timer_models.dart';
import '../ui/timer_texts.dart';

/// The bit that marks the id of a timer notification, so that a reminder's id
/// (which never has it, P9-T3) can't collide with one.
const int timerNotificationIdBit = 0x40000000;

/// The notification id of the timer of record [recordId]: a stable 30-bit hash
/// of the random id, with [timerNotificationIdBit] set.
int timerNotificationId(String recordId) {
  var hash = 0x811c9dc5;
  for (final unit in recordId.codeUnits) {
    hash = ((hash ^ unit) * 0x01000193) & 0x3fffffff;
  }
  return timerNotificationIdBit | hash;
}

/// Keeps one ongoing notification per running timer (F-23): it posts a timer
/// that started (also at app start, for the timers still running), updates one
/// that was restarted or whose "Show details" setting changed, and cancels one
/// that stopped. Every change goes through one queue, so the plugin never gets
/// two calls at once.
class TimerNotificationSync {
  /// Creates the sync. [timers] is every running timer, [showDetails] the
  /// setting of PD-11.
  TimerNotificationSync({
    required this._gateway,
    required this._texts,
    required this._names,
    required Stream<List<RunningTimer>> timers,
    required Stream<bool> showDetails,
    Stream<bool>? enabled,
  }) : _timersStream = timers,
       _detailsStream = showDetails,
       _enabledStream = enabled ?? const Stream<bool>.empty();

  final NotificationGateway _gateway;
  final NotificationTexts _texts;
  final AppLocalizations _names;
  final Stream<List<RunningTimer>> _timersStream;
  final Stream<bool> _detailsStream;
  final Stream<bool> _enabledStream;

  final List<StreamSubscription<Object?>> _subscriptions = [];
  final Map<int, String> _posted = {};
  List<RunningTimer> _timers = const [];
  bool _showDetails = false;
  // "Notifications" in Settings (owner Q-86): off posts nothing and cancels
  // what is shown; on posts the running timers again.
  bool _enabled = true;
  bool _haveTimers = false;
  bool _first = true;
  bool _closed = false;
  Future<void> _queue = Future<void>.value();

  /// Starts listening.
  void start() {
    _subscriptions
      ..add(
        _timersStream.listen((timers) {
          _timers = timers;
          _haveTimers = true;
          _enqueue();
        }, onError: _fail),
      )
      ..add(
        _detailsStream.listen((on) {
          _showDetails = on;
          _enqueue();
        }, onError: _fail),
      )
      ..add(
        _enabledStream.listen((on) {
          _enabled = on;
          _enqueue();
        }, onError: _fail),
      );
  }

  /// Posts every running timer again, for example after the user allowed
  /// notifications, which also drops what was shown. The ids are kept, so a
  /// timer that stops meanwhile is still cancelled.
  void refresh() {
    _posted.updateAll((id, version) => '');
    _enqueue();
  }

  /// Stops listening. The notifications stay as they are.
  Future<void> dispose() async {
    _closed = true;
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
  }

  void _fail(Object error) => Log.e('notifications', 'E-NOT-704', error);

  void _enqueue() {
    if (!_haveTimers) return;
    _queue = _queue.then((_) => _apply()).catchError(_fail);
  }

  /// Resolves when every queued change is done (tests).
  Future<void> settled() => _queue;

  Future<void> _apply() async {
    if (_closed) return;
    final wanted = <int, RunningTimer>{
      if (_enabled)
        for (final timer in _timers) timerNotificationId(timer.id): timer,
    };
    if (_first) {
      _first = false;
      // A timer notification left over from before (its timer ended while
      // the app was closed) goes.
      for (final id in await _gateway.activeIds()) {
        if (id & timerNotificationIdBit != 0 && !wanted.containsKey(id)) {
          await _gateway.cancel(id);
        }
      }
    }
    for (final id in _posted.keys.toList()) {
      if (!wanted.containsKey(id)) {
        _posted.remove(id);
        await _gateway.cancel(id);
      }
    }
    // With Android's setting off the gateway would post nothing: the timers
    // must not count as shown, so a later run posts them (EC-NOT-15).
    if (wanted.isEmpty || !await _gateway.areNotificationsAllowed()) return;
    final builder = NotificationTextBuilder(_texts, showDetails: _showDetails);
    for (final entry in wanted.entries) {
      final timer = entry.value;
      final version = '${timer.start.sortUtcMs}|$_showDetails';
      if (_posted[entry.key] == version) continue;
      final lines = builder.timer(name: timerTitle(_names, timer));
      await _gateway.showTimer(
        TimerNotification(
          id: entry.key,
          title: lines.title,
          body: lines.body,
          startUtcMs: _showDetails ? timer.start.sortUtcMs : null,
          payload: TimerPayload(
            recordType: timer.recordType.name,
            recordId: timer.id,
          ).encode(),
        ),
      );
      _posted[entry.key] = version;
    }
  }
}
