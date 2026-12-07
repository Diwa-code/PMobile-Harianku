import 'package:flutter_test/flutter_test.dart';
import 'package:pmobile_harianku/services/cashflow_service.dart';
import 'package:pmobile_harianku/services/tips_service.dart';
import 'package:pmobile_harianku/utils/currency_formatter.dart';

void main() {
  group('TipsService.buat', () {
    test('tanpa transaksi mengajak mencatat', () {
      final teks = TipsService.buat(
        pemasukan: 0,
        pengeluaran: 0,
        hariBerjalan: 4,
      );
      expect(teks, contains('Catat transaksi pertamamu'));
    });

    test('defisit menyebut selisihnya', () {
      final teks = TipsService.buat(
        pemasukan: 100000,
        pengeluaran: 150000,
        hariBerjalan: 10,
      );
      expect(teks, contains('melebihi pemasukan'));
      expect(teks, contains(CurrencyFormatter.formatRupiah(50000)));
    });

    test('surplus sehat sesuai angka di mockup', () {
      final teks = TipsService.buat(
        pemasukan: 8500000,
        pengeluaran: 5080000,
        hariBerjalan: 30,
      );
      expect(teks, startsWith('Arus kas Anda surplus 40.2%'));
      expect(
        teks,
        contains(CurrencyFormatter.formatRupiah(5080000 / 30)),
      );
    });

    test('surplus tipis diberi saran', () {
      final teks = TipsService.buat(
        pemasukan: 100000,
        pengeluaran: 90000,
        hariBerjalan: 5,
      );
      expect(teks, contains('tipis'));
    });
  });

  group('hariBerjalan', () {
    test('bulan berjalan dihitung sampai hari ini', () {
      expect(
        CashflowService.hariBerjalan(
          PeriodeCashflow.bulanan,
          DateTime(2026, 12, 15),
          DateTime(2026, 12, 4),
        ),
        4,
      );
    });

    test('bulan yang sudah lewat dihitung penuh', () {
      expect(
        CashflowService.hariBerjalan(
          PeriodeCashflow.bulanan,
          DateTime(2026, 12, 15),
          DateTime(2027, 1, 10),
        ),
        31,
      );
    });

    test('bulan yang belum mulai hasilnya 0', () {
      expect(
        CashflowService.hariBerjalan(
          PeriodeCashflow.bulanan,
          DateTime(2026, 12, 15),
          DateTime(2026, 11, 30),
        ),
        0,
      );
    });

    test('minggu dihitung dari Senin', () {
      // Kamis 26 Nov 2026: Senin 23 sampai Kamis 26 = 4 hari
      expect(
        CashflowService.hariBerjalan(
          PeriodeCashflow.mingguan,
          DateTime(2026, 11, 26),
          DateTime(2026, 11, 26),
        ),
        4,
      );
    });
  });
}