import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pmobile_harianku/component/auth/sign_out_action.dart';
import 'package:pmobile_harianku/component/header/header.dart';
import 'package:pmobile_harianku/component/history/riwayat_filter_bar.dart';
import 'package:pmobile_harianku/component/history/ringkasan_bulan_card.dart';
import 'package:pmobile_harianku/providers/finance_provider.dart';
import 'package:pmobile_harianku/services/history_service.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  FilterTipe _tipe = FilterTipe.semua;
  String _kataKunci = '';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FinanceProvider>();

    final namaKategori = {for (final c in provider.categories) c.id: c.name};
    final hasil = HistoryService.filter(
      provider.transactions,
      tipe: _tipe,
      kataKunci: _kataKunci,
      namaKategori: namaKategori,
    );
    final ringkasan = HistoryService.ringkasanBulan(
      provider.transactions,
      DateTime.now(),
    );

    return Scaffold(
      appBar: const HariankuAppBar.simple(
        title: 'Harianku',
        subtitle: 'Riwayat Transaksi',
        actions: [SignOutAction()],
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                RiwayatSearchField(
                  onChanged: (teks) => setState(() => _kataKunci = teks),
                ),
                const SizedBox(height: 12),
                FilterTipeChips(
                  terpilih: _tipe,
                  onChanged: (tipe) => setState(() => _tipe = tipe),
                ),
                const SizedBox(height: 12),
                RingkasanBulanCard(ringkasan: ringkasan),
                const SizedBox(height: 16),
                // Sementara: daftar per tanggal dibuat di langkah berikutnya
                Text(
                  '${hasil.length} transaksi ditemukan',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF8A90A0),
                  ),
                ),
              ],
            ),
    );
  }
}