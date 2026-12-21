import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/warga_filter_spec.dart';
import '../utils/age_calculator.dart';
import '../utils/data_normalizer.dart';

/// Scope ringkasan & statistik kependudukan di Beranda/Statistik.
enum PopulationScope {
  domisili,
  ktp,
}

/// Profil wilayah kerja pengurus RT/RW/Desa untuk header & autofill alamat KK.
@immutable
class ProfilWilayah {
  const ProfilWilayah({
    this.namaWilayah = 'Wilayah RT/RW',
    this.defaultRt = '',
    this.defaultRw = '',
    this.defaultKelurahan = '',
    this.defaultKecamatan = '',
    this.defaultKabupaten = '',
    this.defaultProvinsi = '',
    this.formatNomorSurat = '{NO}/RT.{RT}-RW.{RW}/{BULAN_ROMAWI}/{TAHUN}',
  });

  final String namaWilayah;
  final String defaultRt;
  final String defaultRw;
  final String defaultKelurahan;
  final String defaultKecamatan;
  final String defaultKabupaten;
  final String defaultProvinsi;
  final String formatNomorSurat;

  String get subtitleWilayah {
    final parts = <String>[
      if (defaultKelurahan.trim().isNotEmpty) 'Kel. ${defaultKelurahan.trim()}',
      if (defaultKecamatan.trim().isNotEmpty) 'Kec. ${defaultKecamatan.trim()}',
      if (defaultKabupaten.trim().isNotEmpty) defaultKabupaten.trim(),
    ];
    return parts.isEmpty ? 'Atur profil wilayah di Pengaturan' : parts.join(' · ');
  }

  ProfilWilayah copyWith({
    String? namaWilayah,
    String? defaultRt,
    String? defaultRw,
    String? defaultKelurahan,
    String? defaultKecamatan,
    String? defaultKabupaten,
    String? defaultProvinsi,
    String? formatNomorSurat,
  }) {
    return ProfilWilayah(
      namaWilayah: namaWilayah ?? this.namaWilayah,
      defaultRt: defaultRt ?? this.defaultRt,
      defaultRw: defaultRw ?? this.defaultRw,
      defaultKelurahan: defaultKelurahan ?? this.defaultKelurahan,
      defaultKecamatan: defaultKecamatan ?? this.defaultKecamatan,
      defaultKabupaten: defaultKabupaten ?? this.defaultKabupaten,
      defaultProvinsi: defaultProvinsi ?? this.defaultProvinsi,
      formatNomorSurat: formatNomorSurat ?? this.formatNomorSurat,
    );
  }

  Map<String, dynamic> toJson() => {
        'namaWilayah': namaWilayah,
        'defaultRt': defaultRt,
        'defaultRw': defaultRw,
        'defaultKelurahan': defaultKelurahan,
        'defaultKecamatan': defaultKecamatan,
        'defaultKabupaten': defaultKabupaten,
        'defaultProvinsi': defaultProvinsi,
        'formatNomorSurat': formatNomorSurat,
      };

  factory ProfilWilayah.fromJson(Map<String, dynamic> json) {
    return ProfilWilayah(
      namaWilayah: (json['namaWilayah'] as String?)?.trim().isNotEmpty == true
          ? (json['namaWilayah'] as String).trim()
          : 'Wilayah RT/RW',
      defaultRt: DataNormalizer.normalizeRtRw((json['defaultRt'] as String?) ?? ''),
      defaultRw: DataNormalizer.normalizeRtRw((json['defaultRw'] as String?) ?? ''),
      defaultKelurahan: ((json['defaultKelurahan'] as String?) ?? '').trim(),
      defaultKecamatan: ((json['defaultKecamatan'] as String?) ?? '').trim(),
      defaultKabupaten: ((json['defaultKabupaten'] as String?) ?? '').trim(),
      defaultProvinsi: ((json['defaultProvinsi'] as String?) ?? '').trim(),
      formatNomorSurat: (json['formatNomorSurat'] as String?)?.trim().isNotEmpty == true
          ? (json['formatNomorSurat'] as String).trim()
          : '{NO}/RT.{RT}-RW.{RW}/{BULAN_ROMAWI}/{TAHUN}',
    );
  }
}

/// Service persistensi preferensi lokal ringan berbasis `SharedPreferences`.
class PreferencesService {
  PreferencesService(this._prefs);

  final SharedPreferences _prefs;

  static const _kProfilWilayah = 'anduk_profil_wilayah_v1';
  static const _kThemeMode = 'anduk_theme_mode_v1';
  static const _kBerandaScope = 'anduk_beranda_scope_v1';
  static const _kAgeCategories = 'anduk_age_categories_v1';
  static const _kSavedPresets = 'anduk_saved_filter_presets_v1';
  static const _kGithubRepo = 'anduk_github_repo_v1';
  static const _kLastUpdateCheck = 'anduk_last_update_check_v1';
  static const _kSkippedUpdateVersion = 'anduk_skipped_update_version_v1';
  static const _kPbbModuleEnabled = 'anduk_pbb_module_enabled_v1';
  static const _kPbbActiveYear = 'anduk_pbb_active_year_v1';
  static const _kLastBackupAt = 'anduk_last_backup_at_v1';

