import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/database/daos/statistik_dao.dart';
import '../../core/models/pbb_models.dart';
import '../../core/models/report_models.dart';
import '../../core/providers/app_providers.dart';
import '../../core/services/excel_service.dart';
import '../../core/services/pdf_report_service.dart';
import '../../core/utils/data_normalizer.dart';
import '../../shared/widgets/cozy_dropdown_field.dart';
import '../../shared/widgets/cozy_grouped_card.dart';
import '../../shared/widgets/cozy_segmented_pill.dart';
import '../warga/warga_list_providers.dart';

/// Pusat Cetak PDF Vektor (A4 / F4 + Toggle Samarkan NIK/KK) & Export Excel.
class ReportCenterScreen extends ConsumerStatefulWidget {
  const ReportCenterScreen({
    super.key,
    this.initialType = ReportType.daftarWarga,
  });

  final ReportType initialType;

  @override
  ConsumerState<ReportCenterScreen> createState() => _ReportCenterScreenState();
}

class _ReportCenterScreenState extends ConsumerState<ReportCenterScreen> {
  static const List<String> _bulanNames = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  late ReportType _type;
  ReportOptions _options = const ReportOptions();
  ReportColumnPreset _columnPreset = ReportColumnPreset.ringkas;
  final _titleCtrl = TextEditingController();
  final _signerTitleCtrl = TextEditingController(
    text: 'Ketua RT / Pengurus Wilayah',
  );
  final _signerNameCtrl = TextEditingController();
  int _mutasiYear = DateTime.now().year;
  int _mutasiMonth = 0; // 0 = Semua Bulan (1 Tahun Penuh)
  bool _busy = false;

  String get _mutasiPeriodLabel => _mutasiMonth == 0
      ? 'Tahun $_mutasiYear'
      : '${_bulanNames[_mutasiMonth - 1]} $_mutasiYear';

  @override
  void initState() {
    super.initState();
    _type = widget.initialType;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _signerTitleCtrl.dispose();
    _signerNameCtrl.dispose();
    super.dispose();
  }

  ReportOptions get _effectiveOptions => _options.copyWith(
        customTitle: _titleCtrl.text.trim(),
        signerTitle: _signerTitleCtrl.text.trim().isEmpty
            ? 'Ketua RT / Pengurus Wilayah'
            : _signerTitleCtrl.text.trim(),
        signerName: _signerNameCtrl.text.trim(),
      );

  Future<Uint8List> _generatePdfBytes() async {
    final profil = ref.read(profilWilayahProvider);
    final opts = _effectiveOptions;

    switch (_type) {
      case ReportType.daftarWarga:
        final spec = ref.read(wargaFilterSpecProvider);
        final rows = await ref.read(wargaDaoProvider).getFilteredWargaForReport(
              spec,
              ageCategories: ref.read(ageCategoriesProvider),
            );
        return PdfReportService.buildDaftarWargaReport(
          rows: rows,
          profil: profil,
          options: opts.copyWith(
            subtitleContext: 'Klasifikasi: ${presetDisplayLabel(spec.klasifikasi)}',
          ),
        );
      case ReportType.rekapStatistik:
        final scope = StatistikScope(
          populasiMode: ref.read(berandaScopeProvider),
          tahunMutasi: DateTime.now().year,
        );
        final stats = await ref
            .read(statistikDaoProvider)
            .getStatistikOverviewOnce(
              scope,
              ageCategories: ref.read(ageCategoriesProvider),
            );
        return PdfReportService.buildStatistikReport(
          stats: stats,
          profil: profil,
          options: opts,
        );
      case ReportType.rekapKk:
        final families =
            await ref.read(kkDaoProvider).getAllKkWithMembersForReport();
        return PdfReportService.buildRekapKkReport(
          families: families,
          profil: profil,
          options: opts,
        );
      case ReportType.bukuMutasi:
        final items = await ref
            .read(mutasiDaoProvider)
            .watchBukuMutasi(
              year: _mutasiYear,
              month: _mutasiMonth == 0 ? null : _mutasiMonth,
            )
            .first;
        return PdfReportService.buildBukuMutasiReport(
          items: items,
          periodLabel: _mutasiPeriodLabel,
          profil: profil,
          options: opts,
        );
      case ReportType.registerSurat:
        final logs = await ref.read(suratDaoProvider).getLogSuratOnce();
        return PdfReportService.buildRegisterSuratReport(
          logs: logs,
          profil: profil,
          options: opts,
        );
      case ReportType.biodataSatuan:
        final spec = ref.read(wargaFilterSpecProvider);
        final rows = await ref.read(wargaDaoProvider).getFilteredWargaForReport(
              spec,
              ageCategories: ref.read(ageCategoriesProvider),
            );
        if (rows.isEmpty) {
          throw StateError('Belum ada data warga untuk dicetak.');
        }
        return PdfReportService.buildBiodataSatuanReport(
          warga: rows.first,
          profil: profil,
          options: opts,
        );
      case ReportType.distribusiPbb:
        final spec = ref.read(pbbFilterSpecProvider);
        final items = await ref.read(pbbDaoProvider).getFilteredSpptOnce(spec);
        return PdfReportService.buildDistribusiPbbReport(
          items: items,
          tahunPajak: spec.tahunPajak,
          profil: profil,
          options: opts.copyWith(
            subtitleContext: spec.statusDistribusi != null
                ? 'Filter Status: ${spec.statusDistribusi!.label}'
                : '',
          ),
        );
      case ReportType.rekapPbb:
        final year = ref.read(pbbActiveYearProvider);
        final items = await ref
            .read(pbbDaoProvider)
            .getFilteredSpptOnce(PbbFilterSpec(tahunPajak: year));
        final summary =
            await ref.read(pbbDaoProvider).watchPbbSummary(year).first;
        return PdfReportService.buildRekapPbbReport(
          items: items,
          summary: summary,
          profil: profil,
          options: opts,
        );
    }
  }

