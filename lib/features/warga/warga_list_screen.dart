import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/constants/dukcapil_constants.dart';
import '../../core/database/daos/warga_dao.dart';
import '../../core/models/warga_filter_spec.dart';
import '../../core/providers/app_providers.dart';
import '../../core/services/excel_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/age_calculator.dart';
import '../../core/utils/data_normalizer.dart';
import '../../shared/widgets/cozy_empty_state.dart';
import '../../shared/widgets/cozy_grouped_card.dart';
import '../../shared/widgets/cozy_sheet_shell.dart';
import '../../shared/widgets/single_line_badge.dart';
import '../../shared/widgets/tag_manager_sheet.dart';
import 'warga_filter_sheet.dart';
import 'warga_list_providers.dart';

/// Halaman Daftar Warga — `SliverFixedExtentList` (`itemExtent: 72.0`),
/// Filter Multi-Kriteria (Draft Sheet + Active Chips), dan baris 2-baris tenang.
class WargaListScreen extends ConsumerStatefulWidget {
  const WargaListScreen({super.key});

  @override
  ConsumerState<WargaListScreen> createState() => _WargaListScreenState();
}

class _WargaListScreenState extends ConsumerState<WargaListScreen> {
  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  bool _selectionMode = false;
  final Set<int> _selectedWargaIds = <int>{};

  void _enterSelectionMode([int? initialWargaId]) {
    HapticFeedback.selectionClick();
    setState(() {
      _selectionMode = true;
      if (initialWargaId != null) {
        _selectedWargaIds.add(initialWargaId);
      }
    });
  }

  void _exitSelectionMode() {
    setState(() {
      _selectionMode = false;
      _selectedWargaIds.clear();
    });
  }

  void _toggleSelectWarga(int id) {
    setState(() {
      if (!_selectedWargaIds.add(id)) {
        _selectedWargaIds.remove(id);
      }
    });
  }

  void _toggleSelectAllVisible(List<WargaListItemDto> items) {
    final visibleIds = items.map((e) => e.id).toSet();
    final allSelected =
        visibleIds.isNotEmpty && visibleIds.every(_selectedWargaIds.contains);
    setState(() {
      if (allSelected) {
        _selectedWargaIds.removeAll(visibleIds);
      } else {
        _selectedWargaIds.addAll(visibleIds);
      }
    });
  }

  Future<void> _openBulkTagSheet({required bool isRemove}) async {
    final targetIds = _selectedWargaIds.toList();
    if (targetIds.isEmpty) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => TagAssignSheet(
        scope: TagScope.warga,
        initialTagIds: const {},
        title: isRemove
            ? 'Lepas Tag (${targetIds.length} Warga)'
            : 'Tambah Tag (${targetIds.length} Warga)',
        subtitle: isRemove
            ? 'Pilih tag yang ingin dilepas dari warga terpilih.'
            : 'Tag yang dipilih akan ditambahkan tanpa menghapus tag lama.',
        confirmLabel: isRemove ? 'Lepas Tag' : 'Tambahkan Tag',
        allowQuickCreate: !isRemove,
        requireNonEmpty: true,
        onSave: (tagIds) async {
          final tagDao = ref.read(tagDaoProvider);
          if (isRemove) {
            await tagDao.removeTagsFromWargaBulk(targetIds, tagIds);
          } else {
            await tagDao.addTagsToWargaBulk(targetIds, tagIds);
          }
          if (!mounted) return;
          _exitSelectionMode();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isRemove
                    ? 'Tag berhasil dilepas dari ${targetIds.length} warga.'
                    : 'Tag berhasil ditambahkan ke ${targetIds.length} warga.',
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _searchCtrl.text = ref.read(wargaFilterSpecProvider).searchQuery;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      if (mounted) {
        ref.read(wargaFilterSpecProvider.notifier).setSearchQuery(value);
      }
    });
    setState(() {});
  }

