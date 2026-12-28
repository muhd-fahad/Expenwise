import '../entities/financial_transaction.dart';

abstract interface class TransactionRepository {
  Stream<List<FinancialTransaction>> watchTransactions(String uid);

  Future<FinancialTransaction?> getTransaction({
    required String uid,
    required String transactionId,
  });

  Future<void> addTransaction({
    required String uid,
    required FinancialTransaction transaction,
  });

  Future<void> updateTransaction({
    required String uid,
    required FinancialTransaction transaction,
  });

  Future<void> deleteTransaction({
    required String uid,
    required String transactionId,
  });
}
