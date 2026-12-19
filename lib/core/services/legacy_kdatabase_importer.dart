import 'dart:convert';

import 'package:drift/drift.dart';

import '../constants/dukcapil_constants.dart';
import '../database/app_database.dart';
import '../models/pbb_models.dart';
import '../utils/data_normalizer.dart';
import '../utils/nik_parser.dart';
import '../utils/nop_formatter.dart';

class LegacyImportResult {
  const LegacyImportResult({
    required this.kkImported,
    required this.wargaImported,
    required this.mutasiImported,
    required this.tagsImported,
    required this.skippedCount,
    this.pbbImported = 0,
    this.pbbSkipped = 0,
  });

  final int kkImported;
  final int wargaImported;
  final int mutasiImported;
  final int tagsImported;
  final int skippedCount;
  final int pbbImported;
  final int pbbSkipped;
}

/// Utilitas tambahan sementara untuk migrasi satu arah dari file backup `.json`
/// aplikasi React Native lama (`K-Database`), termasuk data `surat_pajak` (PBB).
class LegacyKDatabaseImporter {
  LegacyKDatabaseImporter._();

  static Future<LegacyImportResult> importJsonString({
    required AppDatabase db,
    required String jsonContent,
    int? targetPbbYear,
  }) async {
    final decoded = jsonDecode(jsonContent);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Format JSON backup K-Database tidak valid.');
    }

    // Dukung struktur root `{data: {...}}` maupun struktur datar `{warga: [...]}`
    final root = (decoded['data'] is Map<String, dynamic>)
        ? decoded['data'] as Map<String, dynamic>
        : decoded;

    final rawWargaList = _extractList(root, ['warga', 'residents', 'penduduk']);
    final rawTagsList = _extractList(root, ['tags', 'master_tags']);
    final rawPajakList = _extractList(root, [
      'surat_pajak',
      'suratPajak',
      'pajak',
      'pbb',
    ]);

    var kkCount = 0;
    var wargaCount = 0;
    var mutasiCount = 0;
    var tagsCount = 0;
    var skippedCount = 0;
    var pbbImported = 0;
    var pbbSkipped = 0;
    final pbbYear = targetPbbYear ?? DateTime.now().year;

