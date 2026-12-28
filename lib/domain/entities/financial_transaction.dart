import '../enums/transaction_type.dart';

class FinancialTransaction {
  final String id;
  final String title;
  final int amountMinor;
  final TransactionType type;
  final String categoryId;
  final String currencyCode;
  final DateTime occurredAt;
  final String note;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const FinancialTransaction({
    required this.id,
    required this.title,
    required this.amountMinor,
    required this.type,
    required this.categoryId,
    required this.currencyCode,
    required this.occurredAt,
    this.note = '',
    this.createdAt,
    this.updatedAt,
  });

  bool get isIncome => type == TransactionType.income;

  bool get isExpense => type == TransactionType.expense;

  int get signedAmountMinor => isIncome ? amountMinor : -amountMinor;

  FinancialTransaction copyWith({
    String? title,
    int? amountMinor,
    TransactionType? type,
    String? categoryId,
    DateTime? occurredAt,
    String? note,
  }) {
    return FinancialTransaction(
      id: id,
      title: title ?? this.title,
      amountMinor: amountMinor ?? this.amountMinor,
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      currencyCode: currencyCode,
      occurredAt: occurredAt ?? this.occurredAt,
      note: note ?? this.note,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
