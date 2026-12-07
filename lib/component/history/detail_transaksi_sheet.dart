import 'package:flutter/material.dart';
import 'package:pmobile_harianku/models/category_model.dart';
import 'package:pmobile_harianku/models/transaction_model.dart';
import 'package:pmobile_harianku/services/history_service.dart';
import 'package:pmobile_harianku/utils/currency_formatter.dart';

enum AksiDetail { edit, hapus }

const _primary = Color(0xFF253B80);
const _hijau = Color(0xFF22A56B);
const _merah = Color(0xFFE85864);
const _teksGelap = Color(0xFF202432);
const _teksRedup = Color(0xFF8A90A0);
const _border = Color(0xFFECEEF3);

// Tampilkan lembar detail. Hasilnya aksi yang dipilih pengguna, atau null.
Future<AksiDetail?> tampilkanDetailTransaksi(
  BuildContext context, {
  required TransactionModel transaksi,
  required CategoryModel? kategori,
}) {
  return showModalBottomSheet<AksiDetail>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => DetailTransaksiSheet(
      transaksi: transaksi,
      kategori: kategori,
    ),
  );
}

class DetailTransaksiSheet extends StatelessWidget {
  const DetailTransaksiSheet({
    required this.transaksi,
    required this.kategori,
    super.key,
  });

  final TransactionModel transaksi;
  final CategoryModel? kategori;

  String _tanggal(DateTime? w) {
    if (w == null) return '-';
    return '${w.day} ${HistoryService.labelBulan(w.month, w.year)}';
  }

  String _jam(DateTime? w) {
    if (w == null) return '-';
    final jam = w.hour.toString().padLeft(2, '0');
    final menit = w.minute.toString().padLeft(2, '0');
    return '$jam:$menit';
  }

  Future<void> _konfirmasiHapus(BuildContext context) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus transaksi?'),
        content: Text(
          '"${transaksi.title}" akan dihapus dan tidak bisa dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: _merah),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if ((yakin ?? false) && context.mounted) {
      Navigator.pop(context, AksiDetail.hapus);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pemasukan = transaksi.type == 'income';
    final warnaNominal = pemasukan ? _hijau : _merah;
    final tanda = pemasukan ? '+' : '-';
    final warnaKategori = kategori?.color ?? _primary;
    final waktu = DateTime.tryParse(transaksi.date);
    final catatan = transaksi.note?.trim();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: _border,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: warnaKategori.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    kategori?.iconData ?? Icons.category_rounded,
                    color: warnaKategori,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    transaksi.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: _teksGelap,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              '$tanda${CurrencyFormatter.formatRupiah(transaksi.amount)}',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: warnaNominal,
              ),
            ),
            const SizedBox(height: 16),
            const Divider(height: 1, color: _border),
            _BarisDetail(
              label: 'Tipe',
              nilai: pemasukan ? 'Pemasukan' : 'Pengeluaran',
            ),
            _BarisDetail(
              label: 'Kategori',
              nilai: kategori?.name ?? 'Tanpa kategori',
            ),
            _BarisDetail(label: 'Tanggal', nilai: _tanggal(waktu)),
            _BarisDetail(label: 'Jam', nilai: _jam(waktu)),
            _BarisDetail(
              label: 'Catatan',
              nilai: (catatan == null || catatan.isEmpty) ? '-' : catatan,
            ),
            _BarisDetail(
              label: 'Sumber',
              nilai: transaksi.source == 'ai' ? 'AI' : 'Manual',
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => Navigator.pop(context, AksiDetail.edit),
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit Transaksi'),
                style: FilledButton.styleFrom(
                  backgroundColor: _primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _konfirmasiHapus(context),
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text('Hapus Transaksi'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _merah,
                  side: const BorderSide(color: _merah),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BarisDetail extends StatelessWidget {
  const _BarisDetail({required this.label, required this.nilai});

  final String label;
  final String nilai;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, color: _teksRedup),
            ),
          ),
          Expanded(
            child: Text(
              nilai,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: _teksGelap,
              ),
            ),
          ),
        ],
      ),
    );
  }
}