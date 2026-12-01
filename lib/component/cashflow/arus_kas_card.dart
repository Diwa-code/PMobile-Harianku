import 'package:flutter/material.dart';
import 'package:pmobile_harianku/utils/currency_formatter.dart';

// Kartu "Arus Kas Bersih (Net)" di bagian atas halaman Cashflow.
class ArusKasCard extends StatelessWidget {
  const ArusKasCard({required this.saldo, required this.margin, super.key});

  final double saldo;
  final double margin; // dalam persen

  static const _hijau = Color(0xFF22A56B);
  static const _merah = Color(0xFFE85864);
  static const _teksGelap = Color(0xFF202432);
  static const _teksRedup = Color(0xFF8A90A0);
  static const _border = Color(0xFFECEEF3);

  // Batas margin untuk label "Surplus Sehat"
  static const _batasSehat = 20.0;

  @override
  Widget build(BuildContext context) {
    final surplus = saldo >= 0;
    final warna = surplus ? _hijau : _merah;
    final label = !surplus
        ? 'Defisit'
        : (margin >= _batasSehat ? 'Surplus Sehat' : 'Surplus');
    final tanda = surplus ? '+' : '';
    final progres = (margin / 100).clamp(0.0, 1.0);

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
              const Expanded(
                child: Text(
                  'Arus Kas Bersih (Net)',
                  style: TextStyle(fontSize: 12, color: _teksRedup),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: warna.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      surplus
                          ? Icons.check_circle_outline_rounded
                          : Icons.error_outline_rounded,
                      size: 14,
                      color: warna,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: warna,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '$tanda${CurrencyFormatter.formatRupiah(saldo)}',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: _teksGelap,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      surplus
                          ? Icons.trending_up_rounded
                          : Icons.trending_down_rounded,
                      size: 14,
                      color: warna,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${margin.toStringAsFixed(1)}% margin',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: warna,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progres,
              minHeight: 6,
              backgroundColor: const Color(0xFFEEF0F7),
              valueColor: AlwaysStoppedAnimation<Color>(warna),
            ),
          ),
        ],
      ),
    );
  }
}