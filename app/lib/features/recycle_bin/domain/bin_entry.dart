/// What kind of thing is in the bin.
enum BinKind {
  /// A whole profile.
  profile,

  /// A doctor visit.
  doctorVisit,

  /// A medicine course.
  medicine,

  /// A medicine dose.
  medicineDose,

  /// A food or drink entry.
  foodEntry,

  /// An activity.
  activity,

  /// A symptom.
  symptom,
}

/// One thing in "Recently deleted" (D-28).
final class BinEntry {
  /// Creates an entry.
  const BinEntry({
    required this.kind,
    required this.id,
    required this.profileId,
    required this.profileName,
    required this.summary,
    required this.deletedUtcMs,
    required this.daysLeft,
    required this.profileDeleted,
  });

  /// What it is.
  final BinKind kind;

  /// Its id.
  final String id;

  /// The profile it belongs to (itself for a profile).
  final String profileId;

  /// The name of that profile.
  final String profileName;

  /// A short text about it, or null when it holds nothing to show.
  final String? summary;

  /// When it was moved to the bin (UTC ms).
  final int deletedUtcMs;

  /// Whole days before it is erased for good (7 right after deleting).
  final int daysLeft;

  /// True when its profile is in the bin too, so it cannot be restored alone.
  final bool profileDeleted;
}

/// How a restore ended.
enum BinRestoreResult {
  /// The item is back.
  restored,

  /// The item is no longer in the bin.
  notFound,

  /// The item's profile is in the bin: restore the profile first.
  profileDeleted,

  /// A profile's name is used now: ask for a new name.
  nameClash,
}
