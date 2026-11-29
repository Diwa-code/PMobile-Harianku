import 'package:flutter_test/flutter_test.dart';
import 'package:pmobile_harianku/models/transaction_model.dart';
import 'package:pmobile_harianku/services/cashflow_service.dart';

TransactionModel buat(
  String id,
  String type,
  double amount,
  DateTime tanggal, {
  String kategori = 'cat_tes',
}) {
  final iso = tanggal.toIso8601String();
  return TransactionModel(
    id: id,
    title: 'Tes $id',
    amount: amount,
    type: type,
    categoryId: kategori,
    date: iso,
    source: 'manual',
    createdAt: iso,
  );
}

void main() {
  // Kamis, 26 November 2026 (minggu itu: Senin 23 sampai Minggu 29)
  final acuan = DateTime(2026, 11, 26);

  group('tren', () {
    test('mingguan punya 7 batang, Sen sampai Min', () {
      final tren = CashflowService.tren([], PeriodeCashflow.mingguan, acuan);
      expect(tren.length, 7);
      expect(tren.first.label, 'Sen');
      expect(tren.last.label, 'Min');
    });

    test('mingguan: nominal masuk ke hari yang benar', () {
      final data = [
        buat('a', 'income', 100, DateTime(2026, 11, 23)),
        buat('b', 'expense', 40, DateTime(2026, 11, 26)),
        buat('c', 'expense', 10, DateTime(2026, 11, 26, 20)),
        buat('d', 'income', 5, DateTime(2026, 11, 29)),
        buat('e', 'income', 999, DateTime(2026, 11, 22)), // di luar minggu
      ];
      final tren = CashflowService.tren(data, PeriodeCashflow.mingguan, acuan);

      expect(tren[0].pemasukan, 100);
      expect(tren[3].pengeluaran, 50);
      expect(tren[6].pemasukan, 5);
      expect(tren[1].pemasukan, 0);
    });

    test('bulanan: 4 minggu dan tanggal 29 sampai 30 masuk Mgg 4', () {
      final data = [
        buat('a', 'income', 100, DateTime(2026, 11, 3)),
        buat('b', 'expense', 20, DateTime(2026, 11, 10)),
        buat('c', 'expense', 30, DateTime(2026, 11, 26)),
        buat('d', 'expense', 70, DateTime(2026, 11, 30)),
        buat('e', 'income', 999, DateTime(2026, 10, 31)), // di luar bulan
      ];
      final tren = CashflowService.tren(data, PeriodeCashflow.bulanan, acuan);

      expect(tren.length, 4);
      expect(tren[0].label, 'Mgg 1');
      expect(tren[0].pemasukan, 100);
      expect(tren[1].pengeluaran, 20);
      expect(tren[2].pemasukan, 0);
      expect(tren[2].pengeluaran, 0);
      expect(tren[3].pengeluaran, 100);
    });

    test('tahunan punya 12 batang, Jan sampai Des', () {
      final data = [
        buat('a', 'income', 500, DateTime(2026, 1, 15)),
        buat('b', 'expense', 200, DateTime(2026, 11, 5)),
        buat('c', 'income', 999, DateTime(2025, 12, 31)), // di luar tahun
      ];
      final tren = CashflowService.tren(data, PeriodeCashflow.tahunan, acuan);

      expect(tren.length, 12);
      expect(tren.first.label, 'Jan');
      expect(tren.last.label, 'Des');
      expect(tren[0].pemasukan, 500);
      expect(tren[10].pengeluaran, 200);
      expect(tren[11].pemasukan, 0);
    });
  });

  group('pengeluaranPerKategori', () {
    test('diurutkan dari terbesar dan persennya benar', () {
      final data = [
        buat('a', 'expense', 100000, acuan, kategori: 'cat_c'),
        buat('b', 'expense', 600000, acuan, kategori: 'cat_a'),
        buat('c', 'expense', 200000, acuan, kategori: 'cat_b'),
        buat('d', 'expense', 100000, acuan, kategori: 'cat_b'),
      ];
      final hasil = CashflowService.pengeluaranPerKategori(data);

      expect(
        hasil.map((e) => e.categoryId).toList(),
        ['cat_a', 'cat_b', 'cat_c'],
      );
      expect(hasil[0].total, 600000);
      expect(hasil[0].persen, closeTo(60, 0.001));
      expect(hasil[1].total, 300000);
      expect(hasil[1].persen, closeTo(30, 0.001));
      expect(hasil[2].persen, closeTo(10, 0.001));
    });

    test('transaksi income diabaikan', () {
      final data = [
        buat('a', 'income', 5000000, acuan, kategori: 'cat_a'),
        buat('b', 'expense', 600000, acuan, kategori: 'cat_a'),
      ];
      final hasil = CashflowService.pengeluaranPerKategori(data);

      expect(hasil.length, 1);
      expect(hasil.first.total, 600000);
      expect(hasil.first.persen, closeTo(100, 0.001));
    });

    test('tanpa pengeluaran hasilnya kosong', () {
      final data = [buat('a', 'income', 100000, acuan)];
      expect(CashflowService.pengeluaranPerKategori(data), isEmpty);
      expect(CashflowService.pengeluaranPerKategori([]), isEmpty);
    });
  });
}