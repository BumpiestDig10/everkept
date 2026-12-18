import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/medicine_tables.dart';
import '../tables/visit_tables.dart';
import 'dao_helpers.dart';

part 'doctor_visits_dao.g.dart';

/// Queries for `doctor_visits`. Lists leave out rows in the bin and rows of deleted
/// profiles (`05_DATA_MODEL.md` §4).
@DriftAccessor(tables: [DoctorVisits, DoctorVisitSymptoms, Medicines])
class DoctorVisitsDao extends DatabaseAccessor<AppDatabase>
    with _$DoctorVisitsDaoMixin {
  /// Creates the accessor.
  DoctorVisitsDao(super.attachedDatabase);

  /// Inserts [row]. Call inside the repository's transaction.
  Future<void> insertRow(DoctorVisitsCompanion row) =>
      into(doctorVisits).insert(row);

  /// Writes the set fields of [row] to the row [id]; false if it is missing.
  Future<bool> updateRow(String id, DoctorVisitsCompanion row) async {
    final count = await (update(
      doctorVisits,
    )..where((t) => t.id.equals(id))).write(row);
    return count > 0;
  }

  /// The row [id], even when it is in the bin.
  Future<DoctorVisitRow?> byId(String id) =>
      (select(doctorVisits)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Watches the row [id], even when it is in the bin.
  Stream<DoctorVisitRow?> watchById(String id) =>
      (select(doctorVisits)..where((t) => t.id.equals(id))).watchSingleOrNull();

  SimpleSelectStatement<$DoctorVisitsTable, DoctorVisitRow> _listQuery(
    String profileId,
  ) => select(doctorVisits)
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
  Stream<List<DoctorVisitRow>> watchList(String profileId) =>
      _listQuery(profileId).watch();

  /// The profile's rows, newest first.
  Future<List<DoctorVisitRow>> list(String profileId) =>
      _listQuery(profileId).get();

  /// Candidate rows of [profileId] for a timeline window (see [inWindow]).
  Future<List<DoctorVisitRow>> listInWindow(
    String profileId, {
    required int fromUtcMs,
    required int toUtcMs,
    required String fromDate,
    required String toDate,
  }) =>
      (select(doctorVisits)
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
      (update(doctorVisits)..where((t) => t.id.equals(id))).write(
        DoctorVisitsCompanion(
          deletedUtcMs: Value(nowMs),
          updatedUtcMs: Value(nowMs),
        ),
      );

  /// Takes the row out of the bin.
  Future<void> restore(String id, int nowMs) =>
      (update(doctorVisits)..where((t) => t.id.equals(id))).write(
        DoctorVisitsCompanion(
          deletedUtcMs: const Value(null),
          updatedUtcMs: Value(nowMs),
        ),
      );

  /// Erases the row for good, with its attachments (no foreign key points
  /// from attachments to their owner, so this removes them, `05` §2.9).
  Future<void> hardDelete(String id) => transaction(() async {
    await attachedDatabase.attachmentsDao.deleteForOwner('doctor_visit', id);
    await (delete(doctorVisits)..where((t) => t.id.equals(id))).go();
  });

  /// Replaces the symptoms linked to [visitId] (PD-29).
  Future<void> setLinkedSymptoms(String visitId, List<String> symptomIds) =>
      transaction(() async {
        await (delete(
          doctorVisitSymptoms,
        )..where((t) => t.visitId.equals(visitId))).go();
        for (final symptomId in symptomIds.toSet()) {
          await into(doctorVisitSymptoms).insert(
            DoctorVisitSymptomsCompanion.insert(
              visitId: visitId,
              symptomId: symptomId,
            ),
          );
        }
      });

  /// The ids of the symptoms linked to [visitId].
  Future<List<String>> linkedSymptomIds(String visitId) async {
    final rows = await (select(
      doctorVisitSymptoms,
    )..where((t) => t.visitId.equals(visitId))).get();
    return rows.map((r) => r.symptomId).toList();
  }

  /// The ids of the visits that link [symptomId].
  Future<List<String>> visitIdsForSymptom(String symptomId) async {
    final rows = await (select(
      doctorVisitSymptoms,
    )..where((t) => t.symptomId.equals(symptomId))).get();
    return rows.map((r) => r.visitId).toList();
  }

  /// The medicines prescribed at [visitId] that are not in the bin.
  Future<List<MedicineRow>> medicinesOfVisit(String visitId) =>
      (select(medicines)
            ..where(
              (t) =>
                  t.prescribedVisitId.equals(visitId) &
                  visibleRow(attachedDatabase, t.profileId, t.deletedUtcMs),
            )
            ..orderBy([(t) => OrderingTerm.asc(t.createdUtcMs)]))
          .get();
}
