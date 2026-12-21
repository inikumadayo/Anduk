import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:cryptography/cryptography.dart';
import 'package:drift/drift.dart' show Value;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../database/app_database.dart';
import '../models/warga_filter_spec.dart';
import '../utils/age_calculator.dart';
import 'preferences_service.dart';

/// Ringkasan hasil restore file backup `.anduk`.
class AndukRestoreSummary {
  const AndukRestoreSummary({
    required this.kkCount,
    required this.wargaCount,
    required this.mutasiCount,
    required this.tagCount,
    required this.templateCount,
    required this.suratCount,
    this.pbbObjekCount = 0,
    this.pbbSpptCount = 0,
  });

  final int kkCount;
  final int wargaCount;
  final int mutasiCount;
  final int tagCount;
  final int templateCount;
  final int suratCount;
  final int pbbObjekCount;
  final int pbbSpptCount;
}

/// Layanan Backup & Restore bundel terenkripsi `.anduk` (ZIP + AES-256-GCM + PBKDF2 100k iterasi)
/// serta Auto-Snapshot Safety Net sebelum operasi timpa data.
class AndukArchiveService {
  AndukArchiveService._();

  static final List<int> _magicBytes = utf8.encode('ANDUKENC');
  static const int _formatVersion = 1;
  static const int _saltLength = 16;
  static const int _nonceLength = 12;
  static const int _macLength = 16;
  static const int _pbkdf2Iterations = 100000;

  /// Enkripsi payload bytes dengan AES-256-GCM berbasis password (PBKDF2-HMAC-SHA256).
  static Future<Uint8List> encryptBytes({
    required Uint8List plainBytes,
    required String password,
    int iterations = _pbkdf2Iterations,
  }) async {
    final rng = Random.secure();
    final salt = List<int>.generate(_saltLength, (_) => rng.nextInt(256));
    final nonce = List<int>.generate(_nonceLength, (_) => rng.nextInt(256));

    final key = await _deriveKey(password, salt, iterations: iterations);
    final cipher = AesGcm.with256bits();
    final box = await cipher.encrypt(
      plainBytes,
      secretKey: key,
      nonce: nonce,
    );

    final out = BytesBuilder(copy: false)
      ..add(_magicBytes)
      ..add([_formatVersion])
      ..add(salt)
      ..add(nonce)
      ..add(box.cipherText)
      ..add(box.mac.bytes);
    return out.toBytes();
  }

  /// Dekripsi payload `.anduk` terenkripsi; melempar `FormatException` bila password salah / file korup.
  static Future<Uint8List> decryptBytes({
    required Uint8List encryptedBytes,
    required String password,
    int iterations = _pbkdf2Iterations,
  }) async {
    final minLength =
        _magicBytes.length + 1 + _saltLength + _nonceLength + _macLength;
    if (encryptedBytes.length < minLength) {
      throw const FormatException('File .anduk tidak lengkap atau korup.');
    }

    for (var i = 0; i < _magicBytes.length; i++) {
      if (encryptedBytes[i] != _magicBytes[i]) {
        throw const FormatException(
          'Format file tidak dikenali sebagai arsip terenkripsi .anduk.',
        );
      }
    }

    final version = encryptedBytes[_magicBytes.length];
    if (version != _formatVersion) {
      throw FormatException('Versi arsip .anduk tidak didukung (v$version).');
    }

    var offset = _magicBytes.length + 1;
    final salt = encryptedBytes.sublist(offset, offset + _saltLength);
    offset += _saltLength;
    final nonce = encryptedBytes.sublist(offset, offset + _nonceLength);
    offset += _nonceLength;

    final macStart = encryptedBytes.length - _macLength;
    final cipherText = encryptedBytes.sublist(offset, macStart);
    final macBytes = encryptedBytes.sublist(macStart);

    final key = await _deriveKey(password, salt, iterations: iterations);
    final cipher = AesGcm.with256bits();

    try {
      final plain = await cipher.decrypt(
        SecretBox(cipherText, nonce: nonce, mac: Mac(macBytes)),
        secretKey: key,
      );
      return Uint8List.fromList(plain);
    } on SecretBoxAuthenticationError {
      throw const FormatException(
        'Password backup salah atau file arsip telah berubah/korup.',
      );
    }
  }