  Future<void> _openPdfPreview() async {
    setState(() => _busy = true);
    try {
      final bytes = await _generatePdfBytes();
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => _PdfPreviewPage(
            title: _reportLabel(_type),
            pdfBytes: bytes,
            fileName:
                'Anduk_${_type.name}_${DataNormalizer.toIsoDate(DateTime.now())}.pdf',
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal membuat PDF: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _exportExcel() async {
    setState(() => _busy = true);
    try {
      final mask = _options.maskSensitiveIds;
      Uint8List bytes;
      String filename;
      final dateStr = DataNormalizer.toIsoDate(DateTime.now());

      if (_type == ReportType.bukuMutasi) {
        final items = await ref
            .read(mutasiDaoProvider)
            .watchBukuMutasi(
              year: _mutasiYear,
              month: _mutasiMonth == 0 ? null : _mutasiMonth,
            )
            .first;
        bytes = await ExcelService.exportMutasiBytes(
          items: items,
          maskSensitiveIds: mask,
        );
        final periodTag = _mutasiMonth == 0
            ? '$_mutasiYear'
            : '${_mutasiYear}_${_mutasiMonth.toString().padLeft(2, '0')}';
        filename = 'Anduk_Mutasi_${periodTag}_$dateStr.xlsx';
      } else if (_type == ReportType.registerSurat) {
        final logs = await ref.read(suratDaoProvider).getLogSuratOnce();
        bytes = await ExcelService.exportSuratBytes(
          logs: logs,
          maskSensitiveIds: mask,
        );
        filename = 'Anduk_Register_Surat_$dateStr.xlsx';
      } else if (_type == ReportType.distribusiPbb ||
          _type == ReportType.rekapPbb) {
        final spec = ref.read(pbbFilterSpecProvider);
        final items = await ref.read(pbbDaoProvider).getFilteredSpptOnce(spec);
        bytes = await ExcelService.exportPbbBytes(
          items: items,
          tahunPajak: spec.tahunPajak,
        );
        filename = 'Anduk_PBB_${spec.tahunPajak}_$dateStr.xlsx';
      } else {
        final spec = ref.read(wargaFilterSpecProvider);
        final rows = await ref.read(wargaDaoProvider).getFilteredWargaForReport(
              spec,
              ageCategories: ref.read(ageCategoriesProvider),
            );
        bytes = await ExcelService.exportWargaBytes(
          rows: rows,
          maskSensitiveIds: mask,
        );
        filename = 'Anduk_Warga_$dateStr.xlsx';
      }

      final tempDir = await getTemporaryDirectory();
      final file = File(p.join(tempDir.path, filename));
      await file.writeAsBytes(bytes, flush: true);

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: 'Export Excel dari Aplikasi Anduk',
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengekspor Excel: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cetak PDF & Export Excel')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
        children: [
          const CozySectionHeader(title: 'JENIS LAPORAN'),
          CozyGroupedCard(
            padding: const EdgeInsets.all(16),
            showDividers: false,
            children: [
              CozyDropdownField<ReportType>(
                label: 'Pilih Laporan',
                sheetSubtitle: 'Format PDF Vektor A4/F4 & Export Excel',
                value: _type,
                options: const [
                  CozyDropdownOption(
                    value: ReportType.daftarWarga,
                    label: 'Daftar Warga / Buku Induk',
                    subtitle: 'Sesuai filter aktif di tab Warga',
                  ),
                  CozyDropdownOption(
                    value: ReportType.rekapStatistik,
                    label: 'Rekapitulasi Statistik Demografi',
                    subtitle: 'Ringkasan agregat tanpa NIK/nama pribadi',
                  ),
                  CozyDropdownOption(
                    value: ReportType.rekapKk,
                    label: 'Rekapitulasi Kartu Keluarga',
                    subtitle: 'Daftar lengkap dikelompokkan per KK',
                  ),
                  CozyDropdownOption(
                    value: ReportType.bukuMutasi,
                    label: 'Buku Mutasi Penduduk',
                    subtitle: 'Rekap lahir, masuk, pindah & wafat tahun ini',
                  ),
                  CozyDropdownOption(
                    value: ReportType.registerSurat,
                    label: 'Buku Register Surat Keluar',
                    subtitle: 'Arsip nomor surat yang telah diterbitkan',
                  ),
                  CozyDropdownOption(
                    value: ReportType.distribusiPbb,
                    label: 'Daftar Distribusi SPPT PBB',
                    subtitle: 'Grup per penerima lengkap dengan kolom paraf',
                  ),
                  CozyDropdownOption(
                    value: ReportType.rekapPbb,
                    label: 'Rekapitulasi Progres SPPT PBB',
                    subtitle: 'Ringkasan per RT/RW & daftar belum dibagikan',
                  ),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _type = v);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Judul Laporan Kustom (Opsional)',
                  hintText: 'Kosongkan untuk judul standar',
                ),
              ),
            ],
          ),

          if (_type == ReportType.bukuMutasi) ...[
            const SizedBox(height: 24),
            const CozySectionHeader(title: 'PERIODE BUKU MUTASI'),
            CozyGroupedCard(
              padding: const EdgeInsets.all(16),
              showDividers: false,
              children: [
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: CozyDropdownField<int>(
                        label: 'Bulan',
                        sheetSubtitle: 'Pilih satu bulan atau 1 tahun penuh',
                        value: _mutasiMonth,
                        options: [
                          const CozyDropdownOption(
                            value: 0,
                            label: 'Semua Bulan (1 Tahun)',
                          ),
                          for (var m = 1; m <= 12; m++)
                            CozyDropdownOption(
                              value: m,
                              label: _bulanNames[m - 1],
                            ),
                        ],
                        onChanged: (v) {
                          if (v != null) setState(() => _mutasiMonth = v);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: CozyDropdownField<int>(
                        label: 'Tahun',
                        value: _mutasiYear,
                        options: [
                          for (var y = DateTime.now().year + 1;
                              y >= DateTime.now().year - 4;
                              y--)
                            CozyDropdownOption(value: y, label: '$y'),
                        ],
                        onChanged: (v) {
                          if (v != null) setState(() => _mutasiYear = v);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],

          const SizedBox(height: 24),
          const CozySectionHeader(title: 'KERTAS, ORIENTASI & PRIVASI'),
          CozyGroupedCard(
            padding: const EdgeInsets.all(18),
            showDividers: false,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Ukuran Kertas',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  CozySegmentedPill<ReportPaperSize>(
                    selected: _options.paperSize,
                    onChanged: (v) => setState(
                      () => _options = _options.copyWith(paperSize: v),
                    ),
                    items: const [
                      CozySegmentItem(value: ReportPaperSize.a4, label: 'A4'),
                      CozySegmentItem(
                        value: ReportPaperSize.f4,
                        label: 'F4 / Folio',
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              CozySegmentedPill<ReportOrientation>(
                expand: true,
                selected: _options.orientation,
                onChanged: (v) => setState(
                  () => _options = _options.copyWith(orientation: v),
                ),
                items: const [
                  CozySegmentItem(
                    value: ReportOrientation.auto,
                    label: 'Otomatis',
                  ),
                  CozySegmentItem(
                    value: ReportOrientation.portrait,
                    label: 'Portrait',
                  ),
                  CozySegmentItem(
                    value: ReportOrientation.landscape,
                    label: 'Landscape',
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Samarkan NIK & No. KK',
                  style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  'Contoh: 320115******0001 — aman dibagikan ke grup WA warga',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                value: _options.maskSensitiveIds,
                onChanged: (v) => setState(
                  () => _options = _options.copyWith(maskSensitiveIds: v),
                ),
              ),
            ],
          ),

          if (_type == ReportType.daftarWarga) ...[
            const SizedBox(height: 24),
            const CozySectionHeader(title: 'PRESET & KOLOM TABEL'),
            CozyGroupedCard(
              padding: const EdgeInsets.all(16),
              showDividers: false,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: ReportColumnPreset.values.map((p) {
                    return ChoiceChip(
                      selected: _columnPreset == p,
                      showCheckmark: false,
                      label: Text(
                        _presetColLabel(p),
                        maxLines: 1,
                        softWrap: false,
                      ),
                      onSelected: (_) {
                        setState(() {
                          _columnPreset = p;
                          _options = _options.copyWith(
                            columns: ReportOptions.columnsForPreset(p),
                          );
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: ReportColumnKey.values.map((col) {
                    final active = _options.columns.contains(col);
                    return FilterChip(
                      selected: active,
                      visualDensity: VisualDensity.compact,
                      label: Text(
                        ReportOptions.columnLabel(col),
                        maxLines: 1,
                        softWrap: false,
                      ),
                      onSelected: (v) {
                        final next = List<ReportColumnKey>.from(_options.columns);
                        if (v && !next.contains(col)) {
                          next.add(col);
                        } else if (!v && next.length > 1) {
                          next.remove(col);
                        }
                        setState(
                          () => _options = _options.copyWith(columns: next),
                        );
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ],

          const SizedBox(height: 24),
          const CozySectionHeader(title: 'BLOK TANDA TANGAN'),
          CozyGroupedCard(
            padding: const EdgeInsets.all(18),
            showDividers: false,
            children: [
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Sertakan Blok Tanda Tangan',
                  style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
                ),
                value: _options.includeSignatureBlock,
                onChanged: (v) => setState(
                  () => _options = _options.copyWith(includeSignatureBlock: v),
                ),
              ),
              if (_options.includeSignatureBlock) ...[
                const SizedBox(height: 10),
                TextField(
                  controller: _signerTitleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Jabatan Penandatangan',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _signerNameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nama Penandatangan (Opsional)',
                  ),
                ),
              ],
            ],
          ),

          const SizedBox(height: 26),
          FilledButton.icon(
            onPressed: _busy ? null : _openPdfPreview,
            icon: const Icon(Icons.picture_as_pdf_outlined),
            label: Text(_busy ? 'Menyiapkan...' : 'Pratinjau & Cetak PDF'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _busy ? null : _exportExcel,
            icon: const Icon(Icons.table_view_outlined, size: 18),
            label: const Text('Export ke Excel (.xlsx)'),
          ),
        ],
      ),
    );
  }
}

class _PdfPreviewPage extends StatelessWidget {
  const _PdfPreviewPage({
    required this.title,
    required this.pdfBytes,
    required this.fileName,
  });

  final String title;
  final Uint8List pdfBytes;
  final String fileName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: PdfPreview(
        build: (_) async => pdfBytes,
        pdfFileName: fileName,
        canChangePageFormat: false,
        canChangeOrientation: false,
        canDebug: false,
      ),
    );
  }
}

String _reportLabel(ReportType t) {
  return switch (t) {
    ReportType.daftarWarga => 'Daftar Penduduk',
    ReportType.rekapStatistik => 'Rekapitulasi Statistik',
    ReportType.rekapKk => 'Rekap Kartu Keluarga',
    ReportType.bukuMutasi => 'Buku Mutasi Penduduk',
    ReportType.registerSurat => 'Register Surat Keluar',
    ReportType.biodataSatuan => 'Biodata Penduduk',
    ReportType.distribusiPbb => 'Daftar Distribusi SPPT PBB',
    ReportType.rekapPbb => 'Rekapitulasi SPPT PBB',
  };
}

String _presetColLabel(ReportColumnPreset p) {
  return switch (p) {
    ReportColumnPreset.ringkas => 'Ringkas',
    ReportColumnPreset.bukuInduk => 'Buku Induk',
    ReportColumnPreset.pendudukSementara => 'Penduduk Sementara',
    ReportColumnPreset.kontak => 'Daftar Kontak',
  };
}
