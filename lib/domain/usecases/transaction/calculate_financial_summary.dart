import '../../../core/errors/transaction_failure.dart';

import '../../entities/financial_summary.dart';
import '../../entities/financial_transaction.dart';
import '../../enums/transaction_type.dart';

class CalculateFinancialSummary {
  const CalculateFinancialSummary();

  FinancialSummary call(List<FinancialTransaction> transactions) {
    int income = 0;
    int expenses = 0;

    String? currencyCode;

    for (final transaction in transactions) {
      currencyCode ??= transaction.currencyCode;

      if (transaction.currencyCode != currencyCode) {
        throw const TransactionFailure('Cannot combine different currencies.');
      }

      switch (transaction.type) {
        case TransactionType.income:
          income += transaction.amountMinor;
          break;

        case TransactionType.expense:
          expenses += transaction.amountMinor;
          break;
      }
    }

    return FinancialSummary(
      incomeMinor: income,
      expenseMinor: expenses,
      transactionCount: transactions.length,
    );
  }
}