  Future<void> _openFilterSheet(WargaFilterSpec current) async {
    final result = await showModalBottomSheet<WargaFilterSpec>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => WargaFilterSheet(initialSpec: current),
    );
    if (result != null && mounted) {
      ref.read(wargaFilterSpecProvider.notifier).applySpec(result);
    }
  }

  Future<void> _downloadWargaTemplate() async {
    try {
      final bytes = await ExcelService.generateWargaTemplateBytes();
      final tempDir = await getTemporaryDirectory();
      final file = File(p.join(tempDir.path, 'Template_Import_Warga.xlsx'));
      await file.writeAsBytes(bytes, flush: true);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: 'Template Import Excel Data Warga (Aplikasi Anduk)',
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal membuat template Excel: $e')),
        );
      }
    }
  }

  Future<void> _importExcelWarga() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['xlsx'],
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();

    try {
      final preview = await ExcelService.parseExcelWargaBytes(bytes);
      if (!mounted) return;

      final proceed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Pratinjau Import Excel Warga'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Baris valid siap impor: ${preview.validRows.length} warga',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                if (preview.skippedReasons.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Dilewati (${preview.skippedReasons.length}):',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  ...preview.skippedReasons.take(5).map(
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
        final profil = ref.read(profilWilayahProvider);
        final res = await ExcelService.commitImportToDatabase(
          db: ref.read(appDatabaseProvider),
          rows: preview.validRows,
          defaultKelurahan: profil.defaultKelurahan,
          defaultKecamatan: profil.defaultKecamatan,
          defaultKabupaten: profil.defaultKabupaten,
          defaultProvinsi: profil.defaultProvinsi,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Import warga selesai: ${res.inserted} baru, ${res.updated} diperbarui.',
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal membaca file Excel: $e')),
        );
      }
    }
  }

  Future<void> _showWargaExcelSheet() async {
    final c = context.cozy;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => CozySheetBody(
        title: 'Aksi Daftar Warga',
        subtitle: 'Tag massal, impor Excel, atau unduh template kolom',
        child: CozyGroupedCard(
          children: [
            CozyActionTile(
              icon: Icons.checklist_rounded,
              iconBg: c.tealSoft,
              iconColor: c.teal,
              title: 'Pilih Beberapa Warga (Tag Massal)',
              subtitle: 'Tandai atau lepas tag pada banyak warga sekaligus',
              onTap: () {
                Navigator.of(ctx).pop();
                _enterSelectionMode();
              },
            ),
            CozyActionTile(
              icon: Icons.file_upload_outlined,
              iconBg: c.accentSoft,
              iconColor: c.accent,
              title: 'Import Excel Warga (.xlsx)',
              subtitle: 'Masukkan banyak data warga sekaligus dari file Excel',
              onTap: () {
                Navigator.of(ctx).pop();
                _importExcelWarga();
              },
            ),
            CozyActionTile(
              icon: Icons.download_outlined,
              iconBg: c.sageSoft,
              iconColor: c.sage,
              title: 'Unduh Template Warga (.xlsx)',
              subtitle: 'Contoh format kolom resmi agar impor bebas error',
              onTap: () {
                Navigator.of(ctx).pop();
                _downloadWargaTemplate();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    final spec = ref.watch(wargaFilterSpecProvider);
    final listAsync = ref.watch(wargaListProvider);
    final countAsync = ref.watch(wargaCountProvider);
    final allTags = ref.watch(allTagsProvider(TagScope.warga)).value ?? const [];
    final ageCategories = ref.watch(ageCategoriesProvider);

    // Sinkronkan search field jika state diubah eksternal (misal drill-down dari Statistik)
    if (spec.searchQuery != _searchCtrl.text && _debounce?.isActive != true) {
      _searchCtrl.text = spec.searchQuery;
    }

    final activeChips = spec.buildActiveChips(
      allTags,
      ageCategories: ageCategories,
    );
    final visibleItems = listAsync.value ?? const <WargaListItemDto>[];
    final allVisibleSelected = visibleItems.isNotEmpty &&
        visibleItems.every((e) => _selectedWargaIds.contains(e.id));

    return PopScope(
      canPop: !_selectionMode,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _selectionMode) _exitSelectionMode();
      },
      child: Scaffold(
        bottomNavigationBar: _selectionMode
            ? Container(
                decoration: BoxDecoration(
                  color: c.surface,
                  border: Border(top: BorderSide(color: c.border, width: 1)),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _selectedWargaIds.isEmpty
                                ? null
                                : () => _openBulkTagSheet(isRemove: true),
                            icon: const Icon(Icons.label_off_outlined, size: 18),
                            label: const Text(
                              'Lepas Tag',
                              maxLines: 1,
                              softWrap: false,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _selectedWargaIds.isEmpty
                                ? null
                                : () => _openBulkTagSheet(isRemove: false),
                            icon: const Icon(Icons.label_outline_rounded, size: 18),
                            label: const Text(
                              'Tambah Tag',
                              maxLines: 1,
                              softWrap: false,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            : null,
        body: SafeArea(
          child: CustomScrollView(
            slivers: [
              // Header + Search Bar + Filter Button
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_selectionMode)
                        Row(
                          children: [
                            CozyIconButton(
                              icon: Icons.close_rounded,
                              tooltip: 'Keluar mode pilih',
                              size: 38,
                              onPressed: _exitSelectionMode,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                '${_selectedWargaIds.length} dipilih',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ),
                            TextButton(
                              onPressed: visibleItems.isEmpty
                                  ? null
                                  : () => _toggleSelectAllVisible(visibleItems),
                              child: Text(
                                allVisibleSelected
                                    ? 'Batal Semua'
                                    : 'Pilih Semua',
                                maxLines: 1,
                                softWrap: false,
                              ),
                            ),
                          ],
                        )
                      else
                        Row(
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      'Warga',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineMedium,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  SingleLineBadge(
                                    label: '${countAsync.value ?? 0} jiwa',
                                    tone: BadgeTone.neutral,
                                    compact: true,
                                  ),
                                ],
                              ),
                            ),
                            CozyIconButton(
                              icon: Icons.print_outlined,
                              tooltip: 'Cetak PDF / Export Excel',
                              size: 38,
                              onPressed: () =>
                                  context.push('/report?type=daftarWarga'),
                            ),
                            const SizedBox(width: 6),
                            FilledButton.icon(
                              onPressed: () => context.push('/warga/add'),
                              icon: const Icon(Icons.add_rounded, size: 18),
                              label: const Text(
                                'Tambah',
                                maxLines: 1,
                                softWrap: false,
                              ),
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 0,
                                ),
                                minimumSize: const Size(0, 38),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            CozyIconButton(
                              icon: Icons.more_horiz_rounded,
                              tooltip: 'Aksi Daftar Warga',
                              size: 38,
                              onPressed: _showWargaExcelSheet,
                            ),
                          ],
                        ),
                    const SizedBox(height: 16),

                    // Search Bar + Filter Trigger
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 50,
                            child: TextField(
                              controller: _searchCtrl,
                              onChanged: _onSearchChanged,
                              textInputAction: TextInputAction.search,
                              decoration: InputDecoration(
                                hintText: 'Cari nama, NIK, No. KK, alamat...',
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 13,
                                ),
                                prefixIcon: Icon(
                                  Icons.search_rounded,
                                  size: 20,
                                  color: c.textSecondary,
                                ),
                                suffixIcon: _searchCtrl.text.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(
                                          Icons.close_rounded,
                                          size: 18,
                                        ),
                                        onPressed: () {
                                          _searchCtrl.clear();
                                          _debounce?.cancel();
                                          ref
                                              .read(
                                                wargaFilterSpecProvider
                                                    .notifier,
                                              )
                                              .clearSearch();
                                          setState(() {});
                                        },
                                      )
                                    : null,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        _FilterTriggerButton(
                          activeCount: spec.activeAdvancedCount,
                          hasSort: spec.sortBy != WargaSortOption.namaAsc,
                          onTap: () => _openFilterSheet(spec),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Preset Klasifikasi horizontal (Single-Line Pill Guard)
            SliverToBoxAdapter(
              child: SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: WargaPresetFilter.values.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final item = WargaPresetFilter.values[index];
                    final selected = item == spec.klasifikasi;
                    return Center(
                      child: ChoiceChip(
                        selected: selected,
                        onSelected: (_) {
                          ref
                              .read(wargaFilterSpecProvider.notifier)
                              .setKlasifikasi(item);
                        },
                        showCheckmark: false,
                        selectedColor: c.primary,
                        backgroundColor: c.surface,
                        label: Text(
                          presetDisplayLabel(item),
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            color: selected
                                ? (Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? c.canvas
                                    : Colors.white)
                                : c.textSecondary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        side: BorderSide(
                          color: selected ? c.primary : c.border,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            // Active Filter Chips (muncul hanya saat filter lanjutan / sort aktif)
            if (activeChips.isNotEmpty)
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 42,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                    itemCount: activeChips.length + 1,
                    separatorBuilder: (_, _) => const SizedBox(width: 6),
                    itemBuilder: (context, index) {
                      if (index == activeChips.length) {
                        return ActionChip(
                          label: Text(
                            'Reset Semua',
                            maxLines: 1,
                            softWrap: false,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: c.danger,
                            ),
                          ),
                          backgroundColor: c.dangerSoft,
                          side: BorderSide.none,
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          visualDensity: VisualDensity.compact,
                          onPressed: () {
                            ref
                                .read(wargaFilterSpecProvider.notifier)
                                .resetAdvanced(keepSearch: true);
                          },
                        );
                      }
                      final chip = activeChips[index];
                      return InputChip(
                        label: Text(
                          chip.label,
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: c.accent,
                          ),
                        ),
                        backgroundColor: c.accentSoft,
                        deleteIconColor: c.accent,
                        side: BorderSide.none,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        visualDensity: VisualDensity.compact,
                        onDeleted: () {
                          ref
                              .read(wargaFilterSpecProvider.notifier)
                              .removeChip(chip.key);
                        },
                      );
                    },
                  ),
                ),
              ),

            const SliverToBoxAdapter(child: SizedBox(height: 10)),

            // Daftar Warga (Fixed-Extent 72.0 dp)
            listAsync.when(
              data: (items) {
                if (items.isEmpty) {
                  final hasFilter = _searchCtrl.text.trim().isNotEmpty ||
                      spec.hasAdvancedFilters;
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: CozyEmptyState(
                      icon: hasFilter
                          ? Icons.filter_alt_off_outlined
                          : Icons.people_outline_rounded,
                      title: hasFilter
                          ? 'Tidak ada warga sesuai filter'
                          : 'Belum ada data warga',
                      subtitle: hasFilter
                          ? 'Ubah kata kunci pencarian atau hapus sebagian filter aktif.'
                          : 'Tambahkan warga pertama untuk mulai mengelola administrasi kependudukan.',
                      actionLabel: hasFilter
                          ? 'Reset Filter'
                          : 'Tambah Warga Baru',
                      onAction: hasFilter
                          ? () {
                              _searchCtrl.clear();
                              ref
                                  .read(wargaFilterSpecProvider.notifier)
                                  .resetAdvanced(keepSearch: false);
                            }
                          : () => context.push('/warga/add'),
                    ),
                  );
                }

                final totalCount = countAsync.value ?? items.length;
                final remaining = totalCount - items.length;

                return SliverMainAxisGroup(
                  slivers: [
                    SliverFixedExtentList(
                      itemExtent: 72.0,
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final item = items[index];
                          final isSelected = _selectedWargaIds.contains(item.id);
                          return _WargaListRow(
                            item: item,
                            showBottomDivider: index < items.length - 1,
                            selectionMode: _selectionMode,
                            isSelected: isSelected,
                            onLongPress: () => _enterSelectionMode(item.id),
                            onTap: _selectionMode
                                ? () => _toggleSelectWarga(item.id)
                                : () => context.push('/warga/${item.id}'),
                          );
                        },
                        childCount: items.length,
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: remaining > 0
                          ? Padding(
                              padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
                              child: Column(
                                children: [
                                  Text(
                                    'Menampilkan ${items.length} dari $totalCount warga',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: 10),
                                  OutlinedButton.icon(
                                    onPressed: () {
                                      ref
                                          .read(wargaListLimitProvider.notifier)
                                          .loadMore();
                                    },
                                    icon: const Icon(
                                      Icons.expand_more_rounded,
                                      size: 18,
                                    ),
                                    label: Text(
                                      'Muat ${remaining.clamp(1, 300)} Berikutnya',
                                      maxLines: 1,
                                      softWrap: false,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : const SizedBox(height: 28),
                    ),
                  ],
                );
              },
              loading: () => const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              ),
              error: (err, _) => SliverFillRemaining(
                hasScrollBody: false,
                child: CozyEmptyState(
                  icon: Icons.error_outline_rounded,
                  title: 'Gagal memuat data warga',
                  subtitle: '$err',
                ),
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }
}

class _FilterTriggerButton extends StatelessWidget {
  const _FilterTriggerButton({
    required this.activeCount,
    required this.hasSort,
    required this.onTap,
  });

  final int activeCount;
  final bool hasSort;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    final active = activeCount > 0 || hasSort;
    return Material(
      color: active ? c.accentSoft : c.surfaceMuted,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.tune_rounded,
                size: 20,
                color: active ? c.accent : c.textPrimary,
              ),
              if (activeCount > 0) ...[
                const SizedBox(width: 6),
                Text(
                  '$activeCount',
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: c.accent,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _WargaListRow extends StatelessWidget {
  const _WargaListRow({
    required this.item,
    required this.showBottomDivider,
    required this.onTap,
    this.selectionMode = false,
    this.isSelected = false,
    this.onLongPress,
  });

  final WargaListItemDto item;
  final bool showBottomDivider;
  final VoidCallback onTap;
  final bool selectionMode;
  final bool isSelected;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    final isFemale = item.jenisKelamin == 'Perempuan';
    final avatarBg = isFemale ? c.accentSoft : c.surfaceMuted;
    final avatarFg = isFemale ? c.accent : c.primary;
    final age = AgeCalculator.calculateFromIso(item.tanggalLahir);
    final badge = item.exceptionBadge;

    final subtitleParts = <String>[
      if (age != null) age.toShortString(),
      item.rtRwLabel,
      if (item.alamatEfektif.isNotEmpty) item.alamatEfektif,
    ];

    return Material(
      color: selectionMode && isSelected
          ? c.accentSoft.withValues(alpha: 0.42)
          : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    if (selectionMode)
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: isSelected ? c.primary : c.surface,
                          shape: BoxShape.circle,
                          border: isSelected
                              ? null
                              : Border.all(color: c.border, width: 1.5),
                        ),
                        alignment: Alignment.center,
                        child: isSelected
                            ? Icon(
                                Icons.check_rounded,
                                size: 20,
                                color: Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? c.canvas
                                    : Colors.white,
                              )
                            : null,
                      )
                    else
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: avatarBg,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          DataNormalizer.initials(item.nama),
                          style: TextStyle(
                            color: avatarFg,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.nama,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            if (badge != null) ...[
                              const SizedBox(width: 8),
                              SingleLineBadge(
                                label: badge,
                                compact: true,
                                tone: item.isExceptionDanger
                                    ? BadgeTone.danger
                                    : BadgeTone.terracotta,
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitleParts.join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (showBottomDivider)
            Divider(
              height: 1,
              thickness: 1,
              indent: 76,
              endIndent: 20,
              color: c.border,
            ),
        ],
      ),
    ),
    );
  }
}
