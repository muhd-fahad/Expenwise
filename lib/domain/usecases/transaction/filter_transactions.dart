import '../../entities/financial_transaction.dart';
import '../../enums/transaction_sort.dart';
import '../../enums/transaction_type.dart';

class FilterTransactions {
  const FilterTransactions();

  List<FinancialTransaction> call(
      List<FinancialTransaction> transactions, {
        String query = '',
        TransactionType? type,
        String? categoryId,
        DateTime? startDate,
        DateTime? endDate,
        TransactionSort sort = TransactionSort.newest,
      }) {
    final searchQuery = query.trim().toLowerCase();

    final start = startDate == null
        ? null
        : _startOfDay(startDate);

    final end = endDate == null
        ? null
        : _nextDay(endDate);

    final result = transactions.where((transaction) {
      // Search filter.

      final matchesSearch =
          transaction.title
              .toLowerCase()
              .contains(searchQuery) ||
              transaction.note
                  .toLowerCase()
                  .contains(searchQuery);

      // Transaction type filter.

      final matchesType =
          type == null || transaction.type == type;

      // Category filter.

      final matchesCategory =
          categoryId == null ||
              transaction.categoryId == categoryId;

      // Date range filter.

      final date = transaction.occurredAt.toLocal();

      final matchesStartDate =
          start == null || !date.isBefore(start);

      final matchesEndDate =
          end == null || date.isBefore(end);

      return matchesSearch &&
          matchesType &&
          matchesCategory &&
          matchesStartDate &&
          matchesEndDate;
    }).toList();

    // Sort the filtered results.

    result.sort((a, b) {
      final comparison = switch (sort) {
        TransactionSort.newest =>
            b.occurredAt.compareTo(a.occurredAt),

        TransactionSort.oldest =>
            a.occurredAt.compareTo(b.occurredAt),

        TransactionSort.highestAmount =>
            b.amountMinor.compareTo(a.amountMinor),

        TransactionSort.lowestAmount =>
            a.amountMinor.compareTo(b.amountMinor),
      };

      // Ensure consistent ordering when values are equal.

      return comparison != 0
          ? comparison
          : a.id.compareTo(b.id);
    });

    return List<FinancialTransaction>.unmodifiable(result);
  }

  DateTime _startOfDay(DateTime date) {
    final local = date.toLocal();

    return DateTime(
      local.year,
      local.month,
      local.day,
    );
  }

  DateTime _nextDay(DateTime date) {
    final local = date.toLocal();

    return DateTime(
      local.year,
      local.month,
      local.day + 1,
    );
  }
}
