import 'package:uuid/uuid.dart';

import '../../../core/db/app_database.dart';
import '../../../core/time/clock.dart';
import '../domain/label.dart';

/// How renaming a label ended.
enum LabelRenameResult {
  /// The label was renamed.
  renamed,

  /// Another label of the same kind already has that name.
  clash,

  /// The new name is empty or longer than [maxLabelLength].
  invalid,

  /// The label no longer exists.
  notFound,
}

/// Reads and writes the shared label lists (F-29, PD-13). Records keep their
/// own copy of the text, so none of these changes touches a saved record.
abstract interface class LabelsRepository {
  /// Watches the labels of [type], A–Z.
  Stream<List<Label>> watch(LabelType type);

  /// Adds [value] as a label of [type] unless the same name (ignoring case
  /// and spacing) exists. A record repository calls this inside its own
  /// transaction when it saves a typed value (PD-13); an empty or too long
  /// value is ignored.
  Future<void> ensure(LabelType type, String value);

  /// Renames the label [id]. Saved records are not changed.
  Future<LabelRenameResult> rename(String id, String newValue);

  /// Deletes the label [id] for good. Saved records are not changed.
  Future<void> delete(String id);
}

/// The drift implementation of [LabelsRepository].
class DriftLabelsRepository implements LabelsRepository {
  /// Creates the repository on [_db]; [_clock] stamps the rows.
  DriftLabelsRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  int get _nowMs => _clock.now().toUtc().millisecondsSinceEpoch;

  static LabelType? _type(String key) {
    for (final t in LabelType.values) {
      if (t.key == key) return t;
    }
    return null;
  }

  @override
  Stream<List<Label>> watch(LabelType type) =>
      _db.labelsDao.watchByType(type.key).map((rows) {
        return [
          for (final row in rows)
            Label(id: row.id, type: type, value: row.value),
        ];
      });

  @override
  Future<void> ensure(LabelType type, String value) async {
    if (value.trim().runes.length > maxLabelLength) return;
    await _db.labelsDao.upsert(
      id: const Uuid().v4(),
      type: type.key,
      value: value,
      nowMs: _nowMs,
    );
  }

  @override
  Future<LabelRenameResult> rename(String id, String newValue) async {
    final trimmed = newValue.trim();
    if (trimmed.isEmpty || trimmed.runes.length > maxLabelLength) {
      return LabelRenameResult.invalid;
    }
    final current = await _db.labelsDao.byId(id);
    if (current == null || _type(current.labelType) == null) {
      return LabelRenameResult.notFound;
    }
    final done = await _db.labelsDao.rename(id, trimmed, _nowMs);
    return done ? LabelRenameResult.renamed : LabelRenameResult.clash;
  }

  @override
  Future<void> delete(String id) => _db.labelsDao.deleteById(id);
}
