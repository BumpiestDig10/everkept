/// The fewest characters of a backup password (PD-24).
const int backupPasswordMinLength = 8;

/// What is wrong with a new backup password.
enum BackupPasswordProblem {
  /// Fewer than [backupPasswordMinLength] characters.
  tooShort,

  /// The two entries differ.
  mismatch,
}

/// Checks a new password and its second entry. Characters are code points;
/// nothing is trimmed and there is no maximum (owner, Q-66).
BackupPasswordProblem? checkBackupPassword(String password, String confirm) {
  if (password.runes.length < backupPasswordMinLength) {
    return BackupPasswordProblem.tooShort;
  }
  return password == confirm ? null : BackupPasswordProblem.mismatch;
}

/// What a backup made now would hold.
final class BackupOverview {
  /// Creates the overview.
  const BackupOverview({
    required this.profiles,
    required this.records,
    required this.attachments,
    required this.jsonBytes,
    required this.attachmentBytes,
  });

  /// The number of profiles.
  final int profiles;

  /// The number of records of the six types.
  final int records;

  /// The number of attachments.
  final int attachments;

  /// The length of `data.json`.
  final int jsonBytes;

  /// The bytes of every attachment that has data.
  final int attachmentBytes;

  /// The estimated size of the backup (`02_FEATURES.md` §14, Q-66).
  int estimate({required bool includeAttachments}) =>
      jsonBytes + (includeAttachments ? attachmentBytes : 0);
}

/// Whether [free] bytes are enough for [needed] bytes with [percent] percent
/// in total (110 for the export, 120 for the import). An unknown amount
/// (`null`) is let through (`06_SECURITY.md` §4.4).
bool hasRoomFor(int? free, int needed, {required int percent}) =>
    free == null || free * 100 >= needed * percent;

/// The file name of a backup made at the local time [local]
/// (`02_FEATURES.md` §14).
String backupFileName(DateTime local) {
  String two(int n) => n.toString().padLeft(2, '0');
  return 'Everkept_backup_${local.year}-${two(local.month)}-'
      '${two(local.day)}_${two(local.hour)}${two(local.minute)}.everkept';
}
