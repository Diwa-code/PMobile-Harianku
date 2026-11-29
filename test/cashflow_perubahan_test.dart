import 'package:flutter_test/flutter_test.dart';
import 'package:pmobile_harianku/models/transaction_model.dart';
import 'package:pmobile_harianku/services/cashflow_service.dart';

TransactionModel buat(String id, String type, double amount) {
  final iso = DateTime(2026, 11, 20).toIso8601String();
  return TransactionModel(
    id: id,
    title: 'Tes $id',
    amount: amount,
    type: type,
    categoryId: 'cat_tes',
    date: iso,
    source: 'manual',
    createdAt: iso,
  );
}

void main() {
  group('marginPersen', () {
    test('sesuai contoh di desain (sekitar 40,2%)', () {
      final data = [
        buat('a', 'income', 8500000),
        buat('b', 'expense', 5080000),
      ];
      expect(CashflowService.marginPersen(data), closeTo(40.2, 0.1));
    });

    test('tanpa pemasukan hasilnya 0', () {
      final data = [buat('a', 'expense', 100000)];
      expect(CashflowService.marginPersen(data), 0);
    });

    test('defisit menghasilkan margin negatif', () {
      final data = [
        buat('a', 'income', 100),
        buat('b', 'expense', 150),
      ];
      expect(CashflowService.marginPersen(data), closeTo(-50, 0.001));
    });
  });

  group('perubahanPersen', () {
    test('naik 12 persen', () {
      expect(CashflowService.perubahanPersen(100, 112), closeTo(12, 0.001));
    });

    test('turun 5 persen', () {
      expect(CashflowService.perubahanPersen(200, 190), closeTo(-5, 0.001));
    });

    test('nilai sebelumnya 0 menghasilkan null', () {
      expect(CashflowService.perubahanPersen(0, 500000), isNull);
    });

    test('tidak berubah menghasilkan 0', () {
      expect(CashflowService.perubahanPersen(300, 300), 0);
    });
  });
}