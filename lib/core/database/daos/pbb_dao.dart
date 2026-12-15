import 'package:drift/drift.dart';

import '../../models/pbb_models.dart';
import '../../utils/data_normalizer.dart';
import '../../utils/nop_formatter.dart';
import '../app_database.dart';
import '../tables.dart';

part 'pbb_dao.g.dart';

@DriftAccessor(tables: [ObjekPbbTable, SpptTahunanTable, WargaTable])
class PbbDao extends DatabaseAccessor<AppDatabase> with _$PbbDaoMixin {
  PbbDao(super.attachedDatabase);

  static String _todayIso() {
    final now = DateTime.now();
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '${now.year}-$m-$d';
  }

  /// Daftar tahun pajak yang tersedia pada `sppt_tahunan` (terurut terbaru dulu).
  Stream<List<int>> watchAvailableYears() {
    return customSelect(
      'SELECT DISTINCT tahun_pajak FROM sppt_tahunan ORDER BY tahun_pajak DESC',
      readsFrom: {spptTahunanTable},
    ).watch().map(
          (rows) => rows.map((r) => r.read<int>('tahun_pajak')).toList(),
        );
  }

  Future<List<int>> getAvailableYearsOnce() async {
    final rows = await customSelect(
      'SELECT DISTINCT tahun_pajak FROM sppt_tahunan ORDER BY tahun_pajak DESC',
      readsFrom: {spptTahunanTable},
    ).get();
    return rows.map((r) => r.read<int>('tahun_pajak')).toList();
  }

  /// Ringkasan progres distribusi SPPT single-pass (< 2 ms) untuk Beranda & Hero PBB.
  Stream<PbbSummaryDto> watchPbbSummary(int tahunPajak) {
    return customSelect(
      '''
      SELECT
        COUNT(s.id) AS total_sppt,
        COALESCE(SUM(CASE WHEN s.status_distribusi = 'dibagikan' THEN 1 ELSE 0 END), 0) AS dibagikan,
        COALESCE(SUM(CASE WHEN s.status_distribusi = 'dititipkan' THEN 1 ELSE 0 END), 0) AS dititipkan,
        COALESCE(SUM(CASE WHEN s.status_distribusi = 'bermasalah' THEN 1 ELSE 0 END), 0) AS bermasalah,
        COALESCE(SUM(CASE WHEN s.status_distribusi = 'belum' THEN 1 ELSE 0 END), 0) AS belum,
        (SELECT COUNT(*) FROM objek_pbb WHERE status_objek = 'aktif') AS total_aktif
      FROM sppt_tahunan s
      INNER JOIN objek_pbb o ON o.id = s.objek_id
      WHERE s.tahun_pajak = ?
      ''',
      variables: [Variable.withInt(tahunPajak)],
      readsFrom: {spptTahunanTable, objekPbbTable},
    ).watchSingle().map(
          (row) => PbbSummaryDto(
            tahunPajak: tahunPajak,
            totalSppt: row.read<int>('total_sppt'),
            dibagikan: row.read<int>('dibagikan'),
            dititipkan: row.read<int>('dititipkan'),
            bermasalah: row.read<int>('bermasalah'),
            belum: row.read<int>('belum'),
            totalObjekAktif: row.read<int>('total_aktif'),
          ),
        );
  }

