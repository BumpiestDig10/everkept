import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/diary_tables.dart';
import 'dao_helpers.dart';

part 'activities_dao.g.dart';

/// Queries for `activities`. Lists leave out rows in the bin and rows of deleted
/// profiles (`05_DATA_MODEL.md` §4).
@DriftAccessor(tables: [Activities])
class ActivitiesDao extends DatabaseAccessor<AppDatabase>
    with _$ActivitiesDaoMixin {
  /// Creates the accessor.
  ActivitiesDao(super.attachedDatabase);

  /// Inserts [row]. Call inside the repository's transaction.
  Future<void> insertRow(ActivitiesCompanion row) =>
      into(activities).insert(row);

  /// Writes the set fields of [row] to the row [id]; false if it is missing.
  Future<bool> updateRow(String id, ActivitiesCompanion row) async {
    final count = await (update(
      activities,
    )..where((t) => t.id.equals(id))).write(row);
    return count > 0;
  }

  /// The row [id], even when it is in the bin.
  Future<ActivityRow?> byId(String id) =>
      (select(activities)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Watches the row [id], even when it is in the bin.
  Stream<ActivityRow?> watchById(String id) =>
      (select(activities)..where((t) => t.id.equals(id))).watchSingleOrNull();

  SimpleSelectStatement<$ActivitiesTable, ActivityRow> _listQuery(
    String profileId,
  ) => select(activities)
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
  Stream<List<ActivityRow>> watchList(String profileId) =>
      _listQuery(profileId).watch();

  /// The profile's rows, newest first.
  Future<List<ActivityRow>> list(String profileId) =>
      _listQuery(profileId).get();

  /// Candidate rows of [profileId] for a timeline window (see [inWindow]).
  Future<List<ActivityRow>> listInWindow(
    String profileId, {
    required int fromUtcMs,
    required int toUtcMs,
    required String fromDate,
    required String toDate,
  }) =>
      (select(activities)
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
      (update(activities)..where((t) => t.id.equals(id))).write(
        ActivitiesCompanion(
          deletedUtcMs: Value(nowMs),
          updatedUtcMs: Value(nowMs),
        ),
      );

  /// Takes the row out of the bin.
  Future<void> restore(String id, int nowMs) =>
      (update(activities)..where((t) => t.id.equals(id))).write(
        ActivitiesCompanion(
          deletedUtcMs: const Value(null),
          updatedUtcMs: Value(nowMs),
        ),
      );

  /// Erases the row for good, with its attachments (no foreign key points
  /// from attachments to their owner, so this removes them, `05` §2.9).
  Future<void> hardDelete(String id) => transaction(() async {
    await attachedDatabase.attachmentsDao.deleteForOwner('activity', id);
    await (delete(activities)..where((t) => t.id.equals(id))).go();
  });

  /// The profile's running timers (`is_ongoing = 1`), oldest first.
  Future<List<ActivityRow>> ongoing(String profileId) =>
      (select(activities)
            ..where(
              (t) =>
                  t.profileId.equals(profileId) &
                  t.isOngoing.equals(true) &
                  visibleRow(attachedDatabase, t.profileId, t.deletedUtcMs),
            )
            ..orderBy([(t) => OrderingTerm.asc(t.startSortUtcMs)]))
          .get();
}
