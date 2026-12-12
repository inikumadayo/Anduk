// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'statistik_dao.dart';

// ignore_for_file: type=lint
mixin _$StatistikDaoMixin on DatabaseAccessor<AppDatabase> {
  $KartuKeluargaTableTable get kartuKeluargaTable =>
      attachedDatabase.kartuKeluargaTable;
  $WargaTableTable get wargaTable => attachedDatabase.wargaTable;
  $LogMutasiTableTable get logMutasiTable => attachedDatabase.logMutasiTable;
  $TagsTableTable get tagsTable => attachedDatabase.tagsTable;
  $WargaTagsTableTable get wargaTagsTable => attachedDatabase.wargaTagsTable;
  StatistikDaoManager get managers => StatistikDaoManager(this);
}

class StatistikDaoManager {
  final _$StatistikDaoMixin _db;
  StatistikDaoManager(this._db);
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
  $$TagsTableTableTableManager get tagsTable =>
      $$TagsTableTableTableManager(_db.attachedDatabase, _db.tagsTable);
  $$WargaTagsTableTableTableManager get wargaTagsTable =>
      $$WargaTagsTableTableTableManager(
        _db.attachedDatabase,
        _db.wargaTagsTable,
      );
}
