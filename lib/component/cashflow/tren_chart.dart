import 'package:flutter/material.dart';
import 'package:pmobile_harianku/services/cashflow_service.dart';

// Grafik batang pemasukan (hijau) dan pengeluaran (merah) per hari/pekan/bulan.
class TrenChart extends StatelessWidget {
  const TrenChart({
    required this.judul,
    required this.subjudul,
    required this.titik,
    super.key,
  });

  final String judul;
  final String subjudul;
  final List<TitikTren> titik;

  static const _hijau = Color(0xFF22A56B);
  static const _merah = Color(0xFFE85864);
  static const _teksGelap = Color(0xFF202432);
  static const _teksRedup = Color(0xFF8A90A0);
  static const _border = Color(0xFFECEEF3);
  static const _tinggiMaks = 110.0;

  @override
  Widget build(BuildContext context) {
    var maks = 0.0;
    for (final t in titik) {
      if (t.pemasukan > maks) maks = t.pemasukan;
      if (t.pengeluaran > maks) maks = t.pengeluaran;
    }
    final lebarBatang = titik.length > 8 ? 5.0 : 12.0;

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
          Row(
            children: [
              Expanded(
                child: Text(
                  judul,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _teksGelap,
                  ),
                ),
              ),
              const _Legenda(warna: _hijau, label: 'Masuk'),
              const SizedBox(width: 12),
              const _Legenda(warna: _merah, label: 'Keluar'),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            subjudul,
            style: const TextStyle(fontSize: 11, color: _teksRedup),
          ),
          const SizedBox(height: 16),
          if (maks == 0)
            const SizedBox(
              height: _tinggiMaks,
              child: Center(
                child: Text(
                  'Belum ada transaksi di periode ini',
                  style: TextStyle(fontSize: 12, color: _teksRedup),
                ),
              ),
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final t in titik)
                  Expanded(
                    child: Column(
                      children: [
                        SizedBox(
                          height: _tinggiMaks,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              _Batang(
                                tinggi: _tinggi(t.pemasukan, maks),
                                lebar: lebarBatang,
                                warna: _hijau,
                              ),
                              SizedBox(width: lebarBatang > 8 ? 4 : 2),
                              _Batang(
                                tinggi: _tinggi(t.pengeluaran, maks),
                                lebar: lebarBatang,
                                warna: _merah,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          t.label,
                          maxLines: 1,
                          overflow: TextOverflow.clip,
                          style: const TextStyle(
                            fontSize: 10,
                            color: _teksRedup,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  // Batang yang bernilai tapi sangat kecil tetap diberi tinggi minimal agar terlihat.
  static double _tinggi(double nilai, double maks) {
    if (nilai <= 0) return 0;
    final tinggi = nilai / maks * _tinggiMaks;
    return tinggi < 3 ? 3 : tinggi;
  }
}

class _Batang extends StatelessWidget {
  const _Batang({
    required this.tinggi,
    required this.lebar,
    required this.warna,
  });

  final double tinggi;
  final double lebar;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: lebar,
      height: tinggi,
      decoration: BoxDecoration(
        color: warna,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
      ),
    );
  }
}

class _Legenda extends StatelessWidget {
  const _Legenda({required this.warna, required this.label});

  final Color warna;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: warna, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Color(0xFF8A90A0)),
        ),
      ],
    );
  }
}