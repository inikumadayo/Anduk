// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pbb_dao.dart';

// ignore_for_file: type=lint
mixin _$PbbDaoMixin on DatabaseAccessor<AppDatabase> {
  $KartuKeluargaTableTable get kartuKeluargaTable =>
      attachedDatabase.kartuKeluargaTable;
  $WargaTableTable get wargaTable => attachedDatabase.wargaTable;
  $ObjekPbbTableTable get objekPbbTable => attachedDatabase.objekPbbTable;
  $SpptTahunanTableTable get spptTahunanTable =>
      attachedDatabase.spptTahunanTable;
  PbbDaoManager get managers => PbbDaoManager(this);
}

class PbbDaoManager {
  final _$PbbDaoMixin _db;
  PbbDaoManager(this._db);
  $$KartuKeluargaTableTableTableManager get kartuKeluargaTable =>
      $$KartuKeluargaTableTableTableManager(
        _db.attachedDatabase,
        _db.kartuKeluargaTable,
      );
  $$WargaTableTableTableManager get wargaTable =>
      $$WargaTableTableTableManager(_db.attachedDatabase, _db.wargaTable);
  $$ObjekPbbTableTableTableManager get objekPbbTable =>
      $$ObjekPbbTableTableTableManager(_db.attachedDatabase, _db.objekPbbTable);
  $$SpptTahunanTableTableTableManager get spptTahunanTable =>
      $$SpptTahunanTableTableTableManager(
        _db.attachedDatabase,
        _db.spptTahunanTable,
      );
}
