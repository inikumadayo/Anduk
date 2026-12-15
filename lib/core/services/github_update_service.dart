import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

import 'preferences_service.dart';

/// Informasi rilis baru yang ditemukan di GitHub Releases.
class GithubReleaseInfo {
  const GithubReleaseInfo({
    required this.tagName,
    required this.version,
    required this.releaseName,
    required this.changelog,
    required this.publishedAt,
    required this.htmlUrl,
    this.downloadUrl,
    this.assetName,
    this.assetSizeBytes,
  });

  final String tagName;
  final String version;
  final String releaseName;
  final String changelog;
  final String publishedAt;
  final String htmlUrl;
  final String? downloadUrl;
  final String? assetName;
  final int? assetSizeBytes;

  String get formattedSize {
    final bytes = assetSizeBytes;
    if (bytes == null || bytes <= 0) return '';
    final mb = bytes / (1024 * 1024);
    return '${mb.toStringAsFixed(1)} MB';
  }
}

enum UpdateCheckStatus {
  updateAvailable,
  upToDate,
  throttled,
  skippedByUser,
  offlineOrError,
}

class UpdateCheckResult {
  const UpdateCheckResult({
    required this.status,
    required this.currentVersion,
    this.release,
    this.errorMessage,
  });

  final UpdateCheckStatus status;
  final String currentVersion;
  final GithubReleaseInfo? release;
  final String? errorMessage;
}

/// Layanan Cek Pembaruan Aplikasi dari GitHub Releases API (ramah offline-first).
/// Tidak meminta izin berbahaya `REQUEST_INSTALL_PACKAGES`; unduhan dibuka via browser sistem.
class GithubUpdateService {
  GithubUpdateService(
    this._prefs, {
    http.Client? client,
  }) : _client = client ?? http.Client();

  /// Repositori rilis resmi aplikasi Anduk (dikunci agar pengguna tidak salah ubah).
  static const String officialRepo = 'inikumadayo/Anduk';

  final PreferencesService _prefs;
  final http.Client _client;

  /// Mengecek rilis terbaru dari GitHub Releases.
  /// Bila `isManual == false`, cek dibatasi maks 1× per 24 jam & gagal diam-diam saat offline.
  Future<UpdateCheckResult> checkForUpdate({
    required bool isManual,
    String? currentVersionOverride,
    String preferredAbi = 'arm64-v8a',
  }) async {
    final currentVersion = currentVersionOverride ?? await _readAppVersion();

    if (!isManual) {
      final lastCheck = _prefs.loadLastUpdateCheck();
      if (lastCheck != null &&
          DateTime.now().difference(lastCheck) < const Duration(hours: 24)) {
        return UpdateCheckResult(
          status: UpdateCheckStatus.throttled,
          currentVersion: currentVersion,
        );
      }
    }

    const repo = officialRepo;
    final uri = Uri.parse('https://api.github.com/repos/$repo/releases/latest');

    try {
      final response = await _client
          .get(
            uri,
            headers: const {
              'Accept': 'application/vnd.github+json',
              'User-Agent': 'Anduk-Flutter-App',
            },
          )
          .timeout(const Duration(seconds: 12));

      if (response.statusCode != 200) {
        final msg = switch (response.statusCode) {
          404 => 'Belum ada rilis publik pada repositori $repo.',
          403 =>
            'Batas permintaan GitHub dari jaringan ini tercapai sementara. Coba lagi beberapa menit lagi.',
          _ => 'Gagal mengecek rilis (HTTP ${response.statusCode}).',
        };
        return UpdateCheckResult(
          status: UpdateCheckStatus.offlineOrError,
          currentVersion: currentVersion,
          errorMessage: msg,
        );
      }

      await _prefs.saveLastUpdateCheck(DateTime.now());
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final release = parseReleaseJson(json, preferredAbi: preferredAbi);

      if (!isNewerVersion(release.version, currentVersion)) {
        return UpdateCheckResult(
          status: UpdateCheckStatus.upToDate,
          currentVersion: currentVersion,
          release: release,
        );
      }

      final skipped = _prefs.loadSkippedUpdateVersion();
      if (!isManual && skipped == release.version) {
        return UpdateCheckResult(
          status: UpdateCheckStatus.skippedByUser,
          currentVersion: currentVersion,
          release: release,
        );
      }

      return UpdateCheckResult(
        status: UpdateCheckStatus.updateAvailable,
        currentVersion: currentVersion,
        release: release,
      );
    } catch (_) {
      return UpdateCheckResult(
        status: UpdateCheckStatus.offlineOrError,
        currentVersion: currentVersion,
        errorMessage: 'Tidak dapat terhubung ke GitHub. Pastikan koneksi internet aktif.',
      );
    }
  }

  Future<void> skipVersion(String version) =>
      _prefs.saveSkippedUpdateVersion(version);

  Future<String> _readAppVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      return info.version;
    } catch (_) {
      return '1.1.0';
    }
  }

  /// Parsing JSON respon GitHub Releases API & pemilihan aset APK terbaik sesuai ABI.
  static GithubReleaseInfo parseReleaseJson(
    Map<String, dynamic> json, {
    String preferredAbi = 'arm64-v8a',
  }) {
    final tagName = (json['tag_name'] as String?)?.trim() ?? 'v0.0.0';
    final version = normalizeSemVer(tagName);
    final releaseName = (json['name'] as String?)?.trim().isNotEmpty == true
        ? (json['name'] as String).trim()
        : tagName;
    final changelog = (json['body'] as String?)?.trim() ?? '';
    final publishedAt = (json['published_at'] as String?) ?? '';
    final htmlUrl = (json['html_url'] as String?) ?? '';

    final assets = (json['assets'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .where((a) => ((a['name'] as String?) ?? '').toLowerCase().endsWith('.apk'))
        .toList();

    Map<String, dynamic>? chosen;
    for (final a in assets) {
      final name = ((a['name'] as String?) ?? '').toLowerCase();
      if (name.contains(preferredAbi.toLowerCase())) {
        chosen = a;
        break;
      }
    }
    chosen ??= assets
        .where(
          (a) => ((a['name'] as String?) ?? '').toLowerCase().contains('universal'),
        )
        .firstOrNull;
    chosen ??= assets.firstOrNull;

    return GithubReleaseInfo(
      tagName: tagName,
      version: version,
      releaseName: releaseName,
      changelog: changelog,
      publishedAt: publishedAt,
      htmlUrl: htmlUrl,
      downloadUrl: chosen?['browser_download_url'] as String?,
      assetName: chosen?['name'] as String?,
      assetSizeBytes: (chosen?['size'] as num?)?.toInt(),
    );
  }

  static String normalizeSemVer(String raw) {
    final cleaned = raw.trim().replaceFirst(RegExp(r'^[vV]'), '');
    final withoutBuild = cleaned.split('+').first.split('-').first;
    return withoutBuild;
  }

  /// Membandingkan dua versi SemVer (`candidate > current`).
  static bool isNewerVersion(String candidate, String current) {
    List<int> parseParts(String v) => normalizeSemVer(v)
        .split('.')
        .map((p) => int.tryParse(p) ?? 0)
        .toList();

    final a = parseParts(candidate);
    final b = parseParts(current);
    final len = a.length > b.length ? a.length : b.length;

    for (var i = 0; i < len; i++) {
      final av = i < a.length ? a[i] : 0;
      final bv = i < b.length ? b[i] : 0;
      if (av != bv) return av > bv;
    }
    return false;
  }
}
