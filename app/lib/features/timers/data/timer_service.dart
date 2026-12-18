import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/norm.dart';
import '../../../core/time/clock.dart';
import '../../../core/time/event_time.dart';
import '../../../core/time/zone_ref.dart';
import '../../activities/domain/activity.dart';
import '../../labels/domain/label.dart';
import '../../activities/domain/activity_conflicts.dart';
import '../domain/timer_models.dart';
import '../domain/timer_rules.dart';
import 'running_timer_reader.dart';

/// Starts and stops running timers (D-18, `02_FEATURES.md` §8, §9) and
/// watches the running ones. It writes the `activities` and `symptoms` rows
/// directly; the symptom path is ready for 5E.
class TimerService {
  /// Creates the service on [_db]. [_zone] gives the display zone that new
  /// times are recorded in; [_clock] is the only source of "now" (C-06).
  TimerService(this._db, this._clock, this._zone);

  final AppDatabase _db;
  late final RunningTimerReader _reader = RunningTimerReader(_db);
  final Clock _clock;
  final Future<ZoneRef> Function() _zone;

  int get _nowMs => _clock.now().toUtc().millisecondsSinceEpoch;

  /// Creates a record of [type] with `is_ongoing = 1` and a `live` start at
  /// the current minute, and returns its id. Call inside a transaction to
  /// save it together with other writes.
  Future<String> start(TimerRecordType type, TimerInput input) async {
    final zone = await _zone();
    final now = _nowMs;
    final start = EventTime.liveAt(utcMs: now, zone: zone);
    final id = const Uuid().v4();
    return _db.transaction(() async {
      switch (type) {
        case TimerRecordType.activity:
          final isOther = input.activityType == ActivityType.other;
          final name = isOther ? input.customName : null;
          await _refuseSecondRunning(
            input.profileId,
            input.activityType,
            name == null ? null : normalize(name),
          );
          await _db.activitiesDao.insertRow(
            ActivitiesCompanion(
              id: Value(id),
              profileId: Value(input.profileId),
              createdUtcMs: Value(now),
              updatedUtcMs: Value(now),
              activityType: Value(input.activityType?.key),
              customName: Value(name),
              customNameNorm: Value(name == null ? null : normalize(name)),
              isOngoing: const Value(true),
              startKind: Value(start.kind.key),
              startLocalDate: Value(start.localDate),
              startMinute: Value(start.minute),
              startBucket: const Value(null),
              startTzId: Value(start.tzId),
              startUtcOffsetMin: Value(start.utcOffsetMin),
              startSortUtcMs: Value(start.sortUtcMs),
            ),
          );
          if (name != null && name.runes.length <= maxLabelLength) {
            await _db.labelsDao.upsert(
              id: const Uuid().v4(),
              type: LabelType.activity.key,
              value: name,
              nowMs: now,
            );
          }
        case TimerRecordType.symptom:
          await _db.symptomsDao.insertRow(
            SymptomsCompanion(
              id: Value(id),
              profileId: Value(input.profileId),
              createdUtcMs: Value(now),
              updatedUtcMs: Value(now),
              description: Value(input.description),
              bodyArea: Value(input.bodyArea),
              isOngoing: const Value(true),
              startKind: Value(start.kind.key),
              startLocalDate: Value(start.localDate),
              startMinute: Value(start.minute),
              startBucket: const Value(null),
              startTzId: Value(start.tzId),
              startUtcOffsetMin: Value(start.utcOffsetMin),
              startSortUtcMs: Value(start.sortUtcMs),
            ),
          );
      }
      return id;
    });
  }

