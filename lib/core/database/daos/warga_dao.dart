import 'package:drift/drift.dart';

import '../../constants/dukcapil_constants.dart';
import '../../models/report_models.dart';
import '../../models/warga_filter_spec.dart';
import '../../services/preferences_service.dart';
import '../../utils/age_calculator.dart';
import '../../utils/data_normalizer.dart';
import '../app_database.dart';
import '../tables.dart';

part 'warga_dao.g.dart';

/// Preset klasifikasi 1-tap pada halaman daftar warga.
enum WargaPresetFilter {
  domisili,
  ktpSetempat,
  pendatang,
  rantau,
  pindah,
  meninggal,
  semua,
}

/// Pilihan nilai dinamis yang tersedia di database untuk pengisi chip filter (RT, RW, Pekerjaan).
class FilterOptionsDto {
  const FilterOptionsDto({
    required this.rtOptions,
    required this.rwOptions,
    required this.pekerjaanOptions,
  });

  final List<String> rtOptions;
  final List<String> rwOptions;
  final List<String> pekerjaanOptions;

  static const empty = FilterOptionsDto(
    rtOptions: [],
    rwOptions: [],
    pekerjaanOptions: [],
  );
}

/// DTO proyeksi ringan untuk baris daftar 2-baris (`itemExtent: 72.0`).
class WargaListItemDto {
  const WargaListItemDto({
    required this.id,
    required this.nik,
    required this.noKk,
    required this.nama,
    required this.jenisKelamin,
    required this.tanggalLahir,
    required this.alamatEfektif,
    required this.rtEfektif,
    required this.rwEfektif,
    required this.statusKtp,
    required this.statusDomisili,
    required this.jenisHunian,
    required this.statusAktif,
    required this.hubunganKeluarga,
  });

  final int id;
  final String nik;
  final String? noKk;
  final String nama;
  final String jenisKelamin;
  final String tanggalLahir;
  final String alamatEfektif;
  final String rtEfektif;
  final String rwEfektif;
  final String statusKtp;
  final String statusDomisili;
  final String jenisHunian;
  final String statusAktif;
  final String hubunganKeluarga;

  /// Badge pengecualian saja (tidak menampilkan badge `[Tetap]` agar daftar tetap tenang).
  String? get exceptionBadge {
    if (statusAktif == StatusAktif.meninggal) return 'Wafat';
    if (statusAktif == StatusAktif.pindah) return 'Pindah';
    if (statusDomisili == StatusDomisili.nonDomisili) return 'Rantau';
    if (jenisHunian == JenisHunian.kos) return 'Kos';
    if (jenisHunian == JenisHunian.kontrak) return 'Kontrak';
    if (jenisHunian == JenisHunian.menumpang) return 'Menumpang';
    return null;
  }

  bool get isExceptionDanger =>
      statusAktif == StatusAktif.meninggal || statusAktif == StatusAktif.pindah;

  String get rtRwLabel {
    if (rtEfektif.isEmpty && rwEfektif.isEmpty) return 'RT/RW belum diisi';
    final rt = rtEfektif.isEmpty ? '-' : rtEfektif;
    final rw = rwEfektif.isEmpty ? '-' : rwEfektif;
    return 'RT $rt/$rw';
  }
}

/// DTO lengkap untuk halaman Profil Warga.
class WargaDetailDto {
  const WargaDetailDto({
    required this.warga,
    required this.kartuKeluarga,
    required this.alamatEfektif,
    required this.rtEfektif,
    required this.rwEfektif,
    required this.kelurahanEfektif,
    required this.kecamatanEfektif,
    required this.kabupatenEfektif,
    required this.provinsiEfektif,
    required this.tags,
    required this.mutasiHistory,
  });

  final WargaRow warga;
  final KartuKeluargaRow? kartuKeluarga;
  final String alamatEfektif;
  final String rtEfektif;
  final String rwEfektif;
  final String kelurahanEfektif;
  final String kecamatanEfektif;
  final String kabupatenEfektif;
  final String provinsiEfektif;
  final List<TagRow> tags;
  final List<LogMutasiRow> mutasiHistory;
}

