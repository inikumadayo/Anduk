import 'dart:isolate';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:excel/excel.dart';

import '../constants/dukcapil_constants.dart';
import '../database/app_database.dart';
import '../database/daos/mutasi_dao.dart';
import '../models/pbb_models.dart';
import '../models/report_models.dart';
import '../utils/data_normalizer.dart';
import '../utils/nik_parser.dart';
import '../utils/nop_formatter.dart';

/// Satu baris hasil parsing Excel yang siap diimpor ke database.
class ParsedExcelWargaRow {
  const ParsedExcelWargaRow({
    required this.rowNumber,
    required this.nik,
    required this.noKk,
    required this.nama,
    required this.jenisKelamin,
    required this.tempatLahir,
    required this.tanggalLahir,
    required this.golonganDarah,
    required this.agama,
    required this.statusPerkawinan,
    required this.hubunganKeluarga,
    required this.pendidikan,
    required this.pekerjaan,
    required this.kewarganegaraan,
    required this.noTelepon,
    required this.namaAyah,
    required this.namaIbu,
    required this.alamat,
    required this.rt,
    required this.rw,
    required this.statusKtp,
    required this.statusDomisili,
    required this.jenisHunian,
    this.hasGolonganDarah = true,
    this.hasAgama = true,
    this.hasStatusPerkawinan = true,
    this.hasHubunganKeluarga = true,
    this.hasKewarganegaraan = true,
    this.hasStatusKtp = true,
    this.hasStatusDomisili = true,
    this.hasJenisHunian = true,
  });

  final int rowNumber;
  final String nik;
  final String? noKk;
  final String nama;
  final String jenisKelamin;
  final String tempatLahir;
  final String tanggalLahir;
  final String golonganDarah;
  final String agama;
  final String statusPerkawinan;
  final String hubunganKeluarga;
  final String pendidikan;
  final String pekerjaan;
  final String kewarganegaraan;
  final String noTelepon;
  final String namaAyah;
  final String namaIbu;
  final String alamat;
  final String rt;
  final String rw;
  final String statusKtp;
  final String statusDomisili;
  final String jenisHunian;
  final bool hasGolonganDarah;
  final bool hasAgama;
  final bool hasStatusPerkawinan;
  final bool hasHubunganKeluarga;
  final bool hasKewarganegaraan;
  final bool hasStatusKtp;
  final bool hasStatusDomisili;
  final bool hasJenisHunian;
}

class ExcelImportPreview {
  const ExcelImportPreview({
    required this.validRows,
    required this.skippedReasons,
  });

  final List<ParsedExcelWargaRow> validRows;
  final List<String> skippedReasons;
}

/// Satu baris hasil parsing Excel PBB yang siap diimpor ke `objek_pbb` + `sppt_tahunan`.
class ParsedExcelPbbRow {
  const ParsedExcelPbbRow({
    required this.rowNumber,
    required this.nop,
    required this.nib,
    required this.alamatObjek,
    required this.rt,
    required this.rw,
    required this.luasTanah,
    required this.luasBangunan,
    required this.jenisTanah,
    required this.namaPemilik,
    required this.alamatPemilik,
    required this.namaPenerima,
    required this.alamatPenerima,
    required this.noTeleponPenerima,
    required this.statusDistribusi,
    required this.catatan,
  });

  final int rowNumber;
  final String nop;
  final String nib;
  final String alamatObjek;
  final String rt;
  final String rw;
  final double luasTanah;
  final double luasBangunan;
  final String jenisTanah;
  final String namaPemilik;
  final String alamatPemilik;
  final String namaPenerima;
  final String alamatPenerima;
  final String noTeleponPenerima;
  final PbbStatusDistribusi statusDistribusi;
  final String catatan;
}

class ExcelPbbImportPreview {
  const ExcelPbbImportPreview({
    required this.validRows,
    required this.skippedReasons,
  });

  final List<ParsedExcelPbbRow> validRows;
  final List<String> skippedReasons;
}

/// Layanan Export & Import Excel (`.xlsx`) di Worker Isolate.
/// Mendukung Mode Privasi (Samarkan NIK & No. KK) pada ekspor dan pemetaan header toleran pada impor.
class ExcelService {
  ExcelService._();

  static String _formatId(String raw, bool mask) {
    if (raw.isEmpty) return '';
    return mask ? DataNormalizer.maskIdentity16(raw) : raw;
  }

