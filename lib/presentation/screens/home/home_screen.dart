import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/utils/money_formatter.dart';

import '../../providers/profile_provider.dart';
import '../../providers/transaction_provider.dart';

import '../../widgets/dashboard/balance_summary_card.dart';
import '../../widgets/transaction/transaction_tile.dart';
import '../../widgets/common/empty_state.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onViewTransactions;

  const HomeScreen({super.key, required this.onViewTransactions});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final currencyCode = context.select<ProfileProvider, String?>(
      (provider) => provider.profile?.currencyCode,
    );

    final theme = Theme.of(context);

    // Error state.
    if (provider.status == TransactionStatus.error) {
      return EmptyState(
        icon: Icons.error_outline,
        title: 'Unable to load dashboard',
        description:
            provider.errorMessage ?? 'Something went wrong. Please try again.',
        actionLabel: 'Retry',
        onAction: () => provider.retry(),
      );
    }

    // Loading state.
    if (provider.status != TransactionStatus.loaded || currencyCode == null) {
      return const Center(child: CircularProgressIndicator());
    }

    // Financial summary.
    final summary = provider.summary;

    final balance = MoneyFormatter.format(
      summary.balanceMinor,
      currencyCode: currencyCode,
    );

    final income = MoneyFormatter.format(
      summary.incomeMinor,
      currencyCode: currencyCode,
    );

    final expense = MoneyFormatter.format(
      summary.expenseMinor,
      currencyCode: currencyCode,
    );

    final recentTransactions = provider.recentTransactions;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        Text('Financial overview', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 16),
        // Main balance card.
        BalanceSummaryCard(balance: balance, income: income, expense: expense),
        const SizedBox(height: 16),
        // Transaction count.
        Card(
          child: ListTile(
            leading: const Icon(Icons.receipt_long_outlined),

            title: const Text('Recorded transactions'),

            trailing: Text(
              '${summary.transactionCount}',
              style: theme.textTheme.titleLarge,
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Recent transactions header.
        Row(
          children: [
            Expanded(
              child: Text(
                'Recent transactions',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            TextButton(
              onPressed: onViewTransactions,
              child: const Text('View all'),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Empty state.
        if (recentTransactions.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'No transactions yet',
              description:
                  'Add your first income or expense '
                  'to start tracking your finances.',
            ),
          )
        else
          // Recent transaction items.
          ...recentTransactions.map(
            (transaction) => TransactionTile(
              key: ValueKey(transaction.id),
              transaction: transaction,
              onTap: () {
                Navigator.pushNamed(
                  context,
                  AppRoutes.transactionDetails,
                  arguments: transaction.id,
                );
              },
            ),
          ),
      ],
    );
  }
}
