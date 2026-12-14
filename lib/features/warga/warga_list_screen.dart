import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/dukcapil_constants.dart';
import '../../core/database/daos/warga_dao.dart';
import '../../core/models/warga_filter_spec.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/age_calculator.dart';
import '../../core/utils/data_normalizer.dart';
import '../../shared/widgets/cozy_empty_state.dart';
import '../../shared/widgets/cozy_sheet_shell.dart';
import '../../shared/widgets/single_line_badge.dart';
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

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    final spec = ref.watch(wargaFilterSpecProvider);
    final listAsync = ref.watch(wargaListProvider);
    final countAsync = ref.watch(wargaCountProvider);
    final allTags = ref.watch(allTagsProvider(TagScope.warga)).value ?? const [];

    // Sinkronkan search field jika state diubah eksternal (misal drill-down dari Statistik)
    if (spec.searchQuery != _searchCtrl.text && _debounce?.isActive != true) {
      _searchCtrl.text = spec.searchQuery;
    }

    final activeChips = spec.buildActiveChips(allTags);

    return Scaffold(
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
                              ),
                            ],
                          ),
                        ),
                        CozyIconButton(
                          icon: Icons.print_outlined,
                          tooltip: 'Cetak PDF / Export Excel',
                          onPressed: () =>
                              context.push('/report?type=daftarWarga'),
                        ),
                        const SizedBox(width: 8),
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
                              horizontal: 14,
                              vertical: 0,
                            ),
                            minimumSize: const Size(0, 40),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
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

                return SliverPadding(
                  padding: const EdgeInsets.only(bottom: 28),
                  sliver: SliverFixedExtentList(
                    itemExtent: 72.0,
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final item = items[index];
                        return _WargaListRow(
                          item: item,
                          showBottomDivider: index < items.length - 1,
                          onTap: () => context.push('/warga/${item.id}'),
                        );
                      },
                      childCount: items.length,
                    ),
                  ),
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
  });

  final WargaListItemDto item;
  final bool showBottomDivider;
  final VoidCallback onTap;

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

    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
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
    );
  }
}