  /// Membangkitkan file template siap pakai `Template_Import_Warga.xlsx`.
  static Future<Uint8List> generateWargaTemplateBytes() {
    return Isolate.run(() {
      final excel = Excel.createExcel();
      final def = excel.getDefaultSheet() ?? 'Sheet1';
      excel.rename(def, 'Template Warga');
      final sheet = excel['Template Warga'];

      sheet.appendRow([
        TextCellValue('NIK'),
        TextCellValue('No KK'),
        TextCellValue('Nama Lengkap'),
        TextCellValue('Jenis Kelamin'),
        TextCellValue('Tempat Lahir'),
        TextCellValue('Tanggal Lahir'),
        TextCellValue('Golongan Darah'),
        TextCellValue('Agama'),
        TextCellValue('Status Perkawinan'),
        TextCellValue('Hubungan Keluarga'),
        TextCellValue('Pendidikan'),
        TextCellValue('Pekerjaan'),
        TextCellValue('Kewarganegaraan'),
        TextCellValue('Alamat'),
        TextCellValue('RT'),
        TextCellValue('RW'),
        TextCellValue('Status KTP'),
        TextCellValue('Status Domisili'),
        TextCellValue('Jenis Hunian'),
        TextCellValue('No Telepon'),
        TextCellValue('Nama Ayah'),
        TextCellValue('Nama Ibu'),
      ]);

      sheet.appendRow([
        TextCellValue('3402011505850001'),
        TextCellValue('3402010101100001'),
        TextCellValue('Budi Santoso'),
        TextCellValue('Laki-laki'),
        TextCellValue('Bantul'),
        TextCellValue('1985-05-15'),
        TextCellValue('O'),
        TextCellValue('Islam'),
        TextCellValue('Kawin'),
        TextCellValue('Kepala Keluarga'),
        TextCellValue('SLTA/Sederajat'),
        TextCellValue('Karyawan Swasta'),
        TextCellValue('WNI'),
        TextCellValue('Jl. Melati No. 12'),
        TextCellValue('001'),
        TextCellValue('005'),
        TextCellValue('Setempat'),
        TextCellValue('Domisili'),
        TextCellValue('Tetap'),
        TextCellValue('081234567890'),
        TextCellValue('Slamet'),
        TextCellValue('Siti'),
      ]);

      return Uint8List.fromList(excel.save() ?? const []);
    });
  }

  /// Mengekspor daftar warga ke file `.xlsx` (menghormati `maskSensitiveIds`).
  static Future<Uint8List> exportWargaBytes({
    required List<ReportWargaItem> rows,
    required bool maskSensitiveIds,
    String sheetName = 'Data Warga',
  }) {
    return Isolate.run(() {
      final excel = Excel.createExcel();
      final defaultSheet = excel.getDefaultSheet() ?? 'Sheet1';
      excel.rename(defaultSheet, sheetName);
      final sheet = excel[sheetName];

      final headers = [
        'No',
        'NIK',
        'No KK',
        'Nama Lengkap',
        'Jenis Kelamin',
        'Tempat Lahir',
        'Tanggal Lahir',
        'Golongan Darah',
        'Agama',
        'Status Perkawinan',
        'Hubungan Keluarga',
        'Pendidikan',
        'Pekerjaan',
        'Kewarganegaraan',
        'Alamat',
        'RT',
        'RW',
        'Status KTP',
        'Status Domisili',
        'Jenis Hunian',
        'Status Aktif',
        'No Telepon',
        'Nama Ayah',
        'Nama Ibu',
      ];
      sheet.appendRow(headers.map((h) => TextCellValue(h)).toList());

      for (var i = 0; i < rows.length; i++) {
        final w = rows[i];
        sheet.appendRow([
          IntCellValue(i + 1),
          TextCellValue(_formatId(w.nik, maskSensitiveIds)),
          TextCellValue(_formatId(w.noKk, maskSensitiveIds)),
          TextCellValue(w.nama),
          TextCellValue(w.jenisKelamin),
          TextCellValue(w.tempatLahir),
          TextCellValue(w.tanggalLahir),
          TextCellValue(w.golonganDarah),
          TextCellValue(w.agama),
          TextCellValue(w.statusPerkawinan),
          TextCellValue(w.hubunganKeluarga),
          TextCellValue(w.pendidikan),
          TextCellValue(w.pekerjaan),
          TextCellValue(w.kewarganegaraan),
          TextCellValue(w.alamatEfektif),
          TextCellValue(w.rtEfektif),
          TextCellValue(w.rwEfektif),
          TextCellValue(w.statusKtp),
          TextCellValue(w.statusDomisili),
          TextCellValue(w.jenisHunian),
          TextCellValue(w.statusAktif),
          TextCellValue(w.noTelepon),
          TextCellValue(w.namaAyah),
          TextCellValue(w.namaIbu),
        ]);
      }

      final bytes = excel.save();
      return Uint8List.fromList(bytes ?? const []);
    });
  }

