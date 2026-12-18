import 'package:drift/drift.dart';

import 'core_tables.dart';
import 'symptom_tables.dart';
import 'time_columns.dart';

/// `doctor_visits` (`05` §2.3).
@DataClassName('DoctorVisitRow')
@TableIndex(
  name: 'idx_doctor_visits_start',
  columns: {#profileId, #deletedUtcMs, #startSortUtcMs},
)
@TableIndex(
  name: 'idx_doctor_visits_end',
  columns: {#profileId, #deletedUtcMs, #endSortUtcMs},
)
@TableIndex(
  name: 'idx_doctor_visits_created',
  columns: {#profileId, #deletedUtcMs, #createdUtcMs},
)
class DoctorVisits extends Table
    with StartTimeColumns, EndTimeColumns, LifecycleColumns {
  /// Random UUID v4.
  TextColumn get id => text()();

  /// The owning profile.
  TextColumn get profileId =>
      text().references(Profiles, #id, onDelete: KeyAction.cascade)();

  /// `general_checkup` | `symptoms` | `other`.
  TextColumn get reasonType => text().nullable()();

  /// The reason in the user's words, up to 2000 characters.
  TextColumn get reasonText => text().nullable()();

  /// Hospital or clinic (a label copy).
  TextColumn get hospitalName => text().nullable()();

  /// Normalised hospital name.
  TextColumn get hospitalNorm => text().nullable()();

  /// Doctor (a label copy).
  TextColumn get doctorName => text().nullable()();

  /// Normalised doctor name.
  TextColumn get doctorNorm => text().nullable()();

  /// Free-text notes, up to 5000 characters.
  TextColumn get notes => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    "CHECK (reason_type IS NULL OR reason_type IN ('general_checkup', 'symptoms', 'other'))",
    "CHECK ((start_kind IS NULL AND start_local_date IS NULL AND start_minute IS NULL AND start_bucket IS NULL AND start_tz_id IS NULL AND start_utc_offset_min IS NULL AND start_sort_utc_ms IS NULL) OR (start_kind IN ('approx', 'bucket', 'live', 'date_only') AND start_local_date IS NOT NULL AND start_tz_id IS NOT NULL AND start_utc_offset_min IS NOT NULL AND ((start_kind IN ('approx', 'live')) = (start_minute IS NOT NULL)) AND ((start_kind = 'bucket') = (start_bucket IS NOT NULL)) AND (start_minute IS NULL OR start_minute BETWEEN 0 AND 1439) AND (start_bucket IS NULL OR start_bucket IN ('late_night', 'early_morning', 'morning', 'afternoon', 'evening', 'night')) AND ((start_kind = 'date_only') = (start_sort_utc_ms IS NULL))))",
    "CHECK ((end_kind IS NULL AND end_local_date IS NULL AND end_minute IS NULL AND end_bucket IS NULL AND end_tz_id IS NULL AND end_utc_offset_min IS NULL AND end_sort_utc_ms IS NULL) OR (end_kind IN ('approx', 'bucket', 'live', 'date_only') AND end_local_date IS NOT NULL AND end_tz_id IS NOT NULL AND end_utc_offset_min IS NOT NULL AND ((end_kind IN ('approx', 'live')) = (end_minute IS NOT NULL)) AND ((end_kind = 'bucket') = (end_bucket IS NOT NULL)) AND (end_minute IS NULL OR end_minute BETWEEN 0 AND 1439) AND (end_bucket IS NULL OR end_bucket IN ('late_night', 'early_morning', 'morning', 'afternoon', 'evening', 'night')) AND ((end_kind = 'date_only') = (end_sort_utc_ms IS NULL))))",
  ];
}

/// `doctor_visit_symptoms`: link between a visit and symptoms (PD-29).
@DataClassName('DoctorVisitSymptomRow')
class DoctorVisitSymptoms extends Table {
  /// The visit.
  TextColumn get visitId =>
      text().references(DoctorVisits, #id, onDelete: KeyAction.cascade)();

  /// The linked symptom.
  TextColumn get symptomId =>
      text().references(Symptoms, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column> get primaryKey => {visitId, symptomId};
}
