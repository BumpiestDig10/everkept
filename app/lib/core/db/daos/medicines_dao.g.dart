// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'medicines_dao.dart';

// ignore_for_file: type=lint
mixin _$MedicinesDaoMixin on DatabaseAccessor<AppDatabase> {
  $ProfilesTable get profiles => attachedDatabase.profiles;
  $DoctorVisitsTable get doctorVisits => attachedDatabase.doctorVisits;
  $MedicinesTable get medicines => attachedDatabase.medicines;
  $MedicineScheduleTimesTable get medicineScheduleTimes =>
      attachedDatabase.medicineScheduleTimes;
  MedicinesDaoManager get managers => MedicinesDaoManager(this);
}

class MedicinesDaoManager {
  final _$MedicinesDaoMixin _db;
  MedicinesDaoManager(this._db);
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
}