  /// Mengekspor Buku Mutasi ke `.xlsx`.
  static Future<Uint8List> exportMutasiBytes({
    required List<BukuMutasiItemDto> items,
    required bool maskSensitiveIds,
  }) {
    return Isolate.run(() {
      final excel = Excel.createExcel();
      final def = excel.getDefaultSheet() ?? 'Sheet1';
      excel.rename(def, 'Buku Mutasi');
      final sheet = excel['Buku Mutasi'];

      sheet.appendRow([
        TextCellValue('No'),
        TextCellValue('Tanggal'),
        TextCellValue('Jenis Mutasi'),
        TextCellValue('Nama Warga'),
        TextCellValue('NIK'),
        TextCellValue('Jenis Kelamin'),
        TextCellValue('Alamat Terkait'),
        TextCellValue('Keterangan'),
      ]);

      for (var i = 0; i < items.length; i++) {
        final it = items[i];
        sheet.appendRow([
          IntCellValue(i + 1),
          TextCellValue(it.log.tanggalMutasi),
          TextCellValue(JenisMutasi.description(it.log.jenisMutasi)),
          TextCellValue(it.namaWarga),
          TextCellValue(_formatId(it.nik, maskSensitiveIds)),
          TextCellValue(it.jenisKelamin),
          TextCellValue(it.log.alamatTerkait),
          TextCellValue(it.log.keterangan),
        ]);
      }

      return Uint8List.fromList(excel.save() ?? const []);
    });
  }

  /// Mengekspor Buku Register Surat Keluar ke `.xlsx`.
  static Future<Uint8List> exportSuratBytes({
    required List<LogSuratRow> logs,
    required bool maskSensitiveIds,
  }) {
    return Isolate.run(() {
      final excel = Excel.createExcel();
      final def = excel.getDefaultSheet() ?? 'Sheet1';
      excel.rename(def, 'Register Surat');
      final sheet = excel['Register Surat'];

      sheet.appendRow([
        TextCellValue('No'),
        TextCellValue('Tanggal Terbit'),
        TextCellValue('Nomor Surat'),
        TextCellValue('Jenis Surat'),
        TextCellValue('Nama Pemohon'),
        TextCellValue('NIK'),
        TextCellValue('Keperluan'),
      ]);

      for (var i = 0; i < logs.length; i++) {
        final s = logs[i];
        sheet.appendRow([
          IntCellValue(i + 1),
          TextCellValue(s.tanggalTerbit),
          TextCellValue(s.nomorSurat),
          TextCellValue(s.namaJenisSurat),
          TextCellValue(s.namaWargaSnapshot),
          TextCellValue(_formatId(s.nikWargaSnapshot, maskSensitiveIds)),
          TextCellValue(s.keperluan),
        ]);
      }

      return Uint8List.fromList(excel.save() ?? const []);
    });
  }

