// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'kk_dao.dart';

// ignore_for_file: type=lint
mixin _$KkDaoMixin on DatabaseAccessor<AppDatabase> {
  $KartuKeluargaTableTable get kartuKeluargaTable =>
      attachedDatabase.kartuKeluargaTable;
  $WargaTableTable get wargaTable => attachedDatabase.wargaTable;
  $TagsTableTable get tagsTable => attachedDatabase.tagsTable;
  $KkTagsTableTable get kkTagsTable => attachedDatabase.kkTagsTable;
  KkDaoManager get managers => KkDaoManager(this);
}

class KkDaoManager {
  final _$KkDaoMixin _db;
  KkDaoManager(this._db);
  $$KartuKeluargaTableTableTableManager get kartuKeluargaTable =>
      $$KartuKeluargaTableTableTableManager(
        _db.attachedDatabase,
        _db.kartuKeluargaTable,
      );
  $$WargaTableTableTableManager get wargaTable =>
      $$WargaTableTableTableManager(_db.attachedDatabase, _db.wargaTable);
  $$TagsTableTableTableManager get tagsTable =>
      $$TagsTableTableTableManager(_db.attachedDatabase, _db.tagsTable);
  $$KkTagsTableTableTableManager get kkTagsTable =>
      $$KkTagsTableTableTableManager(_db.attachedDatabase, _db.kkTagsTable);
}
