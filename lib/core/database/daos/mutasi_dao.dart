import 'dart:convert';

import 'package:drift/drift.dart';

import '../../constants/dukcapil_constants.dart';
import '../app_database.dart';
import '../tables.dart';

part 'mutasi_dao.g.dart';

/// Hasil pencatatan mutasi, termasuk sinyal Suksesi Kepala Keluarga.
class MutasiResult {
  const MutasiResult({
    required this.mutasiId,
    required this.needsNewHeadOfFamily,
    this.affectedNoKk,
    this.candidateNewHeads = const [],
  });

  final int mutasiId;
  final bool needsNewHeadOfFamily;
  final String? affectedNoKk;
  final List<WargaRow> candidateNewHeads;
}

/// Baris riwayat untuk halaman Buku Mutasi Bulanan.
class BukuMutasiItemDto {
  const BukuMutasiItemDto({
    required this.log,
    required this.namaWarga,
    required this.nik,
    required this.jenisKelamin,
    required this.noKk,
  });

  final LogMutasiRow log;
  final String namaWarga;
  final String nik;
  final String jenisKelamin;
  final String? noKk;

  String get shortBadgeLabel {
    return switch (log.jenisMutasi) {
      JenisMutasi.lahir => '+ Lahir',
      JenisMutasi.masuk => '+ Masuk',
      JenisMutasi.merantau => 'Rantau',
      JenisMutasi.kembaliDomisili => '+ Kembali',
      JenisMutasi.alihKtp => 'Alih KTP',
      JenisMutasi.pindahKeluar => '− Pindah',
      JenisMutasi.meninggal => 'Wafat',
      _ => log.jenisMutasi,
    };
  }
}

/// Ringkasan angka mutasi per periode (bulan/tahun).
class BukuMutasiSummaryDto {
  const BukuMutasiSummaryDto({
    required this.lahir,
    required this.masuk,
    required this.merantau,
    required this.kembaliDomisili,
    required this.alihKtp,
    required this.pindahKeluar,
    required this.meninggal,
  });

  final int lahir;
  final int masuk;
  final int merantau;
  final int kembaliDomisili;
  final int alihKtp;
  final int pindahKeluar;
  final int meninggal;

  int get totalMasuk => lahir + masuk + kembaliDomisili;
  int get totalKeluar => pindahKeluar + meninggal + merantau;
  int get totalSemua =>
      lahir + masuk + merantau + kembaliDomisili + alihKtp + pindahKeluar + meninggal;

  static const empty = BukuMutasiSummaryDto(
    lahir: 0,
    masuk: 0,
    merantau: 0,
    kembaliDomisili: 0,
    alihKtp: 0,
    pindahKeluar: 0,
    meninggal: 0,
  );
}

@DriftAccessor(tables: [LogMutasiTable, WargaTable, KartuKeluargaTable])
class MutasiDao extends DatabaseAccessor<AppDatabase> with _$MutasiDaoMixin {
  MutasiDao(super.attachedDatabase);

