import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../../constants/dukcapil_constants.dart';
import '../../models/warga_filter_spec.dart';
import '../../services/preferences_service.dart';
import '../../utils/age_calculator.dart';
import '../app_database.dart';
import '../tables.dart';

part 'statistik_dao.g.dart';

/// Ruang lingkup analisis statistik demografi (Scope Switcher + Wilayah + Tahun Mutasi).
@immutable
class StatistikScope {
  const StatistikScope({
    this.populasiMode = PopulationScope.domisili,
    this.rt,
    this.rw,
    this.tahunMutasi,
  });

  final PopulationScope populasiMode;
  final String? rt;
  final String? rw;
  final int? tahunMutasi;

  int get resolvedYear => tahunMutasi ?? DateTime.now().year;

  StatistikScope copyWith({
    PopulationScope? populasiMode,
    String? rt,
    bool clearRt = false,
    String? rw,
    bool clearRw = false,
    int? tahunMutasi,
  }) {
    return StatistikScope(
      populasiMode: populasiMode ?? this.populasiMode,
      rt: clearRt ? null : (rt ?? this.rt),
      rw: clearRw ? null : (rw ?? this.rw),
      tahunMutasi: tahunMutasi ?? this.tahunMutasi,
    );
  }

  /// Menghasilkan `WargaFilterSpec` dasar yang 100% ekuivalen dengan scope statistik ini.
  WargaFilterSpec toBaseFilterSpec() {
    return WargaFilterSpec(
      klasifikasi: WargaFilterSpec.presetFromScope(populasiMode),
      rtList: rt != null && rt!.isNotEmpty ? {rt!} : const {},
      rwList: rw != null && rw!.isNotEmpty ? {rw!} : const {},
    );
  }

  @override
  bool operator ==(Object other) {
    return other is StatistikScope &&
        other.populasiMode == populasiMode &&
        other.rt == rt &&
        other.rw == rw &&
        other.tahunMutasi == tahunMutasi;
  }

  @override
  int get hashCode => Object.hash(populasiMode, rt, rw, tahunMutasi);
}

class AgeGenderBucketDto {
  const AgeGenderBucketDto({
    required this.category,
    required this.lakiLaki,
    required this.perempuan,
  });

  final AgeCategoryDef category;
  final int lakiLaki;
  final int perempuan;

  int get total => lakiLaki + perempuan;
}

class RegionStatDto {
  const RegionStatDto({
    required this.rt,
    required this.rw,
    required this.total,
    required this.lakiLaki,
    required this.perempuan,
    required this.jumlahKk,
  });

  final String rt;
  final String rw;
  final int total;
  final int lakiLaki;
  final int perempuan;
  final int jumlahKk;

  String get label {
    if (rt.isEmpty && rw.isEmpty) return 'Belum Ada RT/RW';
    return 'RT ${rt.isEmpty ? "-" : rt} / RW ${rw.isEmpty ? "-" : rw}';
  }
}

class CategoryStatDto {
  const CategoryStatDto({
    required this.label,
    required this.rawValue,
    required this.count,
  });

  final String label;
  final String rawValue;
  final int count;
}

class TagStatDto {
  const TagStatDto({
    required this.tagId,
    required this.nama,
    required this.warna,
    required this.count,
  });

  final int tagId;
  final String nama;
  final String warna;
  final int count;
}

class MonthlyMutasiStatDto {
  const MonthlyMutasiStatDto({
    required this.month,
    required this.masuk,
    required this.keluar,
  });

  final int month; // 1..12
  final int masuk;
  final int keluar;
}

/// Snapshot lengkap Statistik Demografi 7 Dimensi.
class StatistikOverviewDto {
  const StatistikOverviewDto({
    required this.scope,
    required this.totalJiwa,
    required this.lakiLaki,
    required this.perempuan,
    required this.totalKk,
    required this.wajibKtpCount,
    required this.usiaProduktifCount,
    required this.usiaNonProduktifCount,
    required this.ageBuckets,
    required this.byWilayah,
    required this.byHunian,
    required this.byPendidikan,
    required this.byPekerjaan,
    required this.byPerkawinan,
    required this.byAgama,
    required this.byGolDarah,
    required this.byTags,
    required this.mutasiBulanan,
  });

