import '../../../core/db/norm.dart';
import '../../profiles/domain/profile_rules.dart';
import 'backup_data.dart';
import 'backup_tables.dart';
import 'duplicate_models.dart';
import 'import_plan.dart';

/// Whether the user must be asked about [match] before a merge (`02` §14
/// Import 6).
bool needsQuestion(ProfileMatch match) => switch (match.kind) {
  ProfileMatchKind.matched => false,
  ProfileMatchKind.isNew => match.nameTaken,
  _ => true,
};

/// The profile row [id] of [data].
BackupRow profileRow(BackupData data, String id) =>
    data.rows(BackupTable.profiles).firstWhere((row) => row['id'] == id);

/// The normalised names that are in use after the decisions made so far:
/// the phone's profiles, and the backup's profiles that are to be added.
/// [exceptPhoneId] and [exceptBackupId] leave out the profile being named.
Set<String> takenNames({
  required BackupData backup,
  required List<BackupRow> phoneProfiles,
  required List<ProfileMatch> matches,
  required Map<String, ProfileDecision> decisions,
  String? exceptPhoneId,
  String? exceptBackupId,
}) {
  final phone = {
    for (final row in phoneProfiles)
      row['id']! as String: row['name_norm']! as String,
  };
  final added = <String>{};
  for (final match in matches) {
    final row = profileRow(backup, match.backupId);
    final name = row['name']! as String;
    switch (decisions[match.backupId]) {
      case MergeProfile(useBackupDetails: true, :final newName):
        phone[match.phoneId!] = normalize(newName ?? name);
      case MergeProfile():
        break;
      case AddProfile(:final newName, :final phoneNewName):
        if (phoneNewName != null) {
          phone[match.phoneId!] = normalize(phoneNewName);
        }
        if (match.backupId != exceptBackupId) {
          added.add(normalize(newName ?? name));
        }
      case null:
        // A profile without a question is added under its own name.
        if (match.kind == ProfileMatchKind.isNew &&
            !match.nameTaken &&
            match.backupId != exceptBackupId) {
          added.add(normalize(name));
        }
    }
  }
  phone.remove(exceptPhoneId);
  return {...phone.values, ...added};
}

/// What is wrong with [raw] as a new profile name, or `null`: PD-01, then
/// unique among [taken].
ImportDecisionProblem? newNameProblem(String raw, Set<String> taken) {
  final name = ProfileRules.validateName(raw).name;
  if (name == null) return ImportDecisionProblem.invalidName;
  return taken.contains(normalize(name))
      ? ImportDecisionProblem.nameTaken
      : null;
}
