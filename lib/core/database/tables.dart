import 'package:drift/drift.dart';

/// 1. Tabel Kartu Keluarga (master alamat terpusat per rumah tangga).
@DataClassName('KartuKeluargaRow')
class KartuKeluargaTable extends Table {
  @override
  String get tableName => 'kartu_keluarga';

  TextColumn get noKk => text().named('no_kk').withLength(min: 16, max: 16)();
  TextColumn get jenisKk =>
      text().named('jenis_kk').withDefault(const Constant('tetap'))();
  TextColumn get alamat => text().withDefault(const Constant(''))();
  TextColumn get rt => text().withDefault(const Constant(''))();
  TextColumn get rw => text().withDefault(const Constant(''))();
  TextColumn get kelurahan => text().withDefault(const Constant(''))();
  TextColumn get kecamatan => text().withDefault(const Constant(''))();
  TextColumn get kabupaten => text().withDefault(const Constant(''))();
  TextColumn get provinsi => text().withDefault(const Constant(''))();
  TextColumn get catatan => text().withDefault(const Constant(''))();
  TextColumn get createdAt =>
      text().named('created_at').withDefault(const CustomExpression<String>('CURRENT_TIMESTAMP'))();
  TextColumn get updatedAt =>
      text().named('updated_at').withDefault(const CustomExpression<String>('CURRENT_TIMESTAMP'))();

  @override
  Set<Column<Object>> get primaryKey => {noKk};

  @override
  List<String> get customConstraints => [
        "CHECK (length(no_kk) = 16)",
        "CHECK (jenis_kk IN ('tetap', 'pendatang'))",
      ];
}

/// 2. Tabel Warga (individu, relasi opsional ke `kartu_keluarga`).
@DataClassName('WargaRow')
class WargaTable extends Table {
  @override
  String get tableName => 'warga';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get nik => text().unique().withLength(min: 16, max: 16)();
  TextColumn get noKk => text()
      .named('no_kk')
      .nullable()
      .customConstraint(
        'NULL REFERENCES kartu_keluarga(no_kk) ON UPDATE CASCADE ON DELETE SET NULL',
      )();
  TextColumn get nama => text()();
  TextColumn get jenisKelamin => text().named('jenis_kelamin')();
  TextColumn get tempatLahir =>
      text().named('tempat_lahir').withDefault(const Constant(''))();
  TextColumn get tanggalLahir => text().named('tanggal_lahir')();
  TextColumn get golonganDarah =>
      text().named('golongan_darah').withDefault(const Constant('Tidak Tahu'))();
  TextColumn get agama => text().withDefault(const Constant(''))();
  TextColumn get statusPerkawinan =>
      text().named('status_perkawinan').withDefault(const Constant(''))();
  TextColumn get hubunganKeluarga =>
      text().named('hubungan_keluarga').withDefault(const Constant(''))();
  TextColumn get pendidikan => text().withDefault(const Constant(''))();
  TextColumn get pekerjaan => text().withDefault(const Constant(''))();
  TextColumn get kewarganegaraan =>
      text().withDefault(const Constant('WNI'))();
  TextColumn get noTelepon =>
      text().named('no_telepon').withDefault(const Constant(''))();
  TextColumn get namaAyah =>
      text().named('nama_ayah').withDefault(const Constant(''))();
  TextColumn get namaIbu =>
      text().named('nama_ibu').withDefault(const Constant(''))();

  // Matriks KTP x Domisili x Hunian x Siklus Aktif
  TextColumn get statusKtp =>
      text().named('status_ktp').withDefault(const Constant('setempat'))();
  TextColumn get statusDomisili =>
      text().named('status_domisili').withDefault(const Constant('domisili'))();
  TextColumn get jenisHunian =>
      text().named('jenis_hunian').withDefault(const Constant('tetap'))();
  TextColumn get statusAktif =>
      text().named('status_aktif').withDefault(const Constant('aktif'))();

  // Alamat Domisili Individu (fallback bila no_kk IS NULL)
  TextColumn get domisiliAlamat =>
      text().named('domisili_alamat').withDefault(const Constant(''))();
  TextColumn get domisiliRt =>
      text().named('domisili_rt').withDefault(const Constant(''))();
  TextColumn get domisiliRw =>
      text().named('domisili_rw').withDefault(const Constant(''))();

  // Alamat Luar (asal pendatang / tujuan rantau)
  TextColumn get alamatLuar =>
      text().named('alamat_luar').withDefault(const Constant(''))();
  TextColumn get penanggungJawab =>
      text().named('penanggung_jawab').withDefault(const Constant(''))();
  TextColumn get batasLapor => text().named('batas_lapor').nullable()();

  TextColumn get createdAt =>
      text().named('created_at').withDefault(const CustomExpression<String>('CURRENT_TIMESTAMP'))();
  TextColumn get updatedAt =>
      text().named('updated_at').withDefault(const CustomExpression<String>('CURRENT_TIMESTAMP'))();

