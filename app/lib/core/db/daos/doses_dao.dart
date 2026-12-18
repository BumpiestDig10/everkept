import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/medicine_tables.dart';
import 'dao_helpers.dart';

part 'doses_dao.g.dart';

/// Queries for `medicine_doses`. Lists leave out rows in the bin and rows of deleted
/// profiles (`05_DATA_MODEL.md` §4).
@DriftAccessor(
  tables: [MedicineDoses, MedicineDoseItems, MedicineDoseItemReplaced],
)
class DosesDao extends DatabaseAccessor<AppDatabase> with _$DosesDaoMixin {
  /// Creates the accessor.
  DosesDao(super.attachedDatabase);

  /// Inserts [row]. Call inside the repository's transaction.
  Future<void> insertRow(MedicineDosesCompanion row) =>
      into(medicineDoses).insert(row);

  /// Writes the set fields of [row] to the row [id]; false if it is missing.
  Future<bool> updateRow(String id, MedicineDosesCompanion row) async {
    final count = await (update(
      medicineDoses,
    )..where((t) => t.id.equals(id))).write(row);
    return count > 0;
  }

  /// The row [id], even when it is in the bin.
  Future<MedicineDoseRow?> byId(String id) =>
      (select(medicineDoses)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Watches the row [id], even when it is in the bin.
  Stream<MedicineDoseRow?> watchById(String id) => (select(
    medicineDoses,
  )..where((t) => t.id.equals(id))).watchSingleOrNull();

  SimpleSelectStatement<$MedicineDosesTable, MedicineDoseRow> _listQuery(
    String profileId,
  ) => select(medicineDoses)
    ..where(
      (t) =>
          t.profileId.equals(profileId) &
          visibleRow(attachedDatabase, t.profileId, t.deletedUtcMs),
    )
    ..orderBy([
      (t) => OrderingTerm.desc(coalesce([t.startSortUtcMs, t.createdUtcMs])),
      (t) => OrderingTerm.desc(t.createdUtcMs),
    ]);

  /// Watches the profile's rows, newest first.
  Stream<List<MedicineDoseRow>> watchList(String profileId) =>
      _listQuery(profileId).watch();

  /// The profile's rows, newest first.
  Future<List<MedicineDoseRow>> list(String profileId) =>
      _listQuery(profileId).get();

  /// Candidate rows of [profileId] for a timeline window (see [inWindow]).
  Future<List<MedicineDoseRow>> listInWindow(
    String profileId, {
    required int fromUtcMs,
    required int toUtcMs,
    required String fromDate,
    required String toDate,
  }) =>
      (select(medicineDoses)
            ..where(
              (t) =>
                  t.profileId.equals(profileId) &
                  visibleRow(attachedDatabase, t.profileId, t.deletedUtcMs) &
                  inWindow(
                    fromUtcMs: fromUtcMs,
                    toUtcMs: toUtcMs,
                    fromDate: fromDate,
                    toDate: toDate,
                    startSort: t.startSortUtcMs,
                    startKind: t.startKind,
                    startDate: t.startLocalDate,
                    createdUtcMs: t.createdUtcMs,
                  ),
            )
            ..orderBy([(t) => OrderingTerm.asc(t.createdUtcMs)]))
          .get();

  /// Moves the row to the bin.
  Future<void> softDelete(String id, int nowMs) =>
      (update(medicineDoses)..where((t) => t.id.equals(id))).write(
        MedicineDosesCompanion(
          deletedUtcMs: Value(nowMs),
          updatedUtcMs: Value(nowMs),
        ),
      );

  /// Takes the row out of the bin.
  Future<void> restore(String id, int nowMs) =>
      (update(medicineDoses)..where((t) => t.id.equals(id))).write(
        MedicineDosesCompanion(
          deletedUtcMs: const Value(null),
          updatedUtcMs: Value(nowMs),
        ),
      );

  /// Erases the row for good, with its attachments (no foreign key points
  /// from attachments to their owner, so this removes them, `05` §2.9).
  Future<void> hardDelete(String id) => transaction(() async {
    await attachedDatabase.attachmentsDao.deleteForOwner('medicine_dose', id);
    await (delete(medicineDoses)..where((t) => t.id.equals(id))).go();
  });

  /// The medicines taken in [doseId], in order.
  Future<List<MedicineDoseItemRow>> itemsOf(String doseId) =>
      (select(medicineDoseItems)
            ..where((t) => t.doseId.equals(doseId))
            ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
          .get();

  /// The "instead of" medicines of the items [itemIds], in order.
  Future<List<MedicineDoseItemReplacedRow>> replacedOfItems(
    List<String> itemIds,
  ) =>
      (select(medicineDoseItemReplaced)
            ..where((t) => t.itemId.isIn(itemIds))
            ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
          .get();

  /// Replaces the items of [doseId] and their "instead of" rows (deleting an
  /// item deletes its rows by the foreign key).
  Future<void> replaceChildren(
    String doseId, {
    required List<MedicineDoseItemsCompanion> items,
    required List<MedicineDoseItemReplacedCompanion> replaced,
  }) => transaction(() async {
    await (delete(
      medicineDoseItems,
    )..where((t) => t.doseId.equals(doseId))).go();
    for (final item in items) {
      await into(medicineDoseItems).insert(item);
    }
    for (final row in replaced) {
      await into(medicineDoseItemReplaced).insert(row);
    }
  });

  /// The newest doses of [medicineId] that are not in the bin.
  Future<List<MedicineDoseRow>> dosesOfMedicine(
    String medicineId, {
    int limit = 20,
  }) {
    final doseIds = selectOnly(medicineDoseItems)
      ..addColumns([medicineDoseItems.doseId])
      ..where(medicineDoseItems.medicineId.equals(medicineId));
    return (select(medicineDoses)
          ..where(
            (t) =>
                t.id.isInQuery(doseIds) &
                visibleRow(attachedDatabase, t.profileId, t.deletedUtcMs),
          )
          ..orderBy([
            (t) =>
                OrderingTerm.desc(coalesce([t.startSortUtcMs, t.createdUtcMs])),
          ])
          ..limit(limit))
        .get();
  }
}
