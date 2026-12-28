import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/utils/money_formatter.dart';

import '../../../domain/entities/financial_transaction.dart';

import '../../providers/category_provider.dart';
import '../../providers/profile_provider.dart';
import '../../providers/transaction_provider.dart';

import '../../widgets/category/category_icon.dart';
import '../../widgets/common/empty_state.dart';

class TransactionDetailsScreen extends StatefulWidget {
  final String transactionId;

  const TransactionDetailsScreen({super.key, required this.transactionId});

  @override
  State<TransactionDetailsScreen> createState() =>
      _TransactionDetailsScreenState();
}

class _TransactionDetailsScreenState extends State<TransactionDetailsScreen> {
  late final String? _sessionUid;

  @override
  void initState() {
    super.initState();

    _sessionUid = context.read<ProfileProvider>().profile?.uid;
  }

  bool get _sessionIsValid {
    return _sessionUid != null &&
        context.read<ProfileProvider>().profile?.uid == _sessionUid;
  }

  // Open the transaction editing form.

  Future<void> _editTransaction(FinancialTransaction transaction) async {
    if (!_sessionIsValid) return;

    final updated = await Navigator.pushNamed<bool>(
      context,
      AppRoutes.transactionForm,
      arguments: transaction,
    );

    if (!mounted || !_sessionIsValid || updated != true) {
      return;
    }

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Transaction updated')));
  }

  // Confirm and delete a transaction.

  Future<void> _deleteTransaction(FinancialTransaction transaction) async {
    if (!_sessionIsValid) return;

    final confirmed = await showDialog<bool>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete transaction?'),

          content: Text(
            '"${transaction.title}" will be permanently '
            'deleted and your recorded balance will '
            'be recalculated.',
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),

            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(dialogContext).colorScheme.error,
                foregroundColor: Theme.of(dialogContext).colorScheme.onError,
              ),

              onPressed: () {
                Navigator.pop(dialogContext, true);
              },

              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true || !_sessionIsValid) {
      return;
    }

    final provider = context.read<TransactionProvider>();

    final success = await provider.deleteTransaction(transaction.id);

    if (!mounted || !_sessionIsValid) return;

    if (success) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.errorMessage ?? 'Unable to delete transaction.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final provider = context.watch<TransactionProvider>();

    final currentUid = context.select(
      (ProfileProvider provider) => provider.profile?.uid,
    );

    if (currentUid == null || currentUid != _sessionUid) {
      return const Scaffold(
        body: Center(child: Text('Session is no longer available.')),
      );
    }

    final transaction = provider.getTransactionById(widget.transactionId);

    return Scaffold(
      appBar: AppBar(title: const Text('Transaction details')),

      body: switch (provider.status) {
        TransactionStatus.initial || TransactionStatus.loading => const Center(
          child: CircularProgressIndicator(),
        ),

        TransactionStatus.error => EmptyState(
          icon: Icons.error_outline,
          title: 'Unable to load transaction',
          description: provider.errorMessage ?? 'Please try again.',
          actionLabel: 'Retry',
          onAction: () => provider.retry(),
        ),

        TransactionStatus.loaded =>
          transaction == null
              ? const EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'Transaction unavailable',
                  description: 'This transaction may have been deleted.',
                )
              : _buildContent(context, theme, provider, transaction),
      },
    );
  }

  Widget _buildContent(
    BuildContext context,
    ThemeData theme,
    TransactionProvider provider,
    FinancialTransaction transaction,
  ) {
    final category = context.watch<CategoryProvider>().getCategoryById(
      transaction.categoryId,
    );

    final amount = MoneyFormatter.format(
      transaction.signedAmountMinor,
      currencyCode: transaction.currencyCode,
    );

    final date = DateFormat.yMMMMd().format(transaction.occurredAt.toLocal());

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),

        children: [
          Center(
            child: category != null
                ? CategoryIcon(category: category, size: 80)
                : const CircleAvatar(
                    radius: 40,
                    child: Icon(Icons.receipt_long_outlined, size: 36),
                  ),
          ),

          const SizedBox(height: 16),

          Text(
            transaction.isIncome ? 'Income' : 'Expense',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),

          const SizedBox(height: 8),

          Text(
            amount,
            textAlign: TextAlign.center,

            style: theme.textTheme.headlineLarge?.copyWith(
              fontWeight: FontWeight.bold,

              color: transaction.isIncome
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurface,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            transaction.title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),

          const SizedBox(height: 32),

          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.category_outlined),
                  title: const Text('Category'),
                  subtitle: Text(category?.name ?? 'Unknown category'),
                ),

                const Divider(height: 1),

                ListTile(
                  leading: const Icon(Icons.calendar_today_outlined),
                  title: const Text('Transaction date'),
                  subtitle: Text(date),
                ),

                const Divider(height: 1),

                ListTile(
                  leading: const Icon(Icons.currency_exchange),
                  title: const Text('Currency'),
                  subtitle: Text(transaction.currencyCode),
                ),

                if (transaction.note.isNotEmpty) ...[
                  const Divider(height: 1),

                  ListTile(
                    leading: const Icon(Icons.notes_outlined),
                    title: const Text('Note'),
                    subtitle: Text(transaction.note),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 32),

          FilledButton.icon(
            onPressed: provider.isSaving
                ? null
                : () => _editTransaction(transaction),

            icon: const Icon(Icons.edit_outlined),

            label: const Text('Edit transaction'),
          ),

          const SizedBox(height: 12),

          OutlinedButton.icon(
            onPressed: provider.isSaving
                ? null
                : () => _deleteTransaction(transaction),

            icon: const Icon(Icons.delete_outline),

            label: const Text('Delete transaction'),

            style: OutlinedButton.styleFrom(
              foregroundColor: theme.colorScheme.error,
            ),
          ),

          if (provider.isSaving) ...[
            const SizedBox(height: 16),
            const LinearProgressIndicator(),
          ],
        ],
      ),
    );
  }
}