  /// Parsing toleran file `.xlsx` di Worker Isolate dengan normalisasi Dukcapil & fallback NIK.
  static Future<ExcelImportPreview> parseExcelWargaBytes(Uint8List bytes) {
    return Isolate.run(() {
      final excel = Excel.decodeBytes(bytes);
      if (excel.tables.isEmpty) {
        return const ExcelImportPreview(
          validRows: [],
          skippedReasons: ['File Excel tidak memiliki sheet.'],
        );
      }

      final sheet = excel.tables.values.first;
      if (sheet.rows.length < 2) {
        return const ExcelImportPreview(
          validRows: [],
          skippedReasons: ['Sheet Excel kosong atau hanya berisi header.'],
        );
      }

      final headerRow = sheet.rows.first;
      final colMap = <String, int>{};
      for (var c = 0; c < headerRow.length; c++) {
        final raw = _cellToString(headerRow[c]).toLowerCase().trim();
        if (raw.isEmpty) continue;
        colMap[raw] = c;
      }

      int? findCol(List<String> aliases) {
        for (final alias in aliases) {
          if (colMap.containsKey(alias)) return colMap[alias];
        }
        for (final entry in colMap.entries) {
          for (final alias in aliases) {
            if (entry.key.contains(alias)) return entry.value;
          }
        }
        return null;
      }

      final iNik = findCol(['nik', 'no nik', 'no. nik']);
      final iKk = findCol(['no kk', 'no. kk', 'no_kk', 'nokk', 'kartu keluarga']);
      final iNama = findCol(['nama lengkap', 'nama', 'nama warga']);
      final iJk = findCol(['jenis kelamin', 'jk', 'gender', 'l/p']);
      final iTmpLahir = findCol(['tempat lahir', 'tmp lahir']);
      final iTglLahir = findCol(['tanggal lahir', 'tgl lahir', 'tgl_lahir']);
      final iGoldar = findCol(['golongan darah', 'gol darah', 'goldar']);
      final iAgama = findCol(['agama']);
      final iKawin = findCol(['status perkawinan', 'status kawin', 'kawin']);
      final iHub = findCol(['hubungan keluarga', 'hubungan', 'shdk']);
      final iPend = findCol(['pendidikan']);
      final iKerja = findCol(['pekerjaan']);
      final iWn = findCol(['kewarganegaraan', 'wn']);
      final iTelp = findCol(['no telepon', 'telepon', 'no hp', 'wa', 'whatsapp']);
      final iAyah = findCol(['nama ayah', 'ayah']);
      final iIbu = findCol(['nama ibu', 'ibu']);
      final iAlamat = findCol(['alamat', 'alamat domisili']);
      final iRt = findCol(['rt']);
      final iRw = findCol(['rw']);
      final iKtp = findCol(['status ktp', 'ktp']);
      final iDom = findCol(['status domisili', 'domisili']);
      final iHunian = findCol(['jenis hunian', 'hunian']);

      if (iNik == null || iNama == null) {
        return const ExcelImportPreview(
          validRows: [],
          skippedReasons: [
            'Kolom wajib "NIK" dan "Nama" tidak ditemukan pada baris header.',
          ],
        );
      }

      final valid = <ParsedExcelWargaRow>[];
      final skipped = <String>[];
      final seenNiks = <String>{};

      for (var r = 1; r < sheet.rows.length; r++) {
        final row = sheet.rows[r];
        String readAt(int? idx) =>
            (idx != null && idx < row.length) ? _cellToString(row[idx]) : '';

        final rawNik = DataNormalizer.cleanDigits16(readAt(iNik));
        final rawNama = DataNormalizer.toTitleCase(readAt(iNama));
        if (rawNik.isEmpty && rawNama.isEmpty) continue;

        if (rawNik.length != 16) {
          skipped.add('Baris ${r + 1}: NIK tidak valid ("${readAt(iNik)}").');
          continue;
        }
        if (rawNama.isEmpty) {
          skipped.add('Baris ${r + 1}: Nama kosong untuk NIK $rawNik.');
          continue;
        }
        if (!seenNiks.add(rawNik)) {
          skipped.add('Baris ${r + 1}: NIK duplikat di dalam file ($rawNik).');
          continue;
        }

        final nikParsed = NikParser.tryParse(rawNik);
        var jk = DataNormalizer.normalizeGender(readAt(iJk));
        if (jk.isEmpty) jk = nikParsed?.jenisKelamin ?? 'Laki-laki';

        var tglIso = _parseFlexibleDate(readAt(iTglLahir));
        if (tglIso == null && nikParsed != null) {
          tglIso = DataNormalizer.toIsoDate(nikParsed.birthDate);
        }
        if (tglIso == null) {
          skipped.add(
            'Baris ${r + 1} ($rawNama): Tanggal lahir tidak valid & tidak terbaca dari NIK.',
          );
          continue;
        }

        final rawKk = DataNormalizer.cleanDigits16(readAt(iKk));
        final noKk = rawKk.length == 16 ? rawKk : null;

        final rawGoldar = readAt(iGoldar).trim();
        final rawAgama = readAt(iAgama).trim();
        final rawKawin = readAt(iKawin).trim();
        final rawHub = readAt(iHub).trim();
        final rawWn = readAt(iWn).trim();
        final rawKtp = readAt(iKtp).trim().toLowerCase();
        final statusKtp =
            rawKtp.contains('luar') ? StatusKtp.luar : StatusKtp.setempat;
        final rawDom = readAt(iDom).trim().toLowerCase();
        final statusDom =
            (rawDom.contains('non') || rawDom.contains('rantau'))
                ? StatusDomisili.nonDomisili
                : StatusDomisili.domisili;
        final rawHunian = readAt(iHunian).trim().toLowerCase();
        final jenisHunian = rawHunian.contains('kos')
            ? JenisHunian.kos
            : rawHunian.contains('kontrak')
                ? JenisHunian.kontrak
                : rawHunian.contains('tumpang')
                    ? JenisHunian.menumpang
                    : JenisHunian.tetap;

        valid.add(
          ParsedExcelWargaRow(
            rowNumber: r + 1,
            nik: rawNik,
            noKk: noKk,
            nama: rawNama,
            jenisKelamin: jk,
            tempatLahir: DataNormalizer.toTitleCase(readAt(iTmpLahir)),
            tanggalLahir: tglIso,
            golonganDarah:
                rawGoldar.isEmpty ? 'Tidak Tahu' : rawGoldar.toUpperCase(),
            agama: rawAgama.isEmpty
                ? 'Islam'
                : DataNormalizer.toTitleCase(rawAgama),
            statusPerkawinan:
                DataNormalizer.normalizeStatusPerkawinan(rawKawin),
            hubunganKeluarga: rawHub.isEmpty
                ? 'Lainnya'
                : DataNormalizer.toTitleCase(rawHub),
            pendidikan: DataNormalizer.normalizePendidikan(readAt(iPend)),
            pekerjaan: DataNormalizer.toTitleCase(readAt(iKerja)),
            kewarganegaraan: rawWn.toUpperCase() == 'WNA' ? 'WNA' : 'WNI',
            noTelepon: readAt(iTelp),
            namaAyah: DataNormalizer.toTitleCase(readAt(iAyah)),
            namaIbu: DataNormalizer.toTitleCase(readAt(iIbu)),
            alamat: readAt(iAlamat).trim(),
            rt: DataNormalizer.normalizeRtRw(readAt(iRt)),
            rw: DataNormalizer.normalizeRtRw(readAt(iRw)),
            statusKtp: statusKtp,
            statusDomisili: statusDom,
            jenisHunian: jenisHunian,
            hasGolonganDarah: rawGoldar.isNotEmpty,
            hasAgama: rawAgama.isNotEmpty,
            hasStatusPerkawinan: rawKawin.isNotEmpty,
            hasHubunganKeluarga: rawHub.isNotEmpty,
            hasKewarganegaraan: rawWn.isNotEmpty,
            hasStatusKtp: rawKtp.isNotEmpty,
            hasStatusDomisili: rawDom.isNotEmpty,
            hasJenisHunian: rawHunian.isNotEmpty,
          ),
        );
      }

      return ExcelImportPreview(validRows: valid, skippedReasons: skipped);
    });
  }