/// Ringkasan agregasi tunggal untuk Hero Card & Kartu Audit di Beranda.
class BerandaSummaryDto {
  const BerandaSummaryDto({
    required this.totalScope,
    required this.lakiLaki,
    required this.perempuan,
    required this.totalDomisili,
    required this.totalKtpSetempat,
    required this.totalPendatangAktif,
    required this.totalRantauAktif,
    required this.totalKkTetap,
    required this.totalKkPendatang,
    required this.mutasiMasukBulanIni,
    required this.mutasiKeluarBulanIni,
    required this.kkTanpaKepalaCount,
    this.batasLaporLewatCount = 0,
  });

  final int totalScope;
  final int lakiLaki;
  final int perempuan;
  final int totalDomisili;
  final int totalKtpSetempat;
  final int totalPendatangAktif;
  final int totalRantauAktif;
  final int totalKkTetap;
  final int totalKkPendatang;
  final int mutasiMasukBulanIni;
  final int mutasiKeluarBulanIni;
  final int kkTanpaKepalaCount;
  final int batasLaporLewatCount;

  int get totalKkAktif => totalKkTetap + totalKkPendatang;
  int get totalMutasiBulanIni => mutasiMasukBulanIni + mutasiKeluarBulanIni;

  static const empty = BerandaSummaryDto(
    totalScope: 0,
    lakiLaki: 0,
    perempuan: 0,
    totalDomisili: 0,
    totalKtpSetempat: 0,
    totalPendatangAktif: 0,
    totalRantauAktif: 0,
    totalKkTetap: 0,
    totalKkPendatang: 0,
    mutasiMasukBulanIni: 0,
    mutasiKeluarBulanIni: 0,
    kkTanpaKepalaCount: 0,
  );
}

@DriftAccessor(
  tables: [
    WargaTable,
    KartuKeluargaTable,
    LogMutasiTable,
    TagsTable,
    WargaTagsTable,
  ],
)
class WargaDao extends DatabaseAccessor<AppDatabase> with _$WargaDaoMixin {
  WargaDao(super.attachedDatabase);

  static String presetWhereClause(WargaPresetFilter preset) {
    return switch (preset) {
      WargaPresetFilter.domisili =>
        "v.status_aktif = 'aktif' AND v.status_domisili = 'domisili'",
      WargaPresetFilter.ktpSetempat =>
        "v.status_aktif = 'aktif' AND v.status_ktp = 'setempat'",
      WargaPresetFilter.pendatang =>
        "v.status_aktif = 'aktif' AND v.status_domisili = 'domisili' AND (v.status_ktp = 'luar' OR v.jenis_hunian IN ('kos', 'kontrak'))",
      WargaPresetFilter.rantau =>
        "v.status_aktif = 'aktif' AND v.status_ktp = 'setempat' AND v.status_domisili = 'non_domisili'",
      WargaPresetFilter.pindah => "v.status_aktif = 'pindah'",
      WargaPresetFilter.meninggal => "v.status_aktif = 'meninggal'",
      WargaPresetFilter.semua => '1 = 1',
    };
  }

  String? _buildFtsQuery(String raw) {
    final cleaned = raw
        .trim()
        .replaceAll(RegExp(r'[^a-zA-Z0-9\s]'), ' ')
        .trim();
    if (cleaned.isEmpty) return null;
    final tokens = cleaned.split(RegExp(r'\s+')).where((t) => t.isNotEmpty);
    if (tokens.isEmpty) return null;
    return tokens.map((t) => '"$t"*').join(' AND ');
  }

  void _addInClause(
    String column,
    Set<String> values,
    List<String> whereParts,
    List<Variable<Object>> variables,
  ) {
    if (values.isEmpty) return;
    final sorted = values.toList()..sort();
    final placeholders = List.filled(sorted.length, '?').join(', ');
    whereParts.add('$column IN ($placeholders)');
    for (final v in sorted) {
      variables.add(Variable.withString(v));
    }
  }

