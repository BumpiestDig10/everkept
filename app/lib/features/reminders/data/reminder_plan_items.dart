import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/time/time_bucket.dart';
import '../domain/reminder_models.dart';
import '../domain/reminder_planner.dart';
import 'reminder_medicines.dart';

/// Pairs the reminders with what their notifications need. A medicine
/// reminder whose schedule time has no clock time, or whose medicine is
/// stopped or deleted, is left out.
Future<List<PlanItem>> planItemsFor(
  AppDatabase db,
  List<ReminderRow> rows, {
  String? overrideId,
  List<String>? overrideMedicineIds,
}) async {
  final medicine = <String, ({int? minute, String? name, String? detail})>{};
  final ids = [
    for (final row in rows)
      if (row.scheduleTimeId != null) row.scheduleTimeId!,
  ];
  if (ids.isNotEmpty) {
    final found = await db
        .customSelect(
          'SELECT st.id AS st_id, st.minute AS minute, st.bucket AS bucket, '
          'm.name AS name, '
          'm.strength AS strength, m.dose_amount AS amount '
          'FROM medicine_schedule_times st '
          'JOIN medicines m ON m.id = st.medicine_id '
          "WHERE m.deleted_utc_ms IS NULL AND m.status = 'active' "
          "AND st.time_kind IN ('approx', 'bucket') "
          'AND st.id IN (${List.filled(ids.length, '?').join(',')})',
          variables: [for (final id in ids) Variable<String>(id)],
          readsFrom: {db.medicineScheduleTimes, db.medicines},
        )
        .get();
    for (final row in found) {
      final parts = [
        for (final part in [
          row.read<String?>('strength'),
          row.read<String?>('amount'),
        ])
          if (part != null && part.isNotEmpty) part,
      ];
      medicine[row.read<String>('st_id')] = (
        // A time of day fires at its start (Q-83, D-17).
        minute:
            row.read<int?>('minute') ??
            TimeBucket.fromKey(row.read<String?>('bucket') ?? '')?.startMinute,
        name: row.read<String?>('name'),
        detail: parts.isEmpty ? null : parts.join(' · '),
      );
    }
  }
  final items = <PlanItem>[];
  for (final row in rows) {
    if (row.reminderType == ReminderType.medicine.key &&
        row.scheduleTimeId == null) {
      // A list reminder: one alarm per time for all its medicines that
      // still count; with none left nothing is planned (Q-86, EC-NOT-13).
      final names = await activeMedicineNames(
        db,
        row.id,
        medicineIds: row.id == overrideId ? overrideMedicineIds : null,
      );
      if (names.isEmpty) continue;
      items.add(
        PlanItem(
          row: row,
          minute:
              row.minute ?? TimeBucket.fromKey(row.bucket ?? '')?.startMinute,
          medicine: names.join(', '),
        ),
      );
    } else if (row.reminderType == ReminderType.medicine.key) {
      final found = medicine[row.scheduleTimeId];
      if (found == null || found.minute == null) continue;
      items.add(
        PlanItem(
          row: row,
          minute: found.minute,
          medicine: found.name,
          detail: found.detail,
        ),
      );
    } else {
      // A time of day fires at its start (owner Q-86, D-17).
      items.add(
        PlanItem(
          row: row,
          minute:
              row.minute ?? TimeBucket.fromKey(row.bucket ?? '')?.startMinute,
        ),
      );
    }
  }
  return items;
}
