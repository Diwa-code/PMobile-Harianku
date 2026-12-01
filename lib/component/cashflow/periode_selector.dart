import 'package:flutter/material.dart';
import 'package:pmobile_harianku/services/cashflow_service.dart';

// Pilihan Minggu / Bulan / Tahun di bagian atas halaman Cashflow.
class PeriodeSelector extends StatelessWidget {
  const PeriodeSelector({
    required this.terpilih,
    required this.onChanged,
    super.key,
  });

  final PeriodeCashflow terpilih;
  final ValueChanged<PeriodeCashflow> onChanged;

  static const _primary = Color(0xFF253B80);
  static const _latar = Color(0xFFEEF0F7);
  static const _redup = Color(0xFF8A90A0);

  static const _pilihan = <(PeriodeCashflow, String)>[
    (PeriodeCashflow.mingguan, 'Minggu'),
    (PeriodeCashflow.bulanan, 'Bulan'),
    (PeriodeCashflow.tahunan, 'Tahun'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _latar,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          for (final (periode, label) in _pilihan)
            Expanded(
              child: Semantics(
                button: true,
                selected: periode == terpilih,
                label: label,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(periode),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: periode == terpilih ? _primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: periode == terpilih ? Colors.white : _redup,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// Baris "< Mei 2026 >" untuk bergeser ke periode sebelum atau sesudahnya.
class PeriodeNavigator extends StatelessWidget {
  const PeriodeNavigator({
    required this.label,
    required this.onSebelumnya,
    this.onBerikutnya,
    super.key,
  });

  final String label;
  final VoidCallback onSebelumnya;

  // null berarti tombol maju dinonaktifkan (periode berikutnya belum terjadi)
  final VoidCallback? onBerikutnya;

  static const _primary = Color(0xFF253B80);
  static const _teksGelap = Color(0xFF202432);
  static const _nonaktif = Color(0xFFC5C9D4);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: onSebelumnya,
          tooltip: 'Periode sebelumnya',
          color: _primary,
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.calendar_month_outlined, size: 18, color: _primary),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _teksGelap,
              ),
            ),
          ],
        ),
        IconButton(
          onPressed: onBerikutnya,
          tooltip: 'Periode berikutnya',
          color: _primary,
          disabledColor: _nonaktif,
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );
  }
}