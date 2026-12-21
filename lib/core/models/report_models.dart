import 'package:flutter/foundation.dart';

/// Ukuran kertas cetak resmi Indonesia (A4 & F4 / Folio 215×330mm).
enum ReportPaperSize {
  a4,
  f4,
}

/// Orientasi halaman PDF.
enum ReportOrientation {
  auto,
  portrait,
  landscape,
}

/// Delapan jenis laporan cetak vektor PDF sesuai PRD FR-16 (termasuk 2 laporan PBB).
enum ReportType {
  rekapStatistik,
  daftarWarga,
  rekapKk,
  bukuMutasi,
  registerSurat,
  biodataSatuan,
  distribusiPbb,
  rekapPbb,
}

/// Kolom yang dapat dipilih pada laporan Daftar Warga / Buku Induk.
enum ReportColumnKey {
  nik,
  noKk,
  nama,
  jk,
  ttl,
  umur,
  alamat,
  rtRw,
  statusDomisili,
  hunian,
  hubungan,
  kawin,
  pendidikan,
  pekerjaan,
  agama,
  telepon,
  namaAyah,
  namaIbu,
}

/// Preset susunan kolom proporsional untuk cetak cepat.
enum ReportColumnPreset {
  ringkas,
  bukuInduk,
  pendudukSementara,
  kontak,
}

@immutable
class ReportOptions {
  const ReportOptions({
    this.paperSize = ReportPaperSize.a4,
    this.orientation = ReportOrientation.auto,
    this.maskSensitiveIds = false,
    this.includeSignatureBlock = true,
    this.signerTitle = 'Ketua RT / Pengurus Wilayah',
    this.signerName = '',
    this.customTitle = '',
    this.subtitleContext = '',
    this.columns = defaultRingkasColumns,
  });

  final ReportPaperSize paperSize;
  final ReportOrientation orientation;

  /// Toggle "Samarkan NIK & No. KK" (`320115******0001`) untuk berbagi aman di grup publik.
  final bool maskSensitiveIds;

  final bool includeSignatureBlock;
  final String signerTitle;
  final String signerName;
  final String customTitle;
  final String subtitleContext;
  final List<ReportColumnKey> columns;

  static const List<ReportColumnKey> defaultRingkasColumns = [
    ReportColumnKey.nama,
    ReportColumnKey.nik,
    ReportColumnKey.jk,
    ReportColumnKey.umur,
    ReportColumnKey.rtRw,
    ReportColumnKey.alamat,
  ];

  static const List<ReportColumnKey> bukuIndukColumns = [
    ReportColumnKey.nama,
    ReportColumnKey.nik,
    ReportColumnKey.noKk,
    ReportColumnKey.jk,
    ReportColumnKey.ttl,
    ReportColumnKey.hubungan,
    ReportColumnKey.kawin,
    ReportColumnKey.pekerjaan,
    ReportColumnKey.rtRw,
  ];

  static const List<ReportColumnKey> pendudukSementaraColumns = [
    ReportColumnKey.nama,
    ReportColumnKey.nik,
    ReportColumnKey.jk,
    ReportColumnKey.umur,
    ReportColumnKey.hunian,
    ReportColumnKey.alamat,
    ReportColumnKey.rtRw,
    ReportColumnKey.telepon,
  ];

  static const List<ReportColumnKey> kontakColumns = [
    ReportColumnKey.nama,
    ReportColumnKey.jk,
    ReportColumnKey.rtRw,
    ReportColumnKey.alamat,
    ReportColumnKey.telepon,
  ];

  static List<ReportColumnKey> columnsForPreset(ReportColumnPreset preset) {
    return switch (preset) {
      ReportColumnPreset.ringkas => defaultRingkasColumns,
      ReportColumnPreset.bukuInduk => bukuIndukColumns,
      ReportColumnPreset.pendudukSementara => pendudukSementaraColumns,
      ReportColumnPreset.kontak => kontakColumns,
    };
  }

