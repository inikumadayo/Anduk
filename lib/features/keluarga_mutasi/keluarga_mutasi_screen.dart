import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/dukcapil_constants.dart';
import '../../core/database/daos/kk_dao.dart';
import '../../core/database/daos/mutasi_dao.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/data_normalizer.dart';
import '../../shared/widgets/cozy_empty_state.dart';
import '../../shared/widgets/cozy_grouped_card.dart';
import '../../shared/widgets/cozy_segmented_pill.dart';
import '../../shared/widgets/single_line_badge.dart';
import '../warga/warga_list_providers.dart';

final _kkSearchProvider = NotifierProvider<_KkSearchNotifier, String>(
  _KkSearchNotifier.new,
);

class _KkSearchNotifier extends Notifier<String> {
  @override
  String build() => '';
  void set(String v) => state = v;
}

final _kkListProvider = StreamProvider<List<KkListItemDto>>((ref) {
  final q = ref.watch(_kkSearchProvider);
  final onlyNoHead = ref.watch(kkOnlyWithoutHeadProvider);
  return ref
      .watch(kkDaoProvider)
      .watchKkList(searchQuery: q, onlyWithoutHead: onlyNoHead);
});

final _mutasiPeriodProvider =
    NotifierProvider<_MutasiPeriodNotifier, ({int year, int? month})>(
  _MutasiPeriodNotifier.new,
);

class _MutasiPeriodNotifier extends Notifier<({int year, int? month})> {
  @override
  ({int year, int? month}) build() {
    final now = DateTime.now();
    return (year: now.year, month: now.month);
  }

  void prevMonth() {
    final cur = state;
    if (cur.month == null) {
      state = (year: cur.year - 1, month: null);
    } else if (cur.month == 1) {
      state = (year: cur.year - 1, month: 12);
    } else {
      state = (year: cur.year, month: cur.month! - 1);
    }
  }

  void nextMonth() {
    final cur = state;
    if (cur.month == null) {
      state = (year: cur.year + 1, month: null);
    } else if (cur.month == 12) {
      state = (year: cur.year + 1, month: 1);
    } else {
      state = (year: cur.year, month: cur.month! + 1);
    }
  }

  void toggleFullYear() {
    final cur = state;
    if (cur.month == null) {
      state = (year: cur.year, month: DateTime.now().month);
    } else {
      state = (year: cur.year, month: null);
    }
  }
}

final _bukuMutasiListProvider = StreamProvider<List<BukuMutasiItemDto>>((ref) {
  final period = ref.watch(_mutasiPeriodProvider);
  return ref
      .watch(mutasiDaoProvider)
      .watchBukuMutasi(year: period.year, month: period.month);
});

final _bukuMutasiSummaryProvider = StreamProvider<BukuMutasiSummaryDto>((ref) {
  final period = ref.watch(_mutasiPeriodProvider);
  return ref
      .watch(mutasiDaoProvider)
      .watchBukuMutasiSummary(year: period.year, month: period.month);
});

/// Halaman gabungan Tab Keluarga & Buku Mutasi dengan segmented pill 1-baris.
class KeluargaMutasiScreen extends ConsumerStatefulWidget {
  const KeluargaMutasiScreen({super.key});

  @override
  ConsumerState<KeluargaMutasiScreen> createState() =>
      _KeluargaMutasiScreenState();
}

class _KeluargaMutasiScreenState extends ConsumerState<KeluargaMutasiScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(keluargaTabModeProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    mode == 0 ? 'Kartu Keluarga' : 'Buku Mutasi',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 14),
                  CozySegmentedPill<int>(
                    expand: true,
                    selected: mode,
                    onChanged: (next) {
                      ref.read(keluargaTabModeProvider.notifier).setMode(next);
                    },
                    items: const [
                      CozySegmentItem(value: 0, label: 'Kartu Keluarga'),
                      CozySegmentItem(value: 1, label: 'Buku Mutasi'),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: mode == 0
                  ? _KartuKeluargaTab(searchCtrl: _searchCtrl)
                  : const _BukuMutasiTab(),
            ),
          ],
        ),
      ),
    );
  }
}

class _KartuKeluargaTab extends ConsumerWidget {
  const _KartuKeluargaTab({required this.searchCtrl});