  @override
  List<String> get customConstraints => [
        "CHECK (length(nik) = 16)",
        "CHECK (jenis_kelamin IN ('Laki-laki', 'Perempuan'))",
        "CHECK (status_ktp IN ('setempat', 'luar'))",
        "CHECK (status_domisili IN ('domisili', 'non_domisili'))",
        "CHECK (jenis_hunian IN ('tetap', 'kontrak', 'kos', 'menumpang'))",
        "CHECK (status_aktif IN ('aktif', 'pindah', 'meninggal'))",
      ];
}

/// 3. Tabel Buku / Log Mutasi Penduduk (Event-Driven + Snapshot Undo).
@DataClassName('LogMutasiRow')
class LogMutasiTable extends Table {
  @override
  String get tableName => 'log_mutasi';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get wargaId => integer()
      .named('warga_id')
      .customConstraint('NOT NULL REFERENCES warga(id) ON DELETE CASCADE')();
  TextColumn get jenisMutasi => text().named('jenis_mutasi')();
  TextColumn get tanggalMutasi => text().named('tanggal_mutasi')();
  TextColumn get alamatTerkait =>
      text().named('alamat_terkait').withDefault(const Constant(''))();
  TextColumn get keterangan => text().withDefault(const Constant(''))();
  TextColumn get jamMeninggal => text().named('jam_meninggal').nullable()();
  TextColumn get tempatMeninggal =>
      text().named('tempat_meninggal').nullable()();
  TextColumn get metodePemakaman =>
      text().named('metode_pemakaman').nullable()();
  TextColumn get tanggalPemakaman =>
      text().named('tanggal_pemakaman').nullable()();
  TextColumn get jamPemakaman => text().named('jam_pemakaman').nullable()();
  TextColumn get tempatPemakaman =>
      text().named('tempat_pemakaman').nullable()();
  TextColumn get snapshotSebelum =>
      text().named('snapshot_sebelum').withDefault(const Constant('{}'))();
  TextColumn get createdAt =>
      text().named('created_at').withDefault(const CustomExpression<String>('CURRENT_TIMESTAMP'))();

  @override
  List<String> get customConstraints => [
        "CHECK (jenis_mutasi IN ('lahir', 'masuk', 'merantau', 'kembali_domisili', 'alih_ktp', 'pindah_keluar', 'meninggal'))",
      ];
}

/// 4. Tabel Master Tag / Label Kustom.
@DataClassName('TagRow')
class TagsTable extends Table {
  @override
  String get tableName => 'tags';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get nama => text()();
  TextColumn get warna => text().withDefault(const Constant('#B85D43'))();
  TextColumn get scope => text().withDefault(const Constant('warga'))();

  @override
  List<String> get customConstraints => [
        "CHECK (scope IN ('warga', 'kk'))",
        "UNIQUE (nama, scope)",
      ];
}

/// 5. Relasi Many-to-Many Warga <-> Tag.
@DataClassName('WargaTagRow')
class WargaTagsTable extends Table {
  @override
  String get tableName => 'warga_tags';

  IntColumn get wargaId => integer()
      .named('warga_id')
      .customConstraint('NOT NULL REFERENCES warga(id) ON DELETE CASCADE')();
  IntColumn get tagId => integer()
      .named('tag_id')
      .customConstraint('NOT NULL REFERENCES tags(id) ON DELETE CASCADE')();

  @override
  Set<Column<Object>> get primaryKey => {wargaId, tagId};
}

/// 6. Relasi Many-to-Many Kartu Keluarga <-> Tag.
@DataClassName('KkTagRow')
class KkTagsTable extends Table {
  @override
  String get tableName => 'kk_tags';

  TextColumn get noKk => text().named('no_kk').customConstraint(
        'NOT NULL REFERENCES kartu_keluarga(no_kk) ON UPDATE CASCADE ON DELETE CASCADE',
      )();
  IntColumn get tagId => integer()
      .named('tag_id')
      .customConstraint('NOT NULL REFERENCES tags(id) ON DELETE CASCADE')();

  @override
  Set<Column<Object>> get primaryKey => {noKk, tagId};
}

/// 7. Tabel Template Surat Word (.docx) — dipersiapkan sejak Fase 1 agar skema final stabil.
@DataClassName('DocxTemplateRow')
class DocxTemplatesTable extends Table {
  @override
  String get tableName => 'docx_templates';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get namaTemplate => text().named('nama_template')();
  TextColumn get kategori => text().withDefault(const Constant('umum'))();
  TextColumn get filePath => text().named('file_path')();
  TextColumn get placeholdersJson =>
      text().named('placeholders_json').withDefault(const Constant('[]'))();
  TextColumn get updatedAt =>
      text().named('updated_at').withDefault(const CustomExpression<String>('CURRENT_TIMESTAMP'))();

  @override
  List<String> get customConstraints => [
        "CHECK (kategori IN ('umum', 'domisili', 'kematian'))",
      ];
}

