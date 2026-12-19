import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:xml/xml.dart';

import '../constants/dukcapil_constants.dart';
import '../database/daos/warga_dao.dart';
import '../services/preferences_service.dart';
import '../utils/age_calculator.dart';
import '../utils/data_normalizer.dart';

/// Mesin pemroses Multi-Template Microsoft Word (`.docx`) di Worker Isolate.
/// Menggabungkan XML split runs `<w:r>` agar placeholder `{nama}`, `{nomor_surat}`,
/// `{hari_pemakaman}`, `{$nama_field}` (custom bebas), dan `{custom1..N}` selalu
/// tersuntik dengan utuh di body, header, maupun footer dokumen.
class DocxTemplateService {
  DocxTemplateService._();

  /// Mendukung:
  /// - Standar: `{nama}`, `{hari_pemakaman}`, `{<>nomor_surat}`
  /// - Custom ber-prefix `$`: `{$nama_pelapor}`, `{$Tujuan Surat}`, `{<>$judul_bebas}`
  /// - Custom legacy: `{custom1}`, `{custom_tujuan}`
  static final RegExp _placeholderRegex = RegExp(
    r'\{([<>]{0,2})(\$[a-zA-Z0-9_ ]+|[a-zA-Z0-9_]+)\}',
  );

  static bool _isTargetXmlEntry(String name) {
    return name == 'word/document.xml' ||
        (name.startsWith('word/header') && name.endsWith('.xml')) ||
        (name.startsWith('word/footer') && name.endsWith('.xml'));
  }

  /// Menentukan apakah sebuah placeholder adalah kolom isian bebas kustom
  /// (berawalan `$` seperti `$nama_pelapor`, atau format lama `custom...`).
  static bool isCustomPlaceholder(String key) {
    final trimmed = key.trim();
    return trimmed.startsWith(r'$') ||
        trimmed.toLowerCase().startsWith('custom');
  }

  /// Mengubah key placeholder kustom menjadi label form yang ramah dibaca manusia.
  /// Contoh: `$nama_pelapor` -> `Nama Pelapor`, `custom1` -> `Custom 1`.
  static String formatCustomLabel(String key) {
    var cleaned = key.trim();
    if (cleaned.startsWith(r'$')) {
      cleaned = cleaned.substring(1).trim();
    }
    cleaned = cleaned.replaceAll(RegExp(r'[_\s]+'), ' ').trim();
    // Pisahkan akhiran angka pada format lama `custom1` -> `custom 1`
    cleaned = cleaned.replaceAllMapped(
      RegExp(r'^([a-zA-Z]+)(\d+)$'),
      (m) => '${m.group(1)} ${m.group(2)}',
    );
    if (cleaned.isEmpty) return 'Isian Kustom';
    return DataNormalizer.toTitleCase(cleaned);
  }

  /// Memindai seluruh placeholder `{...}` unik yang terdapat di `document.xml`,
  /// `header*.xml`, dan `footer*.xml` (mempertahankan urutan kemunculan).
  static Future<List<String>> scanPlaceholders(Uint8List docxBytes) {
    return Isolate.run(() {
      final archive = ZipDecoder().decodeBytes(docxBytes);
      final docFile = archive.findFile('word/document.xml');
      if (docFile == null) {
        throw const FormatException(
          'File bukan template .docx yang valid (word/document.xml tidak ditemukan).',
        );
      }

      final found = <String>[];
      final seenLower = <String>{};

      for (final file in archive) {
        if (!file.isFile || !_isTargetXmlEntry(file.name)) continue;
        final xmlStr = utf8.decode(file.content as List<int>);
        final doc = XmlDocument.parse(xmlStr);

        for (final para in doc.findAllElements('w:p')) {
          final fullText =
              para.findAllElements('w:t').map((e) => e.innerText).join();
          for (final match in _placeholderRegex.allMatches(fullText)) {
            final rawKey = (match.group(2) ?? '').trim();
            if (rawKey.isEmpty) continue;
            final norm = rawKey.toLowerCase();
            if (seenLower.add(norm)) {
              found.add(rawKey);
            }
          }
        }
      }

      return found;
    });
  }

  /// Menyuntikkan peta nilai `values` ke dalam template `.docx` dan mengembalikan bytes `.docx` baru.
  static Future<Uint8List> renderDocxBytes({
    required Uint8List templateBytes,
    required Map<String, String> values,
  }) {
    return Isolate.run(() {
      final inputArchive = ZipDecoder().decodeBytes(templateBytes);
      final outputArchive = Archive();

      for (final file in inputArchive) {
        if (!file.isFile) continue;
        final contentBytes = file.content as List<int>;

        if (_isTargetXmlEntry(file.name)) {
          final xmlStr = utf8.decode(contentBytes);
          final renderedXml = _replaceInWordXml(xmlStr, values);
          final encoded = utf8.encode(renderedXml);
          outputArchive.addFile(ArchiveFile(file.name, encoded.length, encoded));
        } else {
          outputArchive.addFile(
            ArchiveFile(file.name, contentBytes.length, contentBytes),
          );
        }
      }

      final zipped = ZipEncoder().encode(outputArchive);
      return Uint8List.fromList(zipped ?? const []);
    });
  }

