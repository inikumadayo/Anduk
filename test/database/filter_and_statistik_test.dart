import 'package:anduk/core/constants/dukcapil_constants.dart';
import 'package:anduk/core/database/app_database.dart';
import 'package:anduk/core/database/daos/statistik_dao.dart';
import 'package:anduk/core/database/daos/warga_dao.dart';
import 'package:anduk/core/models/warga_filter_spec.dart';
import 'package:anduk/core/services/preferences_service.dart';
import 'package:anduk/core/utils/age_calculator.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  final refDate = DateTime(2026, 12, 12);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('Paritas 100% antara StatistikDao 7 Dimensi dan WargaDao SQL Filter Engine', () async {
    const kk1 = '3201150101000001';
    const kk2 = '3201150101000002';

    await db.kkDao.upsertKk(
      KartuKeluargaTableCompanion.insert(
        noKk: kk1,
        alamat: const Value('Jl. Melati No. 1'),
        rt: const Value('001'),
        rw: const Value('005'),
      ),
    );
    await db.kkDao.upsertKk(
      KartuKeluargaTableCompanion.insert(
        noKk: kk2,
        jenisKk: const Value(JenisKk.pendatang),
        alamat: const Value('Jl. Mawar No. 9'),
        rt: const Value('002'),
        rw: const Value('005'),
      ),
    );

    // Seed berbagai kelompok usia, gender, hunian, pendidikan, dan status domisili
    final ids = <int>[];
    Future<void> addWarga({
      required String nik,
      String? noKk,
      required String nama,
      required String jk,
      required String tglLahir,
      String ktp = StatusKtp.setempat,
      String domisili = StatusDomisili.domisili,
      String hunian = JenisHunian.tetap,
      String pendidikan = 'SLTA/Sederajat',
      String pekerjaan = 'Karyawan Swasta',
      String agama = 'Islam',
      String kawin = 'Kawin',
      String domRt = '',
      String domRw = '',
    }) async {
      final id = await db.wargaDao.insertWargaTransactional(
        warga: WargaTableCompanion.insert(
          nik: nik,
          noKk: Value(noKk),
          nama: nama,
          jenisKelamin: jk,
          tanggalLahir: tglLahir,
          statusKtp: Value(ktp),
          statusDomisili: Value(domisili),
          jenisHunian: Value(hunian),
          pendidikan: Value(pendidikan),
          pekerjaan: Value(pekerjaan),
          agama: Value(agama),
          statusPerkawinan: Value(kawin),
          domisiliRt: Value(domRt),
          domisiliRw: Value(domRw),
        ),
      );
      ids.add(id);
    }

    // 0: Balita (3 thn)
    await addWarga(
      nik: '3201150101230001',
      noKk: kk1,
      nama: 'Alya Balita',
      jk: 'Perempuan',
      tglLahir: '2023-05-10',
      pendidikan: 'Tidak/Belum Sekolah',
      kawin: 'Belum Kawin',
    );
    // 1: Remaja tepat 16 thn 11 bln 29 hr (belum Wajib KTP pada 2026-12-12)
    await addWarga(
      nik: '3201151312090002',
      noKk: kk1,
      nama: 'Bima Remaja',
      jk: 'Laki-laki',
      tglLahir: '2009-12-13',
      pendidikan: 'SLTP/Sederajat',
      kawin: 'Belum Kawin',
    );
    // 2: Tepat 17 tahun pada 2026-12-12 (Wajib KTP!)
    await addWarga(
      nik: '3201151212090003',
      noKk: kk1,
      nama: 'Citra Tujuhbelas',
      jk: 'Perempuan',
      tglLahir: '2009-12-12',
      pendidikan: 'SLTA/Sederajat',
      kawin: 'Belum Kawin',
    );
    // 3: Dewasa RT 002 Kontrak KTP Luar
    await addWarga(
      nik: '3301150505920004',
      noKk: kk2,
      nama: 'Dani Kontrak',
      jk: 'Laki-laki',
      tglLahir: '1992-05-05',
      ktp: StatusKtp.luar,
      hunian: JenisHunian.kontrak,
      pendidikan: 'Diploma IV/Strata I',
    );
    // 4: Lansia 65 thn (non-produktif)
    await addWarga(
      nik: '3201151001610005',
      noKk: kk1,
      nama: 'Eko Lansia',
      jk: 'Laki-laki',
      tglLahir: '1961-01-10',
      pendidikan: 'Tamat SD/Sederajat',
      pekerjaan: 'Pensiunan',
    );
    // 5: Lansia Risti 76 thn
    await addWarga(
      nik: '3201154101500006',
      noKk: kk1,
      nama: 'Fatimah Risti',
      jk: 'Perempuan',
      tglLahir: '1950-01-01',
      kawin: 'Cerai Mati',
    );
    // 6: Anak Kos individu tanpa KK (RT 002)
    await addWarga(
      nik: '3501151002010007',
      noKk: null,
      nama: 'Gilang Kos',
      jk: 'Laki-laki',
      tglLahir: '2001-02-10',
      ktp: StatusKtp.luar,
      hunian: JenisHunian.kos,
      domRt: '002',
      domRw: '005',
      kawin: 'Belum Kawin',
    );
    // 7: Warga KTP Setempat yang Merantau (Non-Domisili)
    await addWarga(
      nik: '3201151506980008',
      noKk: kk1,
      nama: 'Hana Rantau',
      jk: 'Perempuan',
      tglLahir: '1998-06-15',
      ktp: StatusKtp.setempat,
      domisili: StatusDomisili.nonDomisili,
    );

    // Tag Kustom untuk uji ATAU vs DAN serta Statistik Tag
    final tagBansos = await db.tagDao.createTag(
      nama: 'Bansos',
      warna: '#B85D43',
      scope: TagScope.warga,
    );
    final tagLansia = await db.tagDao.createTag(
      nama: 'Prioritas Lansia',
      warna: '#4C6E58',
      scope: TagScope.warga,
    );
    await db.tagDao.setTagsForWarga(ids[4], [tagBansos, tagLansia]);
    await db.tagDao.setTagsForWarga(ids[5], [tagLansia]);

    // Uji paritas penuh untuk kedua scope (Domisili & KTP)
    for (final mode in PopulationScope.values) {
      final scope = StatistikScope(populasiMode: mode, tahunMutasi: 2026);
      final stats = await db.statistikDao.getStatistikOverviewOnce(
        scope,
        now: refDate,
      );
      final baseSpec = scope.toBaseFilterSpec();

      // 1. Total jiwa
      expect(
        await db.wargaDao.countFilteredWargaOnce(baseSpec, now: refDate),
        stats.totalJiwa,
      );

      // 2. Wajib KTP (>= 17)
      expect(
        await db.wargaDao.countFilteredWargaOnce(
          baseSpec.copyWith(wajibKtpOnly: true),
          now: refDate,
        ),
        stats.wajibKtpCount,
      );

      // 3. Usia Produktif (15..64)
      expect(
        await db.wargaDao.countFilteredWargaOnce(
          baseSpec.copyWith(minAgeYears: 15, maxAgeYears: 64),
          now: refDate,
        ),
        stats.usiaProduktifCount,
      );

      // 4. Setiap bucket kategori usia (7 kategori)
      for (final bucket in stats.ageBuckets) {
        final filterCount = await db.wargaDao.countFilteredWargaOnce(
          baseSpec.copyWith(ageCategoryKey: bucket.category.key),
          now: refDate,
        );
        expect(
          filterCount,
          bucket.total,
          reason: 'Mismatch usia ${bucket.category.key} pada mode $mode',
        );
      }

      // 5. Setiap wilayah RT/RW
      for (final reg in stats.byWilayah) {
        final filterCount = await db.wargaDao.countFilteredWargaOnce(
          baseSpec.copyWith(rtList: {reg.rt}, rwList: {reg.rw}),
          now: refDate,
        );
        expect(filterCount, reg.total);
      }

      // 6. Setiap jenis hunian & pendidikan & tag
      for (final h in stats.byHunian) {
        expect(
          await db.wargaDao.countFilteredWargaOnce(
            baseSpec.copyWith(jenisHunian: {h.rawValue}),
            now: refDate,
          ),
          h.count,
        );
      }
      for (final p in stats.byPendidikan) {
        expect(
          await db.wargaDao.countFilteredWargaOnce(
            baseSpec.copyWith(pendidikan: {p.rawValue}),
            now: refDate,
          ),
          p.count,
        );
      }
      for (final t in stats.byTags) {
        expect(
          await db.wargaDao.countFilteredWargaOnce(
            baseSpec.copyWith(tagIds: {t.tagId}),
            now: refDate,
          ),
          t.count,
        );
      }
    }

    // Uji operator Tag ATAU vs DAN
    final tagOrCount = await db.wargaDao.countFilteredWargaOnce(
      WargaFilterSpec(
        klasifikasi: WargaPresetFilter.domisili,
        tagIds: {tagBansos, tagLansia},
        tagMatchMode: TagMatchMode.any,
      ),
      now: refDate,
    );
    expect(tagOrCount, 2); // Eko + Fatimah

    final tagAndCount = await db.wargaDao.countFilteredWargaOnce(
      WargaFilterSpec(
        klasifikasi: WargaPresetFilter.domisili,
        tagIds: {tagBansos, tagLansia},
        tagMatchMode: TagMatchMode.all,
      ),
      now: refDate,
    );
    expect(tagAndCount, 1); // Hanya Eko

    // Uji serialisasi JSON & removeChip pada WargaFilterSpec
    final complexSpec = WargaFilterSpec(
      klasifikasi: WargaPresetFilter.domisili,
      rtList: const {'001'},
      jenisKelamin: const {'Perempuan'},
      wajibKtpOnly: true,
      tagIds: {tagLansia},
      sortBy: WargaSortOption.umurTertua,
    );
    expect(WargaFilterSpec.fromJson(complexSpec.toJson()), complexSpec);
    expect(complexSpec.removeChip('wajibKtp').wajibKtpOnly, isFalse);
  });

  test('Benchmark performa filter & statistik pada 5.000 warga sintetis', () async {
    const kkBase = '320115010100';
    await db.transaction(() async {
      for (var k = 0; k < 50; k++) {
        final kkNo = '$kkBase${k.toString().padLeft(4, '0')}';
        await db.into(db.kartuKeluargaTable).insert(
              KartuKeluargaTableCompanion.insert(
                noKk: kkNo,
                alamat: Value('Jl. Nusantara Blok ${k + 1}'),
                rt: Value(((k % 5) + 1).toString().padLeft(3, '0')),
                rw: const Value('005'),
              ),
            );
      }

      for (var i = 0; i < 5000; i++) {
        final nik = '3201150101${i.toString().padLeft(6, '0')}';
        final kkNo = '$kkBase${(i % 50).toString().padLeft(4, '0')}';
        final year = 1945 + (i % 80);
        await db.into(db.wargaTable).insert(
              WargaTableCompanion.insert(
                nik: nik,
                noKk: Value(kkNo),
                nama: 'Warga Uji ${i % 100 == 0 ? "Santoso" : "Nusantara"} $i',
                jenisKelamin: i.isEven ? 'Laki-laki' : 'Perempuan',
                tanggalLahir: '$year-06-15',
                pendidikan: const Value('SLTA/Sederajat'),
                pekerjaan: const Value('Karyawan Swasta'),
                agama: const Value('Islam'),
                statusPerkawinan: const Value('Kawin'),
              ),
            );
      }
    });

    final swFilter = Stopwatch()..start();
    final matched = await db.wargaDao
        .watchFilteredWarga(
          const WargaFilterSpec(
            klasifikasi: WargaPresetFilter.domisili,
            searchQuery: 'Santoso',
            rtList: {'001', '002'},
            jenisKelamin: {'Laki-laki'},
            wajibKtpOnly: true,
          ),
          now: refDate,
        )
        .first;
    swFilter.stop();

    final swStats = Stopwatch()..start();
    final stats = await db.statistikDao.getStatistikOverviewOnce(
      const StatistikScope(populasiMode: PopulationScope.domisili),
      now: refDate,
    );
    swStats.stop();

    expect(stats.totalJiwa, 5000);
    expect(matched, isNotEmpty);
    // Pastikan eksekusi query tetap sangat cepat di bawah 300ms bahkan di VM test debug
    expect(swFilter.elapsedMilliseconds, lessThan(300));
    expect(swStats.elapsedMilliseconds, lessThan(300));
  });

  test('Paritas 100% StatistikDao & WargaDao dengan kategori usia kustom', () async {
    const kk = '3201150101000010';
    await db.kkDao.upsertKk(
      KartuKeluargaTableCompanion.insert(
        noKk: kk,
        alamat: const Value('Jl. Dahlia No. 2'),
        rt: const Value('001'),
        rw: const Value('001'),
      ),
    );

    // 2024-06-01 -> 2 thn pada 2026-12-12 (masuk Balita 0-3)
    await db.wargaDao.insertWargaTransactional(
      warga: WargaTableCompanion.insert(
        nik: '3201150106240001',
        noKk: const Value(kk),
        nama: 'Adik Dua Tahun',
        jenisKelamin: 'Laki-laki',
        tanggalLahir: '2024-06-01',
      ),
    );
    // 2021-06-01 -> 5 thn pada 2026-12-12 (tidak masuk Balita 0-3!)
    await db.wargaDao.insertWargaTransactional(
      warga: WargaTableCompanion.insert(
        nik: '3201150106210002',
        noKk: const Value(kk),
        nama: 'Kakak Lima Tahun',
        jenisKelamin: 'Perempuan',
        tanggalLahir: '2021-06-01',
      ),
    );
    // 2002-06-01 -> 24 thn pada 2026-12-12 (masuk Pemuda 18-30)
    await db.wargaDao.insertWargaTransactional(
      warga: WargaTableCompanion.insert(
        nik: '3201150106020003',
        noKk: const Value(kk),
        nama: 'Raka Pemuda',
        jenisKelamin: 'Laki-laki',
        tanggalLahir: '2002-06-01',
      ),
    );

    const customCats = [
      AgeCategoryDef(key: 'balita', label: 'Balita', minYears: 0, maxYears: 3),
      AgeCategoryDef(key: 'anak', label: 'Anak', minYears: 4, maxYears: 17),
      AgeCategoryDef(
        key: 'custom_pemuda',
        label: 'Pemuda',
        minYears: 18,
        maxYears: 30,
      ),
      AgeCategoryDef(key: 'lansia', label: 'Lansia', minYears: 31, maxYears: null),
    ];

    const scope = StatistikScope(
      populasiMode: PopulationScope.domisili,
      tahunMutasi: 2026,
    );
    final stats = await db.statistikDao.getStatistikOverviewOnce(
      scope,
      ageCategories: customCats,
      now: refDate,
    );
    final baseSpec = scope.toBaseFilterSpec();

    expect(stats.ageBuckets.length, 4);
    for (final b in stats.ageBuckets) {
      final count = await db.wargaDao.countFilteredWargaOnce(
        baseSpec.copyWith(ageCategoryKey: b.category.key),
        ageCategories: customCats,
        now: refDate,
      );
      expect(count, b.total, reason: 'Mismatch custom bucket ${b.category.key}');
    }

    expect(
      await db.wargaDao.countFilteredWargaOnce(
        baseSpec.copyWith(ageCategoryKey: 'balita'),
        ageCategories: customCats,
        now: refDate,
      ),
      1,
    );
    expect(
      await db.wargaDao.countFilteredWargaOnce(
        baseSpec.copyWith(ageCategoryKey: 'custom_pemuda'),
        ageCategories: customCats,
        now: refDate,
      ),
      1,
    );

    // Pastikan active chip memakai label kustom tanpa rentang tahun
    final chips = baseSpec
        .copyWith(ageCategoryKey: 'custom_pemuda')
        .buildActiveChips(const [], ageCategories: customCats);
    expect(chips.single.label, 'Usia: Pemuda');
  });
}
