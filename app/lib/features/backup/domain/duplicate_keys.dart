import 'dart:convert';

import '../../../core/db/norm.dart';
import 'backup_data.dart';
import 'backup_tables.dart';

/// The content key of a profile (`05_DATA_MODEL.md` §8.1).
String profileContentKey(BackupRow row) =>
    jsonEncode([_text(row, 'name_norm'), _text(row, 'date_of_birth')]);

/// The content key of a record of [table] (§8.1, D-34). Two records of one
/// profile with the same key are likely the same thing. [doseItems] are the
/// items of a medicine dose.
String recordContentKey(
  BackupTable table,
  BackupRow row, {
  List<BackupRow> doseItems = const [],
}) => jsonEncode(switch (table) {
  BackupTable.doctorVisits => [
    timeKey(row),
    _text(row, 'hospital_norm'),
    _text(row, 'doctor_norm'),
    _text(row, 'reason_type'),
  ],
  // A medicine course has no event time.
  BackupTable.medicines => [
    _text(row, 'name_norm'),
    normalize(_text(row, 'strength')),
    _text(row, 'course_start_date'),
  ],
  BackupTable.medicineDoses => [
    timeKey(row),
    ([
      for (final item in doseItems)
        normalize(_text(item, 'medicine_name_snapshot')),
    ]..sort()).join(','),
  ],
  BackupTable.foodEntries => [
    timeKey(row),
    _text(row, 'category'),
    normalize(_text(row, 'description')),
  ],
  BackupTable.activities => [
    timeKey(row),
    _text(row, 'activity_type'),
    _text(row, 'custom_name_norm'),
  ],
  BackupTable.symptoms => [timeKey(row), normalize(_text(row, 'description'))],
  _ => throw ArgumentError('${table.sqlName} has no content key'),
});

/// `T(e)` of §8.1: the start time, else the end time, else the day (UTC) the
/// record was created.
String timeKey(BackupRow row) {
  String? of(String prefix) {
    if (row['${prefix}_kind'] == null) return null;
    return [
      _text(row, '${prefix}_kind'),
      _text(row, '${prefix}_local_date'),
      '${row['${prefix}_minute'] ?? row['${prefix}_bucket'] ?? ''}',
      _text(row, '${prefix}_tz_id'),
    ].join('|');
  }

  final start = of('start');
  if (start != null) return start;
  final end = of('end');
  if (end != null) return 'end:$end';
  final created = DateTime.fromMillisecondsSinceEpoch(
    row['created_utc_ms']! as int,
    isUtc: true,
  );
  return 'created:${created.toIso8601String().substring(0, 10)}';
}

/// A text value; NULL counts as "" in every key.
String _text(BackupRow row, String column) => row[column] as String? ?? '';
