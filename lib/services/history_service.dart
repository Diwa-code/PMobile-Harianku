import '../models/transaction_model.dart';

// Transaksi dalam satu hari beserta total bersihnya (pemasukan - pengeluaran)
class KelompokHari {
  const KelompokHari({
    required this.tanggal,
    required this.transaksi,
    required this.total,
  });

  final DateTime tanggal; // jam diabaikan (00:00)
  final List<TransactionModel> transaksi;
  final double total;
}

class HistoryService {
  static const _namaBulan = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];
  static const _namaHari = [
    'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu',
  ];

  // Kelompokkan transaksi per tanggal. Hari terbaru di atas, dan di dalam
  // satu hari transaksi terbaru di atas. Tanggal yang rusak diabaikan.
  static List<KelompokHari> kelompokPerTanggal(List<TransactionModel> daftar) {
    final perHari = <DateTime, List<(DateTime, TransactionModel)>>{};

    for (final t in daftar) {
      final waktu = DateTime.tryParse(t.date);
      if (waktu == null) continue;
      final hari = DateTime(waktu.year, waktu.month, waktu.day);
      perHari.putIfAbsent(hari, () => []).add((waktu, t));
    }

    final hasil = <KelompokHari>[];
    for (final e in perHari.entries) {
      final isi = e.value..sort((a, b) => b.$1.compareTo(a.$1));
      final transaksi = isi.map((x) => x.$2).toList();

      var total = 0.0;
      for (final t in transaksi) {
        if (t.type == 'income') {
          total += t.amount;
        } else if (t.type == 'expense') {
          total -= t.amount;
        }
      }

      hasil.add(
        KelompokHari(tanggal: e.key, transaksi: transaksi, total: total),
      );
    }

    hasil.sort((a, b) => b.tanggal.compareTo(a.tanggal));
    return hasil;
  }

  // Label judul kelompok, contoh: "Hari Ini • 18 Mei 2026"
  // atau "15 Mei 2026 • Jumat".
  static String labelTanggal(DateTime tanggal, DateTime sekarang) {
    final selisih = DateTime.utc(sekarang.year, sekarang.month, sekarang.day)
        .difference(DateTime.utc(tanggal.year, tanggal.month, tanggal.day))
        .inDays;
    final teks =
        '${tanggal.day} ${_namaBulan[tanggal.month - 1]} ${tanggal.year}';

    if (selisih == 0) return 'Hari Ini • $teks';
    if (selisih == 1) return 'Kemarin • $teks';
    return '$teks • ${_namaHari[tanggal.weekday - 1]}';
  }
}