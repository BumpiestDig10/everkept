import '../../../core/time/event_time.dart';

/// The kind of food or drink entry (PD-07). Every value is optional (D-40).
enum FoodCategory {
  /// "Meal".
  meal('meal'),

  /// "Snack".
  snack('snack'),

  /// "Drink".
  drink('drink'),

  /// "Water".
  water('water');

  const FoodCategory(this.key);

  /// The exact lowercase key stored in the database.
  final String key;

  /// The category stored under [key], or `null` when [key] is `null` or
  /// unknown.
  static FoodCategory? fromKey(String? key) {
    for (final category in FoodCategory.values) {
      if (category.key == key) return category;
    }
    return null;
  }
}

/// The fields of the food form that can have a problem.
enum FoodField {
  /// What was eaten or drunk.
  description,

  /// The quantity.
  quantity,

  /// The start time.
  start,

  /// The end time.
  end,

  /// The notes.
  notes,

  /// The attachment list.
  attachments,
}

/// What the food form holds (`02_FEATURES.md` §7). Every field is optional,
/// so an entry with nothing filled in is valid (D-40).
final class FoodEntryInput {
  /// Creates the content of an entry; every argument may be left out.
  const FoodEntryInput({
    this.category,
    this.description,
    this.quantity,
    this.start,
    this.end,
    this.notes,
  });

  /// The category, or `null` when not set.
  final FoodCategory? category;

  /// What was eaten or drunk, up to 500 characters.
  final String? description;

  /// The quantity as free text (for example "1 bowl"), up to 60 characters.
  final String? quantity;

  /// The start, or `null` when not set. "Starting now" is not offered for
  /// food.
  final EventTime? start;

  /// The end, or `null` when not set.
  final EventTime? end;

  /// Free-text notes, up to 5000 characters.
  final String? notes;

  /// True when nothing at all was filled in: the record's type is then the
  /// only information, shown as "not specified" (D-40, EC-ENTRY-08).
  bool get isEmpty =>
      category == null &&
      description == null &&
      quantity == null &&
      start == null &&
      end == null &&
      notes == null;
}

/// A saved food or drink entry as the screens see it.
final class FoodEntry {
  /// Creates an entry read from the database.
  const FoodEntry({
    required this.id,
    required this.profileId,
    required this.content,
    required this.createdUtcMs,
    required this.updatedUtcMs,
  });

  /// The entry id (UUID v4).
  final String id;

  /// The profile the entry belongs to.
  final String profileId;

  /// The entry's fields.
  final FoodEntryInput content;

  /// When the entry was created (UTC ms); shown as "Recorded at …" when the entry
  /// has no time (D-41).
  final int createdUtcMs;

  /// When the entry was last changed (UTC ms).
  final int updatedUtcMs;
}
