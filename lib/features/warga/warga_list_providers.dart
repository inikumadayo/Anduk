import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/daos/warga_dao.dart';
import '../../core/models/warga_filter_spec.dart';
import '../../core/providers/app_providers.dart';

/// State tunggal untuk seluruh filter, pencarian, dan sorting di Tab Warga.
class WargaFilterNotifier extends Notifier<WargaFilterSpec> {
  @override
  WargaFilterSpec build() => WargaFilterSpec.initial;

  void applySpec(WargaFilterSpec spec) => state = spec;

  void setKlasifikasi(WargaPresetFilter preset) {
    state = state.copyWith(klasifikasi: preset);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void clearSearch() {
    state = state.copyWith(searchQuery: '');
  }

  void removeChip(String chipKey) {
    state = state.removeChip(chipKey);
  }

  void resetAdvanced({bool keepSearch = true}) {
    state = state.resetAdvanced(keepSearch: keepSearch);
  }
}

final wargaFilterSpecProvider =
    NotifierProvider<WargaFilterNotifier, WargaFilterSpec>(
  WargaFilterNotifier.new,
);

/// Batas baris yang dimuat pada daftar warga (reset otomatis ke 300 saat filter/search/sort berubah).
class WargaListLimitNotifier extends Notifier<int> {
  static const int pageSize = 300;

  @override
  int build() {
    ref.watch(wargaFilterSpecProvider);
    return pageSize;
  }

  void loadMore({int step = pageSize}) {
    state = state + step;
  }
}

final wargaListLimitProvider = NotifierProvider<WargaListLimitNotifier, int>(
  WargaListLimitNotifier.new,
);

/// Stream daftar warga ringan berdasarkan `WargaFilterSpec` aktif.
final wargaListProvider = StreamProvider<List<WargaListItemDto>>((ref) {
  final spec = ref.watch(wargaFilterSpecProvider);
  final ageCategories = ref.watch(ageCategoriesProvider);
  final limit = ref.watch(wargaListLimitProvider);
  return ref
      .watch(wargaDaoProvider)
      .watchFilteredWarga(spec, limit: limit, ageCategories: ageCategories);
});

/// Stream jumlah total hasil warga sesuai filter aktif.
final wargaCountProvider = StreamProvider<int>((ref) {
  final spec = ref.watch(wargaFilterSpecProvider);
  final ageCategories = ref.watch(ageCategoriesProvider);
  return ref
      .watch(wargaDaoProvider)
      .watchFilteredWargaCount(spec, ageCategories: ageCategories);
});

/// Stream hitung live untuk tombol `Tampilkan (N Warga)` di Draft Filter Sheet.
final draftFilterCountProvider =
    StreamProvider.autoDispose.family<int, WargaFilterSpec>((ref, draft) {
  final ageCategories = ref.watch(ageCategoriesProvider);
  return ref
      .watch(wargaDaoProvider)
      .watchFilteredWargaCount(draft, ageCategories: ageCategories);
});

/// Stream daftar opsi RT, RW, dan Pekerjaan dinamis dari database.
final availableFilterOptionsProvider =
    StreamProvider<FilterOptionsDto>((ref) {
  return ref.watch(wargaDaoProvider).watchAvailableFilterOptions();
});

/// Stream detail lengkap seorang warga berdasarkan ID.
final wargaDetailProvider =
    StreamProvider.autoDispose.family<WargaDetailDto?, int>((ref, wargaId) {
  return ref.watch(wargaDaoProvider).watchWargaDetail(wargaId);
});

/// State tab aktif pada halaman Keluarga & Mutasi (`0 = Kartu Keluarga`, `1 = Buku Mutasi`).
class KeluargaTabModeNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void setMode(int mode) => state = mode;
}

final keluargaTabModeProvider =
    NotifierProvider<KeluargaTabModeNotifier, int>(
  KeluargaTabModeNotifier.new,
);

/// Filter opsional di halaman Kartu Keluarga (mis. audit KK tanpa Kepala Keluarga).
class KkAuditFilterNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setOnlyWithoutHead(bool value) => state = value;
}

final kkOnlyWithoutHeadProvider =
    NotifierProvider<KkAuditFilterNotifier, bool>(
  KkAuditFilterNotifier.new,
);

/// Label ringkas untuk setiap preset klasifikasi (dijamin muat 1 baris).
String presetDisplayLabel(WargaPresetFilter preset) {
  return switch (preset) {
    WargaPresetFilter.domisili => 'Domisili',
    WargaPresetFilter.ktpSetempat => 'KTP Setempat',
    WargaPresetFilter.pendatang => 'Kos & Kontrak',
    WargaPresetFilter.rantau => 'Merantau',
    WargaPresetFilter.pindah => 'Pindah',
    WargaPresetFilter.meninggal => 'Meninggal',
    WargaPresetFilter.semua => 'Semua',
  };
}
