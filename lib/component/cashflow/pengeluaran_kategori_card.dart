import 'package:flutter/material.dart';
import 'package:pmobile_harianku/models/category_model.dart';
import 'package:pmobile_harianku/services/cashflow_service.dart';
import 'package:pmobile_harianku/utils/currency_formatter.dart';

// Kartu "Pengeluaran per Kategori" di bagian bawah halaman Cashflow.
class PengeluaranKategoriCard extends StatelessWidget {
  const PengeluaranKategoriCard({
    required this.daftar,
    required this.kategori,
    this.maksBaris = 5,
    super.key,
  });

  final List<PengeluaranKategori> daftar;
  final Map<String, CategoryModel> kategori;
  final int maksBaris;

  static const _teksGelap = Color(0xFF202432);
  static const _teksRedup = Color(0xFF8A90A0);
  static const _border = Color(0xFFECEEF3);

  @override
  Widget build(BuildContext context) {
    final tampil = daftar.take(maksBaris).toList();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pengeluaran per Kategori',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: _teksGelap,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Alokasi dana terbesar pada periode ini',
            style: TextStyle(fontSize: 11, color: _teksRedup),
          ),
          const SizedBox(height: 16),
          if (tampil.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text(
                  'Belum ada pengeluaran di periode ini',
                  style: TextStyle(fontSize: 12, color: _teksRedup),
                ),
              ),
            )
          else
            for (var i = 0; i < tampil.length; i++) ...[
              if (i > 0) const SizedBox(height: 14),
              _BarisKategori(
                data: tampil[i],
                kategori: kategori[tampil[i].categoryId],
              ),
            ],
        ],
      ),
    );
  }
}

class _BarisKategori extends StatelessWidget {
  const _BarisKategori({required this.data, required this.kategori});

  final PengeluaranKategori data;
  final CategoryModel? kategori;

  @override
  Widget build(BuildContext context) {
    final warna = kategori?.color ?? const Color(0xFF253B80);
    final nama = kategori?.name ?? 'Tanpa kategori';

    return Column(
      children: [
        Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: warna.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                kategori?.iconData ?? Icons.category_rounded,
                size: 18,
                color: warna,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                nama,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: PengeluaranKategoriCard._teksGelap,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              CurrencyFormatter.formatRupiah(data.total),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: PengeluaranKategoriCard._teksGelap,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '(${data.persen.round()}%)',
              style: const TextStyle(
                fontSize: 11,
                color: PengeluaranKategoriCard._teksRedup,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: (data.persen / 100).clamp(0.0, 1.0),
            minHeight: 6,
            backgroundColor: const Color(0xFFEEF0F7),
            valueColor: AlwaysStoppedAnimation<Color>(warna),
          ),
        ),
      ],
    );
  }
}