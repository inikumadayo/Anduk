import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/providers/app_providers.dart';
import '../../core/services/apk_installer_service.dart';
import '../../core/services/github_update_service.dart';
import '../../core/theme/app_theme.dart';
import 'cozy_sheet_shell.dart';
import 'single_line_badge.dart';

/// Menampilkan Bottom Sheet pembaruan aplikasi dengan unduhan & instalasi langsung di dalam app
/// (dilengkapi progress bar, verifikasi SHA-256, dan fallback buka browser).
Future<void> showUpdateReleaseSheet({
  required BuildContext context,
  required GithubReleaseInfo release,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _UpdateReleaseSheet(release: release),
  );
}

enum _UpdatePhase {
  idle,
  downloading,
  verifying,
  needPermission,
  readyToInstall,
  error,
}

class _UpdateReleaseSheet extends ConsumerStatefulWidget {
  const _UpdateReleaseSheet({required this.release});

  final GithubReleaseInfo release;

  @override
  ConsumerState<_UpdateReleaseSheet> createState() =>
      _UpdateReleaseSheetState();
}

class _UpdateReleaseSheetState extends ConsumerState<_UpdateReleaseSheet>
    with WidgetsBindingObserver {
  _UpdatePhase _phase = _UpdatePhase.idle;
  int _receivedBytes = 0;
  int _totalBytes = 0;
  bool _cancelled = false;
  File? _downloadedFile;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    _cancelled = true;
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Otomatis mendeteksi ketika pengguna kembali dari halaman Pengaturan Izin Android.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        _phase == _UpdatePhase.needPermission &&
        _downloadedFile != null) {
      _checkPermissionAndInstall();
    }
  }

  String _formatMb(int bytes) => '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';

  Future<void> _startInAppDownload() async {
    if (!ApkInstallerService.isSupportedPlatform ||
        widget.release.downloadUrl == null) {
      await _openInBrowser();
      return;
    }

    setState(() {
      _cancelled = false;
      _receivedBytes = 0;
      _totalBytes = widget.release.assetSizeBytes ?? 0;
      _errorMessage = null;
      _phase = _UpdatePhase.downloading;
    });

    try {
      final updater = ref.read(githubUpdateServiceProvider);
      final file = await updater.downloadAndVerifyApk(
        release: widget.release,
        onProgress: (received, total) {
          if (!mounted) return;
          setState(() {
            _receivedBytes = received;
            if (total > 0) _totalBytes = total;
          });
        },
        onVerifying: () {
          if (!mounted) return;
          setState(() => _phase = _UpdatePhase.verifying);
        },
        isCancelled: () => _cancelled,
      );

      if (!mounted) return;
      _downloadedFile = file;
      await _checkPermissionAndInstall();
    } on UpdateDownloadCancelledException {
      if (!mounted) return;
      setState(() {
        _phase = _UpdatePhase.idle;
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _phase = _UpdatePhase.error;
        _errorMessage = e.toString().replaceFirst('FormatException: ', '');
      });
    }
  }

  Future<void> _checkPermissionAndInstall() async {
    final file = _downloadedFile;
    if (file == null || !await file.exists()) {
      setState(() => _phase = _UpdatePhase.idle);
      return;
    }

    final allowed = await ApkInstallerService.canInstallPackages();
    if (!mounted) return;
    if (!allowed) {
      setState(() => _phase = _UpdatePhase.needPermission);
      return;
    }

    setState(() => _phase = _UpdatePhase.readyToInstall);
    try {
      await ApkInstallerService.installApk(file.path);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _phase = _UpdatePhase.error;
        _errorMessage = 'Gagal membuka pemasang sistem: $e';
      });
    }
  }

  Future<void> _openInBrowser() async {
    final target = widget.release.downloadUrl ?? widget.release.htmlUrl;
    if (target.isNotEmpty) {
      await launchUrl(
        Uri.parse(target),
        mode: LaunchMode.externalApplication,
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    final release = widget.release;
    final progress = _totalBytes > 0
        ? (_receivedBytes / _totalBytes).clamp(0.0, 1.0)
        : null;

    return PopScope(
      canPop: _phase != _UpdatePhase.downloading &&
          _phase != _UpdatePhase.verifying,
      child: CozySheetBody(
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
            if (_phase == _UpdatePhase.idle || _phase == _UpdatePhase.error) ...[
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 200),
                child: SingleChildScrollView(
                  child: Text(
                    release.changelog.isEmpty
                        ? 'Pembaruan fitur, performa, dan perbaikan bug.'
                        : release.changelog,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: c.dangerSoft,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: c.danger,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        await ref
                            .read(githubUpdateServiceProvider)
                            .skipVersion(release.version);
                        if (context.mounted) Navigator.of(context).pop();
                      },
                      child: const Text('Lewati Versi'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _startInAppDownload,
                      icon: const Icon(Icons.system_update_alt_rounded, size: 18),
                      label: Text(
                        _phase == _UpdatePhase.error
                            ? 'Coba Lagi'
                            : 'Unduh & Pasang',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Center(
                child: TextButton(
                  onPressed: _openInBrowser,
                  child: Text(
                    'Atau unduh lewat browser',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: c.textMuted,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ),
            ] else if (_phase == _UpdatePhase.downloading ||
                _phase == _UpdatePhase.verifying) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: c.subtle,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _phase == _UpdatePhase.verifying
                                ? 'Memverifikasi keutuhan file (SHA-256)...'
                                : 'Mengunduh pembaruan...',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        if (progress != null &&
                            _phase == _UpdatePhase.downloading)
                          Text(
                            '${(progress * 100).round()}%',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  color: c.accent,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(100),
                      child: LinearProgressIndicator(
                        value: _phase == _UpdatePhase.verifying ? null : progress,
                        minHeight: 8,
                        backgroundColor: c.border,
                        color: c.accent,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _phase == _UpdatePhase.verifying
                          ? 'Memastikan file APK asli dan tidak rusak'
                          : (_totalBytes > 0
                              ? '${_formatMb(_receivedBytes)} dari ${_formatMb(_totalBytes)}'
                              : _formatMb(_receivedBytes)),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: _phase == _UpdatePhase.verifying
                    ? null
                    : () => setState(() => _cancelled = true),
                child: const Text('Batalkan Unduhan'),
              ),
            ] else if (_phase == _UpdatePhase.needPermission) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: c.warningSoft,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: c.warning.withValues(alpha: 0.35)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Izin Instalasi Diperlukan (1× Saja)',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'File pembaruan sudah selesai diunduh & terverifikasi. Aktifkan sakelar "Izinkan dari sumber ini" untuk Anduk, lalu kembali ke layar ini.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: c.textPrimary,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: () async {
                  await ApkInstallerService.openInstallPermissionSettings();
                },
                icon: const Icon(Icons.settings_outlined, size: 18),
                label: const Text('Buka Pengaturan Izin'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: _checkPermissionAndInstall,
                child: const Text('Sudah Diizinkan · Pasang Sekarang'),
              ),
            ] else if (_phase == _UpdatePhase.readyToInstall) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: c.successSoft,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle_outline_rounded, color: c.success),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'File APK terverifikasi. Silakan ketuk "Perbarui" pada dialog Android yang muncul.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: c.textPrimary,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Tutup'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _checkPermissionAndInstall,
                      icon: const Icon(Icons.install_mobile_rounded, size: 18),
                      label: const Text('Pasang Sekarang'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
