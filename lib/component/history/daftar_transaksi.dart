import 'package:flutter/material.dart';
import 'package:pmobile_harianku/models/category_model.dart';
import 'package:pmobile_harianku/models/transaction_model.dart';
import 'package:pmobile_harianku/services/history_service.dart';
import 'package:pmobile_harianku/utils/currency_formatter.dart';

const _hijau = Color(0xFF22A56B);
const _merah = Color(0xFFE85864);
const _teksGelap = Color(0xFF202432);
const _teksRedup = Color(0xFF8A90A0);
const _border = Color(0xFFECEEF3);

// Satu hari: judul + total bersih harian, lalu kartu berisi transaksinya.
class KelompokHariSection extends StatelessWidget {
  const KelompokHariSection({
    required this.kelompok,
    required this.kategori,
    required this.sekarang,
    this.onTapTransaksi,
    super.key,
  });

  final KelompokHari kelompok;
  final Map<String, CategoryModel> kategori;
  final DateTime sekarang;
  final ValueChanged<TransactionModel>? onTapTransaksi;

  @override
  Widget build(BuildContext context) {
    final total = kelompok.total;
    final positif = total >= 0;
    final warna = positif ? _hijau : _merah;
    final tanda = positif ? '+' : '-';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                HistoryService.labelTanggal(kelompok.tanggal, sekarang),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: _teksGelap,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: warna.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$tanda${CurrencyFormatter.formatRupiah(total.abs())}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: warna,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _border),
          ),
          child: Column(
            children: [
              for (var i = 0; i < kelompok.transaksi.length; i++) ...[
                if (i > 0) const Divider(height: 1, color: _border),
                TransaksiTile(
                  transaksi: kelompok.transaksi[i],
                  kategori: kategori[kelompok.transaksi[i].categoryId],
                  onTap: onTapTransaksi == null
                      ? null
                      : () => onTapTransaksi!(kelompok.transaksi[i]),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

// Satu baris transaksi: ikon kategori, judul, "kategori • jam", dan nominal.
class TransaksiTile extends StatelessWidget {
  const TransaksiTile({
    required this.transaksi,
    required this.kategori,
    this.onTap,
    super.key,
  });

  final TransactionModel transaksi;
  final CategoryModel? kategori; // null kalau kategorinya sudah tidak ada
  final VoidCallback? onTap;

  String get _jam {
    final waktu = DateTime.tryParse(transaksi.date);
    if (waktu == null) return '';
    final jam = waktu.hour.toString().padLeft(2, '0');
    final menit = waktu.minute.toString().padLeft(2, '0');
    return '$jam:$menit';
  }

  @override
  Widget build(BuildContext context) {
    final pemasukan = transaksi.type == 'income';
    final warnaNominal = pemasukan ? _hijau : _merah;
    final tanda = pemasukan ? '+' : '-';
    final warnaKategori = kategori?.color ?? const Color(0xFF253B80);
    final namaKategori = kategori?.name ?? 'Tanpa kategori';
    final keterangan = _jam.isEmpty ? namaKategori : '$namaKategori • $_jam';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: warnaKategori.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                kategori?.iconData ?? Icons.category_rounded,
                size: 20,
                color: warnaKategori,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaksi.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _teksGelap,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    keterangan,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: _teksRedup),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '$tanda${CurrencyFormatter.formatRupiah(transaksi.amount)}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: warnaNominal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Tampilan saat tidak ada transaksi yang cocok dengan pencarian atau filter.
class RiwayatKosong extends StatelessWidget {
  const RiwayatKosong({required this.adaFilter, super.key});

  // true kalau kosong karena pencarian/filter, false kalau memang belum ada data
  final bool adaFilter;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          const Icon(Icons.receipt_long_outlined, size: 40, color: _teksRedup),
          const SizedBox(height: 12),
          Text(
            adaFilter
                ? 'Tidak ada transaksi yang cocok'
                : 'Belum ada transaksi',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: _teksGelap,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            adaFilter
                ? 'Coba ubah kata kunci atau filter'
                : 'Tekan tombol + untuk mencatat transaksi pertama',
            style: const TextStyle(fontSize: 12, color: _teksRedup),
          ),
        ],
      ),
    );
  }
}