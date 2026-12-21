import 'package:anduk/core/constants/dukcapil_constants.dart';
import 'package:anduk/core/database/app_database.dart';
import 'package:anduk/core/database/daos/warga_dao.dart';
import 'package:anduk/core/services/preferences_service.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('Relasi KK-Warga, Anak Kos tanpa KK, Scope Domisili vs KTP, dan FTS5', () async {
    const kkTetap = '3201150101000001';

    // 1. Kepala keluarga tetap (KTP setempat, Domisili)
    await db.wargaDao.insertWargaTransactional(
      kartuKeluarga: KartuKeluargaTableCompanion.insert(
        noKk: kkTetap,
        jenisKk: const Value(JenisKk.tetap),
        alamat: const Value('Jl. Melati No. 10'),
        rt: const Value('002'),
        rw: const Value('005'),
      ),
      warga: WargaTableCompanion.insert(
        nik: '3201151005800001',
        noKk: const Value(kkTetap),
        nama: 'Budi Santoso',
        jenisKelamin: 'Laki-laki',
        tanggalLahir: '1980-05-10',
        hubunganKeluarga: const Value('Kepala Keluarga'),
        statusKtp: const Value(StatusKtp.setempat),
        statusDomisili: const Value(StatusDomisili.domisili),
        jenisHunian: const Value(JenisHunian.tetap),
      ),
    );

    // 2. Anak merantau (KTP setempat, Non-Domisili)
    await db.wargaDao.insertWargaTransactional(
      warga: WargaTableCompanion.insert(
        nik: '3201151708020002',
        noKk: const Value(kkTetap),
        nama: 'Dian Santoso',
        jenisKelamin: 'Perempuan',
        tanggalLahir: '2002-08-17',
        hubunganKeluarga: const Value('Anak'),
        statusKtp: const Value(StatusKtp.setempat),
        statusDomisili: const Value(StatusDomisili.nonDomisili),
        jenisHunian: const Value(JenisHunian.tetap),
        alamatLuar: const Value('Jakarta Selatan'),
      ),
    );

    // 3. Anak kos individu tanpa KK (KTP luar, Domisili, Kos)
    await db.wargaDao.insertWargaTransactional(
      warga: WargaTableCompanion.insert(
        nik: '3301152004990003',
        noKk: const Value(null),
        nama: 'Raka Pratama',
        jenisKelamin: 'Laki-laki',
        tanggalLahir: '1999-04-20',
        statusKtp: const Value(StatusKtp.luar),
        statusDomisili: const Value(StatusDomisili.domisili),
        jenisHunian: const Value(JenisHunian.kos),
        domisiliAlamat: const Value('Kos Melati Kamar 3'),
        domisiliRt: const Value('002'),
        domisiliRw: const Value('005'),
        batasLapor: const Value('2026-12-01'),
      ),
      initialMutasiJenis: JenisMutasi.masuk,
      initialMutasiTanggal: '2026-12-05',
      initialMutasiAlamatTerkait: 'Purwokerto',
    );

    // Cek agregasi Domisili (Budi + Raka = 2) vs KTP Setempat (Budi + Dian = 2)
    final domSummary = await db.wargaDao
        .watchBerandaSummary(
          PopulationScope.domisili,
          now: DateTime(2026, 12, 12),
        )
        .first;
    expect(domSummary.totalScope, 2);
    expect(domSummary.totalKkTetap, 1);
    expect(domSummary.totalPendatangAktif, 1);
    expect(domSummary.totalRantauAktif, 1);
    expect(domSummary.mutasiMasukBulanIni, 1);
    expect(domSummary.batasLaporLewatCount, 1);

    final ktpSummary = await db.wargaDao
        .watchBerandaSummary(
          PopulationScope.ktp,
          now: DateTime(2026, 12, 12),
        )
        .first;
    expect(ktpSummary.totalScope, 2);
    expect(ktpSummary.lakiLaki, 1);
    expect(ktpSummary.perempuan, 1);

    // Cek FTS5 Search & Resolusi Alamat Efektif untuk anak kos tanpa KK
    final ftsResults = await db.wargaDao
        .watchWargaList(
          preset: WargaPresetFilter.domisili,
          searchQuery: 'Raka',
        )
        .first;
    expect(ftsResults.length, 1);
    expect(ftsResults.first.alamatEfektif, 'Kos Melati Kamar 3');
    expect(ftsResults.first.exceptionBadge, 'Kos');

    // Cek ON UPDATE CASCADE nomor KK
    const kkBaru = '3201150101009999';
    await db.kkDao.updateNoKkCascade(oldNoKk: kkTetap, newNoKk: kkBaru);
    final budiUpdated = await db.wargaDao.findByNik('3201151005800001');
    expect(budiUpdated!.noKk, kkBaru);
  });

  test('Suksesi Kepala Keluarga, Undo Mutasi via snapshot_sebelum, dan Pecah KK', () async {
    const kkNo = '3201150202000001';

    final kepalaId = await db.wargaDao.insertWargaTransactional(
      kartuKeluarga: KartuKeluargaTableCompanion.insert(
        noKk: kkNo,
        alamat: const Value('Jl. Kenanga No. 5'),
        rt: const Value('001'),
        rw: const Value('003'),
      ),
      warga: WargaTableCompanion.insert(
        nik: '3201150101700001',
        noKk: const Value(kkNo),
        nama: 'Hendra Wijaya',
        jenisKelamin: 'Laki-laki',
        tanggalLahir: '1970-01-01',
        hubunganKeluarga: const Value('Kepala Keluarga'),
      ),
    );

    final istriId = await db.wargaDao.insertWargaTransactional(
      warga: WargaTableCompanion.insert(
        nik: '3201154505750002',
        noKk: const Value(kkNo),
        nama: 'Siti Aminah',
        jenisKelamin: 'Perempuan',
        tanggalLahir: '1975-05-05',
        hubunganKeluarga: const Value('Istri'),
      ),
    );

    final anakId = await db.wargaDao.insertWargaTransactional(
      warga: WargaTableCompanion.insert(
        nik: '3201151203000003',
        noKk: const Value(kkNo),
        nama: 'Fajar Wijaya',
        jenisKelamin: 'Laki-laki',
        tanggalLahir: '2000-03-12',
        hubunganKeluarga: const Value('Anak'),
      ),
    );

    // Kepala keluarga wafat -> harus memicu Suksesi Kepala Keluarga!
    final mutasiRes = await db.mutasiDao.catatMutasiWarga(
      wargaId: kepalaId,
      jenisMutasi: JenisMutasi.meninggal,
      tanggalMutasi: '2026-12-10',
      tempatMeninggal: 'RSUD',
      tempatPemakaman: 'TPU Sukamaju',
    );
    expect(mutasiRes.needsNewHeadOfFamily, isTrue);
    expect(mutasiRes.candidateNewHeads.length, 2);

    // Undo mutasi -> status Hendra kembali aktif & domisili
    final undone = await db.mutasiDao.undoLastMutasi(kepalaId);
    expect(undone, isTrue);
    final hendraRestored = await db.wargaDao.findById(kepalaId);
    expect(hendraRestored!.statusAktif, StatusAktif.aktif);
    expect(hendraRestored.statusDomisili, StatusDomisili.domisili);

    // Pecah KK: Fajar pindah ke KK baru sebagai Kepala Keluarga
    const kkAnak = '3201150909260001';
    await db.kkDao.pecahKk(
      memberIds: [anakId],
      newHeadWargaId: anakId,
      newKk: KartuKeluargaTableCompanion.insert(
        noKk: kkAnak,
        alamat: const Value('Jl. Anggrek No. 8'),
        rt: const Value('001'),
        rw: const Value('003'),
      ),
    );

    final fajarUpdated = await db.wargaDao.findById(anakId);
    expect(fajarUpdated!.noKk, kkAnak);
    expect(fajarUpdated.hubunganKeluarga, 'Kepala Keluarga');

    // Pindah 1 KK pada KK asal -> Hendra & Siti keduanya pindah
    final movedCount = await db.mutasiDao.mutasiPindahSatuKk(
      noKk: kkNo,
      tanggalMutasi: '2026-12-11',
      alamatTujuan: 'Bandung',
    );
    expect(movedCount, 2);
    final sitiUpdated = await db.wargaDao.findById(istriId);
    expect(sitiUpdated!.statusAktif, StatusAktif.pindah);
  });

  test('TagDao bulk add mempertahankan tag lama & bulk remove tepat sasaran', () async {
    final w1 = await db.wargaDao.insertWargaTransactional(
      warga: WargaTableCompanion.insert(
        nik: '3201150101800011',
        nama: 'Warga Satu',
        jenisKelamin: 'Laki-laki',
        tanggalLahir: '1980-01-01',
      ),
    );
    final w2 = await db.wargaDao.insertWargaTransactional(
      warga: WargaTableCompanion.insert(
        nik: '3201150101800012',
        nama: 'Warga Dua',
        jenisKelamin: 'Perempuan',
        tanggalLahir: '1985-02-02',
      ),
    );

    final tLama = await db.tagDao.createTag(
      nama: 'Lama',
      warna: '#4C6E58',
      scope: TagScope.warga,
    );
    final tBlt = await db.tagDao.createTag(
      nama: 'BLT',
      warna: '#B85D43',
      scope: TagScope.warga,
    );
    final tRapat = await db.tagDao.createTag(
      nama: 'Rapat',
      warna: '#42687C',
      scope: TagScope.warga,
    );

    // Warga 1 sudah punya tag 'Lama'
    await db.tagDao.setTagsForWarga(w1, [tLama]);

    // Tambah massal BLT & Rapat ke w1 dan w2 (plus duplikat id untuk uji idempotency)
    await db.tagDao.addTagsToWargaBulk([w1, w2, w1], [tBlt, tRapat, tBlt]);

    final w1AfterAdd = await db.tagDao.watchTagsForWarga(w1).first;
    final w2AfterAdd = await db.tagDao.watchTagsForWarga(w2).first;
    expect(w1AfterAdd.map((e) => e.id).toSet(), {tLama, tBlt, tRapat});
    expect(w2AfterAdd.map((e) => e.id).toSet(), {tBlt, tRapat});

    // Lepas massal hanya tag 'BLT' dari w1 (w2 tidak terpengaruh)
    final removed = await db.tagDao.removeTagsFromWargaBulk([w1], [tBlt]);
    expect(removed, 1);

    final w1AfterRemove = await db.tagDao.watchTagsForWarga(w1).first;
    final w2AfterRemove = await db.tagDao.watchTagsForWarga(w2).first;
    expect(w1AfterRemove.map((e) => e.id).toSet(), {tLama, tRapat});
    expect(w2AfterRemove.map((e) => e.id).toSet(), {tBlt, tRapat});
  });
}