  /// Membangun query filter & FTS5 bersama untuk stream maupun ekspor sekali jalan.
  ({String sql, List<Variable<Object>> vars}) _buildFilteredQuery(
    PbbFilterSpec spec,
  ) {
    final where = <String>['tahun_pajak = ?'];
    final vars = <Variable<Object>>[Variable.withInt(spec.tahunPajak)];

    if (!spec.includeArsipObjek) {
      where.add("status_objek = 'aktif'");
    }

    if (spec.statusDistribusi != null) {
      where.add('status_distribusi = ?');
      vars.add(Variable.withString(spec.statusDistribusi!.dbValue));
    }

    if (spec.rt.trim().isNotEmpty) {
      where.add('rt = ?');
      vars.add(Variable.withString(DataNormalizer.normalizeRtRw(spec.rt)));
    }

    if (spec.rw.trim().isNotEmpty) {
      where.add('rw = ?');
      vars.add(Variable.withString(DataNormalizer.normalizeRtRw(spec.rw)));
    }

    if (spec.jenisTanah.trim().isNotEmpty) {
      where.add('LOWER(jenis_tanah) = LOWER(?)');
      vars.add(Variable.withString(spec.jenisTanah.trim()));
    }

    final rawSearch = spec.searchQuery.trim();
    if (rawSearch.isNotEmpty) {
      final cleanedDigits = NopFormatter.clean(rawSearch);
      final tokens = rawSearch
          .replaceAll(RegExp(r'[^a-zA-Z0-9\s]'), ' ')
          .split(RegExp(r'\s+'))
          .where((t) => t.isNotEmpty)
          .toList();

      final searchClauses = <String>[];
      if (tokens.isNotEmpty) {
        final ftsExpr = tokens.map((t) => '$t*').join(' ');
        searchClauses.add('id IN (SELECT rowid FROM pbb_fts WHERE pbb_fts MATCH ?)');
        vars.add(Variable.withString(ftsExpr));
      }
      final like = '%$rawSearch%';
      searchClauses.add(
        '(nama_penerima_efektif LIKE ? OR nama_pemilik_efektif LIKE ? OR alamat_objek LIKE ? OR nib LIKE ?)',
      );
      vars.addAll([
        Variable.withString(like),
        Variable.withString(like),
        Variable.withString(like),
        Variable.withString(like),
      ]);
      if (cleanedDigits.length >= 3) {
        searchClauses.add('nop LIKE ?');
        vars.add(Variable.withString('%$cleanedDigits%'));
      }
      where.add('(${searchClauses.join(' OR ')})');
    }

    final sql = '''
      SELECT * FROM vw_sppt_lengkap
      WHERE ${where.join(' AND ')}
      ORDER BY
        LOWER(COALESCE(NULLIF(nama_penerima_efektif, ''), NULLIF(nama_pemilik_efektif, ''), 'zzz')) ASC,
        nop ASC
    ''';

    return (sql: sql, vars: vars);
  }

  SpptDetailItem _mapSpptRow(QueryRow r) {
    return SpptDetailItem(
      spptId: r.read<int>('sppt_id'),
      objekId: r.read<int>('id'),
      tahunPajak: r.read<int>('tahun_pajak'),
      statusDistribusi:
          PbbStatusDistribusi.fromDb(r.read<String>('status_distribusi')),
      tanggalDibagikan: r.readNullable<String>('tanggal_dibagikan'),
      diterimaOleh: r.read<String>('diterima_oleh'),
      keterangan: r.read<String>('keterangan'),
      nop: r.read<String>('nop'),
      nib: r.read<String>('nib'),
      alamatObjek: r.read<String>('alamat_objek'),
      rt: r.read<String>('rt'),
      rw: r.read<String>('rw'),
      luasTanah: r.read<double>('luas_tanah'),
      luasBangunan: r.read<double>('luas_bangunan'),
      jenisTanah: r.read<String>('jenis_tanah'),
      pemilikWargaId: r.readNullable<int>('pemilik_warga_id'),
      namaPemilik: r.read<String>('nama_pemilik'),
      alamatPemilik: r.read<String>('alamat_pemilik'),
      penerimaWargaId: r.readNullable<int>('penerima_warga_id'),
      namaPenerima: r.read<String>('nama_penerima'),
      alamatPenerima: r.read<String>('alamat_penerima'),
      noTeleponPenerima: r.read<String>('no_telepon_penerima'),
      statusObjek: PbbStatusObjek.fromDb(r.read<String>('status_objek')),
      indukNop: r.readNullable<String>('induk_nop'),
      catatanObjek: r.read<String>('catatan'),
      namaPenerimaEfektif: r.read<String>('nama_penerima_efektif'),
      waPenerimaEfektif: r.read<String>('wa_penerima_efektif'),
      namaPemilikEfektif: r.read<String>('nama_pemilik_efektif'),
    );
  }

