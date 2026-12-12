import 'package:drift/drift.dart';

import '../../constants/dukcapil_constants.dart';
import '../app_database.dart';
import '../tables.dart';

part 'kk_dao.g.dart';

/// DTO ringkas untuk daftar Kartu Keluarga.
class KkListItemDto {
  const KkListItemDto({
    required this.noKk,
    required this.jenisKk,
    required this.alamat,
    required this.rt,
    required this.rw,
    required this.kelurahan,
    required this.namaKepalaKeluarga,
    required this.jumlahAnggotaAktif,
    required this.jumlahDomisili,
    required this.hasKepalaKeluarga,
  });

  final String noKk;
  final String jenisKk;
  final String alamat;
  final String rt;
  final String rw;
  final String kelurahan;
  final String namaKepalaKeluarga;
  final int jumlahAnggotaAktif;
  final int jumlahDomisili;
  final bool hasKepalaKeluarga;

  String get rtRwLabel {
    if (rt.isEmpty && rw.isEmpty) return 'RT/RW belum diisi';
    return 'RT ${rt.isEmpty ? '-' : rt}/${rw.isEmpty ? '-' : rw}';
  }

  /// Exception-only badge untuk KK Pendatang / tanpa Kepala Keluarga.
  String? get exceptionBadge {
    if (!hasKepalaKeluarga && jumlahAnggotaAktif > 0) return 'Tanpa Kepala';
    if (jenisKk == JenisKk.pendatang) return 'Kontrak';
    return null;
  }
}

/// DTO detail Kartu Keluarga beserta urutan anggota sesuai hierarki Dukcapil.
class KkDetailDto {
  const KkDetailDto({
    required this.kk,
    required this.anggotaAktif,
    required this.anggotaRiwayat,
    required this.tags,
  });

  final KartuKeluargaRow kk;
  final List<WargaRow> anggotaAktif;
  final List<WargaRow> anggotaRiwayat;
  final List<TagRow> tags;

  WargaRow? get kepalaKeluarga {
    for (final w in anggotaAktif) {
      if (w.hubunganKeluarga == 'Kepala Keluarga') return w;
    }
    return null;
  }

  bool get hasKepalaKeluarga => kepalaKeluarga != null;
}

@DriftAccessor(
  tables: [KartuKeluargaTable, WargaTable, TagsTable, KkTagsTable],
)
class KkDao extends DatabaseAccessor<AppDatabase> with _$KkDaoMixin {
  KkDao(super.attachedDatabase);

  static const String _hierarchyOrderSql = '''
    CASE hubungan_keluarga
      WHEN 'Kepala Keluarga' THEN 1
      WHEN 'Suami' THEN 2
      WHEN 'Istri' THEN 2
      WHEN 'Anak' THEN 3
      WHEN 'Menantu' THEN 4
      WHEN 'Cucu' THEN 5
      WHEN 'Orang Tua' THEN 6
      WHEN 'Mertua' THEN 7
      WHEN 'Famili Lain' THEN 8
      WHEN 'Pembantu' THEN 9
      ELSE 10
    END
  ''';