  /// Mencatat kejadian mutasi untuk 1 warga, menyimpan `snapshot_sebelum` untuk Undo,
  /// memperbarui matriks status warga secara atomik, dan mendeteksi kebutuhan
  /// Suksesi Kepala Keluarga.
  Future<MutasiResult> catatMutasiWarga({
    required int wargaId,
    required String jenisMutasi,
    required String tanggalMutasi,
    String alamatTerkait = '',
    String keterangan = '',
    String? jamMeninggal,
    String? tempatMeninggal,
    String? metodePemakaman,
    String? tanggalPemakaman,
    String? jamPemakaman,
    String? tempatPemakaman,
  }) {
    return transaction(() async {
      final current = await (select(wargaTable)
            ..where((t) => t.id.equals(wargaId)))
          .getSingle();

      final snapshot = <String, dynamic>{
        'status_ktp': current.statusKtp,
        'status_domisili': current.statusDomisili,
        'jenis_hunian': current.jenisHunian,
        'status_aktif': current.statusAktif,
        'alamat_luar': current.alamatLuar,
        'hubungan_keluarga': current.hubunganKeluarga,
      };

      var nextKtp = current.statusKtp;
      var nextDomisili = current.statusDomisili;
      var nextHunian = current.jenisHunian;
      var nextAktif = current.statusAktif;
      var nextAlamatLuar = current.alamatLuar;

      switch (jenisMutasi) {
        case JenisMutasi.merantau:
          nextAktif = StatusAktif.aktif;
          nextDomisili = StatusDomisili.nonDomisili;
          if (alamatTerkait.trim().isNotEmpty) {
            nextAlamatLuar = alamatTerkait.trim();
          }
          break;
        case JenisMutasi.kembaliDomisili:
          nextAktif = StatusAktif.aktif;
          nextDomisili = StatusDomisili.domisili;
          break;
        case JenisMutasi.alihKtp:
          nextAktif = StatusAktif.aktif;
          nextKtp = StatusKtp.setempat;
          nextDomisili = StatusDomisili.domisili;
          nextHunian = JenisHunian.tetap;
          break;
        case JenisMutasi.pindahKeluar:
          nextAktif = StatusAktif.pindah;
          nextDomisili = StatusDomisili.nonDomisili;
          if (alamatTerkait.trim().isNotEmpty) {
            nextAlamatLuar = alamatTerkait.trim();
          }
          break;
        case JenisMutasi.meninggal:
          nextAktif = StatusAktif.meninggal;
          nextDomisili = StatusDomisili.nonDomisili;
          break;
        case JenisMutasi.lahir:
        case JenisMutasi.masuk:
          nextAktif = StatusAktif.aktif;
          nextDomisili = StatusDomisili.domisili;
          break;
      }

      final mutasiId = await into(logMutasiTable).insert(
        LogMutasiTableCompanion.insert(
          wargaId: wargaId,
          jenisMutasi: jenisMutasi,
          tanggalMutasi: tanggalMutasi,
          alamatTerkait: Value(alamatTerkait.trim()),
          keterangan: Value(keterangan.trim()),
          jamMeninggal: Value(jamMeninggal),
          tempatMeninggal: Value(tempatMeninggal),
          metodePemakaman: Value(metodePemakaman),
          tanggalPemakaman: Value(tanggalPemakaman),
          jamPemakaman: Value(jamPemakaman),
          tempatPemakaman: Value(tempatPemakaman),
          snapshotSebelum: Value(jsonEncode(snapshot)),
        ),
      );

      await (update(wargaTable)..where((t) => t.id.equals(wargaId))).write(
        WargaTableCompanion(
          statusKtp: Value(nextKtp),
          statusDomisili: Value(nextDomisili),
          jenisHunian: Value(nextHunian),
          statusAktif: Value(nextAktif),
          alamatLuar: Value(nextAlamatLuar),
          updatedAt: Value(DateTime.now().toIso8601String()),
        ),
      );

      // Cek apakah terjadi kekosongan Kepala Keluarga di KK yang bersangkutan
      final leavesActivePool = jenisMutasi == JenisMutasi.pindahKeluar ||
          jenisMutasi == JenisMutasi.meninggal;
      if (leavesActivePool &&
          current.hubunganKeluarga == 'Kepala Keluarga' &&
          current.noKk != null &&
          current.noKk!.isNotEmpty) {
        final candidates = await (select(wargaTable)
              ..where(
                (t) =>
                    t.noKk.equals(current.noKk!) &
                    t.statusAktif.equals(StatusAktif.aktif) &
                    t.id.isNotValue(wargaId),
              )
              ..orderBy([(t) => OrderingTerm.asc(t.tanggalLahir)]))
            .get();

        if (candidates.isNotEmpty) {
          return MutasiResult(
            mutasiId: mutasiId,
            needsNewHeadOfFamily: true,
            affectedNoKk: current.noKk,
            candidateNewHeads: candidates,
          );
        }
      }

      return MutasiResult(
        mutasiId: mutasiId,
        needsNewHeadOfFamily: false,
      );
    });
  }

  /// Memperbarui detail kejadian kematian & pemakaman pada baris `log_mutasi` yang sudah ada.
  Future<void> updateDetailKematian({
    required int mutasiId,
    required String tanggalMutasi,
    String? jamMeninggal,
    String? tempatMeninggal,
    String? metodePemakaman,
    String? tanggalPemakaman,
    String? jamPemakaman,
    String? tempatPemakaman,
    String keterangan = '',
  }) {
    return (update(logMutasiTable)..where((t) => t.id.equals(mutasiId))).write(
      LogMutasiTableCompanion(
        tanggalMutasi: Value(tanggalMutasi),
        jamMeninggal: Value(jamMeninggal),
        tempatMeninggal: Value(tempatMeninggal),
        metodePemakaman: Value(metodePemakaman),
        tanggalPemakaman: Value(tanggalPemakaman),
        jamPemakaman: Value(jamPemakaman),
        tempatPemakaman: Value(tempatPemakaman),
        keterangan: Value(keterangan.trim()),
      ),
    );
  }

