import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:pmobile_harianku/component/auth/sign_out_action.dart';
import 'package:pmobile_harianku/component/header/header.dart';
import 'package:pmobile_harianku/component/history/detail_transaksi_sheet.dart';
import 'package:pmobile_harianku/component/history/edit_transaksi_sheet.dart';
import 'package:pmobile_harianku/component/navigation/navigation.dart';
import 'package:pmobile_harianku/models/category_model.dart';
import 'package:pmobile_harianku/models/transaction_model.dart';
import 'package:pmobile_harianku/providers/finance_provider.dart';
import 'package:pmobile_harianku/services/cashflow_service.dart';
import 'package:pmobile_harianku/services/tips_service.dart';
import 'package:pmobile_harianku/utils/currency_formatter.dart';

part 'dashboard/sections/greeting_section.dart';
part 'dashboard/sections/balance_section.dart';
part 'dashboard/sections/budget_section.dart';
part 'dashboard/sections/quick_actions_section.dart';
part 'dashboard/sections/tips_section.dart';
part 'dashboard/sections/recent_transactions_section.dart';
part 'dashboard/sections/error_banner.dart';

const _bgSurface = Color(0xFFFAF8FF);
const _primary = Color(0xFF072369);
const _primaryContainer = Color(0xFF253B80);
const _primaryFixed = Color(0xFFDCE1FF);
const _primaryFixedDim = Color(0xFFB6C4FF);
const _secondary = Color(0xFF006C45);
const _secondaryFixed = Color(0xFF86F9BC);
const _error = Color(0xFFBA1A1A);
const _errorContainer = Color(0xFFFFDAD6);
const _onSurface = Color(0xFF171B29);
const _onSurfaceVariant = Color(0xFF444651);
const _outline = Color(0xFF757682);
const _surfaceContainer = Color(0xFFEBEDFF);
const _surfaceContainerHigh = Color(0xFFE4E7FB);

class DashboardPage extends StatefulWidget {
  const DashboardPage({
    required this.onNavigateTab,
    required this.onAddTransaction,
    super.key,
  });

  final ValueChanged<HariankuDestination> onNavigateTab;
  final VoidCallback onAddTransaction;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

abstract class _DashboardPageStateBase extends State<DashboardPage> {
  bool _saldoVisible = true;

  static const _namaHari = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  static const _namaBulan = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static const _bulanSingkat = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Ags',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  String _formatTanggalHariIni(DateTime now) {
    final hari = _namaHari[now.weekday - 1];
    final bulan = _namaBulan[now.month - 1];
    return '$hari, ${now.day} $bulan ${now.year}';
  }

  String _formatBulanTahun(int month, int year) {
    return '${_namaBulan[month - 1]} $year';
  }