  final TextEditingController searchCtrl;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.cozy;
    final listAsync = ref.watch(_kkListProvider);
    final onlyNoHead = ref.watch(kkOnlyWithoutHeadProvider);

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: searchCtrl,
                  onChanged: (v) =>
                      ref.read(_kkSearchProvider.notifier).set(v),
                  decoration: InputDecoration(
                    hintText: 'Cari No. KK, nama kepala, alamat...',
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      size: 20,
                      color: c.textSecondary,
                    ),
                    suffixIcon: searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () {
                              searchCtrl.clear();
                              ref.read(_kkSearchProvider.notifier).set('');
                            },
                          )
                        : null,
                  ),
                ),
                if (onlyNoHead) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const SingleLineBadge(
                        label: 'Filter: KK Tanpa Kepala Keluarga',
                        tone: BadgeTone.warning,
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () {
                          ref
                              .read(kkOnlyWithoutHeadProvider.notifier)
                              .setOnlyWithoutHead(false);
                        },
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text('Reset'),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        listAsync.when(
          loading: () => const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          ),
          error: (err, _) => SliverFillRemaining(
            hasScrollBody: false,
            child: CozyEmptyState(
              icon: Icons.error_outline_rounded,
              title: 'Gagal memuat Kartu Keluarga',
              subtitle: '$err',
            ),
          ),
          data: (items) {
            if (items.isEmpty) {
              return SliverFillRemaining(
                hasScrollBody: false,
                child: CozyEmptyState(
                  icon: Icons.family_restroom_rounded,
                  title: onlyNoHead
                      ? 'Semua KK sudah memiliki Kepala Keluarga'
                      : 'Belum ada Kartu Keluarga',
                  subtitle: onlyNoHead
                      ? 'Tidak ada data anomali ditemukan.'
                      : 'Kartu Keluarga akan terbentuk otomatis saat Anda menambahkan warga dengan No. KK.',
                  actionLabel: onlyNoHead ? 'Tampilkan Semua KK' : 'Tambah Warga',
                  onAction: () {
                    if (onlyNoHead) {
                      ref
                          .read(kkOnlyWithoutHeadProvider.notifier)
                          .setOnlyWithoutHead(false);
                    } else {
                      context.push('/warga/add');
                    }
                  },
                ),
              );
            }

            return SliverPadding(
              padding: const EdgeInsets.only(bottom: 28),
              sliver: SliverFixedExtentList(
                itemExtent: 74.0,
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final kk = items[index];
                    final badge = kk.exceptionBadge;
                    final subtitleParts = <String>[
                      kk.rtRwLabel,
                      if (kk.alamat.isNotEmpty)
                        kk.alamat
                      else
                        DataNormalizer.formatIdSpaced(kk.noKk),
                    ];
                    return InkWell(
                      onTap: () => context.push('/kk/${kk.noKk}'),
                      child: Column(
                        children: [
                          Expanded(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 20),
                              child: Row(
                                children: [
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: c.surfaceMuted,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Icon(
                                      Icons.home_outlined,
                                      size: 20,
                                      color: c.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                kk.namaKepalaKeluarga,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleMedium,
                                              ),
                                            ),
                                            if (badge != null) ...[
                                              const SizedBox(width: 6),
                                              SingleLineBadge(
                                                label: badge,
                                                compact: true,
                                                tone: !kk.hasKepalaKeluarga
                                                    ? BadgeTone.warning
                                                    : BadgeTone.terracotta,
                                              ),
                                            ],
                                            const SizedBox(width: 6),
                                            SingleLineBadge(
                                              label:
                                                  '${kk.jumlahAnggotaAktif} jiwa',
                                              compact: true,
                                              tone: BadgeTone.neutral,
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          subtitleParts.join(' · '),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (index < items.length - 1)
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
                  },
                  childCount: items.length,
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _BukuMutasiTab extends ConsumerWidget {
  const _BukuMutasiTab();

  static const _bulanIndo = [
    '',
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.cozy;
    final period = ref.watch(_mutasiPeriodProvider);
    final listAsync = ref.watch(_bukuMutasiListProvider);
    final summaryAsync = ref.watch(_bukuMutasiSummaryProvider);
    final summary = summaryAsync.value ?? BukuMutasiSummaryDto.empty;

    final periodLabel = period.month != null
        ? '${_bulanIndo[period.month!]} ${period.year}'
        : 'Tahun ${period.year}';

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Column(
              children: [
                // Navigasi Periode
                CozyGroupedCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  showDividers: false,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => ref
                              .read(_mutasiPeriodProvider.notifier)
                              .prevMonth(),
                          icon: const Icon(Icons.chevron_left_rounded),
                          tooltip: 'Periode Sebelumnya',
                        ),
                        Expanded(
                          child: InkWell(
                            onTap: () => ref
                                .read(_mutasiPeriodProvider.notifier)
                                .toggleFullYear(),
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Column(
                                children: [
                                  Text(
                                    periodLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                  Text(
                                    period.month != null
                                        ? 'Ketuk untuk lihat 1 tahun penuh'
                                        : 'Ketuk untuk kembali ke per bulan',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => ref
                              .read(_mutasiPeriodProvider.notifier)
                              .nextMonth(),
                          icon: const Icon(Icons.chevron_right_rounded),
                          tooltip: 'Periode Berikutnya',
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Divider(height: 1, color: c.border),
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: _MiniStat(
                              label: 'Masuk / Lahir',
                              value: '+${summary.totalMasuk}',
                              color: c.success,
                            ),
                          ),
                          Expanded(
                            child: _MiniStat(
                              label: 'Keluar / Wafat',
                              value: '−${summary.totalKeluar}',
                              color: c.danger,
                            ),
                          ),
                          Expanded(
                            child: _MiniStat(
                              label: 'Total Catatan',
                              value: '${summary.totalSemua}',
                              color: c.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                  ],
                ),
              ],
            ),
          ),
        ),
        listAsync.when(
          loading: () => const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          ),
          error: (err, _) => SliverFillRemaining(
            hasScrollBody: false,
            child: CozyEmptyState(
              icon: Icons.error_outline_rounded,
              title: 'Gagal memuat Buku Mutasi',
              subtitle: '$err',
            ),
          ),
          data: (items) {
            if (items.isEmpty) {
              return SliverFillRemaining(
                hasScrollBody: false,
                child: CozyEmptyState(
                  icon: Icons.menu_book_outlined,
                  title: 'Belum ada catatan mutasi',
                  subtitle:
                      'Mutasi kelahiran, pendatang masuk, merantau, pindah, atau wafat pada $periodLabel akan muncul di sini.',
                ),
              );
            }

            return SliverPadding(
              padding: const EdgeInsets.only(bottom: 28),
              sliver: SliverFixedExtentList(
                itemExtent: 74.0,
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final item = items[index];
                    final subParts = <String>[
                      DataNormalizer.formatDateId(item.log.tanggalMutasi),
                      if (item.log.alamatTerkait.isNotEmpty)
                        item.log.alamatTerkait
                      else if (item.log.keterangan.isNotEmpty)
                        item.log.keterangan,
                    ];

                    return InkWell(
                      onTap: () => context.push('/warga/${item.log.wargaId}'),
                      child: Column(
                        children: [
                          Expanded(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 20),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.namaWarga,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium,
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          subParts.join(' · '),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  // Single-Line Pill Guard: dijamin tidak pernah wrap ke 2 baris
                                  SingleLineBadge(
                                    label: item.shortBadgeLabel,
                                    tone: _badgeToneForMutasi(
                                      item.log.jenisMutasi,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (index < items.length - 1)
                            Divider(
                              height: 1,
                              thickness: 1,
                              indent: 20,
                              endIndent: 20,
                              color: c.border,
                            ),
                        ],
                      ),
                    );
                  },
                  childCount: items.length,
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11.5),
        ),
        const SizedBox(height: 2),
        Text(
          value,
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

BadgeTone _badgeToneForMutasi(String jenis) {
  return switch (jenis) {
    JenisMutasi.lahir ||
    JenisMutasi.masuk ||
    JenisMutasi.kembaliDomisili =>
      BadgeTone.success,
    JenisMutasi.pindahKeluar || JenisMutasi.meninggal => BadgeTone.danger,
    JenisMutasi.merantau => BadgeTone.warning,
    _ => BadgeTone.terracotta,
  };
}