  /// Menerjemahkan `WargaFilterSpec` ke klausa `WHERE`, parameter bind, dan `ORDER BY` SQLite.
  ({String whereSql, List<Variable<Object>> variables, String orderBySql})
      _buildFilterSql(
    WargaFilterSpec spec, {
    List<AgeCategoryDef>? ageCategories,
    DateTime? now,
  }) {
    final ref = now ?? DateTime.now();
    final whereParts = <String>[presetWhereClause(spec.klasifikasi)];
    final variables = <Variable<Object>>[];

    // 1. Unified Search (FTS5 + alamat efektif)
    final trimmed = spec.searchQuery.trim();
    if (trimmed.isNotEmpty) {
      final ftsExpr = _buildFtsQuery(trimmed);
      final likePattern = '%$trimmed%';
      if (ftsExpr != null) {
        whereParts.add(
          '(v.id IN (SELECT rowid FROM warga_fts WHERE warga_fts MATCH ?) '
          'OR v.alamat_efektif LIKE ? OR v.rt_efektif LIKE ? OR v.rw_efektif LIKE ?)',
        );
        variables.addAll([
          Variable.withString(ftsExpr),
          Variable.withString(likePattern),
          Variable.withString(likePattern),
          Variable.withString(likePattern),
        ]);
      } else {
        whereParts.add(
          "(v.nama LIKE ? OR v.nik LIKE ? OR COALESCE(v.no_kk, '') LIKE ? OR v.alamat_efektif LIKE ?)",
        );
        variables.addAll([
          Variable.withString(likePattern),
          Variable.withString(likePattern),
          Variable.withString(likePattern),
          Variable.withString(likePattern),
        ]);
      }
    }

    // 2. Jenis Hunian & Wilayah RT/RW
    _addInClause('v.jenis_hunian', spec.jenisHunian, whereParts, variables);
    _addInClause('v.rt_efektif', spec.rtList, whereParts, variables);
    _addInClause('v.rw_efektif', spec.rwList, whereParts, variables);

    // 3. Demografi & Sosial
    _addInClause('v.jenis_kelamin', spec.jenisKelamin, whereParts, variables);
    _addInClause(
      'v.hubungan_keluarga',
      spec.hubunganKeluarga,
      whereParts,
      variables,
    );
    _addInClause(
      'v.status_perkawinan',
      spec.statusPerkawinan,
      whereParts,
      variables,
    );
    _addInClause('v.pendidikan', spec.pendidikan, whereParts, variables);
    _addInClause('v.pekerjaan', spec.pekerjaan, whereParts, variables);
    _addInClause('v.agama', spec.agama, whereParts, variables);
    _addInClause('v.golongan_darah', spec.golonganDarah, whereParts, variables);
    _addInClause(
      'v.kewarganegaraan',
      spec.kewarganegaraan,
      whereParts,
      variables,
    );

    // 4. Filter Usia (kontinu & 100% paritas dengan StatistikDao)
    if (spec.ageCategoryKey != null) {
      final sourceCats = (ageCategories != null && ageCategories.isNotEmpty)
          ? ageCategories
          : AgeCalculator.defaultCategories;
      final cat = sourceCats
              .where((c) => c.key == spec.ageCategoryKey)
              .firstOrNull ??
          AgeCalculator.defaultCategories
              .where((c) => c.key == spec.ageCategoryKey)
              .firstOrNull;
      if (cat != null) {
        final bounds = AgeCalculator.boundsForYearRange(
          minYears: cat.minYears,
          maxYears: cat.maxYears,
          referenceDate: ref,
        );
        whereParts.add('v.tanggal_lahir BETWEEN ? AND ?');
        variables.add(Variable.withString(bounds.earliestIso));
        variables.add(Variable.withString(bounds.latestIso));
      }
    }

    if (spec.wajibKtpOnly) {
      final bounds = AgeCalculator.boundsForYearRange(
        minYears: 17,
        maxYears: null,
        referenceDate: ref,
      );
      whereParts.add('v.tanggal_lahir <= ?');
      variables.add(Variable.withString(bounds.latestIso));
    }

    if (spec.minAgeYears != null || spec.maxAgeYears != null) {
      final bounds = AgeCalculator.boundsForYearRange(
        minYears: spec.minAgeYears ?? 0,
        maxYears: spec.maxAgeYears,
        referenceDate: ref,
      );
      whereParts.add('v.tanggal_lahir BETWEEN ? AND ?');
      variables.add(Variable.withString(bounds.earliestIso));
      variables.add(Variable.withString(bounds.latestIso));
    }

    // 5. Filter Tag Kustom (ATAU vs DAN)
    if (spec.tagIds.isNotEmpty) {
      final sortedTagIds = spec.tagIds.toList()..sort();
      final placeholders = List.filled(sortedTagIds.length, '?').join(', ');
      if (spec.tagMatchMode == TagMatchMode.all && sortedTagIds.length > 1) {
        whereParts.add(
          '(SELECT COUNT(DISTINCT wt.tag_id) FROM warga_tags wt '
          'WHERE wt.warga_id = v.id AND wt.tag_id IN ($placeholders)) = ?',
        );
        for (final id in sortedTagIds) {
          variables.add(Variable.withInt(id));
        }
        variables.add(Variable.withInt(sortedTagIds.length));
      } else {
        whereParts.add(
          'EXISTS (SELECT 1 FROM warga_tags wt '
          'WHERE wt.warga_id = v.id AND wt.tag_id IN ($placeholders))',
        );
        for (final id in sortedTagIds) {
          variables.add(Variable.withInt(id));
        }
      }
    }

    final orderBySql = switch (spec.sortBy) {
      WargaSortOption.namaAsc => 'v.nama COLLATE NOCASE ASC',
      WargaSortOption.namaDesc => 'v.nama COLLATE NOCASE DESC',
      WargaSortOption.umurTermuda =>
        'v.tanggal_lahir DESC, v.nama COLLATE NOCASE ASC',
      WargaSortOption.umurTertua =>
        'v.tanggal_lahir ASC, v.nama COLLATE NOCASE ASC',
      WargaSortOption.rtRwAsc =>
        'v.rw_efektif ASC, v.rt_efektif ASC, v.nama COLLATE NOCASE ASC',
      WargaSortOption.terbaru => 'v.id DESC',
    };

    return (
      whereSql: whereParts.join(' AND '),
      variables: variables,
      orderBySql: orderBySql,
    );
  }

