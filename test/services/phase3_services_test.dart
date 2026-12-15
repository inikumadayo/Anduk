import 'dart:convert';

import 'package:anduk/core/constants/dukcapil_constants.dart';
import 'package:anduk/core/database/app_database.dart';
import 'package:anduk/core/database/daos/statistik_dao.dart';
import 'package:anduk/core/database/daos/surat_dao.dart';
import 'package:anduk/core/models/report_models.dart';
import 'package:anduk/core/services/anduk_archive_service.dart';
import 'package:anduk/core/services/docx_template_service.dart';
import 'package:anduk/core/services/excel_service.dart';
import 'package:anduk/core/services/github_update_service.dart';
import 'package:anduk/core/services/legacy_kdatabase_importer.dart';
import 'package:anduk/core/services/pdf_report_service.dart';
import 'package:anduk/core/services/preferences_service.dart';
import 'package:archive/archive.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Uint8List _buildSampleDocxBytes() {
  // Simulasikan XML Microsoft Word yang memotong placeholder ke beberapa <w:r> runs
  const xml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:body>
    <w:p>
      <w:r><w:t>Nomor: {no</w:t></w:r>
      <w:r><w:t>mor_surat}</w:t></w:r>
    </w:p>
    <w:p>
      <w:r><w:t>Nama: {na</w:t></w:r>
      <w:r><w:t>ma} - NIK: {nik}</w:t></w:r>
    </w:p>
    <w:p>
      <w:r><w:t>{&lt;&gt;custom1}</w:t></w:r>
    </w:p>
  </w:body>
