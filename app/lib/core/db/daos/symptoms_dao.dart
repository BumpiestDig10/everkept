import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/symptom_tables.dart';
import 'dao_helpers.dart';

part 'symptoms_dao.g.dart';

/// Queries for `symptoms`. Lists leave out rows in the bin and rows of deleted
/// profiles (`05_DATA_MODEL.md` §4).
@DriftAccessor(tables: [Symptoms, SymptomSections, SymptomEntries])
class SymptomsDao extends DatabaseAccessor<AppDatabase>
    with _$SymptomsDaoMixin {
  /// Creates the accessor.
  SymptomsDao(super.attachedDatabase);

  /// Inserts [row]. Call inside the repository's transaction.
  Future<void> insertRow(SymptomsCompanion row) => into(symptoms).insert(row);

  /// Writes the set fields of [row] to the row [id]; false if it is missing.
  Future<bool> updateRow(String id, SymptomsCompanion row) async {
    final count = await (update(
      symptoms,
    )..where((t) => t.id.equals(id))).write(row);
    return count > 0;
  }

  /// The row [id], even when it is in the bin.
  Future<SymptomRow?> byId(String id) =>
      (select(symptoms)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Watches the row [id], even when it is in the bin.
  Stream<SymptomRow?> watchById(String id) =>
      (select(symptoms)..where((t) => t.id.equals(id))).watchSingleOrNull();

  SimpleSelectStatement<$SymptomsTable, SymptomRow> _listQuery(
    String profileId,
  ) => select(symptoms)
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
  Stream<List<SymptomRow>> watchList(String profileId) =>
      _listQuery(profileId).watch();

  /// The profile's rows, newest first.
  Future<List<SymptomRow>> list(String profileId) =>
      _listQuery(profileId).get();

  /// Candidate rows of [profileId] for a timeline window (see [inWindow]).
  ///
  /// Also returns symptoms that have an entry (remedy, relief or custom
  /// section) with a start instant in the window or a start date in the date
  /// range: each timed entry is its own timeline line, even when the symptom
  /// itself started earlier or has no time (`05` §6a).
  Future<List<SymptomRow>> listInWindow(
    String profileId, {
    required int fromUtcMs,
    required int toUtcMs,
    required String fromDate,
    required String toDate,
  }) {
    final entrySymptoms = selectOnly(symptomEntries)
      ..addColumns([symptomEntries.symptomId])
      ..where(
        symptomEntries.startSortUtcMs.isBetweenValues(fromUtcMs, toUtcMs) |
            symptomEntries.startLocalDate.isBetweenValues(fromDate, toDate),
      );
    return (select(symptoms)
          ..where(
            (t) =>
                t.profileId.equals(profileId) &
                visibleRow(attachedDatabase, t.profileId, t.deletedUtcMs) &
                (inWindow(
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
                    ) |
                    t.id.isInQuery(entrySymptoms)),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.createdUtcMs)]))
        .get();
  }

  /// Moves the row to the bin.
  Future<void> softDelete(String id, int nowMs) =>
      (update(symptoms)..where((t) => t.id.equals(id))).write(
        SymptomsCompanion(
          deletedUtcMs: Value(nowMs),
          updatedUtcMs: Value(nowMs),
        ),
      );

  /// Takes the row out of the bin.
  Future<void> restore(String id, int nowMs) =>
      (update(symptoms)..where((t) => t.id.equals(id))).write(
        SymptomsCompanion(
          deletedUtcMs: const Value(null),
          updatedUtcMs: Value(nowMs),
        ),
      );

  /// Erases the row for good, with its attachments (no foreign key points
  /// from attachments to their owner, so this removes them, `05` §2.9).
  Future<void> hardDelete(String id) => transaction(() async {
    await attachedDatabase.attachmentsDao.deleteForOwner('symptom', id);
    await (delete(symptoms)..where((t) => t.id.equals(id))).go();
  });

  /// The profile's running timers (`is_ongoing = 1`), oldest first.
  Future<List<SymptomRow>> ongoing(String profileId) =>
      (select(symptoms)
            ..where(
              (t) =>
                  t.profileId.equals(profileId) &
                  t.isOngoing.equals(true) &
                  visibleRow(attachedDatabase, t.profileId, t.deletedUtcMs),
            )
            ..orderBy([(t) => OrderingTerm.asc(t.startSortUtcMs)]))
          .get();

  /// The custom sections of [symptomId], in order.
  Future<List<SymptomSectionRow>> sectionsOf(String symptomId) =>
      (select(symptomSections)
            ..where((t) => t.symptomId.equals(symptomId))
            ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
          .get();

  /// The remedy, relief and custom entries of [symptomId], in order.
  Future<List<SymptomEntryRow>> entriesOf(String symptomId) =>
      (select(symptomEntries)
            ..where((t) => t.symptomId.equals(symptomId))
            ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
          .get();

  /// Replaces the sections and entries of [symptomId].
  Future<void> replaceChildren(
    String symptomId, {
    required List<SymptomSectionsCompanion> sections,
    required List<SymptomEntriesCompanion> entries,
  }) => transaction(() async {
    await (delete(
      symptomEntries,
    )..where((t) => t.symptomId.equals(symptomId))).go();
    await (delete(
      symptomSections,
    )..where((t) => t.symptomId.equals(symptomId))).go();
    for (final section in sections) {
      await into(symptomSections).insert(section);
    }
    for (final entry in entries) {
      await into(symptomEntries).insert(entry);
    }
  });
}
