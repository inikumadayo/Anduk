import 'dart:isolate';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:excel/excel.dart';

import '../constants/dukcapil_constants.dart';
import '../database/app_database.dart';
import '../database/daos/mutasi_dao.dart';
import '../models/report_models.dart';
import '../utils/data_normalizer.dart';
import '../utils/nik_parser.dart';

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
}

class ExcelImportPreview {
  const ExcelImportPreview({
    required this.validRows,
    required this.skippedReasons,
  });

  final List<ParsedExcelWargaRow> validRows;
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

        final rawKtp = readAt(iKtp).toLowerCase();
        final statusKtp =
            rawKtp.contains('luar') ? StatusKtp.luar : StatusKtp.setempat;
        final rawDom = readAt(iDom).toLowerCase();
        final statusDom =
            (rawDom.contains('non') || rawDom.contains('rantau'))
                ? StatusDomisili.nonDomisili
                : StatusDomisili.domisili;
        final rawHunian = readAt(iHunian).toLowerCase();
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
                readAt(iGoldar).isEmpty ? 'Tidak Tahu' : readAt(iGoldar).toUpperCase(),
            agama: readAt(iAgama).isEmpty ? 'Islam' : DataNormalizer.toTitleCase(readAt(iAgama)),
            statusPerkawinan:
                DataNormalizer.normalizeStatusPerkawinan(readAt(iKawin)),
            hubunganKeluarga: readAt(iHub).isEmpty
                ? 'Lainnya'
                : DataNormalizer.toTitleCase(readAt(iHub)),
            pendidikan: DataNormalizer.normalizePendidikan(readAt(iPend)),
            pekerjaan: DataNormalizer.toTitleCase(readAt(iKerja)),
            kewarganegaraan:
                readAt(iWn).toUpperCase() == 'WNA' ? 'WNA' : 'WNI',
            noTelepon: readAt(iTelp),
            namaAyah: DataNormalizer.toTitleCase(readAt(iAyah)),
            namaIbu: DataNormalizer.toTitleCase(readAt(iIbu)),
            alamat: readAt(iAlamat).trim(),
            rt: DataNormalizer.normalizeRtRw(readAt(iRt)),
            rw: DataNormalizer.normalizeRtRw(readAt(iRw)),
            statusKtp: statusKtp,
            statusDomisili: statusDom,
            jenisHunian: jenisHunian,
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
          await (db.update(db.wargaTable)
                ..where((t) => t.id.equals(existingWarga.id)))
              .write(
            WargaTableCompanion(
              noKk: Value(r.noKk ?? existingWarga.noKk),
              nama: Value(r.nama),
              jenisKelamin: Value(r.jenisKelamin),
              tempatLahir: Value(
                r.tempatLahir.isNotEmpty
                    ? r.tempatLahir
                    : existingWarga.tempatLahir,
              ),
              tanggalLahir: Value(r.tanggalLahir),
              pendidikan: Value(
                r.pendidikan.isNotEmpty
                    ? r.pendidikan
                    : existingWarga.pendidikan,
              ),
              pekerjaan: Value(
                r.pekerjaan.isNotEmpty ? r.pekerjaan : existingWarga.pekerjaan,
              ),
              noTelepon: Value(
                r.noTelepon.isNotEmpty ? r.noTelepon : existingWarga.noTelepon,
              ),
              updatedAt: Value(DateTime.now().toIso8601String()),
            ),
          );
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
