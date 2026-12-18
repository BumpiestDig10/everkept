import 'backup_data.dart';
import 'backup_tables.dart';
import 'duplicate_models.dart';
import 'import_plan.dart';
import 'profile_plan.dart';
import 'record_content.dart';

/// How one record of the backup is written.
enum WriteAction {
  /// A new row.
  insert,

  /// "Keep backup" on an edited pair: the phone's record is overwritten.
  overwrite,

  /// "Keep backup" on a lookalike pair: a new row takes the place of the
  /// phone's record, which is erased.
  takePlace,
}

/// One record that will be written.
final class RecordWrite {
  /// Creates the write.
  RecordWrite({
    required this.table,
    required this.row,
    required this.finalId,
    required this.profileId,
    required this.action,
    required this.copy,
    this.erasedId,
  });

  /// Its table.
  final BackupTable table;

  /// The backup's row.
  final BackupRow row;

  /// Its id after the import.
  final String finalId;

  /// The profile it belongs to after the import.
  final String profileId;

  /// How it is written.
  final WriteAction action;

  /// True for a copy: its child rows get new ids too.
  final bool copy;

  /// The phone record that is erased, for [WriteAction.takePlace].
  final String? erasedId;
}

/// The ids of the backup after the import: for records and for the child rows
/// that others point to.
final class IdMap {
  final Map<BackupTable, Map<String, String>> _ids = {};

  /// Remembers that [backupId] of [table] is now [finalId].
  void set(BackupTable table, String backupId, String finalId) =>
      (_ids[table] ??= {})[backupId] = finalId;

  /// The id [backupId] of [table] has now.
  String of(BackupTable table, String backupId) =>
      _ids[table]?[backupId] ?? backupId;
}

/// Decides for every finding what is written, and under which id.
List<RecordWrite> planRecords({
  required List<RecordFinding> findings,
  required ImportDecisions decisions,
  required ProfilePlan profiles,
  required RecordContent backup,
  required IdMap ids,
  required String Function() newId,
}) {
  final rows = {
    for (final table in BackupTable.attachmentOwners.values)
      table: {
        for (final row in backup.data.rows(table)) row['id']! as String: row,
      },
  };
  final writes = <RecordWrite>[];
  for (final finding in findings) {
    final table = finding.table;
    final id = finding.backupId;
    final row = rows[table]![id]!;
    final profile = profiles.profiles[row['profile_id']]!;
    var action = WriteAction.insert;
    var copy = profile.newIds;
    var renamed = profile.newIds;
    String? erased;
    switch (finding) {
      case SkippedRecord():
        // A new-ids profile is never compared, so nothing of it is skipped.
        continue;
      case AddedRecord(:final needsNewId):
        renamed = renamed || needsNewId;
      case DuplicatePair(:final phoneId, :final kind):
        switch (decisions.resolutionFor(finding)) {
          case PairResolution.keepPhone:
            ids.set(table, id, phoneId);
            continue;
          case PairResolution.keepBackup:
            if (kind == DuplicateKind.edited) {
              action = WriteAction.overwrite;
            } else {
              action = WriteAction.takePlace;
              erased = phoneId;
            }
          case PairResolution.keepBoth:
            if (kind == DuplicateKind.edited) copy = renamed = true;
        }
    }
    final finalId = renamed ? newId() : id;
    ids.set(table, id, finalId);
    writes.add(
      RecordWrite(
        table: table,
        row: row,
        finalId: finalId,
        profileId: profile.targetId,
        action: action,
        copy: copy,
        erasedId: erased,
      ),
    );
  }
  return writes;
}