  /// Stream daftar warga ringan dengan mesin filter multi-kriteria lengkap.
  Stream<List<WargaListItemDto>> watchFilteredWarga(
    WargaFilterSpec spec, {
    int limit = 300,
    List<AgeCategoryDef>? ageCategories,
    DateTime? now,
  }) {
    final built = _buildFilterSql(
      spec,
      ageCategories: ageCategories,
      now: now,
    );
    final vars = [...built.variables, Variable.withInt(limit)];

    final sql = '''
      SELECT
        v.id, v.nik, v.no_kk, v.nama, v.jenis_kelamin, v.tanggal_lahir,
        v.alamat_efektif, v.rt_efektif, v.rw_efektif,
        v.status_ktp, v.status_domisili, v.jenis_hunian, v.status_aktif,
        v.hubungan_keluarga
      FROM vw_warga_lengkap v
      WHERE ${built.whereSql}
      ORDER BY ${built.orderBySql}
      LIMIT ?
    ''';

    return customSelect(
      sql,
      variables: vars,
      readsFrom: {wargaTable, kartuKeluargaTable, wargaTagsTable},
    ).watch().map((rows) {
      return rows
          .map(
            (r) => WargaListItemDto(
              id: r.read<int>('id'),
              nik: r.read<String>('nik'),
              noKk: r.readNullable<String>('no_kk'),
              nama: r.read<String>('nama'),
              jenisKelamin: r.read<String>('jenis_kelamin'),
              tanggalLahir: r.read<String>('tanggal_lahir'),
              alamatEfektif: r.read<String>('alamat_efektif'),
              rtEfektif: r.read<String>('rt_efektif'),
              rwEfektif: r.read<String>('rw_efektif'),
              statusKtp: r.read<String>('status_ktp'),
              statusDomisili: r.read<String>('status_domisili'),
              jenisHunian: r.read<String>('jenis_hunian'),
              statusAktif: r.read<String>('status_aktif'),
              hubunganKeluarga: r.read<String>('hubungan_keluarga'),
            ),
          )
          .toList();
    });
  }

