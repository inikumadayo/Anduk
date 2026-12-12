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
/// dan `{custom1..N}` selalu tersuntik dengan utuh.
class DocxTemplateService {
  DocxTemplateService._();

  static final RegExp _placeholderRegex = RegExp(r'\{([<>]{0,2}[a-zA-Z0-9_]+)\}');

  /// Memindai seluruh placeholder `{...}` unik yang terdapat di `word/document.xml`.
  static Future<List<String>> scanPlaceholders(Uint8List docxBytes) {
    return Isolate.run(() {
      final archive = ZipDecoder().decodeBytes(docxBytes);
      final docFile = archive.findFile('word/document.xml');
      if (docFile == null) {
        throw const FormatException(
          'File bukan template .docx yang valid (word/document.xml tidak ditemukan).',
        );
      }

      final xmlStr = utf8.decode(docFile.content as List<int>);
      final doc = XmlDocument.parse(xmlStr);
      final found = <String>{};

      for (final para in doc.findAllElements('w:p')) {
        final fullText =
            para.findAllElements('w:t').map((e) => e.innerText).join();
        for (final match in _placeholderRegex.allMatches(fullText)) {
          final rawKey = match.group(1) ?? '';
          final cleaned = rawKey.replaceFirst(RegExp(r'^[<>]+'), '');
          if (cleaned.isNotEmpty) found.add(cleaned);
        }
      }

      return found.toList()..sort();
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

        if (file.name == 'word/document.xml' ||
            file.name.startsWith('word/header') && file.name.endsWith('.xml') ||
            file.name.startsWith('word/footer') && file.name.endsWith('.xml')) {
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
      for (final e in values.entries) e.key.toLowerCase(): e.value,
    };

    for (final para in doc.findAllElements('w:p')) {
      final textNodes = para.findAllElements('w:t').toList();
      if (textNodes.isEmpty) continue;

      final combined = textNodes.map((n) => n.innerText).join();
      if (!combined.contains('{')) continue;

      String? desiredAlign;
      final replaced = combined.replaceAllMapped(_placeholderRegex, (m) {
        final token = m.group(1) ?? '';
        var key = token;
        if (token.startsWith('<>')) {
          desiredAlign = 'center';
          key = token.substring(2);
        } else if (token.startsWith('<')) {
          desiredAlign = 'left';
          key = token.substring(1);
        } else if (token.startsWith('>')) {
          desiredAlign = 'right';
          key = token.substring(1);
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

  /// Membangun peta placeholder lengkap dari profil warga, wilayah, nomor surat, dan field kustom.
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
    final age = AgeCalculator.calculateFromIso(w.tanggalLahir);
    final hariIni = DukcapilConstants.hariIndonesia[ref.weekday - 1];
    final tglHariIni = DataNormalizer.formatDateId(DataNormalizer.toIsoDate(ref));

    // Ambil data kematian bila ada pada riwayat mutasi
    final deathLog = detail.mutasiHistory
        .where((m) => m.jenisMutasi == JenisMutasi.meninggal)
        .firstOrNull;
    final deathDate =
        deathLog != null ? DateTime.tryParse(deathLog.tanggalMutasi) : null;

    final map = <String, String>{
      'nomor_surat': nomorSurat,
      'no_surat': nomorSurat,
      'keperluan': keperluan,
      'nama': w.nama,
      'nik': w.nik,
      'no_kk': w.noKk ?? '-',
      'jenis_kelamin': w.jenisKelamin,
      'tempat_lahir': w.tempatLahir,
      'tanggal_lahir': DataNormalizer.formatDateId(w.tanggalLahir),
      'tgl_lahir': DataNormalizer.formatDateId(w.tanggalLahir),
      'ttl': '${w.tempatLahir}, ${DataNormalizer.formatDateId(w.tanggalLahir)}',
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
      'alamat': detail.alamatEfektif,
      'rt': detail.rtEfektif.isNotEmpty ? detail.rtEfektif : profil.defaultRt,
      'rw': detail.rwEfektif.isNotEmpty ? detail.rwEfektif : profil.defaultRw,
      'kelurahan': detail.kelurahanEfektif.isNotEmpty
          ? detail.kelurahanEfektif
          : profil.defaultKelurahan,
      'kecamatan': detail.kecamatanEfektif.isNotEmpty
          ? detail.kecamatanEfektif
          : profil.defaultKecamatan,
      'kabupaten': detail.kabupatenEfektif.isNotEmpty
          ? detail.kabupatenEfektif
          : profil.defaultKabupaten,
      'provinsi': detail.provinsiEfektif.isNotEmpty
          ? detail.provinsiEfektif
          : profil.defaultProvinsi,
      'alamat_luar': w.alamatLuar,
      'nama_wilayah': profil.namaWilayah,
      'hari_ini': hariIni,
      'tgl_hari_ini': tglHariIni,
      'tanggal_surat': tglHariIni,
      'hari_meninggal': deathDate != null
          ? DukcapilConstants.hariIndonesia[deathDate.weekday - 1]
          : '-',
      'tgl_meninggal': deathLog != null
          ? DataNormalizer.formatDateId(deathLog.tanggalMutasi)
          : '-',
      'jam_meninggal': deathLog?.jamMeninggal ?? '-',
      'tempat_meninggal': deathLog?.tempatMeninggal ?? '-',
      'metode_pemakaman': deathLog?.metodePemakaman ?? '-',
      'tgl_pemakaman': deathLog?.tanggalPemakaman != null
          ? DataNormalizer.formatDateId(deathLog!.tanggalPemakaman)
          : '-',
      'jam_pemakaman': deathLog?.jamPemakaman ?? '-',
      'tempat_pemakaman': deathLog?.tempatPemakaman ?? '-',
    };

    for (final entry in customFields.entries) {
      map[entry.key] = entry.value;
    }
    return map;
  }
}
