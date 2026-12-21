import 'dart:isolate';
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../constants/dukcapil_constants.dart';
import '../database/app_database.dart';
import '../database/daos/kk_dao.dart';
import '../database/daos/mutasi_dao.dart';
import '../database/daos/pbb_dao.dart';
import '../database/daos/statistik_dao.dart';
import '../models/pbb_models.dart';
import '../models/report_models.dart';
import '../services/preferences_service.dart';
import '../utils/age_calculator.dart';
import '../utils/data_normalizer.dart';
import '../utils/nop_formatter.dart';

/// Mesin pembangkit PDF Vektor (A4 & F4/Folio) dengan dukungan Sensor NIK/No. KK.
/// Seluruh pembangkitan berjalan di Worker Isolate (`Isolate.run`) agar UI tetap 60/120 FPS.
class PdfReportService {
  PdfReportService._();

  static const PdfPageFormat _f4Format = PdfPageFormat(
    215 * PdfPageFormat.mm,
    330 * PdfPageFormat.mm,
    marginAll: 16 * PdfPageFormat.mm,
  );

  static const PdfColor _ink = PdfColor.fromInt(0xFF232425);
  static const PdfColor _muted = PdfColor.fromInt(0xFF666460);
  static const PdfColor _border = PdfColor.fromInt(0xFFD6D2C9);
  static const PdfColor _headerBg = PdfColor.fromInt(0xFFF1EEE8);
  static const PdfColor _zebraBg = PdfColor.fromInt(0xFFFAF9F6);

  static PdfPageFormat resolvePageFormat(
    ReportOptions options, {
    required bool preferLandscape,
  }) {
    final base = options.paperSize == ReportPaperSize.f4
        ? _f4Format
        : PdfPageFormat.a4.copyWith(
            marginLeft: 16 * PdfPageFormat.mm,
            marginRight: 16 * PdfPageFormat.mm,
            marginTop: 16 * PdfPageFormat.mm,
            marginBottom: 16 * PdfPageFormat.mm,
          );

    final useLandscape = switch (options.orientation) {
      ReportOrientation.landscape => true,
      ReportOrientation.portrait => false,
      ReportOrientation.auto => preferLandscape,
    };

    return useLandscape ? base.landscape : base;
  }

  static String _formatId(String raw, bool mask) {
    if (raw.isEmpty) return '-';
    return mask ? DataNormalizer.maskIdentity16(raw) : raw;
  }

