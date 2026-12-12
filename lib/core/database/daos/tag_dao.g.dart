// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tag_dao.dart';

// ignore_for_file: type=lint
mixin _$TagDaoMixin on DatabaseAccessor<AppDatabase> {
  $TagsTableTable get tagsTable => attachedDatabase.tagsTable;
  $KartuKeluargaTableTable get kartuKeluargaTable =>
      attachedDatabase.kartuKeluargaTable;
  $WargaTableTable get wargaTable => attachedDatabase.wargaTable;
  $WargaTagsTableTable get wargaTagsTable => attachedDatabase.wargaTagsTable;
  $KkTagsTableTable get kkTagsTable => attachedDatabase.kkTagsTable;
  TagDaoManager get managers => TagDaoManager(this);
}

class TagDaoManager {
  final _$TagDaoMixin _db;
  TagDaoManager(this._db);
  $$TagsTableTableTableManager get tagsTable =>
      $$TagsTableTableTableManager(_db.attachedDatabase, _db.tagsTable);
  $$KartuKeluargaTableTableTableManager get kartuKeluargaTable =>
      $$KartuKeluargaTableTableTableManager(
        _db.attachedDatabase,
        _db.kartuKeluargaTable,
      );
  $$WargaTableTableTableManager get wargaTable =>
      $$WargaTableTableTableManager(_db.attachedDatabase, _db.wargaTable);
  $$WargaTagsTableTableTableManager get wargaTagsTable =>
      $$WargaTagsTableTableTableManager(
        _db.attachedDatabase,
        _db.wargaTagsTable,
      );
  $$KkTagsTableTableTableManager get kkTagsTable =>
      $$KkTagsTableTableTableManager(_db.attachedDatabase, _db.kkTagsTable);
}
