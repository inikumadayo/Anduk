import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'apk_installer_service.dart';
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
    this.checksumUrl,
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
  final String? checksumUrl;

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
  GithubUpdateService(this._prefs, {http.Client? client})
    : _client = client ?? http.Client();

  /// Repositori rilis resmi aplikasi Anduk (dikunci agar pengguna tidak salah ubah).
  static const String officialRepo = 'inikumadayo/Anduk';

  final PreferencesService _prefs;
  final http.Client _client;

  /// Mengecek rilis terbaru dari GitHub Releases.
  /// Bila `isManual == false`, cek dibatasi maks 1× per 24 jam & gagal diam-diam saat offline.
  Future<UpdateCheckResult> checkForUpdate({
    required bool isManual,
    String? currentVersionOverride,
    String? preferredAbi,
  }) async {
    final currentVersion = currentVersionOverride ?? await _readAppVersion();
    final effectiveAbi = preferredAbi ?? await ApkInstallerService.getPrimaryAbi();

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
          403 => 'Batas permintaan GitHub dari jaringan ini tercapai sementara. Coba lagi beberapa menit lagi.',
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
      final release = parseReleaseJson(json, preferredAbi: effectiveAbi);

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
        errorMessage:
            'Tidak dapat terhubung ke GitHub. Pastikan koneksi internet aktif.',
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
      return '1.2.1';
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

    final allAssets = (json['assets'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList();
    final assets = allAssets
        .where(
          (a) => ((a['name'] as String?) ?? '').toLowerCase().endsWith('.apk'),
        )
        .toList();
    final checksumAsset = allAssets
        .where(
          (a) => ((a['name'] as String?) ?? '').toLowerCase().contains('sha256'),
        )
        .firstOrNull;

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
          (a) => ((a['name'] as String?) ?? '').toLowerCase().contains(
            'universal',
          ),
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
      checksumUrl: checksumAsset?['browser_download_url'] as String?,
    );
  }

  /// Mengunduh file APK langsung ke direktori cache `apk_updates/` secara streaming,
  /// melaporkan progres unduhan, dan memverifikasi integritas SHA-256 (bila tersedia).
  Future<File> downloadAndVerifyApk({
    required GithubReleaseInfo release,
    required void Function(int receivedBytes, int totalBytes) onProgress,
    void Function()? onVerifying,
    bool Function()? isCancelled,
    Directory? outputDirOverride,
  }) async {
    final url = release.downloadUrl;
    if (url == null || url.isEmpty) {
      throw const FormatException(
        'Tautan file APK tidak ditemukan pada rilis ini.',
      );
    }

    final baseDir = outputDirOverride ?? await getTemporaryDirectory();
    final updatesDir = Directory(p.join(baseDir.path, 'apk_updates'));
    if (!await updatesDir.exists()) {
      await updatesDir.create(recursive: true);
    } else {
      // Bersihkan file APK update lama agar hemat penyimpanan HP
      await for (final entity in updatesDir.list()) {
        if (entity is File && entity.path.toLowerCase().endsWith('.apk')) {
          try {
            await entity.delete();
          } catch (_) {}
        }
      }
    }

    final safeVersion =
        release.version.replaceAll(RegExp(r'[^0-9A-Za-z._-]'), '_');
    final targetFile = File(p.join(updatesDir.path, 'anduk_$safeVersion.apk'));

    final client = http.Client();
    IOSink? sink;
    try {
      final request = http.Request('GET', Uri.parse(url))
        ..headers['User-Agent'] = 'Anduk-Flutter-App'
        ..headers['Accept'] = 'application/octet-stream';

      final streamed = await client.send(request).timeout(
            const Duration(seconds: 20),
          );
      if (streamed.statusCode < 200 || streamed.statusCode >= 300) {
        throw HttpException(
          'Gagal mengunduh APK (HTTP ${streamed.statusCode}).',
        );
      }

      final total =
          (streamed.contentLength != null && streamed.contentLength! > 0)
              ? streamed.contentLength!
              : (release.assetSizeBytes ?? 0);
      var received = 0;

      final fileSink = targetFile.openWrite();
      sink = fileSink;
      await for (final chunk in streamed.stream) {
        if (isCancelled?.call() == true) {
          await fileSink.close();
          sink = null;
          if (await targetFile.exists()) await targetFile.delete();
          throw const UpdateDownloadCancelledException();
        }
        fileSink.add(chunk);
        received += chunk.length;
        onProgress(received, total);
      }
      await fileSink.flush();
      await fileSink.close();
      sink = null;

      // Verifikasi SHA-256 otomatis terhadap SHA256SUMS.txt bila tersedia
      if (release.checksumUrl != null &&
          release.checksumUrl!.isNotEmpty &&
          release.assetName != null &&
          release.assetName!.isNotEmpty) {
        onVerifying?.call();
        final expectedHex = await _fetchExpectedSha256(
          client: client,
          checksumUrl: release.checksumUrl!,
          assetName: release.assetName!,
        );
        if (expectedHex != null) {
          final fileBytes = await targetFile.readAsBytes();
          final digest = await Sha256().hash(fileBytes);
          final actualHex = digest.bytes
              .map((b) => b.toRadixString(16).padLeft(2, '0'))
              .join()
              .toLowerCase();
          if (actualHex != expectedHex.toLowerCase()) {
            if (await targetFile.exists()) await targetFile.delete();
            throw const FormatException(
              'Verifikasi SHA-256 gagal: file APK rusak saat diunduh. Silakan coba lagi.',
            );
          }
        }
      }

      return targetFile;
    } catch (e) {
      if (sink != null) {
        try {
          await sink.close();
        } catch (_) {}
      }
      rethrow;
    } finally {
      client.close();
    }
  }

  /// Mem-parsing file `SHA256SUMS.txt` untuk menemukan hash hex 64-karakter milik `assetName`.
  static String? parseExpectedSha256(String sumsText, String assetName) {
    final target = assetName.trim().toLowerCase();
    for (final line in LineSplitter.split(sumsText)) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) continue;
      final match =
          RegExp(r'^([a-fA-F0-9]{64})\s+\*?(.+)$').firstMatch(trimmed);
      if (match == null) continue;
      final hash = match.group(1)!.toLowerCase();
      final file = p.basename(match.group(2)!.trim()).toLowerCase();
      if (file == target) return hash;
    }
    return null;
  }

  Future<String?> _fetchExpectedSha256({
    required http.Client client,
    required String checksumUrl,
    required String assetName,
  }) async {
    try {
      final resp = await client
          .get(
            Uri.parse(checksumUrl),
            headers: const {'User-Agent': 'Anduk-Flutter-App'},
          )
          .timeout(const Duration(seconds: 8));
      if (resp.statusCode != 200) return null;
      return parseExpectedSha256(resp.body, assetName);
    } catch (_) {
      return null;
    }
  }

  static String normalizeSemVer(String raw) {
    final cleaned = raw.trim().replaceFirst(RegExp(r'^[vV]'), '');
    final withoutBuild = cleaned.split('+').first.split('-').first;
    return withoutBuild;
  }

  /// Membandingkan dua versi SemVer (`candidate > current`).
  static bool isNewerVersion(String candidate, String current) {
    List<int> parseParts(String v) =>
        normalizeSemVer(v).split('.').map((p) => int.tryParse(p) ?? 0).toList();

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

/// Exception khusus saat pengguna menekan tombol Batal selama unduhan APK.
class UpdateDownloadCancelledException implements Exception {
  const UpdateDownloadCancelledException();
}
