import '../../../core/db/app_database.dart';
import '../../../core/time/event_time.dart';
import '../../activities/domain/activity.dart';
import '../domain/timer_models.dart';

/// Watches the running activities and symptoms of **all** profiles, oldest
/// start first: a timer notification stays up whichever profile is open.
/// Records in the bin and of deleted profiles are left out (EC-TIMER-05).
///
/// Drift shares one live stream per SQL text, so this text is its own (C-19,
/// C-20): it is used by nothing else.
Stream<List<RunningTimer>> watchAllRunningTimers(AppDatabase db) => db
    .customSelect(
      "SELECT 'activity' AS kind, a.id AS rec_id, a.profile_id AS owner_id, "
      'a.activity_type AS act_type, a.custom_name AS act_name, '
      'NULL AS sym_text, a.start_kind AS sk, a.start_local_date AS sd, '
      'a.start_minute AS sm, a.start_bucket AS sb, a.start_tz_id AS stz, '
      'a.start_utc_offset_min AS so, a.start_sort_utc_ms AS ss '
      'FROM activities a WHERE a.is_ongoing = 1 AND a.deleted_utc_ms IS NULL '
      'AND a.profile_id IN (SELECT id FROM profiles WHERE deleted_utc_ms IS NULL) '
      "UNION ALL SELECT 'symptom', s.id, s.profile_id, NULL, NULL, "
      's.description, s.start_kind, s.start_local_date, s.start_minute, '
      's.start_bucket, s.start_tz_id, s.start_utc_offset_min, '
      's.start_sort_utc_ms '
      'FROM symptoms s WHERE s.is_ongoing = 1 AND s.deleted_utc_ms IS NULL '
      'AND s.profile_id IN (SELECT id FROM profiles WHERE deleted_utc_ms IS NULL) '
      'ORDER BY ss',
      readsFrom: {db.activities, db.symptoms, db.profiles},
    )
    .watch()
    .map((rows) {
      final timers = <RunningTimer>[];
      for (final row in rows) {
        final start = EventTime.fromColumns(
          kind: row.read<String?>('sk'),
          localDate: row.read<String?>('sd'),
          minute: row.read<int?>('sm'),
          bucket: row.read<String?>('sb'),
          tzId: row.read<String?>('stz'),
          utcOffsetMin: row.read<int?>('so'),
          sortUtcMs: row.read<int?>('ss'),
        );
        if (start == null) continue;
        final isActivity = row.read<String>('kind') == 'activity';
        timers.add(
          RunningTimer(
            recordType: isActivity
                ? TimerRecordType.activity
                : TimerRecordType.symptom,
            id: row.read<String>('rec_id'),
            profileId: row.read<String>('owner_id'),
            start: start,
            activityType: isActivity
                ? ActivityType.fromKey(row.read<String?>('act_type'))
                : null,
            customName: row.read<String?>('act_name'),
            description: isActivity ? null : row.read<String?>('sym_text'),
          ),
        );
      }
      return timers;
    });