  /// Stream jumlah hasil filter secara live (mendukung tombol `Tampilkan (N Warga)`).
  Stream<int> watchFilteredWargaCount(
    WargaFilterSpec spec, {
    List<AgeCategoryDef>? ageCategories,
    DateTime? now,
  }) {
    final built = _buildFilterSql(
      spec,
      ageCategories: ageCategories,
      now: now,
    );
    final sql = '''
      SELECT COUNT(*) AS total
      FROM vw_warga_lengkap v
      WHERE ${built.whereSql}
    ''';

    return customSelect(
      sql,
      variables: built.variables,
      readsFrom: {wargaTable, kartuKeluargaTable, wargaTagsTable},
    ).watchSingle().map((r) => r.read<int>('total'));
  }

  /// Eksekusi hitung satu kali untuk pengujian paritas & benchmark performa.
  Future<int> countFilteredWargaOnce(
    WargaFilterSpec spec, {
    List<AgeCategoryDef>? ageCategories,
    DateTime? now,
  }) async {
    final built = _buildFilterSql(
      spec,
      ageCategories: ageCategories,
      now: now,
    );
    final sql = '''
      SELECT COUNT(*) AS total
      FROM vw_warga_lengkap v
      WHERE ${built.whereSql}
    ''';
    final row = await customSelect(
      sql,
      variables: built.variables,
      readsFrom: {wargaTable, kartuKeluargaTable, wargaTagsTable},
    ).getSingle();
    return row.read<int>('total');
  }

  /// Mengambil seluruh baris lengkap sesuai filter aktif untuk Cetak PDF / Export Excel.
  Future<List<ReportWargaItem>> getFilteredWargaForReport(
    WargaFilterSpec spec, {
    List<AgeCategoryDef>? ageCategories,
    DateTime? now,
  }) async {
    final built = _buildFilterSql(
      spec,
      ageCategories: ageCategories,
      now: now,
    );
    final rows = await customSelect(
      '''
      SELECT * FROM vw_warga_lengkap v
      WHERE ${built.whereSql}
      ORDER BY ${built.orderBySql}
      ''',
      variables: built.variables,
      readsFrom: {wargaTable, kartuKeluargaTable, wargaTagsTable},
    ).get();

    return rows
        .map(
          (r) => ReportWargaItem(
            nik: r.read<String>('nik'),
            noKk: r.readNullable<String>('no_kk') ?? '',
            nama: r.read<String>('nama'),
            jenisKelamin: r.read<String>('jenis_kelamin'),
            tempatLahir: r.read<String>('tempat_lahir'),
            tanggalLahir: r.read<String>('tanggal_lahir'),
            golonganDarah: r.read<String>('golongan_darah'),
            agama: r.read<String>('agama'),
            statusPerkawinan: r.read<String>('status_perkawinan'),
            hubunganKeluarga: r.read<String>('hubungan_keluarga'),
            pendidikan: r.read<String>('pendidikan'),
            pekerjaan: r.read<String>('pekerjaan'),
            kewarganegaraan: r.read<String>('kewarganegaraan'),
            noTelepon: r.read<String>('no_telepon'),
            namaAyah: r.read<String>('nama_ayah'),
            namaIbu: r.read<String>('nama_ibu'),
            statusKtp: r.read<String>('status_ktp'),
            statusDomisili: r.read<String>('status_domisili'),
            jenisHunian: r.read<String>('jenis_hunian'),
            statusAktif: r.read<String>('status_aktif'),
            alamatEfektif: r.read<String>('alamat_efektif'),
            rtEfektif: r.read<String>('rt_efektif'),
            rwEfektif: r.read<String>('rw_efektif'),
            kelurahanEfektif: r.read<String>('kelurahan_efektif'),
            kecamatanEfektif: r.read<String>('kecamatan_efektif'),
            kabupatenEfektif: r.read<String>('kabupaten_efektif'),
            provinsiEfektif: r.read<String>('provinsi_efektif'),
            alamatLuar: r.read<String>('alamat_luar'),
            penanggungJawab: r.read<String>('penanggung_jawab'),
          ),
        )
        .toList();
  }

