import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/financial_transaction.dart';
import '../../domain/enums/transaction_type.dart';

class TransactionModel {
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

  const TransactionModel({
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

  // Firestore document -> Model

  factory TransactionModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();

    if (data == null) {
      throw const FormatException('Transaction data is missing.');
    }

    return TransactionModel(
      id: document.id,
      title: data['title'] as String,
      amountMinor: data['amountMinor'] as int,
      type: TransactionType.values.byName(data['type'] as String),
      categoryId: data['categoryId'] as String,
      currencyCode: data['currencyCode'] as String,
      occurredAt: (data['occurredAt'] as Timestamp).toDate(),
      note: data['note'] as String,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  // Model -> Firestore document fields

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'amountMinor': amountMinor,
      'type': type.name,
      'categoryId': categoryId,
      'currencyCode': currencyCode,
      'occurredAt': Timestamp.fromDate(occurredAt),
      'note': note,
      'createdAt': createdAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
      'updatedAt': updatedAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(updatedAt!),
    };
  }

  // Entity -> Model

  factory TransactionModel.fromEntity(FinancialTransaction transaction) {
    return TransactionModel(
      id: transaction.id,
      title: transaction.title,
      amountMinor: transaction.amountMinor,
      type: transaction.type,
      categoryId: transaction.categoryId,
      currencyCode: transaction.currencyCode,
      occurredAt: transaction.occurredAt,
      note: transaction.note,
      createdAt: transaction.createdAt,
      updatedAt: transaction.updatedAt,
    );
  }

  // Model -> Entity

  FinancialTransaction toEntity() {
    return FinancialTransaction(
      id: id,
      title: title,
      amountMinor: amountMinor,
      type: type,
      categoryId: categoryId,
      currencyCode: currencyCode,
      occurredAt: occurredAt,
      note: note,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
