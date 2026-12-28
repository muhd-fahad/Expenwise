import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/errors/transaction_failure.dart';

import '../../domain/entities/financial_transaction.dart';
import '../../domain/repositories/transaction_repository.dart';

import '../datasources/firestore_transaction_datasource.dart';
import '../models/transaction_model.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  final FirestoreTransactionDataSource _dataSource;

  const TransactionRepositoryImpl(this._dataSource);

  @override
  Stream<List<FinancialTransaction>> watchTransactions(String uid) async* {
    try {
      await for (final models in _dataSource.watchTransactions(uid)) {
        yield models.map((model) => model.toEntity()).toList();
      }
    } on FirebaseException catch (error) {
      throw _mapException(error);
    } on FormatException {
      throw const TransactionFailure('Invalid transaction data.');
    } on TypeError {
      throw const TransactionFailure('Invalid transaction data format.');
    } on ArgumentError {
      throw const TransactionFailure('Invalid transaction value.');
    }
  }

  @override
  Future<FinancialTransaction?> getTransaction({
    required String uid,
    required String transactionId,
  }) {
    return _execute(() async {
      final model = await _dataSource.getTransaction(
        uid: uid,
        transactionId: transactionId,
      );

      return model?.toEntity();
    });
  }

  @override
  Future<void> addTransaction({
    required String uid,
    required FinancialTransaction transaction,
  }) {
    return _execute(
      () => _dataSource.addTransaction(
        uid: uid,
        transaction: TransactionModel.fromEntity(transaction),
      ),
    );
  }

  @override
  Future<void> updateTransaction({
    required String uid,
    required FinancialTransaction transaction,
  }) {
    return _execute(
      () => _dataSource.updateTransaction(
        uid: uid,
        transaction: TransactionModel.fromEntity(transaction),
      ),
    );
  }

  @override
  Future<void> deleteTransaction({
    required String uid,
    required String transactionId,
  }) {
    return _execute(
      () =>
          _dataSource.deleteTransaction(uid: uid, transactionId: transactionId),
    );
  }

  Future<T> _execute<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on TransactionFailure {
      rethrow;
    } on FirebaseException catch (error) {
      throw _mapException(error);
    } on FormatException {
      throw const TransactionFailure('Invalid transaction data.');
    } on TypeError {
      throw const TransactionFailure('Invalid transaction data format.');
    } on ArgumentError {
      throw const TransactionFailure('Invalid transaction value.');
    }
  }

  TransactionFailure _mapException(FirebaseException error) {
    final message = switch (error.code) {
      'permission-denied' =>
        'You do not have permission to perform '
            'this transaction operation.',

      'unavailable' => 'Service unavailable. Check your connection.',

      'not-found' => 'Transaction was not found.',

      'unauthenticated' => 'Please sign in again.',

      'deadline-exceeded' => 'The request timed out. Please try again.',

      'resource-exhausted' => 'Service limit reached. Try again later.',

      'aborted' => 'The transaction was interrupted. Try again.',

      'failed-precondition' => 'The transaction requirements were not met.',

      _ => 'Unable to complete the transaction operation.',
    };

    return TransactionFailure(message, code: error.code);
  }
}