  /// Menormalisasi split `<w:r>` runs per paragraf `<w:p>` lalu menyuntikkan placeholder & perataan `<`/`>`/`<>`.
  static String _replaceInWordXml(String xmlStr, Map<String, String> values) {
    final doc = XmlDocument.parse(xmlStr);
    final lowerMap = {
      for (final e in values.entries) e.key.trim().toLowerCase(): e.value,
    };

    for (final para in doc.findAllElements('w:p')) {
      final textNodes = para.findAllElements('w:t').toList();
      if (textNodes.isEmpty) continue;

      final combined = textNodes.map((n) => n.innerText).join();
      if (!combined.contains('{')) continue;

      String? desiredAlign;
      final replaced = combined.replaceAllMapped(_placeholderRegex, (m) {
        final alignPrefix = m.group(1) ?? '';
        final key = (m.group(2) ?? '').trim();
        if (alignPrefix == '<>') {
          desiredAlign = 'center';
        } else if (alignPrefix == '<') {
          desiredAlign = 'left';
        } else if (alignPrefix == '>') {
          desiredAlign = 'right';
        }
        return lowerMap[key.toLowerCase()] ?? m.group(0)!;
      });

      if (replaced != combined) {
        // Tempatkan teks tergabung pada node <w:t> pertama agar gaya font (w:rPr) tetap terjaga
        final first = textNodes.first;
        first.setAttribute('xml:space', 'preserve');
        first.innerText = replaced;
        for (var i = 1; i < textNodes.length; i++) {
          textNodes[i].innerText = '';
        }

        if (desiredAlign != null) {
          _applyParagraphAlign(para, desiredAlign!);
        }
      }
    }

    return doc.toXmlString();
  }

  static void _applyParagraphAlign(XmlElement para, String val) {
    var pPr = para.getElement('w:pPr');
    if (pPr == null) {
      pPr = XmlElement(XmlName('w:pPr'));
      para.children.insert(0, pPr);
    }
    var jc = pPr.getElement('w:jc');
    if (jc == null) {
      jc = XmlElement(XmlName('w:jc'));
      pPr.children.add(jc);
    }
    jc.setAttribute('w:val', val);
  }