  static String columnLabel(ReportColumnKey key) {
    return switch (key) {
      ReportColumnKey.nik => 'NIK',
      ReportColumnKey.noKk => 'No. KK',
      ReportColumnKey.nama => 'Nama Lengkap',
      ReportColumnKey.jk => 'L/P',
      ReportColumnKey.ttl => 'Tempat, Tgl Lahir',
      ReportColumnKey.umur => 'Usia',
      ReportColumnKey.alamat => 'Alamat',
      ReportColumnKey.rtRw => 'RT/RW',
      ReportColumnKey.statusDomisili => 'Domisili',
      ReportColumnKey.hunian => 'Hunian',
      ReportColumnKey.hubungan => 'SHDK',
      ReportColumnKey.kawin => 'Kawin',
      ReportColumnKey.pendidikan => 'Pendidikan',
      ReportColumnKey.pekerjaan => 'Pekerjaan',
      ReportColumnKey.agama => 'Agama',
      ReportColumnKey.telepon => 'Telepon',
      ReportColumnKey.namaAyah => 'Nama Ayah',
      ReportColumnKey.namaIbu => 'Nama Ibu',
    };
  }

  static double columnWeight(ReportColumnKey key) {
    return switch (key) {
      ReportColumnKey.nama => 2.4,
      ReportColumnKey.alamat => 2.5,
      ReportColumnKey.ttl => 2.1,
      ReportColumnKey.nik => 2.0,
      ReportColumnKey.noKk => 2.0,
      ReportColumnKey.pekerjaan => 1.7,
      ReportColumnKey.pendidikan => 1.6,
      ReportColumnKey.telepon => 1.6,
      ReportColumnKey.namaAyah => 1.8,
      ReportColumnKey.namaIbu => 1.8,
      ReportColumnKey.hubungan => 1.4,
      ReportColumnKey.kawin => 1.3,
      ReportColumnKey.rtRw => 1.1,
      ReportColumnKey.statusDomisili => 1.1,
      ReportColumnKey.hunian => 1.1,
      ReportColumnKey.agama => 1.1,
      ReportColumnKey.umur => 0.9,
      ReportColumnKey.jk => 0.6,
    };
  }

  ReportOptions copyWith({
    ReportPaperSize? paperSize,
    ReportOrientation? orientation,
    bool? maskSensitiveIds,
    bool? includeSignatureBlock,
    String? signerTitle,
    String? signerName,
    String? customTitle,
    String? subtitleContext,
    List<ReportColumnKey>? columns,
  }) {
    return ReportOptions(
      paperSize: paperSize ?? this.paperSize,
      orientation: orientation ?? this.orientation,
      maskSensitiveIds: maskSensitiveIds ?? this.maskSensitiveIds,
      includeSignatureBlock:
          includeSignatureBlock ?? this.includeSignatureBlock,
      signerTitle: signerTitle ?? this.signerTitle,
      signerName: signerName ?? this.signerName,
      customTitle: customTitle ?? this.customTitle,
      subtitleContext: subtitleContext ?? this.subtitleContext,
      columns: columns ?? this.columns,
    );
  }
}

/// DTO datar untuk pengiriman data warga lintas Isolate ke PDF/Excel builder.
class ReportWargaItem {
  const ReportWargaItem({
    required this.nik,
    required this.noKk,
    required this.nama,
    required this.jenisKelamin,
    required this.tempatLahir,
    required this.tanggalLahir,
    required this.golonganDarah,
    required this.agama,
    required this.statusPerkawinan,
    required this.hubunganKeluarga,
    required this.pendidikan,
    required this.pekerjaan,
    required this.kewarganegaraan,
    required this.noTelepon,
    required this.namaAyah,
    required this.namaIbu,
    required this.statusKtp,
    required this.statusDomisili,
    required this.jenisHunian,
    required this.statusAktif,
    required this.alamatEfektif,
    required this.rtEfektif,
    required this.rwEfektif,
    required this.kelurahanEfektif,
    required this.kecamatanEfektif,
    required this.kabupatenEfektif,
    required this.provinsiEfektif,
    required this.alamatLuar,
    required this.penanggungJawab,
  });

  final String nik;
  final String noKk;
  final String nama;
  final String jenisKelamin;
  final String tempatLahir;
  final String tanggalLahir;
  final String golonganDarah;
  final String agama;
  final String statusPerkawinan;
  final String hubunganKeluarga;
  final String pendidikan;
  final String pekerjaan;
  final String kewarganegaraan;
  final String noTelepon;
  final String namaAyah;
  final String namaIbu;
  final String statusKtp;
  final String statusDomisili;
  final String jenisHunian;
  final String statusAktif;
  final String alamatEfektif;
  final String rtEfektif;
  final String rwEfektif;
  final String kelurahanEfektif;
  final String kecamatanEfektif;
  final String kabupatenEfektif;
  final String provinsiEfektif;
  final String alamatLuar;
  final String penanggungJawab;
}
