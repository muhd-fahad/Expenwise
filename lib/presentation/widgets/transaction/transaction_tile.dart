import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../core/utils/money_formatter.dart';

import '../../../domain/entities/category.dart';
import '../../../domain/entities/financial_transaction.dart';

import '../../providers/category_provider.dart';

import '../category/category_icon.dart';

class TransactionTile extends StatelessWidget {
  final FinancialTransaction transaction;
  final VoidCallback? onTap;

  const TransactionTile({super.key, required this.transaction, this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final category = context.select<CategoryProvider, Category?>(
      (provider) => provider.getCategoryById(transaction.categoryId),
    );

    final formattedAmount = MoneyFormatter.format(
      transaction.amountMinor,
      currencyCode: transaction.currencyCode,
    );

    final formattedDate = DateFormat.yMMMd().format(
      transaction.occurredAt.toLocal(),
    );

    final amountColor = transaction.isIncome
        ? colorScheme.primary
        : colorScheme.onSurface;

    final sign = transaction.isIncome ? '+' : '−';

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),

      leading: category != null
          ? CategoryIcon(category: category)
          : const CircleAvatar(child: Icon(Icons.receipt_long_outlined)),

      title: Text(
        transaction.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),

      subtitle: Text(
        '${category?.name ?? 'Unknown category'}'
        ' • $formattedDate',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),

      trailing: Text(
        '$sign$formattedAmount',
        style: theme.textTheme.titleSmall?.copyWith(
          color: amountColor,
          fontWeight: FontWeight.w600,
        ),
      ),

      onTap: onTap,
    );
  }
}
