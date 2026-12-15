import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/providers/app_providers.dart';
import '../../core/services/github_update_service.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/cozy_grouped_card.dart';
import '../../shared/widgets/cozy_segmented_pill.dart';
import '../../shared/widgets/cozy_sheet_shell.dart';
import '../../shared/widgets/single_line_badge.dart';

/// Halaman Pengaturan — terstruktur rapi, ramah pengguna, bergaya Cozy Editorial.
class PengaturanScreen extends ConsumerStatefulWidget {
  const PengaturanScreen({super.key});

  @override
  ConsumerState<PengaturanScreen> createState() => _PengaturanScreenState();
}

class _PengaturanScreenState extends ConsumerState<PengaturanScreen> {
  static const _trakteerUrl = 'https://trakteer.id/kumadayo';

  String _appVersion = '1.1.0';
  bool _checkingUpdate = false;

  @override
  void initState() {
    super.initState();
    _loadAppVersion();
  }

  Future<void> _loadAppVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (mounted && info.version.isNotEmpty) {
        setState(() => _appVersion = info.version);
      }
    } catch (_) {
      // Fallback aman ke 1.0.0 pada lingkungan test
    }
  }

  Future<void> _checkGithubUpdate() async {
    if (_checkingUpdate) return;
    setState(() => _checkingUpdate = true);
    try {
      final updater = ref.read(githubUpdateServiceProvider);
      final result = await updater.checkForUpdate(isManual: true);
      if (!mounted) return;
      setState(() => _checkingUpdate = false);

      switch (result.status) {
        case UpdateCheckStatus.updateAvailable:
          await _showUpdateSheet(result.release!);
          break;
        case UpdateCheckStatus.upToDate:
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Anduk v${result.currentVersion} sudah merupakan versi terbaru.',
              ),
            ),
          );
          break;
        default:
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                result.errorMessage ?? 'Tidak dapat memeriksa pembaruan saat ini.',
              ),
            ),
          );
      }
    } finally {
      if (mounted) setState(() => _checkingUpdate = false);
    }
  }

  Future<void> _showUpdateSheet(GithubReleaseInfo release) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => CozySheetBody(
        title: 'Pembaruan ${release.tagName}',
        subtitle: release.releaseName,
        trailing: release.formattedSize.isNotEmpty
            ? SingleLineBadge(
                label: release.formattedSize,
                tone: BadgeTone.terracotta,
              )
            : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 220),
              child: SingleChildScrollView(
                child: Text(
                  release.changelog.isEmpty
                      ? 'Pembaruan performa dan perbaikan bug.'
                      : release.changelog,
                  style: Theme.of(ctx).textTheme.bodyMedium,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      await ref
                          .read(githubUpdateServiceProvider)
                          .skipVersion(release.version);
                      if (ctx.mounted) Navigator.of(ctx).pop();
                    },
                    child: const Text('Lewati Versi'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () async {
                      final target = release.downloadUrl ?? release.htmlUrl;
                      if (target.isNotEmpty) {
                        await launchUrl(
                          Uri.parse(target),
                          mode: LaunchMode.externalApplication,
                        );
                      }
                      if (ctx.mounted) Navigator.of(ctx).pop();
                    },
                    icon: const Icon(Icons.download_rounded, size: 18),
                    label: const Text('Unduh APK'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openTrakteer() async {
    final launched = await launchUrl(
      Uri.parse(_trakteerUrl),
      mode: LaunchMode.externalApplication,
    );
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak dapat membuka tautan Trakteer di perangkat ini.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    final profil = ref.watch(profilWilayahProvider);
    final themeMode = ref.watch(themeModeProvider);
    final pbbEnabled = ref.watch(pbbModuleEnabledProvider);
    final pbbYear = ref.watch(pbbActiveYearProvider);
    final lockEnabled = ref.watch(appLockServiceProvider).isLockEnabled;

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

            // 1. Wilayah & Data Master
            const CozySectionHeader(title: 'WILAYAH & DATA MASTER'),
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
                  subtitle: 'Atur label kustom untuk Warga dan Kartu Keluarga',
                  onTap: () => context.push('/pengaturan/tags'),
                ),
              ],
            ),

            // 2. Fitur & Administrasi
            const SizedBox(height: 26),
            const CozySectionHeader(title: 'FITUR & ADMINISTRASI'),
            CozyGroupedCard(
              children: [
                CozyActionTile(
                  icon: Icons.picture_as_pdf_outlined,
                  iconBg: c.accentSoft,
                  iconColor: c.accent,
                  title: 'Cetak PDF (A4/F4) & Excel',
                  subtitle: 'Laporan resmi, Samarkan NIK/KK, dan Import Excel',
                  onTap: () => context.push('/report'),
                ),
                CozyActionTile(
                  icon: Icons.description_outlined,
                  title: 'Template Surat (.docx) & Register',
                  subtitle: 'Auto-nomor surat pengantar & arsip surat keluar',
                  onTap: () => context.push('/surat'),
                ),
                CozyActionTile(
                  icon: Icons.bar_chart_rounded,
                  iconBg: c.tealSoft,
                  iconColor: c.teal,
                  title: 'Statistik Demografi Lengkap',
                  subtitle: '7 dimensi usia, wilayah, sosial & tren mutasi',
                  onTap: () => context.push('/statistik'),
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
                    'Tampilkan kartu progres PBB di Beranda',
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
                    title: 'Buka Distribusi SPPT PBB',
                    subtitle: 'Kelola NOP, ceklis per penerima, & Split NOP',
                    badgeText: '$pbbYear',
                    badgeTone: BadgeTone.success,
                    onTap: () => context.push('/pbb'),
                  ),
              ],
            ),

            // 3. Tampilan
            const SizedBox(height: 26),
            const CozySectionHeader(title: 'TAMPILAN'),
            CozyGroupedCard(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tema Aplikasi',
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

            // 4. Keamanan & Cadangan Data
            const SizedBox(height: 26),
            const CozySectionHeader(title: 'KEAMANAN & CADANGAN DATA'),
            CozyGroupedCard(
              children: [
                CozyActionTile(
                  icon: Icons.shield_outlined,
                  iconBg: c.successSoft,
                  iconColor: c.success,
                  title: 'Kunci Aplikasi, Backup & Migrasi',
                  subtitle:
                      'PIN/Biometrik, Backup terenkripsi (.anduk) & impor data lama',
                  badgeText: lockEnabled ? 'PIN Aktif' : null,
                  badgeTone: BadgeTone.success,
                  onTap: () => context.push('/pengaturan/keamanan'),
                ),
              ],
            ),

            // 5. Tentang & Dukungan Pengembang
            const SizedBox(height: 26),
            const CozySectionHeader(title: 'TENTANG & DUKUNGAN'),
            CozyGroupedCard(
              children: [
                CozyActionTile(
                  icon: Icons.system_update_outlined,
                  iconBg: c.tealSoft,
                  iconColor: c.teal,
                  title: _checkingUpdate
                      ? 'Memeriksa Pembaruan...'
                      : 'Cek Pembaruan Aplikasi',
                  subtitle: 'Periksa versi terbaru Anduk secara otomatis',
                  badgeText: 'v$_appVersion',
                  badgeTone: BadgeTone.neutral,
                  onTap: _checkingUpdate ? null : _checkGithubUpdate,
                ),
                CozyActionTile(
                  icon: Icons.local_cafe_outlined,
                  iconBg: c.accentSoft,
                  iconColor: c.accent,
                  title: 'Dukung Pengembang',
                  subtitle:
                      'Traktir kopi via Trakteer jika aplikasi ini membantu',
                  badgeText: 'Trakteer',
                  badgeTone: BadgeTone.terracotta,
                  onTap: _openTrakteer,
                ),
              ],
            ),

            const SizedBox(height: 28),
            // Footer Editorial & Signature Pengembang
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              decoration: BoxDecoration(
                color: c.subtle.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: c.border, width: 1),
              ),
              child: Column(
                children: [
                  Text(
                    '“Lost in quiet places, dreaming of worlds with magic.”',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontStyle: FontStyle.italic,
                          color: c.textPrimary,
                          height: 1.45,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '— kumadayo · Anduk v$_appVersion',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: c.textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