  /// Memasukkan baris hasil parsing Excel ke database dalam satu transaksi atomik.
  static Future<({int inserted, int updated})> commitImportToDatabase({
    required AppDatabase db,
    required List<ParsedExcelWargaRow> rows,
    String defaultKelurahan = '',
    String defaultKecamatan = '',
    String defaultKabupaten = '',
    String defaultProvinsi = '',
  }) {
    return db.transaction(() async {
      var inserted = 0;
      var updated = 0;

      for (final r in rows) {
        if (r.noKk != null) {
          final existingKk = await db.kkDao.findByNoKk(r.noKk!);
          if (existingKk == null) {
            await db.kkDao.upsertKk(
              KartuKeluargaTableCompanion.insert(
                noKk: r.noKk!,
                jenisKk: Value(
                  r.statusKtp == StatusKtp.luar
                      ? JenisKk.pendatang
                      : JenisKk.tetap,
                ),
                alamat: Value(r.alamat),
                rt: Value(r.rt),
                rw: Value(r.rw),
                kelurahan: Value(defaultKelurahan),
                kecamatan: Value(defaultKecamatan),
                kabupaten: Value(defaultKabupaten),
                provinsi: Value(defaultProvinsi),
              ),
            );
          }
        }

        final existingWarga = await db.wargaDao.findByNik(r.nik);
        if (existingWarga == null) {
          await db.into(db.wargaTable).insert(
                WargaTableCompanion.insert(
                  nik: r.nik,
                  noKk: Value(r.noKk),
                  nama: r.nama,
                  jenisKelamin: r.jenisKelamin,
                  tempatLahir: Value(r.tempatLahir),
                  tanggalLahir: r.tanggalLahir,
                  golonganDarah: Value(r.golonganDarah),
                  agama: Value(r.agama),
                  statusPerkawinan: Value(r.statusPerkawinan),
                  hubunganKeluarga: Value(r.hubunganKeluarga),
                  pendidikan: Value(r.pendidikan),
                  pekerjaan: Value(r.pekerjaan),
                  kewarganegaraan: Value(r.kewarganegaraan),
                  noTelepon: Value(r.noTelepon),
                  namaAyah: Value(r.namaAyah),
                  namaIbu: Value(r.namaIbu),
                  statusKtp: Value(r.statusKtp),
                  statusDomisili: Value(r.statusDomisili),
                  jenisHunian: Value(r.jenisHunian),
                  domisiliAlamat: Value(r.noKk == null ? r.alamat : ''),
                  domisiliRt: Value(r.noKk == null ? r.rt : ''),
                  domisiliRw: Value(r.noKk == null ? r.rw : ''),
                ),
              );
          inserted++;
        } else {
          final effectiveNoKk = r.noKk ?? existingWarga.noKk;
          await (db.update(db.wargaTable)
                ..where((t) => t.id.equals(existingWarga.id)))
              .write(
            WargaTableCompanion(
              noKk: Value(effectiveNoKk),
              nama: Value(r.nama),
              jenisKelamin: Value(r.jenisKelamin),
              tempatLahir: Value(
                r.tempatLahir.isNotEmpty
                    ? r.tempatLahir
                    : existingWarga.tempatLahir,
              ),
              tanggalLahir: Value(r.tanggalLahir),
              golonganDarah: r.hasGolonganDarah
                  ? Value(r.golonganDarah)
                  : const Value.absent(),
              agama: r.hasAgama ? Value(r.agama) : const Value.absent(),
              statusPerkawinan: r.hasStatusPerkawinan
                  ? Value(r.statusPerkawinan)
                  : const Value.absent(),
              hubunganKeluarga: r.hasHubunganKeluarga
                  ? Value(r.hubunganKeluarga)
                  : const Value.absent(),
              pendidikan: Value(
                r.pendidikan.isNotEmpty
                    ? r.pendidikan
                    : existingWarga.pendidikan,
              ),
              pekerjaan: Value(
                r.pekerjaan.isNotEmpty ? r.pekerjaan : existingWarga.pekerjaan,
              ),
              kewarganegaraan: r.hasKewarganegaraan
                  ? Value(r.kewarganegaraan)
                  : const Value.absent(),
              noTelepon: Value(
                r.noTelepon.isNotEmpty ? r.noTelepon : existingWarga.noTelepon,
              ),
              namaAyah: r.namaAyah.isNotEmpty
                  ? Value(r.namaAyah)
                  : const Value.absent(),
              namaIbu: r.namaIbu.isNotEmpty
                  ? Value(r.namaIbu)
                  : const Value.absent(),
              statusKtp:
                  r.hasStatusKtp ? Value(r.statusKtp) : const Value.absent(),
              statusDomisili: r.hasStatusDomisili
                  ? Value(r.statusDomisili)
                  : const Value.absent(),
              jenisHunian: r.hasJenisHunian
                  ? Value(r.jenisHunian)
                  : const Value.absent(),
              domisiliAlamat: effectiveNoKk == null && r.alamat.isNotEmpty
                  ? Value(r.alamat)
                  : const Value.absent(),
              domisiliRt: effectiveNoKk == null && r.rt.isNotEmpty
                  ? Value(r.rt)
                  : const Value.absent(),
              domisiliRw: effectiveNoKk == null && r.rw.isNotEmpty
                  ? Value(r.rw)
                  : const Value.absent(),
              updatedAt: Value(DateTime.now().toIso8601String()),
            ),
          );
          updated++;
        }
      }

      return (inserted: inserted, updated: updated);
    });
  }