  Stream<List<SpptDetailItem>> watchFilteredSppt(PbbFilterSpec spec) {
    final built = _buildFilteredQuery(spec);
    return customSelect(
      built.sql,
      variables: built.vars,
      readsFrom: {spptTahunanTable, objekPbbTable, wargaTable},
    ).watch().map((rows) => rows.map(_mapSpptRow).toList());
  }

  Future<List<SpptDetailItem>> getFilteredSpptOnce(PbbFilterSpec spec) async {
    final built = _buildFilteredQuery(spec);
    final rows = await customSelect(
      built.sql,
      variables: built.vars,
      readsFrom: {spptTahunanTable, objekPbbTable, wargaTable},
    ).get();
    return rows.map(_mapSpptRow).toList();
  }

  /// Mengelompokkan hasil SPPT berdasarkan Penerima (deterministik).
  static List<PbbPenerimaGroup> groupItemsByPenerima(
    List<SpptDetailItem> items,
  ) {
    final map = <String, List<SpptDetailItem>>{};
    for (final item in items) {
      map.putIfAbsent(item.groupKey, () => <SpptDetailItem>[]).add(item);
    }

    final groups = map.entries.map((entry) {
      final list = entry.value;
      final first = list.first;
      final wa = list
          .map((e) => e.waPenerimaEfektif.trim())
          .firstWhere((e) => e.isNotEmpty, orElse: () => '');
      final alamat = list
          .map((e) => e.alamatPenerima.trim().isNotEmpty
              ? e.alamatPenerima.trim()
              : e.alamatObjek.trim())
          .firstWhere((e) => e.isNotEmpty, orElse: () => '');
      final rtRw = list
          .map((e) => e.displayRtRw)
          .firstWhere((e) => e.isNotEmpty, orElse: () => '');

      return PbbPenerimaGroup(
        groupKey: entry.key,
        namaPenerima: first.displayPenerima,
        penerimaWargaId: first.penerimaWargaId,
        waPenerima: wa,
        alamatRingkas: alamat,
        rtRwRingkas: rtRw,
        items: list,
      );
    }).toList();

    groups.sort(
      (a, b) => a.namaPenerima
          .toLowerCase()
          .compareTo(b.namaPenerima.toLowerCase()),
    );
    return groups;
  }

  Stream<List<PbbPenerimaGroup>> watchSpptGroupedByPenerima(
    PbbFilterSpec spec,
  ) {
    return watchFilteredSppt(spec).map(groupItemsByPenerima);
  }

  Future<ObjekPbbRow?> findObjekById(int objekId) {
    return (select(objekPbbTable)..where((t) => t.id.equals(objekId)))
        .getSingleOrNull();
  }

  Future<ObjekPbbRow?> findObjekByNop(String rawNop) {
    final clean = NopFormatter.clean(rawNop);
    return (select(objekPbbTable)..where((t) => t.nop.equals(clean)))
        .getSingleOrNull();
  }

  Stream<ObjekPbbRow?> watchObjekById(int objekId) {
    return (select(objekPbbTable)..where((t) => t.id.equals(objekId)))
        .watchSingleOrNull();
  }

  Stream<List<SpptTahunanRow>> watchSpptHistoryForObjek(int objekId) {
    return (select(spptTahunanTable)
          ..where((t) => t.objekId.equals(objekId))
          ..orderBy([(t) => OrderingTerm.desc(t.tahunPajak)]))
        .watch();
  }