  /// Menetapkan Kepala Keluarga baru (misalnya setelah suksesi).
  Future<void> tunjukKepalaKeluargaBaru({required int newHeadWargaId}) {
    return (update(wargaTable)..where((t) => t.id.equals(newHeadWargaId)))
        .write(
      WargaTableCompanion(
        hubunganKeluarga: const Value('Kepala Keluarga'),
        updatedAt: Value(DateTime.now().toIso8601String()),
      ),
    );
  }

  /// Memindahkan seluruh anggota aktif dalam 1 KK sekaligus dalam satu transaksi.
  Future<int> mutasiPindahSatuKk({
    required String noKk,
    required String tanggalMutasi,
    required String alamatTujuan,
    String keterangan = '',
  }) {
    return transaction(() async {
      final activeMembers = await (select(wargaTable)
            ..where(
              (t) =>
                  t.noKk.equals(noKk) & t.statusAktif.equals(StatusAktif.aktif),
            ))
          .get();

      final nowIso = DateTime.now().toIso8601String();
      for (final member in activeMembers) {
        final snapshot = jsonEncode({
          'status_ktp': member.statusKtp,
          'status_domisili': member.statusDomisili,
          'jenis_hunian': member.jenisHunian,
          'status_aktif': member.statusAktif,
          'alamat_luar': member.alamatLuar,
          'hubungan_keluarga': member.hubunganKeluarga,
        });

        await into(logMutasiTable).insert(
          LogMutasiTableCompanion.insert(
            wargaId: member.id,
            jenisMutasi: JenisMutasi.pindahKeluar,
            tanggalMutasi: tanggalMutasi,
            alamatTerkait: Value(alamatTujuan.trim()),
            keterangan: Value(
              keterangan.trim().isEmpty
                  ? 'Pindah bersama 1 KK'
                  : keterangan.trim(),
            ),
            snapshotSebelum: Value(snapshot),
          ),
        );

        await (update(wargaTable)..where((t) => t.id.equals(member.id))).write(
          WargaTableCompanion(
            statusAktif: const Value(StatusAktif.pindah),
            statusDomisili: const Value(StatusDomisili.nonDomisili),
            alamatLuar: Value(
              alamatTujuan.trim().isNotEmpty
                  ? alamatTujuan.trim()
                  : member.alamatLuar,
            ),
            updatedAt: Value(nowIso),
          ),
        );
      }

      return activeMembers.length;
    });
  }

  /// Membatalkan mutasi terakhir seorang warga dengan memulihkan status persis
  /// dari `snapshot_sebelum` pada `log_mutasi`.
  Future<bool> undoLastMutasi(int wargaId) {
    return transaction(() async {
      final lastLog = await (select(logMutasiTable)
            ..where((t) => t.wargaId.equals(wargaId))
            ..orderBy([(t) => OrderingTerm.desc(t.id)])
            ..limit(1))
          .getSingleOrNull();

      if (lastLog == null) return false;

      Map<String, dynamic> snapshot;
      try {
        snapshot = jsonDecode(lastLog.snapshotSebelum) as Map<String, dynamic>;
      } catch (_) {
        snapshot = const {};
      }

      if (snapshot.isEmpty) {
        return false;
      }

      await (update(wargaTable)..where((t) => t.id.equals(wargaId))).write(
        WargaTableCompanion(
          statusKtp: snapshot['status_ktp'] is String
              ? Value(snapshot['status_ktp'] as String)
              : const Value.absent(),
          statusDomisili: snapshot['status_domisili'] is String
              ? Value(snapshot['status_domisili'] as String)
              : const Value.absent(),
          jenisHunian: snapshot['jenis_hunian'] is String
              ? Value(snapshot['jenis_hunian'] as String)
              : const Value.absent(),
          statusAktif: snapshot['status_aktif'] is String
              ? Value(snapshot['status_aktif'] as String)
              : const Value.absent(),
          alamatLuar: snapshot['alamat_luar'] is String
              ? Value(snapshot['alamat_luar'] as String)
              : const Value.absent(),
          hubunganKeluarga: snapshot['hubungan_keluarga'] is String
              ? Value(snapshot['hubungan_keluarga'] as String)
              : const Value.absent(),
          updatedAt: Value(DateTime.now().toIso8601String()),
        ),
      );

      await (delete(logMutasiTable)..where((t) => t.id.equals(lastLog.id)))
          .go();
      return true;
    });
  }