  // --- Layanan Excel Modul Distribusi SPPT PBB ---

  /// Membangkitkan file template siap pakai `Template_Import_PBB.xlsx`.
  static Future<Uint8List> generatePbbTemplateBytes() {
    return Isolate.run(() {
      final excel = Excel.createExcel();
      final def = excel.getDefaultSheet() ?? 'Sheet1';
      excel.rename(def, 'Template PBB');
      final sheet = excel['Template PBB'];

      sheet.appendRow([
        TextCellValue('NOP'),
        TextCellValue('NIB'),
        TextCellValue('Alamat Objek Pajak'),
        TextCellValue('RT'),
        TextCellValue('RW'),
        TextCellValue('Luas Tanah'),
        TextCellValue('Luas Bangunan'),
        TextCellValue('Jenis Tanah'),
        TextCellValue('Nama Pemilik'),
        TextCellValue('Alamat Pemilik'),
        TextCellValue('Nama Penerima'),
        TextCellValue('Alamat Penerima'),
        TextCellValue('No HP Penerima'),
        TextCellValue('Status Distribusi'),
        TextCellValue('Catatan'),
      ]);

      // Baris contoh agar pengurus langsung paham format pengisiannya
      sheet.appendRow([
        TextCellValue('34.02.010.001.001-0001.0'),
        TextCellValue('00123'),
        TextCellValue('Jl. Melati No. 12'),
        TextCellValue('001'),
        TextCellValue('005'),
        DoubleCellValue(120),
        DoubleCellValue(70),
        TextCellValue('Pekarangan'),
        TextCellValue('Budi Santoso'),
        TextCellValue('Jl. Melati No. 12'),
        TextCellValue('Budi Santoso'),
        TextCellValue('Jl. Melati No. 12'),
        TextCellValue('081234567890'),
        TextCellValue('Belum'),
        TextCellValue('Contoh baris - silakan ganti/hapus sebelum impor'),
      ]);

      return Uint8List.fromList(excel.save() ?? const []);
    });
  }

  /// Mengekspor daftar distribusi SPPT PBB tahunan ke `.xlsx`.
  static Future<Uint8List> exportPbbBytes({
    required List<SpptDetailItem> items,
    required int tahunPajak,
  }) {
    return Isolate.run(() {
      final excel = Excel.createExcel();
      final def = excel.getDefaultSheet() ?? 'Sheet1';
      final sheetName = 'SPPT PBB $tahunPajak';
      excel.rename(def, sheetName);
      final sheet = excel[sheetName];

      sheet.appendRow([
        TextCellValue('No'),
        TextCellValue('NOP'),
        TextCellValue('NIB'),
        TextCellValue('Alamat Objek'),
        TextCellValue('RT'),
        TextCellValue('RW'),
        TextCellValue('Luas Tanah (m2)'),
        TextCellValue('Luas Bangunan (m2)'),
        TextCellValue('Jenis Tanah'),
        TextCellValue('Nama Pemilik'),
        TextCellValue('Nama Penerima'),
        TextCellValue('No HP / WA'),
        TextCellValue('Status Distribusi'),
        TextCellValue('Tanggal Dibagikan'),
        TextCellValue('Diterima Oleh'),
        TextCellValue('Keterangan'),
      ]);

      for (var i = 0; i < items.length; i++) {
        final it = items[i];
        sheet.appendRow([
          IntCellValue(i + 1),
          TextCellValue(NopFormatter.format(it.nop)),
          TextCellValue(it.nib),
          TextCellValue(it.alamatObjek),
          TextCellValue(it.rt),
          TextCellValue(it.rw),
          DoubleCellValue(it.luasTanah),
          DoubleCellValue(it.luasBangunan),
          TextCellValue(it.jenisTanah),
          TextCellValue(it.namaPemilikEfektif),
          TextCellValue(it.displayPenerima),
          TextCellValue(it.waPenerimaEfektif),
          TextCellValue(it.statusDistribusi.label),
          TextCellValue(it.tanggalDibagikan ?? ''),
          TextCellValue(it.diterimaOleh),
          TextCellValue(it.keterangan.isNotEmpty ? it.keterangan : it.catatanObjek),
        ]);
      }

      return Uint8List.fromList(excel.save() ?? const []);
    });
  }