  /// Mengambil daftar RT, RW, dan Pekerjaan unik yang ada di database untuk pengisi chip filter.
  Stream<FilterOptionsDto> watchAvailableFilterOptions() {
    final trigger = customSelect(
      'SELECT COUNT(*) AS c FROM warga',
      readsFrom: {wargaTable, kartuKeluargaTable},
    );

    return trigger.watch().asyncMap((_) async {
      final rtRows = await customSelect(
        "SELECT DISTINCT rt_efektif AS val FROM vw_warga_lengkap WHERE rt_efektif != '' ORDER BY rt_efektif ASC",
      ).get();
      final rwRows = await customSelect(
        "SELECT DISTINCT rw_efektif AS val FROM vw_warga_lengkap WHERE rw_efektif != '' ORDER BY rw_efektif ASC",
      ).get();
      final kerjaRows = await customSelect(
        "SELECT DISTINCT pekerjaan AS val FROM warga WHERE pekerjaan != '' ORDER BY pekerjaan COLLATE NOCASE ASC",
      ).get();

      return FilterOptionsDto(
        rtOptions: rtRows.map((r) => r.read<String>('val')).toList(),
        rwOptions: rwRows.map((r) => r.read<String>('val')).toList(),
        pekerjaanOptions: kerjaRows.map((r) => r.read<String>('val')).toList(),
      );
    });
  }

  /// Alias ringkas (kompatibel dengan Fase 1).
  Stream<List<WargaListItemDto>> watchWargaList({
    required WargaPresetFilter preset,
    String searchQuery = '',
    int limit = 250,
  }) {
    return watchFilteredWarga(
      WargaFilterSpec(klasifikasi: preset, searchQuery: searchQuery),
      limit: limit,
    );
  }

  /// Alias hitung ringkas (kompatibel dengan Fase 1).
  Stream<int> watchWargaCount({
    required WargaPresetFilter preset,
    String searchQuery = '',
  }) {
    return watchFilteredWargaCount(
      WargaFilterSpec(klasifikasi: preset, searchQuery: searchQuery),
    );
  }

  /// Stream detail lengkap seorang warga beserta KK, Tag, dan Riwayat Mutasi.
  Stream<WargaDetailDto?> watchWargaDetail(int wargaId) {
    final query = customSelect(
      'SELECT * FROM vw_warga_lengkap WHERE id = ? LIMIT 1',
      variables: [Variable.withInt(wargaId)],
      readsFrom: {
        wargaTable,
        kartuKeluargaTable,
        wargaTagsTable,
        tagsTable,
        logMutasiTable,
      },
    );

    return query.watchSingleOrNull().asyncMap((row) async {
      if (row == null) return null;

      final warga = await (select(wargaTable)
            ..where((t) => t.id.equals(wargaId)))
          .getSingleOrNull();
      if (warga == null) return null;

      KartuKeluargaRow? kk;
      if (warga.noKk != null && warga.noKk!.isNotEmpty) {
        kk = await (select(kartuKeluargaTable)
              ..where((t) => t.noKk.equals(warga.noKk!)))
            .getSingleOrNull();
      }

      final tagRows = await (select(tagsTable).join([
        innerJoin(
          wargaTagsTable,
          wargaTagsTable.tagId.equalsExp(tagsTable.id),
        ),
      ])
            ..where(wargaTagsTable.wargaId.equals(wargaId))
            ..orderBy([OrderingTerm.asc(tagsTable.nama)]))
          .map((r) => r.readTable(tagsTable))
          .get();

      final mutasiRows = await (select(logMutasiTable)
            ..where((t) => t.wargaId.equals(wargaId))
            ..orderBy([
              (t) => OrderingTerm.desc(t.tanggalMutasi),
              (t) => OrderingTerm.desc(t.id),
            ]))
          .get();

      return WargaDetailDto(
        warga: warga,
        kartuKeluarga: kk,
        alamatEfektif: row.read<String>('alamat_efektif'),
        rtEfektif: row.read<String>('rt_efektif'),
        rwEfektif: row.read<String>('rw_efektif'),
        kelurahanEfektif: row.read<String>('kelurahan_efektif'),
        kecamatanEfektif: row.read<String>('kecamatan_efektif'),
        kabupatenEfektif: row.read<String>('kabupaten_efektif'),
        provinsiEfektif: row.read<String>('provinsi_efektif'),
        tags: tagRows,
        mutasiHistory: mutasiRows,
      );
    });
  }

