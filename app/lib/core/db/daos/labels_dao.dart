import 'package:drift/drift.dart';

import '../app_database.dart';
import '../norm.dart';
import '../tables/core_tables.dart';

part 'labels_dao.g.dart';

/// Queries for `labels`: the shared suggestion lists (PD-13).
@DriftAccessor(tables: [Labels])
class LabelsDao extends DatabaseAccessor<AppDatabase> with _$LabelsDaoMixin {
  /// Creates the accessor.
  LabelsDao(super.attachedDatabase);

  SimpleSelectStatement<$LabelsTable, LabelRow> _byType(String type) =>
      select(labels)
        ..where((t) => t.labelType.equals(type))
        ..orderBy([(t) => OrderingTerm.asc(t.valueNorm)]);

  /// The labels of [type], A–Z.
  Future<List<LabelRow>> listByType(String type) => _byType(type).get();

  /// Watches the labels of [type], A–Z.
  Stream<List<LabelRow>> watchByType(String type) => _byType(type).watch();

  /// The label [id].
  Future<LabelRow?> byId(String id) =>
      (select(labels)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Adds [value] as a label of [type] unless the same normalised value
  /// exists (then the existing label, with its first spelling, is returned).
  /// Returns `null` for a value that is empty after trimming. Call inside the
  /// record's transaction.
  Future<LabelRow?> upsert({
    required String id,
    required String type,
    required String value,
    required int nowMs,
  }) async {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    final norm = normalize(trimmed);
    final existing =
        await (select(labels)..where(
              (t) => t.labelType.equals(type) & t.valueNorm.equals(norm),
            ))
            .getSingleOrNull();
    if (existing != null) return existing;
    await into(labels).insert(
      LabelsCompanion.insert(
        id: id,
        labelType: type,
        value: trimmed,
        valueNorm: norm,
        createdUtcMs: nowMs,
        updatedUtcMs: nowMs,
      ),
    );
    return byId(id);
  }

  /// Renames a label. Returns false when [id] is missing, [newValue] is empty
  /// or another label of the same type already has that normalised value.
  /// Records keep their own text (PD-13).
  Future<bool> rename(String id, String newValue, int nowMs) async {
    final trimmed = newValue.trim();
    final current = await byId(id);
    if (current == null || trimmed.isEmpty) return false;
    final norm = normalize(trimmed);
    final clash =
        await (select(labels)..where(
              (t) =>
                  t.labelType.equals(current.labelType) &
                  t.valueNorm.equals(norm) &
                  t.id.equals(id).not(),
            ))
            .getSingleOrNull();
    if (clash != null) return false;
    await (update(labels)..where((t) => t.id.equals(id))).write(
      LabelsCompanion(
        value: Value(trimmed),
        valueNorm: Value(norm),
        updatedUtcMs: Value(nowMs),
      ),
    );
    return true;
  }

  /// Deletes a label for good (it is only a suggestion list).
  Future<void> deleteById(String id) =>
      (delete(labels)..where((t) => t.id.equals(id))).go();
}