/// 8. Tabel Buku Register Surat Keluar — dipersiapkan sejak Fase 1 agar skema final stabil.
@DataClassName('LogSuratRow')
class LogSuratTable extends Table {
  @override
  String get tableName => 'log_surat';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get nomorSurat => text().named('nomor_surat')();
  IntColumn get noUrut => integer().named('no_urut')();
  IntColumn get tahunBuku => integer().named('tahun_buku')();
  IntColumn get templateId => integer()
      .named('template_id')
      .nullable()
      .customConstraint(
        'NULL REFERENCES docx_templates(id) ON DELETE SET NULL',
      )();
  TextColumn get namaJenisSurat => text().named('nama_jenis_surat')();
  IntColumn get wargaId => integer()
      .named('warga_id')
      .nullable()
      .customConstraint('NULL REFERENCES warga(id) ON DELETE SET NULL')();
  TextColumn get namaWargaSnapshot => text().named('nama_warga_snapshot')();
  TextColumn get nikWargaSnapshot =>
      text().named('nik_warga_snapshot').withDefault(const Constant(''))();
  TextColumn get keperluan => text().withDefault(const Constant(''))();
  TextColumn get tanggalTerbit => text().named('tanggal_terbit')();
  TextColumn get createdAt =>
      text().named('created_at').withDefault(const CustomExpression<String>('CURRENT_TIMESTAMP'))();
}

/// 9. Tabel Master Objek Pajak PBB (Skema v2 — Modul Opsional Distribusi SPPT).
@DataClassName('ObjekPbbRow')
class ObjekPbbTable extends Table {
  @override
  String get tableName => 'objek_pbb';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get nop => text().unique().withLength(min: 18, max: 18)();
  TextColumn get nib => text().withDefault(const Constant(''))();
  TextColumn get alamatObjek =>
      text().named('alamat_objek').withDefault(const Constant(''))();
  TextColumn get rt => text().withDefault(const Constant(''))();
  TextColumn get rw => text().withDefault(const Constant(''))();
  RealColumn get luasTanah =>
      real().named('luas_tanah').withDefault(const Constant(0.0))();
  RealColumn get luasBangunan =>
      real().named('luas_bangunan').withDefault(const Constant(0.0))();
  TextColumn get jenisTanah =>
      text().named('jenis_tanah').withDefault(const Constant('Pekarangan'))();

  IntColumn get pemilikWargaId => integer()
      .named('pemilik_warga_id')
      .nullable()
      .customConstraint('NULL REFERENCES warga(id) ON DELETE SET NULL')();
  TextColumn get namaPemilik =>
      text().named('nama_pemilik').withDefault(const Constant(''))();
  TextColumn get alamatPemilik =>
      text().named('alamat_pemilik').withDefault(const Constant(''))();

  IntColumn get penerimaWargaId => integer()
      .named('penerima_warga_id')
      .nullable()
      .customConstraint('NULL REFERENCES warga(id) ON DELETE SET NULL')();
  TextColumn get namaPenerima =>
      text().named('nama_penerima').withDefault(const Constant(''))();
  TextColumn get alamatPenerima =>
      text().named('alamat_penerima').withDefault(const Constant(''))();
  TextColumn get noTeleponPenerima =>
      text().named('no_telepon_penerima').withDefault(const Constant(''))();

  TextColumn get statusObjek =>
      text().named('status_objek').withDefault(const Constant('aktif'))();
  TextColumn get indukNop => text().named('induk_nop').nullable()();
  TextColumn get catatan => text().withDefault(const Constant(''))();
  TextColumn get createdAt =>
      text().named('created_at').withDefault(const CustomExpression<String>('CURRENT_TIMESTAMP'))();
  TextColumn get updatedAt =>
      text().named('updated_at').withDefault(const CustomExpression<String>('CURRENT_TIMESTAMP'))();

  @override
  List<String> get customConstraints => [
        "CHECK (length(nop) = 18)",
        "CHECK (status_objek IN ('aktif', 'dipecah', 'nonaktif'))",
      ];
}

/// 10. Tabel Riwayat Distribusi SPPT PBB Multi-Tahun (Skema v2).
@DataClassName('SpptTahunanRow')
class SpptTahunanTable extends Table {
  @override
  String get tableName => 'sppt_tahunan';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get objekId => integer()
      .named('objek_id')
      .customConstraint('NOT NULL REFERENCES objek_pbb(id) ON DELETE CASCADE')();
  IntColumn get tahunPajak => integer().named('tahun_pajak')();
  TextColumn get statusDistribusi =>
      text().named('status_distribusi').withDefault(const Constant('belum'))();
  TextColumn get tanggalDibagikan =>
      text().named('tanggal_dibagikan').nullable()();
  TextColumn get diterimaOleh =>
      text().named('diterima_oleh').withDefault(const Constant(''))();
  TextColumn get keterangan => text().withDefault(const Constant(''))();
  TextColumn get updatedAt =>
      text().named('updated_at').withDefault(const CustomExpression<String>('CURRENT_TIMESTAMP'))();

  @override
  List<String> get customConstraints => [
        "CHECK (status_distribusi IN ('belum', 'dibagikan', 'dititipkan', 'bermasalah'))",
        "UNIQUE (objek_id, tahun_pajak)",
      ];
}
