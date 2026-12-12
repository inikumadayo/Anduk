/// Hasil ekstraksi informasi dari 16 digit NIK Indonesia.
class ParsedNikInfo {
  const ParsedNikInfo({
    required this.birthDate,
    required this.jenisKelamin,
  });

  final DateTime birthDate;
  final String jenisKelamin; // 'Laki-laki' | 'Perempuan'
}

/// Parser cerdas untuk 16 digit NIK standar Indonesia (Dukcapil).
/// Format digit ke-7 s/d 12 adalah `DDMMYY` (perempuan: `DD + 40`).
class NikParser {
  NikParser._();

  static ParsedNikInfo? tryParse(String rawNik, {DateTime? referenceDate}) {
    final digits = rawNik.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length != 16) return null;

    final rawDay = int.tryParse(digits.substring(6, 8));
    final month = int.tryParse(digits.substring(8, 10));
    final yearTwoDigits = int.tryParse(digits.substring(10, 12));

    if (rawDay == null || month == null || yearTwoDigits == null) return null;
    if (month < 1 || month > 12) return null;

    final bool isFemale = rawDay > 40;
    final int day = isFemale ? rawDay - 40 : rawDay;
    if (day < 1 || day > 31) return null;

    final now = referenceDate ?? DateTime.now();
    final currentTwoDigits = now.year % 100;
    final fullYear = yearTwoDigits <= currentTwoDigits
        ? 2000 + yearTwoDigits
        : 1900 + yearTwoDigits;

    // Pastikan tanggal valid (termasuk cek tahun kabisat 29 Februari & bulan 30 hari)
    final candidate = DateTime(fullYear, month, day);
    if (candidate.year != fullYear ||
        candidate.month != month ||
        candidate.day != day) {
      return null;
    }

    // Jika hasil ternyata masih di masa depan, mundur 100 tahun
    final resolvedDate =
        candidate.isAfter(now) ? DateTime(fullYear - 100, month, day) : candidate;

    if (resolvedDate.month != month || resolvedDate.day != day) {
      return null;
    }

    return ParsedNikInfo(
      birthDate: resolvedDate,
      jenisKelamin: isFemale ? 'Perempuan' : 'Laki-laki',
    );
  }
}
