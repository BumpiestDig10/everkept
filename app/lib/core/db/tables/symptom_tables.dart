import 'package:drift/drift.dart';

import 'core_tables.dart';
import 'time_columns.dart';

/// `symptoms` (`05` §2.8).
@DataClassName('SymptomRow')
@TableIndex(
  name: 'idx_symptoms_start',
  columns: {#profileId, #deletedUtcMs, #startSortUtcMs},
)
@TableIndex(
  name: 'idx_symptoms_end',
  columns: {#profileId, #deletedUtcMs, #endSortUtcMs},
)
@TableIndex(
  name: 'idx_symptoms_created',
  columns: {#profileId, #deletedUtcMs, #createdUtcMs},
)
class Symptoms extends Table
    with StartTimeColumns, EndTimeColumns, LifecycleColumns {
  /// Random UUID v4.
  TextColumn get id => text()();

  /// The owning profile.
  TextColumn get profileId =>
      text().references(Profiles, #id, onDelete: KeyAction.cascade)();

  /// What the user noticed, up to 2000 characters.
  TextColumn get description => text().nullable()();

  /// Where on the body, up to 120 characters.
  TextColumn get bodyArea => text().nullable()();

  /// Severity 1–10, or NULL.
  IntColumn get severity => integer().nullable()();

  /// True while a "Started now" timer runs.
  BoolColumn get isOngoing => boolean().withDefault(const Constant(false))();

  /// Free-text notes.
  TextColumn get notes => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (severity IS NULL OR severity BETWEEN 1 AND 10)',
    'CHECK (is_ongoing = 0 OR end_kind IS NULL)',
    "CHECK ((start_kind IS NULL AND start_local_date IS NULL AND start_minute IS NULL AND start_bucket IS NULL AND start_tz_id IS NULL AND start_utc_offset_min IS NULL AND start_sort_utc_ms IS NULL) OR (start_kind IN ('approx', 'bucket', 'live', 'date_only') AND start_local_date IS NOT NULL AND start_tz_id IS NOT NULL AND start_utc_offset_min IS NOT NULL AND ((start_kind IN ('approx', 'live')) = (start_minute IS NOT NULL)) AND ((start_kind = 'bucket') = (start_bucket IS NOT NULL)) AND (start_minute IS NULL OR start_minute BETWEEN 0 AND 1439) AND (start_bucket IS NULL OR start_bucket IN ('late_night', 'early_morning', 'morning', 'afternoon', 'evening', 'night')) AND ((start_kind = 'date_only') = (start_sort_utc_ms IS NULL))))",
    "CHECK ((end_kind IS NULL AND end_local_date IS NULL AND end_minute IS NULL AND end_bucket IS NULL AND end_tz_id IS NULL AND end_utc_offset_min IS NULL AND end_sort_utc_ms IS NULL) OR (end_kind IN ('approx', 'bucket', 'live', 'date_only') AND end_local_date IS NOT NULL AND end_tz_id IS NOT NULL AND end_utc_offset_min IS NOT NULL AND ((end_kind IN ('approx', 'live')) = (end_minute IS NOT NULL)) AND ((end_kind = 'bucket') = (end_bucket IS NOT NULL)) AND (end_minute IS NULL OR end_minute BETWEEN 0 AND 1439) AND (end_bucket IS NULL OR end_bucket IN ('late_night', 'early_morning', 'morning', 'afternoon', 'evening', 'night')) AND ((end_kind = 'date_only') = (end_sort_utc_ms IS NULL))))",
  ];
}

/// `symptom_sections`: custom user-named sections (`05` §2.8, PD-09).
@DataClassName('SymptomSectionRow')
class SymptomSections extends Table {
  /// Random UUID v4.
  TextColumn get id => text()();

  /// The symptom.
  TextColumn get symptomId =>
      text().references(Symptoms, #id, onDelete: KeyAction.cascade)();

  /// The section name, up to 60 characters.
  TextColumn get name => text()();

  /// Order in the symptom.
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// `symptom_entries`: remedies, relief and custom-section entries (`05` §2.8).
@DataClassName('SymptomEntryRow')
class SymptomEntries extends Table with StartTimeColumns {
  /// Random UUID v4.
  TextColumn get id => text()();

  /// The symptom.
  TextColumn get symptomId =>
      text().references(Symptoms, #id, onDelete: KeyAction.cascade)();

  /// `remedy` | `relief` | `custom`.
  TextColumn get entryKind => text()();

  /// The section of a `custom` entry.
  TextColumn get sectionId => text().nullable().references(
    SymptomSections,
    #id,
    onDelete: KeyAction.cascade,
  )();

  /// The entry text, up to 500 characters.
  TextColumn get description => text().nullable()();

  /// Order in its list.
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    "CHECK (entry_kind IN ('remedy', 'relief', 'custom'))",
    "CHECK ((entry_kind = 'custom') = (section_id IS NOT NULL))",
    "CHECK ((start_kind IS NULL AND start_local_date IS NULL AND start_minute IS NULL AND start_bucket IS NULL AND start_tz_id IS NULL AND start_utc_offset_min IS NULL AND start_sort_utc_ms IS NULL) OR (start_kind IN ('approx', 'bucket', 'live', 'date_only') AND start_local_date IS NOT NULL AND start_tz_id IS NOT NULL AND start_utc_offset_min IS NOT NULL AND ((start_kind IN ('approx', 'live')) = (start_minute IS NOT NULL)) AND ((start_kind = 'bucket') = (start_bucket IS NOT NULL)) AND (start_minute IS NULL OR start_minute BETWEEN 0 AND 1439) AND (start_bucket IS NULL OR start_bucket IN ('late_night', 'early_morning', 'morning', 'afternoon', 'evening', 'night')) AND ((start_kind = 'date_only') = (start_sort_utc_ms IS NULL))))",
  ];
}
