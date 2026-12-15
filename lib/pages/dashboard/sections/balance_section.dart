part of '../../dashboard_page.dart';

mixin _DashboardBalanceSection on _DashboardPageStateBase {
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
                style: const TextStyle(fontSize: 12, color: Color(0xFF757682)),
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