  String _formatTanggalTransaksi(String isoDate, DateTime now) {
    final parsed = DateTime.tryParse(isoDate);
    if (parsed == null) return '-';
    final hariIni = DateTime(now.year, now.month, now.day);
    final tgl = DateTime(parsed.year, parsed.month, parsed.day);
    final selisih = hariIni.difference(tgl).inDays;
    final jam =
        '${parsed.hour.toString().padLeft(2, '0')}:${parsed.minute.toString().padLeft(2, '0')}';

    if (selisih == 0) return 'Hari ini, $jam';
    if (selisih == 1) return 'Kemarin, $jam';
    return '${parsed.day} ${_bulanSingkat[parsed.month - 1]}, $jam';
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'P';
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openTransactionDetail(
    TransactionModel transaksi,
    Map<String, CategoryModel> categoryMap,
  ) async {
    final action = await tampilkanDetailTransaksi(
      context,
      transaksi: transaksi,
      kategori: categoryMap[transaksi.categoryId],
    );
    if (!mounted || action == null) return;

    final provider = context.read<FinanceProvider>();
    if (action == AksiDetail.hapus) {
      final ok = await provider.deleteTransaction(transaksi.id);
      _showMessage(
        ok
            ? 'Transaksi dihapus'
            : (provider.errorMessage ?? 'Gagal menghapus transaksi'),
      );
      return;
    }

    final edited = await tampilkanEditTransaksi(
      context,
      transaksi: transaksi,
      kategori: provider.categories
          .where((c) => c.type == transaksi.type)
          .toList(),
    );
    if (!mounted || edited == null) return;

    final ok = await provider.updateTransaction(edited);
    _showMessage(
      ok
          ? 'Transaksi diperbarui'
          : (provider.errorMessage ?? 'Gagal memperbarui transaksi'),
    );
  }
}

class _DashboardPageState extends _DashboardPageStateBase
    with
        _DashboardGreetingSection,
        _DashboardBalanceSection,
        _DashboardBudgetSection,
        _DashboardQuickActionsSection,
        _DashboardTipsSection,
        _DashboardRecentTransactionsSection {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FinanceProvider>();
    final now = DateTime.now();

    final categoryMap = {for (final c in provider.categories) c.id: c};

    final transaksiBulanIni = CashflowService.filterPeriode(
      provider.transactions,
      PeriodeCashflow.bulanan,
      now,
    );
    final transaksiBulanLalu = CashflowService.filterPeriode(
      provider.transactions,
      PeriodeCashflow.bulanan,
      CashflowService.geserPeriode(PeriodeCashflow.bulanan, now, -1),
    );

    final totalSaldo = CashflowService.saldo(provider.transactions);
    final saldoBulanIni = CashflowService.saldo(transaksiBulanIni);
    final pemasukanBulanIni = CashflowService.totalPemasukan(transaksiBulanIni);
    final pengeluaranBulanIni = CashflowService.totalPengeluaran(
      transaksiBulanIni,
    );

    final perubahanPemasukan = CashflowService.perubahanPersen(
      CashflowService.totalPemasukan(transaksiBulanLalu),
      pemasukanBulanIni,
    );
    final perubahanPengeluaran = CashflowService.perubahanPersen(
      CashflowService.totalPengeluaran(transaksiBulanLalu),
      pengeluaranBulanIni,
    );

    final recentTransactions = [...provider.transactions]
      ..sort((a, b) {
        final da = DateTime.tryParse(a.date) ?? DateTime(1970);
        final db = DateTime.tryParse(b.date) ?? DateTime(1970);
        return db.compareTo(da);
      });
    final latestFour = recentTransactions.take(4).toList();

    final tipsText = TipsService.buat(
      pemasukan: pemasukanBulanIni,
      pengeluaran: pengeluaranBulanIni,
      hariBerjalan: now.day,
    );

    return Scaffold(
      backgroundColor: _bgSurface,
      appBar: const HariankuAppBar.simple(
        title: 'Harianku',
        subtitle: 'Beranda',
        actions: [SignOutAction()],
      ),
      body: provider.isLoading && provider.transactions.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: provider.loadInitialData,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                children: [
                  if (provider.errorMessage != null) ...[
                    _ErrorBanner(
                      message: provider.errorMessage!,
                      onRetry: provider.loadInitialData,
                    ),
                    const SizedBox(height: 16),
                  ],
                  _buildGreetingSection(provider.userName, now),
                  const SizedBox(height: 20),
                  _buildBalanceCard(totalSaldo, saldoBulanIni),
                  const SizedBox(height: 16),
                  _buildDualStatCards(
                    pemasukan: pemasukanBulanIni,
                    pengeluaran: pengeluaranBulanIni,
                    perubahanPemasukan: perubahanPemasukan,
                    perubahanPengeluaran: perubahanPengeluaran,
                  ),
                  const SizedBox(height: 22),
                  _buildBudgetSection(provider),
                  const SizedBox(height: 22),
                  _buildQuickActions(),
                  const SizedBox(height: 20),
                  _buildTipsBanner(tipsText, now),
                  const SizedBox(height: 22),
                  _buildRecentTransactionsSection(
                    latestFour: latestFour,
                    totalCount: provider.transactions.length,
                    categoryMap: categoryMap,
                    now: now,
                  ),
                ],
              ),
            ),
    );
  }
}
