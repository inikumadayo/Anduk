import 'package:anduk/core/utils/data_normalizer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DataNormalizer', () {
    test('normalisasi RT/RW menjadi 3 digit nol di depan', () {
      expect(DataNormalizer.normalizeRtRw('1'), '001');
      expect(DataNormalizer.normalizeRtRw('02'), '002');
      expect(DataNormalizer.normalizeRtRw('005'), '005');
      expect(DataNormalizer.normalizeRtRw('RT 3'), '003');
      expect(DataNormalizer.normalizeRtRw(''), '');
    });

    test('format identitas 6-6-4 dan penyamaran privasi NIK/No. KK', () {
      expect(
        DataNormalizer.formatIdSpaced('3201151708950001'),
        '320115 · 170895 · 0001',
      );
      expect(
        DataNormalizer.maskIdentity16('3201151708950001'),
        '320115******0001',
      );
    });

    test('normalisasi nomor WhatsApp Indonesia ke 62...', () {
      expect(
        DataNormalizer.normalizeWhatsAppNumber('0812-3456-7890'),
        '6281234567890',
      );
      expect(
        DataNormalizer.normalizeWhatsAppNumber('+62 812 3456 7890'),
        '6281234567890',
      );
      expect(DataNormalizer.normalizeWhatsAppNumber('123'), isNull);
    });

    test('inisial nama dan format tanggal Indonesia', () {
      expect(DataNormalizer.initials('Budi Santoso'), 'BS');
      expect(DataNormalizer.initials('Siti'), 'SI');
      expect(DataNormalizer.formatDateId('1995-08-17'), '17 Agustus 1995');
    });
  });
}
