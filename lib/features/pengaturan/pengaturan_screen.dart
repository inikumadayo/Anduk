import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/app_providers.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/cozy_grouped_card.dart';
import '../../shared/widgets/cozy_segmented_pill.dart';
import '../../shared/widgets/single_line_badge.dart';

/// Halaman Pengaturan — kartu terkelompok bergaya Cozy Editorial.
class PengaturanScreen extends ConsumerWidget {
  const PengaturanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.cozy;
    final profil = ref.watch(profilWilayahProvider);
    final themeMode = ref.watch(themeModeProvider);
    final pbbEnabled = ref.watch(pbbModuleEnabledProvider);
    final pbbYear = ref.watch(pbbActiveYearProvider);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
          children: [
            Text(
              'Pengaturan',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 22),

            const CozySectionHeader(title: 'WILAYAH & TAMPILAN'),
            CozyGroupedCard(
              children: [
                CozyActionTile(
                  icon: Icons.location_city_outlined,
                  iconBg: c.accentSoft,
                  iconColor: c.accent,
                  title: 'Profil Wilayah & Alamat Default',
                  subtitle: profil.namaWilayah,
                  onTap: () => context.push('/pengaturan/wilayah'),
                ),
                CozyActionTile(
                  icon: Icons.label_outline_rounded,
                  title: 'Kelola Master Tag',
                  subtitle: 'Buat & atur label kustom untuk Warga dan KK',
                  onTap: () => context.push('/pengaturan/tags'),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tema Tampilan',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 10),
                      CozySegmentedPill<ThemeMode>(
                        expand: true,
                        selected: themeMode,
                        onChanged: (next) {
                          ref.read(themeModeProvider.notifier).setThemeMode(next);
                        },
                        items: const [
                          CozySegmentItem(
                            value: ThemeMode.light,
                            label: 'Terang',
                          ),
                          CozySegmentItem(
                            value: ThemeMode.dark,
                            label: 'Gelap',
                          ),
                          CozySegmentItem(
                            value: ThemeMode.system,
                            label: 'Sistem',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 26),
            const CozySectionHeader(title: 'LAPORAN & ADMINISTRASI'),
            CozyGroupedCard(
              children: [
                CozyActionTile(
                  icon: Icons.bar_chart_rounded,
                  iconBg: c.tealSoft,
                  iconColor: c.teal,
                  title: 'Statistik Demografi Lengkap',
                  subtitle: '7 dimensi usia, wilayah, sosial & tren mutasi',
                  onTap: () => context.push('/statistik'),
                ),
                CozyActionTile(
                  icon: Icons.picture_as_pdf_outlined,
                  iconBg: c.accentSoft,
                  iconColor: c.accent,
                  title: 'Cetak PDF (A4/F4) & Export Excel',
                  subtitle: 'Laporan resmi, Samarkan NIK/KK, dan Import Excel',
                  onTap: () => context.push('/report'),
                ),
                CozyActionTile(
                  icon: Icons.description_outlined,
                  title: 'Template Surat (.docx) & Register Surat',
                  subtitle: 'Auto-nomor surat pengantar & arsip surat keluar',
                  onTap: () => context.push('/surat'),
                ),
                SwitchListTile.adaptive(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 4,
                  ),
                  title: Text(
                    'Modul Distribusi SPPT PBB',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  subtitle: Text(
                    'Tampilkan kartu progres PBB di Beranda (4 tab bawah tetap lapang)',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  value: pbbEnabled,
                  onChanged: (v) {
                    ref.read(pbbModuleEnabledProvider.notifier).setEnabled(v);
                  },
                ),
                if (pbbEnabled)
                  CozyActionTile(
                    icon: Icons.receipt_long_outlined,
                    iconBg: c.sageSoft,
                    iconColor: c.sage,
                    title: 'Distribusi SPPT PBB',
                    subtitle: 'Kelola NOP, ceklis per penerima, & Split NOP',
                    badgeText: '$pbbYear',
                    badgeTone: BadgeTone.success,
                    onTap: () => context.push('/pbb'),
                  ),
              ],
            ),

            const SizedBox(height: 26),
            const CozySectionHeader(title: 'KEAMANAN & PEMBARUAN'),
            CozyGroupedCard(
              children: [
                CozyActionTile(
                  icon: Icons.shield_outlined,
                  iconBg: c.successSoft,
                  iconColor: c.success,
                  title: 'Enkripsi Database Aktif',
                  subtitle: 'SQLCipher AES-256 · Kunci di Hardware Keystore',
                  badgeText: 'Aktif',
                  badgeTone: BadgeTone.success,
                  showChevron: false,
                ),
                CozyActionTile(
                  icon: Icons.backup_outlined,
                  title: 'App Lock, Backup (.anduk) & Migrasi',
                  subtitle: 'PIN/Biometrik, Backup AES-256-GCM & impor K-Database',
                  onTap: () => context.push('/pengaturan/keamanan'),
                ),
                CozyActionTile(
                  icon: Icons.system_update_outlined,
                  title: 'Cek Pembaruan Aplikasi',
                  subtitle: 'Pembaruan otomatis via GitHub Releases',
                  onTap: () => context.push('/pengaturan/keamanan'),
                ),
              ],
            ),

            const SizedBox(height: 24),
            Center(
              child: Text(
                'Anduk v1.0.0 · Offline-First Administrasi Kependudukan',
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
