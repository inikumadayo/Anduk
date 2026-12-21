import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../database/app_database.dart';
import '../database/daos/kk_dao.dart';
import '../database/daos/mutasi_dao.dart';
import '../database/daos/pbb_dao.dart';
import '../database/daos/statistik_dao.dart';
import '../database/daos/surat_dao.dart';
import '../database/daos/tag_dao.dart';
import '../database/daos/warga_dao.dart';
import '../models/pbb_models.dart';
import '../models/warga_filter_spec.dart';
import '../services/app_lock_service.dart';
import '../services/github_update_service.dart';
import '../services/preferences_service.dart';
import '../utils/age_calculator.dart';

/// Di-override pada `main.dart` setelah `SharedPreferences.getInstance()`.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider belum diinisialisasi');
});

final preferencesServiceProvider = Provider<PreferencesService>((ref) {
  return PreferencesService(ref.watch(sharedPreferencesProvider));
});

/// Di-override pada `main.dart` setelah `AppDatabase.openEncrypted(...)`.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  throw UnimplementedError('appDatabaseProvider belum diinisialisasi');
});

final wargaDaoProvider = Provider<WargaDao>((ref) {
  return ref.watch(appDatabaseProvider).wargaDao;
});

final kkDaoProvider = Provider<KkDao>((ref) {
  return ref.watch(appDatabaseProvider).kkDao;
});

final mutasiDaoProvider = Provider<MutasiDao>((ref) {
  return ref.watch(appDatabaseProvider).mutasiDao;
});

final tagDaoProvider = Provider<TagDao>((ref) {
  return ref.watch(appDatabaseProvider).tagDao;
});

final statistikDaoProvider = Provider<StatistikDao>((ref) {
  return ref.watch(appDatabaseProvider).statistikDao;
});

final suratDaoProvider = Provider<SuratDao>((ref) {
  return ref.watch(appDatabaseProvider).suratDao;
});

final pbbDaoProvider = Provider<PbbDao>((ref) {
  return ref.watch(appDatabaseProvider).pbbDao;
});

final appLockServiceProvider = Provider<AppLockService>((ref) {
  return AppLockService(ref.watch(sharedPreferencesProvider));
});

final githubUpdateServiceProvider = Provider<GithubUpdateService>((ref) {
  return GithubUpdateService(ref.watch(preferencesServiceProvider));
});

/// State mode tema (Cozy Light / Warm Dark / Sistem).
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    return ref.watch(preferencesServiceProvider).loadThemeMode();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    await ref.read(preferencesServiceProvider).saveThemeMode(mode);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

/// State Profil Wilayah (header Beranda & autofill alamat KK).
class ProfilWilayahNotifier extends Notifier<ProfilWilayah> {
  @override
  ProfilWilayah build() {
    return ref.watch(preferencesServiceProvider).loadProfilWilayah();
  }

  Future<void> updateProfil(ProfilWilayah profil) async {
    state = profil;
    await ref.read(preferencesServiceProvider).saveProfilWilayah(profil);
  }
}

final profilWilayahProvider =
    NotifierProvider<ProfilWilayahNotifier, ProfilWilayah>(
  ProfilWilayahNotifier.new,
);

/// Scope aktif di Hero Card Beranda (`Domisili` vs `KTP`).
class BerandaScopeNotifier extends Notifier<PopulationScope> {
  @override
  PopulationScope build() {
    return ref.watch(preferencesServiceProvider).loadBerandaScope();
  }

  Future<void> setScope(PopulationScope scope) async {
    state = scope;
    await ref.read(preferencesServiceProvider).saveBerandaScope(scope);
  }
}

final berandaScopeProvider =
    NotifierProvider<BerandaScopeNotifier, PopulationScope>(
  BerandaScopeNotifier.new,
);

/// Stream ringkasan agregasi tunggal untuk Beranda.
final berandaSummaryProvider = StreamProvider<BerandaSummaryDto>((ref) {
  final scope = ref.watch(berandaScopeProvider);
  return ref.watch(wargaDaoProvider).watchBerandaSummary(scope);
});

/// Stream daftar master tag berdasarkan scope (`warga`, `kk`, atau `null` untuk semua).
final allTagsProvider =
    StreamProvider.autoDispose.family<List<TagRow>, String?>((ref, scope) {
  return ref.watch(tagDaoProvider).watchAllTags(scope: scope);
});

/// State daftar preset filter kustom tersimpan (selain preset bawaan).
class SavedFilterPresetsNotifier extends Notifier<List<SavedFilterPreset>> {
  @override
  List<SavedFilterPreset> build() {
    return ref.watch(preferencesServiceProvider).loadCustomFilterPresets();
  }

  Future<void> addPreset(String name, WargaFilterSpec spec) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final preset = SavedFilterPreset(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      name: trimmed,
      spec: spec.copyWith(searchQuery: ''),
      isBuiltIn: false,
    );
    final updated = [...state, preset];
    state = updated;
    await ref.read(preferencesServiceProvider).saveCustomFilterPresets(updated);
  }

  Future<void> deletePreset(String id) async {
    final updated = state.where((p) => p.id != id).toList();
    state = updated;
    await ref.read(preferencesServiceProvider).saveCustomFilterPresets(updated);
  }
}

