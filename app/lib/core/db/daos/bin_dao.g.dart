// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bin_dao.dart';

// ignore_for_file: type=lint
mixin _$BinDaoMixin on DatabaseAccessor<AppDatabase> {
  $ProfilesTable get profiles => attachedDatabase.profiles;
  BinDaoManager get managers => BinDaoManager(this);
}

class BinDaoManager {
  final _$BinDaoMixin _db;
  BinDaoManager(this._db);
  $$ProfilesTableTableManager get profiles =>
      $$ProfilesTableTableManager(_db.attachedDatabase, _db.profiles);
}
