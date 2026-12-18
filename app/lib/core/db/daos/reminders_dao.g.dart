// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reminders_dao.dart';

// ignore_for_file: type=lint
mixin _$RemindersDaoMixin on DatabaseAccessor<AppDatabase> {
  $ProfilesTable get profiles => attachedDatabase.profiles;
  $DoctorVisitsTable get doctorVisits => attachedDatabase.doctorVisits;
  $MedicinesTable get medicines => attachedDatabase.medicines;
  $MedicineScheduleTimesTable get medicineScheduleTimes =>
      attachedDatabase.medicineScheduleTimes;
  $RemindersTable get reminders => attachedDatabase.reminders;
  $ReminderNotificationsTable get reminderNotifications =>
      attachedDatabase.reminderNotifications;
  RemindersDaoManager get managers => RemindersDaoManager(this);
}

class RemindersDaoManager {
  final _$RemindersDaoMixin _db;
  RemindersDaoManager(this._db);
  $$ProfilesTableTableManager get profiles =>
      $$ProfilesTableTableManager(_db.attachedDatabase, _db.profiles);
  $$DoctorVisitsTableTableManager get doctorVisits =>
      $$DoctorVisitsTableTableManager(_db.attachedDatabase, _db.doctorVisits);
  $$MedicinesTableTableManager get medicines =>
      $$MedicinesTableTableManager(_db.attachedDatabase, _db.medicines);
  $$MedicineScheduleTimesTableTableManager get medicineScheduleTimes =>
      $$MedicineScheduleTimesTableTableManager(
        _db.attachedDatabase,
        _db.medicineScheduleTimes,
      );
  $$RemindersTableTableManager get reminders =>
      $$RemindersTableTableManager(_db.attachedDatabase, _db.reminders);
  $$ReminderNotificationsTableTableManager get reminderNotifications =>
      $$ReminderNotificationsTableTableManager(
        _db.attachedDatabase,
        _db.reminderNotifications,
      );
}
