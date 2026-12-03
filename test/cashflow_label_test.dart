import 'package:flutter_test/flutter_test.dart';
import 'package:pmobile_harianku/services/cashflow_service.dart';

void main() {
  group('labelPeriode', () {
    test('bulanan memakai nama bulan lengkap', () {
      expect(
        CashflowService.labelPeriode(PeriodeCashflow.bulanan, DateTime(2026, 5, 18)),
        'Mei 2026',
      );
      expect(
        CashflowService.labelPeriode(PeriodeCashflow.bulanan, DateTime(2026, 12, 1)),
        'Desember 2026',
      );
    });

    test('tahunan hanya menampilkan tahun', () {
      expect(
        CashflowService.labelPeriode(PeriodeCashflow.tahunan, DateTime(2026, 6, 10)),
        '2026',
      );
    });

    test('mingguan dalam satu bulan', () {
      // Kamis 26 Nov 2026: Senin 23 sampai Minggu 29
      expect(
        CashflowService.labelPeriode(PeriodeCashflow.mingguan, DateTime(2026, 11, 26)),
        '23 – 29 Nov 2026',
      );
    });

    test('mingguan lintas bulan', () {
      // Rabu 2 Des 2026: Senin 30 Nov sampai Minggu 6 Des
      expect(
        CashflowService.labelPeriode(PeriodeCashflow.mingguan, DateTime(2026, 12, 2)),
        '30 Nov – 6 Des 2026',
      );
    });

    test('mingguan lintas tahun', () {
      // Kamis 31 Des 2026: Senin 28 Des sampai Minggu 3 Jan 2027
      expect(
        CashflowService.labelPeriode(PeriodeCashflow.mingguan, DateTime(2026, 12, 31)),
        '28 Des 2026 – 3 Jan 2027',
      );
    });
  });
}