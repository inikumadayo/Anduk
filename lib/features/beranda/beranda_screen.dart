import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/daos/warga_dao.dart';
import '../../core/models/warga_filter_spec.dart';
import '../../core/providers/app_providers.dart';
import '../../core/services/preferences_service.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/cozy_grouped_card.dart';
import '../../shared/widgets/cozy_segmented_pill.dart';
import '../../shared/widgets/single_line_badge.dart';
import '../warga/warga_list_providers.dart';

/// Halaman Beranda — desain lapang bergaya Cozy Editorial (Palette C).
class BerandaScreen extends ConsumerWidget {
  const BerandaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.cozy;
    final profil = ref.watch(profilWilayahProvider);
    final scope = ref.watch(berandaScopeProvider);
    final summaryAsync = ref.watch(berandaSummaryProvider);
    final summary = summaryAsync.value ?? BerandaSummaryDto.empty;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            // Header Wilayah 100% full-width tanpa berebut ruang dengan toggle
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profil.namaWilayah,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        profil.subtitleWilayah,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                IconButton.filledTonal(
                  onPressed: () => context.push('/warga/add'),
                  icon: const Icon(Icons.person_add_alt_1_rounded, size: 20),
                  tooltip: 'Tambah Warga',
                  style: IconButton.styleFrom(
                    backgroundColor: c.accentSoft,
                    foregroundColor: c.accent,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),

            // Single Calm Hero Card dengan toggle 1-baris Domisili | KTP di dalam kartu
            _PopulationHeroCard(
              scope: scope,
              summary: summary,
              isLoading: summaryAsync.isLoading && !summaryAsync.hasValue,
              onScopeChanged: (next) {
                ref.read(berandaScopeProvider.notifier).setScope(next);
              },
              onTapKk: () {
                ref.read(kkOnlyWithoutHeadProvider.notifier).setOnlyWithoutHead(false);
                ref.read(keluargaTabModeProvider.notifier).setMode(0);
                context.go('/keluarga');
              },
              onTapMutasi: () {
                ref.read(keluargaTabModeProvider.notifier).setMode(1);
                context.go('/keluarga');
              },
            ),

            // Kartu Audit Data (muncul kondisional hanya jika ada KK aktif tanpa Kepala Keluarga)
            if (summary.kkTanpaKepalaCount > 0) ...[
              const SizedBox(height: 16),
              CozyGroupedCard(
                backgroundColor: c.warningSoft,
                borderColor: c.warning.withValues(alpha: 0.3),
                children: [
                  CozyActionTile(
                    icon: Icons.warning_amber_rounded,
                    iconBg: c.warning.withValues(alpha: 0.16),
                    iconColor: c.warning,
                    title: '${summary.kkTanpaKepalaCount} KK tanpa Kepala Keluarga',
                    subtitle: 'Ketuk untuk meninjau & menunjuk kepala keluarga',
                    onTap: () {
                      ref
                          .read(kkOnlyWithoutHeadProvider.notifier)
                          .setOnlyWithoutHead(true);
                      ref.read(keluargaTabModeProvider.notifier).setMode(0);
                      context.go('/keluarga');
                    },
                  ),
                ],
              ),
            ],

            const SizedBox(height: 26),
            const CozySectionHeader(title: 'CATAT CEPAT'),
            CozyGroupedCard(
              children: [
                CozyActionTile(
                  icon: Icons.person_add_outlined,
                  iconBg: c.accentSoft,
                  iconColor: c.accent,
                  title: 'Tambah Warga Baru',
                  subtitle: 'Input data reguler atau lengkapi anggota KK',
                  onTap: () => context.push('/warga/add'),
                ),
                CozyActionTile(
                  icon: Icons.luggage_outlined,
                  iconBg: c.surfaceMuted,
                  iconColor: c.primary,
                  title: 'Catat Pendatang Masuk',
                  subtitle: 'Warga kos, kontrak, atau pindah masuk wilayah',
                  onTap: () => context.push('/warga/add?mode=masuk'),
                ),
                CozyActionTile(
                  icon: Icons.child_care_outlined,
                  iconBg: c.successSoft,
                  iconColor: c.success,
                  title: 'Catat Kelahiran Baru',
                  subtitle: 'Otomatis masuk KK & tercatat di Buku Mutasi',
                  onTap: () => context.push('/warga/add?mode=lahir'),
                ),
              ],
            ),

            const SizedBox(height: 26),
            const CozySectionHeader(title: 'ANALITIK & KLASIFIKASI'),
            CozyGroupedCard(
              children: [
                CozyActionTile(
                  icon: Icons.bar_chart_rounded,
                  iconBg: c.tealSoft,
                  iconColor: c.teal,
                  title: 'Statistik Demografi Lengkap',
                  subtitle: '7 dimensi usia, RT/RW, pendidikan, pekerjaan & mutasi',
                  onTap: () => context.push('/statistik'),
                ),
                CozyActionTile(
                  icon: Icons.home_work_outlined,
                  title: 'Pendatang, Kos & Kontrak',
                  subtitle: 'Warga berdomisili dengan KTP luar / hunian sementara',
                  badgeText: '${summary.totalPendatangAktif} jiwa',
                  badgeTone: BadgeTone.terracotta,
                  onTap: () {
                    ref.read(wargaFilterSpecProvider.notifier).applySpec(
                          const WargaFilterSpec(
                            klasifikasi: WargaPresetFilter.pendatang,
                          ),
                        );
                    context.go('/warga');
                  },
                ),
                CozyActionTile(
                  icon: Icons.flight_takeoff_rounded,
                  title: 'Warga Merantau (Non-Domisili)',
                  subtitle: 'KTP setempat yang sedang tinggal di luar wilayah',
                  badgeText: '${summary.totalRantauAktif} jiwa',
                  badgeTone: BadgeTone.neutral,
                  onTap: () {
                    ref.read(wargaFilterSpecProvider.notifier).applySpec(
                          const WargaFilterSpec(
                            klasifikasi: WargaPresetFilter.rantau,
                          ),
                        );
                    context.go('/warga');
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PopulationHeroCard extends StatelessWidget {
  const _PopulationHeroCard({
    required this.scope,
    required this.summary,
    required this.isLoading,
    required this.onScopeChanged,
    required this.onTapKk,
    required this.onTapMutasi,
  });

  final PopulationScope scope;
  final BerandaSummaryDto summary;
  final bool isLoading;
  final ValueChanged<PopulationScope> onScopeChanged;
  final VoidCallback onTapKk;
  final VoidCallback onTapMutasi;

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    final total = summary.totalScope;
    final maleRatio = total > 0 ? summary.lakiLaki / total : 0.5;
    final scopeTitle =
        scope == PopulationScope.domisili ? 'Tinggal di Sini' : 'KTP Setempat';

    return CozyGroupedCard(
      padding: const EdgeInsets.all(20),
      showDividers: false,
      children: [
        // Baris atas: label scope + 1-line toggle pill
        Row(
          children: [
            Expanded(
              child: Text(
                scopeTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: c.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            const SizedBox(width: 8),
            CozySegmentedPill<PopulationScope>(
              selected: scope,
              onChanged: onScopeChanged,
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
          ],
        ),

        const SizedBox(height: 18),

        // Angka Utama Populasi (36sp Bold tabular)
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              isLoading ? '—' : '${summary.totalScope}',
              style: Theme.of(context).textTheme.displayLarge,
            ),
            const SizedBox(width: 8),
            Text(
              'jiwa aktif',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: c.textSecondary,
                  ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        // Proportion bar gender lembut
        ClipRRect(
          borderRadius: BorderRadius.circular(100),
          child: SizedBox(
            height: 8,
            child: total == 0
                ? Container(color: c.surfaceMuted)
                : Row(
                    children: [
                      Flexible(
                        flex: (maleRatio * 1000).round().clamp(1, 999),
                        child: Container(color: c.primary),
                      ),
                      const SizedBox(width: 2),
                      Flexible(
                        flex: ((1 - maleRatio) * 1000).round().clamp(1, 999),
                        child: Container(color: c.accent),
                      ),
                    ],
                  ),
          ),
        ),

        const SizedBox(height: 10),

        // Legenda gender 1 baris
        Row(
          children: [
            _LegendDot(
              color: c.primary,
              label: 'Laki-laki',
              count: summary.lakiLaki,
            ),
            const SizedBox(width: 18),
            _LegendDot(
              color: c.accent,
              label: 'Perempuan',
              count: summary.perempuan,
            ),
          ],
        ),

        const SizedBox(height: 18),
        Divider(height: 1, thickness: 1, color: c.border),
        const SizedBox(height: 14),

        // Footer kartu: Kartu Keluarga & Mutasi Bulan Ini
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: onTapKk,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kartu Keluarga',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${summary.totalKkAktif} KK',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Container(width: 1, height: 34, color: c.border),
            const SizedBox(width: 16),
            Expanded(
              child: InkWell(
                onTap: onTapMutasi,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mutasi Bulan Ini',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            '+${summary.mutasiMasukBulanIni}',
                            maxLines: 1,
                            softWrap: false,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  color: c.success,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                          ),
                          Text(
                            '  /  ',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          Text(
                            '−${summary.mutasiKeluarBulanIni}',
                            maxLines: 1,
                            softWrap: false,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  color: c.danger,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.color,
    required this.label,
    required this.count,
  });

  final Color color;
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          '$label ',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        Text(
          '$count',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: c.textPrimary,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
        ),
      ],
    );
  }
}
