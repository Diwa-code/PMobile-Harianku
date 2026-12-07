import '../utils/currency_formatter.dart';

class TipsService {
  // Tips singkat berdasarkan kondisi arus kas pada satu periode.
  static String buat({
    required double pemasukan,
    required double pengeluaran,
    required int hariBerjalan,
  }) {
    if (pemasukan == 0 && pengeluaran == 0) {
      return 'Catat transaksi pertamamu untuk mulai melihat analisis arus kas.';
    }

    final saldo = pemasukan - pengeluaran;

    if (saldo < 0) {
      final selisih = CurrencyFormatter.formatRupiah(-saldo);
      return 'Pengeluaran melebihi pemasukan sebesar $selisih. '
          'Coba tekan pengeluaran di kategori terbesar.';
    }

    final rata = hariBerjalan > 0 ? pengeluaran / hariBerjalan : pengeluaran;
    final rataTeks = CurrencyFormatter.formatRupiah(rata);
    final margin = saldo / pemasukan * 100;

    if (margin >= 20) {
      return 'Arus kas Anda surplus ${margin.toStringAsFixed(1)}%! '
          'Rata-rata pengeluaran harian $rataTeks, pertahankan ritme ini.';
    }
    return 'Arus kas masih surplus ${margin.toStringAsFixed(1)}%, tapi tipis. '
        'Rata-rata pengeluaran harian $rataTeks, coba kurangi sedikit.';
  }
}