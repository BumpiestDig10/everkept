import 'backup_data.dart';
import 'backup_tables.dart';

/// What is on the phone, as far as a merge needs it.
final class PhoneJournal {
  /// Creates the value.
  const PhoneJournal({required this.visible, this.binnedIds = const {}});

  /// The rows outside "Recently deleted", read the way an export reads them
  /// (`size_bytes` is the stored bytes' real length).
  final BackupData visible;

  /// The ids held by rows in "Recently deleted", their child rows and the
  /// rows of deleted profiles, by table.
  final Map<BackupTable, Set<String>> binnedIds;

  /// Whether a row in "Recently deleted" holds [id] in [table].
  bool isBinned(BackupTable table, String id) =>
      binnedIds[table]?.contains(id) ?? false;
}

/// How a profile of the backup relates to the phone (§8.2 step 1).
enum ProfileMatchKind {
  /// The same id with the same details: merged without a question.
  matched,

  /// The same id, but the name, birth date or "Notes for doctor" differ.
  matchedWithDifferences,

  /// The id belongs to a profile in "Recently deleted" (EC-BAK-09).
  idInBin,

  /// Another id with the same content key: the same person?
  sameContent,

  /// Not on the phone.
  isNew,
}

/// One profile of the backup and what was found for it.
final class ProfileMatch {
  /// Creates the value.
  const ProfileMatch({
    required this.backupId,
    required this.kind,
    this.phoneId,
    this.nameTaken = false,
  });

  /// The id in the backup.
  final String backupId;

  /// What was found.
  final ProfileMatchKind kind;

  /// The matching profile on the phone, or `null`.
  final String? phoneId;

  /// True when adding it as a new profile needs another name, because a
  /// profile on the phone already has it.
  final bool nameTaken;
}

/// The two kinds of duplicate (§8.2 step 2).
enum DuplicateKind {
  /// The same id with different content.
  edited,

  /// Another id with the same content key.
  lookalike,
}

/// What a record of the backup is, compared with the phone.
sealed class RecordFinding {
  const RecordFinding(this.table, this.backupId);

  /// The record's table.
  final BackupTable table;

  /// Its id in the backup.
  final String backupId;
}

/// The same id with identical content: left out without a question.
final class SkippedRecord extends RecordFinding {
  /// Creates the finding.
  const SkippedRecord(super.table, super.backupId);
}

/// Not on the phone: to be added.
final class AddedRecord extends RecordFinding {
  /// Creates the finding.
  const AddedRecord(super.table, super.backupId, {this.needsNewId = false});

  /// True when a row on the phone (often one in "Recently deleted") already
  /// holds the id.
  final bool needsNewId;
}

/// A pair the user has to decide about.
final class DuplicatePair extends RecordFinding {
  /// Creates the finding.
  const DuplicatePair(
    super.table,
    super.backupId, {
    required this.phoneId,
    required this.kind,
  });

  /// The record on the phone.
  final String phoneId;

  /// Which kind of duplicate it is.
  final DuplicateKind kind;
}