  /// Stream daftar kejadian Buku Mutasi berdasarkan Tahun (& opsional Bulan).
  Stream<List<BukuMutasiItemDto>> watchBukuMutasi({
    required int year,
    int? month,
    String? jenisMutasiFilter,
  }) {
    final prefix = month != null
        ? '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}%'
        : '${year.toString().padLeft(4, '0')}-%';

    final whereParts = <String>['m.tanggal_mutasi LIKE ?'];
    final variables = <Variable<Object>>[Variable.withString(prefix)];

    if (jenisMutasiFilter != null && jenisMutasiFilter.isNotEmpty) {
      whereParts.add('m.jenis_mutasi = ?');
      variables.add(Variable.withString(jenisMutasiFilter));
    }

    final sql = '''
      SELECT
        m.*,
        w.nama AS warga_nama,
        w.nik AS warga_nik,
        w.jenis_kelamin AS warga_jk,
        w.no_kk AS warga_no_kk
      FROM log_mutasi m
      INNER JOIN warga w ON w.id = m.warga_id
      WHERE ${whereParts.join(' AND ')}
      ORDER BY m.tanggal_mutasi DESC, m.id DESC
    ''';

    return customSelect(
      sql,
      variables: variables,
      readsFrom: {logMutasiTable, wargaTable},
    ).watch().map((rows) {
      return rows.map((r) {
        final log = logMutasiTable.map(r.data);
        return BukuMutasiItemDto(
          log: log,
          namaWarga: r.read<String>('warga_nama'),
          nik: r.read<String>('warga_nik'),
          jenisKelamin: r.read<String>('warga_jk'),
          noKk: r.readNullable<String>('warga_no_kk'),
        );
      }).toList();
    });
  }

  /// Ringkasan hitungan mutasi per kategori pada periode terpilih.
  Stream<BukuMutasiSummaryDto> watchBukuMutasiSummary({
    required int year,
    int? month,
  }) {
    final prefix = month != null
        ? '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}%'
        : '${year.toString().padLeft(4, '0')}-%';

    final sql = '''
      SELECT
        COALESCE(SUM(CASE WHEN jenis_mutasi = 'lahir' THEN 1 ELSE 0 END), 0) AS lahir,
        COALESCE(SUM(CASE WHEN jenis_mutasi = 'masuk' THEN 1 ELSE 0 END), 0) AS masuk,
        COALESCE(SUM(CASE WHEN jenis_mutasi = 'merantau' THEN 1 ELSE 0 END), 0) AS merantau,
        COALESCE(SUM(CASE WHEN jenis_mutasi = 'kembali_domisili' THEN 1 ELSE 0 END), 0) AS kembali_domisili,
        COALESCE(SUM(CASE WHEN jenis_mutasi = 'alih_ktp' THEN 1 ELSE 0 END), 0) AS alih_ktp,
        COALESCE(SUM(CASE WHEN jenis_mutasi = 'pindah_keluar' THEN 1 ELSE 0 END), 0) AS pindah_keluar,
        COALESCE(SUM(CASE WHEN jenis_mutasi = 'meninggal' THEN 1 ELSE 0 END), 0) AS meninggal
      FROM log_mutasi
      WHERE tanggal_mutasi LIKE ?
    ''';

    return customSelect(
      sql,
      variables: [Variable.withString(prefix)],
      readsFrom: {logMutasiTable},
    ).watchSingle().map((r) {
      return BukuMutasiSummaryDto(
        lahir: r.read<int>('lahir'),
        masuk: r.read<int>('masuk'),
        merantau: r.read<int>('merantau'),
        kembaliDomisili: r.read<int>('kembali_domisili'),
        alihKtp: r.read<int>('alih_ktp'),
        pindahKeluar: r.read<int>('pindah_keluar'),
        meninggal: r.read<int>('meninggal'),
      );
    });
  }
}
