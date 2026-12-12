// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'surat_dao.dart';

// ignore_for_file: type=lint
mixin _$SuratDaoMixin on DatabaseAccessor<AppDatabase> {
  $DocxTemplatesTableTable get docxTemplatesTable =>
      attachedDatabase.docxTemplatesTable;
  $KartuKeluargaTableTable get kartuKeluargaTable =>
      attachedDatabase.kartuKeluargaTable;
  $WargaTableTable get wargaTable => attachedDatabase.wargaTable;
  $LogSuratTableTable get logSuratTable => attachedDatabase.logSuratTable;
  SuratDaoManager get managers => SuratDaoManager(this);
}

class SuratDaoManager {
  final _$SuratDaoMixin _db;
  SuratDaoManager(this._db);
  $$DocxTemplatesTableTableTableManager get docxTemplatesTable =>
      $$DocxTemplatesTableTableTableManager(
        _db.attachedDatabase,
        _db.docxTemplatesTable,
      );
  $$KartuKeluargaTableTableTableManager get kartuKeluargaTable =>
      $$KartuKeluargaTableTableTableManager(
        _db.attachedDatabase,
        _db.kartuKeluargaTable,
      );
  $$WargaTableTableTableManager get wargaTable =>
      $$WargaTableTableTableManager(_db.attachedDatabase, _db.wargaTable);
  $$LogSuratTableTableTableManager get logSuratTable =>
      $$LogSuratTableTableTableManager(_db.attachedDatabase, _db.logSuratTable);
}
