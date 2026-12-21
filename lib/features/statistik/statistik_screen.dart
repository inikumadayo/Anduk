import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/daos/statistik_dao.dart';
import '../../core/database/daos/warga_dao.dart';
import '../../core/models/warga_filter_spec.dart';
import '../../core/providers/app_providers.dart';
import '../../core/services/preferences_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/age_calculator.dart';
import '../../shared/widgets/cozy_empty_state.dart';
import '../../shared/widgets/cozy_grouped_card.dart';
import '../../shared/widgets/cozy_segmented_pill.dart';
import '../../shared/widgets/cozy_sheet_shell.dart';
import '../../shared/widgets/single_line_badge.dart';
import '../warga/warga_list_providers.dart';

class _StatistikScopeNotifier extends Notifier<StatistikScope> {
  @override
  StatistikScope build() {
    final initialMode = ref.watch(berandaScopeProvider);
    return StatistikScope(
      populasiMode: initialMode,
      tahunMutasi: DateTime.now().year,
    );
  }

  void setPopulasiMode(PopulationScope mode) {
    state = state.copyWith(populasiMode: mode);
  }

  void setWilayah({String? rw, String? rt}) {
    state = state.copyWith(
      rw: rw,
      clearRw: rw == null,
      rt: rt,
      clearRt: rt == null,
    );
  }

  void setYear(int year) {
    state = state.copyWith(tahunMutasi: year);
  }
}

final _statistikScopeProvider =
    NotifierProvider<_StatistikScopeNotifier, StatistikScope>(
  _StatistikScopeNotifier.new,
);

final _statistikOverviewProvider =
    StreamProvider.autoDispose<StatistikOverviewDto>((ref) {
  final scope = ref.watch(_statistikScopeProvider);
  final ageCategories = ref.watch(ageCategoriesProvider);
  return ref.watch(statistikDaoProvider).watchStatistikOverview(
        scope,
        ageCategories: ageCategories,
      );
});

enum _SocialDimension {
  pendidikan,
  pekerjaan,
  perkawinan,
  agama,
  golDarah,
}

/// Layar Statistik Demografi Lengkap (7 Dimensi) dengan Scope Switcher & 1-Tap Drill-Down.
class StatistikScreen extends ConsumerStatefulWidget {
  const StatistikScreen({super.key});

  @override
  ConsumerState<StatistikScreen> createState() => _StatistikScreenState();
}

class _StatistikScreenState extends ConsumerState<StatistikScreen> {
  _SocialDimension _socialDim = _SocialDimension.pendidikan;

  void _drillDown(WargaFilterSpec spec) {
    ref.read(wargaFilterSpecProvider.notifier).applySpec(spec);
    context.go('/warga');
  }

