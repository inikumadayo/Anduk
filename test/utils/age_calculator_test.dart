import 'package:anduk/core/utils/age_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AgeCalculator', () {
    test('menghitung usia tahun, bulan, hari dengan presisi termasuk kabisat', () {
      // Pada tahun non-kabisat 2026, lahir 29 Feb 2000 tepat berulang tahun pada 1 Maret (26 thn 0 bln 0 hr).
      final exact = AgeCalculator.calculate(
        DateTime(2000, 2, 29),
        referenceDate: DateTime(2026, 3, 1),
      );
      expect(exact.years, 26);
      expect(exact.months, 0);
      expect(exact.days, 0);
      expect(exact.toShortString(), '26 tahun');

      final nextDay = AgeCalculator.calculate(
        DateTime(2000, 2, 29),
        referenceDate: DateTime(2026, 3, 2),
      );
      expect(nextDay.years, 26);
      expect(nextDay.months, 0);
      expect(nextDay.days, 1);
    });

    test('menampilkan format bulan/hari untuk bayi di bawah 1 tahun', () {
      final ref = DateTime(2026, 12, 12);
      final bayi = AgeCalculator.calculate(
        DateTime(2026, 7, 12),
        referenceDate: ref,
      );
      expect(bayi.years, 0);
      expect(bayi.months, 5);
      expect(bayi.toShortString(), '5 bulan');
    });

    test('batas tanggal lahir SQL bersifat kontinu tanpa celah antar kategori', () {
      final ref = DateTime(2026, 12, 12);
      // Kategori Balita: 0..4 tahun; Anak: 5..11 tahun
      final balita = AgeCalculator.boundsForYearRange(
        minYears: 0,
        maxYears: 4,
        referenceDate: ref,
      );
      final anak = AgeCalculator.boundsForYearRange(
        minYears: 5,
        maxYears: 11,
        referenceDate: ref,
      );

      // Seorang yang lahir 2021-12-13 masih 4 tahun 11 bulan 29 hari -> Balita
      expect(balita.earliestIso, '2021-12-13');
      // Seorang yang lahir 2021-12-12 tepat berusia 5 tahun -> Anak
      expect(anak.latestIso, '2021-12-12');
    });
  });
}