    await db.transaction(() async {
      final tagIdByOldKey = <String, int>{};

      // 1. Impor master tags (abaikan tag khusus pajak bila ada)
      for (final t in rawTagsList) {
        final nama = _str(t, ['nama', 'name', 'label']).trim();
        if (nama.isEmpty) continue;
        final scopeRaw = _str(t, ['scope', 'type']).toLowerCase();
        if (scopeRaw.contains('pajak') || scopeRaw.contains('pbb')) continue;
        final scope = scopeRaw == 'kk' ? TagScope.kk : TagScope.warga;
        final warna = _str(t, ['warna', 'color']).trim();

        final existing = await (db.select(db.tagsTable)
              ..where((row) => row.nama.equals(nama) & row.scope.equals(scope)))
            .getSingleOrNull();

        final tagId = existing?.id ??
            await db.tagDao.createTag(
              nama: nama,
              warna: warna.startsWith('#') ? warna : '#B85D43',
              scope: scope,
            );

        final oldId = t['id']?.toString();
        if (oldId != null) tagIdByOldKey[oldId] = tagId;
        tagIdByOldKey[nama.toLowerCase()] = tagId;
        if (existing == null) tagsCount++;
      }

      final createdKks = <String>{};

      // 2. Impor warga + ekstraksi Kartu Keluarga + riwayat mutasi (pindah/meninggal)
      for (final w in rawWargaList) {
        final nik = DataNormalizer.cleanDigits16(_str(w, ['nik']));
        final nama = DataNormalizer.toTitleCase(_str(w, ['nama', 'name']));
        if (nik.length != 16 || nama.isEmpty) {
          skippedCount++;
          continue;
        }

        // Skip bila NIK sudah ada di database
        final dup = await db.wargaDao.findByNik(nik);
        if (dup != null) {
          skippedCount++;
          continue;
        }

        final noKkRaw = DataNormalizer.cleanDigits16(
          _str(w, ['no_kk', 'noKk', 'kk']),
        );
        final noKk = noKkRaw.length == 16 ? noKkRaw : null;

        final rt = DataNormalizer.normalizeRtRw(_str(w, ['rt']));
        final rw = DataNormalizer.normalizeRtRw(_str(w, ['rw']));
        final alamat = _str(w, ['alamat', 'address']).trim();

        if (noKk != null && !createdKks.contains(noKk)) {
          final existingKk = await db.kkDao.findByNoKk(noKk);
          if (existingKk == null) {
            await db.kkDao.upsertKk(
              KartuKeluargaTableCompanion.insert(
                noKk: noKk,
                alamat: Value(alamat),
                rt: Value(rt),
                rw: Value(rw),
                kelurahan: Value(_str(w, ['kelurahan', 'desa']).trim()),
                kecamatan: Value(_str(w, ['kecamatan']).trim()),
                kabupaten: Value(_str(w, ['kabupaten', 'kota']).trim()),
                provinsi: Value(_str(w, ['provinsi']).trim()),
              ),
            );
            kkCount++;
          }
          createdKks.add(noKk);
        }

        final nikParsed = NikParser.tryParse(nik);
        var jk = DataNormalizer.normalizeGender(
          _str(w, ['jenis_kelamin', 'jenisKelamin', 'gender']),
        );
        if (jk.isEmpty) jk = nikParsed?.jenisKelamin ?? 'Laki-laki';

        var tglLahir = _normalizeDate(
          _str(w, ['tanggal_lahir', 'tanggalLahir', 'tgl_lahir']),
        );
        tglLahir ??= nikParsed != null
            ? DataNormalizer.toIsoDate(nikParsed.birthDate)
            : '1990-01-01';

        final statusRaw = _str(
          w,
          ['status', 'status_warga', 'status_aktif', 'statusAktif'],
        ).toLowerCase();
        final isMeninggal = statusRaw.contains('meninggal') ||
            statusRaw.contains('wafat') ||
            w['is_meninggal'] == true ||
            _str(w, ['tanggal_meninggal', 'tgl_meninggal']).isNotEmpty;
        final isPindah = !isMeninggal &&
            (statusRaw.contains('pindah') || w['is_pindah'] == true);

        final statusAktif = isMeninggal
            ? StatusAktif.meninggal
            : (isPindah ? StatusAktif.pindah : StatusAktif.aktif);
        final statusDomisili = statusAktif == StatusAktif.aktif
            ? StatusDomisili.domisili
            : StatusDomisili.nonDomisili;

        final insertedId = await db.into(db.wargaTable).insert(
              WargaTableCompanion.insert(
                nik: nik,
                noKk: Value(noKk),
                nama: nama,
                jenisKelamin: jk,
                tempatLahir: Value(
                  DataNormalizer.toTitleCase(
                    _str(w, ['tempat_lahir', 'tempatLahir']),
                  ),
                ),
                tanggalLahir: tglLahir,
                golonganDarah: Value(
                  _str(w, ['golongan_darah', 'golDarah']).isEmpty
                      ? 'Tidak Tahu'
                      : _str(w, ['golongan_darah', 'golDarah']),
                ),
                agama: Value(
                  _str(w, ['agama']).isEmpty ? 'Islam' : _str(w, ['agama']),
                ),
                statusPerkawinan: Value(
                  DataNormalizer.normalizeStatusPerkawinan(
                    _str(w, ['status_perkawinan', 'statusPerkawinan']),
                  ),
                ),
                hubunganKeluarga: Value(
                  _str(w, ['hubungan_keluarga', 'hubunganKeluarga', 'shdk'])
                          .isEmpty
                      ? 'Lainnya'
                      : _str(
                          w,
                          ['hubungan_keluarga', 'hubunganKeluarga', 'shdk'],
                        ),
                ),
                pendidikan: Value(
                  DataNormalizer.normalizePendidikan(_str(w, ['pendidikan'])),
                ),
                pekerjaan: Value(
                  DataNormalizer.toTitleCase(_str(w, ['pekerjaan'])),
                ),
                kewarganegaraan: Value(
                  _str(w, ['kewarganegaraan']).toUpperCase() == 'WNA'
                      ? 'WNA'
                      : 'WNI',
                ),
                noTelepon: Value(
                  _str(w, ['no_telepon', 'noTelepon', 'telepon', 'no_hp']),
                ),
                namaAyah: Value(
                  DataNormalizer.toTitleCase(_str(w, ['nama_ayah', 'namaAyah'])),
                ),
                namaIbu: Value(
                  DataNormalizer.toTitleCase(_str(w, ['nama_ibu', 'namaIbu'])),
                ),
                statusKtp: const Value(StatusKtp.setempat),
                statusDomisili: Value(statusDomisili),
                jenisHunian: const Value(JenisHunian.tetap),
                statusAktif: Value(statusAktif),
                domisiliAlamat: Value(noKk == null ? alamat : ''),
                domisiliRt: Value(noKk == null ? rt : ''),
                domisiliRw: Value(noKk == null ? rw : ''),
              ),
            );
        wargaCount++;

        // Catat log mutasi untuk warga pindah / meninggal dari aplikasi lama
        if (isMeninggal || isPindah) {
          final tglMutasi = _normalizeDate(
                _str(
                  w,
                  isMeninggal
                      ? ['tanggal_meninggal', 'tgl_meninggal', 'updated_at']
                      : ['tanggal_pindah', 'tgl_pindah', 'updated_at'],
                ),
              ) ??
              DataNormalizer.toIsoDate(DateTime.now());

          await db.into(db.logMutasiTable).insert(
                LogMutasiTableCompanion.insert(
                  wargaId: insertedId,
                  jenisMutasi: isMeninggal
                      ? JenisMutasi.meninggal
                      : JenisMutasi.pindahKeluar,
                  tanggalMutasi: tglMutasi,
                  alamatTerkait: Value(
                    _str(w, ['alamat_pindah', 'tujuan_pindah']),
                  ),
                  keterangan: const Value('Migrasi dari backup K-Database lama'),
                  jamMeninggal: Value(
                    _nullIfEmpty(_str(w, ['jam_meninggal', 'jamMeninggal'])),
                  ),
                  tempatMeninggal: Value(
                    _nullIfEmpty(
                      _str(w, ['tempat_meninggal', 'tempatMeninggal']),
                    ),
                  ),
                  metodePemakaman: Value(
                    _nullIfEmpty(
                      _str(w, ['metode_pemakaman', 'metodePemakaman']),
                    ),
                  ),
                  tanggalPemakaman: Value(
                    _normalizeDate(
                      _str(w, ['tanggal_pemakaman', 'tgl_pemakaman', 'tanggalPemakaman']),
                    ),
                  ),
                  jamPemakaman: Value(
                    _nullIfEmpty(
                      _str(w, ['jam_pemakaman', 'jamPemakaman']),
                    ),
                  ),
                  tempatPemakaman: Value(
                    _nullIfEmpty(
                      _str(w, ['tempat_pemakaman', 'tempatPemakaman']),
                    ),
                  ),
                  snapshotSebelum: const Value('{}'),
                ),
              );
          mutasiCount++;
        }

        // Hubungkan tag bila tersimpan pada record warga
        final rawMemberTags = w['tags'];
        if (rawMemberTags is List) {
          final mappedIds = <int>[];
          for (final item in rawMemberTags) {
            final key = item is Map
                ? (item['id']?.toString() ??
                    item['nama']?.toString().toLowerCase() ??
                    '')
                : item.toString().toLowerCase();
            final foundId = tagIdByOldKey[key];
            if (foundId != null) mappedIds.add(foundId);
          }
          if (mappedIds.isNotEmpty) {
            await db.tagDao.setTagsForWarga(insertedId, mappedIds);
          }
        }
      }

      // 3. Impor data `surat_pajak` (PBB) lama ke `objek_pbb` + `sppt_tahunan`
      if (rawPajakList.isNotEmpty) {
        // Bangun indeks nama warga aktif untuk tautan otomatis yang aman (hanya bila unik)
        final aktifWarga = await (db.select(db.wargaTable)
              ..where((w) => w.statusAktif.equals(StatusAktif.aktif)))
            .get();
        final uniqueWargaByName = <String, int?>{};
        for (final w in aktifWarga) {
          final key = w.nama.trim().toLowerCase();
          if (key.isEmpty) continue;
          if (!uniqueWargaByName.containsKey(key)) {
            uniqueWargaByName[key] = w.id;
          } else {
            // Nama ganda: tandai null agar tidak salah menautkan
            uniqueWargaByName[key] = null;
          }
        }

        final todayIso = DataNormalizer.toIsoDate(DateTime.now());

        for (final p in rawPajakList) {
          final cleanNop = NopFormatter.clean(_str(p, ['nop']));
          if (cleanNop.length != 18) {
            pbbSkipped++;
            continue;
          }

          final existingObj = await db.pbbDao.findObjekByNop(cleanNop);
          if (existingObj != null) {
            pbbSkipped++;
            continue;
          }

          final namaPemilik = DataNormalizer.toTitleCase(
            _str(p, ['nama_pemilik', 'namaPemilik', 'pemilik']),
          );
          final namaPenerima = DataNormalizer.toTitleCase(
            _str(p, ['nama_penerima', 'namaPenerima', 'penerima']),
          );
          final pemilikWargaId = namaPemilik.isEmpty
              ? null
              : uniqueWargaByName[namaPemilik.toLowerCase()];
          final penerimaWargaId = namaPenerima.isEmpty
              ? null
              : uniqueWargaByName[namaPenerima.toLowerCase()];

          final alamatObjek = _str(
            p,
            ['alamat_objek_pajak', 'alamatObjekPajak', 'alamat_objek', 'alamat'],
          );
          final rt = DataNormalizer.normalizeRtRw(
            _str(p, ['rt', 'rt_objek']),
          );
          final rw = DataNormalizer.normalizeRtRw(
            _str(p, ['rw', 'rw_objek']),
          );
          final luasTanah = _num(p, ['luas_tanah', 'luasTanah']);
          final luasBangunan = _num(p, ['luas_bangunan', 'luasBangunan']);
          final jenisTanah = NopFormatter.normalizeJenisTanah(
            _str(p, ['status', 'jenis_tanah', 'jenisTanah']),
          );
          final penjelas = _str(p, ['penjelas', 'catatan', 'keterangan']);

          final rawDibagikan = p['is_dibagikan'] ?? p['isDibagikan'];
          final isDibagikan = rawDibagikan == true ||
              rawDibagikan == 1 ||
              rawDibagikan?.toString().trim() == '1' ||
              rawDibagikan?.toString().toLowerCase() == 'true';

          final objekId = await db.into(db.objekPbbTable).insert(
                ObjekPbbTableCompanion.insert(
                  nop: cleanNop,
                  nib: Value(_str(p, ['nib'])),
                  alamatObjek: Value(alamatObjek),
                  rt: Value(rt),
                  rw: Value(rw),
                  luasTanah: Value(luasTanah),
                  luasBangunan: Value(luasBangunan),
                  jenisTanah: Value(jenisTanah),
                  pemilikWargaId: Value(pemilikWargaId),
                  namaPemilik: Value(namaPemilik),
                  alamatPemilik: Value(
                    _str(p, ['alamat_pemilik', 'alamatPemilik']),
                  ),
                  penerimaWargaId: Value(penerimaWargaId),
                  namaPenerima: Value(namaPenerima),
                  alamatPenerima: Value(
                    _str(p, ['alamat_penerima', 'alamatPenerima']),
                  ),
                  noTeleponPenerima: Value(
                    DataNormalizer.normalizePhone(
                      _str(p, ['no_telepon_penerima', 'no_hp', 'telepon']),
                    ),
                  ),
                  statusObjek: const Value('aktif'),
                  catatan: Value(penjelas),
                ),
              );

          await db.into(db.spptTahunanTable).insert(
                SpptTahunanTableCompanion.insert(
                  objekId: objekId,
                  tahunPajak: pbbYear,
                  statusDistribusi: Value(
                    isDibagikan
                        ? PbbStatusDistribusi.dibagikan.dbValue
                        : PbbStatusDistribusi.belum.dbValue,
                  ),
                  tanggalDibagikan: Value(isDibagikan ? todayIso : null),
                  keterangan: Value(penjelas),
                ),
                mode: InsertMode.insertOrIgnore,
              );
          pbbImported++;
        }
      }
    });

