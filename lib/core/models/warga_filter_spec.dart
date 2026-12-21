import 'package:flutter/foundation.dart';

import '../constants/dukcapil_constants.dart';
import '../database/app_database.dart';
import '../database/daos/warga_dao.dart';
import '../services/preferences_service.dart';
import '../utils/age_calculator.dart';

/// Mode pencocokan saat pengguna memilih lebih dari 1 Tag.
enum TagMatchMode {
  any, // ATAU (memiliki salah satu tag)
  all, // DAN (memiliki semua tag)
}

/// Urutan tampilan daftar warga.
enum WargaSortOption {
  namaAsc,
  namaDesc,
  umurTermuda,
  umurTertua,
  rtRwAsc,
  terbaru,
}

/// Representasi satu chip filter aktif yang dapat dihapus dengan 1 ketukan.
@immutable
class ActiveFilterChipInfo {
  const ActiveFilterChipInfo({
    required this.key,
    required this.label,
  });

  final String key;
  final String label;
}

/// Spesifikasi filter SQL multi-kriteria & sorting (immutable + JSON-serializable).
/// Menjadi sumber kebenaran tunggal untuk Tab Warga, Draft Filter Sheet,
/// Preset Tersimpan, serta 1-Tap Drill-Down dari Statistik.
@immutable
class WargaFilterSpec {
  const WargaFilterSpec({
    this.klasifikasi = WargaPresetFilter.domisili,
    this.searchQuery = '',
    this.jenisHunian = const {},
    this.rtList = const {},
    this.rwList = const {},
    this.jenisKelamin = const {},
    this.ageCategoryKey,
    this.wajibKtpOnly = false,
    this.minAgeYears,
    this.maxAgeYears,
    this.hubunganKeluarga = const {},
    this.statusPerkawinan = const {},
    this.pendidikan = const {},
    this.pekerjaan = const {},
    this.agama = const {},
    this.golonganDarah = const {},
    this.kewarganegaraan = const {},
    this.tagIds = const {},
    this.tagMatchMode = TagMatchMode.any,
    this.sortBy = WargaSortOption.namaAsc,
  });

  final WargaPresetFilter klasifikasi;
  final String searchQuery;
  final Set<String> jenisHunian;
  final Set<String> rtList;
  final Set<String> rwList;
  final Set<String> jenisKelamin;
  final String? ageCategoryKey;
  final bool wajibKtpOnly;
  final int? minAgeYears;
  final int? maxAgeYears;
  final Set<String> hubunganKeluarga;
  final Set<String> statusPerkawinan;
  final Set<String> pendidikan;
  final Set<String> pekerjaan;
  final Set<String> agama;
  final Set<String> golonganDarah;
  final Set<String> kewarganegaraan;
  final Set<int> tagIds;
  final TagMatchMode tagMatchMode;
  final WargaSortOption sortBy;

  static const WargaFilterSpec initial = WargaFilterSpec();

  /// Menghitung jumlah kriteria filter lanjutan yang sedang aktif (di luar preset tab & pencarian).
  int get activeAdvancedCount {
    var count = 0;
    if (jenisHunian.isNotEmpty) count += jenisHunian.length;
    if (rtList.isNotEmpty) count += rtList.length;
    if (rwList.isNotEmpty) count += rwList.length;
    if (jenisKelamin.isNotEmpty) count += jenisKelamin.length;
    if (ageCategoryKey != null) count += 1;
    if (wajibKtpOnly) count += 1;
    if (minAgeYears != null || maxAgeYears != null) count += 1;
    if (hubunganKeluarga.isNotEmpty) count += hubunganKeluarga.length;
    if (statusPerkawinan.isNotEmpty) count += statusPerkawinan.length;
    if (pendidikan.isNotEmpty) count += pendidikan.length;
    if (pekerjaan.isNotEmpty) count += pekerjaan.length;
    if (agama.isNotEmpty) count += agama.length;
    if (golonganDarah.isNotEmpty) count += golonganDarah.length;
    if (kewarganegaraan.isNotEmpty) count += kewarganegaraan.length;
    if (tagIds.isNotEmpty) count += tagIds.length;
    return count;
  }

