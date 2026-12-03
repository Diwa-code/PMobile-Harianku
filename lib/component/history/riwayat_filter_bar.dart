import 'package:flutter/material.dart';
import 'package:pmobile_harianku/services/history_service.dart';

// Kolom "Cari transaksi, toko, nominal..." di bagian atas halaman Riwayat.
class RiwayatSearchField extends StatelessWidget {
  const RiwayatSearchField({required this.onChanged, super.key});

  final ValueChanged<String> onChanged;

  static const _primary = Color(0xFF253B80);
  static const _teksRedup = Color(0xFF8A90A0);
  static const _border = Color(0xFFECEEF3);

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        hintText: 'Cari transaksi, toko, nominal...',
        hintStyle: const TextStyle(fontSize: 14, color: _teksRedup),
        prefixIcon: const Icon(Icons.search_rounded, color: _teksRedup),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _primary),
        ),
      ),
    );
  }
}

// Chip "Semua", "Pemasukan", dan "Pengeluaran".
class FilterTipeChips extends StatelessWidget {
  const FilterTipeChips({
    required this.terpilih,
    required this.onChanged,
    super.key,
  });

  final FilterTipe terpilih;
  final ValueChanged<FilterTipe> onChanged;

  static const _primary = Color(0xFF253B80);
  static const _hijau = Color(0xFF22A56B);
  static const _merah = Color(0xFFE85864);
  static const _border = Color(0xFFECEEF3);

  static const _pilihan = <(FilterTipe, String, Color?)>[
    (FilterTipe.semua, 'Semua', null),
    (FilterTipe.pemasukan, 'Pemasukan', _hijau),
    (FilterTipe.pengeluaran, 'Pengeluaran', _merah),
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final (tipe, label, titik) in _pilihan) ...[
            Semantics(
              button: true,
              selected: tipe == terpilih,
              label: label,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(tipe),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: tipe == terpilih ? _primary : Colors.white,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: tipe == terpilih ? _primary : _border,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (titik != null) ...[
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: titik,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: tipe == terpilih
                              ? Colors.white
                              : const Color(0xFF202432),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}