import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pmobile_harianku/component/auth/sign_out_action.dart';
import 'package:pmobile_harianku/component/cashflow/periode_selector.dart';
import 'package:pmobile_harianku/component/header/header.dart';
import 'package:pmobile_harianku/providers/finance_provider.dart';
import 'package:pmobile_harianku/services/cashflow_service.dart';
import 'package:pmobile_harianku/utils/currency_formatter.dart';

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

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FinanceProvider>();
    final data = CashflowService.filterPeriode(
      provider.transactions,
      _periode,
      _acuan,
    );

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
                  label: CashflowService.labelPeriode(_periode, _acuan),
                  onSebelumnya: () => _geser(-1),
                  onBerikutnya: _bisaMaju ? () => _geser(1) : null,
                ),
                const SizedBox(height: 20),
                const Text('Arus Kas Bersih (Net)'),
                const SizedBox(height: 8),
                Text(
                  CurrencyFormatter.formatRupiah(CashflowService.saldo(data)),
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
    );
  }
}