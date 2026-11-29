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
  group('kelompokPerTanggal', () {
    // Angka mengikuti contoh di desain Riwayat Transaksi
    final data = [
      buat('a', 'expense', 132000, DateTime(2026, 5, 18, 9, 30)),
      buat('b', 'expense', 28000, DateTime(2026, 5, 18, 14, 15)),
      buat('c', 'expense', 35000, DateTime(2026, 5, 18, 12, 45)),
      buat('d', 'expense', 185000, DateTime(2026, 5, 17, 19, 40)),
      buat('e', 'expense', 25000, DateTime(2026, 5, 17, 21, 0)),
      buat('f', 'income', 8500000, DateTime(2026, 5, 15, 8, 0)),
      buat('g', 'expense', 86900, DateTime(2026, 5, 15, 7, 15)),
    ];

    test('hari terbaru berada di atas', () {
      final hasil = HistoryService.kelompokPerTanggal(data);
      expect(hasil.map((k) => k.tanggal.day).toList(), [18, 17, 15]);
    });

    test('total bersih per hari sesuai desain', () {
      final hasil = HistoryService.kelompokPerTanggal(data);
      expect(hasil[0].total, -195000);
      expect(hasil[1].total, -210000);
      expect(hasil[2].total, 8413100);
    });

    test('di dalam satu hari transaksi terbaru berada di atas', () {
      final hasil = HistoryService.kelompokPerTanggal(data);
      expect(hasil[0].transaksi.map((t) => t.id).toList(), ['b', 'c', 'a']);
    });

    test('daftar kosong menghasilkan daftar kosong', () {
      expect(HistoryService.kelompokPerTanggal([]), isEmpty);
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
      expect(HistoryService.kelompokPerTanggal([rusak]), isEmpty);
    });
  });

  group('labelTanggal', () {
    final sekarang = DateTime(2026, 5, 18, 10, 0);

    test('hari ini', () {
      expect(
        HistoryService.labelTanggal(DateTime(2026, 5, 18), sekarang),
        'Hari Ini • 18 Mei 2026',
      );
    });

    test('kemarin', () {
      expect(
        HistoryService.labelTanggal(DateTime(2026, 5, 17), sekarang),
        'Kemarin • 17 Mei 2026',
      );
    });

    test('hari lain memakai nama hari', () {
      expect(
        HistoryService.labelTanggal(DateTime(2026, 5, 15), sekarang),
        '15 Mei 2026 • Jumat',
      );
    });
  });
}