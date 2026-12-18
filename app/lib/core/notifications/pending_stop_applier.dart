import '../logging/log.dart';
import 'pending_timer_stops.dart';

/// Applies one pending stop to the open database and says whether it ended a
/// running record (`false`: the record was already stopped or deleted).
typedef ApplyPendingStop = Future<bool> Function(PendingStop stop);

/// Applies the Stops that were pressed on timer notifications (`09` P9-T2,
/// Q-79). It runs after every database open, at every resume while unlocked,
/// and when the notification's handler messages the open app.
///
/// Runs never overlap: a trigger during a run makes the run go once more. It
/// removes only the keys it read, so a stop written meanwhile stays for the
/// next run (UT-TIMER-16).
class PendingStopApplier {
  /// Creates the applier over [store]; [apply] writes one stop.
  PendingStopApplier({required this._store, required this._apply});

  final PendingStopStore _store;
  final ApplyPendingStop _apply;

  Future<void>? _running;
  bool _again = false;

  /// Applies every pending stop now, or after the run that is under way.
  Future<void> run() {
    final running = _running;
    if (running != null) {
      _again = true;
      return running;
    }
    return _running = _loop().whenComplete(() => _running = null);
  }

  Future<void> _loop() async {
    do {
      _again = false;
      await _once();
    } while (_again);
  }

  Future<void> _once() async {
    final List<PendingStopEntry> entries;
    try {
      entries = await _store.readAll();
    } on Object catch (error) {
      Log.e('notifications', 'E-NOT-703', error);
      return;
    }
    final valid = [
      for (final entry in entries)
        if (entry.stop != null) entry,
    ]..sort((a, b) => a.stop!.endUtcMs.compareTo(b.stop!.endUtcMs));
    final done = <String>[
      // An entry that cannot be read is removed too (UT-TIMER-08).
      for (final entry in entries)
        if (entry.stop == null) entry.key,
    ];
    for (final entry in valid) {
      try {
        await _apply(entry.stop!);
        done.add(entry.key);
      } on Object catch (error) {
        // Keep it: the next run tries again.
        Log.e('notifications', 'E-NOT-703', error);
      }
    }
    try {
      await _store.remove(done);
    } on Object catch (error) {
      Log.e('notifications', 'E-NOT-703', error);
    }
  }
}
