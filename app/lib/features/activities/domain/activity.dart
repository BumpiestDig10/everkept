import '../../../core/time/event_time.dart';

/// The activity types (PD-08), in the order they are offered. Every value is
/// optional (D-40). `other` takes a custom name.
enum ActivityType {
  /// "Wake up".
  wakeUp('wake_up'),

  /// "Sleep".
  sleep('sleep'),

  /// "Walk".
  walk('walk'),

  /// "Run".
  run('run'),

  /// "Exercise".
  exercise('exercise'),

  /// "Yoga".
  yoga('yoga'),

  /// "Sitting".
  sitting('sitting'),

  /// "Bathroom".
  bathroom('bathroom'),

  /// "Other" with a custom name.
  other('other');

  const ActivityType(this.key);

  /// The exact lowercase key stored in the database.
  final String key;

  /// The type stored under [key], or `null` when [key] is `null` or unknown.
  static ActivityType? fromKey(String? key) {
    for (final type in ActivityType.values) {
      if (type.key == key) return type;
    }
    return null;
  }
}

/// The fields of the activity form that can have a problem.
enum ActivityField {
  /// The custom name of an "Other" activity.
  customName,

  /// The start time.
  start,

  /// The end time.
  end,

  /// The notes.
  notes,

  /// The attachment list.
  attachments,
}

/// What the activity form holds (`02_FEATURES.md` §8). Every field is
/// optional, so an activity with nothing filled in is valid (D-40).
final class ActivityInput {
  /// Creates the content of an activity; every argument may be left out.
  const ActivityInput({
    this.type,
    this.customName,
    this.start,
    this.end,
    this.notes,
    this.isOngoing = false,
  });

  /// The type, or `null` when not set.
  final ActivityType? type;

  /// The custom name, up to 60 characters. Only meaningful when [type] is
  /// [ActivityType.other]; the repository stores it for that type only.
  final String? customName;

  /// The start, or `null` when not set. "Starting now" gives a `live` start.
  final EventTime? start;

  /// The end, or `null` when not set. Always `null` while [isOngoing].
  final EventTime? end;

  /// Free-text notes, up to 5000 characters.
  final String? notes;

  /// True while a "Starting now" timer runs: the record then has a `live`
  /// start and no end until Stop (D-18, `05_DATA_MODEL.md` §2.7).
  final bool isOngoing;

  /// True when nothing at all was filled in: the record's type is then the
  /// only information, shown as "not specified" (D-40, EC-ENTRY-08).
  bool get isEmpty =>
      type == null &&
      customName == null &&
      start == null &&
      end == null &&
      notes == null &&
      !isOngoing;
}

/// A saved activity as the screens see it.
final class ActivityEntry {
  /// Creates an activity read from the database.
  const ActivityEntry({
    required this.id,
    required this.profileId,
    required this.content,
    required this.createdUtcMs,
    required this.updatedUtcMs,
  });

  /// The activity id (UUID v4).
  final String id;

  /// The profile the activity belongs to.
  final String profileId;

  /// The activity's fields.
  final ActivityInput content;

  /// When the activity was created (UTC ms); shown as "Recorded at …" when it has
  /// no time (D-41).
  final int createdUtcMs;

  /// When the activity was last changed (UTC ms).
  final int updatedUtcMs;
}