  static Future<SecretKey> _deriveKey(
    String password,
    List<int> salt, {
    required int iterations,
  }) {
    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: iterations,
      bits: 256,
    );
    return pbkdf2.deriveKeyFromPassword(
      password: password,
      nonce: salt,
    );
  }

  /// Membuat bundel `.anduk` terenkripsi dari seluruh database, preferensi, dan template `.docx`.
  static Future<Uint8List> exportEncryptedBundle({
    required AppDatabase db,
    required PreferencesService prefs,
    required String password,
    int pbkdf2Iterations = _pbkdf2Iterations,
  }) async {
    final kkRows = await db.select(db.kartuKeluargaTable).get();
    final wargaRows = await db.select(db.wargaTable).get();
    final mutasiRows = await db.select(db.logMutasiTable).get();
    final tagRows = await db.select(db.tagsTable).get();
    final wargaTagRows = await db.select(db.wargaTagsTable).get();
    final kkTagRows = await db.select(db.kkTagsTable).get();
    final templateRows = await db.select(db.docxTemplatesTable).get();
    final suratRows = await db.select(db.logSuratTable).get();
    final objekPbbRows = await db.select(db.objekPbbTable).get();
    final spptTahunanRows = await db.select(db.spptTahunanTable).get();

    final archive = Archive();
    final templateArchiveMap = <int, String>{};

    for (final t in templateRows) {
      final f = File(t.filePath);
      if (await f.exists()) {
        final bytes = await f.readAsBytes();
        final entryName = 'templates/${t.id}_${p.basename(t.filePath)}';
        archive.addFile(ArchiveFile(entryName, bytes.length, bytes));
        templateArchiveMap[t.id] = entryName;
      }
    }

    final dataPayload = <String, dynamic>{
      'kartu_keluarga': kkRows.map((e) => e.toJson()).toList(),
      'warga': wargaRows.map((e) => e.toJson()).toList(),
      'log_mutasi': mutasiRows.map((e) => e.toJson()).toList(),
      'tags': tagRows.map((e) => e.toJson()).toList(),
      'warga_tags': wargaTagRows.map((e) => e.toJson()).toList(),
      'kk_tags': kkTagRows.map((e) => e.toJson()).toList(),
      'docx_templates': templateRows
          .map(
            (e) => {
              ...e.toJson(),
              'archiveEntry': templateArchiveMap[e.id] ?? '',
            },
          )
          .toList(),
      'log_surat': suratRows.map((e) => e.toJson()).toList(),
      'objek_pbb': objekPbbRows.map((e) => e.toJson()).toList(),
      'sppt_tahunan': spptTahunanRows.map((e) => e.toJson()).toList(),
    };

    final dataBytes = utf8.encode(jsonEncode(dataPayload));
    final dataHash = await Sha256().hash(dataBytes);
    final dataShaHex =
        dataHash.bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

    final settingsPayload = <String, dynamic>{
      'profilWilayah': prefs.loadProfilWilayah().toJson(),
      'ageCategories':
          prefs.loadAgeCategories().map((e) => e.toJson()).toList(),
      'savedPresets': prefs
          .loadCustomFilterPresets()
          .map((e) => e.toJson())
          .toList(),
      'githubRepo': prefs.loadGithubRepo(),
      'pbbModuleEnabled': prefs.loadPbbModuleEnabled(),
    };
    final settingsBytes = utf8.encode(jsonEncode(settingsPayload));

    final manifestPayload = <String, dynamic>{
      'app': 'Anduk',
      'schemaVersion': db.schemaVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'dataSha256': dataShaHex,
      'counts': {
        'kartu_keluarga': kkRows.length,
        'warga': wargaRows.length,
        'log_mutasi': mutasiRows.length,
        'tags': tagRows.length,
        'docx_templates': templateRows.length,
        'log_surat': suratRows.length,
        'objek_pbb': objekPbbRows.length,
        'sppt_tahunan': spptTahunanRows.length,
      },
    };
    final manifestBytes = utf8.encode(jsonEncode(manifestPayload));

    archive
      ..addFile(ArchiveFile('manifest.json', manifestBytes.length, manifestBytes))
      ..addFile(ArchiveFile('data.json', dataBytes.length, dataBytes))
      ..addFile(ArchiveFile('settings.json', settingsBytes.length, settingsBytes));

    final zipBytes = Uint8List.fromList(ZipEncoder().encode(archive) ?? const []);
    return encryptBytes(
      plainBytes: zipBytes,
      password: password,
      iterations: pbkdf2Iterations,
    );
  }

  /// Memulihkan bundel `.anduk` terenkripsi ke database aktif secara atomik.
  static Future<AndukRestoreSummary> restoreEncryptedBundle({
    required AppDatabase db,
    required PreferencesService prefs,
    required Uint8List encryptedBytes,
    required String password,
    Directory? templatesOutputDir,
    int pbkdf2Iterations = _pbkdf2Iterations,
  }) async {
    final zipBytes = await decryptBytes(
      encryptedBytes: encryptedBytes,
      password: password,
      iterations: pbkdf2Iterations,
    );

    final archive = ZipDecoder().decodeBytes(zipBytes);
    final manifestFile = archive.findFile('manifest.json');
    final dataFile = archive.findFile('data.json');
    if (manifestFile == null || dataFile == null) {
      throw const FormatException(
        'Struktur arsip .anduk tidak lengkap (manifest/data hilang).',
      );
    }

    final manifest =
        jsonDecode(utf8.decode(manifestFile.content as List<int>))
            as Map<String, dynamic>;
    final rawDataBytes = dataFile.content as List<int>;

    // Verifikasi checksum SHA-256 integritas data
    final expectedHash = manifest['dataSha256'] as String?;
    if (expectedHash != null && expectedHash.isNotEmpty) {
      final actual = await Sha256().hash(rawDataBytes);
      final actualHex =
          actual.bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
      if (actualHex != expectedHash) {
        throw const FormatException('Checksum integritas data.json tidak cocok.');
      }
    }

    final data =
        jsonDecode(utf8.decode(rawDataBytes)) as Map<String, dynamic>;

    // Ekstrak file template .docx bila ada
    Directory? tplDir = templatesOutputDir;
    if (tplDir == null) {
      try {
        final appDocs = await getApplicationDocumentsDirectory();
        tplDir = Directory(p.join(appDocs.path, 'templates'));
      } catch (_) {
        tplDir = null;
      }
    }
    if (tplDir != null && !await tplDir.exists()) {
      await tplDir.create(recursive: true);
    }

    final kkList = (data['kartu_keluarga'] as List? ?? const [])
        .cast<Map<String, dynamic>>();
    final wargaList =
        (data['warga'] as List? ?? const []).cast<Map<String, dynamic>>();
    final mutasiList =
        (data['log_mutasi'] as List? ?? const []).cast<Map<String, dynamic>>();
    final tagList =
        (data['tags'] as List? ?? const []).cast<Map<String, dynamic>>();
    final wargaTagList =
        (data['warga_tags'] as List? ?? const []).cast<Map<String, dynamic>>();
    final kkTagList =
        (data['kk_tags'] as List? ?? const []).cast<Map<String, dynamic>>();
    final templateList = (data['docx_templates'] as List? ?? const [])
        .cast<Map<String, dynamic>>();
    final suratList =
        (data['log_surat'] as List? ?? const []).cast<Map<String, dynamic>>();
    final objekPbbList =
        (data['objek_pbb'] as List? ?? const []).cast<Map<String, dynamic>>();
    final spptTahunanList = (data['sppt_tahunan'] as List? ?? const [])
        .cast<Map<String, dynamic>>();

    await db.transaction(() async {
      // Hapus data lama sesuai urutan dependensi FK
      await db.delete(db.spptTahunanTable).go();
      await db.delete(db.objekPbbTable).go();
      await db.delete(db.logSuratTable).go();
      await db.delete(db.docxTemplatesTable).go();
      await db.delete(db.wargaTagsTable).go();
      await db.delete(db.kkTagsTable).go();
      await db.delete(db.logMutasiTable).go();
      await db.delete(db.wargaTable).go();
      await db.delete(db.kartuKeluargaTable).go();
      await db.delete(db.tagsTable).go();

      for (final j in kkList) {
        await db
            .into(db.kartuKeluargaTable)
            .insert(KartuKeluargaRow.fromJson(j).toCompanion(true));
      }
      for (final j in wargaList) {
        await db
            .into(db.wargaTable)
            .insert(WargaRow.fromJson(j).toCompanion(true));
      }
      for (final j in mutasiList) {
        await db
            .into(db.logMutasiTable)
            .insert(LogMutasiRow.fromJson(j).toCompanion(true));
      }
      for (final j in tagList) {
        await db.into(db.tagsTable).insert(TagRow.fromJson(j).toCompanion(true));
      }
      for (final j in wargaTagList) {
        await db
            .into(db.wargaTagsTable)
            .insert(WargaTagRow.fromJson(j).toCompanion(true));
      }
      for (final j in kkTagList) {
        await db
            .into(db.kkTagsTable)
            .insert(KkTagRow.fromJson(j).toCompanion(true));
      }
      for (final j in templateList) {
        final row = DocxTemplateRow.fromJson(j);
        var restoredPath = row.filePath;
        final entryName = (j['archiveEntry'] as String?) ?? '';
        if (entryName.isNotEmpty && tplDir != null) {
          final entry = archive.findFile(entryName);
          if (entry != null) {
            final dest = File(p.join(tplDir.path, p.basename(entryName)));
            await dest.writeAsBytes(entry.content as List<int>, flush: true);
            restoredPath = dest.path;
          }
        }
        await db.into(db.docxTemplatesTable).insert(
              row.toCompanion(true).copyWith(filePath: Value(restoredPath)),
            );
      }
      for (final j in suratList) {
        await db
            .into(db.logSuratTable)
            .insert(LogSuratRow.fromJson(j).toCompanion(true));
      }
      for (final j in objekPbbList) {
        await db
            .into(db.objekPbbTable)
            .insert(ObjekPbbRow.fromJson(j).toCompanion(true));
      }
      for (final j in spptTahunanList) {
        await db
            .into(db.spptTahunanTable)
            .insert(SpptTahunanRow.fromJson(j).toCompanion(true));
      }
    });

    // Pulihkan settings.json bila tersedia
    final settingsFile = archive.findFile('settings.json');
    if (settingsFile != null) {
      final settings =
          jsonDecode(utf8.decode(settingsFile.content as List<int>))
              as Map<String, dynamic>;
      if (settings['profilWilayah'] is Map<String, dynamic>) {
        await prefs.saveProfilWilayah(
          ProfilWilayah.fromJson(
            settings['profilWilayah'] as Map<String, dynamic>,
          ),
        );
      }
      if (settings['ageCategories'] is List) {
        final cats = (settings['ageCategories'] as List)
            .whereType<Map<String, dynamic>>()
            .map(AgeCategoryDef.fromJson)
            .where((c) => c.key.isNotEmpty && c.label.isNotEmpty)
            .toList();
        if (cats.isNotEmpty) {
          await prefs.saveAgeCategories(cats);
        }
      }
      if (settings['savedPresets'] is List) {
        final presets = (settings['savedPresets'] as List)
            .whereType<Map<String, dynamic>>()
            .map(SavedFilterPreset.fromJson)
            .toList();
        await prefs.saveCustomFilterPresets(presets);
      }
      if (settings['githubRepo'] is String &&
          (settings['githubRepo'] as String).contains('/')) {
        await prefs.saveGithubRepo(settings['githubRepo'] as String);
      }
      if (settings['pbbModuleEnabled'] is bool) {
        await prefs.savePbbModuleEnabled(settings['pbbModuleEnabled'] as bool);
      }
    }

    return AndukRestoreSummary(
      kkCount: kkList.length,
      wargaCount: wargaList.length,
      mutasiCount: mutasiList.length,
      tagCount: tagList.length,
      templateCount: templateList.length,
      suratCount: suratList.length,
      pbbObjekCount: objekPbbList.length,
      pbbSpptCount: spptTahunanList.length,
    );
  }

  /// Menyimpan Auto-Snapshot lokal terenkripsi (menggunakan kunci Keystore perangkat)
  /// sebelum operasi timpa backup agar pengguna selalu punya Undo Safety Net.
  static Future<File> createAutoSnapshot({
    required AppDatabase db,
    required PreferencesService prefs,
    required String deviceKey,
  }) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final snapFile = File(p.join(docsDir.path, 'auto_snapshot_latest.anduk'));
    final encrypted = await exportEncryptedBundle(
      db: db,
      prefs: prefs,
      password: deviceKey,
      pbkdf2Iterations: 10000,
    );
    await snapFile.writeAsBytes(encrypted, flush: true);
    return snapFile;
  }

  static Future<bool> hasAutoSnapshot() async {
    final docsDir = await getApplicationDocumentsDirectory();
    return File(p.join(docsDir.path, 'auto_snapshot_latest.anduk')).exists();
  }

  static Future<AndukRestoreSummary> restoreAutoSnapshot({
    required AppDatabase db,
    required PreferencesService prefs,
    required String deviceKey,
  }) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final snapFile = File(p.join(docsDir.path, 'auto_snapshot_latest.anduk'));
    if (!await snapFile.exists()) {
      throw const FormatException('Belum ada Auto-Snapshot lokal tersimpan.');
    }
    final bytes = await snapFile.readAsBytes();
    return restoreEncryptedBundle(
      db: db,
      prefs: prefs,
      encryptedBytes: bytes,
      password: deviceKey,
      pbkdf2Iterations: 10000,
    );
  }
}