  ProfilWilayah loadProfilWilayah() {
    final raw = _prefs.getString(_kProfilWilayah);
    if (raw == null || raw.isEmpty) return const ProfilWilayah();
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return ProfilWilayah.fromJson(map);
    } catch (_) {
      return const ProfilWilayah();
    }
  }

  Future<void> saveProfilWilayah(ProfilWilayah profil) async {
    final normalized = profil.copyWith(
      defaultRt: DataNormalizer.normalizeRtRw(profil.defaultRt),
      defaultRw: DataNormalizer.normalizeRtRw(profil.defaultRw),
    );
    await _prefs.setString(_kProfilWilayah, jsonEncode(normalized.toJson()));
  }

  ThemeMode loadThemeMode() {
    return switch (_prefs.getString(_kThemeMode)) {
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.light,
    };
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    final val = switch (mode) {
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
      ThemeMode.light => 'light',
    };
    await _prefs.setString(_kThemeMode, val);
  }

  PopulationScope loadBerandaScope() {
    return _prefs.getString(_kBerandaScope) == 'ktp'
        ? PopulationScope.ktp
        : PopulationScope.domisili;
  }

  Future<void> saveBerandaScope(PopulationScope scope) async {
    await _prefs.setString(
      _kBerandaScope,
      scope == PopulationScope.ktp ? 'ktp' : 'domisili',
    );
  }

  List<AgeCategoryDef> loadAgeCategories() {
    final raw = _prefs.getString(_kAgeCategories);
    if (raw == null || raw.isEmpty) return AgeCalculator.defaultCategories;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      final parsed = list
          .whereType<Map<String, dynamic>>()
          .map(AgeCategoryDef.fromJson)
          .where((e) => e.key.isNotEmpty && e.label.isNotEmpty)
          .toList();
      return parsed.isEmpty ? AgeCalculator.defaultCategories : parsed;
    } catch (_) {
      return AgeCalculator.defaultCategories;
    }
  }

  Future<void> saveAgeCategories(List<AgeCategoryDef> categories) async {
    final encoded = categories.map((c) => c.toJson()).toList();
    await _prefs.setString(_kAgeCategories, jsonEncode(encoded));
  }

  Future<void> resetAgeCategories() async {
    await _prefs.remove(_kAgeCategories);
  }

  List<SavedFilterPreset> loadCustomFilterPresets() {
    final raw = _prefs.getString(_kSavedPresets);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map(SavedFilterPreset.fromJson)
          .where((p) => p.id.isNotEmpty && p.name.isNotEmpty)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveCustomFilterPresets(List<SavedFilterPreset> presets) async {
    final encoded = presets.where((p) => !p.isBuiltIn).map((p) => p.toJson()).toList();
    await _prefs.setString(_kSavedPresets, jsonEncode(encoded));
  }

  /// Repositori GitHub target untuk Cek Update (`owner/repo`).
  String loadGithubRepo() {
    final raw = _prefs.getString(_kGithubRepo)?.trim();
    if (raw == null || raw.isEmpty || !raw.contains('/')) {
      return 'inikumadayo/Anduk';
    }
    return raw;
  }

  Future<void> saveGithubRepo(String ownerSlashRepo) async {
    await _prefs.setString(_kGithubRepo, ownerSlashRepo.trim());
  }

  DateTime? loadLastUpdateCheck() {
    final ms = _prefs.getInt(_kLastUpdateCheck);
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  Future<void> saveLastUpdateCheck(DateTime dt) async {
    await _prefs.setInt(_kLastUpdateCheck, dt.millisecondsSinceEpoch);
  }

  String? loadSkippedUpdateVersion() =>
      _prefs.getString(_kSkippedUpdateVersion);

  Future<void> saveSkippedUpdateVersion(String? version) async {
    if (version == null || version.isEmpty) {
      await _prefs.remove(_kSkippedUpdateVersion);
    } else {
      await _prefs.setString(_kSkippedUpdateVersion, version.trim());
    }
  }

  /// Toggle visibilitas Modul Opsional Distribusi SPPT PBB (default aktif).
  bool loadPbbModuleEnabled() => _prefs.getBool(_kPbbModuleEnabled) ?? true;

  Future<void> savePbbModuleEnabled(bool enabled) async {
    await _prefs.setBool(_kPbbModuleEnabled, enabled);
  }

  int loadPbbActiveYear() => _prefs.getInt(_kPbbActiveYear) ?? DateTime.now().year;

  Future<void> savePbbActiveYear(int year) async {
    await _prefs.setInt(_kPbbActiveYear, year);
  }

  /// Waktu ekspor backup terenkripsi `.anduk` terakhir.
  DateTime? loadLastBackupAt() {
    final ms = _prefs.getInt(_kLastBackupAt);
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  Future<void> saveLastBackupAt(DateTime dt) async {
    await _prefs.setInt(_kLastBackupAt, dt.millisecondsSinceEpoch);
  }
}