  static pw.Widget _buildKopHeader({
    required ProfilWilayah profil,
    required String title,
    required String subtitle,
    required String printedDate,
  }) {
    final wilayahSub = [
      if (profil.defaultKelurahan.isNotEmpty) 'Kel. ${profil.defaultKelurahan}',
      if (profil.defaultKecamatan.isNotEmpty) 'Kec. ${profil.defaultKecamatan}',
      if (profil.defaultKabupaten.isNotEmpty) profil.defaultKabupaten,
      if (profil.defaultProvinsi.isNotEmpty) profil.defaultProvinsi,
    ].join(' · ');

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    profil.namaWilayah.toUpperCase(),
                    style: pw.TextStyle(
                      fontSize: 13,
                      fontWeight: pw.FontWeight.bold,
                      color: _ink,
                    ),
                  ),
                  if (wilayahSub.isNotEmpty)
                    pw.Text(
                      wilayahSub,
                      style: const pw.TextStyle(fontSize: 8.5, color: _muted),
                    ),
                ],
              ),
            ),
            pw.Text(
              'Tanggal cetak: $printedDate',
              style: const pw.TextStyle(fontSize: 8, color: _muted),
            ),
          ],
        ),
        pw.SizedBox(height: 6),
        pw.Divider(color: _ink, thickness: 1.2, height: 1),
        pw.SizedBox(height: 10),
        pw.Text(
          title,
          style: pw.TextStyle(
            fontSize: 12,
            fontWeight: pw.FontWeight.bold,
            color: _ink,
          ),
        ),
        if (subtitle.isNotEmpty) ...[
          pw.SizedBox(height: 2),
          pw.Text(
            subtitle,
            style: const pw.TextStyle(fontSize: 8.5, color: _muted),
          ),
        ],
        pw.SizedBox(height: 10),
      ],
    );
  }

  static pw.Widget _buildFooter(pw.Context ctx) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(top: 6),
      decoration: const pw.BoxDecoration(
        border: pw.Border(top: pw.BorderSide(color: _border, width: 0.6)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'Dicetak dari Aplikasi Anduk (Administrasi Kependudukan)',
            style: const pw.TextStyle(fontSize: 7.5, color: _muted),
          ),
          pw.Text(
            'Hal. ${ctx.pageNumber} dari ${ctx.pagesCount}',
            style: const pw.TextStyle(fontSize: 7.5, color: _muted),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildSignatureBlock(
    ReportOptions options,
    ProfilWilayah profil,
    String printedDate,
  ) {
    if (!options.includeSignatureBlock) return pw.SizedBox();
    final place = profil.defaultKelurahan.isNotEmpty
        ? profil.defaultKelurahan
        : (profil.defaultKabupaten.isNotEmpty
            ? profil.defaultKabupaten
            : profil.namaWilayah);

    return pw.Align(
      alignment: pw.Alignment.centerRight,
      child: pw.Container(
        width: 190,
        margin: const pw.EdgeInsets.only(top: 22),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            pw.Text(
              '$place, $printedDate',
              style: const pw.TextStyle(fontSize: 8.5, color: _ink),
            ),
            pw.SizedBox(height: 2),
            pw.Text(
              options.signerTitle,
              style: pw.TextStyle(
                fontSize: 8.5,
                fontWeight: pw.FontWeight.bold,
                color: _ink,
              ),
              textAlign: pw.TextAlign.center,
            ),
            pw.SizedBox(height: 44),
            pw.Text(
              options.signerName.trim().isNotEmpty
                  ? options.signerName.trim()
                  : '( ........................................ )',
              style: pw.TextStyle(
                fontSize: 8.5,
                fontWeight: pw.FontWeight.bold,
                color: _ink,
              ),
              textAlign: pw.TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// 1. Laporan Daftar Warga / Buku Induk / Buku Penduduk Sementara
  static Future<Uint8List> buildDaftarWargaReport({
    required List<ReportWargaItem> rows,
    required ProfilWilayah profil,
    required ReportOptions options,
  }) {
    return Isolate.run(() {
      final printedDate = DataNormalizer.formatDateId(
        DataNormalizer.toIsoDate(DateTime.now()),
      );
      final cols = options.columns.isEmpty
          ? ReportOptions.defaultRingkasColumns
          : options.columns;
      final pageFormat = resolvePageFormat(
        options,
        preferLandscape: cols.length > 6,
      );

      final title = options.customTitle.trim().isNotEmpty
          ? options.customTitle.trim()
          : 'DAFTAR PENDUDUK';
      final subtitle = [
        if (options.subtitleContext.isNotEmpty) options.subtitleContext,
        'Total: ${rows.length} jiwa',
        if (options.maskSensitiveIds) 'Mode Privasi: NIK/KK Disamarkan',
      ].join(' · ');

      final headers = ['No', ...cols.map(ReportOptions.columnLabel)];
      final columnWidths = <int, pw.TableColumnWidth>{
        0: const pw.FlexColumnWidth(0.55),
        for (var i = 0; i < cols.length; i++)
          i + 1: pw.FlexColumnWidth(ReportOptions.columnWeight(cols[i])),
      };

      final dataRows = <List<String>>[];
      for (var i = 0; i < rows.length; i++) {
        final w = rows[i];
        dataRows.add([
          '${i + 1}',
          ...cols.map((col) => _wargaCell(w, col, options.maskSensitiveIds)),
        ]);
      }

      final doc = pw.Document();
      doc.addPage(
        pw.MultiPage(
          pageFormat: pageFormat,
          footer: _buildFooter,
          build: (ctx) => [
            _buildKopHeader(
              profil: profil,
              title: title,
              subtitle: subtitle,
              printedDate: printedDate,
            ),
            pw.TableHelper.fromTextArray(
              headers: headers,
              data: dataRows,
              columnWidths: columnWidths,
              border: pw.TableBorder.all(color: _border, width: 0.5),
              headerDecoration: const pw.BoxDecoration(color: _headerBg),
              headerStyle: pw.TextStyle(
                fontSize: 7.5,
                fontWeight: pw.FontWeight.bold,
                color: _ink,
              ),
              cellStyle: const pw.TextStyle(fontSize: 7.5, color: _ink),
              cellPadding: const pw.EdgeInsets.symmetric(
                horizontal: 4,
                vertical: 3.5,
              ),
              oddRowDecoration: const pw.BoxDecoration(color: _zebraBg),
              cellAlignments: {0: pw.Alignment.center},
            ),
            _buildSignatureBlock(options, profil, printedDate),
          ],
        ),
      );

      return doc.save();
    });
  }

  static String _wargaCell(ReportWargaItem w, ReportColumnKey col, bool mask) {
    return switch (col) {
      ReportColumnKey.nik => _formatId(w.nik, mask),
      ReportColumnKey.noKk => _formatId(w.noKk, mask),
      ReportColumnKey.nama => w.nama,
      ReportColumnKey.jk => w.jenisKelamin == 'Perempuan' ? 'P' : 'L',
      ReportColumnKey.ttl => [
          if (w.tempatLahir.isNotEmpty) w.tempatLahir,
          DataNormalizer.formatDateId(w.tanggalLahir),
        ].join(', '),
      ReportColumnKey.umur =>
        AgeCalculator.calculateFromIso(w.tanggalLahir)?.toShortString() ?? '-',
      ReportColumnKey.alamat => w.alamatEfektif.isEmpty ? '-' : w.alamatEfektif,
      ReportColumnKey.rtRw =>
        '${w.rtEfektif.isEmpty ? "-" : w.rtEfektif}/${w.rwEfektif.isEmpty ? "-" : w.rwEfektif}',
      ReportColumnKey.statusDomisili =>
        w.statusDomisili == StatusDomisili.domisili ? 'Domisili' : 'Rantau',
      ReportColumnKey.hunian => JenisHunian.labelOf(w.jenisHunian),
      ReportColumnKey.hubungan => w.hubunganKeluarga,
      ReportColumnKey.kawin => w.statusPerkawinan,
      ReportColumnKey.pendidikan => w.pendidikan,
      ReportColumnKey.pekerjaan => w.pekerjaan,
      ReportColumnKey.agama => w.agama,
      ReportColumnKey.telepon => w.noTelepon.isEmpty ? '-' : w.noTelepon,
      ReportColumnKey.namaAyah => w.namaAyah.isEmpty ? '-' : w.namaAyah,
      ReportColumnKey.namaIbu => w.namaIbu.isEmpty ? '-' : w.namaIbu,
    };
  }

  /// 2. Laporan Rekapitulasi Statistik Demografi (Agregat tanpa PII)
  static Future<Uint8List> buildStatistikReport({
    required StatistikOverviewDto stats,
    required ProfilWilayah profil,
    required ReportOptions options,
  }) {
    return Isolate.run(() {
      final printedDate = DataNormalizer.formatDateId(
        DataNormalizer.toIsoDate(DateTime.now()),
      );
      final pageFormat = resolvePageFormat(options, preferLandscape: false);
      final scopeLabel = stats.scope.populasiMode == PopulationScope.domisili
          ? 'Populasi Domisili Fisik'
          : 'Populasi KTP Setempat';

      pw.Widget sectionTitle(String text) => pw.Padding(
            padding: const pw.EdgeInsets.only(top: 12, bottom: 5),
            child: pw.Text(
              text,
              style: pw.TextStyle(
                fontSize: 9.5,
                fontWeight: pw.FontWeight.bold,
                color: _ink,
              ),
            ),
          );

      pw.Widget miniTable(List<String> headers, List<List<String>> data) {
        return pw.TableHelper.fromTextArray(
          headers: headers,
          data: data,
          border: pw.TableBorder.all(color: _border, width: 0.5),
          headerDecoration: const pw.BoxDecoration(color: _headerBg),
          headerStyle: pw.TextStyle(
            fontSize: 8,
            fontWeight: pw.FontWeight.bold,
            color: _ink,
          ),
          cellStyle: const pw.TextStyle(fontSize: 8, color: _ink),
          cellPadding: const pw.EdgeInsets.symmetric(
            horizontal: 6,
            vertical: 3.5,
          ),
          oddRowDecoration: const pw.BoxDecoration(color: _zebraBg),
        );
      }

      final doc = pw.Document();
      doc.addPage(
        pw.MultiPage(
          pageFormat: pageFormat,
          footer: _buildFooter,
          build: (ctx) => [
            _buildKopHeader(
              profil: profil,
              title: options.customTitle.trim().isNotEmpty
                  ? options.customTitle.trim()
                  : 'LAPORAN REKAPITULASI STATISTIK DEMOGRAFI',
              subtitle:
                  'Ruang Lingkup: $scopeLabel · Tanpa Data Identitas Pribadi (Agregat)',
              printedDate: printedDate,
            ),
            sectionTitle('1. Ringkasan Populasi Utama'),
            miniTable(
              ['Indikator', 'Jumlah', 'Keterangan'],
              [
                ['Total Penduduk', '${stats.totalJiwa} jiwa', scopeLabel],
                [
                  'Laki-laki / Perempuan',
                  '${stats.lakiLaki} L / ${stats.perempuan} P',
                  'Komposisi gender aktif',
                ],
                ['Jumlah Kartu Keluarga', '${stats.totalKk} KK', 'KK beranggota aktif'],
                ['Wajib KTP (>= 17 Thn)', '${stats.wajibKtpCount} jiwa', 'Estimasi DPT / KTP'],
                [
                  'Usia Produktif (15-64 Thn)',
                  '${stats.usiaProduktifCount} jiwa',
                  'Rasio ketergantungan: ${stats.dependencyRatio.toStringAsFixed(1)}%',
                ],
              ],
            ),
            sectionTitle('2. Distribusi Kelompok Usia × Jenis Kelamin'),
            miniTable(
              ['Kategori Usia', 'Rentang', 'Laki-laki', 'Perempuan', 'Total'],
              stats.ageBuckets
                  .map(
                    (b) => [
                      b.category.label,
                      b.category.rangeLabel.replaceAll('–', '-'),
                      '${b.lakiLaki}',
                      '${b.perempuan}',
                      '${b.total}',
                    ],
                  )
                  .toList(),
            ),
            if (stats.byWilayah.isNotEmpty) ...[
              sectionTitle('3. Sebaran Penduduk per Wilayah RT / RW'),
              miniTable(
                ['Wilayah', 'Laki-laki', 'Perempuan', 'Total Jiwa', 'Jumlah KK'],
                stats.byWilayah
                    .map(
                      (r) => [
                        r.label,
                        '${r.lakiLaki}',
                        '${r.perempuan}',
                        '${r.total}',
                        '${r.jumlahKk}',
                      ],
                    )
                    .toList(),
              ),
            ],
            if (stats.byPendidikan.isNotEmpty) ...[
              sectionTitle('4. Pendidikan Terakhir'),
              miniTable(
                ['Jenjang Pendidikan', 'Jumlah Jiwa'],
                stats.byPendidikan.map((e) => [e.label, '${e.count}']).toList(),
              ),
            ],
            if (stats.byPekerjaan.isNotEmpty) ...[
              sectionTitle('5. Pekerjaan Utama'),
              miniTable(
                ['Pekerjaan', 'Jumlah Jiwa'],
                stats.byPekerjaan.map((e) => [e.label, '${e.count}']).toList(),
              ),
            ],
            if (stats.byAgama.isNotEmpty) ...[
              sectionTitle('6. Agama & Status Perkawinan'),
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    child: miniTable(
                      ['Agama', 'Jiwa'],
                      stats.byAgama.map((e) => [e.label, '${e.count}']).toList(),
                    ),
                  ),
                  pw.SizedBox(width: 10),
                  pw.Expanded(
                    child: miniTable(
                      ['Status Kawin', 'Jiwa'],
                      stats.byPerkawinan
                          .map((e) => [e.label, '${e.count}'])
                          .toList(),
                    ),
                  ),
                ],
              ),
            ],
            _buildSignatureBlock(options, profil, printedDate),
          ],
        ),
      );

      return doc.save();
    });
  }

  /// 3. Laporan Rekapitulasi Kartu Keluarga (grup per KK dengan anti-orphan header)
  static Future<Uint8List> buildRekapKkReport({
    required List<KkDetailDto> families,
    required ProfilWilayah profil,
    required ReportOptions options,
  }) {
    return Isolate.run(() {
      final printedDate = DataNormalizer.formatDateId(
        DataNormalizer.toIsoDate(DateTime.now()),
      );
      final pageFormat = resolvePageFormat(options, preferLandscape: false);

      final doc = pw.Document();
      doc.addPage(
        pw.MultiPage(
          pageFormat: pageFormat,
          footer: _buildFooter,
          build: (ctx) => [
            _buildKopHeader(
              profil: profil,
              title: options.customTitle.trim().isNotEmpty
                  ? options.customTitle.trim()
                  : 'REKAPITULASI KARTU KELUARGA',
              subtitle:
                  'Total ${families.length} Kartu Keluarga Aktif${options.maskSensitiveIds ? " · Mode Privasi Aktif" : ""}',
              printedDate: printedDate,
            ),
            ...families.map((fam) {
              final kk = fam.kk;
              return pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 12),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                  children: [
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      decoration: const pw.BoxDecoration(
                        color: _headerBg,
                        border: pw.Border(
                          top: pw.BorderSide(color: _border, width: 0.6),
                          left: pw.BorderSide(color: _border, width: 0.6),
                          right: pw.BorderSide(color: _border, width: 0.6),
                        ),
                      ),
                      child: pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text(
                            'No. KK: ${_formatId(kk.noKk, options.maskSensitiveIds)}',
                            style: pw.TextStyle(
                              fontSize: 8.5,
                              fontWeight: pw.FontWeight.bold,
                              color: _ink,
                            ),
                          ),
                          pw.Text(
                            'RT ${kk.rt}/${kk.rw} · ${kk.alamat}',
                            style: const pw.TextStyle(fontSize: 8, color: _muted),
                          ),
                        ],
                      ),
                    ),
                    pw.TableHelper.fromTextArray(
                      headers: const ['No', 'Nama', 'NIK', 'L/P', 'Hubungan', 'Usia'],
                      data: [
                        for (var i = 0; i < fam.anggotaAktif.length; i++)
                          [
                            '${i + 1}',
                            fam.anggotaAktif[i].nama,
                            _formatId(
                              fam.anggotaAktif[i].nik,
                              options.maskSensitiveIds,
                            ),
                            fam.anggotaAktif[i].jenisKelamin == 'Perempuan'
                                ? 'P'
                                : 'L',
                            fam.anggotaAktif[i].hubunganKeluarga,
                            AgeCalculator.calculateFromIso(
                                  fam.anggotaAktif[i].tanggalLahir,
                                )?.toShortString() ??
                                '-',
                          ],
                      ],
                      columnWidths: const {
                        0: pw.FlexColumnWidth(0.5),
                        1: pw.FlexColumnWidth(2.4),
                        2: pw.FlexColumnWidth(2.0),
                        3: pw.FlexColumnWidth(0.6),
                        4: pw.FlexColumnWidth(1.5),
                        5: pw.FlexColumnWidth(1.0),
                      },
                      border: pw.TableBorder.all(color: _border, width: 0.5),
                      headerStyle: pw.TextStyle(
                        fontSize: 7.5,
                        fontWeight: pw.FontWeight.bold,
                        color: _ink,
                      ),
                      cellStyle: const pw.TextStyle(fontSize: 7.5, color: _ink),
                      cellPadding: const pw.EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 3,
                      ),
                    ),
                  ],
                ),
              );
            }),
            _buildSignatureBlock(options, profil, printedDate),
          ],
        ),
      );

      return doc.save();
    });
  }

  /// 4. Laporan Buku Mutasi Penduduk
  static Future<Uint8List> buildBukuMutasiReport({
    required List<BukuMutasiItemDto> items,
    required String periodLabel,
    required ProfilWilayah profil,
    required ReportOptions options,
  }) {
    return Isolate.run(() {
      final printedDate = DataNormalizer.formatDateId(
        DataNormalizer.toIsoDate(DateTime.now()),
      );
      final pageFormat = resolvePageFormat(options, preferLandscape: true);

      final doc = pw.Document();
      doc.addPage(
        pw.MultiPage(
          pageFormat: pageFormat,
          footer: _buildFooter,
          build: (ctx) => [
            _buildKopHeader(
              profil: profil,
              title: options.customTitle.trim().isNotEmpty
                  ? options.customTitle.trim()
                  : 'BUKU MUTASI PENDUDUK',
              subtitle: 'Periode: $periodLabel · Total ${items.length} catatan',
              printedDate: printedDate,
            ),
            pw.TableHelper.fromTextArray(
              headers: const [
                'No',
                'Tanggal',
                'Jenis Mutasi',
                'Nama Warga',
                'NIK',
                'L/P',
                'Alamat Terkait / Keterangan',
              ],
              data: [
                for (var i = 0; i < items.length; i++)
                  [
                    '${i + 1}',
                    DataNormalizer.formatDateId(items[i].log.tanggalMutasi),
                    JenisMutasi.description(items[i].log.jenisMutasi),
                    items[i].namaWarga,
                    _formatId(items[i].nik, options.maskSensitiveIds),
                    items[i].jenisKelamin == 'Perempuan' ? 'P' : 'L',
                    [
                      if (items[i].log.alamatTerkait.isNotEmpty)
                        items[i].log.alamatTerkait,
                      if (items[i].log.keterangan.isNotEmpty)
                        items[i].log.keterangan,
                    ].join(' · '),
                  ],
              ],
              border: pw.TableBorder.all(color: _border, width: 0.5),
              headerDecoration: const pw.BoxDecoration(color: _headerBg),
              headerStyle: pw.TextStyle(
                fontSize: 7.5,
                fontWeight: pw.FontWeight.bold,
                color: _ink,
              ),
              cellStyle: const pw.TextStyle(fontSize: 7.5, color: _ink),
              cellPadding: const pw.EdgeInsets.symmetric(
                horizontal: 5,
                vertical: 3.5,
              ),
              oddRowDecoration: const pw.BoxDecoration(color: _zebraBg),
            ),
            _buildSignatureBlock(options, profil, printedDate),
          ],
        ),
      );

      return doc.save();
    });
  }

  /// 5. Laporan Buku Register Surat Keluar
  static Future<Uint8List> buildRegisterSuratReport({
    required List<LogSuratRow> logs,
    required ProfilWilayah profil,
    required ReportOptions options,
  }) {
    return Isolate.run(() {
      final printedDate = DataNormalizer.formatDateId(
        DataNormalizer.toIsoDate(DateTime.now()),
      );
      final pageFormat = resolvePageFormat(options, preferLandscape: true);

      final doc = pw.Document();
      doc.addPage(
        pw.MultiPage(
          pageFormat: pageFormat,
          footer: _buildFooter,
          build: (ctx) => [
            _buildKopHeader(
              profil: profil,
              title: options.customTitle.trim().isNotEmpty
                  ? options.customTitle.trim()
                  : 'BUKU REGISTER SURAT KELUAR',
              subtitle: 'Total ${logs.length} surat diterbitkan',
              printedDate: printedDate,
            ),
            pw.TableHelper.fromTextArray(
              headers: const [
                'No',
                'Tanggal',
                'Nomor Surat',
                'Jenis Surat',
                'Pemohon',
                'NIK',
                'Keperluan',
              ],
              data: [
                for (var i = 0; i < logs.length; i++)
                  [
                    '${i + 1}',
                    DataNormalizer.formatDateId(logs[i].tanggalTerbit),
                    logs[i].nomorSurat,
                    logs[i].namaJenisSurat,
                    logs[i].namaWargaSnapshot,
                    _formatId(
                      logs[i].nikWargaSnapshot,
                      options.maskSensitiveIds,
                    ),
                    logs[i].keperluan.isEmpty ? '-' : logs[i].keperluan,
                  ],
              ],
              border: pw.TableBorder.all(color: _border, width: 0.5),
              headerDecoration: const pw.BoxDecoration(color: _headerBg),
              headerStyle: pw.TextStyle(
                fontSize: 7.5,
                fontWeight: pw.FontWeight.bold,
                color: _ink,
              ),
              cellStyle: const pw.TextStyle(fontSize: 7.5, color: _ink),
              cellPadding: const pw.EdgeInsets.symmetric(
                horizontal: 5,
                vertical: 3.5,
              ),
              oddRowDecoration: const pw.BoxDecoration(color: _zebraBg),
            ),
            _buildSignatureBlock(options, profil, printedDate),
          ],
        ),
      );

      return doc.save();
    });
  }

  /// 6. Lembar Biodata Warga Satuan
  static Future<Uint8List> buildBiodataSatuanReport({
    required ReportWargaItem warga,
    required ProfilWilayah profil,
    required ReportOptions options,
  }) {
    return Isolate.run(() {
      final printedDate = DataNormalizer.formatDateId(
        DataNormalizer.toIsoDate(DateTime.now()),
      );
      final pageFormat = resolvePageFormat(options, preferLandscape: false);
      final age = AgeCalculator.calculateFromIso(warga.tanggalLahir);

      final rows = <List<String>>[
        ['NIK', _formatId(warga.nik, options.maskSensitiveIds)],
        ['No. Kartu Keluarga', _formatId(warga.noKk, options.maskSensitiveIds)],
        ['Nama Lengkap', warga.nama],
        ['Jenis Kelamin', warga.jenisKelamin],
        [
          'Tempat, Tanggal Lahir',
          '${warga.tempatLahir}, ${DataNormalizer.formatDateId(warga.tanggalLahir)}',
        ],
        ['Usia', age?.toLongString() ?? '-'],
        ['Agama', warga.agama],
        ['Golongan Darah', warga.golonganDarah],
        ['Status Perkawinan', warga.statusPerkawinan],
        ['Hubungan Keluarga', warga.hubunganKeluarga],
        ['Pendidikan Terakhir', warga.pendidikan],
        ['Pekerjaan', warga.pekerjaan],
        ['Kewarganegaraan', warga.kewarganegaraan],
        [
          'Alamat Domisili',
          '${warga.alamatEfektif} · RT ${warga.rtEfektif}/${warga.rwEfektif}',
        ],
        [
          'Status KTP & Domisili',
          '${warga.statusKtp == StatusKtp.setempat ? "KTP Setempat" : "KTP Luar"} · '
              '${warga.statusDomisili == StatusDomisili.domisili ? "Domisili" : "Non-Domisili"} · '
              '${JenisHunian.labelOf(warga.jenisHunian)}',
        ],
        if (warga.alamatLuar.isNotEmpty) ['Alamat Luar / Asal', warga.alamatLuar],
        if (warga.noTelepon.isNotEmpty) ['No. Telepon / WA', warga.noTelepon],
        ['Nama Ayah / Ibu', '${warga.namaAyah} / ${warga.namaIbu}'],
      ];

      final doc = pw.Document();
      doc.addPage(
        pw.MultiPage(
          pageFormat: pageFormat,
          footer: _buildFooter,
          build: (ctx) => [
            _buildKopHeader(
              profil: profil,
              title: 'LEMBAR BIODATA PENDUDUK',
              subtitle: warga.nama,
              printedDate: printedDate,
            ),
            pw.TableHelper.fromTextArray(
              headers: const ['Field', 'Keterangan'],
              data: rows,
              columnWidths: const {
                0: pw.FlexColumnWidth(1.5),
                1: pw.FlexColumnWidth(3.0),
              },
              border: pw.TableBorder.all(color: _border, width: 0.5),
              headerDecoration: const pw.BoxDecoration(color: _headerBg),
              headerStyle: pw.TextStyle(
                fontSize: 8.5,
                fontWeight: pw.FontWeight.bold,
                color: _ink,
              ),
              cellStyle: const pw.TextStyle(fontSize: 8.5, color: _ink),
              cellPadding: const pw.EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 5,
              ),
              oddRowDecoration: const pw.BoxDecoration(color: _zebraBg),
            ),
            _buildSignatureBlock(options, profil, printedDate),
          ],
        ),
      );

      return doc.save();
    });
  }

  /// 7. Daftar Distribusi SPPT PBB Tahunan (Grup per Penerima + Kolom Tanda Terima)
  static Future<Uint8List> buildDistribusiPbbReport({
    required List<SpptDetailItem> items,
    required int tahunPajak,
    required ProfilWilayah profil,
    required ReportOptions options,
  }) {
    return Isolate.run(() {
      final printedDate = DataNormalizer.formatDateId(
        DataNormalizer.toIsoDate(DateTime.now()),
      );
      final pageFormat = resolvePageFormat(options, preferLandscape: true);
      final groups = PbbDao.groupItemsByPenerima(items);

      final dataRows = <List<String>>[];
      var idx = 1;
      for (final g in groups) {
        for (var i = 0; i < g.items.length; i++) {
          final it = g.items[i];
          final statusText = switch (it.statusDistribusi) {
            PbbStatusDistribusi.dibagikan => 'Dibagikan',
            PbbStatusDistribusi.dititipkan => it.diterimaOleh.isNotEmpty
                ? 'Titip (${it.diterimaOleh})'
                : 'Dititipkan',
            PbbStatusDistribusi.bermasalah => 'Bermasalah',
            PbbStatusDistribusi.belum => 'Belum',
          };
          dataRows.add([
            '${idx++}',
            i == 0 ? g.namaPenerima : '',
            NopFormatter.format(it.nop),
            it.namaPemilikEfektif.isEmpty ? '-' : it.namaPemilikEfektif,
            it.alamatObjek.isEmpty ? '-' : it.alamatObjek,
            it.displayRtRw.isEmpty ? '-' : it.displayRtRw,
            statusText,
            it.tanggalDibagikan != null
                ? DataNormalizer.formatDateId(it.tanggalDibagikan!)
                : '',
          ]);
        }
      }

      final doc = pw.Document();
      doc.addPage(
        pw.MultiPage(
          pageFormat: pageFormat,
          footer: _buildFooter,
          build: (ctx) => [
            _buildKopHeader(
              profil: profil,
              title: options.customTitle.trim().isNotEmpty
                  ? options.customTitle.trim()
                  : 'DAFTAR DISTRIBUSI SPPT PBB TAHUN $tahunPajak',
              subtitle:
                  'Total ${items.length} SPPT (${groups.length} penerima)'
                  '${options.subtitleContext.isNotEmpty ? " · ${options.subtitleContext}" : ""}',
              printedDate: printedDate,
            ),
            pw.TableHelper.fromTextArray(
              headers: const [
                'No',
                'Penerima SPPT',
                'NOP',
                'Pemilik SPPT',
                'Alamat Objek',
                'RT/RW',
                'Status',
                'Tgl / Paraf',
              ],
              data: dataRows,
              columnWidths: const {
                0: pw.FlexColumnWidth(0.5),
                1: pw.FlexColumnWidth(1.8),
                2: pw.FlexColumnWidth(2.3),
                3: pw.FlexColumnWidth(1.7),
                4: pw.FlexColumnWidth(2.0),
                5: pw.FlexColumnWidth(1.0),
                6: pw.FlexColumnWidth(1.2),
                7: pw.FlexColumnWidth(1.2),
              },
              border: pw.TableBorder.all(color: _border, width: 0.5),
              headerDecoration: const pw.BoxDecoration(color: _headerBg),
              headerStyle: pw.TextStyle(
                fontSize: 7.5,
                fontWeight: pw.FontWeight.bold,
                color: _ink,
              ),
              cellStyle: const pw.TextStyle(fontSize: 7.2, color: _ink),
              cellPadding: const pw.EdgeInsets.symmetric(
                horizontal: 4,
                vertical: 3.5,
              ),
              oddRowDecoration: const pw.BoxDecoration(color: _zebraBg),
              cellAlignments: {0: pw.Alignment.center},
            ),
            _buildSignatureBlock(options, profil, printedDate),
          ],
        ),
      );

      return doc.save();
    });
  }

  /// 8. Rekapitulasi Progres & Daftar SPPT Belum Dibagikan / Bermasalah per Tahun & RT/RW
  static Future<Uint8List> buildRekapPbbReport({
    required List<SpptDetailItem> items,
    required PbbSummaryDto summary,
    required ProfilWilayah profil,
    required ReportOptions options,
  }) {
    return Isolate.run(() {
      final printedDate = DataNormalizer.formatDateId(
        DataNormalizer.toIsoDate(DateTime.now()),
      );
      final pageFormat = resolvePageFormat(options, preferLandscape: false);

      // Agregasi per RT/RW
      final perWilayah = <String, List<SpptDetailItem>>{};
      for (final it in items) {
        final key = it.displayRtRw.isEmpty ? 'Tanpa RT/RW' : it.displayRtRw;
        perWilayah.putIfAbsent(key, () => <SpptDetailItem>[]).add(it);
      }
      final wilayahKeys = perWilayah.keys.toList()..sort();

      final pendingItems = items
          .where(
            (e) =>
                e.statusDistribusi == PbbStatusDistribusi.belum ||
                e.statusDistribusi == PbbStatusDistribusi.bermasalah,
          )
          .toList();

      pw.Widget sectionTitle(String text) => pw.Padding(
            padding: const pw.EdgeInsets.only(top: 12, bottom: 5),
            child: pw.Text(
              text,
              style: pw.TextStyle(
                fontSize: 9.5,
                fontWeight: pw.FontWeight.bold,
                color: _ink,
              ),
            ),
          );

      final doc = pw.Document();
      doc.addPage(
        pw.MultiPage(
          pageFormat: pageFormat,
          footer: _buildFooter,
          build: (ctx) => [
            _buildKopHeader(
              profil: profil,
              title: options.customTitle.trim().isNotEmpty
                  ? options.customTitle.trim()
                  : 'REKAPITULASI DISTRIBUSI SPPT PBB TAHUN ${summary.tahunPajak}',
              subtitle:
                  'Tersalurkan ${summary.tersalurkan} dari ${summary.totalSppt} SPPT (${summary.progressPercent}%)',
              printedDate: printedDate,
            ),
            sectionTitle('1. Ringkasan Status Distribusi'),
            pw.TableHelper.fromTextArray(
              headers: const ['Status Distribusi', 'Jumlah SPPT', 'Keterangan'],
              data: [
                [
                  'Dibagikan Langsung',
                  '${summary.dibagikan}',
                  'Sudah diterima langsung oleh penerima',
                ],
                [
                  'Dititipkan',
                  '${summary.dititipkan}',
                  'Diserahkan melalui keluarga/tetangga/perwakilan',
                ],
                [
                  'Belum Dibagikan',
                  '${summary.belum}',
                  'Menunggu penyaluran ke penerima',
                ],
                [
                  'Bermasalah',
                  '${summary.bermasalah}',
                  'Pindah / tidak ditemukan / perlu tindak lanjut',
                ],
                [
                  'TOTAL SPPT TAHUN ${summary.tahunPajak}',
                  '${summary.totalSppt}',
                  'Progres tersalurkan: ${summary.progressPercent}%',
                ],
              ],
              border: pw.TableBorder.all(color: _border, width: 0.5),
              headerDecoration: const pw.BoxDecoration(color: _headerBg),
              headerStyle: pw.TextStyle(
                fontSize: 8,
                fontWeight: pw.FontWeight.bold,
                color: _ink,
              ),
              cellStyle: const pw.TextStyle(fontSize: 8, color: _ink),
              cellPadding: const pw.EdgeInsets.symmetric(
                horizontal: 6,
                vertical: 3.5,
              ),
              oddRowDecoration: const pw.BoxDecoration(color: _zebraBg),
            ),
            if (wilayahKeys.isNotEmpty) ...[
              sectionTitle('2. Progres Distribusi per Wilayah RT / RW'),
              pw.TableHelper.fromTextArray(
                headers: const [
                  'Wilayah',
                  'Total',
                  'Dibagikan',
                  'Dititipkan',
                  'Belum',
                  'Bermasalah',
                ],
                data: wilayahKeys.map((k) {
                  final list = perWilayah[k]!;
                  final d = list
                      .where((e) => e.statusDistribusi == PbbStatusDistribusi.dibagikan)
                      .length;
                  final t = list
                      .where((e) => e.statusDistribusi == PbbStatusDistribusi.dititipkan)
                      .length;
                  final b = list
                      .where((e) => e.statusDistribusi == PbbStatusDistribusi.belum)
                      .length;
                  final m = list
                      .where((e) => e.statusDistribusi == PbbStatusDistribusi.bermasalah)
                      .length;
                  return [k, '${list.length}', '$d', '$t', '$b', '$m'];
                }).toList(),
                border: pw.TableBorder.all(color: _border, width: 0.5),
                headerDecoration: const pw.BoxDecoration(color: _headerBg),
                headerStyle: pw.TextStyle(
                  fontSize: 8,
                  fontWeight: pw.FontWeight.bold,
                  color: _ink,
                ),
                cellStyle: const pw.TextStyle(fontSize: 8, color: _ink),
                cellPadding: const pw.EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 3.5,
                ),
                oddRowDecoration: const pw.BoxDecoration(color: _zebraBg),
              ),
            ],
            if (pendingItems.isNotEmpty) ...[
              sectionTitle(
                '3. Daftar Tindak Lanjut (Belum Dibagikan & Bermasalah: ${pendingItems.length} SPPT)',
              ),
              pw.TableHelper.fromTextArray(
                headers: const [
                  'No',
                  'NOP',
                  'Penerima / Pemilik',
                  'RT/RW',
                  'Status',
                  'Keterangan',
                ],
                data: [
                  for (var i = 0; i < pendingItems.length; i++)
                    [
                      '${i + 1}',
                      NopFormatter.format(pendingItems[i].nop),
                      pendingItems[i].displayPenerima,
                      pendingItems[i].displayRtRw.isEmpty
                          ? '-'
                          : pendingItems[i].displayRtRw,
                      pendingItems[i].statusDistribusi.label,
                      pendingItems[i].keterangan.isEmpty
                          ? '-'
                          : pendingItems[i].keterangan,
                    ],
                ],
                columnWidths: const {
                  0: pw.FlexColumnWidth(0.5),
                  1: pw.FlexColumnWidth(2.4),
                  2: pw.FlexColumnWidth(2.0),
                  3: pw.FlexColumnWidth(1.0),
                  4: pw.FlexColumnWidth(1.1),
                  5: pw.FlexColumnWidth(2.0),
                },
                border: pw.TableBorder.all(color: _border, width: 0.5),
                headerDecoration: const pw.BoxDecoration(color: _headerBg),
                headerStyle: pw.TextStyle(
                  fontSize: 7.5,
                  fontWeight: pw.FontWeight.bold,
                  color: _ink,
                ),
                cellStyle: const pw.TextStyle(fontSize: 7.2, color: _ink),
                cellPadding: const pw.EdgeInsets.symmetric(
                  horizontal: 4,
                  vertical: 3,
                ),
                oddRowDecoration: const pw.BoxDecoration(color: _zebraBg),
              ),
            ],
            _buildSignatureBlock(options, profil, printedDate),
          ],
        ),
      );

      return doc.save();
    });
  }
}
