import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/models/pbb_models.dart';
import '../../core/models/report_models.dart';
import '../../core/providers/app_providers.dart';
import '../../core/services/excel_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/data_normalizer.dart';
import '../../core/utils/nop_formatter.dart';
import '../../shared/widgets/cozy_empty_state.dart';
import '../../shared/widgets/cozy_grouped_card.dart';
import '../../shared/widgets/cozy_segmented_pill.dart';
import '../../shared/widgets/cozy_sheet_shell.dart';
import '../../shared/widgets/single_line_badge.dart';
import 'pbb_sheets.dart';

/// Layar Utama Modul Opsional Distribusi SPPT PBB (Multi-Tahun & Grup per Penerima).
class PbbScreen extends ConsumerStatefulWidget {
  const PbbScreen({super.key});

  @override
  ConsumerState<PbbScreen> createState() => _PbbScreenState();
}

class _PbbScreenState extends ConsumerState<PbbScreen> {
  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  final Set<String> _expandedGroups = {};
  bool _busyExcel = false;

  @override
  void initState() {
    super.initState();
    _searchCtrl.text = ref.read(pbbFilterSpecProvider).searchQuery;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged(String val) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 220), () {
      if (mounted) {
        ref.read(pbbFilterSpecProvider.notifier).setSearch(val);
      }
    });
  }

  Future<void> _downloadTemplateExcel() async {
    setState(() => _busyExcel = true);
    try {
      final bytes = await ExcelService.generatePbbTemplateBytes();
      final tempDir = await getTemporaryDirectory();
      final file = File(p.join(tempDir.path, 'Template_Import_PBB.xlsx'));
      await file.writeAsBytes(bytes, flush: true);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: 'Template Import Excel SPPT PBB (Aplikasi Anduk)',
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal membuat template Excel: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busyExcel = false);
    }
  }

  Future<void> _importExcelPbb() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['xlsx'],
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    final activeYear = ref.read(pbbActiveYearProvider);

    setState(() => _busyExcel = true);
    try {
      final preview = await ExcelService.parseExcelPbbBytes(bytes);
      if (!mounted) return;
      setState(() => _busyExcel = false);

      final proceed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('Pratinjau Import PBB ($activeYear)'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Baris valid siap impor: ${preview.validRows.length} SPPT',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                if (preview.skippedReasons.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Dilewati (${preview.skippedReasons.length}):',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  ...preview.skippedReasons.take(6).map(
                        (r) => Text('• $r', style: const TextStyle(fontSize: 12)),
                      ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: preview.validRows.isEmpty
                  ? null
                  : () => Navigator.of(ctx).pop(true),
              child: const Text('Impor Sekarang'),
            ),
          ],
        ),
      );

      if (proceed == true) {
        setState(() => _busyExcel = true);
        final res = await ExcelService.commitPbbImportToDatabase(
          db: ref.read(appDatabaseProvider),
          rows: preview.validRows,
          tahunPajak: activeYear,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Import PBB $activeYear selesai: ${res.inserted} baru, ${res.updated} diperbarui.',
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal membaca Excel PBB: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busyExcel = false);
    }
  }

  Future<void> _exportExcelPbb() async {
    setState(() => _busyExcel = true);
    try {
      final spec = ref.read(pbbFilterSpecProvider);
      final items = await ref.read(pbbDaoProvider).getFilteredSpptOnce(spec);
      final bytes = await ExcelService.exportPbbBytes(
        items: items,
        tahunPajak: spec.tahunPajak,
      );
      final tempDir = await getTemporaryDirectory();
      final dateStr = DataNormalizer.toIsoDate(DateTime.now());
      final file = File(
        p.join(tempDir.path, 'Anduk_PBB_${spec.tahunPajak}_$dateStr.xlsx'),
      );
      await file.writeAsBytes(bytes, flush: true);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: 'Daftar Distribusi SPPT PBB Tahun ${spec.tahunPajak}',
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengekspor Excel PBB: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busyExcel = false);
    }
  }

  Future<void> _launchWaForGroup(PbbPenerimaGroup group, int tahunPajak) async {
    final profil = ref.read(profilWilayahProvider);
    final uri = buildPbbWhatsappUri(
      rawPhone: group.waPenerima,
      namaPenerima: group.namaPenerima,
      tahunPajak: tahunPajak,
      items: group.items,
      namaWilayah: profil.namaWilayah,
    );
    if (uri == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Belum ada nomor telepon/WA untuk penerima ini.'),
          ),
        );
      }
      return;
    }
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    final activeYear = ref.watch(pbbActiveYearProvider);
    final summaryAsync = ref.watch(pbbSummaryProvider);
    final summary = summaryAsync.value ?? PbbSummaryDto.empty(activeYear);
    final spec = ref.watch(pbbFilterSpecProvider);
    final viewMode = ref.watch(pbbViewModeProvider);
    final groupedAsync = ref.watch(pbbGroupedListProvider);
    final flatAsync = ref.watch(pbbFlatListProvider);
    final yearsAsync = ref.watch(pbbAvailableYearsProvider);
    final availableYears = yearsAsync.value ?? const [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Distribusi SPPT PBB'),
        actions: [
          CozyIconButton(
            icon: Icons.print_outlined,
            tooltip: 'Cetak PDF & Export PBB',
            onPressed: () =>
                context.push('/report?type=${ReportType.distribusiPbb.name}'),
          ),
          const SizedBox(width: 8),
          CozyIconButton(
            icon: Icons.more_horiz_rounded,
            tooltip: 'Menu PBB',
            onPressed: () {
              showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                useSafeArea: true,
                builder: (ctx) => CozySheetBody(
                  title: 'Menu Distribusi PBB',
                  subtitle: 'Tahun Pajak $activeYear · Kelola tahun & Excel/PDF',
                  child: CozyGroupedCard(
                    children: [
                      CozyActionTile(
                        icon: Icons.event_available_rounded,
                        iconBg: c.accentSoft,
                        iconColor: c.accent,
                        title: 'Buka Tahun Pajak Baru',
                        subtitle:
                            'Salin semua NOP aktif tanpa menghapus histori lama',
                        onTap: () async {
                          Navigator.of(ctx).pop();
                          final nextY = availableYears.isEmpty
                              ? activeYear + 1
                              : (availableYears.first >= activeYear
                                  ? availableYears.first + 1
                                  : activeYear + 1);
                          await showBukaTahunPajakSheet(
                            context: context,
                            ref: ref,
                            suggestedYear: nextY,
                          );
                        },
                      ),
                      CozyActionTile(
                        icon: Icons.file_upload_outlined,
                        iconBg: c.tealSoft,
                        iconColor: c.teal,
                        title: 'Import Excel PBB (.xlsx)',
                        subtitle: 'Masukkan data SPPT secara massal dari Excel',
                        onTap: () {
                          Navigator.of(ctx).pop();
                          _importExcelPbb();
                        },
                      ),
                      CozyActionTile(
                        icon: Icons.download_outlined,
                        iconBg: c.sageSoft,
                        iconColor: c.sage,
                        title: 'Unduh Template PBB (.xlsx)',
                        subtitle: 'Contoh kolom standar agar impor bebas error',
                        onTap: () {
                          Navigator.of(ctx).pop();
                          _downloadTemplateExcel();
                        },
                      ),
                      CozyActionTile(
                        icon: Icons.table_view_outlined,
                        title: 'Export Daftar ke Excel',
                        subtitle: 'Simpan daftar SPPT tahun $activeYear ke .xlsx',
                        onTap: () {
                          Navigator.of(ctx).pop();
                          _exportExcelPbb();
                        },
                      ),
                      CozyActionTile(
                        icon: Icons.summarize_outlined,
                        title: 'Cetak Rekap & Belum Bagikan',
                        subtitle: 'Laporan progres per RT/RW & daftar kendala',
                        onTap: () {
                          Navigator.of(ctx).pop();
                          context.push('/report?type=${ReportType.rekapPbb.name}');
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _busyExcel ? null : () => context.push('/pbb/add'),
        backgroundColor: c.primary,
        foregroundColor: c.onPrimary,
        elevation: 1,
        icon: const Icon(Icons.add_rounded, size: 20),
        label: const Text(
          'Tambah SPPT',
          maxLines: 1,
          softWrap: false,
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Kartu Hero Progres Distribusi + Switcher Tahun Pajak
                  _PbbHeroProgressCard(
                    tahunPajak: activeYear,
                    summary: summary,
                    onPrevYear: () => ref
                        .read(pbbActiveYearProvider.notifier)
                        .setYear(activeYear - 1),
                    onNextYear: () => ref
                        .read(pbbActiveYearProvider.notifier)
                        .setYear(activeYear + 1),
                    onOpenYearAction: () => showBukaTahunPajakSheet(
                      context: context,
                      ref: ref,
                      suggestedYear: activeYear,
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Search bar + tombol Filter Lanjutan
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchCtrl,
                          onChanged: _onSearchChanged,
                          decoration: InputDecoration(
                            hintText: 'Cari NOP, nama penerima, pemilik...',
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              size: 20,
                              color: c.textMuted,
                            ),
                            suffixIcon: _searchCtrl.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.close_rounded, size: 18),
                                    onPressed: () {
                                      _searchCtrl.clear();
                                      ref
                                          .read(pbbFilterSpecProvider.notifier)
                                          .setSearch('');
                                      setState(() {});
                                    },
                                  )
                                : null,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          CozyIconButton(
                            icon: Icons.tune_rounded,
                            tooltip: 'Filter RT/RW & Jenis Tanah',
                            accent: spec.hasAdvancedFilters,
                            size: 48,
                            onPressed: () =>
                                showPbbFilterSheet(context: context, ref: ref),
                          ),
                          if (spec.hasAdvancedFilters)
                            Positioned(
                              top: 6,
                              right: 6,
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: c.accent,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Pill filter status 1 baris (Single-Line Pill Guard)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ChoiceChip(
                          selected: spec.statusDistribusi == null,
                          showCheckmark: false,
                          label: const Text('Semua', maxLines: 1, softWrap: false),
                          onSelected: (_) => ref
                              .read(pbbFilterSpecProvider.notifier)
                              .setStatus(null),
                        ),
                        const SizedBox(width: 8),
                        ...PbbStatusDistribusi.values.map((st) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              selected: spec.statusDistribusi == st,
                              showCheckmark: false,
                              label: Text(
                                st.label,
                                maxLines: 1,
                                softWrap: false,
                              ),
                              onSelected: (_) => ref
                                  .read(pbbFilterSpecProvider.notifier)
                                  .setStatus(st),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Toggle mode tampilan: Per Penerima | Semua NOP
                  CozySegmentedPill<PbbViewMode>(
                    expand: true,
                    selected: viewMode,
                    onChanged: (m) =>
                        ref.read(pbbViewModeProvider.notifier).setMode(m),
                    items: const [
                      CozySegmentItem(
                        value: PbbViewMode.perPenerima,
                        label: 'Per Penerima',
                      ),
                      CozySegmentItem(
                        value: PbbViewMode.semuaNop,
                        label: 'Semua NOP',
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),

          // Daftar Grup Penerima atau Daftar Semua NOP
          if (viewMode == PbbViewMode.perPenerima)
            groupedAsync.when(
              loading: () => const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => SliverFillRemaining(
                hasScrollBody: false,
                child: CozyEmptyState(
                  icon: Icons.error_outline_rounded,
                  title: 'Gagal memuat data PBB',
                  subtitle: '$e',
                ),
              ),
              data: (groups) {
                if (groups.isEmpty) {
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: _PbbEmptyView(
                      tahunPajak: activeYear,
                      totalObjekAktif: summary.totalObjekAktif,
                      hasFilters: spec.searchQuery.isNotEmpty ||
                          spec.statusDistribusi != null ||
                          spec.hasAdvancedFilters,
                      onResetFilters: () {
                        _searchCtrl.clear();
                        ref.read(pbbFilterSpecProvider.notifier).resetFilters();
                      },
                      onBukaTahun: () => showBukaTahunPajakSheet(
                        context: context,
                        ref: ref,
                        suggestedYear: activeYear,
                      ),
                      onImportExcel: _importExcelPbb,
                    ),
                  );
                }

                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
                  sliver: SliverList.separated(
                    itemCount: groups.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final group = groups[index];
                      final isExpanded = _expandedGroups.contains(group.groupKey);
                      return _PenerimaGroupCard(
                        group: group,
                        isExpanded: isExpanded,
                        onToggleExpand: () {
                          setState(() {
                            if (isExpanded) {
                              _expandedGroups.remove(group.groupKey);
                            } else {
                              _expandedGroups.add(group.groupKey);
                            }
                          });
                        },
                        onToggleAllCheck: () async {
                          final nextStatus = group.isAllSelesai
                              ? PbbStatusDistribusi.belum
                              : PbbStatusDistribusi.dibagikan;
                          await ref.read(pbbDaoProvider).toggleGroupDistribusi(
                                spptIds: group.items.map((e) => e.spptId).toList(),
                                targetStatus: nextStatus,
                              );
                        },
                        onWhatsApp: group.waPenerima.isNotEmpty
                            ? () => _launchWaForGroup(group, activeYear)
                            : null,
                        onTapItemStatus: (item) => showPbbStatusSheet(
                          context: context,
                          ref: ref,
                          spptId: item.spptId,
                          nopFormatted: NopFormatter.format(item.nop),
                          tahunPajak: item.tahunPajak,
                          initialStatus: item.statusDistribusi,
                          initialDiterimaOleh: item.diterimaOleh,
                          initialKeterangan: item.keterangan,
                        ),
                        onTapItemDetail: (item) =>
                            context.push('/pbb/${item.objekId}'),
                      );
                    },
                  ),
                );
              },
            )
          else
            flatAsync.when(
              loading: () => const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => SliverFillRemaining(
                hasScrollBody: false,
                child: CozyEmptyState(
                  icon: Icons.error_outline_rounded,
                  title: 'Gagal memuat data PBB',
                  subtitle: '$e',
                ),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: _PbbEmptyView(
                      tahunPajak: activeYear,
                      totalObjekAktif: summary.totalObjekAktif,
                      hasFilters: spec.searchQuery.isNotEmpty ||
                          spec.statusDistribusi != null ||
                          spec.hasAdvancedFilters,
                      onResetFilters: () {
                        _searchCtrl.clear();
                        ref.read(pbbFilterSpecProvider.notifier).resetFilters();
                      },
                      onBukaTahun: () => showBukaTahunPajakSheet(
                        context: context,
                        ref: ref,
                        suggestedYear: activeYear,
                      ),
                      onImportExcel: _importExcelPbb,
                    ),
                  );
                }

                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
                  sliver: SliverToBoxAdapter(
                    child: CozyGroupedCard(
                      children: items.map((item) {
                        return _FlatNopTile(
                          item: item,
                          onTapDetail: () => context.push('/pbb/${item.objekId}'),
                          onTapStatus: () => showPbbStatusSheet(
                            context: context,
                            ref: ref,
                            spptId: item.spptId,
                            nopFormatted: NopFormatter.format(item.nop),
                            tahunPajak: item.tahunPajak,
                            initialStatus: item.statusDistribusi,
                            initialDiterimaOleh: item.diterimaOleh,
                            initialKeterangan: item.keterangan,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _PbbHeroProgressCard extends StatelessWidget {
  const _PbbHeroProgressCard({
    required this.tahunPajak,
    required this.summary,
    required this.onPrevYear,
    required this.onNextYear,
    required this.onOpenYearAction,
  });

  final int tahunPajak;
  final PbbSummaryDto summary;
  final VoidCallback onPrevYear;
  final VoidCallback onNextYear;
  final VoidCallback onOpenYearAction;

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    final total = summary.totalSppt;
    final dibagikanFlex = total > 0 ? summary.dibagikan : 0;
    final dititipkanFlex = total > 0 ? summary.dititipkan : 0;
    final sisaFlex =
        total > 0 ? (total - summary.dibagikan - summary.dititipkan).clamp(0, total) : 1;

    return CozyGroupedCard(
      padding: const EdgeInsets.all(20),
      showDividers: false,
      children: [
        // Baris atas: Label + Year switcher ringkas < 2026 >
        Row(
          children: [
            Expanded(
              child: Text(
                'Progres Distribusi',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: c.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: c.subtle,
                borderRadius: BorderRadius.circular(100),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: onPrevYear,
                    borderRadius: BorderRadius.circular(100),
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Icon(
                        Icons.chevron_left_rounded,
                        size: 18,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      '$tahunPajak',
                      maxLines: 1,
                      softWrap: false,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                    ),
                  ),
                  InkWell(
                    onTap: onNextYear,
                    borderRadius: BorderRadius.circular(100),
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        // Angka progres utama
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              '${summary.tersalurkan}',
              style: Theme.of(context).textTheme.displayLarge,
            ),
            const SizedBox(width: 6),
            Text(
              '/ $total SPPT',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: c.textSecondary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
            ),
            const Spacer(),
            SingleLineBadge(
              label: '${summary.progressPercent}%',
              tone: summary.progressPercent == 100 && total > 0
                  ? BadgeTone.success
                  : BadgeTone.terracotta,
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Batang progres bertumpuk (Sage = Dibagikan, Ochre = Dititipkan)
        ClipRRect(
          borderRadius: BorderRadius.circular(100),
          child: SizedBox(
            height: 8,
            child: total == 0
                ? Container(color: c.subtle)
                : Row(
                    children: [
                      if (dibagikanFlex > 0)
                        Flexible(
                          flex: dibagikanFlex,
                          child: Container(color: c.sage),
                        ),
                      if (dititipkanFlex > 0)
                        Flexible(
                          flex: dititipkanFlex,
                          child: Container(color: c.ochre),
                        ),
                      if (sisaFlex > 0)
                        Flexible(
                          flex: sisaFlex,
                          child: Container(color: c.subtle),
                        ),
                    ],
                  ),
          ),
        ),

        const SizedBox(height: 14),

        // 4 angka ringkas 1 baris
        Row(
          children: [
            Expanded(
              child: _MiniStatCol(
                label: 'Belum',
                count: summary.belum,
                color: c.textSecondary,
              ),
            ),
            Expanded(
              child: _MiniStatCol(
                label: 'Bagikan',
                count: summary.dibagikan,
                color: c.sage,
              ),
            ),
            Expanded(
              child: _MiniStatCol(
                label: 'Titip',
                count: summary.dititipkan,
                color: c.ochre,
              ),
            ),
            Expanded(
              child: _MiniStatCol(
                label: 'Masalah',
                count: summary.bermasalah,
                color: c.danger,
              ),
            ),
          ],
        ),

        if (total == 0 && summary.totalObjekAktif > 0) ...[
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: onOpenYearAction,
            icon: const Icon(Icons.event_available_rounded, size: 18),
            label: Text(
              'Buka Tahun $tahunPajak (${summary.totalObjekAktif} NOP Aktif)',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ],
    );
  }
}

class _MiniStatCol extends StatelessWidget {
  const _MiniStatCol({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 2),
        Text(
          '$count',
          maxLines: 1,
          softWrap: false,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: color,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
        ),
      ],
    );
  }
}

class _PenerimaGroupCard extends StatelessWidget {
  const _PenerimaGroupCard({
    required this.group,
    required this.isExpanded,
    required this.onToggleExpand,
    required this.onToggleAllCheck,
    required this.onWhatsApp,
    required this.onTapItemStatus,
    required this.onTapItemDetail,
  });

  final PbbPenerimaGroup group;
  final bool isExpanded;
  final VoidCallback onToggleExpand;
  final VoidCallback onToggleAllCheck;
  final VoidCallback? onWhatsApp;
  final ValueChanged<SpptDetailItem> onTapItemStatus;
  final ValueChanged<SpptDetailItem> onTapItemDetail;

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    final badgeTone = group.hasBermasalah
        ? BadgeTone.danger
        : (group.isAllSelesai
            ? BadgeTone.success
            : (group.selesai > 0 ? BadgeTone.warning : BadgeTone.neutral));

    return CozyGroupedCard(
      showDividers: false,
      children: [
        InkWell(
          onTap: onToggleExpand,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 14, 14, 14),
            child: Row(
              children: [
                // Ceklis grup 1-ketuk
                InkWell(
                  onTap: onToggleAllCheck,
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: group.isAllSelesai ? c.sage : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: group.isAllSelesai ? c.sage : c.border,
                          width: 1.8,
                        ),
                      ),
                      child: group.isAllSelesai
                          ? const Icon(
                              Icons.check_rounded,
                              size: 16,
                              color: Colors.white,
                            )
                          : (group.selesai > 0
                              ? Icon(
                                  Icons.remove_rounded,
                                  size: 16,
                                  color: c.ochre,
                                )
                              : null),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // 2 baris tenang: Nama Penerima + RT/RW · Alamat
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        group.namaPenerima,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        [
                          if (group.rtRwRingkas.isNotEmpty) group.rtRwRingkas,
                          if (group.alamatRingkas.isNotEmpty) group.alamatRingkas,
                          if (group.rtRwRingkas.isEmpty &&
                              group.alamatRingkas.isEmpty)
                            '${group.total} lembar SPPT',
                        ].join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                SingleLineBadge(
                  label: '${group.selesai}/${group.total}',
                  tone: badgeTone,
                ),
                if (onWhatsApp != null) ...[
                  const SizedBox(width: 6),
                  InkWell(
                    onTap: onWhatsApp,
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: c.sageSoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.chat_outlined,
                        size: 16,
                        color: c.sage,
                      ),
                    ),
                  ),
                ],
                const SizedBox(width: 4),
                Icon(
                  isExpanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  size: 20,
                  color: c.textMuted,
                ),
              ],
            ),
          ),
        ),
        if (isExpanded) ...[
          Divider(height: 1, thickness: 1, color: c.border),
          for (var i = 0; i < group.items.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                thickness: 1,
                indent: 16,
                endIndent: 16,
                color: c.border,
              ),
            _ExpandedNopRow(
              item: group.items[i],
              onTapStatus: () => onTapItemStatus(group.items[i]),
              onTapDetail: () => onTapItemDetail(group.items[i]),
            ),
          ],
        ],
      ],
    );
  }
}

class _ExpandedNopRow extends StatelessWidget {
  const _ExpandedNopRow({
    required this.item,
    required this.onTapStatus,
    required this.onTapDetail,
  });

  final SpptDetailItem item;
  final VoidCallback onTapStatus;
  final VoidCallback onTapDetail;

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    return InkWell(
      onTap: onTapDetail,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 14, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    NopFormatter.format(item.nop),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.monoStyle(
                      context,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [
                      if (item.namaPemilikEfektif.isNotEmpty)
                        'a.n. ${item.namaPemilikEfektif}',
                      if (item.luasTanah > 0)
                        '${item.luasTanah.toStringAsFixed(0)} m²',
                      item.jenisTanah,
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  if (item.diterimaOleh.isNotEmpty ||
                      item.keterangan.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      [
                        if (item.diterimaOleh.isNotEmpty)
                          'Diterima: ${item.diterimaOleh}',
                        if (item.keterangan.isNotEmpty) item.keterangan,
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: item.statusDistribusi ==
                                    PbbStatusDistribusi.bermasalah
                                ? c.danger
                                : c.textMuted,
                          ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10),
            InkWell(
              onTap: onTapStatus,
              borderRadius: BorderRadius.circular(100),
              child: SingleLineBadge(
                label: item.statusDistribusi.label,
                tone: pbbStatusBadgeTone(item.statusDistribusi),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FlatNopTile extends StatelessWidget {
  const _FlatNopTile({
    required this.item,
    required this.onTapDetail,
    required this.onTapStatus,
  });

  final SpptDetailItem item;
  final VoidCallback onTapDetail;
  final VoidCallback onTapStatus;

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    return InkWell(
      onTap: onTapDetail,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 13, 14, 13),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.displayPenerima,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    NopFormatter.format(item.nop),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.monoStyle(
                      context,
                      fontSize: 12,
                      color: c.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            InkWell(
              onTap: onTapStatus,
              borderRadius: BorderRadius.circular(100),
              child: SingleLineBadge(
                label: item.statusDistribusi.label,
                tone: pbbStatusBadgeTone(item.statusDistribusi),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PbbEmptyView extends StatelessWidget {
  const _PbbEmptyView({
    required this.tahunPajak,
    required this.totalObjekAktif,
    required this.hasFilters,
    required this.onResetFilters,
    required this.onBukaTahun,
    required this.onImportExcel,
  });

  final int tahunPajak;
  final int totalObjekAktif;
  final bool hasFilters;
  final VoidCallback onResetFilters;
  final VoidCallback onBukaTahun;
  final VoidCallback onImportExcel;

  @override
  Widget build(BuildContext context) {
    if (hasFilters) {
      return CozyEmptyState(
        icon: Icons.filter_alt_off_outlined,
        title: 'Tidak ada SPPT yang cocok',
        subtitle: 'Coba ubah kata kunci pencarian atau reset filter aktif.',
        actionLabel: 'Reset Filter',
        onAction: onResetFilters,
      );
    }

    if (totalObjekAktif > 0) {
      return CozyEmptyState(
        icon: Icons.event_available_outlined,
        title: 'Tahun Pajak $tahunPajak Belum Dibuka',
        subtitle:
            'Terdapat $totalObjekAktif NOP aktif yang bisa disalin otomatis ke tahun $tahunPajak.',
        actionLabel: 'Buka Tahun $tahunPajak',
        onAction: onBukaTahun,
      );
    }

    return CozyEmptyState(
      icon: Icons.receipt_long_outlined,
      title: 'Belum Ada Data SPPT PBB',
      subtitle:
          'Tambahkan NOP baru secara manual, impor file Excel PBB, atau migrasi JSON K-Database lama.',
      actionLabel: 'Import Excel PBB',
      onAction: onImportExcel,
    );
  }
}
