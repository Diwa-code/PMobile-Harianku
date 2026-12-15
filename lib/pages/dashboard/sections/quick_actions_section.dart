part of '../../dashboard_page.dart';

mixin _DashboardQuickActionsSection on _DashboardPageStateBase {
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
