import 'package:drift/drift.dart';

import 'core_tables.dart';
import 'medicine_tables.dart';
import 'time_columns.dart';

/// `reminders`: used from Phase 9, created in Phase 1 (`05` §2.10).
@DataClassName('ReminderRow')
class Reminders extends Table with LifecycleColumns {
  /// Random UUID v4.
  TextColumn get id => text()();

  /// The owning profile.
  TextColumn get profileId =>
      text().references(Profiles, #id, onDelete: KeyAction.cascade)();

  /// `medicine` | `water` | `food` | `sleep` | `exercise`.
  TextColumn get reminderType => text()();

  /// The schedule time of a medicine reminder.
  TextColumn get scheduleTimeId => text().nullable().references(
    MedicineScheduleTimes,
    #id,
    onDelete: KeyAction.cascade,
  )();

  /// Optional label.
  TextColumn get label => text().nullable()();

  /// Minute of the day for fixed-time reminders.
  IntColumn get minute => integer().nullable()();

  /// The time of day (bucket key) of a food, sleep, exercise or list
  /// medicine reminder given as a period; it fires at the bucket's start
  /// minute. NULL when `minute` is used (owner Q-86, schema 3, `05` §2.10).
  // Declared as a `late final` field, drift's documented form for a CHECK that
  // names its own column (`05` §9.2, owner Q-87).
  late final TextColumn bucket = text().nullable().check(
    bucket.isIn([
      'late_night',
      'early_morning',
      'morning',
      'afternoon',
      'evening',
      'night',
    ]),
  )();

  /// Water window start (minute of the day).
  IntColumn get windowStartMinute => integer().nullable()();

  /// Water window end (minute of the day).
  IntColumn get windowEndMinute => integer().nullable()();

  /// Water interval in **minutes** (15–120, PD-25). The column keeps its old
  /// name `interval_hours`, so there is no migration and the backup format is
  /// unchanged (owner Q-79, `05` §2.10).
  IntColumn get intervalMinutes =>
      integer().named('interval_hours').nullable()();

  /// Bit 0 = Monday … bit 6 = Sunday; 127 = every day.
  IntColumn get weekdaysMask => integer().withDefault(const Constant(127))();

  /// True when the reminder is switched on.
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    "CHECK (reminder_type IN ('medicine', 'water', 'food', 'sleep', 'exercise'))",
    'CHECK (weekdays_mask BETWEEN 0 AND 127)',
  ];
}

/// `reminder_medicines`: the medicines of a medicine reminder made in
/// Reminders (owner Q-86, schema 3, `05` §2.10). Child rows: they follow
/// their reminder, and erasing a medicine for good removes its rows.
class ReminderMedicines extends Table {
  /// The reminder.
  TextColumn get reminderId =>
      text().references(Reminders, #id, onDelete: KeyAction.cascade)();

  /// The medicine.
  TextColumn get medicineId =>
      text().references(Medicines, #id, onDelete: KeyAction.cascade)();

  /// Order in the reminder's list.
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {reminderId, medicineId};
}

/// `reminder_notifications`: maps OS notification ids to reminders.
@DataClassName('ReminderNotificationRow')
class ReminderNotifications extends Table {
  /// Positive 31-bit id, allocated sequentially.
  IntColumn get notificationId => integer()();

  /// The reminder.
  TextColumn get reminderId =>
      text().references(Reminders, #id, onDelete: KeyAction.cascade)();

  /// The minute of the day the notification fires.
  IntColumn get fireMinute => integer()();

  /// The weekday, or NULL for every day.
  IntColumn get weekday => integer().nullable()();

  @override
  Set<Column> get primaryKey => {notificationId};

  @override
  List<String> get customConstraints => [
    'CHECK (notification_id BETWEEN 1 AND 2147483647)',
  ];
}