  bool get hasAdvancedFilters =>
      activeAdvancedCount > 0 || sortBy != WargaSortOption.namaAsc;

  /// Mengembalikan daftar chip filter aktif untuk ditampilkan di bawah search bar.
  List<ActiveFilterChipInfo> buildActiveChips(
    List<TagRow> allTags, {
    List<AgeCategoryDef>? ageCategories,
  }) {
    final chips = <ActiveFilterChipInfo>[];

    if (sortBy != WargaSortOption.namaAsc) {
      chips.add(
        ActiveFilterChipInfo(
          key: 'sort',
          label: 'Urut: ${sortLabel(sortBy)}',
        ),
      );
    }

    for (final h in jenisHunian) {
      chips.add(
        ActiveFilterChipInfo(
          key: 'hunian:$h',
          label: 'Hunian: ${JenisHunian.labelOf(h)}',
        ),
      );
    }

    for (final rw in rwList) {
      chips.add(ActiveFilterChipInfo(key: 'rw:$rw', label: 'RW $rw'));
    }

    for (final rt in rtList) {
      chips.add(ActiveFilterChipInfo(key: 'rt:$rt', label: 'RT $rt'));
    }

    for (final g in jenisKelamin) {
      chips.add(ActiveFilterChipInfo(key: 'jk:$g', label: g));
    }

    if (ageCategoryKey != null) {
      final sourceCats = (ageCategories != null && ageCategories.isNotEmpty)
          ? ageCategories
          : AgeCalculator.defaultCategories;
      final cat = sourceCats
              .where((c) => c.key == ageCategoryKey)
              .firstOrNull ??
          AgeCalculator.defaultCategories
              .where((c) => c.key == ageCategoryKey)
              .firstOrNull;
      chips.add(
        ActiveFilterChipInfo(
          key: 'ageCat',
          label: 'Usia: ${cat?.label ?? ageCategoryKey}',
        ),
      );
    }

    if (wajibKtpOnly) {
      chips.add(
        const ActiveFilterChipInfo(key: 'wajibKtp', label: 'Wajib KTP (≥17)'),
      );
    }

    if (minAgeYears != null || maxAgeYears != null) {
      final minStr = minAgeYears?.toString() ?? '0';
      final maxStr = maxAgeYears?.toString() ?? '∞';
      chips.add(
        ActiveFilterChipInfo(
          key: 'ageRange',
          label: 'Umur: $minStr–$maxStr thn',
        ),
      );
    }

    for (final v in hubunganKeluarga) {
      chips.add(ActiveFilterChipInfo(key: 'hub:$v', label: v));
    }
    for (final v in statusPerkawinan) {
      chips.add(ActiveFilterChipInfo(key: 'kawin:$v', label: v));
    }
    for (final v in pendidikan) {
      chips.add(ActiveFilterChipInfo(key: 'pend:$v', label: v));
    }
    for (final v in pekerjaan) {
      chips.add(ActiveFilterChipInfo(key: 'kerja:$v', label: v));
    }
    for (final v in agama) {
      chips.add(ActiveFilterChipInfo(key: 'agama:$v', label: v));
    }
    for (final v in golonganDarah) {
      chips.add(ActiveFilterChipInfo(key: 'goldar:$v', label: 'Gol. $v'));
    }
    for (final v in kewarganegaraan) {
      chips.add(ActiveFilterChipInfo(key: 'wn:$v', label: v));
    }

    final tagMap = {for (final t in allTags) t.id: t.nama};
    for (final id in tagIds) {
      final name = tagMap[id] ?? 'Tag #$id';
      final suffix =
          tagIds.length > 1 && tagMatchMode == TagMatchMode.all ? ' (DAN)' : '';
      chips.add(ActiveFilterChipInfo(key: 'tag:$id', label: '#$name$suffix'));
    }

    return chips;
  }

