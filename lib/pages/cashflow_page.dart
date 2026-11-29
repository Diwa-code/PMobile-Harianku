import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pmobile_harianku/component/auth/sign_out_action.dart';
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
