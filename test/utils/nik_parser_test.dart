import 'package:anduk/core/utils/nik_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NikParser', () {
    test('ekstraksi tanggal lahir dan gender Laki-laki dengan akurat', () {
      // 17-08-1995 (Laki-laki)
      final res = NikParser.tryParse(
        '3201151708950001',
        referenceDate: DateTime(2026, 12, 12),
      );
      expect(res, isNotNull);
      expect(res!.jenisKelamin, 'Laki-laki');
      expect(res.birthDate, DateTime(1995, 8, 17));
    });

    test('ekstraksi tanggal lahir dan gender Perempuan (dd + 40)', () {
      // 17 + 40 = 57 -> 17-08-1998 (Perempuan)
      final res = NikParser.tryParse(
        '3201155708980002',
        referenceDate: DateTime(2026, 12, 12),
      );
      expect(res, isNotNull);
      expect(res!.jenisKelamin, 'Perempuan');
      expect(res.birthDate, DateTime(1998, 8, 17));
    });

    test('menangani tahun kabisat 29 Februari dengan benar', () {
      final validLeap = NikParser.tryParse(
        '3201152902000001',
        referenceDate: DateTime(2026, 12, 12),
      );
      expect(validLeap, isNotNull);
      expect(validLeap!.birthDate, DateTime(2000, 2, 29));

      // 29 Februari 2001 tidak valid
      final invalidLeap = NikParser.tryParse(
        '3201152902010001',
        referenceDate: DateTime(2026, 12, 12),
      );
      expect(invalidLeap, isNull);
    });

    test('menolak NIK tidak lengkap atau tanggal mustahil', () {
      expect(NikParser.tryParse('320115'), isNull);
      expect(NikParser.tryParse('3201153513990001'), isNull);
    });
  });
}
