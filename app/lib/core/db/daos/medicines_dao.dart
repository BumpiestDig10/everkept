import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/medicine_tables.dart';
import 'dao_helpers.dart';

part 'medicines_dao.g.dart';

/// Queries for `medicines`. Lists leave out rows in the bin and rows of deleted
/// profiles (`05_DATA_MODEL.md` §4).
@DriftAccessor(tables: [Medicines, MedicineScheduleTimes])
class MedicinesDao extends DatabaseAccessor<AppDatabase>
    with _$MedicinesDaoMixin {
  /// Creates the accessor.
  MedicinesDao(super.attachedDatabase);

  /// Inserts [row]. Call inside the repository's transaction.
  Future<void> insertRow(MedicinesCompanion row) => into(medicines).insert(row);

  /// Writes the set fields of [row] to the row [id]; false if it is missing.
  Future<bool> updateRow(String id, MedicinesCompanion row) async {
    final count = await (update(
      medicines,
    )..where((t) => t.id.equals(id))).write(row);
    return count > 0;
  }

  /// The row [id], even when it is in the bin.
  Future<MedicineRow?> byId(String id) =>
      (select(medicines)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Watches the row [id], even when it is in the bin.
  Stream<MedicineRow?> watchById(String id) =>
      (select(medicines)..where((t) => t.id.equals(id))).watchSingleOrNull();

  SimpleSelectStatement<$MedicinesTable, MedicineRow> _listQuery(
    String profileId,
  ) => select(medicines)
    ..where(
      (t) =>
          t.profileId.equals(profileId) &
          visibleRow(attachedDatabase, t.profileId, t.deletedUtcMs),
    )
    ..orderBy([
      (t) => OrderingTerm.desc(t.createdUtcMs),
      (t) => OrderingTerm.desc(t.createdUtcMs),
    ]);

  /// Watches the profile's rows, newest first.
  Stream<List<MedicineRow>> watchList(String profileId) =>
      _listQuery(profileId).watch();

  /// The profile's rows, newest first.
  Future<List<MedicineRow>> list(String profileId) =>
      _listQuery(profileId).get();

  /// Moves the row to the bin.
  Future<void> softDelete(String id, int nowMs) =>
      (update(medicines)..where((t) => t.id.equals(id))).write(
        MedicinesCompanion(
          deletedUtcMs: Value(nowMs),
          updatedUtcMs: Value(nowMs),
        ),
      );

  /// Takes the row out of the bin.
  Future<void> restore(String id, int nowMs) =>
      (update(medicines)..where((t) => t.id.equals(id))).write(
        MedicinesCompanion(
          deletedUtcMs: const Value(null),
          updatedUtcMs: Value(nowMs),
        ),
      );

  /// Erases the row for good, with its attachments (no foreign key points
  /// from attachments to their owner, so this removes them, `05` §2.9).
  Future<void> hardDelete(String id) => transaction(() async {
    await attachedDatabase.attachmentsDao.deleteForOwner('medicine', id);
    await (delete(medicines)..where((t) => t.id.equals(id))).go();
  });

  /// The schedule of [medicineId], in order.
  Future<List<MedicineScheduleTimeRow>> scheduleOf(String medicineId) =>
      (select(medicineScheduleTimes)
            ..where((t) => t.medicineId.equals(medicineId))
            ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
          .get();

  /// Inserts one schedule row. Call inside the repository's transaction.
  Future<void> insertScheduleRow(MedicineScheduleTimesCompanion row) =>
      into(medicineScheduleTimes).insert(row);

  /// Writes the set fields of [row] to the schedule row [id].
  Future<void> updateScheduleRow(
    String id,
    MedicineScheduleTimesCompanion row,
  ) =>
      (update(medicineScheduleTimes)..where((t) => t.id.equals(id))).write(row);

  /// Deletes the schedule row [id]; its reminder goes with it (foreign key
  /// cascade).
  Future<void> deleteScheduleRow(String id) =>
      (delete(medicineScheduleTimes)..where((t) => t.id.equals(id))).go();
}
