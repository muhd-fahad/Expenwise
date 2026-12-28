import 'package:expenwise/core/routes/app_routes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../domain/enums/transaction_type.dart';

import '../../providers/transaction_provider.dart';

import '../../widgets/common/empty_state.dart';
import '../../widgets/transaction/transaction_tile.dart';

enum TransactionFilter { all, income, expense }

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  TransactionFilter _selectedFilter = TransactionFilter.all;

  Future<void> _openTransactionDetails(String transactionId) async {
    final deleted = await Navigator.pushNamed<bool>(
      context,
      AppRoutes.transactionDetails,
      arguments: transactionId,
    );

    if (!mounted || deleted != true) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Transaction deleted')));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();

    return switch (provider.status) {
      TransactionStatus.initial || TransactionStatus.loading => const Center(
        child: CircularProgressIndicator(),
      ),

      TransactionStatus.error => EmptyState(
        icon: Icons.error_outline,
        title: 'Unable to load transactions',
        description: provider.errorMessage ?? 'Please try again.',
        actionLabel: 'Retry',
        onAction: () => provider.retry(),
      ),

      TransactionStatus.loaded => _buildContent(provider),
    };
  }

  Widget _buildContent(TransactionProvider provider) {
    final transactions = switch (_selectedFilter) {
      TransactionFilter.all => provider.transactions,

      TransactionFilter.income => provider.transactionsByType(
        TransactionType.income,
      ),

      TransactionFilter.expense => provider.transactionsByType(
        TransactionType.expense,
      ),
    };

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<TransactionFilter>(
              segments: const [
                ButtonSegment(value: TransactionFilter.all, label: Text('All')),
                ButtonSegment(
                  value: TransactionFilter.income,
                  label: Text('Income'),
                ),
                ButtonSegment(
                  value: TransactionFilter.expense,
                  label: Text('Expense'),
                ),
              ],
              selected: {_selectedFilter},
              onSelectionChanged: (selection) {
                setState(() {
                  _selectedFilter = selection.first;
                });
              },
            ),
          ),
        ),

        Expanded(
          child: transactions.isEmpty
              ? const EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'No transactions found',
                  description:
                      'Your financial records '
                      'will appear here.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: transactions.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final transaction = transactions[index];

                    return TransactionTile(
                      key: ValueKey(transaction.id),

                      transaction: transaction,

                      onTap: () {
                        _openTransactionDetails(transaction.id);
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }
}
