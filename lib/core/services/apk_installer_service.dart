import 'dart:io';

import 'package:flutter/services.dart';

/// Jembatan native Android untuk mendeteksi arsitektur CPU (ABI) dan membuka
/// installer sistem APK secara langsung via `FileProvider` tanpa membuka browser.
class ApkInstallerService {
  ApkInstallerService._();

  static const MethodChannel _channel =
      MethodChannel('com.kumadayo.anduk/app_installer');

  static bool get isSupportedPlatform => Platform.isAndroid;

  /// Mendeteksi ABI utama perangkat (misal `arm64-v8a` atau `armeabi-v7a`).
  static Future<String> getPrimaryAbi() async {
    if (!isSupportedPlatform) return 'arm64-v8a';
    try {
      final abi = await _channel.invokeMethod<String>('getPrimaryAbi');
      return (abi != null && abi.isNotEmpty) ? abi : 'arm64-v8a';
    } catch (_) {
      return 'arm64-v8a';
    }
  }

  /// Mengecek apakah Android sudah mengizinkan Anduk memasang pembaruan APK.
  static Future<bool> canInstallPackages() async {
    if (!isSupportedPlatform) return false;
    try {
      final ok = await _channel.invokeMethod<bool>('canInstallPackages');
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Membuka halaman pengaturan sistem "Izinkan dari sumber ini" khusus untuk Anduk.
  static Future<void> openInstallPermissionSettings() async {
    if (!isSupportedPlatform) return;
    try {
      await _channel.invokeMethod<bool>('openInstallPermissionSettings');
    } catch (_) {
      // Abaikan bila OS tidak mendukung intent pengaturan tersebut
    }
  }

  /// Meluncurkan dialog instalasi APK native Android untuk file lokal `apkFilePath`.
  static Future<void> installApk(String apkFilePath) async {
    if (!isSupportedPlatform) {
      throw UnsupportedError('Instalasi APK langsung hanya tersedia di Android.');
    }
    await _channel.invokeMethod<bool>('installApk', {'path': apkFilePath});
  }
}
