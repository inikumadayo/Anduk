import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Mengelola App Lock (PIN 4–6 digit ter-hash SHA-256 + salt di Hardware Secure Storage)
/// serta Biometrik (`local_auth`) dengan proteksi cooldown 30 detik setelah 5 gagal.
class AppLockService {
  AppLockService(
    this._prefs, {
    FlutterSecureStorage? secureStorage,
    LocalAuthentication? localAuth,
  })  : _storage = secureStorage ?? const FlutterSecureStorage(),
        _localAuth = localAuth ?? LocalAuthentication();

  final SharedPreferences _prefs;
  final FlutterSecureStorage _storage;
  final LocalAuthentication _localAuth;

  static const _kPinHash = 'anduk_app_lock_pin_hash_v1';
  static const _kPinSalt = 'anduk_app_lock_pin_salt_v1';
  static const _kLockEnabled = 'anduk_app_lock_enabled_v1';
  static const _kBiometricEnabled = 'anduk_app_lock_biometric_v1';
  static const _kFailedAttempts = 'anduk_app_lock_failed_attempts_v1';
  static const _kCooldownUntil = 'anduk_app_lock_cooldown_until_v1';

  bool get isLockEnabled => _prefs.getBool(_kLockEnabled) ?? false;
  bool get isBiometricEnabled => _prefs.getBool(_kBiometricEnabled) ?? false;

  int get failedAttempts => _prefs.getInt(_kFailedAttempts) ?? 0;

  Duration get remainingCooldown {
    final untilMs = _prefs.getInt(_kCooldownUntil);
    if (untilMs == null) return Duration.zero;
    final diff = untilMs - DateTime.now().millisecondsSinceEpoch;
    return diff > 0 ? Duration(milliseconds: diff) : Duration.zero;
  }

  bool get isInCooldown => remainingCooldown > Duration.zero;

  Future<bool> canUseBiometrics() async {
    try {
      final supported = await _localAuth.isDeviceSupported();
      final canCheck = await _localAuth.canCheckBiometrics;
      return supported && canCheck;
    } on PlatformException {
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<void> setPin(String pin, {bool enableBiometric = false}) async {
    final salt = _randomSaltHex();
    final hash = await _hashPin(pin, salt);
    await _storage.write(key: _kPinSalt, value: salt);
    await _storage.write(key: _kPinHash, value: hash);
    await _prefs.setBool(_kLockEnabled, true);
    await _prefs.setBool(_kBiometricEnabled, enableBiometric);
    await _resetFailures();
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    await _prefs.setBool(_kBiometricEnabled, enabled);
  }

  Future<void> disableLock() async {
    await _storage.delete(key: _kPinHash);
    await _storage.delete(key: _kPinSalt);
    await _prefs.setBool(_kLockEnabled, false);
    await _prefs.setBool(_kBiometricEnabled, false);
    await _resetFailures();
  }

  Future<bool> verifyPin(String pin) async {
    if (isInCooldown) return false;

    final storedSalt = await _storage.read(key: _kPinSalt);
    final storedHash = await _storage.read(key: _kPinHash);
    if (storedSalt == null || storedHash == null) return false;

    final computed = await _hashPin(pin, storedSalt);
    final ok = _constantTimeEquals(computed, storedHash);
    if (ok) {
      await _resetFailures();
      return true;
    }

    final attempts = failedAttempts + 1;
    await _prefs.setInt(_kFailedAttempts, attempts);
    if (attempts >= 5) {
      final until =
          DateTime.now().add(const Duration(seconds: 30)).millisecondsSinceEpoch;
      await _prefs.setInt(_kCooldownUntil, until);
      await _prefs.setInt(_kFailedAttempts, 0);
    }
    return false;
  }

  Future<bool> authenticateWithBiometrics() async {
    if (!isBiometricEnabled || isInCooldown) return false;
    try {
      final ok = await _localAuth.authenticate(
        localizedReason: 'Buka kunci aplikasi Anduk',
      );
      if (ok) await _resetFailures();
      return ok;
    } on PlatformException {
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<void> _resetFailures() async {
    await _prefs.remove(_kFailedAttempts);
    await _prefs.remove(_kCooldownUntil);
  }

  static Future<String> _hashPin(String pin, String salt) async {
    final algo = Sha256();
    final digest = await algo.hash(utf8.encode('$salt:$pin'));
    return digest.bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  static String _randomSaltHex() {
    final rng = Random.secure();
    return List.generate(
      16,
      (_) => rng.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }

  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}
