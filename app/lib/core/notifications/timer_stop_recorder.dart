import 'dart:isolate';
import 'dart:ui' show IsolateNameServer;

import '../logging/log.dart';
import '../time/clock.dart';
import 'notification_payload.dart';
import 'pending_timer_stops.dart';

/// The name the open app registers its [ReceivePort] under, so the Stop
/// handler can tell it (`IsolateNameServer`, Q-79).
const String pendingStopPortName = 'hj_pending_timer_stop';

/// Reads the phone's current IANA zone id, or `null` when it cannot be read.
typedef ZoneIdReader = Future<String?> Function();

/// What the Stop button of a timer notification does (`09` P9-T2): it only
/// stores `{recordType, recordId, endUtcMs, tzId}` under its own key and tells
/// the open app, if there is one. It never opens the database, which may be
/// locked or closed.
Future<void> recordTimerStop({
  required PendingStopStore store,
  required TimerPayload payload,
  required Clock clock,
  required ZoneIdReader readZoneId,
  SendPort? Function()? lookupPort,
}) async {
  String? zone;
  try {
    zone = await readZoneId();
  } on Object catch (error) {
    // The zone is a nicety: the stop is still recorded without it.
    Log.e('notifications', 'E-NOT-702', error);
  }
  await store.add(
    PendingStop(
      recordType: payload.recordType,
      recordId: payload.recordId,
      endUtcMs: clock.now().toUtc().millisecondsSinceEpoch,
      tzId: zone,
    ),
  );
  // No registered port (the app is closed): the stop waits for the next open.
  final port = (lookupPort ?? _lookupPort)();
  port?.send(payload.recordId);
}

SendPort? _lookupPort() =>
    IsolateNameServer.lookupPortByName(pendingStopPortName);