</w:document>''';

  final archive = Archive();
  final bytes = utf8.encode(xml);
  archive.addFile(ArchiveFile('word/document.xml', bytes.length, bytes));
  final encoded = ZipEncoder().encode(archive);
  return Uint8List.fromList(encoded ?? const []);
}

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

  test('PDF A4 & F4/Folio + Sensor NIK/KK + Rekap Statistik menghasilkan PDF valid', () async {
    const profil = ProfilWilayah(
      namaWilayah: 'RT 002 / RW 005 Sukamaju',
      defaultRt: '002',
      defaultRw: '005',
      defaultKelurahan: 'Sukamaju',
    );
    const sample = ReportWargaItem(
      nik: '3201151708950001',
      noKk: '3201150101000001',
      nama: 'Budi Santoso',
      jenisKelamin: 'Laki-laki',
      tempatLahir: 'Bandung',
      tanggalLahir: '1995-08-17',
      golonganDarah: 'O',
      agama: 'Islam',
      statusPerkawinan: 'Kawin',
      hubunganKeluarga: 'Kepala Keluarga',
      pendidikan: 'SLTA/Sederajat',
      pekerjaan: 'Karyawan Swasta',
      kewarganegaraan: 'WNI',
      noTelepon: '081234567890',
      namaAyah: 'Ahmad',
      namaIbu: 'Siti',
      statusKtp: StatusKtp.setempat,
      statusDomisili: StatusDomisili.domisili,
      jenisHunian: JenisHunian.tetap,
      statusAktif: StatusAktif.aktif,
      alamatEfektif: 'Jl. Melati No. 12',
      rtEfektif: '002',
      rwEfektif: '005',
      kelurahanEfektif: 'Sukamaju',
      kecamatanEfektif: 'Cibeunying',
      kabupatenEfektif: 'Bandung',
      provinsiEfektif: 'Jawa Barat',
      alamatLuar: '',
      penanggungJawab: '',
    );

    final pdfA4 = await PdfReportService.buildDaftarWargaReport(
      rows: const [sample],
      profil: profil,
      options: const ReportOptions(
        paperSize: ReportPaperSize.a4,
        maskSensitiveIds: true,
      ),
    );
    expect(utf8.decode(pdfA4.sublist(0, 5)), '%PDF-');

    final pdfF4 = await PdfReportService.buildDaftarWargaReport(
      rows: const [sample],
      profil: profil,
      options: const ReportOptions(
        paperSize: ReportPaperSize.f4,
        orientation: ReportOrientation.landscape,
        columns: ReportOptions.bukuIndukColumns,
      ),
    );
    expect(utf8.decode(pdfF4.sublist(0, 5)), '%PDF-');

    final stats = await db.statistikDao.getStatistikOverviewOnce(
      const StatistikScope(populasiMode: PopulationScope.domisili),
    );
    final pdfStats = await PdfReportService.buildStatistikReport(
      stats: stats,
      profil: profil,
      options: const ReportOptions(paperSize: ReportPaperSize.a4),
    );
    expect(utf8.decode(pdfStats.sublist(0, 5)), '%PDF-');
  });

  test('Excel Export (dengan Sensor NIK) & Import Round-Trip ke Database', () async {
    const sample = ReportWargaItem(
      nik: '3201151708950001',
      noKk: '3201150101000001',
      nama: 'Budi Santoso',
      jenisKelamin: 'Laki-laki',
      tempatLahir: 'Bandung',
      tanggalLahir: '1995-08-17',
      golonganDarah: 'O',
      agama: 'Islam',
      statusPerkawinan: 'Kawin',
      hubunganKeluarga: 'Kepala Keluarga',
      pendidikan: 'SLTA/Sederajat',
      pekerjaan: 'Wiraswasta',
      kewarganegaraan: 'WNI',
      noTelepon: '081234567890',
      namaAyah: 'Ahmad',
      namaIbu: 'Siti',
      statusKtp: StatusKtp.setempat,
      statusDomisili: StatusDomisili.domisili,
      jenisHunian: JenisHunian.tetap,
      statusAktif: StatusAktif.aktif,
      alamatEfektif: 'Jl. Melati No. 12',
      rtEfektif: '002',
      rwEfektif: '005',
      kelurahanEfektif: 'Sukamaju',
      kecamatanEfektif: '',
      kabupatenEfektif: '',
      provinsiEfektif: '',
      alamatLuar: '',
      penanggungJawab: '',
    );

    // 1. Cek masking pada Excel
    final maskedBytes = await ExcelService.exportWargaBytes(
      rows: const [sample],
      maskSensitiveIds: true,
    );
    final decodedMasked = Excel.decodeBytes(maskedBytes);
    final sheetMasked = decodedMasked.tables.values.first;
    final nikCell = sheetMasked.rows[1][1]?.value.toString() ?? '';
    expect(nikCell, contains('******'));

    // 2. Round-trip unmasked export -> parse -> commit DB
    final plainBytes = await ExcelService.exportWargaBytes(
      rows: const [sample],
      maskSensitiveIds: false,
    );
    final preview = await ExcelService.parseExcelWargaBytes(plainBytes);
    expect(preview.validRows.length, 1);
    expect(preview.skippedReasons, isEmpty);

    final res = await ExcelService.commitImportToDatabase(
      db: db,
      rows: preview.validRows,
    );
    expect(res.inserted, 1);
    final saved = await db.wargaDao.findByNik('3201151708950001');
    expect(saved?.nama, 'Budi Santoso');
  });

  test('DocxTemplateService menggabungkan split runs & SuratDao Auto-Nomor', () async {
    final docx = _buildSampleDocxBytes();
    final placeholders = await DocxTemplateService.scanPlaceholders(docx);
    expect(placeholders, containsAll(['nomor_surat', 'nama', 'nik', 'custom1']));

    final nomor = SuratDao.formatNomorSurat(
      pattern: '{NO}/RT.{RT}-RW.{RW}/{BULAN_ROMAWI}/{TAHUN}',
      noUrut: 14,
      rt: '002',
      rw: '005',
      tanggal: DateTime(2026, 12, 12),
    );
    expect(nomor, '014/RT.002-RW.005/XII/2026');

    final rendered = await DocxTemplateService.renderDocxBytes(
      templateBytes: docx,
      values: {
        'nomor_surat': nomor,
        'nama': 'Budi Santoso',
        'nik': '3201151708950001',
        'custom1': 'Pengantar SKCK',
      },
    );

    final outArchive = ZipDecoder().decodeBytes(rendered);
    final outXml = utf8.decode(
      outArchive.findFile('word/document.xml')!.content as List<int>,
    );
    expect(outXml, contains('014/RT.002-RW.005/XII/2026'));
    expect(outXml, contains('Budi Santoso'));
    expect(outXml, contains('Pengantar SKCK'));
    expect(outXml, contains('w:val="center"'));
  });

  test('Backup .anduk AES-256-GCM: Enkripsi, Tolak Password Salah, & Restore Penuh', () async {
    await prefs.saveProfilWilayah(
      const ProfilWilayah(
        namaWilayah: 'RT 009 / RW 001 Melati',
        defaultRt: '009',
        defaultRw: '001',
      ),
    );

    await db.wargaDao.insertWargaTransactional(
      kartuKeluarga: KartuKeluargaTableCompanion.insert(
        noKk: '3201150101000099',
        alamat: const Value('Jl. Mawar No. 99'),
        rt: const Value('009'),
        rw: const Value('001'),
      ),
      warga: WargaTableCompanion.insert(
        nik: '3201151005800099',
        noKk: const Value('3201150101000099'),
        nama: 'Surya Pratama',
        jenisKelamin: 'Laki-laki',
        tanggalLahir: '1980-05-10',
      ),
    );

    final encrypted = await AndukArchiveService.exportEncryptedBundle(
      db: db,
      prefs: prefs,
      password: 'rahasia-backup-2026',
      pbkdf2Iterations: 2000,
    );

    // Pastikan header magic bytes ANDUKENC terpasang
    expect(utf8.decode(encrypted.sublist(0, 8)), 'ANDUKENC');

    // Password salah wajib ditolak oleh GCM Authentication Tag
    expect(
      () => AndukArchiveService.restoreEncryptedBundle(
        db: db,
        prefs: prefs,
        encryptedBytes: encrypted,
        password: 'password-salah',
        pbkdf2Iterations: 2000,
      ),
      throwsA(isA<FormatException>()),
    );

    // Kosongkan DB & preferensi, lalu pulihkan dengan password benar
    await db.delete(db.wargaTable).go();
    await db.delete(db.kartuKeluargaTable).go();
    await prefs.saveProfilWilayah(const ProfilWilayah(namaWilayah: 'Kosong'));

    final summary = await AndukArchiveService.restoreEncryptedBundle(
      db: db,
      prefs: prefs,
      encryptedBytes: encrypted,
      password: 'rahasia-backup-2026',
      pbkdf2Iterations: 2000,
    );

    expect(summary.wargaCount, 1);
    expect(summary.kkCount, 1);
    expect(prefs.loadProfilWilayah().namaWilayah, 'RT 009 / RW 001 Melati');
    final restored = await db.wargaDao.findByNik('3201151005800099');
    expect(restored?.nama, 'Surya Pratama');
  });

  test('LegacyKDatabaseImporter mengonversi JSON lama & mengabaikan data PBB', () async {
    final legacyJson = jsonEncode({
      'pajak': [
        {'nop': '12345', 'nominal': 150000},
      ],
      'tags': [
        {'id': 1, 'nama': 'Lansia', 'warna': '#4C6E58', 'scope': 'warga'},
        {'id': 2, 'nama': 'Lunas PBB', 'warna': '#000000', 'scope': 'pajak'},
      ],
      'warga': [
        {
          'nik': '3201150101600001',
          'no_kk': '3201150101000010',
          'nama': 'Haji Ahmad',
          'jenis_kelamin': 'L',
          'tanggal_lahir': '1960-01-01',
          'rt': '2',
          'rw': '5',
          'alamat': 'Jl. Kenanga 1',
          'status': 'aktif',
          'tags': ['1'],
        },
        {
          'nik': '3201150101500002',
          'no_kk': '3201150101000010',
          'nama': 'Almarhum Karim',
          'jenis_kelamin': 'Laki-laki',
          'tanggal_lahir': '1950-01-01',
          'rt': '2',
          'rw': '5',
          'status': 'meninggal',
          'tanggal_meninggal': '2025-11-10',
          'tempat_pemakaman': 'TPU Sukamaju',
        },
      ],
    });

    final res = await LegacyKDatabaseImporter.importJsonString(
      db: db,
      jsonContent: legacyJson,
    );
    expect(res.wargaImported, 2);
    expect(res.kkImported, 1);
    expect(res.mutasiImported, 1);
    expect(res.tagsImported, 1); // Tag pajak diabaikan!

    final kk = await db.kkDao.findByNoKk('3201150101000010');
    expect(kk?.rt, '002');
    expect(kk?.rw, '005');
  });

  test('GithubUpdateService SemVer comparator & ABI APK selector', () {
    expect(GithubUpdateService.isNewerVersion('v1.2.0', '1.0.0'), isTrue);
    expect(GithubUpdateService.isNewerVersion('v1.0.1', '1.0.0'), isTrue);
    expect(GithubUpdateService.isNewerVersion('v1.0.0', '1.0.0'), isFalse);
    expect(GithubUpdateService.isNewerVersion('v0.9.9', '1.0.0'), isFalse);

    final release = GithubUpdateService.parseReleaseJson(
      {
        'tag_name': 'v1.2.0',
        'name': 'Anduk v1.2.0',
        'body': '- Perbaikan bug\n- Fitur baru',
        'html_url': 'https://github.com/kumadayo/anduk/releases/tag/v1.2.0',
        'assets': [
          {
            'name': 'anduk-armeabi-v7a.apk',
            'size': 16000000,
            'browser_download_url': 'https://example.com/v7a.apk',
          },
          {
            'name': 'anduk-arm64-v8a.apk',
            'size': 18500000,
            'browser_download_url': 'https://example.com/arm64.apk',
          },
          {
            'name': 'anduk-universal.apk',
            'size': 32000000,
            'browser_download_url': 'https://example.com/universal.apk',
          },
          {
            'name': 'SHA256SUMS.txt',
            'size': 256,
            'browser_download_url': 'https://example.com/SHA256SUMS.txt',
          },
        ],
      },
      preferredAbi: 'arm64-v8a',
    );

    expect(release.version, '1.2.0');
    expect(release.assetName, 'anduk-arm64-v8a.apk');
    expect(release.downloadUrl, 'https://example.com/arm64.apk');
    expect(release.checksumUrl, 'https://example.com/SHA256SUMS.txt');

    const sampleSums =
        'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa  anduk-armeabi-v7a.apk\n'
        'bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb  anduk-arm64-v8a.apk\n';
    expect(
      GithubUpdateService.parseExpectedSha256(sampleSums, 'anduk-arm64-v8a.apk'),
      'bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb',
    );
  });
}
