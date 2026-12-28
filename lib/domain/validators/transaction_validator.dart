import '../../core/constants/app_currencies.dart';
import '../../core/errors/transaction_failure.dart';
import '../../core/utils/money_utils.dart';

import '../entities/financial_transaction.dart';

abstract final class TransactionValidator {
  static void validate(FinancialTransaction transaction) {
    final title = transaction.title.trim();

    if (title.isEmpty) {
      throw const TransactionFailure('Transaction title is required.');
    }

    if (title.length > 100) {
      throw const TransactionFailure('Transaction title is too long.');
    }

    if (!MoneyUtils.isValidAmount(transaction.amountMinor)) {
      throw const TransactionFailure('Enter a valid transaction amount.');
    }

    if (transaction.categoryId.trim().isEmpty) {
      throw const TransactionFailure('Select a category.');
    }

    if (!AppCurrencies.isSupported(transaction.currencyCode)) {
      throw const TransactionFailure('Unsupported currency.');
    }

    if (transaction.note.length > 500) {
      throw const TransactionFailure('Note cannot exceed 500 characters.');
    }
  }
}