  /// Menghapus satu chip berdasarkan `key` dari `buildActiveChips`.
  WargaFilterSpec removeChip(String chipKey) {
    if (chipKey == 'sort') return copyWith(sortBy: WargaSortOption.namaAsc);
    if (chipKey == 'ageCat') return copyWith(clearAgeCategory: true);
    if (chipKey == 'wajibKtp') return copyWith(wajibKtpOnly: false);
    if (chipKey == 'ageRange') return copyWith(clearAgeRange: true);

    final idx = chipKey.indexOf(':');
    if (idx < 0) return this;
    final prefix = chipKey.substring(0, idx);
    final val = chipKey.substring(idx + 1);

    return switch (prefix) {
      'hunian' => copyWith(jenisHunian: {...jenisHunian}..remove(val)),
      'rw' => copyWith(rwList: {...rwList}..remove(val)),
      'rt' => copyWith(rtList: {...rtList}..remove(val)),
      'jk' => copyWith(jenisKelamin: {...jenisKelamin}..remove(val)),
      'hub' => copyWith(hubunganKeluarga: {...hubunganKeluarga}..remove(val)),
      'kawin' => copyWith(statusPerkawinan: {...statusPerkawinan}..remove(val)),
      'pend' => copyWith(pendidikan: {...pendidikan}..remove(val)),
      'kerja' => copyWith(pekerjaan: {...pekerjaan}..remove(val)),
      'agama' => copyWith(agama: {...agama}..remove(val)),
      'goldar' => copyWith(golonganDarah: {...golonganDarah}..remove(val)),
      'wn' => copyWith(kewarganegaraan: {...kewarganegaraan}..remove(val)),
      'tag' => copyWith(
          tagIds: {...tagIds}..remove(int.tryParse(val)),
        ),
      _ => this,
    };
  }

  /// Mereset seluruh filter lanjutan sambil mempertahankan klasifikasi tab & pencarian.
  WargaFilterSpec resetAdvanced({bool keepSearch = true}) {
    return WargaFilterSpec(
      klasifikasi: klasifikasi,
      searchQuery: keepSearch ? searchQuery : '',
    );
  }

  WargaFilterSpec copyWith({
    WargaPresetFilter? klasifikasi,
    String? searchQuery,
    Set<String>? jenisHunian,
    Set<String>? rtList,
    Set<String>? rwList,
    Set<String>? jenisKelamin,
    String? ageCategoryKey,
    bool clearAgeCategory = false,
    bool? wajibKtpOnly,
    int? minAgeYears,
    int? maxAgeYears,
    bool clearAgeRange = false,
    Set<String>? hubunganKeluarga,
    Set<String>? statusPerkawinan,
    Set<String>? pendidikan,
    Set<String>? pekerjaan,
    Set<String>? agama,
    Set<String>? golonganDarah,
    Set<String>? kewarganegaraan,
    Set<int>? tagIds,
    TagMatchMode? tagMatchMode,
    WargaSortOption? sortBy,
  }) {
    return WargaFilterSpec(
      klasifikasi: klasifikasi ?? this.klasifikasi,
      searchQuery: searchQuery ?? this.searchQuery,
      jenisHunian: jenisHunian ?? this.jenisHunian,
      rtList: rtList ?? this.rtList,
      rwList: rwList ?? this.rwList,
      jenisKelamin: jenisKelamin ?? this.jenisKelamin,
      ageCategoryKey:
          clearAgeCategory ? null : (ageCategoryKey ?? this.ageCategoryKey),
      wajibKtpOnly: wajibKtpOnly ?? this.wajibKtpOnly,
      minAgeYears: clearAgeRange ? null : (minAgeYears ?? this.minAgeYears),
      maxAgeYears: clearAgeRange ? null : (maxAgeYears ?? this.maxAgeYears),
      hubunganKeluarga: hubunganKeluarga ?? this.hubunganKeluarga,
      statusPerkawinan: statusPerkawinan ?? this.statusPerkawinan,
      pendidikan: pendidikan ?? this.pendidikan,
      pekerjaan: pekerjaan ?? this.pekerjaan,
      agama: agama ?? this.agama,
      golonganDarah: golonganDarah ?? this.golonganDarah,
      kewarganegaraan: kewarganegaraan ?? this.kewarganegaraan,
      tagIds: tagIds ?? this.tagIds,
      tagMatchMode: tagMatchMode ?? this.tagMatchMode,
      sortBy: sortBy ?? this.sortBy,
    );
  }

