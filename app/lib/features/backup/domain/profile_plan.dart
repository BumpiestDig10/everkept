import '../../../core/db/norm.dart';
import '../../profiles/domain/profile_rules.dart';
import 'backup_data.dart';
import 'backup_tables.dart';
import 'duplicate_models.dart';
import 'import_plan.dart';

/// What happens to one profile of the backup.
final class PlannedProfile {
  /// Creates the plan.
  const PlannedProfile({
    required this.backupId,
    required this.targetId,
    required this.isNew,
    required this.newIds,
    this.insert,
    this.update,
  });

  /// Its id in the file.
  final String backupId;

  /// The profile its records belong to after the import.
  final String targetId;

  /// True when it is added as a new profile.
  final bool isNew;

  /// True when every record of it gets a new id ([Keep both] for a matched
  /// profile and EC-BAK-09).
  final bool newIds;

  /// The row to insert, when it is new.
  final BackupRow? insert;

  /// The new details of the phone's profile, when the backup's are kept.
  final BackupRow? update;
}

/// The profiles of a merge.
final class ProfilePlan {
  /// Creates the plan.
  const ProfilePlan({required this.profiles, required this.phoneRenames});

  /// One entry for each profile of the backup, by its id there.
  final Map<String, PlannedProfile> profiles;

  /// New names for profiles on the phone, by their id.
  final Map<String, String> phoneRenames;
}

/// Turns the decisions into what is written. New names must follow PD-01, and
/// no name may end up on two profiles. [idTaken] says whether a profile row
/// on the phone holds an id; [newId] makes a new one. Throws
/// [ImportDecisionError].
ProfilePlan planProfiles({
  required List<ProfileMatch> matches,
  required ImportDecisions decisions,
  required BackupData backup,
  required List<BackupRow> phoneProfiles,
  required bool Function(String id) idTaken,
  required String Function() newId,
}) {
  final theirs = {
    for (final row in backup.rows(BackupTable.profiles))
      row['id']! as String: row,
  };
  // The names after the import, by final profile id.
  final names = {
    for (final row in phoneProfiles)
      row['id']! as String: row['name_norm']! as String,
  };
  // The profiles whose name this import sets, with the backup id to report.
  final changed = <String, String>{};
  final renames = <String, String>{};
  final planned = <String, PlannedProfile>{};

  String checked(String raw, String backupId) {
    final result = ProfileRules.validateName(raw);
    final name = result.name;
    if (name == null) {
      throw ImportDecisionError(ImportDecisionProblem.invalidName, backupId);
    }
    return name;
  }

  for (final match in matches) {
    final id = match.backupId;
    final row = theirs[id]!;
    switch (decisions.decisionFor(match)) {
      case MergeProfile(:final useBackupDetails, :final newName):
        final target = match.phoneId!;
        BackupRow? update;
        if (useBackupDetails) {
          final name = newName == null
              ? row['name']! as String
              : checked(newName, id);
          update = {...row, 'name': name, 'name_norm': normalize(name)};
          // Only a name that changes can clash.
          if (names[target] != normalize(name)) changed[target] = id;
          names[target] = normalize(name);
        }
        planned[id] = PlannedProfile(
          backupId: id,
          targetId: target,
          isNew: false,
          newIds: false,
          update: update,
        );
      case AddProfile(:final newName, :final phoneNewName):
        final other = match.phoneId;
        if (phoneNewName != null && other != null) {
          final name = checked(phoneNewName, id);
          renames[other] = name;
          names[other] = normalize(name);
          changed[other] = id;
        }
        final newIds =
            match.kind == ProfileMatchKind.idInBin ||
            match.kind == ProfileMatchKind.matchedWithDifferences;
        final target = newIds || idTaken(id) ? newId() : id;
        final name = newName == null
            ? row['name']! as String
            : checked(newName, id);
        names[target] = normalize(name);
        changed[target] = id;
        planned[id] = PlannedProfile(
          backupId: id,
          targetId: target,
          isNew: true,
          newIds: newIds,
          insert: {
            ...row,
            'id': target,
            'name': name,
            'name_norm': normalize(name),
          },
        );
    }
  }
  for (final MapEntry(key: profile, value: backupId) in changed.entries) {
    final name = names[profile];
    if (names.entries.any((e) => e.key != profile && e.value == name)) {
      throw ImportDecisionError(ImportDecisionProblem.nameTaken, backupId);
    }
  }
  return ProfilePlan(profiles: planned, phoneRenames: renames);
}
