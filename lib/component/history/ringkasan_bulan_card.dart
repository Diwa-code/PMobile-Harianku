import 'package:flutter/material.dart';
import 'package:pmobile_harianku/services/history_service.dart';
import 'package:pmobile_harianku/utils/currency_formatter.dart';

// Kartu "Ringkasan <bulan>" di bagian atas halaman Riwayat.
class RingkasanBulanCard extends StatelessWidget {
  const RingkasanBulanCard({required this.ringkasan, super.key});

  final RingkasanBulan ringkasan;

  static const _primary = Color(0xFF253B80);
  static const _hijau = Color(0xFF22A56B);
  static const _merah = Color(0xFFE85864);
  static const _teksGelap = Color(0xFF202432);
  static const _teksRedup = Color(0xFF8A90A0);
  static const _border = Color(0xFFECEEF3);

  @override
  Widget build(BuildContext context) {
    final r = ringkasan;
    final warnaStatus = r.surplus ? _hijau : _merah;
    final labelStatus = r.surplus
        ? 'Surplus +${r.persen.round()}%'
        : 'Defisit ${r.persen.round()}%';
    final tandaSelisih = r.surplus ? '+' : '';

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
                  color: _primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.pie_chart_outline_rounded,
                  size: 16,
                  color: _primary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Ringkasan ${HistoryService.labelBulan(r.bulan, r.tahun)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _teksGelap,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: warnaStatus.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  labelStatus,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: warnaStatus,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _KotakAngka(
                  ikon: Icons.south_west_rounded,
                  warnaIkon: _hijau,
                  label: 'Pemasukan',
                  nilai: CurrencyFormatter.formatRupiah(r.pemasukan),
                  warnaNilai: _teksGelap,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _KotakAngka(
                  ikon: Icons.north_east_rounded,
                  warnaIkon: _merah,
                  label: 'Pengeluaran',
                  nilai: CurrencyFormatter.formatRupiah(r.pengeluaran),
                  warnaNilai: _teksGelap,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _KotakAngka(
                  ikon: Icons.account_balance_wallet_outlined,
                  warnaIkon: _primary,
                  label: 'Selisih',
                  nilai:
                      '$tandaSelisih${CurrencyFormatter.formatRupiah(r.selisih)}',
                  warnaNilai: r.surplus ? _primary : _merah,
                  disorot: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _KotakAngka extends StatelessWidget {
  const _KotakAngka({
    required this.ikon,
    required this.warnaIkon,
    required this.label,
    required this.nilai,
    required this.warnaNilai,
    this.disorot = false,
  });

  final IconData ikon;
  final Color warnaIkon;
  final String label;
  final String nilai;
  final Color warnaNilai;
  final bool disorot;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: disorot
            ? RingkasanBulanCard._primary.withValues(alpha: 0.08)
            : const Color(0xFFF8F9FC),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(ikon, size: 14, color: warnaIkon),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: RingkasanBulanCard._teksRedup,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              nilai,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: warnaNilai,
              ),
            ),
          ),
        ],
      ),
    );
  }
}