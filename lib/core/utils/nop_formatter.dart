/// Utilitas validasi, pembersihan, dan pemformatan NOP (18 digit) untuk Modul PBB.
class NopFormatter {
  const NopFormatter._();

  /// Pilihan default jenis tanah / status lahan pada objek PBB.
  static const List<String> jenisTanahOptions = [
    'Pekarangan',
    'Sawah',
    'Tegalan',
    'Bangunan',
    'Kebun',
    'Lainnya',
  ];

  /// Menghapus seluruh karakter non-digit dari input NOP.
  static String clean(String raw) {
    return raw.replaceAll(RegExp(r'[^0-9]'), '');
  }

  /// Mengecek apakah input setelah dibersihkan tepat 18 digit angka.
  static bool isValid(String raw) {
    return clean(raw).length == 18;
  }

  /// Memformat 18 digit NOP menjadi pola resmi: `XX.XX.XXX.XXX.XXX-XXXX.X`.
  /// Jika panjang bukan 18 digit, mengembalikan versi bersihnya agar tidak crash.
  static String format(String raw) {
    final digits = clean(raw);
    if (digits.length != 18) return digits.isEmpty ? raw.trim() : digits;
    return '${digits.substring(0, 2)}.'
        '${digits.substring(2, 4)}.'
        '${digits.substring(4, 7)}.'
        '${digits.substring(7, 10)}.'
        '${digits.substring(10, 13)}-'
        '${digits.substring(13, 17)}.'
        '${digits.substring(17, 18)}';
  }

  /// Menormalisasi jenis tanah dari input Excel / JSON lama ke label standar.
  static String normalizeJenisTanah(String raw) {
    final lower = raw.trim().toLowerCase();
    if (lower.isEmpty) return 'Pekarangan';
    if (lower.contains('sawah')) return 'Sawah';
    if (lower.contains('tegal')) return 'Tegalan';
    if (lower.contains('bangun') || lower.contains('rumah')) return 'Bangunan';
    if (lower.contains('kebun') || lower.contains('ladang')) return 'Kebun';
    if (lower.contains('pekarang') || lower.contains('darat')) {
      return 'Pekarangan';
    }
    return raw.trim();
  }
}
