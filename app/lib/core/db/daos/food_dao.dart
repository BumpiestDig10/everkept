import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/diary_tables.dart';
import 'dao_helpers.dart';

part 'food_dao.g.dart';

/// Queries for `food_entries`. Lists leave out rows in the bin and rows of deleted
/// profiles (`05_DATA_MODEL.md` §4).
@DriftAccessor(tables: [FoodEntries])
class FoodDao extends DatabaseAccessor<AppDatabase> with _$FoodDaoMixin {
  /// Creates the accessor.
  FoodDao(super.attachedDatabase);

  /// Inserts [row]. Call inside the repository's transaction.
  Future<void> insertRow(FoodEntriesCompanion row) =>
      into(foodEntries).insert(row);

  /// Writes the set fields of [row] to the row [id]; false if it is missing.
  Future<bool> updateRow(String id, FoodEntriesCompanion row) async {
    final count = await (update(
      foodEntries,
    )..where((t) => t.id.equals(id))).write(row);
    return count > 0;
  }

  /// The row [id], even when it is in the bin.
  Future<FoodEntryRow?> byId(String id) =>
      (select(foodEntries)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Watches the row [id], even when it is in the bin.
  Stream<FoodEntryRow?> watchById(String id) =>
      (select(foodEntries)..where((t) => t.id.equals(id))).watchSingleOrNull();

  SimpleSelectStatement<$FoodEntriesTable, FoodEntryRow> _listQuery(
    String profileId,
  ) => select(foodEntries)
    ..where(
      (t) =>
          t.profileId.equals(profileId) &
          visibleRow(attachedDatabase, t.profileId, t.deletedUtcMs),
    )
    ..orderBy([
      (t) => OrderingTerm.desc(
        coalesce([t.startSortUtcMs, t.endSortUtcMs, t.createdUtcMs]),
      ),
      (t) => OrderingTerm.desc(t.createdUtcMs),
    ]);

  /// Watches the profile's rows, newest first.
  Stream<List<FoodEntryRow>> watchList(String profileId) =>
      _listQuery(profileId).watch();

  /// The profile's rows, newest first.
  Future<List<FoodEntryRow>> list(String profileId) =>
      _listQuery(profileId).get();

  /// Candidate rows of [profileId] for a timeline window (see [inWindow]).
  Future<List<FoodEntryRow>> listInWindow(
    String profileId, {
    required int fromUtcMs,
    required int toUtcMs,
    required String fromDate,
    required String toDate,
  }) =>
      (select(foodEntries)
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
                    endSort: t.endSortUtcMs,
                    endKind: t.endKind,
                    endDate: t.endLocalDate,
                  ),
            )
            ..orderBy([(t) => OrderingTerm.asc(t.createdUtcMs)]))
          .get();

  /// Moves the row to the bin.
  Future<void> softDelete(String id, int nowMs) =>
      (update(foodEntries)..where((t) => t.id.equals(id))).write(
        FoodEntriesCompanion(
          deletedUtcMs: Value(nowMs),
          updatedUtcMs: Value(nowMs),
        ),
      );

  /// Takes the row out of the bin.
  Future<void> restore(String id, int nowMs) =>
      (update(foodEntries)..where((t) => t.id.equals(id))).write(
        FoodEntriesCompanion(
          deletedUtcMs: const Value(null),
          updatedUtcMs: Value(nowMs),
        ),
      );

  /// Erases the row for good, with its attachments (no foreign key points
  /// from attachments to their owner, so this removes them, `05` §2.9).
  Future<void> hardDelete(String id) => transaction(() async {
    await attachedDatabase.attachmentsDao.deleteForOwner('food_entry', id);
    await (delete(foodEntries)..where((t) => t.id.equals(id))).go();
  });
}
