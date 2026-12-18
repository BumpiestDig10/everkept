// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'doctor_visits_dao.dart';

// ignore_for_file: type=lint
mixin _$DoctorVisitsDaoMixin on DatabaseAccessor<AppDatabase> {
  $ProfilesTable get profiles => attachedDatabase.profiles;
  $DoctorVisitsTable get doctorVisits => attachedDatabase.doctorVisits;
  $SymptomsTable get symptoms => attachedDatabase.symptoms;
  $DoctorVisitSymptomsTable get doctorVisitSymptoms =>
      attachedDatabase.doctorVisitSymptoms;
  $MedicinesTable get medicines => attachedDatabase.medicines;
  DoctorVisitsDaoManager get managers => DoctorVisitsDaoManager(this);
}

class DoctorVisitsDaoManager {
  final _$DoctorVisitsDaoMixin _db;
  DoctorVisitsDaoManager(this._db);
  $$ProfilesTableTableManager get profiles =>
      $$ProfilesTableTableManager(_db.attachedDatabase, _db.profiles);
  $$DoctorVisitsTableTableManager get doctorVisits =>
      $$DoctorVisitsTableTableManager(_db.attachedDatabase, _db.doctorVisits);
  $$SymptomsTableTableManager get symptoms =>
      $$SymptomsTableTableManager(_db.attachedDatabase, _db.symptoms);
  $$DoctorVisitSymptomsTableTableManager get doctorVisitSymptoms =>
      $$DoctorVisitSymptomsTableTableManager(
        _db.attachedDatabase,
        _db.doctorVisitSymptoms,
      );
  $$MedicinesTableTableManager get medicines =>
      $$MedicinesTableTableManager(_db.attachedDatabase, _db.medicines);
}
