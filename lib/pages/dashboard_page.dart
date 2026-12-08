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

class _DashboardPageState extends State<DashboardPage> {
  bool _saldoVisible = true;

  static const _bgSurface = Color(0xFFFAF8FF);
  static const _primary = Color(0xFF072369);
  static const _primaryContainer = Color(0xFF253B80);
  static const _primaryFixed = Color(0xFFDCE1FF);
  static const _primaryFixedDim = Color(0xFFB6C4FF);
  static const _secondary = Color(0xFF006C45);
  static const _secondaryFixed = Color(0xFF86F9BC);
  static const _error = Color(0xFFBA1A1A);
  static const _errorContainer = Color(0xFFFFDAD6);
  static const _onSurface = Color(0xFF171B29);
  static const _onSurfaceVariant = Color(0xFF444651);
  static const _outline = Color(0xFF757682);
  static const _surfaceContainer = Color(0xFFEBEDFF);
  static const _surfaceContainerHigh = Color(0xFFE4E7FB);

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

  Widget _buildGreetingSection(String userName, DateTime now) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Halo, $userName! 👋',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: _onSurface,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${_formatTanggalHariIni(now)} • Semangat berhemat!',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  color: _outline,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _primaryFixed,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x14072369),
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  _initials(userName),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _primary,
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: _secondary,
                  shape: BoxShape.circle,
                  border: Border.all(color: _bgSurface, width: 2),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBalanceCard(double totalSaldo, double saldoBulanIni) {
    final saldoTeks = CurrencyFormatter.formatRupiah(totalSaldo.abs())
        .replaceFirst('Rp ', '');
    final prefix = totalSaldo < 0 ? '-Rp ' : 'Rp ';
    final bulanIniPrefix = saldoBulanIni >= 0 ? '+' : '-';
    final bulanIniTeks =
        '$bulanIniPrefix${CurrencyFormatter.formatRupiah(saldoBulanIni.abs())}';

    return Container(
      decoration: BoxDecoration(
        color: _primaryContainer,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _primaryContainer.withValues(alpha: 0.28),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            Positioned(
              right: -32,
              top: -32,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF465AA1).withValues(alpha: 0.35),
                ),
              ),
            ),
            Positioned(
              left: -40,
              bottom: -44,
              child: Container(
                width: 135,
                height: 135,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _secondaryFixed.withValues(alpha: 0.12),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          CircleAvatar(
                            radius: 4,
                            backgroundColor: _secondaryFixed,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Total Saldo Aktif',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: _primaryFixedDim,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                      InkWell(
                        borderRadius: BorderRadius.circular(99),
                        onTap: () =>
                            setState(() => _saldoVisible = !_saldoVisible),
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.12),
                          ),
                          child: Icon(
                            _saldoVisible
                                ? Icons.visibility_rounded
                                : Icons.visibility_off_rounded,
                            size: 18,
                            color: _primaryFixed,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _saldoVisible
                      ? RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: prefix,
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: _primaryFixed.withValues(alpha: 0.85),
                                ),
                              ),
                              TextSpan(
                                text: saldoTeks,
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  letterSpacing: -0.5,
                                ),
                              ),
                            ],
                          ),
                        )
                      : const Text(
                          '••••••••',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: _primaryFixed,
                            letterSpacing: 3,
                          ),
                        ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.only(top: 12),
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(
                          color: Colors.white.withValues(alpha: 0.12),
                        ),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                saldoBulanIni >= 0
                                    ? Icons.trending_up_rounded
                                    : Icons.trending_down_rounded,
                                size: 15,
                                color: saldoBulanIni >= 0
                                    ? _secondaryFixed
                                    : _errorContainer,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Bulan Ini: $bulanIniTeks',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: _primaryFixed,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Text(
                          'Semua Dompet',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: _primaryFixedDim,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDualStatCards({
    required double pemasukan,
    required double pengeluaran,
    required double? perubahanPemasukan,
    required double? perubahanPengeluaran,
  }) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            label: 'Pemasukan',
            amount: CurrencyFormatter.formatRupiah(pemasukan),
            color: _secondary,
            iconBg: _secondaryFixed.withValues(alpha: 0.35),
            icon: Icons.south_west_rounded,
            perubahan: perubahanPemasukan,
            isIncome: true,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            label: 'Pengeluaran',
            amount: CurrencyFormatter.formatRupiah(pengeluaran),
            color: _error,
            iconBg: _errorContainer.withValues(alpha: 0.7),
            icon: Icons.north_east_rounded,
            perubahan: perubahanPengeluaran,
            isIncome: false,
          ),
        ),
      ],
    );
  }

  Widget _buildBudgetSection(FinanceProvider provider) {
    final totalBudget = provider.totalBudget;
    final totalSpent = provider.totalSpent;
    final totalRemaining = provider.totalRemaining;
    final pct = totalBudget > 0 ? (totalSpent / totalBudget) * 100 : 0.0;
    final clampedProgress = (pct / 100).clamp(0.0, 1.0);

    final Color progressColor;
    if (pct >= 95) {
      progressColor = _error;
    } else if (pct >= 75) {
      progressColor = const Color(0xFFF59E0B);
    } else {
      progressColor = _primaryContainer;
    }

    final isOver = totalRemaining < 0;
    final pillColor = isOver ? _error : _secondary;
    final pillBg = isOver
        ? _errorContainer.withValues(alpha: 0.5)
        : _secondaryFixed.withValues(alpha: 0.25);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Pantauan Budget',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: _onSurface,
              ),
            ),
            Text(
              _formatBulanTahun(provider.selectedMonth, provider.selectedYear),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => widget.onNavigateTab(HariankuDestination.budget),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0A171B29),
                    blurRadius: 14,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: totalBudget <= 0
                  ? Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: _surfaceContainerHigh,
                          ),
                          child: const Icon(
                            Icons.pie_chart_outline_rounded,
                            size: 20,
                            color: _primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Belum ada budget bulan ini',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: _onSurface,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Ketuk untuk atur batas pengeluaran per kategori',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: _outline,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: _outline,
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: _surfaceContainerHigh,
                                  ),
                                  child: const Icon(
                                    Icons.pie_chart_rounded,
                                    size: 18,
                                    color: _primary,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Budget Bulanan',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: _onSurface,
                                      ),
                                    ),
                                    Text(
                                      'Limit: ${CurrencyFormatter.formatRupiah(totalBudget)}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: _outline,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${pct.round()}%',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: progressColor,
                                  ),
                                ),
                                const Text(
                                  'Terpakai',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: _outline,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: clampedProgress,
                            minHeight: 10,
                            backgroundColor: _surfaceContainerHigh,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              progressColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            RichText(
                              text: TextSpan(
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: _outline,
                                ),
                                children: [
                                  const TextSpan(text: 'Terpakai '),
                                  TextSpan(
                                    text: CurrencyFormatter.formatRupiah(
                                      totalSpent,
                                    ),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: _onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: pillBg,
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CircleAvatar(
                                    radius: 3,
                                    backgroundColor: pillColor,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    isOver
                                        ? 'Lebih ${CurrencyFormatter.formatRupiah(-totalRemaining)}'
                                        : 'Sisa ${CurrencyFormatter.formatRupiah(totalRemaining)}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: pillColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Akses Cepat',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: _onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _QuickActionItem(
                label: 'Catat',
                icon: Icons.edit_square,
                iconColor: _primary,
                iconBg: _primaryFixed,
                onTap: widget.onAddTransaction,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _QuickActionItem(
                label: 'Riwayat',
                icon: Icons.receipt_long_rounded,
                iconColor: _primaryContainer,
                iconBg: _surfaceContainer,
                onTap: () => widget.onNavigateTab(HariankuDestination.riwayat),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _QuickActionItem(
                label: 'Budget',
                icon: Icons.account_balance_wallet_rounded,
                iconColor: _secondary,
                iconBg: _secondaryFixed.withValues(alpha: 0.35),
                onTap: () => widget.onNavigateTab(HariankuDestination.budget),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _QuickActionItem(
                label: 'Laporan',
                icon: Icons.insights_rounded,
                iconColor: _onSurfaceVariant,
                iconBg: const Color(0xFFDFE1F5),
                onTap: () => widget.onNavigateTab(HariankuDestination.cashflow),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTipsBanner(String tipsText, DateTime now) {
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final sisaHari = (daysInMonth - now.day).clamp(0, 31);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_surfaceContainer, _surfaceContainerHigh],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.savings_rounded,
              size: 22,
              color: _primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'Tips Harianku',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _primary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: _primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        '$sisaHari HARI LAGI',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: _primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  tipsText,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: _onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentTransactionsSection({
    required List<TransactionModel> latestFour,
    required int totalCount,
    required Map<String, CategoryModel> categoryMap,
    required DateTime now,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Text(
                  'Transaksi Terakhir',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: _onSurface,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: _surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    '$totalCount',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: _outline,
                    ),
                  ),
                ),
              ],
            ),
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => widget.onNavigateTab(HariankuDestination.riwayat),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Lihat Semua',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _primary,
                      ),
                    ),
                    SizedBox(width: 2),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: _primary,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A171B29),
                blurRadius: 14,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: latestFour.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 28,
                    horizontal: 16,
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.receipt_long_rounded,
                        size: 40,
                        color: Color(0xFFC5C5D2),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Belum ada transaksi tersimpan',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: _onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Mulai catat pemasukan atau pengeluaran pertamamu.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: _outline),
                      ),
                      const SizedBox(height: 14),
                      FilledButton.icon(
                        onPressed: widget.onAddTransaction,
                        style: FilledButton.styleFrom(
                          backgroundColor: _primaryContainer,
                        ),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Catat Transaksi'),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    for (int i = 0; i < latestFour.length; i++) ...[
                      _RecentTransactionItem(
                        transaction: latestFour[i],
                        category: categoryMap[latestFour[i].categoryId],
                        dateLabel: _formatTanggalTransaksi(
                          latestFour[i].date,
                          now,
                        ),
                        onTap: () => _openTransactionDetail(
                          latestFour[i],
                          categoryMap,
                        ),
                      ),
                      if (i < latestFour.length - 1)
                        const Divider(
                          height: 1,
                          indent: 68,
                          endIndent: 16,
                          color: _surfaceContainer,
                        ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.amount,
    required this.color,
    required this.iconBg,
    required this.icon,
    required this.perubahan,
    required this.isIncome,
  });

  final String label;
  final String amount;
  final Color color;
  final Color iconBg;
  final IconData icon;
  final double? perubahan;
  final bool isIncome;

  @override
  Widget build(BuildContext context) {
    final String diffText;
    final IconData diffIcon;
    if (perubahan == null) {
      diffText = 'Baru bulan ini';
      diffIcon = Icons.remove_rounded;
    } else {
      final sign = perubahan! >= 0 ? '+' : '';
      diffText = '$sign${perubahan!.toStringAsFixed(1)}% bln lalu';
      diffIcon = perubahan! >= 0
          ? Icons.arrow_drop_up_rounded
          : Icons.arrow_drop_down_rounded;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A171B29),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF757682),
                ),
              ),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: color),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            amount,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(diffIcon, size: 16, color: color),
              Expanded(
                child: Text(
                  diffText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickActionItem extends StatelessWidget {
  const _QuickActionItem({
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A171B29),
                blurRadius: 12,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, size: 22, color: iconColor),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF171B29),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentTransactionItem extends StatelessWidget {
  const _RecentTransactionItem({
    required this.transaction,
    required this.category,
    required this.dateLabel,
    required this.onTap,
  });

  final TransactionModel transaction;
  final CategoryModel? category;
  final String dateLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == 'income';
    final amountColor = isIncome
        ? const Color(0xFF006C45)
        : const Color(0xFFBA1A1A);
    final sign = isIncome ? '+' : '-';
    final catColor = category?.color ?? const Color(0xFF757682);

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: catColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                category?.iconData ?? Icons.swap_horiz_rounded,
                size: 20,
                color: catColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF171B29),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${category?.name ?? 'Lainnya'} • $dateLabel',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF757682),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '$sign${CurrencyFormatter.formatRupiah(transaction.amount)}',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: amountColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFDAD6),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 18,
            color: Color(0xFF93000A),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 12, color: Color(0xFF93000A)),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: const Text('Coba lagi'),
          ),
        ],
      ),
    );
  }
}
