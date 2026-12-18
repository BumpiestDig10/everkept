import '../../../core/db/app_database.dart';
import '../../../core/time/event_time.dart';
import '../../activities/domain/activity.dart';
import '../domain/timer_models.dart';

/// Reads the running timers of the database (P10-T1c: split from
/// [TimerService], behaviour unchanged). [TimerService.watchRunning] and its
/// stop and restart checks use it.
class RunningTimerReader {
  /// Creates the reader on [_db].
  const RunningTimerReader(this._db);

  final AppDatabase _db;

  /// Watches the running activities and symptoms of [profileId], oldest
  /// start first. Records in the bin and of deleted profiles are left out
  /// (EC-TIMER-05). Built from drift's `watch()` so that cancelling the
  /// subscription completes at once (C-19).
  ///
  /// Drift shares one live stream per SQL text and variables, and keeps the
  /// table list of the first one registered. The text must therefore be its
  /// own: a bare `SELECT 1` is already used by the profiles repository (for
  /// `settings` and `profiles`), so a stream with that text never heard about
  /// writes to `activities` or `symptoms` and the banners only changed after
  /// an app restart (Q-49, MT-TIMER-01..03).
  Stream<List<RunningTimer>> watchRunning(String profileId) => _db
      .customSelect(
        "SELECT 'activity' AS kind, id, updated_utc_ms FROM activities "
        'WHERE is_ongoing = 1 '
        "UNION ALL SELECT 'symptom', id, updated_utc_ms FROM symptoms "
        'WHERE is_ongoing = 1 '
        "UNION ALL SELECT 'profile', id, COALESCE(deleted_utc_ms, 0) "
        'FROM profiles',
        readsFrom: {_db.activities, _db.symptoms, _db.profiles},
      )
      .watch()
      .asyncMap((_) => _running(profileId));

  Future<List<RunningTimer>> _running(String profileId) async {
    final timers = <RunningTimer>[];
    for (final row in await _db.activitiesDao.ongoing(profileId)) {
      final start = _start(
        row.startKind,
        row.startLocalDate,
        row.startMinute,
        row.startBucket,
        row.startTzId,
        row.startUtcOffsetMin,
        row.startSortUtcMs,
      );
      if (start == null) continue;
      timers.add(
        RunningTimer(
          recordType: TimerRecordType.activity,
          id: row.id,
          profileId: row.profileId,
          start: start,
          activityType: ActivityType.fromKey(row.activityType),
          customName: row.customName,
        ),
      );
    }
    for (final row in await _db.symptomsDao.ongoing(profileId)) {
      final start = _start(
        row.startKind,
        row.startLocalDate,
        row.startMinute,
        row.startBucket,
        row.startTzId,
        row.startUtcOffsetMin,
        row.startSortUtcMs,
      );
      if (start == null) continue;
      timers.add(
        RunningTimer(
          recordType: TimerRecordType.symptom,
          id: row.id,
          profileId: row.profileId,
          start: start,
          description: row.description,
          bodyArea: row.bodyArea,
        ),
      );
    }
    timers.sort(
      (a, b) => (a.start.sortUtcMs ?? 0).compareTo(b.start.sortUtcMs ?? 0),
    );
    return timers;
  }

  Future<({EventTime start})?> runningStart(
    TimerRecordType type,
    String id,
  ) async {
    switch (type) {
      case TimerRecordType.activity:
        final row = await _db.activitiesDao.byId(id);
        if (row == null || !row.isOngoing) return null;
        final start = _start(
          row.startKind,
          row.startLocalDate,
          row.startMinute,
          row.startBucket,
          row.startTzId,
          row.startUtcOffsetMin,
          row.startSortUtcMs,
        );
        return start == null ? null : (start: start);
      case TimerRecordType.symptom:
        final row = await _db.symptomsDao.byId(id);
        if (row == null || !row.isOngoing) return null;
        final start = _start(
          row.startKind,
          row.startLocalDate,
          row.startMinute,
          row.startBucket,
          row.startTzId,
          row.startUtcOffsetMin,
          row.startSortUtcMs,
        );
        return start == null ? null : (start: start);
    }
  }

  static EventTime? _start(
    String? kind,
    String? localDate,
    int? minute,
    String? bucket,
    String? tzId,
    int? utcOffsetMin,
    int? sortUtcMs,
  ) => EventTime.fromColumns(
    kind: kind,
    localDate: localDate,
    minute: minute,
    bucket: bucket,
    tzId: tzId,
    utcOffsetMin: utcOffsetMin,
    sortUtcMs: sortUtcMs,
  );
}
