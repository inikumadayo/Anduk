import 'data_normalizer.dart';

/// Representasi umur presisi dalam Tahun, Bulan, dan Hari.
class DetailedAge {
  const DetailedAge({
    required this.years,
    required this.months,
    required this.days,
  });

  final int years;
  final int months;
  final int days;

  String toShortString() {
    if (years > 0) return '$years tahun';
    if (months > 0) return '$months bulan';
    return '$days hari';
  }

  String toLongString() => '$years tahun $months bulan $days hari';
}

/// Rentang batas tanggal lahir SQL (`earliest <= tanggal_lahir <= latest`).
/// Menjamin 100% paritas antara hitungan Dashboard Statistik dan Filter SQL.
class BirthDateBounds {
  const BirthDateBounds({
    required this.earliestIso,
    required this.latestIso,
  });

  final String earliestIso;
  final String latestIso;
}

/// Definisi satu kategori usia standar.
class AgeCategoryDef {
  const AgeCategoryDef({
    required this.key,
    required this.label,
    required this.minYears,
    required this.maxYears,
  });

  final String key;
  final String label;
  final int minYears;

  /// Null berarti tidak ada batas atas (misal Lansia Risti >= 70 tahun).
  final int? maxYears;

  String get rangeLabel =>
      maxYears == null ? '$minYears+ thn' : '$minYears–$maxYears thn';

  AgeCategoryDef copyWith({
    String? key,
    String? label,
    int? minYears,
    int? maxYears,
    bool clearMaxYears = false,
  }) {
    return AgeCategoryDef(
      key: key ?? this.key,
      label: label ?? this.label,
      minYears: minYears ?? this.minYears,
      maxYears: clearMaxYears ? null : (maxYears ?? this.maxYears),
    );
  }

  Map<String, dynamic> toJson() => {
        'key': key,
        'label': label,
        'minYears': minYears,
        'maxYears': maxYears,
      };

  factory AgeCategoryDef.fromJson(Map<String, dynamic> json) {
    return AgeCategoryDef(
      key: (json['key'] as String?)?.trim() ?? '',
      label: (json['label'] as String?)?.trim() ?? '',
      minYears: (json['minYears'] as num?)?.toInt() ?? 0,
      maxYears: (json['maxYears'] as num?)?.toInt(),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is AgeCategoryDef &&
        other.key == key &&
        other.label == label &&
        other.minYears == minYears &&
        other.maxYears == maxYears;
  }

  @override
  int get hashCode => Object.hash(key, label, minYears, maxYears);
}

/// Kalkulator usia akurat (memperhitungkan tahun kabisat) & konverter batas tanggal SQL.
class AgeCalculator {
  AgeCalculator._();

  static const List<AgeCategoryDef> defaultCategories = [
    AgeCategoryDef(key: 'balita', label: 'Balita', minYears: 0, maxYears: 5),
    AgeCategoryDef(key: 'anak', label: 'Anak-anak', minYears: 6, maxYears: 12),
    AgeCategoryDef(key: 'remaja', label: 'Remaja', minYears: 13, maxYears: 17),
    AgeCategoryDef(key: 'dewasa', label: 'Dewasa', minYears: 18, maxYears: 45),
    AgeCategoryDef(key: 'pralansia', label: 'Pralansia', minYears: 46, maxYears: 59),
    AgeCategoryDef(key: 'lansia', label: 'Lansia', minYears: 60, maxYears: 69),
    AgeCategoryDef(key: 'lansiaRisti', label: 'Lansia Risti', minYears: 70, maxYears: null),
  ];

  /// Menghitung umur detail dari tanggal lahir sampai `referenceDate` (default: hari ini).
  /// Untuk warga meninggal, kirimkan tanggal wafat sebagai `referenceDate`.
  static DetailedAge calculate(
    DateTime birthDate, {
    DateTime? referenceDate,
  }) {
    final ref = referenceDate ?? DateTime.now();
    final b = DateTime(birthDate.year, birthDate.month, birthDate.day);
    final r = DateTime(ref.year, ref.month, ref.day);

    if (r.isBefore(b)) {
      return const DetailedAge(years: 0, months: 0, days: 0);
    }

    int years = r.year - b.year;
    int months = r.month - b.month;
    int days = r.day - b.day;

    if (days < 0) {
      months -= 1;
      // Jumlah hari pada bulan sebelum bulan referensi
      final prevMonthLastDay = DateTime(r.year, r.month, 0).day;
      days += prevMonthLastDay;
    }

    if (months < 0) {
      years -= 1;
      months += 12;
    }

    return DetailedAge(years: years, months: months, days: days);
  }

  static DetailedAge? calculateFromIso(
    String? birthIso, {
    String? referenceIso,
  }) {
    if (birthIso == null || birthIso.isEmpty) return null;
    final birth = DateTime.tryParse(birthIso);
    if (birth == null) return null;
    final ref = referenceIso != null ? DateTime.tryParse(referenceIso) : null;
    return calculate(birth, referenceDate: ref);
  }

  /// Mengubah rentang usia utuh `[minYears, maxYears]` (inklusif sampai tepat sebelum
  /// ulang tahun ke `maxYears + 1`) menjadi batas tanggal lahir SQL kontinu tanpa celah!
  ///
  /// Contoh: kategori Balita (0..5 tahun) pada tanggal 2026-12-12:
  /// - Lahir paling muda (`latest`): `2026-12-12` (umur 0 tahun 0 hari)
  /// - Lahir paling tua (`earliest`): `2020-12-13` (tepat 1 hari setelah 6 tahun lalu -> umur 5 thn 11 bln 30 hr)
  /// Sehingga orang yang lahir `2020-12-12` (tepat 6 tahun) otomatis masuk Anak-anak (6..12) tanpa celah!
  static BirthDateBounds boundsForYearRange({
    required int minYears,
    int? maxYears,
    DateTime? referenceDate,
  }) {
    final ref = referenceDate ?? DateTime.now();
    final today = DateTime(ref.year, ref.month, ref.day);

    final latest = _subtractYearsSafe(today, minYears);
    final DateTime earliest;
    if (maxYears == null) {
      earliest = DateTime(1850, 1, 1);
    } else {
      final upperExclusive = _subtractYearsSafe(today, maxYears + 1);
      earliest = upperExclusive.add(const Duration(days: 1));
    }

    return BirthDateBounds(
      earliestIso: DataNormalizer.toIsoDate(earliest),
      latestIso: DataNormalizer.toIsoDate(latest),
    );
  }

  /// Mengurangi tahun secara aman terhadap tanggal kabisat (29 Feb -> 28 Feb pada tahun non-kabisat).
  static DateTime _subtractYearsSafe(DateTime date, int years) {
    final targetYear = date.year - years;
    final maxDay = DateTime(targetYear, date.month + 1, 0).day;
    final clampedDay = date.day > maxDay ? maxDay : date.day;
    return DateTime(targetYear, date.month, clampedDay);
  }
}