  Map<String, dynamic> toJson() => {
        'klasifikasi': klasifikasi.name,
        'searchQuery': searchQuery,
        'jenisHunian': jenisHunian.toList(),
        'rtList': rtList.toList(),
        'rwList': rwList.toList(),
        'jenisKelamin': jenisKelamin.toList(),
        'ageCategoryKey': ageCategoryKey,
        'wajibKtpOnly': wajibKtpOnly,
        'minAgeYears': minAgeYears,
        'maxAgeYears': maxAgeYears,
        'hubunganKeluarga': hubunganKeluarga.toList(),
        'statusPerkawinan': statusPerkawinan.toList(),
        'pendidikan': pendidikan.toList(),
        'pekerjaan': pekerjaan.toList(),
        'agama': agama.toList(),
        'golonganDarah': golonganDarah.toList(),
        'kewarganegaraan': kewarganegaraan.toList(),
        'tagIds': tagIds.toList(),
        'tagMatchMode': tagMatchMode.name,
        'sortBy': sortBy.name,
      };

  factory WargaFilterSpec.fromJson(Map<String, dynamic> json) {
    Set<String> strSet(String k) =>
        ((json[k] as List?) ?? const []).map((e) => e.toString()).toSet();

    Set<int> intSet(String k) => ((json[k] as List?) ?? const [])
        .map((e) => (e as num).toInt())
        .toSet();

    return WargaFilterSpec(
      klasifikasi: WargaPresetFilter.values.firstWhere(
        (e) => e.name == json['klasifikasi'],
        orElse: () => WargaPresetFilter.domisili,
      ),
      searchQuery: (json['searchQuery'] as String?) ?? '',
      jenisHunian: strSet('jenisHunian'),
      rtList: strSet('rtList'),
      rwList: strSet('rwList'),
      jenisKelamin: strSet('jenisKelamin'),
      ageCategoryKey: json['ageCategoryKey'] as String?,
      wajibKtpOnly: (json['wajibKtpOnly'] as bool?) ?? false,
      minAgeYears: (json['minAgeYears'] as num?)?.toInt(),
      maxAgeYears: (json['maxAgeYears'] as num?)?.toInt(),
      hubunganKeluarga: strSet('hubunganKeluarga'),
      statusPerkawinan: strSet('statusPerkawinan'),
      pendidikan: strSet('pendidikan'),
      pekerjaan: strSet('pekerjaan'),
      agama: strSet('agama'),
      golonganDarah: strSet('golonganDarah'),
      kewarganegaraan: strSet('kewarganegaraan'),
      tagIds: intSet('tagIds'),
      tagMatchMode: json['tagMatchMode'] == TagMatchMode.all.name
          ? TagMatchMode.all
          : TagMatchMode.any,
      sortBy: WargaSortOption.values.firstWhere(
        (e) => e.name == json['sortBy'],
        orElse: () => WargaSortOption.namaAsc,
      ),
    );
  }

  /// Konversi `PopulationScope` dari Statistik / Beranda menjadi `WargaPresetFilter`.
  static WargaPresetFilter presetFromScope(PopulationScope scope) {
    return scope == PopulationScope.ktp
        ? WargaPresetFilter.ktpSetempat
        : WargaPresetFilter.domisili;
  }

