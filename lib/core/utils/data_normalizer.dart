import '../constants/dukcapil_constants.dart';

/// Utilitas normalisasi & pemformatan teks kependudukan.
class DataNormalizer {
  DataNormalizer._();

  /// Menormalisasi RT/RW numerik menjadi 3 digit ('1' -> '001', '05' -> '005').
  /// Jika kosong mengembalikan string kosong.
  static String normalizeRtRw(String? raw) {
    if (raw == null) return '';
    final cleaned = raw.trim().replaceAll(RegExp(r'[^0-9]'), '');
    if (cleaned.isEmpty) return '';
    final number = int.tryParse(cleaned);
    if (number == null) return cleaned;
    return number.toString().padLeft(3, '0');
  }

  /// Membersihkan input NIK atau No. KK menjadi digit murni maksimal 16 karakter.
  static String cleanDigits16(String? raw) {
    if (raw == null) return '';
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    return digits.length > 16 ? digits.substring(0, 16) : digits;
  }

  /// Memformat 16 digit NIK/KK dengan ritme resmi Dukcapil 6-6-4 (Wilayah · Tgl · Urut):
  /// `3201151708950001` -> `320115 · 170895 · 0001`
  static String formatIdSpaced(String? raw) {
    final digits = cleanDigits16(raw);
    if (digits.length != 16) return raw?.trim() ?? '-';
    return '${digits.substring(0, 6)} · ${digits.substring(6, 12)} · ${digits.substring(12)}';
  }

  /// Menyamarkan digit tengah NIK / No. KK (digit ke-7 s/d 12) untuk publikasi aman:
  /// `3201150582000101` -> `320115******0101`
  static String maskIdentity16(String? raw) {
    final digits = cleanDigits16(raw);
    if (digits.length != 16) return raw?.trim() ?? '-';
    return '${digits.substring(0, 6)}******${digits.substring(12)}';
  }

  /// Mengubah teks menjadi Title Case rapi (mempertahankan singkatan umum seperti RT/RW/SD/SLTA/WNI).
  static String toTitleCase(String? raw) {
    if (raw == null) return '';
    final trimmed = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (trimmed.isEmpty) return '';

    const upperKeep = {
      'RT',
      'RW',
      'SD',
      'SLTP',
      'SLTA',
      'SMA',
      'SMK',
      'PNS',
      'TNI',
      'POLRI',
      'BUMN',
      'WNI',
      'WNA',
      'KK',
      'NIK',
      'KTP',
      'PKH',
      'BLT',
      'TPU',
      'RS',
      'RSUD',
      'DKI',
      'DIY',
    };

    return trimmed.split(' ').map((word) {
      if (word.isEmpty) return '';
      final upper = word.toUpperCase();
      if (upperKeep.contains(upper)) return upper;
      if (word.length == 1) return upper;
      return '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}';
    }).join(' ');
  }

  /// Mengambil inisial maksimal 2 huruf dari nama warga untuk avatar bulat.
  static String initials(String? nama) {
    final trimmed = (nama ?? '').trim();
    if (trimmed.isEmpty) return '?';
    final parts = trimmed
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  /// Membersihkan nomor telepon/HP menjadi format ringkas untuk penyimpanan lokal.
  static String normalizePhone(String? raw) {
    if (raw == null) return '';
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return '';
    return digits;
  }

  /// Menormalisasi nomor HP Indonesia menjadi format WhatsApp `628...`.
  static String? normalizeWhatsAppNumber(String? raw) {
    if (raw == null) return null;
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length < 8) return null;
    if (digits.startsWith('0')) {
      return '62${digits.substring(1)}';
    }
    if (digits.startsWith('62')) {
      return digits;
    }
    if (digits.startsWith('8')) {
      return '62$digits';
    }
    return digits;
  }

  /// Format tanggal ISO `YYYY-MM-DD` menjadi `5 Januari 2026`.
  static String formatDateId(String? isoDate) {
    if (isoDate == null || isoDate.trim().isEmpty) return '-';
    final dt = DateTime.tryParse(isoDate.trim());
    if (dt == null) return isoDate;
    return '${dt.day} ${DukcapilConstants.bulanIndonesia[dt.month - 1]} ${dt.year}';
  }

  /// Format `DateTime` menjadi ISO-8601 `YYYY-MM-DD`.
  static String toIsoDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Normalisasi variasi ketikan jenis kelamin ke standar Dukcapil.
  static String normalizeGender(String? raw) {
    final s = (raw ?? '').trim().toLowerCase();
    if (s == 'l' || s == 'lk' || s == 'laki' || s == 'laki-laki' || s == 'pria' || s == 'male') {
      return 'Laki-laki';
    }
    if (s == 'p' || s == 'pr' || s == 'perempuan' || s == 'wanita' || s == 'female') {
      return 'Perempuan';
    }
    return '';
  }

  /// Normalisasi variasi ketikan pendidikan ke standar Dukcapil (berguna untuk Import Excel).
  static String normalizePendidikan(String? raw) {
    final s = (raw ?? '').trim().toLowerCase();
    if (s.isEmpty) return '';
    if (s.contains('belum sekolah') || s.contains('tidak sekolah')) return 'Tidak/Belum Sekolah';
    if (s.contains('belum tamat sd')) return 'Belum Tamat SD/Sederajat';
    if (s == 'sd' || s.contains('tamat sd')) return 'Tamat SD/Sederajat';
    if (s == 'smp' || s == 'sltp' || s.contains('sltp') || s.contains('smp')) return 'SLTP/Sederajat';
    if (s == 'sma' || s == 'smk' || s == 'ma' || s == 'slta' || s.contains('slta') || s.contains('sma')) {
      return 'SLTA/Sederajat';
    }
    if (s == 'd1' || s == 'd2' || s.contains('diploma i/ii')) return 'Diploma I/II';
    if (s == 'd3' || s.contains('diploma iii') || s.contains('sarjana muda')) {
      return 'Akademi/Diploma III/Sarjana Muda';
    }
    if (s == 's1' || s == 'd4' || s.contains('strata i') || s.contains('diploma iv')) {
      return 'Diploma IV/Strata I';
    }
    if (s == 's2' || s.contains('strata ii')) return 'Strata II';
    if (s == 's3' || s.contains('strata iii')) return 'Strata III';
    return raw!.trim();
  }

  /// Normalisasi variasi status perkawinan ke standar Dukcapil.
  static String normalizeStatusPerkawinan(String? raw) {
    final s = (raw ?? '').trim().toLowerCase();
    if (s.isEmpty) return '';
    if (s.contains('belum') || s == 'single' || s == 'lajang') return 'Belum Kawin';
    if (s.contains('cerai mati') || s == 'janda' || s == 'duda') return 'Cerai Mati';
    if (s.contains('cerai')) return 'Cerai Tercatat';
    if (s.contains('kawin') || s.contains('nikah')) return 'Kawin';
    return raw!.trim();
  }
}
