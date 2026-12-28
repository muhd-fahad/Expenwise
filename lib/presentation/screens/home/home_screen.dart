import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../providers/profile_provider.dart';
import '../../widgets/common/empty_state.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onViewTransactions;

  const HomeScreen({super.key, required this.onViewTransactions});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final profile = context.select(
      (ProfileProvider provider) => provider.profile,
    );

    final currencyCode = profile?.currencyCode ?? 'INR';

    final formatter = NumberFormat.simpleCurrency(name: currencyCode);

    // Temporary values until financial features are ready.
    final balance = formatter.format(0);
    final income = formatter.format(0);
    final expenses = formatter.format(0);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Welcome back', style: theme.textTheme.bodyMedium),
        const SizedBox(height: 4),
        Text(
          profile?.displayName ?? 'User',
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: 24),

        Card(
          color: theme.colorScheme.primary,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total balance',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  balance,
                  style: theme.textTheme.headlineLarge?.copyWith(
                    color: theme.colorScheme.onPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                label: 'Income',
                amount: income,
                icon: Icons.south_west,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SummaryCard(
                label: 'Expenses',
                amount: expenses,
                icon: Icons.north_east,
              ),
            ),
          ],
        ),

        const SizedBox(height: 24),

        Row(
          children: [
            Expanded(
              child: Text(
                'Recent transactions',
                style: theme.textTheme.titleMedium,
              ),
            ),
            TextButton(
              onPressed: onViewTransactions,
              child: const Text('View all'),
            ),
          ],
        ),

        const EmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'No transactions yet',
          description:
              'Your recent financial activity '
              'will appear here.',
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final String amount;
  final IconData icon;

  const _SummaryCard({
    required this.label,
    required this.amount,
    required this.icon,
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
            Icon(icon),
            const SizedBox(height: 12),
            Text(label, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 4),
            Text(amount, style: theme.textTheme.titleLarge),
          ],
        ),
      ),
    );
  }
}
