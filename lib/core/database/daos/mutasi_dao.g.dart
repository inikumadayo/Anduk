// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mutasi_dao.dart';

// ignore_for_file: type=lint
mixin _$MutasiDaoMixin on DatabaseAccessor<AppDatabase> {
  $KartuKeluargaTableTable get kartuKeluargaTable =>
      attachedDatabase.kartuKeluargaTable;
  $WargaTableTable get wargaTable => attachedDatabase.wargaTable;
  $LogMutasiTableTable get logMutasiTable => attachedDatabase.logMutasiTable;
  MutasiDaoManager get managers => MutasiDaoManager(this);
}

class MutasiDaoManager {
  final _$MutasiDaoMixin _db;
  MutasiDaoManager(this._db);
  $$KartuKeluargaTableTableTableManager get kartuKeluargaTable =>
      $$KartuKeluargaTableTableTableManager(
        _db.attachedDatabase,
        _db.kartuKeluargaTable,
      );
  $$WargaTableTableTableManager get wargaTable =>
      $$WargaTableTableTableManager(_db.attachedDatabase, _db.wargaTable);
  $$LogMutasiTableTableTableManager get logMutasiTable =>
      $$LogMutasiTableTableTableManager(
        _db.attachedDatabase,
        _db.logMutasiTable,
      );
}
