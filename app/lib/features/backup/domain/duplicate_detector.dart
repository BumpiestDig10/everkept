import 'backup_data.dart';
import 'backup_tables.dart';
import 'duplicate_keys.dart';
import 'duplicate_models.dart';
import 'record_content.dart';

/// Finds what a merge would meet (`05_DATA_MODEL.md` §8.1, §8.2). It only
/// looks: nothing is changed. First [matchProfiles]; then, once it is known
/// which phone profile each backup profile goes into, [classifyRecords].
final class DuplicateDetector {
  /// Compares [backup] with [phone].
  DuplicateDetector({required this.backup, required this.phone});

  /// The backup's rows.
  final BackupData backup;

  /// The phone's rows.
  final PhoneJournal phone;

  late final RecordContent _theirs = RecordContent(backup);
  late final RecordContent _mine = RecordContent(phone.visible);

  /// Step 1: how each profile of the backup relates to the phone.
  List<ProfileMatch> matchProfiles() {
    final own = _sorted(phone.visible.rows(BackupTable.profiles));
    final byId = {for (final row in own) row['id']! as String: row};
    return [
      for (final row in _sorted(backup.rows(BackupTable.profiles)))
        _matchProfile(row, own, byId),
    ];
  }

  ProfileMatch _matchProfile(
    BackupRow row,
    List<BackupRow> own,
    Map<String, BackupRow> byId,
  ) {
    final id = row['id']! as String;
    final same = byId[id];
    if (same != null) {
      final differs = [
        'name',
        'date_of_birth',
        'doctor_notes',
      ].any((column) => same[column] != row[column]);
      return ProfileMatch(
        backupId: id,
        phoneId: id,
        kind: differs
            ? ProfileMatchKind.matchedWithDifferences
            : ProfileMatchKind.matched,
      );
    }
    final nameTaken = own.any((p) => p['name_norm'] == row['name_norm']);
    // A profile in the bin is never matched by content (EC-BAK-10).
    if (phone.isBinned(BackupTable.profiles, id)) {
      return ProfileMatch(
        backupId: id,
        kind: ProfileMatchKind.idInBin,
        nameTaken: nameTaken,
      );
    }
    final key = profileContentKey(row);
    for (final candidate in own) {
      if (profileContentKey(candidate) == key) {
        return ProfileMatch(
          backupId: id,
          phoneId: candidate['id']! as String,
          kind: ProfileMatchKind.sameContent,
          nameTaken: nameTaken,
        );
      }
    }
    return ProfileMatch(
      backupId: id,
      kind: ProfileMatchKind.isNew,
      nameTaken: nameTaken,
    );
  }

  /// Step 2: every record of the six types, for the profiles in [targets].
  /// A target maps a backup profile id to the phone profile its records are
  /// merged into, or to `null` when it is added as a new profile. A backup
  /// profile that is not in [targets] is left out. Duplicates are only looked
  /// for inside the target profile.
  List<RecordFinding> classifyRecords(Map<String, String?> targets) => [
    for (final table in BackupTable.attachmentOwners.values)
      ..._classify(table, targets),
  ];

  List<RecordFinding> _classify(
    BackupTable table,
    Map<String, String?> targets,
  ) {
    final own = _sorted(phone.visible.rows(table));
    final ownById = {for (final row in own) row['id']! as String: row};
    final records = _sorted([
      for (final row in backup.rows(table))
        if (targets.containsKey(row['profile_id'])) row,
    ]);
    final findings = <String, RecordFinding>{};
    // The phone records that already are in a pair (§8.2 step 7).
    final paired = <String>{};
    final withoutId = <BackupRow>[];

    // By id first, so that a pair by id is never taken by a lookalike.
    for (final row in records) {
      final id = row['id']! as String;
      final target = targets[row['profile_id']];
      final same = ownById[id];
      if (same != null && same['profile_id'] == target) {
        if (identicalRecords(
          table,
          phone: _mine,
          mine: same,
          backup: _theirs,
          theirs: row,
        )) {
          findings[id] = SkippedRecord(table, id);
        } else {
          paired.add(id);
          findings[id] = DuplicatePair(
            table,
            id,
            phoneId: id,
            kind: DuplicateKind.edited,
          );
        }
      } else if (phone.isBinned(table, id)) {
        // The binned copy stays where it is (EC-BAK-10).
        findings[id] = AddedRecord(table, id, needsNewId: true);
      } else if (same != null) {
        // Held by a record of another profile.
        findings[id] = AddedRecord(table, id, needsNewId: true);
      } else {
        withoutId.add(row);
      }
    }

    // Then lookalikes, oldest first, each phone record at most once.
    final candidates = <(String, String), List<String>>{};
    for (final row in own) {
      final id = row['id']! as String;
      if (paired.contains(id)) continue;
      candidates
          .putIfAbsent((
            row['profile_id']! as String,
            _key(table, _mine, row),
          ), () => [])
          .add(id);
    }
    for (final row in withoutId) {
      final id = row['id']! as String;
      final target = targets[row['profile_id']];
      final free = target == null
          ? null
          : candidates[(target, _key(table, _theirs, row))];
      findings[id] = free == null || free.isEmpty
          ? AddedRecord(table, id)
          : DuplicatePair(
              table,
              id,
              phoneId: free.removeAt(0),
              kind: DuplicateKind.lookalike,
            );
    }
    return [for (final row in records) findings[row['id']]!];
  }

  static String _key(BackupTable table, RecordContent content, BackupRow row) =>
      recordContentKey(
        table,
        row,
        doseItems: table == BackupTable.medicineDoses
            ? content.doseItems(row['id']! as String)
            : const [],
      );

  /// Oldest first, then by id.
  static List<BackupRow> _sorted(List<BackupRow> rows) => [...rows]
    ..sort((a, b) {
      final age = (a['created_utc_ms']! as int).compareTo(
        b['created_utc_ms']! as int,
      );
      return age != 0
          ? age
          : (a['id']! as String).compareTo(b['id']! as String);
    });
}