  Future<List<SpptTahunanRow>> getSpptHistoryForObjekOnce(int objekId) {
    return (select(spptTahunanTable)
          ..where((t) => t.objekId.equals(objekId))
          ..orderBy([(t) => OrderingTerm.desc(t.tahunPajak)]))
        .get();
  }

  Stream<List<ObjekPbbRow>> watchChildrenObjek(String indukNop) {
    final clean = NopFormatter.clean(indukNop);
    return (select(objekPbbTable)
          ..where((t) => t.indukNop.equals(clean))
          ..orderBy([(t) => OrderingTerm.asc(t.nop)]))
        .watch();
  }

  /// Menyimpan (insert/update) master objek PBB dan memastikan baris `sppt_tahunan`
  /// untuk `tahunPajak` tersedia.
  Future<int> saveObjekWithSppt({
    int? objekId,
    required String rawNop,
    String nib = '',
    required String alamatObjek,
    String rt = '',
    String rw = '',
    double luasTanah = 0,
    double luasBangunan = 0,
    String jenisTanah = 'Pekarangan',
    int? pemilikWargaId,
    required String namaPemilik,
    String alamatPemilik = '',
    int? penerimaWargaId,
    required String namaPenerima,
    String alamatPenerima = '',
    String noTeleponPenerima = '',
    PbbStatusObjek statusObjek = PbbStatusObjek.aktif,
    String? indukNop,
    String catatan = '',
    required int tahunPajak,
    PbbStatusDistribusi initialStatus = PbbStatusDistribusi.belum,
    String? initialKeterangan,
  }) async {
    final cleanNop = NopFormatter.clean(rawNop);
    if (cleanNop.length != 18) {
      throw ArgumentError('NOP harus tepat 18 digit angka.');
    }

    final normRt = DataNormalizer.normalizeRtRw(rt);
    final normRw = DataNormalizer.normalizeRtRw(rw);
    final normTelp = DataNormalizer.normalizePhone(noTeleponPenerima);
    final normJenis = NopFormatter.normalizeJenisTanah(jenisTanah);
    final nowIso = DateTime.now().toIso8601String();

    return transaction(() async {
      int id;
      if (objekId == null) {
        id = await into(objekPbbTable).insert(
          ObjekPbbTableCompanion.insert(
            nop: cleanNop,
            nib: Value(nib.trim()),
            alamatObjek: Value(alamatObjek.trim()),
            rt: Value(normRt),
            rw: Value(normRw),
            luasTanah: Value(luasTanah),
            luasBangunan: Value(luasBangunan),
            jenisTanah: Value(normJenis),
            pemilikWargaId: Value(pemilikWargaId),
            namaPemilik: Value(namaPemilik.trim()),
            alamatPemilik: Value(alamatPemilik.trim()),
            penerimaWargaId: Value(penerimaWargaId),
            namaPenerima: Value(namaPenerima.trim()),
            alamatPenerima: Value(alamatPenerima.trim()),
            noTeleponPenerima: Value(normTelp),
            statusObjek: Value(statusObjek.dbValue),
            indukNop: Value(
              indukNop == null || indukNop.trim().isEmpty
                  ? null
                  : NopFormatter.clean(indukNop),
            ),
            catatan: Value(catatan.trim()),
            updatedAt: Value(nowIso),
          ),
        );
      } else {
        id = objekId;
        await (update(objekPbbTable)..where((t) => t.id.equals(objekId))).write(
          ObjekPbbTableCompanion(
            nop: Value(cleanNop),
            nib: Value(nib.trim()),
            alamatObjek: Value(alamatObjek.trim()),
            rt: Value(normRt),
            rw: Value(normRw),
            luasTanah: Value(luasTanah),
            luasBangunan: Value(luasBangunan),
            jenisTanah: Value(normJenis),
            pemilikWargaId: Value(pemilikWargaId),
            namaPemilik: Value(namaPemilik.trim()),
            alamatPemilik: Value(alamatPemilik.trim()),
            penerimaWargaId: Value(penerimaWargaId),
            namaPenerima: Value(namaPenerima.trim()),
            alamatPenerima: Value(alamatPenerima.trim()),
            noTeleponPenerima: Value(normTelp),
            statusObjek: Value(statusObjek.dbValue),
            catatan: Value(catatan.trim()),
            updatedAt: Value(nowIso),
          ),
        );
      }

      // Pastikan baris sppt_tahunan untuk tahun aktif tersedia.
      await into(spptTahunanTable).insert(
        SpptTahunanTableCompanion.insert(
          objekId: id,
          tahunPajak: tahunPajak,
          statusDistribusi: Value(initialStatus.dbValue),
          tanggalDibagikan: Value(
            initialStatus.isSelesai ? _todayIso() : null,
          ),
          keterangan: Value((initialKeterangan ?? '').trim()),
          updatedAt: Value(nowIso),
        ),
        mode: InsertMode.insertOrIgnore,
      );

      return id;
    });
  }

