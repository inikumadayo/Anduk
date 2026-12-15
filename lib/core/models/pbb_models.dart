import 'package:flutter/foundation.dart';

/// Status distribusi fisik lembar SPPT PBB pada tahun pajak tertentu.
enum PbbStatusDistribusi {
  belum('belum', 'Belum'),
  dibagikan('dibagikan', 'Dibagikan'),
  dititipkan('dititipkan', 'Dititipkan'),
  bermasalah('bermasalah', 'Bermasalah');

  const PbbStatusDistribusi(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static PbbStatusDistribusi fromDb(String? value) {
    return PbbStatusDistribusi.values.firstWhere(
      (e) => e.dbValue == value,
      orElse: () => PbbStatusDistribusi.belum,
    );
  }

  bool get isSelesai =>
      this == PbbStatusDistribusi.dibagikan ||
      this == PbbStatusDistribusi.dititipkan;
}

/// Status siklus hidup master objek pajak (NOP).
enum PbbStatusObjek {
  aktif('aktif', 'Aktif'),
  dipecah('dipecah', 'Dipecah'),
  nonaktif('nonaktif', 'Nonaktif');

  const PbbStatusObjek(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static PbbStatusObjek fromDb(String? value) {
    return PbbStatusObjek.values.firstWhere(
      (e) => e.dbValue == value,
      orElse: () => PbbStatusObjek.aktif,
    );
  }
}

/// Mode tampilan daftar pada layar Distribusi SPPT PBB.
enum PbbViewMode {
  perPenerima,
  semuaNop,
}

/// Spesifikasi filter aktif pada layar Distribusi SPPT PBB.
@immutable
class PbbFilterSpec {
  const PbbFilterSpec({
    required this.tahunPajak,
    this.searchQuery = '',
    this.statusDistribusi,
    this.rt = '',
    this.rw = '',
    this.jenisTanah = '',
    this.includeArsipObjek = false,
  });

  final int tahunPajak;
  final String searchQuery;
  final PbbStatusDistribusi? statusDistribusi;
  final String rt;
  final String rw;
  final String jenisTanah;
  final bool includeArsipObjek;

  bool get hasAdvancedFilters =>
      rt.trim().isNotEmpty ||
      rw.trim().isNotEmpty ||
      jenisTanah.trim().isNotEmpty ||
      includeArsipObjek;

  PbbFilterSpec copyWith({
    int? tahunPajak,
    String? searchQuery,
    PbbStatusDistribusi? statusDistribusi,
    bool clearStatusDistribusi = false,
    String? rt,
    String? rw,
    String? jenisTanah,
    bool? includeArsipObjek,
  }) {
    return PbbFilterSpec(
      tahunPajak: tahunPajak ?? this.tahunPajak,
      searchQuery: searchQuery ?? this.searchQuery,
      statusDistribusi: clearStatusDistribusi
          ? null
          : (statusDistribusi ?? this.statusDistribusi),
      rt: rt ?? this.rt,
      rw: rw ?? this.rw,
      jenisTanah: jenisTanah ?? this.jenisTanah,
      includeArsipObjek: includeArsipObjek ?? this.includeArsipObjek,
    );
  }
}

/// DTO gabungan satu baris SPPT tahunan + master objek PBB + resolusi kontak warga.
@immutable
class SpptDetailItem {
  const SpptDetailItem({
    required this.spptId,
    required this.objekId,
    required this.tahunPajak,
    required this.statusDistribusi,
    required this.tanggalDibagikan,
    required this.diterimaOleh,
    required this.keterangan,
    required this.nop,
    required this.nib,
    required this.alamatObjek,
    required this.rt,
    required this.rw,
    required this.luasTanah,
    required this.luasBangunan,
    required this.jenisTanah,
    required this.pemilikWargaId,
    required this.namaPemilik,
    required this.alamatPemilik,
    required this.penerimaWargaId,
    required this.namaPenerima,
    required this.alamatPenerima,
    required this.noTeleponPenerima,
    required this.statusObjek,
    required this.indukNop,
    required this.catatanObjek,
    required this.namaPenerimaEfektif,
    required this.waPenerimaEfektif,
    required this.namaPemilikEfektif,
  });

  final int spptId;
  final int objekId;
  final int tahunPajak;
  final PbbStatusDistribusi statusDistribusi;
  final String? tanggalDibagikan;
  final String diterimaOleh;
  final String keterangan;

  final String nop;
  final String nib;
  final String alamatObjek;
  final String rt;
  final String rw;
  final double luasTanah;
  final double luasBangunan;
  final String jenisTanah;

  final int? pemilikWargaId;
  final String namaPemilik;
  final String alamatPemilik;

  final int? penerimaWargaId;
  final String namaPenerima;
  final String alamatPenerima;
  final String noTeleponPenerima;

  final PbbStatusObjek statusObjek;
  final String? indukNop;
  final String catatanObjek;

