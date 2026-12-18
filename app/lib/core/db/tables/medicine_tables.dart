import 'package:drift/drift.dart';

import 'core_tables.dart';
import 'time_columns.dart';
import 'visit_tables.dart';

/// `medicines`: a course the user has been given or is taking (`05` §2.4).
@DataClassName('MedicineRow')
@TableIndex(name: 'idx_medicines_name', columns: {#profileId, #nameNorm})
class Medicines extends Table with LifecycleColumns {
  /// Random UUID v4.
  TextColumn get id => text()();

  /// The owning profile.
  TextColumn get profileId =>
      text().references(Profiles, #id, onDelete: KeyAction.cascade)();

  /// Name as written on the strip (a label copy).
  TextColumn get name => text().nullable()();

  /// Normalised name.
  TextColumn get nameNorm => text().nullable()();

  /// Strength, for example "650 mg".
  TextColumn get strength => text().nullable()();

  /// Form: tablet, capsule, … (PD-06).
  TextColumn get form => text().nullable()();

  /// Amount per dose, for example "1 tablet".
  TextColumn get doseAmount => text().nullable()();

  /// Prescribed by a doctor: 1, 0, or NULL = not stated.
  BoolColumn get isPrescribed => boolean().nullable()();

  /// The visit it was prescribed at.
  TextColumn get prescribedVisitId => text().nullable().references(
    DoctorVisits,
    #id,
    onDelete: KeyAction.setNull,
  )();

  /// Course start date `YYYY-MM-DD`.
  TextColumn get courseStartDate => text().nullable()();

  /// Course end date `YYYY-MM-DD`.
  TextColumn get courseEndDate => text().nullable()();

  /// `active` | `stopped`.
  TextColumn get status => text().withDefault(const Constant('active'))();

  /// Free-text notes.
  TextColumn get notes => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    "CHECK (form IS NULL OR form IN ('tablet', 'capsule', 'syrup', 'injection', 'drops', 'inhaler', 'cream_ointment', 'powder', 'other'))",
    "CHECK (status IN ('active', 'stopped'))",
  ];
}

/// `medicine_schedule_times`: daily dose times of a course (`05` §2.4).
@DataClassName('MedicineScheduleTimeRow')
class MedicineScheduleTimes extends Table {
  /// Random UUID v4.
  TextColumn get id => text()();

  /// The medicine.
  TextColumn get medicineId =>
      text().references(Medicines, #id, onDelete: KeyAction.cascade)();

  /// `approx` | `bucket`; NULL = time not given.
  TextColumn get timeKind => text().nullable()();

  /// Minute of the day (0–1439) for `approx`.
  IntColumn get minute => integer().nullable()();

  /// Bucket key for `bucket`.
  TextColumn get bucket => text().nullable()();

  /// Food relation instruction.
  TextColumn get foodRelation => text().nullable()();

  /// Amount that differs from the medicine's usual amount.
  TextColumn get amountOverride => text().nullable()();

  /// Order in the schedule.
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    "CHECK (time_kind IS NULL OR time_kind IN ('approx', 'bucket'))",
    "CHECK ((time_kind IS 'approx') = (minute IS NOT NULL))",
    "CHECK ((time_kind IS 'bucket') = (bucket IS NOT NULL))",
    'CHECK (minute IS NULL OR minute BETWEEN 0 AND 1439)',
    "CHECK (bucket IS NULL OR bucket IN ('late_night', 'early_morning', 'morning', 'afternoon', 'evening', 'night'))",
    "CHECK (food_relation IS NULL OR food_relation IN ('before_food', 'after_food', 'empty_stomach', 'no_instruction'))",
  ];
}

/// `medicine_doses`: "I took these medicines at about this time" (`05` §2.5).
@DataClassName('MedicineDoseRow')
@TableIndex(
  name: 'idx_medicine_doses_start',
  columns: {#profileId, #deletedUtcMs, #startSortUtcMs},
)
@TableIndex(
  name: 'idx_medicine_doses_created',
  columns: {#profileId, #deletedUtcMs, #createdUtcMs},
)
class MedicineDoses extends Table with StartTimeColumns, LifecycleColumns {
  /// Random UUID v4.
  TextColumn get id => text()();

  /// The owning profile.
  TextColumn get profileId =>
      text().references(Profiles, #id, onDelete: KeyAction.cascade)();

  /// True when a substitute was taken (D-23).
  BoolColumn get isSubstitution =>
      boolean().withDefault(const Constant(false))();

  /// Free-text notes.
  TextColumn get notes => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    "CHECK ((start_kind IS NULL AND start_local_date IS NULL AND start_minute IS NULL AND start_bucket IS NULL AND start_tz_id IS NULL AND start_utc_offset_min IS NULL AND start_sort_utc_ms IS NULL) OR (start_kind IN ('approx', 'bucket', 'live', 'date_only') AND start_local_date IS NOT NULL AND start_tz_id IS NOT NULL AND start_utc_offset_min IS NOT NULL AND ((start_kind IN ('approx', 'live')) = (start_minute IS NOT NULL)) AND ((start_kind = 'bucket') = (start_bucket IS NOT NULL)) AND (start_minute IS NULL OR start_minute BETWEEN 0 AND 1439) AND (start_bucket IS NULL OR start_bucket IN ('late_night', 'early_morning', 'morning', 'afternoon', 'evening', 'night')) AND ((start_kind = 'date_only') = (start_sort_utc_ms IS NULL))))",
  ];
}

/// `medicine_dose_items`: the medicines taken in a dose (`05` §2.5).
@DataClassName('MedicineDoseItemRow')
class MedicineDoseItems extends Table {
  /// Random UUID v4.
  TextColumn get id => text()();

  /// The dose.
  TextColumn get doseId =>
      text().references(MedicineDoses, #id, onDelete: KeyAction.cascade)();

  /// The medicine; NULL once the medicine is erased.
  TextColumn get medicineId => text().nullable().references(
    Medicines,
    #id,
    onDelete: KeyAction.setNull,
  )();

  /// Name and strength at save time; NULL = no medicine was picked for this
  /// item (`05` §2.5, v2).
  TextColumn get medicineNameSnapshot => text().nullable()();

  /// Amount taken.
  TextColumn get amount => text().nullable()();

  /// The food relation the user says applied (PD-28).
  TextColumn get actualFoodRelation => text().nullable()();

  /// True when this item is a substitute.
  BoolColumn get isSubstitute => boolean().withDefault(const Constant(false))();

  /// Order in the dose.
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (actual_food_relation IS NULL OR '
        "actual_food_relation IN ('before_food', 'after_food', 'empty_stomach', 'no_instruction'))",
  ];
}

/// `medicine_dose_item_replaced`: the medicines one substitute item was taken
/// instead of (`05` §2.5, v2).
@DataClassName('MedicineDoseItemReplacedRow')
class MedicineDoseItemReplaced extends Table {
  /// Random UUID v4.
  TextColumn get id => text()();

  /// The dose item.
  TextColumn get itemId =>
      text().references(MedicineDoseItems, #id, onDelete: KeyAction.cascade)();

  /// The replaced medicine; NULL once it is erased.
  TextColumn get medicineId => text().nullable().references(
    Medicines,
    #id,
    onDelete: KeyAction.setNull,
  )();

  /// Name and strength at save time.
  TextColumn get medicineNameSnapshot => text()();

  /// Order in the item's list.
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}
