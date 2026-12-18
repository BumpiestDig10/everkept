import 'dart:async';
import 'dart:isolate';
import 'dart:ui' show IsolateNameServer, Locale;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/logging/log.dart';
import '../../core/notifications/notification_providers.dart';
import '../../core/notifications/pending_stop_applier.dart';
import '../../core/notifications/pending_timer_stops.dart';
import '../../core/notifications/timer_stop_recorder.dart';
import '../../core/security/app_lock_controller.dart' show databaseProvider;
import '../../core/time/time_providers.dart';
import '../../core/time/zone_ref.dart';
import '../../l10n/app_localizations.dart';
import 'data/running_timers_source.dart';
import 'data/timer_notification_sync.dart';
import 'data/timer_service.dart';
import 'domain/timer_models.dart';
import 'providers.dart';

/// Where the Stops pressed on notifications wait (`shared_preferences`, one
/// key per stop). Tests override it.
final pendingStopStoreProvider = Provider<PendingStopStore>(
  (ref) => PrefsPendingStopStore(),
);

/// Keeps the ongoing notifications in step with the running timers (F-23).
/// It needs the open database; it is dropped when the journal locks and built
/// again at the next unlock (the applier below reads it).
final timerNotificationSyncProvider = Provider<TimerNotificationSync>((ref) {
  final db = ref.watch(databaseProvider);
  final sync = TimerNotificationSync(
    gateway: ref.watch(notificationGatewayProvider),
    texts: ref.watch(notificationTextsProvider),
    names: lookupAppLocalizations(const Locale('en')),
    timers: watchAllRunningTimers(db),
    showDetails: db.settingsDao
        .watch(notifShowDetailsKey)
        .map((value) => value == '1'),
    enabled: db.settingsDao.watch(notifEnabledKey).map((value) => value != '0'),
  )..start();
  ref.onDispose(sync.dispose);
  return sync;
});

/// Ends the record of [stop] at the moment and in the zone it was pressed
/// (`live`; the display zone from [displayZone] when the zone is unknown).
/// Returns false, changing nothing, when the record is not running any more
/// (UT-TIMER-07).
Future<bool> applyPendingStop(
  TimerService service,
  PendingStop stop,
  Future<ZoneRef> Function() displayZone,
) async {
  final stored = stop.tzId == null ? null : ZoneRef.tryIana(stop.tzId!);
  final ZoneRef zone = stored ?? await displayZone();
  final ended = await service.stop(
    stop.recordType == 'symptom'
        ? TimerRecordType.symptom
        : TimerRecordType.activity,
    stop.recordId,
    at: (utcMs: stop.endUtcMs, zone: zone),
  );
  return ended != null;
}

/// Applies the Stops pressed on timer notifications (P9-T2, Q-79). Reading it
/// also starts the notification sync and registers the port the Stop handler
/// messages; it needs the open database, so it only exists while unlocked.
final pendingStopApplierProvider = Provider<PendingStopApplier>((ref) {
  final service = ref.watch(timerServiceProvider);
  ref.watch(timerNotificationSyncProvider);
  final applier = PendingStopApplier(
    store: ref.watch(pendingStopStoreProvider),
    apply: (stop) => applyPendingStop(
      service,
      stop,
      () => ref.read(displayZoneProvider.future),
    ),
  );
  final port = ReceivePort();
  IsolateNameServer.removePortNameMapping(pendingStopPortName);
  IsolateNameServer.registerPortWithName(port.sendPort, pendingStopPortName);
  final subscription = port.listen((_) {
    unawaited(
      applier.run().catchError(
        (Object e) => Log.e('notifications', 'E-NOT-703', e),
      ),
    );
  });
  ref.onDispose(() {
    unawaited(subscription.cancel());
    IsolateNameServer.removePortNameMapping(pendingStopPortName);
    port.close();
  });
  return applier;
});