  final String namaPenerimaEfektif;
  final String waPenerimaEfektif;
  final String namaPemilikEfektif;

  String get displayPenerima {
    if (namaPenerimaEfektif.trim().isNotEmpty) {
      return namaPenerimaEfektif.trim();
    }
    if (namaPemilikEfektif.trim().isNotEmpty) {
      return namaPemilikEfektif.trim();
    }
    return 'Belum Ada Penerima';
  }

  String get displayRtRw {
    if (rt.isEmpty && rw.isEmpty) return '';
    if (rt.isNotEmpty && rw.isNotEmpty) return 'RT $rt / RW $rw';
    if (rt.isNotEmpty) return 'RT $rt';
    return 'RW $rw';
  }

  /// Kunci grup deterministik agar penerima yang sama selalu tergabung rapi.
  String get groupKey {
    if (penerimaWargaId != null) return 'warga:$penerimaWargaId';
    final name = displayPenerima.toLowerCase().trim();
    return 'text:$name';
  }
}

/// Grup lembar SPPT yang diterima oleh satu penerima/rumah tangga.
@immutable
class PbbPenerimaGroup {
  const PbbPenerimaGroup({
    required this.groupKey,
    required this.namaPenerima,
    required this.penerimaWargaId,
    required this.waPenerima,
    required this.alamatRingkas,
    required this.rtRwRingkas,
    required this.items,
  });

  final String groupKey;
  final String namaPenerima;
  final int? penerimaWargaId;
  final String waPenerima;
  final String alamatRingkas;
  final String rtRwRingkas;
  final List<SpptDetailItem> items;

  int get total => items.length;
  int get dibagikan =>
      items.where((e) => e.statusDistribusi == PbbStatusDistribusi.dibagikan).length;
  int get dititipkan =>
      items.where((e) => e.statusDistribusi == PbbStatusDistribusi.dititipkan).length;
  int get bermasalah =>
      items.where((e) => e.statusDistribusi == PbbStatusDistribusi.bermasalah).length;
  int get belum =>
      items.where((e) => e.statusDistribusi == PbbStatusDistribusi.belum).length;
  int get selesai => dibagikan + dititipkan;
  bool get isAllSelesai => total > 0 && selesai == total;
  bool get hasBermasalah => bermasalah > 0;
}

/// Ringkasan agregasi progres distribusi SPPT untuk Kartu Hero & Kartu Beranda.
@immutable
class PbbSummaryDto {
  const PbbSummaryDto({
    required this.tahunPajak,
    required this.totalSppt,
    required this.dibagikan,
    required this.dititipkan,
    required this.bermasalah,
    required this.belum,
    required this.totalObjekAktif,
  });

  const PbbSummaryDto.empty(int tahun)
      : tahunPajak = tahun,
        totalSppt = 0,
        dibagikan = 0,
        dititipkan = 0,
        bermasalah = 0,
        belum = 0,
        totalObjekAktif = 0;

  final int tahunPajak;
  final int totalSppt;
  final int dibagikan;
  final int dititipkan;
  final int bermasalah;
  final int belum;
  final int totalObjekAktif;

  int get tersalurkan => dibagikan + dititipkan;
  double get progressRatio => totalSppt == 0 ? 0 : tersalurkan / totalSppt;
  int get progressPercent => (progressRatio * 100).round();
}

/// Kandidat saran autocomplete lintas tabel (`warga` + `objek_pbb`).
@immutable
class PbbPersonSuggestion {
  const PbbPersonSuggestion({
    required this.nama,
    required this.alamat,
    required this.noTelepon,
    this.wargaId,
    this.rt = '',
    this.rw = '',
    required this.isFromWarga,
  });

  final int? wargaId;
  final String nama;
  final String alamat;
  final String noTelepon;
  final String rt;
  final String rw;
  final bool isFromWarga;
}

/// Draft satu NOP anak baru untuk operasi Split NOP (soft-archive induk).
@immutable
class SplitNopDraft {
  const SplitNopDraft({
    required this.nop,
    this.nib = '',
    required this.alamatObjek,
    this.rt = '',
    this.rw = '',
    this.luasTanah = 0,
    this.luasBangunan = 0,
    this.jenisTanah = 'Pekarangan',
    this.pemilikWargaId,
    required this.namaPemilik,
    this.alamatPemilik = '',
    this.penerimaWargaId,
    required this.namaPenerima,
    this.alamatPenerima = '',
    this.noTeleponPenerima = '',
    this.catatan = '',
  });

  final String nop;
  final String nib;
  final String alamatObjek;
  final String rt;
  final String rw;
  final double luasTanah;
  final double luasBangunan;
  final String jenisTanah;
  final int? pemilikWargaId;
  final String namaPemilik;
  final String alamatPemilik;
  final int? penerimaWargaId;
  final String namaPenerima;
  final String alamatPenerima;
  final String noTeleponPenerima;
  final String catatan;
}