  Future<WargaRow?> findByNik(String nik) {
    return (select(wargaTable)..where((t) => t.nik.equals(nik)))
        .getSingleOrNull();
  }

  Future<WargaRow?> findById(int id) {
    return (select(wargaTable)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  /// Menyimpan warga baru secara transaksional:
  /// opsional membuat/memperbarui KK, dan opsional mencatat log mutasi awal (`lahir` / `masuk`).
  Future<int> insertWargaTransactional({
    required WargaTableCompanion warga,
    KartuKeluargaTableCompanion? kartuKeluarga,
    String? initialMutasiJenis,
    String? initialMutasiTanggal,
    String initialMutasiAlamatTerkait = '',
    String initialMutasiKeterangan = '',
  }) {
    return transaction(() async {
      if (kartuKeluarga != null) {
        await into(kartuKeluargaTable).insertOnConflictUpdate(kartuKeluarga);
      }

      final insertedId = await into(wargaTable).insert(warga);

      if (initialMutasiJenis != null &&
          initialMutasiTanggal != null &&
          initialMutasiTanggal.isNotEmpty) {
        await into(logMutasiTable).insert(
          LogMutasiTableCompanion.insert(
            wargaId: insertedId,
            jenisMutasi: initialMutasiJenis,
            tanggalMutasi: initialMutasiTanggal,
            alamatTerkait: Value(initialMutasiAlamatTerkait),
            keterangan: Value(initialMutasiKeterangan),
            snapshotSebelum: const Value('{}'),
          ),
        );
      }

      return insertedId;
    });
  }

  /// Memperbarui data warga (dan opsional upsert KK baru bila pengguna berpindah/menambahkan No. KK).
  Future<void> updateWargaTransactional({
    required int wargaId,
    required WargaTableCompanion warga,
    KartuKeluargaTableCompanion? kartuKeluarga,
  }) {
    return transaction(() async {
      if (kartuKeluarga != null) {
        await into(kartuKeluargaTable).insertOnConflictUpdate(kartuKeluarga);
      }
      await (update(wargaTable)..where((t) => t.id.equals(wargaId))).write(
        warga.copyWith(updatedAt: Value(DateTime.now().toIso8601String())),
      );
    });
  }

  Future<int> deleteWarga(int wargaId) {
    return (delete(wargaTable)..where((t) => t.id.equals(wargaId))).go();
  }

  /// Single-pass SQL aggregation untuk Beranda sesuai Scope (`domisili` vs `ktp`).
  Stream<BerandaSummaryDto> watchBerandaSummary(
    PopulationScope scope, {
    DateTime? now,
  }) {
    final ref = now ?? DateTime.now();
    final monthPrefix =
        '${ref.year.toString().padLeft(4, '0')}-${ref.month.toString().padLeft(2, '0')}%';
    final todayIso = DataNormalizer.toIsoDate(ref);

    final scopeCond = scope == PopulationScope.domisili
        ? "status_aktif = 'aktif' AND status_domisili = 'domisili'"
        : "status_aktif = 'aktif' AND status_ktp = 'setempat'";

    final sql = '''
      SELECT
        COALESCE(SUM(CASE WHEN $scopeCond THEN 1 ELSE 0 END), 0) AS total_scope,
        COALESCE(SUM(CASE WHEN $scopeCond AND jenis_kelamin = 'Laki-laki' THEN 1 ELSE 0 END), 0) AS laki_laki,
        COALESCE(SUM(CASE WHEN $scopeCond AND jenis_kelamin = 'Perempuan' THEN 1 ELSE 0 END), 0) AS perempuan,
        COALESCE(SUM(CASE WHEN status_aktif = 'aktif' AND status_domisili = 'domisili' THEN 1 ELSE 0 END), 0) AS total_domisili,
        COALESCE(SUM(CASE WHEN status_aktif = 'aktif' AND status_ktp = 'setempat' THEN 1 ELSE 0 END), 0) AS total_ktp_setempat,
        COALESCE(SUM(CASE WHEN status_aktif = 'aktif' AND status_domisili = 'domisili' AND (status_ktp = 'luar' OR jenis_hunian IN ('kos', 'kontrak')) THEN 1 ELSE 0 END), 0) AS total_pendatang_aktif,
        COALESCE(SUM(CASE WHEN status_aktif = 'aktif' AND status_ktp = 'setempat' AND status_domisili = 'non_domisili' THEN 1 ELSE 0 END), 0) AS total_rantau_aktif,
        (
          SELECT COUNT(DISTINCT kk.no_kk)
          FROM kartu_keluarga kk
          INNER JOIN warga w2 ON w2.no_kk = kk.no_kk AND w2.status_aktif = 'aktif'
          WHERE kk.jenis_kk = 'tetap'
        ) AS total_kk_tetap,
        (
          SELECT COUNT(DISTINCT kk.no_kk)
          FROM kartu_keluarga kk
          INNER JOIN warga w2 ON w2.no_kk = kk.no_kk AND w2.status_aktif = 'aktif'
          WHERE kk.jenis_kk = 'pendatang'
        ) AS total_kk_pendatang,
        (
          SELECT COUNT(*) FROM log_mutasi
          WHERE tanggal_mutasi LIKE ? AND jenis_mutasi IN ('lahir', 'masuk', 'kembali_domisili')
        ) AS mutasi_masuk_bulan_ini,
        (
          SELECT COUNT(*) FROM log_mutasi
          WHERE tanggal_mutasi LIKE ? AND jenis_mutasi IN ('pindah_keluar', 'meninggal', 'merantau')
        ) AS mutasi_keluar_bulan_ini,
        (
          SELECT COUNT(*)
          FROM (
            SELECT w3.no_kk
            FROM warga w3
            WHERE w3.no_kk IS NOT NULL AND w3.status_aktif = 'aktif'
            GROUP BY w3.no_kk
            HAVING SUM(CASE WHEN w3.hubungan_keluarga = 'Kepala Keluarga' THEN 1 ELSE 0 END) = 0
          )
        ) AS kk_tanpa_kepala_count,
        COALESCE(SUM(CASE WHEN status_aktif = 'aktif' AND batas_lapor IS NOT NULL AND batas_lapor != '' AND batas_lapor < ? THEN 1 ELSE 0 END), 0) AS batas_lapor_lewat_count
      FROM warga
    ''';

    return customSelect(
      sql,
      variables: [
        Variable.withString(monthPrefix),
        Variable.withString(monthPrefix),
        Variable.withString(todayIso),
      ],
      readsFrom: {wargaTable, kartuKeluargaTable, logMutasiTable},
    ).watchSingle().map((r) {
      return BerandaSummaryDto(
        totalScope: r.read<int>('total_scope'),
        lakiLaki: r.read<int>('laki_laki'),
        perempuan: r.read<int>('perempuan'),
        totalDomisili: r.read<int>('total_domisili'),
        totalKtpSetempat: r.read<int>('total_ktp_setempat'),
        totalPendatangAktif: r.read<int>('total_pendatang_aktif'),
        totalRantauAktif: r.read<int>('total_rantau_aktif'),
        totalKkTetap: r.read<int>('total_kk_tetap'),
        totalKkPendatang: r.read<int>('total_kk_pendatang'),
        mutasiMasukBulanIni: r.read<int>('mutasi_masuk_bulan_ini'),
        mutasiKeluarBulanIni: r.read<int>('mutasi_keluar_bulan_ini'),
        kkTanpaKepalaCount: r.read<int>('kk_tanpa_kepala_count'),
        batasLaporLewatCount: r.read<int>('batas_lapor_lewat_count'),
      );
    });
  }
}
