import 'package:drift/drift.dart';

import 'core_tables.dart';
import 'time_columns.dart';

/// `food_entries` (`05` §2.6).
@DataClassName('FoodEntryRow')
@TableIndex(
  name: 'idx_food_entries_start',
  columns: {#profileId, #deletedUtcMs, #startSortUtcMs},
)
@TableIndex(
  name: 'idx_food_entries_end',
  columns: {#profileId, #deletedUtcMs, #endSortUtcMs},
)
@TableIndex(
  name: 'idx_food_entries_created',
  columns: {#profileId, #deletedUtcMs, #createdUtcMs},
)
class FoodEntries extends Table
    with StartTimeColumns, EndTimeColumns, LifecycleColumns {
  /// Random UUID v4.
  TextColumn get id => text()();

  /// The owning profile.
  TextColumn get profileId =>
      text().references(Profiles, #id, onDelete: KeyAction.cascade)();

  /// What was eaten or drunk, up to 500 characters.
  TextColumn get description => text().nullable()();

  /// `meal` | `snack` | `drink` | `water`.
  TextColumn get category => text().nullable()();

  /// Quantity, up to 60 characters.
  TextColumn get quantity => text().nullable()();

  /// Free-text notes.
  TextColumn get notes => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    "CHECK (category IS NULL OR category IN ('meal', 'snack', 'drink', 'water'))",
    "CHECK ((start_kind IS NULL AND start_local_date IS NULL AND start_minute IS NULL AND start_bucket IS NULL AND start_tz_id IS NULL AND start_utc_offset_min IS NULL AND start_sort_utc_ms IS NULL) OR (start_kind IN ('approx', 'bucket', 'live', 'date_only') AND start_local_date IS NOT NULL AND start_tz_id IS NOT NULL AND start_utc_offset_min IS NOT NULL AND ((start_kind IN ('approx', 'live')) = (start_minute IS NOT NULL)) AND ((start_kind = 'bucket') = (start_bucket IS NOT NULL)) AND (start_minute IS NULL OR start_minute BETWEEN 0 AND 1439) AND (start_bucket IS NULL OR start_bucket IN ('late_night', 'early_morning', 'morning', 'afternoon', 'evening', 'night')) AND ((start_kind = 'date_only') = (start_sort_utc_ms IS NULL))))",
    "CHECK ((end_kind IS NULL AND end_local_date IS NULL AND end_minute IS NULL AND end_bucket IS NULL AND end_tz_id IS NULL AND end_utc_offset_min IS NULL AND end_sort_utc_ms IS NULL) OR (end_kind IN ('approx', 'bucket', 'live', 'date_only') AND end_local_date IS NOT NULL AND end_tz_id IS NOT NULL AND end_utc_offset_min IS NOT NULL AND ((end_kind IN ('approx', 'live')) = (end_minute IS NOT NULL)) AND ((end_kind = 'bucket') = (end_bucket IS NOT NULL)) AND (end_minute IS NULL OR end_minute BETWEEN 0 AND 1439) AND (end_bucket IS NULL OR end_bucket IN ('late_night', 'early_morning', 'morning', 'afternoon', 'evening', 'night')) AND ((end_kind = 'date_only') = (end_sort_utc_ms IS NULL))))",
  ];
}

/// `activities` (`05` §2.7).
@DataClassName('ActivityRow')
@TableIndex(
  name: 'idx_activities_start',
  columns: {#profileId, #deletedUtcMs, #startSortUtcMs},
)
@TableIndex(
  name: 'idx_activities_end',
  columns: {#profileId, #deletedUtcMs, #endSortUtcMs},
)
@TableIndex(
  name: 'idx_activities_created',
  columns: {#profileId, #deletedUtcMs, #createdUtcMs},
)
class Activities extends Table
    with StartTimeColumns, EndTimeColumns, LifecycleColumns {
  /// Random UUID v4.
  TextColumn get id => text()();

  /// The owning profile.
  TextColumn get profileId =>
      text().references(Profiles, #id, onDelete: KeyAction.cascade)();

  /// Preset type: wake_up, sleep, walk, … other.
  TextColumn get activityType => text().nullable()();

  /// Custom name (a label copy), meaningful when the type is `other`.
  TextColumn get customName => text().nullable()();

  /// Normalised custom name.
  TextColumn get customNameNorm => text().nullable()();

  /// True while a "Starting now" timer runs.
  BoolColumn get isOngoing => boolean().withDefault(const Constant(false))();

  /// Free-text notes.
  TextColumn get notes => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    "CHECK (activity_type IS NULL OR activity_type IN ('wake_up', 'sleep', 'walk', 'run', 'exercise', 'yoga', 'sitting', 'bathroom', 'other'))",
    'CHECK (is_ongoing = 0 OR end_kind IS NULL)',
    "CHECK ((start_kind IS NULL AND start_local_date IS NULL AND start_minute IS NULL AND start_bucket IS NULL AND start_tz_id IS NULL AND start_utc_offset_min IS NULL AND start_sort_utc_ms IS NULL) OR (start_kind IN ('approx', 'bucket', 'live', 'date_only') AND start_local_date IS NOT NULL AND start_tz_id IS NOT NULL AND start_utc_offset_min IS NOT NULL AND ((start_kind IN ('approx', 'live')) = (start_minute IS NOT NULL)) AND ((start_kind = 'bucket') = (start_bucket IS NOT NULL)) AND (start_minute IS NULL OR start_minute BETWEEN 0 AND 1439) AND (start_bucket IS NULL OR start_bucket IN ('late_night', 'early_morning', 'morning', 'afternoon', 'evening', 'night')) AND ((start_kind = 'date_only') = (start_sort_utc_ms IS NULL))))",
    "CHECK ((end_kind IS NULL AND end_local_date IS NULL AND end_minute IS NULL AND end_bucket IS NULL AND end_tz_id IS NULL AND end_utc_offset_min IS NULL AND end_sort_utc_ms IS NULL) OR (end_kind IN ('approx', 'bucket', 'live', 'date_only') AND end_local_date IS NOT NULL AND end_tz_id IS NOT NULL AND end_utc_offset_min IS NOT NULL AND ((end_kind IN ('approx', 'live')) = (end_minute IS NOT NULL)) AND ((end_kind = 'bucket') = (end_bucket IS NOT NULL)) AND (end_minute IS NULL OR end_minute BETWEEN 0 AND 1439) AND (end_bucket IS NULL OR end_bucket IN ('late_night', 'early_morning', 'morning', 'afternoon', 'evening', 'night')) AND ((end_kind = 'date_only') = (end_sort_utc_ms IS NULL))))",
  ];
}
