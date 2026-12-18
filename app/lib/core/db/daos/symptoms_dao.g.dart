// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'symptoms_dao.dart';

// ignore_for_file: type=lint
mixin _$SymptomsDaoMixin on DatabaseAccessor<AppDatabase> {
  $ProfilesTable get profiles => attachedDatabase.profiles;
  $SymptomsTable get symptoms => attachedDatabase.symptoms;
  $SymptomSectionsTable get symptomSections => attachedDatabase.symptomSections;
  $SymptomEntriesTable get symptomEntries => attachedDatabase.symptomEntries;
  SymptomsDaoManager get managers => SymptomsDaoManager(this);
}

class SymptomsDaoManager {
  final _$SymptomsDaoMixin _db;
  SymptomsDaoManager(this._db);
  $$ProfilesTableTableManager get profiles =>
      $$ProfilesTableTableManager(_db.attachedDatabase, _db.profiles);
  $$SymptomsTableTableManager get symptoms =>
      $$SymptomsTableTableManager(_db.attachedDatabase, _db.symptoms);
  $$SymptomSectionsTableTableManager get symptomSections =>
      $$SymptomSectionsTableTableManager(
        _db.attachedDatabase,
        _db.symptomSections,
      );
  $$SymptomEntriesTableTableManager get symptomEntries =>
      $$SymptomEntriesTableTableManager(
        _db.attachedDatabase,
        _db.symptomEntries,
      );
}
