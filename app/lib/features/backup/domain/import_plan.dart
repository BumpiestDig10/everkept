import 'backup_tables.dart';
import 'duplicate_models.dart';

/// What the user decided for one profile of the backup (§8.2 step 1).
sealed class ProfileDecision {
  const ProfileDecision();
}

/// Its records are merged into the matching profile on the phone.
final class MergeProfile extends ProfileDecision {
  /// Keeps the phone's details, or with [useBackupDetails] the backup's.
  const MergeProfile({this.useBackupDetails = false, this.newName});

  /// [Keep this version] on "From backup file".
  final bool useBackupDetails;

  /// The name to save with the backup's other details, when the backup's
  /// name belongs to another profile on the phone (owner, Q-71).
  final String? newName;
}

/// It is added as a new profile: "Different person", [Keep both], [Add as new
/// profile], or a profile that is not on the phone.
final class AddProfile extends ProfileDecision {
  /// Adds it, renamed when [newName] is given.
  const AddProfile({this.newName, this.phoneNewName});

  /// Another name for the backup's profile.
  final String? newName;

  /// Another name for the phone's profile ([Keep both] with equal names).
  final String? phoneNewName;
}

/// The answer to one duplicate pair (§8.2 step 4).
enum PairResolution {
  /// The phone's record stays; the backup's is left out.
  keepPhone,

  /// The backup's record takes its place.
  keepBackup,

  /// Both are kept.
  keepBoth,
}

/// A record of the backup: its table and its id in the file.
typedef RecordKey = (BackupTable, String);

/// Everything the user decided before a merge.
final class ImportDecisions {
  /// Creates the decisions. A matched or new profile needs none.
  const ImportDecisions({this.profiles = const {}, this.records = const {}});

  /// "Keep all duplicates": keep both for every pair in [findings].
  factory ImportDecisions.keepAll(
    Iterable<RecordFinding> findings, {
    Map<String, ProfileDecision> profiles = const {},
  }) => ImportDecisions(
    profiles: profiles,
    records: {
      for (final pair in findings.whereType<DuplicatePair>())
        (pair.table, pair.backupId): PairResolution.keepBoth,
    },
  );

  /// The decision for each profile, by its id in the backup.
  final Map<String, ProfileDecision> profiles;

  /// The answer for each pair.
  final Map<RecordKey, PairResolution> records;

  /// The decision for [match]. Throws [ImportDecisionError] when one is
  /// needed and missing, or does not fit the match.
  ProfileDecision decisionFor(ProfileMatch match) {
    final given = profiles[match.backupId];
    final decision =
        given ??
        switch (match.kind) {
          ProfileMatchKind.matched => const MergeProfile(),
          ProfileMatchKind.isNew => const AddProfile(),
          _ => null,
        };
    final fits = switch (decision) {
      null => false,
      MergeProfile(:final useBackupDetails) =>
        match.phoneId != null &&
            (!useBackupDetails ||
                match.kind == ProfileMatchKind.matchedWithDifferences),
      AddProfile() => match.kind != ProfileMatchKind.matched,
    };
    if (!fits) {
      throw ImportDecisionError(
        ImportDecisionProblem.missingDecision,
        match.backupId,
      );
    }
    return decision!;
  }

  /// Where each backup profile's records are compared: the phone profile
  /// they are merged into, or `null` for a new profile.
  Map<String, String?> targets(List<ProfileMatch> matches) => {
    for (final match in matches)
      match.backupId: decisionFor(match) is MergeProfile ? match.phoneId : null,
  };

  /// The answer for [pair]. Throws [ImportDecisionError] without one.
  PairResolution resolutionFor(DuplicatePair pair) {
    final answer = records[(pair.table, pair.backupId)];
    if (answer == null) {
      throw ImportDecisionError(
        ImportDecisionProblem.missingDecision,
        pair.backupId,
      );
    }
    return answer;
  }
}

/// Why the decisions can't be applied.
enum ImportDecisionProblem {
  /// A question was not answered.
  missingDecision,

  /// A new name breaks the rules of PD-01.
  invalidName,

  /// The name would belong to two profiles.
  nameTaken,
}

/// Nothing was imported because of the decisions. It holds no names.
final class ImportDecisionError implements Exception {
  /// Creates the error for the backup profile or record [backupId].
  const ImportDecisionError(this.problem, this.backupId);

  /// What is wrong.
  final ImportDecisionProblem problem;

  /// The id in the backup.
  final String backupId;

  @override
  String toString() => 'ImportDecisionError(${problem.name})';
}

/// The numbers of an import (§8.2 step 8). Items are profiles and the six
/// record types; attachments are counted separately.
final class ImportCounts {
  /// Creates the counts.
  const ImportCounts({
    this.added = 0,
    this.replaced = 0,
    this.skipped = 0,
    this.attachments = 0,
  });

  /// Items added.
  final int added;

  /// Items replaced.
  final int replaced;

  /// Items left as they are.
  final int skipped;

  /// The attachments of the records that are added or replaced.
  final int attachments;

  @override
  bool operator ==(Object other) =>
      other is ImportCounts &&
      other.added == added &&
      other.replaced == replaced &&
      other.skipped == skipped &&
      other.attachments == attachments;

  @override
  int get hashCode => Object.hash(added, replaced, skipped, attachments);

  @override
  String toString() =>
      'ImportCounts(added: $added, replaced: $replaced, '
      'skipped: $skipped, attachments: $attachments)';
}

/// The numbers of a merge. Without pairs this is what "N items will be
/// added" shows. [attachmentsOf] counts the attachments of a backup record.
ImportCounts countImport({
  required List<ProfileMatch> matches,
  required List<RecordFinding> findings,
  required ImportDecisions decisions,
  required int Function(RecordFinding) attachmentsOf,
}) {
  var added = 0;
  var replaced = 0;
  var skipped = 0;
  var attachments = 0;
  for (final match in matches) {
    switch (decisions.decisionFor(match)) {
      case AddProfile():
        added++;
      case MergeProfile(useBackupDetails: true):
        replaced++;
      case MergeProfile():
        skipped++;
    }
  }
  for (final finding in findings) {
    final answer = finding is DuplicatePair
        ? decisions.resolutionFor(finding)
        : null;
    if (finding is SkippedRecord || answer == PairResolution.keepPhone) {
      skipped++;
      continue;
    }
    if (answer == PairResolution.keepBackup) {
      replaced++;
    } else {
      added++;
    }
    attachments += attachmentsOf(finding);
  }
  return ImportCounts(
    added: added,
    replaced: replaced,
    skipped: skipped,
    attachments: attachments,
  );
}