  /// Stops the running record [id]: its end becomes [end], or the current
  /// minute (live) when [end] is `null`, and `is_ongoing` is cleared. Returns
  /// the end that was saved, or `null`
  /// (changing nothing) when the record is missing or not running
  /// (a second Stop is a no-op). With [at], the live end is that moment in
  /// that zone instead of now: a Stop pressed in a notification while the app
  /// could not open the database (`09` P9-T2).
  Future<EventTime?> stop(
    TimerRecordType type,
    String id, {
    EventTime? end,
    ({int utcMs, ZoneRef zone})? at,
  }) async {
    final zone = at?.zone ?? await _zone();
    final now = _nowMs;
    return _db.transaction(() async {
      final running = await _reader.runningStart(type, id);
      if (running == null) return null;
      var stop =
          end ??
          TimerRules.liveEnd(
            start: running.start,
            nowMs: at?.utcMs ?? now,
            zone: zone,
          );
      if (type == TimerRecordType.activity) {
        stop = await _avoidDuplicateEnd(id, stop, zone);
      }
      switch (type) {
        case TimerRecordType.activity:
          await _db.activitiesDao.updateRow(
            id,
            ActivitiesCompanion(
              updatedUtcMs: Value(now),
              isOngoing: const Value(false),
              endKind: Value(stop.kind.key),
              endLocalDate: Value(stop.localDate),
              endMinute: Value(stop.minute),
              endBucket: Value(stop.bucket?.key),
              endTzId: Value(stop.tzId),
              endUtcOffsetMin: Value(stop.utcOffsetMin),
              endSortUtcMs: Value(stop.sortUtcMs),
            ),
          );
        case TimerRecordType.symptom:
          await _db.symptomsDao.updateRow(
            id,
            SymptomsCompanion(
              updatedUtcMs: Value(now),
              isOngoing: const Value(false),
              endKind: Value(stop.kind.key),
              endLocalDate: Value(stop.localDate),
              endMinute: Value(stop.minute),
              endBucket: Value(stop.bucket?.key),
              endTzId: Value(stop.tzId),
              endUtcOffsetMin: Value(stop.utcOffsetMin),
              endSortUtcMs: Value(stop.sortUtcMs),
            ),
          );
      }
      return stop;
    });
  }

  /// One running timer per kind (owner, Q-49): throws
  /// [ActivityAlreadyRunning] when an activity of the same type (and, for
  /// "Other", the same normalised custom name) already runs in [profileId].
  Future<void> _refuseSecondRunning(
    String profileId,
    ActivityType? type,
    String? norm,
  ) async {
    for (final row in await _db.activitiesDao.ongoing(profileId)) {
      if (row.activityType == type?.key && row.customNameNorm == norm) {
        throw ActivityAlreadyRunning(
          row.id,
          ActivityType.fromKey(row.activityType),
          row.customName,
        );
      }
    }
  }

  /// A Stop that would make another saved activity's kind, start and end all
  /// the same ends one minute later instead (owner, Q-49, as for a short Stop,
  /// Q-48). Only clock ends can move; others are returned unchanged.
  Future<EventTime> _avoidDuplicateEnd(
    String id,
    EventTime stop,
    ZoneRef zone,
  ) async {
    var end = stop;
    for (var i = 0; i < 5; i++) {
      final sort = end.sortUtcMs;
      if (!end.isClock || sort == null) return end;
      final found = await _db
          .customSelect(
            'SELECT 1 FROM activities o, activities a WHERE a.id = ? '
            'AND o.id <> a.id AND o.profile_id = a.profile_id '
            'AND o.deleted_utc_ms IS NULL '
            'AND o.activity_type IS a.activity_type '
            'AND o.custom_name_norm IS a.custom_name_norm '
            'AND o.start_kind IS a.start_kind '
            'AND o.start_local_date IS a.start_local_date '
            'AND o.start_minute IS a.start_minute '
            'AND o.start_bucket IS a.start_bucket '
            'AND o.start_tz_id IS a.start_tz_id '
            'AND o.start_utc_offset_min IS a.start_utc_offset_min '
            'AND o.start_sort_utc_ms IS a.start_sort_utc_ms '
            'AND o.end_kind IS ? AND o.end_local_date IS ? '
            'AND o.end_minute IS ? AND o.end_bucket IS ? '
            'AND o.end_tz_id IS ? AND o.end_utc_offset_min IS ? '
            'AND o.end_sort_utc_ms IS ? LIMIT 1',
            variables: [
              Variable<String>(id),
              Variable<String>(end.kind.key),
              Variable<String>(end.localDate),
              Variable<int>(end.minute),
              Variable<String>(end.bucket?.key),
              Variable<String>(end.tzId),
              Variable<int>(end.utcOffsetMin),
              Variable<int>(end.sortUtcMs),
            ],
            readsFrom: {_db.activities},
          )
          .get();
      if (found.isEmpty) return end;
      end = EventTime.liveAt(
        utcMs: sort + Duration.millisecondsPerMinute,
        zone: zone,
      );
    }
    return end;
  }

