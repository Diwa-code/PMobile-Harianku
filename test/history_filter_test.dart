import 'package:flutter_test/flutter_test.dart';
import 'package:pmobile_harianku/models/transaction_model.dart';
import 'package:pmobile_harianku/services/history_service.dart';

TransactionModel buat(
  String id,
  String type,
  double amount,
  String judul, {
  String kategori = 'cat_lain',
  String? catatan,
}) {
  final iso = DateTime(2026, 5, 18).toIso8601String();
  return TransactionModel(
    id: id,
    title: judul,
    amount: amount,
    type: type,
    categoryId: kategori,
    date: iso,
    note: catatan,
    source: 'manual',
    createdAt: iso,
  );
}

void main() {
  final data = [
    buat('a', 'expense', 132000, 'GrabCar ke Mall', kategori: 'cat_transport'),
    buat('b', 'expense', 28000, 'Kopi Janji Jiwa', kategori: 'cat_makan'),
    buat('c', 'expense', 35000, 'Makan Siang Warteg', kategori: 'cat_makan'),
    buat('d', 'income', 8500000, 'Transfer Gaji Bulanan', kategori: 'cat_gaji'),
    buat(
      'e',
      'expense',
      86900,
      'Langganan Spotify',
      kategori: 'cat_tagihan',
      catatan: 'Tagihan rutin',
    ),
  ];

  List<String> ids(List<TransactionModel> hasil) =>
      hasil.map((t) => t.id).toList();

  test('tanpa filter semua transaksi muncul dengan urutan sama', () {
    expect(ids(HistoryService.filter(data)), ['a', 'b', 'c', 'd', 'e']);
  });

  test('filter pemasukan', () {
    final hasil = HistoryService.filter(data, tipe: FilterTipe.pemasukan);
    expect(ids(hasil), ['d']);
  });

  test('filter pengeluaran', () {
    final hasil = HistoryService.filter(data, tipe: FilterTipe.pengeluaran);
    expect(ids(hasil), ['a', 'b', 'c', 'e']);
  });

  test('cari judul tanpa membedakan huruf besar dan kecil', () {
    expect(ids(HistoryService.filter(data, kataKunci: 'kopi')), ['b']);
    expect(ids(HistoryService.filter(data, kataKunci: 'KOPI')), ['b']);
  });

  test('cari di catatan', () {
    expect(ids(HistoryService.filter(data, kataKunci: 'rutin')), ['e']);
  });

  test('cari berdasarkan nama kategori', () {
    final hasil = HistoryService.filter(
      data,
      kataKunci: 'makanan',
      namaKategori: {'cat_makan': 'Makanan & Minuman'},
    );
    expect(ids(hasil), ['b', 'c']);
  });

  test('cari nominal dengan berbagai penulisan', () {
    expect(ids(HistoryService.filter(data, kataKunci: '28000')), ['b']);
    expect(ids(HistoryService.filter(data, kataKunci: '28.000')), ['b']);
    expect(ids(HistoryService.filter(data, kataKunci: 'Rp 28.000')), ['b']);
    expect(ids(HistoryService.filter(data, kataKunci: '8500000')), ['d']);
  });

  test('tipe dan kata kunci digabung', () {
    final hasil = HistoryService.filter(
      data,
      tipe: FilterTipe.pemasukan,
      kataKunci: 'kopi',
    );
    expect(hasil, isEmpty);
  });

  test('kata kunci berisi spasi saja dianggap kosong', () {
    expect(HistoryService.filter(data, kataKunci: '   ').length, 5);
  });

  test('tidak ada yang cocok menghasilkan daftar kosong', () {
    expect(HistoryService.filter(data, kataKunci: 'xyz123'), isEmpty);
  });
}