// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'warga_dao.dart';

// ignore_for_file: type=lint
mixin _$WargaDaoMixin on DatabaseAccessor<AppDatabase> {
  $KartuKeluargaTableTable get kartuKeluargaTable =>
      attachedDatabase.kartuKeluargaTable;
  $WargaTableTable get wargaTable => attachedDatabase.wargaTable;
  $LogMutasiTableTable get logMutasiTable => attachedDatabase.logMutasiTable;
  $TagsTableTable get tagsTable => attachedDatabase.tagsTable;
  $WargaTagsTableTable get wargaTagsTable => attachedDatabase.wargaTagsTable;
  WargaDaoManager get managers => WargaDaoManager(this);
}

class WargaDaoManager {
  final _$WargaDaoMixin _db;
  WargaDaoManager(this._db);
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
