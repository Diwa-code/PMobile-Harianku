import 'package:flutter/material.dart';
import 'package:pmobile_harianku/utils/currency_formatter.dart';

// Dua kartu "Pemasukan" dan "Pengeluaran" beserta perbandingan periode lalu.
class RingkasanArusCards extends StatelessWidget {
  const RingkasanArusCards({
    required this.pemasukan,
    required this.pengeluaran,
    required this.perubahanPemasukan,
    required this.perubahanPengeluaran,
    required this.pembanding,
    super.key,
  });

  final double pemasukan;
  final double pengeluaran;

  // null berarti periode sebelumnya kosong, persen tidak bisa dihitung
  final double? perubahanPemasukan;
  final double? perubahanPengeluaran;

  // Contoh: "bln lalu"
  final String pembanding;

  static const _hijau = Color(0xFF22A56B);
  static const _merah = Color(0xFFE85864);

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _KartuAngka(
              ikon: Icons.south_west_rounded,
              warnaIkon: _hijau,
              label: 'Pemasukan',
              nilai: pemasukan,
              perubahan: perubahanPemasukan,
              kenaikanBaik: true,
              pembanding: pembanding,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _KartuAngka(
              ikon: Icons.north_east_rounded,
              warnaIkon: _merah,
              label: 'Pengeluaran',
              nilai: pengeluaran,
              perubahan: perubahanPengeluaran,
              kenaikanBaik: false,
              pembanding: pembanding,
            ),
          ),
        ],
      ),
    );
  }
}

class _KartuAngka extends StatelessWidget {
  const _KartuAngka({
    required this.ikon,
    required this.warnaIkon,
    required this.label,
    required this.nilai,
    required this.perubahan,
    required this.kenaikanBaik,
    required this.pembanding,
  });

  final IconData ikon;
  final Color warnaIkon;
  final String label;
  final double nilai;
  final double? perubahan;
  final bool kenaikanBaik;
  final String pembanding;

  static const _teksGelap = Color(0xFF202432);
  static const _teksRedup = Color(0xFF8A90A0);
  static const _border = Color(0xFFECEEF3);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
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
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: warnaIkon.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(ikon, size: 16, color: warnaIkon),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: _teksRedup),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              CurrencyFormatter.formatRupiah(nilai),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: _teksGelap,
              ),
            ),
          ),
          const SizedBox(height: 8),
          _Lencana(
            perubahan: perubahan,
            kenaikanBaik: kenaikanBaik,
            pembanding: pembanding,
          ),
        ],
      ),
    );
  }
}

class _Lencana extends StatelessWidget {
  const _Lencana({
    required this.perubahan,
    required this.kenaikanBaik,
    required this.pembanding,
  });

  final double? perubahan;
  final bool kenaikanBaik;
  final String pembanding;

  @override
  Widget build(BuildContext context) {
    final p = perubahan;
    if (p == null) {
      return const Text(
        'Belum ada pembanding',
        style: TextStyle(fontSize: 10, color: Color(0xFF8A90A0)),
      );
    }

    final baik = kenaikanBaik ? p >= 0 : p <= 0;
    final warna = baik ? RingkasanArusCards._hijau : RingkasanArusCards._merah;
    final tanda = p >= 0 ? '+' : '';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          '$tanda${p.round()}% $pembanding',
          maxLines: 1,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: warna,
          ),
        ),
      ),
    );
  }
}