  /// Stream daftar Kartu Keluarga beserta nama kepala keluarga & jumlah anggota aktif.
  Stream<List<KkListItemDto>> watchKkList({
    String searchQuery = '',
    String? jenisKkFilter,
    bool onlyWithoutHead = false,
  }) {
    final whereParts = <String>['1 = 1'];
    final variables = <Variable<Object>>[];

    if (jenisKkFilter != null && jenisKkFilter.isNotEmpty) {
      whereParts.add('kk.jenis_kk = ?');
      variables.add(Variable.withString(jenisKkFilter));
    }

    final trimmed = searchQuery.trim();
    if (trimmed.isNotEmpty) {
      final like = '%$trimmed%';
      whereParts.add(
        '(kk.no_kk LIKE ? OR kk.alamat LIKE ? OR kk.rt LIKE ? OR kk.rw LIKE ? '
        'OR EXISTS (SELECT 1 FROM warga ws WHERE ws.no_kk = kk.no_kk AND ws.nama LIKE ?))',
      );
      variables.addAll([
        Variable.withString(like),
        Variable.withString(like),
        Variable.withString(like),
        Variable.withString(like),
        Variable.withString(like),
      ]);
    }

    final havingClause = onlyWithoutHead
        ? "HAVING COUNT(CASE WHEN w.status_aktif = 'aktif' THEN 1 END) > 0 "
            "AND SUM(CASE WHEN w.status_aktif = 'aktif' AND w.hubungan_keluarga = 'Kepala Keluarga' THEN 1 ELSE 0 END) = 0"
        : '';

    final sql = '''
      SELECT
        kk.no_kk,
        kk.jenis_kk,
        kk.alamat,
        kk.rt,
        kk.rw,
        kk.kelurahan,
        COALESCE(
          (
            SELECT w_head.nama FROM warga w_head
            WHERE w_head.no_kk = kk.no_kk
              AND w_head.status_aktif = 'aktif'
              AND w_head.hubungan_keluarga = 'Kepala Keluarga'
            LIMIT 1
          ),
          (
            SELECT w_any.nama FROM warga w_any
            WHERE w_any.no_kk = kk.no_kk AND w_any.status_aktif = 'aktif'
            ORDER BY w_any.tanggal_lahir ASC
            LIMIT 1
          ),
          'Belum ada anggota aktif'
        ) AS nama_kepala,
        COUNT(CASE WHEN w.status_aktif = 'aktif' THEN 1 END) AS jumlah_aktif,
        COUNT(CASE WHEN w.status_aktif = 'aktif' AND w.status_domisili = 'domisili' THEN 1 END) AS jumlah_domisili,
        SUM(CASE WHEN w.status_aktif = 'aktif' AND w.hubungan_keluarga = 'Kepala Keluarga' THEN 1 ELSE 0 END) AS head_count
      FROM kartu_keluarga kk
      LEFT JOIN warga w ON w.no_kk = kk.no_kk
      WHERE ${whereParts.join(' AND ')}
      GROUP BY kk.no_kk
      $havingClause
      ORDER BY nama_kepala COLLATE NOCASE ASC
    ''';

    return customSelect(
      sql,
      variables: variables,
      readsFrom: {kartuKeluargaTable, wargaTable},
    ).watch().map((rows) {
      return rows
          .map(
            (r) => KkListItemDto(
              noKk: r.read<String>('no_kk'),
              jenisKk: r.read<String>('jenis_kk'),
              alamat: r.read<String>('alamat'),
              rt: r.read<String>('rt'),
              rw: r.read<String>('rw'),
              kelurahan: r.read<String>('kelurahan'),
              namaKepalaKeluarga: r.read<String>('nama_kepala'),
              jumlahAnggotaAktif: r.read<int>('jumlah_aktif'),
              jumlahDomisili: r.read<int>('jumlah_domisili'),
              hasKepalaKeluarga: r.read<int>('head_count') > 0,
            ),
          )
          .toList();
    });
  }

  /// Stream detail Kartu Keluarga & anggota terurut hierarki Dukcapil.
  Stream<KkDetailDto?> watchKkDetail(String noKk) {
    final triggerQuery = customSelect(
      'SELECT no_kk FROM kartu_keluarga WHERE no_kk = ? LIMIT 1',
      variables: [Variable.withString(noKk)],
      readsFrom: {kartuKeluargaTable, wargaTable, kkTagsTable, tagsTable},
    );

    return triggerQuery.watchSingleOrNull().asyncMap((row) async {
      if (row == null) return null;

      final kk = await (select(kartuKeluargaTable)
            ..where((t) => t.noKk.equals(noKk)))
          .getSingleOrNull();
      if (kk == null) return null;

      final membersSql = '''
        SELECT * FROM warga
        WHERE no_kk = ?
        ORDER BY
          CASE status_aktif WHEN 'aktif' THEN 0 ELSE 1 END ASC,
          $_hierarchyOrderSql ASC,
          tanggal_lahir ASC
      ''';

      final memberQueryRows = await customSelect(
        membersSql,
        variables: [Variable.withString(noKk)],
        readsFrom: {wargaTable},
      ).get();

      final allMembers = memberQueryRows
          .map((r) => wargaTable.map(r.data))
          .toList();

      final aktif = allMembers
          .where((w) => w.statusAktif == StatusAktif.aktif)
          .toList();
      final riwayat = allMembers
          .where((w) => w.statusAktif != StatusAktif.aktif)
          .toList();

      final tags = await (select(tagsTable).join([
        innerJoin(kkTagsTable, kkTagsTable.tagId.equalsExp(tagsTable.id)),
      ])
            ..where(kkTagsTable.noKk.equals(noKk))
            ..orderBy([OrderingTerm.asc(tagsTable.nama)]))
          .map((r) => r.readTable(tagsTable))
          .get();

      return KkDetailDto(
        kk: kk,
        anggotaAktif: aktif,
        anggotaRiwayat: riwayat,
        tags: tags,
      );
    });
  }

