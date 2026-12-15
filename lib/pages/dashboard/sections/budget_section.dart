part of '../../dashboard_page.dart';

mixin _DashboardBudgetSection on _DashboardPageStateBase {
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
                                style: TextStyle(fontSize: 12, color: _outline),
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
}