final savedFilterPresetsProvider =
    NotifierProvider<SavedFilterPresetsNotifier, List<SavedFilterPreset>>(
  SavedFilterPresetsNotifier.new,
);

/// State konfigurasi kelompok usia kustom (Balita, Lansia, dll.) yang sinkron
/// antara Statistik, Quick Filter Warga, PDF Rekap, & Backup `.anduk`.
class AgeCategoriesNotifier extends Notifier<List<AgeCategoryDef>> {
  @override
  List<AgeCategoryDef> build() {
    return ref.watch(preferencesServiceProvider).loadAgeCategories();
  }

  Future<void> saveCategories(List<AgeCategoryDef> categories) async {
    if (categories.isEmpty) return;
    state = List.unmodifiable(categories);
    await ref.read(preferencesServiceProvider).saveAgeCategories(categories);
  }

  Future<void> resetToDefault() async {
    state = AgeCalculator.defaultCategories;
    await ref.read(preferencesServiceProvider).resetAgeCategories();
  }
}

final ageCategoriesProvider =
    NotifierProvider<AgeCategoriesNotifier, List<AgeCategoryDef>>(
  AgeCategoriesNotifier.new,
);

/// Waktu ekspor backup `.anduk` terakhir untuk indikator & pengingat 30 hari.
class LastBackupAtNotifier extends Notifier<DateTime?> {
  @override
  DateTime? build() {
    return ref.watch(preferencesServiceProvider).loadLastBackupAt();
  }

  Future<void> markBackedUpNow() async {
    final now = DateTime.now();
    state = now;
    await ref.read(preferencesServiceProvider).saveLastBackupAt(now);
  }
}

final lastBackupAtProvider =
    NotifierProvider<LastBackupAtNotifier, DateTime?>(
  LastBackupAtNotifier.new,
);

// --- Provider Modul Opsional Distribusi SPPT PBB ---

class PbbModuleEnabledNotifier extends Notifier<bool> {
  @override
  bool build() {
    return ref.watch(preferencesServiceProvider).loadPbbModuleEnabled();
  }

  Future<void> setEnabled(bool enabled) async {
    state = enabled;
    await ref.read(preferencesServiceProvider).savePbbModuleEnabled(enabled);
  }
}

final pbbModuleEnabledProvider =
    NotifierProvider<PbbModuleEnabledNotifier, bool>(
  PbbModuleEnabledNotifier.new,
);

class PbbActiveYearNotifier extends Notifier<int> {
  @override
  int build() {
    return ref.watch(preferencesServiceProvider).loadPbbActiveYear();
  }

  Future<void> setYear(int year) async {
    state = year;
    await ref.read(preferencesServiceProvider).savePbbActiveYear(year);
  }
}

final pbbActiveYearProvider = NotifierProvider<PbbActiveYearNotifier, int>(
  PbbActiveYearNotifier.new,
);

final pbbAvailableYearsProvider = StreamProvider<List<int>>((ref) {
  return ref.watch(pbbDaoProvider).watchAvailableYears();
});

final pbbSummaryProvider = StreamProvider<PbbSummaryDto>((ref) {
  final tahun = ref.watch(pbbActiveYearProvider);
  return ref.watch(pbbDaoProvider).watchPbbSummary(tahun);
});

class PbbFilterSpecNotifier extends Notifier<PbbFilterSpec> {
  @override
  PbbFilterSpec build() {
    final tahun = ref.watch(pbbActiveYearProvider);
    return PbbFilterSpec(tahunPajak: tahun);
  }

  void setSearch(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setStatus(PbbStatusDistribusi? status) {
    state = status == null
        ? state.copyWith(clearStatusDistribusi: true)
        : state.copyWith(statusDistribusi: status);
  }

  void applySpec(PbbFilterSpec spec) {
    state = spec;
  }

  void resetFilters() {
    state = PbbFilterSpec(tahunPajak: state.tahunPajak);
  }
}

final pbbFilterSpecProvider =
    NotifierProvider<PbbFilterSpecNotifier, PbbFilterSpec>(
  PbbFilterSpecNotifier.new,
);

class PbbViewModeNotifier extends Notifier<PbbViewMode> {
  @override
  PbbViewMode build() => PbbViewMode.perPenerima;

  void setMode(PbbViewMode mode) => state = mode;
}

final pbbViewModeProvider =
    NotifierProvider<PbbViewModeNotifier, PbbViewMode>(
  PbbViewModeNotifier.new,
);

final pbbGroupedListProvider = StreamProvider<List<PbbPenerimaGroup>>((ref) {
  final spec = ref.watch(pbbFilterSpecProvider);
  return ref.watch(pbbDaoProvider).watchSpptGroupedByPenerima(spec);
});

final pbbFlatListProvider = StreamProvider<List<SpptDetailItem>>((ref) {
  final spec = ref.watch(pbbFilterSpecProvider);
  return ref.watch(pbbDaoProvider).watchFilteredSppt(spec);
});
