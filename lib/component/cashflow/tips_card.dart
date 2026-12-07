import 'package:flutter/material.dart';

// Kotak "Tips Finansial Harianku" di bagian bawah halaman Cashflow.
class TipsCard extends StatelessWidget {
  const TipsCard({required this.teks, super.key});

  final String teks;

  static const _primary = Color(0xFF253B80);
  static const _teksGelap = Color(0xFF202432);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.lightbulb_outline_rounded,
              size: 18,
              color: _primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tips Finansial Harianku',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: _primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  teks,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: _teksGelap,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}