  Future<void> _openWilayahFilterSheet(
    StatistikScope current,
    FilterOptionsDto options,
  ) async {
    String? pickedRw = current.rw;
    String? pickedRt = current.rt;

    final applied = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => CozySheetBody(
          title: 'Filter Wilayah',
          subtitle: 'Batasi statistik ke RW atau RT tertentu',
          trailing: TextButton(
            onPressed: () {
              setState(() {
                pickedRw = null;
                pickedRt = null;
              });
            },
            child: const Text('Semua'),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (options.rwOptions.isNotEmpty) ...[
                const CozySectionHeader(
                  title: 'PILIH RW',
                  horizontalIndent: 0,
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: options.rwOptions.map((rw) {
                    return ChoiceChip(
                      selected: pickedRw == rw,
                      showCheckmark: false,
                      label: Text('RW $rw', maxLines: 1, softWrap: false),
                      onSelected: (v) =>
                          setState(() => pickedRw = v ? rw : null),
                    );
                  }).toList(),
                ),
              ],
              if (options.rtOptions.isNotEmpty) ...[
                const SizedBox(height: 18),
                const CozySectionHeader(
                  title: 'PILIH RT',
                  horizontalIndent: 0,
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: options.rtOptions.map((rt) {
                    return ChoiceChip(
                      selected: pickedRt == rt,
                      showCheckmark: false,
                      label: Text('RT $rt', maxLines: 1, softWrap: false),
                      onSelected: (v) =>
                          setState(() => pickedRt = v ? rt : null),
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Terapkan Wilayah'),
              ),
            ],
          ),
        ),
      ),
    );

    if (applied == true) {
      ref
          .read(_statistikScopeProvider.notifier)
          .setWilayah(rw: pickedRw, rt: pickedRt);
    }
  }

  Future<void> _openAgeCategoriesEditorSheet() async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _AgeCategoriesEditorSheet(),
    );
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pengaturan kelompok usia disimpan.')),
      );
    }
  }

  Future<void> _openStatistikMenuSheet() async {
    final c = context.cozy;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => CozySheetBody(
        title: 'Opsi Statistik',
        subtitle: 'Sesuaikan kategori usia atau cetak laporan resmi',
        child: CozyGroupedCard(
          children: [
            CozyActionTile(
              icon: Icons.tune_rounded,
              iconBg: c.accentSoft,
              iconColor: c.accent,
              title: 'Atur Kelompok Usia',
              subtitle:
                  'Ubah batas umur Balita, Lansia, atau tambah kategori baru',
              onTap: () {
                Navigator.of(ctx).pop();
                _openAgeCategoriesEditorSheet();
              },
            ),
            CozyActionTile(
              icon: Icons.print_outlined,
              title: 'Cetak PDF Statistik',
              subtitle: 'Ekspor rekapitulasi demografi ke A4 / F4',
              onTap: () {
                Navigator.of(ctx).pop();
                context.push('/report?type=rekapStatistik');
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
    final scope = ref.watch(_statistikScopeProvider);
    final statsAsync = ref.watch(_statistikOverviewProvider);
    final options =
        ref.watch(availableFilterOptionsProvider).value ?? FilterOptionsDto.empty;

    final wilayahChipLabel = (scope.rt == null && scope.rw == null)
        ? 'Semua Wilayah'
        : [
            if (scope.rt != null) 'RT ${scope.rt}',
            if (scope.rw != null) 'RW ${scope.rw}',
          ].join(' / ');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistik Demografi'),
        actions: [
          CozyIconButton(
            onPressed: () => context.push('/report?type=rekapStatistik'),
            icon: Icons.print_outlined,
            tooltip: 'Cetak PDF Statistik',
          ),
          const SizedBox(width: 8),
          CozyIconButton(
            onPressed: _openStatistikMenuSheet,
            icon: Icons.more_horiz_rounded,
            tooltip: 'Opsi Statistik',
          ),
        ],
      ),
      body: Column(
        children: [
          // Bar Scope Switcher & Wilayah
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Row(
              children: [
                CozySegmentedPill<PopulationScope>(
                  selected: scope.populasiMode,
                  onChanged: (next) {
                    ref
                        .read(_statistikScopeProvider.notifier)
                        .setPopulasiMode(next);
                  },
                  items: const [
                    CozySegmentItem(
                      value: PopulationScope.domisili,
                      label: 'Domisili',
                    ),
                    CozySegmentItem(
                      value: PopulationScope.ktp,
                      label: 'KTP',
                    ),
                  ],
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: ActionChip(
                      avatar: Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: (scope.rt != null || scope.rw != null)
                            ? c.accent
                            : c.textSecondary,
                      ),
                      label: Text(
                        wilayahChipLabel,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onPressed: (options.rtOptions.isEmpty &&
                              options.rwOptions.isEmpty)
                          ? null
                          : () => _openWilayahFilterSheet(scope, options),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: statsAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              error: (err, _) => CozyEmptyState(
                icon: Icons.error_outline_rounded,
                title: 'Gagal memuat statistik',
                subtitle: '$err',
              ),
              data: (stats) {
                if (stats.totalJiwa == 0 &&
                    stats.mutasiBulanan.every(
                      (m) => m.masuk == 0 && m.keluar == 0,
                    )) {
                  return const CozyEmptyState(
                    icon: Icons.bar_chart_rounded,
                    title: 'Belum ada data untuk dianalisis',
                    subtitle:
                        'Tambahkan data warga terlebih dahulu atau ubah filter wilayah di atas.',
                  );
                }

                final baseSpec = scope.toBaseFilterSpec();

                return ListView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
                  children: [
                    // 1. RINGKASAN KPI & INDIKATOR DEMOGRAFI
                    _KpiOverviewCard(
                      stats: stats,
                      onTapTotal: () => _drillDown(baseSpec),
                      onTapWajibKtp: () => _drillDown(
                        baseSpec.copyWith(wajibKtpOnly: true),
                      ),
                      onTapProduktif: () => _drillDown(
                        baseSpec.copyWith(minAgeYears: 15, maxAgeYears: 64),
                      ),
                    ),

                    const SizedBox(height: 26),

                    // 2. DISTRIBUSI KELOMPOK USIA × GENDER (DINAMIS)
                    CozySectionHeader(
                      title: 'KELOMPOK USIA × GENDER',
                      trailing: TextButton.icon(
                        onPressed: _openAgeCategoriesEditorSheet,
                        icon: Icon(
                          Icons.tune_rounded,
                          size: 15,
                          color: c.accent,
                        ),
                        label: const Text(
                          'Atur Usia',
                          maxLines: 1,
                          softWrap: false,
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: c.accent,
                          backgroundColor: c.accentSoft,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          textStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(100),
                          ),
                        ),
                      ),
                    ),
                    _AgeDistributionCard(
                      buckets: stats.ageBuckets,
                      total: stats.totalJiwa,
                      onTapBucket: (b) => _drillDown(
                        baseSpec.copyWith(ageCategoryKey: b.category.key),
                      ),
                    ),

                    // 3. SEBARAN PER WILAYAH (RT / RW)
                    if (stats.byWilayah.isNotEmpty) ...[
                      const SizedBox(height: 26),
                      const CozySectionHeader(title: 'SEBARAN PER WILAYAH'),
                      CozyGroupedCard(
                        children: stats.byWilayah.map((reg) {
                          final ratio = stats.totalJiwa > 0
                              ? reg.total / stats.totalJiwa
                              : 0.0;
                          return _ProportionalStatRow(
                            title: reg.label,
                            subtitle:
                                'L ${reg.lakiLaki} · P ${reg.perempuan} · ${reg.jumlahKk} KK',
                            count: reg.total,
                            ratio: ratio,
                            barColor: c.teal,
                            onTap: (reg.rt.isEmpty && reg.rw.isEmpty)
                                ? null
                                : () => _drillDown(
                                      baseSpec.copyWith(
                                        rtList:
                                            reg.rt.isNotEmpty ? {reg.rt} : {},
                                        rwList:
                                            reg.rw.isNotEmpty ? {reg.rw} : {},
                                      ),
                                    ),
                          );
                        }).toList(),
                      ),
                    ],

                    // 4. JENIS HUNIAN
                    if (stats.byHunian.isNotEmpty) ...[
                      const SizedBox(height: 26),
                      const CozySectionHeader(title: 'JENIS HUNIAN'),
                      CozyGroupedCard(
                        children: stats.byHunian.map((item) {
                          final ratio = stats.totalJiwa > 0
                              ? item.count / stats.totalJiwa
                              : 0.0;
                          return _ProportionalStatRow(
                            title: item.label,
                            count: item.count,
                            ratio: ratio,
                            barColor: c.accent,
                            onTap: () => _drillDown(
                              baseSpec.copyWith(jenisHunian: {item.rawValue}),
                            ),
                          );
                        }).toList(),
                      ),
                    ],

                    // 5. DIMENSI SOSIAL & DEMOGRAFI (5 SUB-DIMENSI)
                    const SizedBox(height: 26),
                    const CozySectionHeader(title: 'PROFIL SOSIAL & DEMOGRAFI'),
                    SizedBox(
                      height: 40,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: _SocialDimension.values.map((dim) {
                          final selected = dim == _socialDim;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              selected: selected,
                              showCheckmark: false,
                              label: Text(
                                _socialDimLabel(dim),
                                maxLines: 1,
                                softWrap: false,
                              ),
                              onSelected: (_) =>
                                  setState(() => _socialDim = dim),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _SocialCategoryCard(
                      dimension: _socialDim,
                      stats: stats,
                      onTapCategory: (cat) {
                        if (cat.rawValue.isEmpty) return;
                        final next = switch (_socialDim) {
                          _SocialDimension.pendidikan =>
                            baseSpec.copyWith(pendidikan: {cat.rawValue}),
                          _SocialDimension.pekerjaan =>
                            baseSpec.copyWith(pekerjaan: {cat.rawValue}),
                          _SocialDimension.perkawinan =>
                            baseSpec.copyWith(statusPerkawinan: {cat.rawValue}),
                          _SocialDimension.agama =>
                            baseSpec.copyWith(agama: {cat.rawValue}),
                          _SocialDimension.golDarah =>
                            baseSpec.copyWith(golonganDarah: {cat.rawValue}),
                        };
                        _drillDown(next);
                      },
                    ),

                    // 6. SEBARAN TAG KUSTOM
                    if (stats.byTags.isNotEmpty) ...[
                      const SizedBox(height: 26),
                      const CozySectionHeader(title: 'SEBARAN TAG KUSTOM'),
                      CozyGroupedCard(
                        children: stats.byTags.map((tag) {
                          final ratio = stats.totalJiwa > 0
                              ? tag.count / stats.totalJiwa
                              : 0.0;
                          final col = parseHexColor(tag.warna);
                          return _ProportionalStatRow(
                            title: tag.nama,
                            count: tag.count,
                            ratio: ratio,
                            barColor: col,
                            leadingDotColor: col,
                            onTap: () => _drillDown(
                              baseSpec.copyWith(tagIds: {tag.tagId}),
                            ),
                          );
                        }).toList(),
                      ),
                    ],

                    // 7. TREN MUTASI 12 BULAN
                    const SizedBox(height: 26),
                    CozySectionHeader(
                      title: 'TREN MUTASI TAHUN ${scope.resolvedYear}',
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () => ref
                                .read(_statistikScopeProvider.notifier)
                                .setYear(scope.resolvedYear - 1),
                            icon: const Icon(Icons.chevron_left_rounded, size: 20),
                            visualDensity: VisualDensity.compact,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            onPressed: () => ref
                                .read(_statistikScopeProvider.notifier)
                                .setYear(scope.resolvedYear + 1),
                            icon: const Icon(Icons.chevron_right_rounded, size: 20),
                            visualDensity: VisualDensity.compact,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                    ),
                    _MonthlyMutasiCard(months: stats.mutasiBulanan),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiOverviewCard extends StatelessWidget {
  const _KpiOverviewCard({
    required this.stats,
    required this.onTapTotal,
    required this.onTapWajibKtp,
    required this.onTapProduktif,
  });

  final StatistikOverviewDto stats;
  final VoidCallback onTapTotal;
  final VoidCallback onTapWajibKtp;
  final VoidCallback onTapProduktif;

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    final total = stats.totalJiwa;
    final malePct = total > 0 ? (stats.lakiLaki / total) * 100 : 0.0;
    final femalePct = total > 0 ? (stats.perempuan / total) * 100 : 0.0;

    return CozyGroupedCard(
      padding: const EdgeInsets.all(20),
      showDividers: false,
      children: [
        InkWell(
          onTap: onTapTotal,
          borderRadius: BorderRadius.circular(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                stats.scope.populasiMode == PopulationScope.domisili
                    ? 'Total Populasi Domisili'
                    : 'Total Populasi KTP Setempat',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '$total',
                    style: Theme.of(context).textTheme.displayLarge,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'jiwa · ${stats.totalKk} KK',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: c.textSecondary,
                        ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ClipRRect(
          borderRadius: BorderRadius.circular(100),
          child: SizedBox(
            height: 8,
            child: total == 0
                ? Container(color: c.surfaceMuted)
                : Row(
                    children: [
                      Flexible(
                        flex: stats.lakiLaki.clamp(1, 1000000),
                        child: Container(color: c.primary),
                      ),
                      const SizedBox(width: 2),
                      Flexible(
                        flex: stats.perempuan.clamp(1, 1000000),
                        child: Container(color: c.accent),
                      ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Text(
              'Laki-laki ${stats.lakiLaki} (${malePct.toStringAsFixed(0)}%)',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const Spacer(),
            Text(
              'Perempuan ${stats.perempuan} (${femalePct.toStringAsFixed(0)}%)',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        const SizedBox(height: 16),
        Divider(height: 1, color: c.border),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _KpiTile(
                label: 'Wajib KTP (≥17)',
                value: '${stats.wajibKtpCount}',
                onTap: onTapWajibKtp,
              ),
            ),
            Container(width: 1, height: 36, color: c.border),
            const SizedBox(width: 14),
            Expanded(
              child: _KpiTile(
                label: 'Produktif (15–64)',
                value: '${stats.usiaProduktifCount}',
                onTap: onTapProduktif,
              ),
            ),
            Container(width: 1, height: 36, color: c.border),
            const SizedBox(width: 14),
            Expanded(
              child: _KpiTile(
                label: 'Ketergantungan',
                value: '${stats.dependencyRatio.toStringAsFixed(0)}%',
                onTap: null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            softWrap: false,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
          ),
        ],
      ),
    );
  }
}

class _AgeDistributionCard extends StatelessWidget {
  const _AgeDistributionCard({
    required this.buckets,
    required this.total,
    required this.onTapBucket,
  });

  final List<AgeGenderBucketDto> buckets;
  final int total;
  final ValueChanged<AgeGenderBucketDto> onTapBucket;

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    final maxBucket = buckets.fold<int>(1, (acc, b) => math.max(acc, b.total));

    return CozyGroupedCard(
      children: buckets.map((bucket) {
        final widthFactor = bucket.total / maxBucket;
        final maleShare =
            bucket.total > 0 ? bucket.lakiLaki / bucket.total : 0.5;
        return InkWell(
          onTap: () => onTapBucket(bucket),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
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
                              bucket.category.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            bucket.category.rangeLabel,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${bucket.total}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '(${bucket.lakiLaki}L/${bucket.perempuan}P)',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 11.5,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final barWidth =
                        (constraints.maxWidth * widthFactor).clamp(0.0, constraints.maxWidth);
                    return Container(
                      height: 7,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: c.surfaceMuted,
                        borderRadius: BorderRadius.circular(100),
                      ),
                      alignment: Alignment.centerLeft,
                      child: bucket.total == 0
                          ? const SizedBox.shrink()
                          : ClipRRect(
                              borderRadius: BorderRadius.circular(100),
                              child: SizedBox(
                                width: math.max(barWidth, 6.0),
                                height: 7,
                                child: Row(
                                  children: [
                                    if (bucket.lakiLaki > 0)
                                      Flexible(
                                        flex: (maleShare * 1000).round().clamp(1, 1000),
                                        child: Container(color: c.primary),
                                      ),
                                    if (bucket.perempuan > 0)
                                      Flexible(
                                        flex: ((1 - maleShare) * 1000).round().clamp(1, 1000),
                                        child: Container(color: c.accent),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _SocialCategoryCard extends StatelessWidget {
  const _SocialCategoryCard({
    required this.dimension,
    required this.stats,
    required this.onTapCategory,
  });

  final _SocialDimension dimension;
  final StatistikOverviewDto stats;
  final ValueChanged<CategoryStatDto> onTapCategory;

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    final items = switch (dimension) {
      _SocialDimension.pendidikan => stats.byPendidikan,
      _SocialDimension.pekerjaan => stats.byPekerjaan,
      _SocialDimension.perkawinan => stats.byPerkawinan,
      _SocialDimension.agama => stats.byAgama,
      _SocialDimension.golDarah => stats.byGolDarah,
    };

    if (items.isEmpty) {
      return CozyGroupedCard(
        padding: const EdgeInsets.all(18),
        showDividers: false,
        children: [
          Text(
            'Belum ada data untuk kategori ini.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      );
    }

    final maxVal = items.fold<int>(1, (acc, e) => math.max(acc, e.count));

    return CozyGroupedCard(
      children: items.map((item) {
        return _ProportionalStatRow(
          title: item.label,
          count: item.count,
          ratio: item.count / maxVal,
          barColor: c.primary,
          onTap: item.rawValue.isEmpty ? null : () => onTapCategory(item),
        );
      }).toList(),
    );
  }
}

class _ProportionalStatRow extends StatelessWidget {
  const _ProportionalStatRow({
    required this.title,
    this.subtitle,
    required this.count,
    required this.ratio,
    required this.barColor,
    this.leadingDotColor,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final int count;
  final double ratio;
  final Color barColor;
  final Color? leadingDotColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (leadingDotColor != null) ...[
                  CircleAvatar(radius: 5, backgroundColor: leadingDotColor),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '$count jiwa',
                  maxLines: 1,
                  softWrap: false,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                ),
                if (onTap != null) ...[
                  const SizedBox(width: 4),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: c.textTertiary,
                  ),
                ],
              ],
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 2),
              Text(
                subtitle!,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(100),
              child: LinearProgressIndicator(
                value: ratio.clamp(0.0, 1.0),
                minHeight: 6,
                backgroundColor: c.surfaceMuted,
                valueColor: AlwaysStoppedAnimation<Color>(barColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthlyMutasiCard extends StatelessWidget {
  const _MonthlyMutasiCard({required this.months});

  final List<MonthlyMutasiStatDto> months;

  static const _shortMonths = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agt', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    final totalMasuk = months.fold<int>(0, (s, m) => s + m.masuk);
    final totalKeluar = months.fold<int>(0, (s, m) => s + m.keluar);
    final maxBar = months.fold<int>(
      1,
      (acc, m) => math.max(acc, math.max(m.masuk, m.keluar)),
    );

    return CozyGroupedCard(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      showDividers: false,
      children: [
        Row(
          children: [
            SingleLineBadge(
              label: '+$totalMasuk Masuk/Lahir',
              tone: BadgeTone.success,
              compact: true,
            ),
            const SizedBox(width: 8),
            SingleLineBadge(
              label: '−$totalKeluar Keluar/Wafat',
              tone: BadgeTone.danger,
              compact: true,
            ),
          ],
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: 112,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: months.map((m) {
              final inH = (m.masuk / maxBar) * 76.0;
              final outH = (m.keluar / maxBar) * 76.0;
              return Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            width: 6,
                            height: m.masuk == 0 ? 3 : math.max(inH, 6),
                            decoration: BoxDecoration(
                              color: m.masuk == 0 ? c.surfaceMuted : c.success,
                              borderRadius: BorderRadius.circular(100),
                            ),
                          ),
                          const SizedBox(width: 2),
                          Container(
                            width: 6,
                            height: m.keluar == 0 ? 3 : math.max(outH, 6),
                            decoration: BoxDecoration(
                              color: m.keluar == 0 ? c.surfaceMuted : c.danger,
                              borderRadius: BorderRadius.circular(100),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _shortMonths[m.month - 1],
                      maxLines: 1,
                      softWrap: false,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(fontSize: 10),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

String _socialDimLabel(_SocialDimension dim) {
  return switch (dim) {
    _SocialDimension.pendidikan => 'Pendidikan',
    _SocialDimension.pekerjaan => 'Pekerjaan',
    _SocialDimension.perkawinan => 'Perkawinan',
    _SocialDimension.agama => 'Agama',
    _SocialDimension.golDarah => 'Gol. Darah',
  };
}

class _AgeCategoryDraftControllers {
  _AgeCategoryDraftControllers({
    required this.key,
    required String label,
    required int minYears,
    int? maxYears,
  })  : labelCtrl = TextEditingController(text: label),
        minCtrl = TextEditingController(text: minYears.toString()),
        maxCtrl = TextEditingController(text: maxYears?.toString() ?? '');

  final String key;
  final TextEditingController labelCtrl;
  final TextEditingController minCtrl;
  final TextEditingController maxCtrl;

  void dispose() {
    labelCtrl.dispose();
    minCtrl.dispose();
    maxCtrl.dispose();
  }
}

class _AgeCategoriesEditorSheet extends ConsumerStatefulWidget {
  const _AgeCategoriesEditorSheet();

  @override
  ConsumerState<_AgeCategoriesEditorSheet> createState() =>
      _AgeCategoriesEditorSheetState();
}

class _AgeCategoriesEditorSheetState
    extends ConsumerState<_AgeCategoriesEditorSheet> {
  final List<_AgeCategoryDraftControllers> _items = [];
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadFrom(ref.read(ageCategoriesProvider));
  }

  void _loadFrom(List<AgeCategoryDef> list) {
    for (final item in _items) {
      item.dispose();
    }
    _items.clear();
    for (final cat in list) {
      _items.add(
        _AgeCategoryDraftControllers(
          key: cat.key,
          label: cat.label,
          minYears: cat.minYears,
          maxYears: cat.maxYears,
        ),
      );
    }
  }

  @override
  void dispose() {
    for (final item in _items) {
      item.dispose();
    }
    super.dispose();
  }

  void _addCategory() {
    final newKey =
        'custom_${DateTime.now().millisecondsSinceEpoch}_${_items.length}';
    final prevMax = _items.isEmpty
        ? null
        : int.tryParse(_items.last.maxCtrl.text.trim());
    final suggestedMin = prevMax != null ? prevMax + 1 : 0;
    setState(() {
      _items.add(
        _AgeCategoryDraftControllers(
          key: newKey,
          label: '',
          minYears: suggestedMin,
        ),
      );
      _error = null;
    });
  }

  void _removeCategory(int index) {
    if (_items.length <= 1) return;
    setState(() {
      final removed = _items.removeAt(index);
      removed.dispose();
      _error = null;
    });
  }

  void _resetDefault() {
    setState(() {
      _loadFrom(AgeCalculator.defaultCategories);
      _error = null;
    });
  }

  Future<void> _save() async {
    final result = <AgeCategoryDef>[];
    for (var i = 0; i < _items.length; i++) {
      final item = _items[i];
      final label = item.labelCtrl.text.trim();
      if (label.isEmpty) {
        setState(() => _error = 'Nama kategori #${i + 1} tidak boleh kosong.');
        return;
      }
      final minVal = int.tryParse(item.minCtrl.text.trim());
      if (minVal == null || minVal < 0) {
        setState(
          () => _error = 'Usia minimum pada "$label" harus berupa angka >= 0.',
        );
        return;
      }
      final maxRaw = item.maxCtrl.text.trim();
      int? maxVal;
      if (maxRaw.isNotEmpty) {
        maxVal = int.tryParse(maxRaw);
        if (maxVal == null || maxVal < minVal) {
          setState(
            () => _error =
                'Usia maksimum pada "$label" harus kosong atau >= usia minimum ($minVal).',
          );
          return;
        }
      }
      result.add(
        AgeCategoryDef(
          key: item.key,
          label: label,
          minYears: minVal,
          maxYears: maxVal,
        ),
      );
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(ageCategoriesProvider.notifier).saveCategories(result);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Gagal menyimpan pengaturan usia: $e';
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    return CozySheetBody(
      title: 'Atur Kelompok Usia',
      subtitle:
          'Berlaku untuk Statistik, Quick Filter, PDF & ikut tersimpan di Backup .anduk',
      trailing: TextButton(
        onPressed: _saving ? null : _resetDefault,
        child: const Text('Reset'),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < _items.length; i++) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: c.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _items[i].labelCtrl,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'Nama Kategori',
                            hintText: 'Contoh: Balita, Pemuda, Lansia',
                            isDense: true,
                          ),
                        ),
                      ),
                      if (_items.length > 1) ...[
                        const SizedBox(width: 6),
                        IconButton(
                          onPressed: () => _removeCategory(i),
                          icon: Icon(
                            Icons.delete_outline_rounded,
                            size: 20,
                            color: c.danger,
                          ),
                          tooltip: 'Hapus kategori',
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _items[i].minCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(3),
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Min (thn)',
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _items[i].maxCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(3),
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Maks (thn)',
                            hintText: 'Kosong = +',
                            isDense: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          OutlinedButton.icon(
            onPressed: _saving ? null : _addCategory,
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Tambah Kelompok Usia'),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: c.danger,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
          const SizedBox(height: 18),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(
              _saving ? 'Menyimpan...' : 'Simpan Pengaturan Usia',
            ),
          ),
        ],
      ),
    );
  }
}
