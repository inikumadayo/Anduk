import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'daos/kk_dao.dart';
import 'daos/mutasi_dao.dart';
import 'daos/pbb_dao.dart';
import 'daos/statistik_dao.dart';
import 'daos/surat_dao.dart';
import 'daos/tag_dao.dart';
import 'daos/warga_dao.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    KartuKeluargaTable,
    WargaTable,
    LogMutasiTable,
    TagsTable,
    WargaTagsTable,
    KkTagsTable,
    DocxTemplatesTable,
    LogSuratTable,
    ObjekPbbTable,
    SpptTahunanTable,
  ],
  daos: [
    WargaDao,
    KkDao,
    MutasiDao,
    TagDao,
    StatistikDao,
    SuratDao,
    PbbDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Konstruktor untuk pengujian unit & integrasi (in-memory SQLite).
  AppDatabase.forTesting(super.e);

  /// Membuka database SQLCipher terenkripsi (AES-256 at-rest) pada background isolate.
  /// Library native `sqlcipher` dibundel otomatis oleh hook `package:sqlite3` 3.x.
  static Future<AppDatabase> openEncrypted(String hexKey256) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final dbFile = File(p.join(docsDir.path, 'anduk_v1.db'));

    final executor = NativeDatabase.createInBackground(
      dbFile,
      setup: (rawDb) {
        if (hexKey256.isNotEmpty) {
          rawDb.execute("PRAGMA key = \"x'$hexKey256'\";");
          rawDb.execute('PRAGMA cipher_memory_security = OFF;');
        }
        rawDb.execute('PRAGMA foreign_keys = ON;');
        rawDb.execute('PRAGMA journal_mode = WAL;');
        rawDb.execute('PRAGMA synchronous = NORMAL;');
        rawDb.execute('PRAGMA temp_store = MEMORY;');
        rawDb.execute('PRAGMA cache_size = -8000;');
      },
    );

    return AppDatabase(executor);
  }

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _createIndexesViewsAndFts();
          await _createPbbIndexesViewAndFts();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(objekPbbTable);
            await m.createTable(spptTahunanTable);
            await _createPbbIndexesViewAndFts();
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON;');
        },
      );

  Future<void> _createIndexesViewsAndFts() async {
    // Composite & Covering Indexes
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_kk_jenis_rtrw ON kartu_keluarga(jenis_kk, rt, rw);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_warga_klasifikasi ON warga(status_aktif, status_ktp, status_domisili, tanggal_lahir);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_warga_nokk_aktif ON warga(no_kk, status_aktif);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_warga_nama ON warga(nama COLLATE NOCASE);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_warga_hunian ON warga(status_aktif, jenis_hunian);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_mutasi_periode ON log_mutasi(tanggal_mutasi, jenis_mutasi);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_mutasi_warga ON log_mutasi(warga_id, id DESC);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_surat_periode ON log_surat(tahun_buku, no_urut DESC);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_surat_tanggal ON log_surat(tanggal_terbit DESC);',
    );

    // View Terpadu Warga + Resolusi Alamat Domisili Efektif
    await customStatement('''
      CREATE VIEW IF NOT EXISTS vw_warga_lengkap AS
      SELECT
        w.*,
        COALESCE(kk.alamat, w.domisili_alamat) AS alamat_efektif,
        COALESCE(kk.rt, w.domisili_rt) AS rt_efektif,
        COALESCE(kk.rw, w.domisili_rw) AS rw_efektif,
        COALESCE(kk.kelurahan, '') AS kelurahan_efektif,
        COALESCE(kk.kecamatan, '') AS kecamatan_efektif,
        COALESCE(kk.kabupaten, '') AS kabupaten_efektif,
        COALESCE(kk.provinsi, '') AS provinsi_efektif
      FROM warga w
      LEFT JOIN kartu_keluarga kk ON w.no_kk = kk.no_kk;
    ''');

    // FTS5 Virtual Table untuk pencarian instan (< 5 ms)
    await customStatement('''
      CREATE VIRTUAL TABLE IF NOT EXISTS warga_fts USING fts5(
        nik,
        no_kk,
        nama,
        alamat_luar,
        pekerjaan,
        content='warga',
        content_rowid='id'
      );
    ''');

    // Trigger sinkronisasi FTS5 otomatis
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS warga_fts_ai AFTER INSERT ON warga BEGIN
        INSERT INTO warga_fts(rowid, nik, no_kk, nama, alamat_luar, pekerjaan)
        VALUES (new.id, new.nik, COALESCE(new.no_kk, ''), new.nama, new.alamat_luar, new.pekerjaan);
      END;
    ''');

    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS warga_fts_ad AFTER DELETE ON warga BEGIN
        INSERT INTO warga_fts(warga_fts, rowid, nik, no_kk, nama, alamat_luar, pekerjaan)
        VALUES ('delete', old.id, old.nik, COALESCE(old.no_kk, ''), old.nama, old.alamat_luar, old.pekerjaan);
      END;
    ''');

    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS warga_fts_au AFTER UPDATE ON warga BEGIN
        INSERT INTO warga_fts(warga_fts, rowid, nik, no_kk, nama, alamat_luar, pekerjaan)
        VALUES ('delete', old.id, old.nik, COALESCE(old.no_kk, ''), old.nama, old.alamat_luar, old.pekerjaan);
        INSERT INTO warga_fts(rowid, nik, no_kk, nama, alamat_luar, pekerjaan)
        VALUES (new.id, new.nik, COALESCE(new.no_kk, ''), new.nama, new.alamat_luar, new.pekerjaan);
      END;
    ''');
  }

  /// Indeks, View resolusi kontak penerima, & FTS5 untuk Modul PBB (Skema v2).
  Future<void> _createPbbIndexesViewAndFts() async {
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_objek_pbb_status_rtrw ON objek_pbb(status_objek, rw, rt);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_objek_pbb_penerima ON objek_pbb(penerima_warga_id, nama_penerima COLLATE NOCASE);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_objek_pbb_induk ON objek_pbb(induk_nop);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_sppt_tahun_status ON sppt_tahunan(tahun_pajak, status_distribusi);',
    );

    await customStatement('''
      CREATE VIEW IF NOT EXISTS vw_sppt_lengkap AS
      SELECT
        s.id AS sppt_id,
        s.tahun_pajak,
        s.status_distribusi,
        s.tanggal_dibagikan,
        s.diterima_oleh,
        s.keterangan,
        s.updated_at AS sppt_updated_at,
        o.*,
        COALESCE(NULLIF(wp.nama, ''), o.nama_penerima) AS nama_penerima_efektif,
        COALESCE(NULLIF(wp.no_telepon, ''), o.no_telepon_penerima) AS wa_penerima_efektif,
        COALESCE(NULLIF(wo.nama, ''), o.nama_pemilik) AS nama_pemilik_efektif
      FROM sppt_tahunan s
      INNER JOIN objek_pbb o ON o.id = s.objek_id
      LEFT JOIN warga wp ON wp.id = o.penerima_warga_id
      LEFT JOIN warga wo ON wo.id = o.pemilik_warga_id;
    ''');

    await customStatement('''
      CREATE VIRTUAL TABLE IF NOT EXISTS pbb_fts USING fts5(
        nop,
        nib,
        alamat_objek,
        nama_pemilik,
        nama_penerima,
        content='objek_pbb',
        content_rowid='id'
      );
    ''');

    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS pbb_fts_ai AFTER INSERT ON objek_pbb BEGIN
        INSERT INTO pbb_fts(rowid, nop, nib, alamat_objek, nama_pemilik, nama_penerima)
        VALUES (new.id, new.nop, new.nib, new.alamat_objek, new.nama_pemilik, new.nama_penerima);
      END;
    ''');

    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS pbb_fts_ad AFTER DELETE ON objek_pbb BEGIN
        INSERT INTO pbb_fts(pbb_fts, rowid, nop, nib, alamat_objek, nama_pemilik, nama_penerima)
        VALUES ('delete', old.id, old.nop, old.nib, old.alamat_objek, old.nama_pemilik, old.nama_penerima);
      END;
    ''');

    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS pbb_fts_au AFTER UPDATE ON objek_pbb BEGIN
        INSERT INTO pbb_fts(pbb_fts, rowid, nop, nib, alamat_objek, nama_pemilik, nama_penerima)
        VALUES ('delete', old.id, old.nop, old.nib, old.alamat_objek, old.nama_pemilik, old.nama_penerima);
        INSERT INTO pbb_fts(rowid, nop, nib, alamat_objek, nama_pemilik, nama_penerima)
        VALUES (new.id, new.nop, new.nib, new.alamat_objek, new.nama_pemilik, new.nama_penerima);
      END;
    ''');
  }
}
