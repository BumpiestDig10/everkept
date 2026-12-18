import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';

/// A saved medicine the reminder form offers (owner Q-86, `02` §15).
final class PickableMedicine {
  /// Creates the value.
  const PickableMedicine({
    required this.id,
    required this.name,
    required this.strength,
    required this.stopped,
  });

  /// The medicine's id.
  final String id;

  /// Its name.
  final String name;

  /// Its strength, or `null`.
  final String? strength;

  /// True when the course is stopped (marked "Stopped" in the list).
  final bool stopped;
}

/// The medicines of [profileId] a list reminder can be made for: not in the
/// bin, oldest first; stopped ones are included, marked.
Future<List<PickableMedicine>> pickableMedicines(
  AppDatabase db,
  String profileId,
) async {
  final rows = await db
      .customSelect(
        'SELECT id, name, strength, status FROM medicines '
        'WHERE profile_id = ? AND deleted_utc_ms IS NULL '
        'ORDER BY name_norm, created_utc_ms, id',
        variables: [Variable<String>(profileId)],
        readsFrom: {db.medicines},
      )
      .get();
  return [
    for (final row in rows)
      PickableMedicine(
        id: row.read<String>('id'),
        name: row.read<String?>('name') ?? '',
        strength: row.read<String?>('strength'),
        stopped: row.read<String?>('status') == 'stopped',
      ),
  ];
}

/// The medicines a list reminder is linked to, in order.
Future<List<String>> reminderMedicineIds(
  AppDatabase db,
  String reminderId,
) async {
  final rows = await db
      .customSelect(
        'SELECT medicine_id FROM reminder_medicines WHERE reminder_id = ? '
        'ORDER BY sort_order, medicine_id',
        variables: [Variable<String>(reminderId)],
        readsFrom: {db.reminderMedicines},
      )
      .get();
  return [for (final row in rows) row.read<String>('medicine_id')];
}

/// Replaces the links of [reminderId] by [medicineIds] (in that order).
Future<void> writeReminderMedicines(
  AppDatabase db,
  String reminderId,
  List<String> medicineIds,
) async {
  await db.customStatement(
    'DELETE FROM reminder_medicines WHERE reminder_id = ?',
    [reminderId],
  );
  for (var i = 0; i < medicineIds.length; i++) {
    await db.customStatement(
      'INSERT OR IGNORE INTO reminder_medicines '
      '(reminder_id, medicine_id, sort_order) VALUES (?, ?, ?)',
      [reminderId, medicineIds[i], i],
    );
  }
  db.notifyUpdates({
    TableUpdate.onTable(db.reminderMedicines, kind: UpdateKind.insert),
    TableUpdate.onTable(db.reminderMedicines, kind: UpdateKind.delete),
  });
}

/// The names of the medicines of a list reminder that still count: active and
/// not in the bin, in order (EC-NOT-13). [medicineIds] replaces the stored
/// links (a reminder about to be saved).
Future<List<String>> activeMedicineNames(
  AppDatabase db,
  String reminderId, {
  List<String>? medicineIds,
}) async {
  final ids = medicineIds ?? await reminderMedicineIds(db, reminderId);
  if (ids.isEmpty) return const [];
  final rows = await db
      .customSelect(
        'SELECT id, name FROM medicines WHERE deleted_utc_ms IS NULL '
        "AND status = 'active' "
        'AND id IN (${List.filled(ids.length, '?').join(',')})',
        variables: [for (final id in ids) Variable<String>(id)],
        readsFrom: {db.medicines},
      )
      .get();
  final names = {
    for (final row in rows) row.read<String>('id'): row.read<String?>('name'),
  };
  return [
    for (final id in ids)
      if (names[id] != null && names[id]!.isNotEmpty) names[id]!,
  ];
}

/// The ids of the medicines of a list reminder that still count (active, not
/// in the bin), in order: what "Log a dose" is opened with.
Future<List<String>> activeMedicineIds(
  AppDatabase db,
  String reminderId,
) async {
  final ids = await reminderMedicineIds(db, reminderId);
  if (ids.isEmpty) return const [];
  final rows = await db
      .customSelect(
        'SELECT id FROM medicines WHERE deleted_utc_ms IS NULL '
        "AND status = 'active' "
        'AND id IN (${List.filled(ids.length, '?').join(',')})',
        variables: [for (final id in ids) Variable<String>(id)],
        readsFrom: {db.medicines},
      )
      .get();
  final alive = {for (final row in rows) row.read<String>('id')};
  return [
    for (final id in ids)
      if (alive.contains(id)) id,
  ];
}
