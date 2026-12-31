import 'package:material_ui/material_ui.dart';

class FilteredSummaryCard extends StatelessWidget {
  final String income;
  final String expense;
  final int transactionCount;

  const FilteredSummaryCard({
    super.key,
    required this.income,
    required this.expense,
    required this.transactionCount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Text(
              'Filtered summary',
              style: theme.textTheme.titleSmall,
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: _SummaryValue(
                    label: 'Income',
                    value: income,
                    color: theme.colorScheme.primary,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: _SummaryValue(
                    label: 'Expenses',
                    value: expense,
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            const Divider(),

            Text(
              '$transactionCount transactions',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryValue extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _SummaryValue({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall,
        ),

        const SizedBox(height: 6),

        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,

          child: Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}