import 'package:flutter_test/flutter_test.dart';
import 'package:pmobile_harianku/models/transaction_model.dart';
import 'package:pmobile_harianku/services/history_service.dart';

TransactionModel buat(
  String id,
  String type,
  double amount,
  DateTime waktu,
) {
  final iso = waktu.toIso8601String();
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
  final acuan = DateTime(2026, 5, 18);

  group('ringkasanBulan', () {
    // Angka mengikuti contoh di desain: 8.500.000 masuk, 5.080.000 keluar
    final data = [
      buat('a', 'income', 8500000, DateTime(2026, 5, 15)),
      buat('b', 'expense', 5000000, DateTime(2026, 5, 3)),
      buat('c', 'expense', 80000, DateTime(2026, 5, 18)),
      buat('d', 'income', 999999, DateTime(2026, 4, 30)), // bulan lain
      buat('e', 'expense', 999999, DateTime(2026, 6, 1)), // bulan lain
      buat('f', 'income', 999999, DateTime(2025, 5, 15)), // tahun lain
    ];

    test('hanya menghitung transaksi di bulan dan tahun yang sama', () {
      final r = HistoryService.ringkasanBulan(data, acuan);
      expect(r.pemasukan, 8500000);
      expect(r.pengeluaran, 5080000);
    });

    test('selisih dan persen sesuai desain', () {
      final r = HistoryService.ringkasanBulan(data, acuan);
      expect(r.selisih, 3420000);
      expect(r.persen, closeTo(40.2, 0.1));
      expect(r.surplus, isTrue);
    });

    test('mencatat bulan dan tahun acuan', () {
      final r = HistoryService.ringkasanBulan(data, acuan);
      expect(r.bulan, 5);
      expect(r.tahun, 2026);
    });

    test('defisit menghasilkan selisih dan persen negatif', () {
      final defisit = [
        buat('a', 'income', 100, DateTime(2026, 5, 1)),
        buat('b', 'expense', 150, DateTime(2026, 5, 2)),
      ];
      final r = HistoryService.ringkasanBulan(defisit, acuan);
      expect(r.selisih, -50);
      expect(r.persen, closeTo(-50, 0.001));
      expect(r.surplus, isFalse);
    });

    test('tanpa pemasukan persennya 0', () {
      final hanyaKeluar = [buat('a', 'expense', 100, DateTime(2026, 5, 1))];
      final r = HistoryService.ringkasanBulan(hanyaKeluar, acuan);
      expect(r.persen, 0);
      expect(r.selisih, -100);
    });

    test('daftar kosong menghasilkan nol semua', () {
      final r = HistoryService.ringkasanBulan([], acuan);
      expect(r.pemasukan, 0);
      expect(r.pengeluaran, 0);
      expect(r.selisih, 0);
      expect(r.surplus, isTrue);
    });

    test('tanggal yang rusak diabaikan', () {
      final rusak = TransactionModel(
        id: 'z',
        title: 'rusak',
        amount: 1000,
        type: 'income',
        categoryId: 'cat_tes',
        date: 'bukan-tanggal',
        source: 'manual',
        createdAt: 'bukan-tanggal',
      );
      final r = HistoryService.ringkasanBulan([rusak], acuan);
      expect(r.pemasukan, 0);
    });
  });

  group('labelBulan', () {
    test('menggabungkan nama bulan dan tahun', () {
      expect(HistoryService.labelBulan(5, 2026), 'Mei 2026');
      expect(HistoryService.labelBulan(1, 2027), 'Januari 2027');
      expect(HistoryService.labelBulan(12, 2026), 'Desember 2026');
    });
  });
}