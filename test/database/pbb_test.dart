import 'dart:convert';

import 'package:anduk/core/constants/dukcapil_constants.dart';
import 'package:anduk/core/database/app_database.dart';
import 'package:anduk/core/models/pbb_models.dart';
import 'package:anduk/core/models/report_models.dart';
import 'package:anduk/core/services/anduk_archive_service.dart';
import 'package:anduk/core/services/excel_service.dart';
import 'package:anduk/core/services/legacy_kdatabase_importer.dart';
import 'package:anduk/core/services/pdf_report_service.dart';
import 'package:anduk/core/services/preferences_service.dart';
import 'package:anduk/core/utils/nop_formatter.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late AppDatabase db;
  late PreferencesService prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final sp = await SharedPreferences.getInstance();
    prefs = PreferencesService(sp);
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('NopFormatter validasi 18 digit, clean, format resmi, & normalisasi jenis tanah', () {
    expect(NopFormatter.clean('34.02.010.001.001-0001.0'), '340201000100100010');
    expect(NopFormatter.isValid('34.02.010.001.001-0001.0'), isTrue);
    expect(NopFormatter.isValid('12345'), isFalse);
    expect(
      NopFormatter.format('340201000100100010'),
      '34.02.010.001.001-0001.0',
    );
    expect(NopFormatter.normalizeJenisTanah('tanah sawah'), 'Sawah');
    expect(NopFormatter.normalizeJenisTanah('rumah / bangunan'), 'Bangunan');
    expect(NopFormatter.normalizeJenisTanah(''), 'Pekarangan');
  });

  test('PbbDao grup per penerima, ceklis 1-ketuk, FTS5 search, & ringkasan Beranda', () async {
    // Sisipkan 1 warga agar tautan penerima -> warga & WA teruji
    final wargaId = await db.into(db.wargaTable).insert(
          WargaTableCompanion.insert(
            nik: '3402011505800001',
            nama: 'Budi Santoso',
            jenisKelamin: 'Laki-laki',
            tanggalLahir: '1980-05-15',
            noTelepon: const Value('081234567890'),
            domisiliAlamat: const Value('Jl. Melati No. 5'),
            domisiliRt: const Value('001'),
            domisiliRw: const Value('005'),
          ),
        );

    await db.pbbDao.saveObjekWithSppt(
      rawNop: '34.02.010.001.001-0001.0',
      alamatObjek: 'Jl. Melati No. 5',
      rt: '1',
      rw: '5',
      luasTanah: 120,
      luasBangunan: 70,
      jenisTanah: 'Pekarangan',
      pemilikWargaId: wargaId,
      namaPemilik: 'Budi Santoso',
      penerimaWargaId: wargaId,
      namaPenerima: 'Budi Santoso',
      tahunPajak: 2026,
    );
    await db.pbbDao.saveObjekWithSppt(
      rawNop: '34.02.010.001.001-0002.0',
      alamatObjek: 'Blok Sawah Timur',
      rt: '1',
      rw: '5',
      luasTanah: 450,
      jenisTanah: 'Sawah',
      namaPemilik: 'Alm. Slamet',
      penerimaWargaId: wargaId,
      namaPenerima: 'Budi Santoso',
      tahunPajak: 2026,
    );
    await db.pbbDao.saveObjekWithSppt(
      rawNop: '34.02.010.001.001-0003.0',
      alamatObjek: 'Jl. Kenanga No. 8',
      rt: '2',
      rw: '5',
      luasTanah: 90,
      jenisTanah: 'Pekarangan',
      namaPemilik: 'Siti Aminah',
      namaPenerima: 'Siti Aminah',
      noTeleponPenerima: '085611223344',
      tahunPajak: 2026,
    );

    final groups = await db.pbbDao
        .watchSpptGroupedByPenerima(const PbbFilterSpec(tahunPajak: 2026))
        .first;
    expect(groups.length, 2);

    final budiGroup = groups.firstWhere((g) => g.namaPenerima == 'Budi Santoso');
    expect(budiGroup.total, 2);
    expect(budiGroup.waPenerima, '081234567890');
    expect(budiGroup.isAllSelesai, isFalse);

    // Ceklis grup 1-ketuk -> semua SPPT Budi jadi dibagikan
    await db.pbbDao.toggleGroupDistribusi(
      spptIds: budiGroup.items.map((e) => e.spptId).toList(),
      targetStatus: PbbStatusDistribusi.dibagikan,
    );

    final sitiGroup = groups.firstWhere((g) => g.namaPenerima == 'Siti Aminah');
    await db.pbbDao.updateSpptStatus(
      spptId: sitiGroup.items.first.spptId,
      status: PbbStatusDistribusi.dititipkan,
      diterimaOleh: 'Pak RT',
      keterangan: 'Titip tetangga sebelah',
    );

    final summary = await db.pbbDao.watchPbbSummary(2026).first;
    expect(summary.totalSppt, 3);
    expect(summary.dibagikan, 2);
    expect(summary.dititipkan, 1);
    expect(summary.belum, 0);
    expect(summary.progressPercent, 100);

    // FTS5 search by pemilik & NOP substring
    final ftsRes = await db.pbbDao.getFilteredSpptOnce(
      const PbbFilterSpec(tahunPajak: 2026, searchQuery: 'Slamet'),
    );
    expect(ftsRes.length, 1);
    expect(ftsRes.first.nop, '340201000100100020');

    // Cross-database autocomplete menyarankan warga + non-warga PBB
    final suggestWarga = await db.pbbDao.suggestOrangPbb('Budi');
    expect(suggestWarga.any((s) => s.isFromWarga && s.wargaId == wargaId), isTrue);
    final suggestNonWarga = await db.pbbDao.suggestOrangPbb('Aminah');
    expect(suggestNonWarga.any((s) => !s.isFromWarga && s.nama == 'Siti Aminah'), isTrue);
  });

  test('Split NOP (soft-archive) & Buka Tahun Pajak Baru menjaga histori multi-tahun', () async {
    final parentId = await db.pbbDao.saveObjekWithSppt(
      rawNop: '340201000100100100',
      alamatObjek: 'Jl. Utama No. 1',
      rt: '001',
      rw: '002',
      luasTanah: 500,
      jenisTanah: 'Pekarangan',
      namaPemilik: 'H. Rahmat',
      namaPenerima: 'H. Rahmat',
      tahunPajak: 2026,
      initialStatus: PbbStatusDistribusi.dibagikan,
    );

    final childIds = await db.pbbDao.splitObjekPbb(
      parentId: parentId,
      activeYear: 2026,
      children: const [
        SplitNopDraft(
          nop: '340201000100100101',
          alamatObjek: 'Jl. Utama No. 1A',
          rt: '001',
          rw: '002',
          luasTanah: 250,
          namaPemilik: 'Anak Pertama',
          namaPenerima: 'Anak Pertama',
        ),
        SplitNopDraft(
          nop: '340201000100100102',
          alamatObjek: 'Jl. Utama No. 1B',
          rt: '001',
          rw: '002',
          luasTanah: 250,
          namaPemilik: 'Anak Kedua',
          namaPenerima: 'Anak Kedua',
        ),
      ],
    );
    expect(childIds.length, 2);

    // Induk diarsipkan sebagai 'dipecah', histori 2026-nya tetap utuh
    final parentAfter = await db.pbbDao.findObjekById(parentId);
    expect(parentAfter?.statusObjek, 'dipecah');
    final parentHist = await db.pbbDao.getSpptHistoryForObjekOnce(parentId);
    expect(parentHist.length, 1);
    expect(parentHist.first.statusDistribusi, 'dibagikan');

    // Anak punya jejak induk_nop
    final child1 = await db.pbbDao.findObjekById(childIds.first);
    expect(child1?.indukNop, '340201000100100100');

    // Buka Tahun Pajak 2027: HANYA 2 NOP aktif yang ikut terbawa, induk 'dipecah' TIDAK terbawa!
    final added2027 = await db.pbbDao.bukaTahunPajakBaru(2027);
    expect(added2027, 2);
    final summary2027 = await db.pbbDao.watchPbbSummary(2027).first;
    expect(summary2027.totalSppt, 2);
    expect(summary2027.belum, 2);

    // Histori 2026 tidak terpengaruh sama sekali
    final summary2026 = await db.pbbDao.watchPbbSummary(2026).first;
    expect(summary2026.dibagikan, 1);
  });

  test('Excel Template/Import/Export PBB & 2 Laporan PDF PBB berjalan mulus', () async {
    final tplBytes = await ExcelService.generatePbbTemplateBytes();
    expect(tplBytes.isNotEmpty, isTrue);

    final preview = await ExcelService.parseExcelPbbBytes(tplBytes);
    expect(preview.validRows.length, 1);
    expect(preview.validRows.first.nop, '340201000100100010');

    final commitRes = await ExcelService.commitPbbImportToDatabase(
      db: db,
      rows: preview.validRows,
      tahunPajak: 2026,
    );
    expect(commitRes.inserted, 1);
    expect(commitRes.updated, 0);

    final items = await db.pbbDao
        .getFilteredSpptOnce(const PbbFilterSpec(tahunPajak: 2026));
    expect(items.length, 1);

    final exportedXlsx = await ExcelService.exportPbbBytes(
      items: items,
      tahunPajak: 2026,
    );
    expect(exportedXlsx.isNotEmpty, isTrue);

    const profil = ProfilWilayah(
      namaWilayah: 'RT 001 / RW 005 Sukamaju',
      defaultRt: '001',
      defaultRw: '005',
      defaultKelurahan: 'Sukamaju',
    );
    final pdfDaftar = await PdfReportService.buildDistribusiPbbReport(
      items: items,
      tahunPajak: 2026,
      profil: profil,
      options: const ReportOptions(paperSize: ReportPaperSize.f4),
    );
    expect(utf8.decode(pdfDaftar.sublist(0, 5)), '%PDF-');

    final summary = await db.pbbDao.watchPbbSummary(2026).first;
    final pdfRekap = await PdfReportService.buildRekapPbbReport(
      items: items,
      summary: summary,
      profil: profil,
      options: const ReportOptions(paperSize: ReportPaperSize.a4),
    );
    expect(utf8.decode(pdfRekap.sublist(0, 5)), '%PDF-');
  });

  test('AndukArchiveService & LegacyKDatabaseImporter menyertakan data PBB', () async {
    final legacyJson = jsonEncode({
      'warga': [
        {
          'nik': '3402010101750001',
          'no_kk': '3402010101000011',
          'nama': 'Hendra Wijaya',
          'jenis_kelamin': 'L',
          'tanggal_lahir': '1975-01-01',
          'rt': '1',
          'rw': '3',
          'alamat': 'Jl. Mawar No. 9',
          'no_telepon': '081399887766',
          'status': StatusAktif.aktif,
        },
      ],
      'surat_pajak': [
        {
          'nop': '34.02.010.001.001-0055.0',
          'nib': '00991',
          'alamat_objek_pajak': 'Jl. Mawar No. 9',
          'luas_tanah': 180,
          'luas_bangunan': 100,
          'status': 'Pekarangan',
          'nama_pemilik': 'Hendra Wijaya',
          'nama_penerima': 'Hendra Wijaya',
          'is_dibagikan': 1,
          'penjelas': 'Diterima langsung',
        },
        {
          'nop': '12345', // NOP rusak -> harus di-skip dengan aman
          'nama_pemilik': 'Invalid',
        },
      ],
    });

    final importRes = await LegacyKDatabaseImporter.importJsonString(
      db: db,
      jsonContent: legacyJson,
      targetPbbYear: 2026,
    );
    expect(importRes.wargaImported, 1);
    expect(importRes.pbbImported, 1);
    expect(importRes.pbbSkipped, 1);

    final spptList = await db.pbbDao
        .getFilteredSpptOnce(const PbbFilterSpec(tahunPajak: 2026));
    expect(spptList.length, 1);
    expect(spptList.first.statusDistribusi, PbbStatusDistribusi.dibagikan);
    // Otomatis tertaut ke warga Hendra Wijaya + membawa nomor WA-nya!
    expect(spptList.first.penerimaWargaId, isNotNull);
    expect(spptList.first.waPenerimaEfektif, '081399887766');

    // Uji Backup & Restore .anduk membawa data PBB utuh
    await prefs.savePbbModuleEnabled(true);
    final bundle = await AndukArchiveService.exportEncryptedBundle(
      db: db,
      prefs: prefs,
      password: 'password-pbb-123',
      pbkdf2Iterations: 5000,
    );

    // Kosongkan DB lalu pulihkan
    await db.delete(db.spptTahunanTable).go();
    await db.delete(db.objekPbbTable).go();
    expect(await db.pbbDao.getAllObjekOnce(), isEmpty);

    final restored = await AndukArchiveService.restoreEncryptedBundle(
      db: db,
      prefs: prefs,
      encryptedBytes: bundle,
      password: 'password-pbb-123',
      pbkdf2Iterations: 5000,
    );
    expect(restored.pbbObjekCount, 1);
    expect(restored.pbbSpptCount, 1);
    final afterRestore = await db.pbbDao.getAllObjekOnce();
    expect(afterRestore.length, 1);
    expect(afterRestore.first.nop, '340201000100100550');
  });
}