  Future<KartuKeluargaRow?> findByNoKk(String noKk) {
    return (select(kartuKeluargaTable)..where((t) => t.noKk.equals(noKk)))
        .getSingleOrNull();
  }

  Future<void> upsertKk(KartuKeluargaTableCompanion companion) {
    return into(kartuKeluargaTable).insertOnConflictUpdate(companion);
  }

  Future<void> updateKkAddress({
    required String noKk,
    required String jenisKk,
    required String alamat,
    required String rt,
    required String rw,
    required String kelurahan,
    required String kecamatan,
    required String kabupaten,
    required String provinsi,
    required String catatan,
  }) {
    return (update(kartuKeluargaTable)..where((t) => t.noKk.equals(noKk)))
        .write(
      KartuKeluargaTableCompanion(
        jenisKk: Value(jenisKk),
        alamat: Value(alamat),
        rt: Value(rt),
        rw: Value(rw),
        kelurahan: Value(kelurahan),
        kecamatan: Value(kecamatan),
        kabupaten: Value(kabupaten),
        provinsi: Value(provinsi),
        catatan: Value(catatan),
        updatedAt: Value(DateTime.now().toIso8601String()),
      ),
    );
  }

  /// Mengubah nomor KK sekaligus meng-cascade seluruh `warga.no_kk` & `kk_tags.no_kk`
  /// lewat constraint `ON UPDATE CASCADE`.
  Future<void> updateNoKkCascade({
    required String oldNoKk,
    required String newNoKk,
  }) async {
    if (oldNoKk == newNoKk) return;
    await customUpdate(
      'UPDATE kartu_keluarga SET no_kk = ?, updated_at = ? WHERE no_kk = ?',
      variables: [
        Variable.withString(newNoKk),
        Variable.withString(DateTime.now().toIso8601String()),
        Variable.withString(oldNoKk),
      ],
      updates: {kartuKeluargaTable, wargaTable, kkTagsTable},
    );
  }

  /// Pecah KK: memindahkan beberapa anggota terpilih ke Kartu Keluarga baru secara atomik
  /// dan menetapkan Kepala Keluarga baru di KK tujuan.
  Future<void> pecahKk({
    required List<int> memberIds,
    required int newHeadWargaId,
    required KartuKeluargaTableCompanion newKk,
  }) {
    assert(memberIds.contains(newHeadWargaId));
    return transaction(() async {
      await into(kartuKeluargaTable).insert(newKk);
      final targetNoKk = newKk.noKk.value;
      final nowIso = DateTime.now().toIso8601String();

      await (update(wargaTable)..where((t) => t.id.isIn(memberIds))).write(
        WargaTableCompanion(
          noKk: Value(targetNoKk),
          updatedAt: Value(nowIso),
        ),
      );

      await (update(wargaTable)..where((t) => t.id.equals(newHeadWargaId)))
          .write(
        WargaTableCompanion(
          hubunganKeluarga: const Value('Kepala Keluarga'),
          updatedAt: Value(nowIso),
        ),
      );
    });
  }

  Future<int> deleteKk(String noKk) {
    return (delete(kartuKeluargaTable)..where((t) => t.noKk.equals(noKk))).go();
  }

  /// Mengambil seluruh KK beserta anggota aktif terurut hierarki Dukcapil untuk laporan cetak KK.
  Future<List<KkDetailDto>> getAllKkWithMembersForReport() async {
    final kkList = await (select(kartuKeluargaTable)
          ..orderBy([
            (t) => OrderingTerm.asc(t.rw),
            (t) => OrderingTerm.asc(t.rt),
            (t) => OrderingTerm.asc(t.noKk),
          ]))
        .get();

    final result = <KkDetailDto>[];
    for (final kk in kkList) {
      final memberRows = await customSelect(
        '''
        SELECT * FROM warga
        WHERE no_kk = ? AND status_aktif = 'aktif'
        ORDER BY $_hierarchyOrderSql ASC, tanggal_lahir ASC
        ''',
        variables: [Variable.withString(kk.noKk)],
      ).get();
      final members = memberRows.map((r) => wargaTable.map(r.data)).toList();
      if (members.isNotEmpty) {
        result.add(
          KkDetailDto(
            kk: kk,
            anggotaAktif: members,
            anggotaRiwayat: const [],
            tags: const [],
          ),
        );
      }
    }
    return result;
  }
}
