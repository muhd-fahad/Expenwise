import 'package:material_ui/material_ui.dart';

class BalanceSummaryCard extends StatelessWidget {
  final String balance;
  final String income;
  final String expense;

  const BalanceSummaryCard({
    super.key,
    required this.balance,
    required this.income,
    required this.expense,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),

      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(24),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(
            'Recorded balance',
            style: theme.textTheme.titleSmall?.copyWith(
              color: colors.onPrimaryContainer,
            ),
          ),

          const SizedBox(height: 12),

          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,

            child: Text(
              balance,
              style: theme.textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: colors.onPrimaryContainer,
              ),
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'All-time balance',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onPrimaryContainer,
            ),
          ),

          const SizedBox(height: 16),

          Divider(color: colors.onPrimaryContainer.withValues(alpha: 0.15)),

          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: _SummaryItem(
                  label: 'Income',
                  amount: income,
                  icon: Icons.south_west,
                  color: colors.onPrimaryContainer,
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: _SummaryItem(
                  label: 'Expenses',
                  amount: expense,
                  icon: Icons.north_east,
                  color: colors.onPrimaryContainer,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final String amount;
  final IconData icon;
  final Color color;

  const _SummaryItem({
    required this.label,
    required this.amount,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: color),

            const SizedBox(width: 6),

            Flexible(
              child: Text(
                label,
                style: textTheme.labelMedium?.copyWith(color: color),
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,

          child: Text(
            amount,
            style: textTheme.titleLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
