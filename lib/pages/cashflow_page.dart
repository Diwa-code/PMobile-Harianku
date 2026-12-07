import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pmobile_harianku/component/auth/sign_out_action.dart';
import 'package:pmobile_harianku/component/cashflow/arus_kas_card.dart';
import 'package:pmobile_harianku/component/cashflow/pengeluaran_kategori_card.dart';
import 'package:pmobile_harianku/component/cashflow/periode_selector.dart';
import 'package:pmobile_harianku/component/cashflow/ringkasan_arus_cards.dart';
import 'package:pmobile_harianku/component/cashflow/tips_card.dart';
import 'package:pmobile_harianku/component/cashflow/tren_chart.dart';
import 'package:pmobile_harianku/component/header/header.dart';
import 'package:pmobile_harianku/providers/finance_provider.dart';
import 'package:pmobile_harianku/services/cashflow_service.dart';
import 'package:pmobile_harianku/services/tips_service.dart';

class CashflowPage extends StatefulWidget {
  const CashflowPage({super.key});

  @override
  State<CashflowPage> createState() => _CashflowPageState();
}

class _CashflowPageState extends State<CashflowPage> {
  // Periode dan acuan disimpan di sini, terpisah dari selectedMonth/Year milik
  // FinanceProvider supaya halaman Budget tidak ikut berubah.
  PeriodeCashflow _periode = PeriodeCashflow.bulanan;
  DateTime _acuan = DateTime.now();

  void _gantiPeriode(PeriodeCashflow periode) {
    setState(() => _periode = periode);
  }

  void _geser(int langkah) {
    setState(() {
      _acuan = CashflowService.geserPeriode(_periode, _acuan, langkah);
    });
  }

  // Tidak boleh maju ke periode yang belum dimulai
  bool get _bisaMaju {
    final berikutnya = CashflowService.geserPeriode(_periode, _acuan, 1);
    final (awal, _) = CashflowService.rentangPeriode(_periode, berikutnya);
    return !awal.isAfter(DateTime.now());
  }

  String get _judulTren => switch (_periode) {
        PeriodeCashflow.mingguan => 'Tren Harian',
        PeriodeCashflow.bulanan => 'Tren Mingguan',
        PeriodeCashflow.tahunan => 'Tren Bulanan',
      };

  String get _satuanTren => switch (_periode) {
        PeriodeCashflow.mingguan => 'hari',
        PeriodeCashflow.bulanan => 'pekan',
        PeriodeCashflow.tahunan => 'bulan',
      };

  String get _pembanding => switch (_periode) {
        PeriodeCashflow.mingguan => 'mgg lalu',
        PeriodeCashflow.bulanan => 'bln lalu',
        PeriodeCashflow.tahunan => 'thn lalu',
      };

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FinanceProvider>();
    final data = CashflowService.filterPeriode(
      provider.transactions,
      _periode,
      _acuan,
    );
    final sebelumnya = CashflowService.filterPeriode(
      provider.transactions,
      _periode,
      CashflowService.geserPeriode(_periode, _acuan, -1),
    );
    final label = CashflowService.labelPeriode(_periode, _acuan);

    final pemasukan = CashflowService.totalPemasukan(data);
    final pengeluaran = CashflowService.totalPengeluaran(data);
    final kategori = {for (final c in provider.categories) c.id: c};

    return Scaffold(
      appBar: const HariankuAppBar.simple(
        title: 'Harianku',
        subtitle: 'Analisis Arus Kas',
        actions: [SignOutAction()],
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                PeriodeSelector(terpilih: _periode, onChanged: _gantiPeriode),
                const SizedBox(height: 12),
                PeriodeNavigator(
                  label: label,
                  onSebelumnya: () => _geser(-1),
                  onBerikutnya: _bisaMaju ? () => _geser(1) : null,
                ),
                const SizedBox(height: 12),
                ArusKasCard(
                  saldo: CashflowService.saldo(data),
                  margin: CashflowService.marginPersen(data),
                ),
                const SizedBox(height: 12),
                RingkasanArusCards(
                  pemasukan: pemasukan,
                  pengeluaran: pengeluaran,
                  perubahanPemasukan: CashflowService.perubahanPersen(
                    CashflowService.totalPemasukan(sebelumnya),
                    pemasukan,
                  ),
                  perubahanPengeluaran: CashflowService.perubahanPersen(
                    CashflowService.totalPengeluaran(sebelumnya),
                    pengeluaran,
                  ),
                  pembanding: _pembanding,
                ),
                const SizedBox(height: 12),
                TrenChart(
                  judul: _judulTren,
                  subjudul: 'Perbandingan per $_satuanTren di $label',
                  titik: CashflowService.tren(
                    provider.transactions,
                    _periode,
                    _acuan,
                  ),
                ),
                const SizedBox(height: 12),
                PengeluaranKategoriCard(
                  daftar: CashflowService.pengeluaranPerKategori(data),
                  kategori: kategori,
                ),
                const SizedBox(height: 12),
                TipsCard(
                  teks: TipsService.buat(
                    pemasukan: pemasukan,
                    pengeluaran: pengeluaran,
                    hariBerjalan: CashflowService.hariBerjalan(
                      _periode,
                      _acuan,
                      DateTime.now(),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}