  /// Menyimpan file template `.docx` secara lokal di folder internal aplikasi.
  static Future<String> saveTemplateToLocalStorage(
    Uint8List bytes,
    String fileName,
  ) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final templatesDir = Directory(p.join(docsDir.path, 'templates'));
    if (!await templatesDir.exists()) {
      await templatesDir.create(recursive: true);
    }
    final safeName =
        '${DateTime.now().millisecondsSinceEpoch}_${fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_')}';
    final file = File(p.join(templatesDir.path, safeName));
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  /// Membangun peta placeholder lengkap dari profil warga, wilayah, nomor surat,
  /// data wafat/pemakaman, dan field kustom (`{$...}` / `{custom...}`).
  static Map<String, String> buildFieldMap({
    required WargaDetailDto detail,
    required ProfilWilayah profil,
    required String nomorSurat,
    required String keperluan,
    Map<String, String> customFields = const {},
    DateTime? now,
  }) {
    final ref = now ?? DateTime.now();
    final w = detail.warga;
    final hariIni = DukcapilConstants.hariIndonesia[ref.weekday - 1];
    final tglHariIni = DataNormalizer.formatDateId(DataNormalizer.toIsoDate(ref));

    // Ambil data kematian terbaru bila ada pada riwayat mutasi
    final deathLog = detail.mutasiHistory
        .where((m) => m.jenisMutasi == JenisMutasi.meninggal)
        .firstOrNull;
    final deathDate =
        deathLog != null ? DateTime.tryParse(deathLog.tanggalMutasi) : null;
    final burialDate = deathLog?.tanggalPemakaman != null
        ? DateTime.tryParse(deathLog!.tanggalPemakaman!)
        : null;

    // Untuk warga meninggal, hitung usia pada tanggal wafat (bukan terus bertambah setiap tahun)
    final age = AgeCalculator.calculateFromIso(
      w.tanggalLahir,
      referenceIso: w.statusAktif == StatusAktif.meninggal
          ? deathLog?.tanggalMutasi
          : DataNormalizer.toIsoDate(ref),
    );

    final rtVal = detail.rtEfektif.isNotEmpty ? detail.rtEfektif : profil.defaultRt;
    final rwVal = detail.rwEfektif.isNotEmpty ? detail.rwEfektif : profil.defaultRw;
    final kelVal = detail.kelurahanEfektif.isNotEmpty
        ? detail.kelurahanEfektif
        : profil.defaultKelurahan;
    final kecVal = detail.kecamatanEfektif.isNotEmpty
        ? detail.kecamatanEfektif
        : profil.defaultKecamatan;
    final kabVal = detail.kabupatenEfektif.isNotEmpty
        ? detail.kabupatenEfektif
        : profil.defaultKabupaten;
    final provVal = detail.provinsiEfektif.isNotEmpty
        ? detail.provinsiEfektif
        : profil.defaultProvinsi;

    final tglLahirStr = DataNormalizer.formatDateId(w.tanggalLahir);
    final ttlStr = w.tempatLahir.trim().isNotEmpty
        ? '${w.tempatLahir.trim()}, $tglLahirStr'
        : tglLahirStr;

    final alamatLengkapParts = <String>[
      if (detail.alamatEfektif.trim().isNotEmpty) detail.alamatEfektif.trim(),
      if (rtVal.isNotEmpty || rwVal.isNotEmpty)
        'RT ${rtVal.isEmpty ? "-" : rtVal}/RW ${rwVal.isEmpty ? "-" : rwVal}',
      if (kelVal.isNotEmpty) 'Kel. $kelVal',
      if (kecVal.isNotEmpty) 'Kec. $kecVal',
      if (kabVal.isNotEmpty) kabVal,
      if (provVal.isNotEmpty) provVal,
    ];

    final tglMeninggalStr = deathLog != null
        ? DataNormalizer.formatDateId(deathLog.tanggalMutasi)
        : '-';
    final tglPemakamanStr = deathLog?.tanggalPemakaman != null &&
            deathLog!.tanggalPemakaman!.isNotEmpty
        ? DataNormalizer.formatDateId(deathLog.tanggalPemakaman)
        : '-';

    final map = <String, String>{
      // Nomor & Tanggal Surat
      'nomor_surat': nomorSurat,
      'no_surat': nomorSurat,
      'keperluan': keperluan,
      'hari_ini': hariIni,
      'tgl_hari_ini': tglHariIni,
      'tanggal_hari_ini': tglHariIni,
      'tanggal_surat': tglHariIni,

      // Biodata Warga
      'nama': w.nama,
      'nik': w.nik,
      'nik_spasi': DataNormalizer.formatIdSpaced(w.nik),
      'no_kk': w.noKk ?? '-',
      'no_kk_spasi':
          w.noKk != null ? DataNormalizer.formatIdSpaced(w.noKk) : '-',
      'jenis_kelamin': w.jenisKelamin,
      'tempat_lahir': w.tempatLahir,
      'tanggal_lahir': tglLahirStr,
      'tgl_lahir': tglLahirStr,
      'ttl': ttlStr,
      'umur': age?.toShortString() ?? '-',
      'umur_lengkap': age?.toLongString() ?? '-',
      'golongan_darah': w.golonganDarah,
      'agama': w.agama,
      'status_perkawinan': w.statusPerkawinan,
      'hubungan_keluarga': w.hubunganKeluarga,
      'pendidikan': w.pendidikan,
      'pekerjaan': w.pekerjaan,
      'kewarganegaraan': w.kewarganegaraan,
      'no_telepon': w.noTelepon,
      'nama_ayah': w.namaAyah,
      'nama_ibu': w.namaIbu,
      'status_domisili': w.statusDomisili == StatusDomisili.domisili
          ? 'Domisili'
          : 'Non-Domisili (Merantau)',
      'jenis_hunian': JenisHunian.labelOf(w.jenisHunian),

      // Alamat & Wilayah
      'alamat': detail.alamatEfektif,
      'alamat_lengkap': alamatLengkapParts.join(', '),
      'rt': rtVal,
      'rw': rwVal,
      'kelurahan': kelVal,
      'kecamatan': kecVal,
      'kabupaten': kabVal,
      'provinsi': provVal,
      'alamat_luar': w.alamatLuar,
      'nama_wilayah': profil.namaWilayah,

      // Data Kematian & Pemakaman
      'hari_meninggal': deathDate != null
          ? DukcapilConstants.hariIndonesia[deathDate.weekday - 1]
          : '-',
      'tgl_meninggal': tglMeninggalStr,
      'tanggal_meninggal': tglMeninggalStr,
      'jam_meninggal': (deathLog?.jamMeninggal?.isNotEmpty == true)
          ? deathLog!.jamMeninggal!
          : '-',
      'tempat_meninggal': (deathLog?.tempatMeninggal?.isNotEmpty == true)
          ? deathLog!.tempatMeninggal!
          : '-',
      'metode_pemakaman': (deathLog?.metodePemakaman?.isNotEmpty == true)
          ? deathLog!.metodePemakaman!
          : '-',
      'hari_pemakaman': burialDate != null
          ? DukcapilConstants.hariIndonesia[burialDate.weekday - 1]
          : '-',
      'tgl_pemakaman': tglPemakamanStr,
      'tanggal_pemakaman': tglPemakamanStr,
      'jam_pemakaman': (deathLog?.jamPemakaman?.isNotEmpty == true)
          ? deathLog!.jamPemakaman!
          : '-',
      'tempat_pemakaman': (deathLog?.tempatPemakaman?.isNotEmpty == true)
          ? deathLog!.tempatPemakaman!
          : '-',
    };

    for (final entry in customFields.entries) {
      map[entry.key.trim()] = entry.value;
    }
    return map;
  }
}
