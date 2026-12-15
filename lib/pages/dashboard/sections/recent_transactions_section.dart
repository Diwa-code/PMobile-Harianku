part of '../../dashboard_page.dart';

mixin _DashboardRecentTransactionsSection on _DashboardPageStateBase {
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
                        onTap: () =>
                            _openTransactionDetail(latestFour[i], categoryMap),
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