  /// Memperbarui status distribusi 1 lembar SPPT.
  Future<void> updateSpptStatus({
    required int spptId,
    required PbbStatusDistribusi status,
    String? diterimaOleh,
    String? keterangan,
  }) async {
    final nowIso = DateTime.now().toIso8601String();
    final tgl = status.isSelesai ? _todayIso() : null;
    await (update(spptTahunanTable)..where((t) => t.id.equals(spptId))).write(
      SpptTahunanTableCompanion(
        statusDistribusi: Value(status.dbValue),
        tanggalDibagikan: Value(tgl),
        diterimaOleh: diterimaOleh != null
            ? Value(diterimaOleh.trim())
            : (status == PbbStatusDistribusi.belum
                ? const Value('')
                : const Value.absent()),
        keterangan: keterangan != null
            ? Value(keterangan.trim())
            : const Value.absent(),
        updatedAt: Value(nowIso),
      ),
    );
  }

  /// Ceklis grup 1-ketuk: memperbarui status seluruh SPPT dalam 1 grup penerima secara atomik.
  Future<void> toggleGroupDistribusi({
    required List<int> spptIds,
    required PbbStatusDistribusi targetStatus,
    String? diterimaOleh,
    String? keterangan,
  }) async {
    if (spptIds.isEmpty) return;
    final nowIso = DateTime.now().toIso8601String();
    final tgl = targetStatus.isSelesai ? _todayIso() : null;
    await transaction(() async {
      await (update(spptTahunanTable)..where((t) => t.id.isIn(spptIds))).write(
        SpptTahunanTableCompanion(
          statusDistribusi: Value(targetStatus.dbValue),
          tanggalDibagikan: Value(tgl),
          diterimaOleh: diterimaOleh != null
              ? Value(diterimaOleh.trim())
              : (targetStatus == PbbStatusDistribusi.belum
                  ? const Value('')
                  : const Value.absent()),
          keterangan: keterangan != null
              ? Value(keterangan.trim())
              : const Value.absent(),
          updatedAt: Value(nowIso),
        ),
      );
    });
  }

  /// Membuka tahun pajak baru: menyalin semua `objek_pbb` berstatus `aktif` ke `targetYear`
  /// dengan status `belum` tanpa menimpa tahun lama maupun membawa NOP `dipecah`/`nonaktif`.
  /// Mengembalikan jumlah baris SPPT baru yang ditambahkan.
  Future<int> bukaTahunPajakBaru(int targetYear) async {
    return transaction(() async {
      final beforeRow = await customSelect(
        'SELECT COUNT(*) AS c FROM sppt_tahunan WHERE tahun_pajak = ?',
        variables: [Variable.withInt(targetYear)],
        readsFrom: {spptTahunanTable},
      ).getSingle();
      final beforeCount = beforeRow.read<int>('c');

      await customStatement(
        '''
        INSERT OR IGNORE INTO sppt_tahunan (objek_id, tahun_pajak, status_distribusi, updated_at)
        SELECT id, ?, 'belum', CURRENT_TIMESTAMP
        FROM objek_pbb
        WHERE status_objek = 'aktif'
        ''',
        [targetYear],
      );

      final afterRow = await customSelect(
        'SELECT COUNT(*) AS c FROM sppt_tahunan WHERE tahun_pajak = ?',
        variables: [Variable.withInt(targetYear)],
        readsFrom: {spptTahunanTable},
      ).getSingle();
      return afterRow.read<int>('c') - beforeCount;
    });
  }