  final StatistikScope scope;
  final int totalJiwa;
  final int lakiLaki;
  final int perempuan;
  final int totalKk;
  final int wajibKtpCount;
  final int usiaProduktifCount;
  final int usiaNonProduktifCount;
  final List<AgeGenderBucketDto> ageBuckets;
  final List<RegionStatDto> byWilayah;
  final List<CategoryStatDto> byHunian;
  final List<CategoryStatDto> byPendidikan;
  final List<CategoryStatDto> byPekerjaan;
  final List<CategoryStatDto> byPerkawinan;
  final List<CategoryStatDto> byAgama;
  final List<CategoryStatDto> byGolDarah;
  final List<TagStatDto> byTags;
  final List<MonthlyMutasiStatDto> mutasiBulanan;

  double get dependencyRatio => usiaProduktifCount == 0
      ? 0
      : (usiaNonProduktifCount / usiaProduktifCount) * 100;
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
class StatistikDao extends DatabaseAccessor<AppDatabase>
    with _$StatistikDaoMixin {
  StatistikDao(super.attachedDatabase);

  ({String whereSql, List<Variable<Object>> variables}) _buildScopePredicate(
    StatistikScope scope,
  ) {
    final whereParts = <String>[
      scope.populasiMode == PopulationScope.domisili
          ? "v.status_aktif = 'aktif' AND v.status_domisili = 'domisili'"
          : "v.status_aktif = 'aktif' AND v.status_ktp = 'setempat'",
    ];
    final vars = <Variable<Object>>[];

    if (scope.rw != null && scope.rw!.isNotEmpty) {
      whereParts.add('v.rw_efektif = ?');
      vars.add(Variable.withString(scope.rw!));
    }
    if (scope.rt != null && scope.rt!.isNotEmpty) {
      whereParts.add('v.rt_efektif = ?');
      vars.add(Variable.withString(scope.rt!));
    }

    return (whereSql: whereParts.join(' AND '), variables: vars);
  }

  /// Stream reaktif Statistik Demografi 7 Dimensi.
  Stream<StatistikOverviewDto> watchStatistikOverview(
    StatistikScope scope, {
    List<AgeCategoryDef>? ageCategories,
    DateTime? now,
  }) {
    final trigger = customSelect(
      'SELECT COUNT(*) AS c FROM warga',
      readsFrom: {
        wargaTable,
        kartuKeluargaTable,
        logMutasiTable,
        tagsTable,
        wargaTagsTable,
      },
    );

    return trigger.watch().asyncMap(
          (_) => getStatistikOverviewOnce(
            scope,
            ageCategories: ageCategories,
            now: now,
          ),
        );
  }

  /// Agregasi single-pass & GROUP BY cepat (< 15 ms) untuk 7 dimensi demografi.
  Future<StatistikOverviewDto> getStatistikOverviewOnce(
    StatistikScope scope, {
    List<AgeCategoryDef>? ageCategories,
    DateTime? now,
  }) async {
    final ref = now ?? DateTime.now();
    final pred = _buildScopePredicate(scope);

    // 1. Single-pass KPI + Kategori Usia × Gender + Wajib KTP + Usia Produktif
    final categories = (ageCategories != null && ageCategories.isNotEmpty)
        ? ageCategories
        : AgeCalculator.defaultCategories;
    final ktpBounds = AgeCalculator.boundsForYearRange(
      minYears: 17,
      maxYears: null,
      referenceDate: ref,
    );
    final prodBounds = AgeCalculator.boundsForYearRange(
      minYears: 15,
      maxYears: 64,
      referenceDate: ref,
    );

    final ageSelectParts = <String>[];
    final singlePassVars = <Variable<Object>>[];

    // Wajib KTP (<= latestIso)
    ageSelectParts.add(
      'COALESCE(SUM(CASE WHEN v.tanggal_lahir <= ? THEN 1 ELSE 0 END), 0) AS wajib_ktp',
    );
    singlePassVars.add(Variable.withString(ktpBounds.latestIso));

    // Usia Produktif (15..64)
    ageSelectParts.add(
      'COALESCE(SUM(CASE WHEN v.tanggal_lahir BETWEEN ? AND ? THEN 1 ELSE 0 END), 0) AS usia_produktif',
    );
    singlePassVars.add(Variable.withString(prodBounds.earliestIso));
    singlePassVars.add(Variable.withString(prodBounds.latestIso));

    for (var i = 0; i < categories.length; i++) {
      final cat = categories[i];
      final b = AgeCalculator.boundsForYearRange(
        minYears: cat.minYears,
        maxYears: cat.maxYears,
        referenceDate: ref,
      );
      ageSelectParts.add(
        "COALESCE(SUM(CASE WHEN v.tanggal_lahir BETWEEN ? AND ? AND v.jenis_kelamin = 'Laki-laki' THEN 1 ELSE 0 END), 0) AS age_${i}_l",
      );
      singlePassVars.add(Variable.withString(b.earliestIso));
      singlePassVars.add(Variable.withString(b.latestIso));

      ageSelectParts.add(
        "COALESCE(SUM(CASE WHEN v.tanggal_lahir BETWEEN ? AND ? AND v.jenis_kelamin = 'Perempuan' THEN 1 ELSE 0 END), 0) AS age_${i}_p",
      );
      singlePassVars.add(Variable.withString(b.earliestIso));
      singlePassVars.add(Variable.withString(b.latestIso));
    }

    singlePassVars.addAll(pred.variables);

    final kpiRow = await customSelect(
      '''
      SELECT
        COUNT(*) AS total_jiwa,
        COALESCE(SUM(CASE WHEN v.jenis_kelamin = 'Laki-laki' THEN 1 ELSE 0 END), 0) AS laki_laki,
        COALESCE(SUM(CASE WHEN v.jenis_kelamin = 'Perempuan' THEN 1 ELSE 0 END), 0) AS perempuan,
        COUNT(DISTINCT CASE WHEN v.no_kk IS NOT NULL AND v.no_kk != '' THEN v.no_kk END) AS total_kk,
        ${ageSelectParts.join(',\n        ')}
      FROM vw_warga_lengkap v
      WHERE ${pred.whereSql}
      ''',
      variables: singlePassVars,
    ).getSingle();

    final totalJiwa = kpiRow.read<int>('total_jiwa');
    final lakiLaki = kpiRow.read<int>('laki_laki');
    final perempuan = kpiRow.read<int>('perempuan');
    final totalKk = kpiRow.read<int>('total_kk');
    final wajibKtpCount = kpiRow.read<int>('wajib_ktp');
    final usiaProduktif = kpiRow.read<int>('usia_produktif');

    final ageBuckets = <AgeGenderBucketDto>[
      for (var i = 0; i < categories.length; i++)
        AgeGenderBucketDto(
          category: categories[i],
          lakiLaki: kpiRow.read<int>('age_${i}_l'),
          perempuan: kpiRow.read<int>('age_${i}_p'),
        ),
    ];

    // 2. Sebaran Wilayah per RT/RW
    final wilayahRows = await customSelect(
      '''
      SELECT
        v.rt_efektif AS rt,
        v.rw_efektif AS rw,
        COUNT(*) AS total,
        COALESCE(SUM(CASE WHEN v.jenis_kelamin = 'Laki-laki' THEN 1 ELSE 0 END), 0) AS laki_laki,
        COALESCE(SUM(CASE WHEN v.jenis_kelamin = 'Perempuan' THEN 1 ELSE 0 END), 0) AS perempuan,
        COUNT(DISTINCT CASE WHEN v.no_kk IS NOT NULL AND v.no_kk != '' THEN v.no_kk END) AS jumlah_kk
      FROM vw_warga_lengkap v
      WHERE ${pred.whereSql}
      GROUP BY v.rw_efektif, v.rt_efektif
      ORDER BY v.rw_efektif ASC, v.rt_efektif ASC
      ''',
      variables: pred.variables,
    ).get();

    final byWilayah = wilayahRows
        .map(
          (r) => RegionStatDto(
            rt: r.read<String>('rt'),
            rw: r.read<String>('rw'),
            total: r.read<int>('total'),
            lakiLaki: r.read<int>('laki_laki'),
            perempuan: r.read<int>('perempuan'),
            jumlahKk: r.read<int>('jumlah_kk'),
          ),
        )
        .toList();

    // Helper untuk GROUP BY kategori demografi
    Future<List<CategoryStatDto>> queryGroup(
      String column, {
      String Function(String raw)? labelMapper,
      int? limit,
    }) async {
      final limitClause = limit != null ? 'LIMIT $limit' : '';
      final rows = await customSelect(
        '''
        SELECT $column AS val, COUNT(*) AS cnt
        FROM vw_warga_lengkap v
        WHERE ${pred.whereSql}
        GROUP BY $column
        ORDER BY cnt DESC, val ASC
        $limitClause
        ''',
        variables: pred.variables,
      ).get();

      return rows.map((r) {
        final raw = r.read<String>('val');
        final label = labelMapper != null
            ? labelMapper(raw)
            : (raw.isEmpty ? 'Belum Diisi' : raw);
        return CategoryStatDto(
          label: label,
          rawValue: raw,
          count: r.read<int>('cnt'),
        );
      }).toList();
    }

    final byHunian = await queryGroup(
      'v.jenis_hunian',
      labelMapper: JenisHunian.labelOf,
    );
    final byPendidikan = await queryGroup('v.pendidikan');
    final byPekerjaan = await queryGroup('v.pekerjaan', limit: 12);
    final byPerkawinan = await queryGroup('v.status_perkawinan');
    final byAgama = await queryGroup('v.agama');
    final byGolDarah = await queryGroup('v.golongan_darah');

    // 3. Sebaran Tag Kustom (warga dalam scope)
    final tagRows = await customSelect(
      '''
      SELECT t.id, t.nama, t.warna, COUNT(DISTINCT wt.warga_id) AS cnt
      FROM tags t
      INNER JOIN warga_tags wt ON wt.tag_id = t.id
      INNER JOIN vw_warga_lengkap v ON v.id = wt.warga_id
      WHERE t.scope = 'warga' AND ${pred.whereSql}
      GROUP BY t.id
      ORDER BY cnt DESC, t.nama ASC
      ''',
      variables: pred.variables,
    ).get();

    final byTags = tagRows
        .map(
          (r) => TagStatDto(
            tagId: r.read<int>('id'),
            nama: r.read<String>('nama'),
            warna: r.read<String>('warna'),
            count: r.read<int>('cnt'),
          ),
        )
        .toList();

    // 4. Tren Mutasi Bulanan (12 bulan pada tahun terpilih)
    final yearPrefix = '${scope.resolvedYear.toString().padLeft(4, '0')}-%';
    final mutasiRows = await customSelect(
      '''
      SELECT
        CAST(substr(tanggal_mutasi, 6, 2) AS INTEGER) AS bulan,
        COALESCE(SUM(CASE WHEN jenis_mutasi IN ('lahir', 'masuk', 'kembali_domisili') THEN 1 ELSE 0 END), 0) AS masuk,
        COALESCE(SUM(CASE WHEN jenis_mutasi IN ('pindah_keluar', 'meninggal', 'merantau') THEN 1 ELSE 0 END), 0) AS keluar
      FROM log_mutasi
      WHERE tanggal_mutasi LIKE ?
      GROUP BY bulan
      ORDER BY bulan ASC
      ''',
      variables: [Variable.withString(yearPrefix)],
    ).get();

    final mutasiMap = {
      for (final r in mutasiRows)
        r.read<int>('bulan'): (
          masuk: r.read<int>('masuk'),
          keluar: r.read<int>('keluar'),
        ),
    };

    final mutasiBulanan = List.generate(12, (idx) {
      final m = idx + 1;
      final entry = mutasiMap[m];
      return MonthlyMutasiStatDto(
        month: m,
        masuk: entry?.masuk ?? 0,
        keluar: entry?.keluar ?? 0,
      );
    });

    return StatistikOverviewDto(
      scope: scope,
      totalJiwa: totalJiwa,
      lakiLaki: lakiLaki,
      perempuan: perempuan,
      totalKk: totalKk,
      wajibKtpCount: wajibKtpCount,
      usiaProduktifCount: usiaProduktif,
      usiaNonProduktifCount: (totalJiwa - usiaProduktif).clamp(0, totalJiwa),
      ageBuckets: ageBuckets,
      byWilayah: byWilayah,
      byHunian: byHunian,
      byPendidikan: byPendidikan,
      byPekerjaan: byPekerjaan,
      byPerkawinan: byPerkawinan,
      byAgama: byAgama,
      byGolDarah: byGolDarah,
      byTags: byTags,
      mutasiBulanan: mutasiBulanan,
    );
  }
}
