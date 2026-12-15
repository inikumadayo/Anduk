import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/providers/app_providers.dart';
import '../../core/services/anduk_archive_service.dart';
import '../../core/services/database_key_service.dart';
import '../../core/services/github_update_service.dart';
import '../../core/services/legacy_kdatabase_importer.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/data_normalizer.dart';
import '../../shared/widgets/cozy_grouped_card.dart';
import '../../shared/widgets/cozy_sheet_shell.dart';
import '../../shared/widgets/single_line_badge.dart';

/// Halaman Keamanan App Lock, Backup Terenkripsi `.anduk`, Migrasi K-Database Lama,
/// serta Pembaruan Aplikasi dari GitHub Releases.
class BackupSecurityScreen extends ConsumerStatefulWidget {
  const BackupSecurityScreen({super.key});

  @override
  ConsumerState<BackupSecurityScreen> createState() =>
      _BackupSecurityScreenState();
}

class _BackupSecurityScreenState extends ConsumerState<BackupSecurityScreen> {
  bool _canBiometric = false;
  bool _hasSnapshot = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _loadCapabilities();
  }

  Future<void> _loadCapabilities() async {
    final bio = await ref.read(appLockServiceProvider).canUseBiometrics();
    final snap = await AndukArchiveService.hasAutoSnapshot();
    if (mounted) {
      setState(() {
        _canBiometric = bio;
        _hasSnapshot = snap;
      });
    }
  }

  Future<String?> _askPasswordDialog({
    required String title,
    required String subtitle,
    required String confirmLabel,
  }) async {
    final ctrl = TextEditingController();
    var obscure = true;
    return showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(subtitle, style: Theme.of(ctx).textTheme.bodySmall),
              const SizedBox(height: 12),
              TextField(
                controller: ctrl,
                obscureText: obscure,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'Password Backup (min. 4 karakter)',
                  suffixIcon: IconButton(
                    icon: Icon(
                      obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () => setState(() => obscure = !obscure),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                if (ctrl.text.trim().length >= 4) {
                  Navigator.of(ctx).pop(ctrl.text.trim());
                }
              },
              child: Text(confirmLabel),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _configurePin() async {
    final pinCtrl = TextEditingController();
    final savedPin = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Atur PIN Kunci Aplikasi'),
        content: TextField(
          controller: pinCtrl,
          autofocus: true,
          obscureText: true,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(6),
          ],
          decoration: const InputDecoration(
            labelText: 'PIN 4–6 Digit',
            hintText: 'Masukkan 4 sampai 6 angka',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              if (pinCtrl.text.length >= 4) Navigator.of(ctx).pop(pinCtrl.text);
            },
            child: const Text('Aktifkan'),
          ),
        ],
      ),
    );

    if (savedPin != null) {
      await ref.read(appLockServiceProvider).setPin(
            savedPin,
            enableBiometric: _canBiometric,
          );
      setState(() {});
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('App Lock PIN berhasil diaktifkan.')),
        );
      }
    }
  }

  Future<void> _exportAndukBackup() async {
    final password = await _askPasswordDialog(
      title: 'Buat Backup Terenkripsi (.anduk)',
      subtitle:
          'Arsip memuat database, pengaturan, serta template .docx dan dienkripsi penuh dengan AES-256-GCM.',
      confirmLabel: 'Buat & Bagikan',
    );
    if (password == null) return;

    setState(() => _busy = true);
    try {
      final encrypted = await AndukArchiveService.exportEncryptedBundle(
        db: ref.read(appDatabaseProvider),
        prefs: ref.read(preferencesServiceProvider),
        password: password,
      );

      final tempDir = await getTemporaryDirectory();
      final dateStr = DataNormalizer.toIsoDate(DateTime.now());
      final file = File(p.join(tempDir.path, 'Anduk_Backup_$dateStr.anduk'));
      await file.writeAsBytes(encrypted, flush: true);

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: 'Backup Terenkripsi Anduk ($dateStr)',
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal membuat backup: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restoreAndukBackup() async {
    final file = await FilePicker.pickFile(type: FileType.any);
    if (file == null) return;
    final bytes = await file.readAsBytes();

    final password = await _askPasswordDialog(
      title: 'Pulihkan Backup (.anduk)',
      subtitle:
          'Auto-Snapshot lokal akan dibuat otomatis sebelum data ditimpa. Masukkan password backup:',
      confirmLabel: 'Pulihkan',
    );
    if (password == null) return;

    setState(() => _busy = true);
    try {
      final db = ref.read(appDatabaseProvider);
      final prefs = ref.read(preferencesServiceProvider);
      final deviceKey = await DatabaseKeyService().getOrCreateKey();

      // Safety Net: Auto-Snapshot sebelum menimpa database aktif
      await AndukArchiveService.createAutoSnapshot(
        db: db,
        prefs: prefs,
        deviceKey: deviceKey,
      );

      final summary = await AndukArchiveService.restoreEncryptedBundle(
        db: db,
        prefs: prefs,
        encryptedBytes: bytes,
        password: password,
      );

      ref.invalidate(profilWilayahProvider);
      ref.invalidate(savedFilterPresetsProvider);
      ref.invalidate(pbbModuleEnabledProvider);
      await _loadCapabilities();

      if (mounted) {
        final pbbInfo = summary.pbbObjekCount > 0
            ? ', ${summary.pbbObjekCount} objek PBB'
            : '';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Restore berhasil: ${summary.wargaCount} warga, ${summary.kkCount} KK, ${summary.templateCount} template$pbbInfo.',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Restore gagal: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restoreAutoSnapshot() async {
    setState(() => _busy = true);
    try {
      final deviceKey = await DatabaseKeyService().getOrCreateKey();
      final summary = await AndukArchiveService.restoreAutoSnapshot(
        db: ref.read(appDatabaseProvider),
        prefs: ref.read(preferencesServiceProvider),
        deviceKey: deviceKey,
      );
      ref.invalidate(profilWilayahProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Auto-Snapshot dipulihkan (${summary.wargaCount} warga, ${summary.kkCount} KK).',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memulihkan snapshot: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _importLegacyJson() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();

    setState(() => _busy = true);
    try {
      final jsonStr = String.fromCharCodes(bytes);
      final res = await LegacyKDatabaseImporter.importJsonString(
        db: ref.read(appDatabaseProvider),
        jsonContent: jsonStr,
        targetPbbYear: ref.read(pbbActiveYearProvider),
      );
      if (res.pbbImported > 0) {
        await ref.read(pbbModuleEnabledProvider.notifier).setEnabled(true);
      }
      if (mounted) {
        final pbbPart = res.pbbImported > 0
            ? ', ${res.pbbImported} SPPT PBB'
            : '';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Migrasi selesai: ${res.wargaImported} warga, ${res.kkImported} KK, '
              '${res.mutasiImported} mutasi, ${res.tagsImported} tag$pbbPart (${res.skippedCount + res.pbbSkipped} dilewati).',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal membaca backup K-Database lama: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _editGithubRepo() async {
    final prefs = ref.read(preferencesServiceProvider);
    final ctrl = TextEditingController(text: prefs.loadGithubRepo());
    final saved = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Repositori GitHub Rilis'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            labelText: 'owner/repo',
            hintText: 'Contoh: inikumadayo/Anduk',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              final v = ctrl.text.trim();
              if (v.contains('/')) Navigator.of(ctx).pop(v);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (saved != null) {
      await prefs.saveGithubRepo(saved);
      setState(() {});
    }
  }

  Future<void> _checkGithubUpdate() async {
    setState(() => _busy = true);
    try {
      final updater = ref.read(githubUpdateServiceProvider);
      final result = await updater.checkForUpdate(isManual: true);
      if (!mounted) return;
      setState(() => _busy = false);

      switch (result.status) {
        case UpdateCheckStatus.updateAvailable:
          await _showUpdateDialog(result.release!);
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
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _showUpdateDialog(GithubReleaseInfo release) async {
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

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    final lockSvc = ref.watch(appLockServiceProvider);
    final repo = ref.watch(preferencesServiceProvider).loadGithubRepo();

    return Scaffold(
      appBar: AppBar(title: const Text('Keamanan, Backup & Update')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
        children: [
          const CozySectionHeader(title: 'KEAMANAN & APP LOCK'),
          CozyGroupedCard(
            children: [
              CozyActionTile(
                icon: Icons.lock_outline_rounded,
                iconBg: lockSvc.isLockEnabled ? c.successSoft : c.surfaceMuted,
                iconColor: lockSvc.isLockEnabled ? c.success : c.primary,
                title: lockSvc.isLockEnabled
                    ? 'App Lock PIN Aktif'
                    : 'Aktifkan App Lock (PIN)',
                subtitle: lockSvc.isLockEnabled
                    ? 'Ketuk untuk mengganti PIN'
                    : 'Kunci akses data warga + blur di Recent Apps',
                badgeText: lockSvc.isLockEnabled ? 'Aktif' : null,
                badgeTone: BadgeTone.success,
                onTap: _configurePin,
              ),
              if (lockSvc.isLockEnabled && _canBiometric)
                SwitchListTile.adaptive(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 18),
                  title: const Text('Buka dengan Sidik Jari / Biometrik'),
                  value: lockSvc.isBiometricEnabled,
                  onChanged: (v) async {
                    await lockSvc.setBiometricEnabled(v);
                    setState(() {});
                  },
                ),
              if (lockSvc.isLockEnabled)
                CozyActionTile(
                  icon: Icons.lock_open_rounded,
                  iconBg: c.dangerSoft,
                  iconColor: c.danger,
                  title: 'Nonaktifkan App Lock',
                  onTap: () async {
                    await lockSvc.disableLock();
                    setState(() {});
                  },
                ),
            ],
          ),

          const SizedBox(height: 26),
          const CozySectionHeader(title: 'BACKUP TERENKRIPSI (.ANDUK)'),
          CozyGroupedCard(
            children: [
              CozyActionTile(
                icon: Icons.cloud_upload_outlined,
                iconBg: c.accentSoft,
                iconColor: c.accent,
                title: 'Ekspor Backup (.anduk)',
                subtitle: 'Database + Pengaturan + Template .docx (AES-256-GCM)',
                onTap: _busy ? null : _exportAndukBackup,
              ),
              CozyActionTile(
                icon: Icons.restore_rounded,
                title: 'Pulihkan dari File (.anduk)',
                subtitle: 'Membuat Auto-Snapshot lokal otomatis sebelum menimpa',
                onTap: _busy ? null : _restoreAndukBackup,
              ),
              if (_hasSnapshot)
                CozyActionTile(
                  icon: Icons.history_rounded,
                  iconBg: c.warningSoft,
                  iconColor: c.warning,
                  title: 'Pulihkan Auto-Snapshot Terakhir',
                  subtitle: 'Undo Safety Net sebelum operasi restore terakhir',
                  onTap: _busy ? null : _restoreAutoSnapshot,
                ),
            ],
          ),

          const SizedBox(height: 26),
          const CozySectionHeader(title: 'PEMBARUAN GITHUB RELEASES'),
          CozyGroupedCard(
            children: [
              CozyActionTile(
                icon: Icons.system_update_outlined,
                iconBg: c.tealSoft,
                iconColor: c.teal,
                title: 'Cek Pembaruan Sekarang',
                subtitle: 'Sumber: github.com/$repo',
                onTap: _busy ? null : _checkGithubUpdate,
              ),
              CozyActionTile(
                icon: Icons.link_rounded,
                title: 'Ubah Repositori GitHub',
                subtitle: repo,
                onTap: _editGithubRepo,
              ),
            ],
          ),

          const SizedBox(height: 26),
          const CozySectionHeader(title: 'UTILITAS MIGRASI SEMENTARA'),
          CozyGroupedCard(
            children: [
              CozyActionTile(
                icon: Icons.swap_horizontal_circle_outlined,
                title: 'Migrasi dari K-Database Lama (.json)',
                subtitle:
                    'Konversi backup React Native lama (Warga, KK, Tag & SPPT PBB)',
                onTap: _busy ? null : _importLegacyJson,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