  /// Pecah NOP (Soft-Archive): menandai induk sebagai `dipecah`, menyisipkan NOP anak
  /// dengan `induk_nop = parent.nop`, dan membuat baris SPPT untuk `activeYear`.
  Future<List<int>> splitObjekPbb({
    required int parentId,
    required List<SplitNopDraft> children,
    required int activeYear,
  }) async {
    if (children.length < 2) {
      throw ArgumentError('Pecah NOP minimal menghasilkan 2 bidang baru.');
    }

    final cleanNops = <String>{};
    for (final child in children) {
      final cNop = NopFormatter.clean(child.nop);
      if (cNop.length != 18) {
        throw ArgumentError('Setiap NOP pecahan harus tepat 18 digit angka.');
      }
      if (!cleanNops.add(cNop)) {
        throw ArgumentError('Terdapat NOP pecahan yang sama/duplikat ($cNop).');
      }
    }

    return transaction(() async {
      final parent = await findObjekById(parentId);
      if (parent == null) {
        throw StateError('Objek PBB induk tidak ditemukan.');
      }
      if (cleanNops.contains(parent.nop)) {
        throw ArgumentError(
          'NOP pecahan tidak boleh sama dengan NOP induk (${NopFormatter.format(parent.nop)}).',
        );
      }

      final nowIso = DateTime.now().toIso8601String();
      // 1. Soft-archive induk (tetap menyimpan histori tahun-tahun lama).
      await (update(objekPbbTable)..where((t) => t.id.equals(parentId))).write(
        ObjekPbbTableCompanion(
          statusObjek: const Value('dipecah'),
          updatedAt: Value(nowIso),
        ),
      );

      // 2. Sisipkan seluruh anak dan buat baris SPPT untuk tahun aktif.
      final createdIds = <int>[];
      for (final child in children) {
        final cNop = NopFormatter.clean(child.nop);
        final newId = await into(objekPbbTable).insert(
          ObjekPbbTableCompanion.insert(
            nop: cNop,
            nib: Value(child.nib.trim()),
            alamatObjek: Value(child.alamatObjek.trim()),
            rt: Value(DataNormalizer.normalizeRtRw(child.rt)),
            rw: Value(DataNormalizer.normalizeRtRw(child.rw)),
            luasTanah: Value(child.luasTanah),
            luasBangunan: Value(child.luasBangunan),
            jenisTanah: Value(NopFormatter.normalizeJenisTanah(child.jenisTanah)),
            pemilikWargaId: Value(child.pemilikWargaId),
            namaPemilik: Value(child.namaPemilik.trim()),
            alamatPemilik: Value(child.alamatPemilik.trim()),
            penerimaWargaId: Value(child.penerimaWargaId),
            namaPenerima: Value(child.namaPenerima.trim()),
            alamatPenerima: Value(child.alamatPenerima.trim()),
            noTeleponPenerima: Value(
              DataNormalizer.normalizePhone(child.noTeleponPenerima),
            ),
            statusObjek: const Value('aktif'),
            indukNop: Value(parent.nop),
            catatan: Value(child.catatan.trim()),
            updatedAt: Value(nowIso),
          ),
        );

        await into(spptTahunanTable).insert(
          SpptTahunanTableCompanion.insert(
            objekId: newId,
            tahunPajak: activeYear,
            statusDistribusi: const Value('belum'),
            updatedAt: Value(nowIso),
          ),
          mode: InsertMode.insertOrIgnore,
        );
        createdIds.add(newId);
      }

      return createdIds;
    });
  }