  /// "Start over from now" (Q-49): the running record [id] keeps running, its
  /// old start is dropped and its start becomes the current minute (live).
  /// Returns the new start, or `null` (changing nothing) when the record is
  /// missing or not running.
  Future<EventTime?> restart(TimerRecordType type, String id) async {
    final zone = await _zone();
    final now = _nowMs;
    final start = EventTime.liveAt(utcMs: now, zone: zone);
    return _db.transaction(() async {
      if (await _reader.runningStart(type, id) == null) return null;
      switch (type) {
        case TimerRecordType.activity:
          await _db.activitiesDao.updateRow(
            id,
            ActivitiesCompanion(
              updatedUtcMs: Value(now),
              startKind: Value(start.kind.key),
              startLocalDate: Value(start.localDate),
              startMinute: Value(start.minute),
              startBucket: const Value(null),
              startTzId: Value(start.tzId),
              startUtcOffsetMin: Value(start.utcOffsetMin),
              startSortUtcMs: Value(start.sortUtcMs),
            ),
          );
        case TimerRecordType.symptom:
          await _db.symptomsDao.updateRow(
            id,
            SymptomsCompanion(
              updatedUtcMs: Value(now),
              startKind: Value(start.kind.key),
              startLocalDate: Value(start.localDate),
              startMinute: Value(start.minute),
              startBucket: const Value(null),
              startTzId: Value(start.tzId),
              startUtcOffsetMin: Value(start.utcOffsetMin),
              startSortUtcMs: Value(start.sortUtcMs),
            ),
          );
      }
      return start;
    });
  }

  /// "Stop it and start new" (Q-47, Q-48) for the running record
  /// [stoppedId]: runs [saveStopped], which saves it as stopped (with the
  /// form's edits), and then starts a new running record from [next], all in
  /// one transaction. A failure in either saves neither. When the old timer
  /// is under one minute old (Stop would end it one minute after its start),
  /// it is instead erased for good with its attachments, like a purge from
  /// Recently deleted, and [saveStopped] is not called. Returns the new
  /// record's id.
  Future<String> stopAndStartNew(
    TimerRecordType type,
    TimerInput next, {
    required String stoppedId,
    required Future<void> Function() saveStopped,
  }) => _db.transaction(() async {
    final running = await _reader.runningStart(type, stoppedId);
    if (running != null && TimerRules.isUnderOneMinute(running.start, _nowMs)) {
      switch (type) {
        case TimerRecordType.activity:
          await _db.activitiesDao.hardDelete(stoppedId);
        case TimerRecordType.symptom:
          await _db.symptomsDao.hardDelete(stoppedId);
      }
    } else {
      await saveStopped();
    }
    return start(type, next);
  });

  /// Watches the running activities and symptoms of [profileId], oldest
  /// start first (`RunningTimerReader.watchRunning`, C-19, C-20).
  Stream<List<RunningTimer>> watchRunning(String profileId) =>
      _reader.watchRunning(profileId);
}
