import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Mengelola kunci enkripsi SQLCipher 256-bit (64 karakter hex)
/// yang disimpan secara aman di Hardware Keystore (Android) / Keychain (iOS).
class DatabaseKeyService {
  DatabaseKeyService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const String _keyName = 'anduk_db_sqlcipher_key_v1';

  final FlutterSecureStorage _storage;

  /// Mengembalikan kunci 256-bit hex yang tersimpan, atau membangkitkan baru
  /// menggunakan CSPRNG (`Random.secure()`) pada peluncuran pertama.
  Future<String> getOrCreateKey() async {
    final existing = await _storage.read(key: _keyName);
    if (existing != null && _isValidHex256(existing)) {
      return existing;
    }

    final generated = _generateHexKey256();
    await _storage.write(key: _keyName, value: generated);
    return generated;
  }

  static bool _isValidHex256(String value) {
    return value.length == 64 && RegExp(r'^[0-9a-fA-F]{64}$').hasMatch(value);
  }

  static String _generateHexKey256() {
    final rng = Random.secure();
    final buffer = StringBuffer();
    for (var i = 0; i < 32; i++) {
      buffer.write(rng.nextInt(256).toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }
}