  /// Parsing toleran file Excel `.xlsx` untuk data Objek Pajak & SPPT PBB.
  static Future<ExcelPbbImportPreview> parseExcelPbbBytes(Uint8List bytes) {
    return Isolate.run(() {
      final excel = Excel.decodeBytes(bytes);
      if (excel.tables.isEmpty) {
        return const ExcelPbbImportPreview(
          validRows: [],
          skippedReasons: ['File Excel tidak memiliki sheet.'],
        );
      }

      final sheet = excel.tables.values.first;
      if (sheet.rows.length < 2) {
        return const ExcelPbbImportPreview(
          validRows: [],
          skippedReasons: ['Sheet Excel kosong atau hanya berisi header.'],
        );
      }

      final headerRow = sheet.rows.first;
      final colMap = <String, int>{};
      for (var c = 0; c < headerRow.length; c++) {
        final raw = _cellToString(headerRow[c]).toLowerCase().trim();
        if (raw.isEmpty) continue;
        colMap[raw] = c;
      }

      int? findCol(List<String> aliases) {
        for (final alias in aliases) {
          if (colMap.containsKey(alias)) return colMap[alias];
        }
        for (final entry in colMap.entries) {
          for (final alias in aliases) {
            if (entry.key.contains(alias)) return entry.value;
          }
        }
        return null;
      }

      final iNop = findCol(['nop', 'no objek', 'nomor objek']);
      final iNib = findCol(['nib']);
      final iAlamatObjek = findCol([
        'alamat objek pajak',
        'alamat objek',
        'alamat_objek_pajak',
        'lokasi objek',
        'alamat',
      ]);
      final iRt = findCol(['rt']);
      final iRw = findCol(['rw']);
      final iLuasTanah = findCol(['luas tanah', 'luas_tanah', 'tanah']);
      final iLuasBangunan = findCol(['luas bangunan', 'luas_bangunan', 'bangunan']);
      final iJenis = findCol(['jenis tanah', 'status lahan', 'status', 'jenis']);
      final iPemilik = findCol(['nama pemilik', 'pemilik', 'wajib pajak', 'wp']);
      final iAlamatPemilik = findCol(['alamat pemilik', 'alamat wp']);
      final iPenerima = findCol(['nama penerima', 'penerima']);
      final iAlamatPenerima = findCol(['alamat penerima']);
      final iTelp = findCol(['no hp penerima', 'no hp', 'telepon', 'wa', 'whatsapp']);
      final iDistribusi = findCol(['status distribusi', 'distribusi', 'dibagikan']);
      final iCatatan = findCol(['catatan', 'keterangan', 'penjelas']);

      if (iNop == null) {
        return const ExcelPbbImportPreview(
          validRows: [],
          skippedReasons: [
            'Kolom wajib "NOP" tidak ditemukan pada baris header.',
          ],
        );
      }

      final valid = <ParsedExcelPbbRow>[];
      final skipped = <String>[];
      final seenNops = <String>{};

      for (var r = 1; r < sheet.rows.length; r++) {
        final row = sheet.rows[r];
        String readAt(int? idx) =>
            (idx != null && idx < row.length) ? _cellToString(row[idx]) : '';

        final rawNopStr = readAt(iNop);
        final cleanNop = NopFormatter.clean(rawNopStr);
        final namaPemilik = DataNormalizer.toTitleCase(readAt(iPemilik));
        final namaPenerima = DataNormalizer.toTitleCase(readAt(iPenerima));
        if (cleanNop.isEmpty && namaPemilik.isEmpty && namaPenerima.isEmpty) {
          continue;
        }

        if (cleanNop.length != 18) {
          skipped.add(
            'Baris ${r + 1}: NOP harus 18 digit ("$rawNopStr").',
          );
          continue;
        }
        if (!seenNops.add(cleanNop)) {
          skipped.add(
            'Baris ${r + 1}: NOP duplikat di dalam file (${NopFormatter.format(cleanNop)}).',
          );
          continue;
        }

        final distRaw = readAt(iDistribusi).toLowerCase().trim();
        final statusDist = switch (distRaw) {
          'dibagikan' || 'sudah' || '1' || 'true' || 'ya' =>
            PbbStatusDistribusi.dibagikan,
          'dititipkan' || 'titip' => PbbStatusDistribusi.dititipkan,
          'bermasalah' || 'masalah' => PbbStatusDistribusi.bermasalah,
          _ => PbbStatusDistribusi.belum,
        };

        valid.add(
          ParsedExcelPbbRow(
            rowNumber: r + 1,
            nop: cleanNop,
            nib: readAt(iNib).trim(),
            alamatObjek: readAt(iAlamatObjek).trim(),
            rt: DataNormalizer.normalizeRtRw(readAt(iRt)),
            rw: DataNormalizer.normalizeRtRw(readAt(iRw)),
            luasTanah:
                double.tryParse(readAt(iLuasTanah).replaceAll(',', '.')) ?? 0,
            luasBangunan:
                double.tryParse(readAt(iLuasBangunan).replaceAll(',', '.')) ?? 0,
            jenisTanah: NopFormatter.normalizeJenisTanah(readAt(iJenis)),
            namaPemilik: namaPemilik,
            alamatPemilik: readAt(iAlamatPemilik).trim(),
            namaPenerima: namaPenerima.isNotEmpty ? namaPenerima : namaPemilik,
            alamatPenerima: readAt(iAlamatPenerima).trim(),
            noTeleponPenerima: DataNormalizer.normalizePhone(readAt(iTelp)),
            statusDistribusi: statusDist,
            catatan: readAt(iCatatan).trim(),
          ),
        );
      }

      return ExcelPbbImportPreview(validRows: valid, skippedReasons: skipped);
    });
  }

