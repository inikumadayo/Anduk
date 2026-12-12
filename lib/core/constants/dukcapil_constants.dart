/// Master referensi standar Dukcapil & domain kependudukan Anduk.
class DukcapilConstants {
  DukcapilConstants._();

  static const List<String> jenisKelamin = [
    'Laki-laki',
    'Perempuan',
  ];

  static const List<String> agama = [
    'Islam',
    'Kristen',
    'Katolik',
    'Hindu',
    'Buddha',
    'Konghucu',
    'Kepercayaan Lainnya',
  ];

  static const List<String> golonganDarah = [
    'A',
    'A+',
    'A-',
    'B',
    'B+',
    'B-',
    'AB',
    'AB+',
    'AB-',
    'O',
    'O+',
    'O-',
    'Tidak Tahu',
  ];

  static const List<String> statusPerkawinan = [
    'Belum Kawin',
    'Kawin',
    'Cerai Tercatat',
    'Cerai Mati',
  ];

  static const List<String> hubunganKeluarga = [
    'Kepala Keluarga',
    'Istri',
    'Suami',
    'Anak',
    'Menantu',
    'Cucu',
    'Orang Tua',
    'Mertua',
    'Famili Lain',
    'Lainnya',
  ];

  static const List<String> pendidikan = [
    'Tidak/Belum Sekolah',
    'Belum Tamat SD/Sederajat',
    'Tamat SD/Sederajat',
    'SLTP/Sederajat',
    'SLTA/Sederajat',
    'Diploma I/II',
    'Akademi/Diploma III/Sarjana Muda',
    'Diploma IV/Strata I',
    'Strata II',
    'Strata III',
  ];

  static const List<String> pekerjaan = [
    'Belum/Tidak Bekerja',
    'Mengurus Rumah Tangga',
    'Pelajar/Mahasiswa',
    'Pensiunan',
    'PNS',
    'TNI',
    'POLRI',
    'Perangkat Desa',
    'Guru',
    'Karyawan Swasta',
    'Karyawan BUMN',
    'Wiraswasta',
    'Pedagang',
    'Petani/Pekebun',
    'Buruh Harian Lepas',
    'Buruh Tani/Perkebunan',
    'Buruh',
    'Pekerjaan Lainnya',
  ];

  static const List<String> kewarganegaraan = ['WNI', 'WNA'];

  static const List<String> metodePemakaman = [
    'Dimakamkan',
    'Dikremasi',
    'Ditaburkan',
    'Lainnya',
  ];

  static const List<String> bulanIndonesia = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static const List<String> bulanRomawi = [
    'I',
    'II',
    'III',
    'IV',
    'V',
    'VI',
    'VII',
    'VIII',
    'IX',
    'X',
    'XI',
    'XII',
  ];

  static const List<String> hariIndonesia = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  /// Warna preset lembut yang selaras dengan palet Sand & Warm Ink untuk Tag.
  static const List<String> tagColorPalette = [
    '#B85D43', // Terracotta
    '#4C6E58', // Sage
    '#42687C', // Civic Teal
    '#A66E2A', // Warm Ochre
    '#A15867', // Dusty Rose
    '#6B5B7B', // Muted Plum
    '#5C6B73', // Slate
    '#7D5A4F', // Espresso Brown
  ];
}

/// Nilai konstanta kolom database agar konsisten di seluruh DAO & UI.
class StatusKtp {
  static const String setempat = 'setempat';
  static const String luar = 'luar';
}

class StatusDomisili {
  static const String domisili = 'domisili';
  static const String nonDomisili = 'non_domisili';
}

class JenisHunian {
  static const String tetap = 'tetap';
  static const String kontrak = 'kontrak';
  static const String kos = 'kos';
  static const String menumpang = 'menumpang';

  static String labelOf(String value) {
    switch (value) {
      case kontrak:
        return 'Kontrak';
      case kos:
        return 'Kos';
      case menumpang:
        return 'Menumpang';
      default:
        return 'Tetap';
    }
  }
}

class StatusAktif {
  static const String aktif = 'aktif';
  static const String pindah = 'pindah';
  static const String meninggal = 'meninggal';
}

class JenisKk {
  static const String tetap = 'tetap';
  static const String pendatang = 'pendatang';
}

class JenisMutasi {
  static const String lahir = 'lahir';
  static const String masuk = 'masuk';
  static const String merantau = 'merantau';
  static const String kembaliDomisili = 'kembali_domisili';
  static const String alihKtp = 'alih_ktp';
  static const String pindahKeluar = 'pindah_keluar';
  static const String meninggal = 'meninggal';

  static String badgeLabel(String value) {
    switch (value) {
      case lahir:
        return '+ Lahir';
      case masuk:
        return '+ Masuk';
      case merantau:
        return 'Rantau';
      case kembaliDomisili:
        return 'Kembali';
      case alihKtp:
        return 'Alih KTP';
      case pindahKeluar:
        return '− Pindah';
      case meninggal:
        return 'Wafat';
      default:
        return value;
    }
  }

  static String description(String value) {
    switch (value) {
      case lahir:
        return 'Kelahiran Baru';
      case masuk:
        return 'Pendatang / Pindah Masuk';
      case merantau:
        return 'Pergi Merantau (Non-Domisili)';
      case kembaliDomisili:
        return 'Kembali Berdomisili';
      case alihKtp:
        return 'Alih Status KTP Setempat';
      case pindahKeluar:
        return 'Pindah Keluar Wilayah';
      case meninggal:
        return 'Meninggal Dunia';
      default:
        return value;
    }
  }
}

class TagScope {
  static const String warga = 'warga';
  static const String kk = 'kk';
}