    return LegacyImportResult(
      kkImported: kkCount,
      wargaImported: wargaCount,
      mutasiImported: mutasiCount,
      tagsImported: tagsCount,
      skippedCount: skippedCount,
      pbbImported: pbbImported,
      pbbSkipped: pbbSkipped,
    );
  }

  static List<Map<String, dynamic>> _extractList(
    Map<String, dynamic> map,
    List<String> keys,
  ) {
    for (final k in keys) {
      final v = map[k];
      if (v is List) {
        return v.whereType<Map<String, dynamic>>().toList();
      }
    }
    return const [];
  }

  static String _str(Map<String, dynamic> map, List<String> keys) {
    for (final k in keys) {
      final v = map[k];
      if (v != null && v.toString().trim().isNotEmpty) {
        return v.toString().trim();
      }
    }
    return '';
  }

  static String? _nullIfEmpty(String s) => s.trim().isEmpty ? null : s.trim();

  static double _num(Map<String, dynamic> map, List<String> keys) {
    for (final k in keys) {
      final v = map[k];
      if (v is num) return v.toDouble();
      if (v != null) {
        final parsed = double.tryParse(v.toString().replaceAll(',', '.').trim());
        if (parsed != null) return parsed;
      }
    }
    return 0;
  }

  static String? _normalizeDate(String raw) {
    final s = raw.trim();
    if (s.isEmpty) return null;
    final dt = DateTime.tryParse(s);
    if (dt != null) return DataNormalizer.toIsoDate(dt);
    final m = RegExp(r'^(\d{1,2})[\/\-](\d{1,2})[\/\-](\d{4})$').firstMatch(s);
    if (m != null) {
      final d = int.tryParse(m.group(1)!);
      final mo = int.tryParse(m.group(2)!);
      final y = int.tryParse(m.group(3)!);
      if (d != null && mo != null && y != null) {
        return DataNormalizer.toIsoDate(DateTime(y, mo, d));
      }
    }
    return null;
  }
}