  /// Menyimpan baris Excel PBB hasil preview ke `objek_pbb` + `sppt_tahunan` dalam 1 transaksi.
  static Future<({int inserted, int updated})> commitPbbImportToDatabase({
    required AppDatabase db,
    required List<ParsedExcelPbbRow> rows,
    required int tahunPajak,
  }) {
    return db.transaction(() async {
      var inserted = 0;
      var updated = 0;

      for (final r in rows) {
        final existing = await db.pbbDao.findObjekByNop(r.nop);
        await db.pbbDao.saveObjekWithSppt(
          objekId: existing?.id,
          rawNop: r.nop,
          nib: r.nib.isNotEmpty ? r.nib : (existing?.nib ?? ''),
          alamatObjek: r.alamatObjek.isNotEmpty
              ? r.alamatObjek
              : (existing?.alamatObjek ?? ''),
          rt: r.rt.isNotEmpty ? r.rt : (existing?.rt ?? ''),
          rw: r.rw.isNotEmpty ? r.rw : (existing?.rw ?? ''),
          luasTanah: r.luasTanah > 0 ? r.luasTanah : (existing?.luasTanah ?? 0),
          luasBangunan: r.luasBangunan > 0
              ? r.luasBangunan
              : (existing?.luasBangunan ?? 0),
          jenisTanah: r.jenisTanah,
          pemilikWargaId: existing?.pemilikWargaId,
          namaPemilik: r.namaPemilik.isNotEmpty
              ? r.namaPemilik
              : (existing?.namaPemilik ?? ''),
          alamatPemilik: r.alamatPemilik.isNotEmpty
              ? r.alamatPemilik
              : (existing?.alamatPemilik ?? ''),
          penerimaWargaId: existing?.penerimaWargaId,
          namaPenerima: r.namaPenerima.isNotEmpty
              ? r.namaPenerima
              : (existing?.namaPenerima ?? ''),
          alamatPenerima: r.alamatPenerima.isNotEmpty
              ? r.alamatPenerima
              : (existing?.alamatPenerima ?? ''),
          noTeleponPenerima: r.noTeleponPenerima.isNotEmpty
              ? r.noTeleponPenerima
              : (existing?.noTeleponPenerima ?? ''),
          catatan: r.catatan.isNotEmpty ? r.catatan : (existing?.catatan ?? ''),
          tahunPajak: tahunPajak,
          initialStatus: r.statusDistribusi,
          initialKeterangan: r.catatan,
        );
        if (existing == null) {
          inserted++;
        } else {
          updated++;
        }
      }

      return (inserted: inserted, updated: updated);
    });
  }

  static String _cellToString(Data? cell) {
    final val = cell?.value;
    if (val == null) return '';
    return switch (val) {
      TextCellValue(:final value) => value.text ?? value.toString(),
      IntCellValue(:final value) => value.toString(),
      DoubleCellValue(:final value) =>
        value == value.roundToDouble() ? value.toInt().toString() : value.toString(),
      DateCellValue(:final year, :final month, :final day) =>
        '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}',
      DateTimeCellValue(:final year, :final month, :final day) =>
        '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}',
      _ => val.toString(),
    };
  }

  static String? _parseFlexibleDate(String raw) {
    final s = raw.trim();
    if (s.isEmpty) return null;

    final iso = DateTime.tryParse(s);
    if (iso != null) return DataNormalizer.toIsoDate(iso);

    // Format DD/MM/YYYY atau DD-MM-YYYY
    final match = RegExp(r'^(\d{1,2})[\/\-](\d{1,2})[\/\-](\d{4})$').firstMatch(s);
    if (match != null) {
      final d = int.tryParse(match.group(1)!);
      final m = int.tryParse(match.group(2)!);
      final y = int.tryParse(match.group(3)!);
      if (d != null && m != null && y != null) {
        final dt = DateTime(y, m, d);
        if (dt.year == y && dt.month == m && dt.day == d) {
          return DataNormalizer.toIsoDate(dt);
        }
      }
    }
    return null;
  }
}