  Future<int> deleteObjekPbb(int objekId) {
    return (delete(objekPbbTable)..where((t) => t.id.equals(objekId))).go();
  }

  /// Autocomplete lintas tabel (`warga` aktif + riwayat nama pada `objek_pbb`), maks 8 kandidat.
  Future<List<PbbPersonSuggestion>> suggestOrangPbb(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const [];
    final like = '%$trimmed%';

    final wargaRows = await customSelect(
      '''
      SELECT id, nama, alamat_efektif, rt_efektif, rw_efektif, no_telepon
      FROM vw_warga_lengkap
      WHERE status_aktif = 'aktif' AND (nama LIKE ? OR nik LIKE ?)
      ORDER BY nama COLLATE NOCASE ASC
      LIMIT 5
      ''',
      variables: [Variable.withString(like), Variable.withString(like)],
      readsFrom: {wargaTable},
    ).get();

    final results = <PbbPersonSuggestion>[];
    final seenNames = <String>{};

    for (final r in wargaRows) {
      final nama = r.read<String>('nama').trim();
      seenNames.add(nama.toLowerCase());
      results.add(
        PbbPersonSuggestion(
          wargaId: r.read<int>('id'),
          nama: nama,
          alamat: r.read<String>('alamat_efektif'),
          rt: r.read<String>('rt_efektif'),
          rw: r.read<String>('rw_efektif'),
          noTelepon: r.read<String>('no_telepon'),
          isFromWarga: true,
        ),
      );
    }

    if (results.length < 8) {
      final pbbRows = await customSelect(
        '''
        SELECT DISTINCT nama_penerima AS nama, alamat_penerima AS alamat, no_telepon_penerima AS telp, rt, rw
        FROM objek_pbb
        WHERE nama_penerima LIKE ? AND TRIM(nama_penerima) != ''
        UNION
        SELECT DISTINCT nama_pemilik AS nama, alamat_pemilik AS alamat, '' AS telp, rt, rw
        FROM objek_pbb
        WHERE nama_pemilik LIKE ? AND TRIM(nama_pemilik) != ''
        LIMIT 8
        ''',
        variables: [Variable.withString(like), Variable.withString(like)],
        readsFrom: {objekPbbTable},
      ).get();

      for (final r in pbbRows) {
        if (results.length >= 8) break;
        final nama = r.read<String>('nama').trim();
        if (nama.isEmpty || !seenNames.add(nama.toLowerCase())) continue;
        results.add(
          PbbPersonSuggestion(
            nama: nama,
            alamat: r.read<String>('alamat'),
            rt: r.read<String>('rt'),
            rw: r.read<String>('rw'),
            noTelepon: r.read<String>('telp'),
            isFromWarga: false,
          ),
        );
      }
    }

    return results;
  }

  /// Daftar RT & RW unik pada `objek_pbb` untuk dropdown filter.
  Future<({List<String> rtList, List<String> rwList})> getDistinctRtRw() async {
    final rtRows = await customSelect(
      "SELECT DISTINCT rt FROM objek_pbb WHERE TRIM(rt) != '' ORDER BY rt ASC",
      readsFrom: {objekPbbTable},
    ).get();
    final rwRows = await customSelect(
      "SELECT DISTINCT rw FROM objek_pbb WHERE TRIM(rw) != '' ORDER BY rw ASC",
      readsFrom: {objekPbbTable},
    ).get();
    return (
      rtList: rtRows.map((r) => r.read<String>('rt')).toList(),
      rwList: rwRows.map((r) => r.read<String>('rw')).toList(),
    );
  }

  Future<List<ObjekPbbRow>> getAllObjekOnce() => select(objekPbbTable).get();
  Future<List<SpptTahunanRow>> getAllSpptOnce() => select(spptTahunanTable).get();
}
