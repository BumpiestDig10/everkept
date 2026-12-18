import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/norm.dart';
import '../../../core/time/event_time.dart';
import '../domain/activity.dart';
import '../domain/activity_conflicts.dart';

/// The two rules of `02_FEATURES.md` §8 (owner Q-49), checked inside the
/// caller's transaction before an activity is written:
///
/// * one running timer per kind: [ActivityAlreadyRunning];
/// * no exact duplicates (same kind, start and end): [DuplicateActivity].
///
/// The kind is the type and, for "Other", the normalised custom name. Records
/// in Recently deleted and of other profiles never count. [excludeId] is the
/// activity being edited, which is not a duplicate of itself.
Future<void> checkActivityConflicts(
  AppDatabase db, {
  required String profileId,
  required ActivityInput input,
  String? excludeId,
}) async {
  final isOther = input.type == ActivityType.other;
  final name = isOther ? input.customName : null;
  final norm = name == null ? null : normalize(name);

  if (input.isOngoing) {
    for (final row in await db.activitiesDao.ongoing(profileId)) {
      if (row.id == excludeId) continue;
      if (row.activityType == input.type?.key && row.customNameNorm == norm) {
        throw ActivityAlreadyRunning(
          row.id,
          ActivityType.fromKey(row.activityType),
          row.customName,
        );
      }
    }
  }

  // An activity with no time at all has nothing to compare: it is told apart
  // by when it was entered, and D-40 lets any number of empty ones be saved.
  if (input.start == null && input.end == null) return;
  final time = _timeSql(input.start, input.end);
  final found = await db
      .customSelect(
        'SELECT id FROM activities WHERE profile_id = ? '
        'AND deleted_utc_ms IS NULL AND id IS NOT ? '
        'AND activity_type IS ? AND custom_name_norm IS ? ${time.sql} LIMIT 1',
        variables: [
          Variable<String>(profileId),
          Variable<String>(excludeId),
          Variable<String>(input.type?.key),
          Variable<String>(norm),
          ...time.variables,
        ],
        readsFrom: {db.activities},
      )
      .get();
  if (found.isNotEmpty) throw DuplicateActivity(input.type, name);
}

/// The SQL and variables that match rows with exactly this start and end
/// (`IS` treats NULL as equal to NULL: a time not set equals only a time not
/// set).
({String sql, List<Variable<Object>> variables}) _timeSql(
  EventTime? start,
  EventTime? end,
) {
  final variables = <Variable<Object>>[];
  final buffer = StringBuffer();
  void add(String column, Object? value) {
    buffer.write(' AND $column IS ?');
    variables.add(
      value is int ? Variable<int>(value) : Variable<String>(value as String?),
    );
  }

  for (final (prefix, time) in [('start', start), ('end', end)]) {
    add('${prefix}_kind', time?.kind.key);
    add('${prefix}_local_date', time?.localDate);
    add('${prefix}_minute', time?.minute);
    add('${prefix}_bucket', time?.bucket?.key);
    add('${prefix}_tz_id', time?.tzId);
    add('${prefix}_utc_offset_min', time?.utcOffsetMin);
    add('${prefix}_sort_utc_ms', time?.sortUtcMs);
  }
  return (sql: buffer.toString(), variables: variables);
}
