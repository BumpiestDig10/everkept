// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'doses_dao.dart';

// ignore_for_file: type=lint
mixin _$DosesDaoMixin on DatabaseAccessor<AppDatabase> {
  $ProfilesTable get profiles => attachedDatabase.profiles;
  $MedicineDosesTable get medicineDoses => attachedDatabase.medicineDoses;
  $DoctorVisitsTable get doctorVisits => attachedDatabase.doctorVisits;
  $MedicinesTable get medicines => attachedDatabase.medicines;
  $MedicineDoseItemsTable get medicineDoseItems =>
      attachedDatabase.medicineDoseItems;
  $MedicineDoseItemReplacedTable get medicineDoseItemReplaced =>
      attachedDatabase.medicineDoseItemReplaced;
  DosesDaoManager get managers => DosesDaoManager(this);
}

class DosesDaoManager {
  final _$DosesDaoMixin _db;
  DosesDaoManager(this._db);
  $$ProfilesTableTableManager get profiles =>
      $$ProfilesTableTableManager(_db.attachedDatabase, _db.profiles);
  $$MedicineDosesTableTableManager get medicineDoses =>
      $$MedicineDosesTableTableManager(_db.attachedDatabase, _db.medicineDoses);
  $$DoctorVisitsTableTableManager get doctorVisits =>
      $$DoctorVisitsTableTableManager(_db.attachedDatabase, _db.doctorVisits);
  $$MedicinesTableTableManager get medicines =>
      $$MedicinesTableTableManager(_db.attachedDatabase, _db.medicines);
  $$MedicineDoseItemsTableTableManager get medicineDoseItems =>
      $$MedicineDoseItemsTableTableManager(
        _db.attachedDatabase,
        _db.medicineDoseItems,
      );
  $$MedicineDoseItemReplacedTableTableManager get medicineDoseItemReplaced =>
      $$MedicineDoseItemReplacedTableTableManager(
        _db.attachedDatabase,
        _db.medicineDoseItemReplaced,
      );
}