  static String sortLabel(WargaSortOption sort) {
    return switch (sort) {
      WargaSortOption.namaAsc => 'Nama A–Z',
      WargaSortOption.namaDesc => 'Nama Z–A',
      WargaSortOption.umurTermuda => 'Termuda',
      WargaSortOption.umurTertua => 'Tertua',
      WargaSortOption.rtRwAsc => 'Wilayah RT/RW',
      WargaSortOption.terbaru => 'Terbaru',
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WargaFilterSpec &&
        other.klasifikasi == klasifikasi &&
        other.searchQuery == searchQuery &&
        setEquals(other.jenisHunian, jenisHunian) &&
        setEquals(other.rtList, rtList) &&
        setEquals(other.rwList, rwList) &&
        setEquals(other.jenisKelamin, jenisKelamin) &&
        other.ageCategoryKey == ageCategoryKey &&
        other.wajibKtpOnly == wajibKtpOnly &&
        other.minAgeYears == minAgeYears &&
        other.maxAgeYears == maxAgeYears &&
        setEquals(other.hubunganKeluarga, hubunganKeluarga) &&
        setEquals(other.statusPerkawinan, statusPerkawinan) &&
        setEquals(other.pendidikan, pendidikan) &&
        setEquals(other.pekerjaan, pekerjaan) &&
        setEquals(other.agama, agama) &&
        setEquals(other.golonganDarah, golonganDarah) &&
        setEquals(other.kewarganegaraan, kewarganegaraan) &&
        setEquals(other.tagIds, tagIds) &&
        other.tagMatchMode == tagMatchMode &&
        other.sortBy == sortBy;
  }

  @override
  int get hashCode => Object.hash(
        klasifikasi,
        searchQuery,
        Object.hashAllUnordered(jenisHunian),
        Object.hashAllUnordered(rtList),
        Object.hashAllUnordered(rwList),
        Object.hashAllUnordered(jenisKelamin),
        ageCategoryKey,
        wajibKtpOnly,
        minAgeYears,
        maxAgeYears,
        Object.hashAllUnordered(hubunganKeluarga),
        Object.hashAllUnordered(statusPerkawinan),
        Object.hashAllUnordered(pendidikan),
        Object.hashAllUnordered(pekerjaan),
        Object.hashAllUnordered(agama),
        Object.hashAllUnordered(golonganDarah),
        Object.hashAllUnordered(kewarganegaraan),
        Object.hashAllUnordered(tagIds),
        tagMatchMode,
        sortBy,
      );
}

/// Preset filter pintar (bawaan maupun buatan pengguna).
@immutable
class SavedFilterPreset {
  const SavedFilterPreset({
    required this.id,
    required this.name,
    required this.spec,
    this.isBuiltIn = false,
  });

  final String id;
  final String name;
  final WargaFilterSpec spec;
  final bool isBuiltIn;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'spec': spec.toJson(),
      };

  factory SavedFilterPreset.fromJson(Map<String, dynamic> json) {
    return SavedFilterPreset(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? 'Preset',
      spec: WargaFilterSpec.fromJson(
        (json['spec'] as Map<String, dynamic>?) ?? const {},
      ),
      isBuiltIn: false,
    );
  }

  /// Preset pintar bawaan sesuai kebutuhan harian pengurus RT/RW (PRD FR-15).
  static const List<SavedFilterPreset> builtInPresets = [
    SavedFilterPreset(
      id: 'builtin_dpt',
      name: 'DPT / Wajib KTP',
      isBuiltIn: true,
      spec: WargaFilterSpec(
        klasifikasi: WargaPresetFilter.ktpSetempat,
        wajibKtpOnly: true,
      ),
    ),
    SavedFilterPreset(
      id: 'builtin_balita',
      name: 'Balita Posyandu',
      isBuiltIn: true,
      spec: WargaFilterSpec(
        klasifikasi: WargaPresetFilter.domisili,
        ageCategoryKey: 'balita',
      ),
    ),
    SavedFilterPreset(
      id: 'builtin_lansia',
      name: 'Lansia',
      isBuiltIn: true,
      spec: WargaFilterSpec(
        klasifikasi: WargaPresetFilter.domisili,
        ageCategoryKey: 'lansia',
      ),
    ),
    SavedFilterPreset(
      id: 'builtin_kos_kontrak',
      name: 'Kos & Kontrak',
      isBuiltIn: true,
      spec: WargaFilterSpec(
        klasifikasi: WargaPresetFilter.domisili,
        jenisHunian: {JenisHunian.kos, JenisHunian.kontrak},
      ),
    ),
    SavedFilterPreset(
      id: 'builtin_kk_perempuan',
      name: 'KK Perempuan',
      isBuiltIn: true,
      spec: WargaFilterSpec(
        klasifikasi: WargaPresetFilter.domisili,
        jenisKelamin: {'Perempuan'},
        hubunganKeluarga: {'Kepala Keluarga'},
      ),
    ),
  ];
}
