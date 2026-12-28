import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/errors/transaction_failure.dart';

import '../../domain/entities/financial_transaction.dart';
import '../../domain/entities/financial_summary.dart';
import '../../domain/enums/transaction_type.dart';

import '../../domain/usecases/transaction/watch_transactions.dart';
import '../../domain/usecases/transaction/add_transaction.dart';
import '../../domain/usecases/transaction/update_transaction.dart';
import '../../domain/usecases/transaction/delete_transaction.dart';
import '../../domain/usecases/transaction/calculate_financial_summary.dart';

enum TransactionStatus { initial, loading, loaded, error }

class TransactionProvider extends ChangeNotifier {
  final WatchTransactions _watchTransactions;
  final AddTransaction _addTransaction;
  final UpdateTransaction _updateTransaction;
  final DeleteTransaction _deleteTransaction;
  final CalculateFinancialSummary _calculateSummary;

  TransactionProvider({
    required this._watchTransactions,
    required this._addTransaction,
    required this._updateTransaction,
    required this._deleteTransaction,
    required this._calculateSummary,
  });

  TransactionStatus _status = TransactionStatus.initial;

  List<FinancialTransaction> _transactions = const [];

  FinancialSummary _summary = const FinancialSummary.empty();

  String? _uid;
  String? _currencyCode;
  String? _errorMessage;

  bool _isSaving = false;
  bool _isDisposed = false;

  int _sessionVersion = 0;

  StreamSubscription<List<FinancialTransaction>>? _subscription;

  // General getters

  TransactionStatus get status => _status;

  String? get errorMessage => _errorMessage;

  bool get isSaving => _isSaving;

  bool get isLoading => _status == TransactionStatus.loading;

  String? get currencyCode => _currencyCode;

  // Transaction getters

  List<FinancialTransaction> get transactions => _transactions;

  List<FinancialTransaction> get incomeTransactions =>
      transactionsByType(TransactionType.income);

  List<FinancialTransaction> get expenseTransactions =>
      transactionsByType(TransactionType.expense);

  List<FinancialTransaction> get recentTransactions =>
      List.unmodifiable(_transactions.take(5));

  // Financial summary getters

  FinancialSummary get summary => _summary;

  int get totalIncomeMinor => _summary.incomeMinor;

  int get totalExpenseMinor => _summary.expenseMinor;

  int get balanceMinor => _summary.balanceMinor;

  int get transactionCount => _summary.transactionCount;

  // Filter by transaction type

  List<FinancialTransaction> transactionsByType(TransactionType type) {
    return List.unmodifiable(
      _transactions.where((transaction) => transaction.type == type),
    );
  }

  // Find transaction by ID

  FinancialTransaction? getTransactionById(String id) {
    for (final transaction in _transactions) {
      if (transaction.id == id) {
        return transaction;
      }
    }

    return null;
  }

  // Synchronize authenticated profile

  void syncUser({required String? uid, required String? currencyCode}) {
    if (_isDisposed) return;

    if (_uid == uid && _currencyCode == currencyCode) {
      return;
    }

    _uid = uid;
    _currencyCode = currencyCode;

    unawaited(_initializeTransactions());
  }

  // Initialize transaction listener

  Future<void> _initializeTransactions() async {
    if (_isDisposed) return;

    final version = ++_sessionVersion;
    final uid = _uid;

    final previousSubscription = _subscription;

    _subscription = null;

    _transactions = const [];
    _summary = const FinancialSummary.empty();

    _errorMessage = null;
    _isSaving = false;

    _status = uid == null
        ? TransactionStatus.initial
        : TransactionStatus.loading;

    final cancellation = previousSubscription?.cancel();

    // Avoid notification during ProxyProvider.update.

    await Future<void>.value();

    try {
      await cancellation;

      if (!_isCurrentSession(version)) return;

      _notify();

      if (uid == null) return;

      _subscription = _watchTransactions(uid).listen(
        (transactions) {
          if (!_isCurrentSession(version)) return;

          try {
            if (transactions.any(
              (transaction) => transaction.currencyCode != _currencyCode,
            )) {
              throw const TransactionFailure(
                'Transaction currency does not match '
                'your profile.',
              );
            }

            final summary = _calculateSummary(transactions);

            _transactions = List.unmodifiable(transactions);

            _summary = summary;

            _status = TransactionStatus.loaded;

            _errorMessage = null;

            _notify();
          } catch (error) {
            _handleError(error);
          }
        },
        onError: (Object error) {
          if (!_isCurrentSession(version)) return;

          _handleError(error);
        },
      );
    } catch (error) {
      if (!_isCurrentSession(version)) return;

      _handleError(error);
    }
  }

  // Add transaction

  Future<bool> addTransaction(FinancialTransaction transaction) {
    return _execute(
      (uid) => _addTransaction(uid: uid, transaction: transaction),
    );
  }

  // Update transaction

  Future<bool> updateTransaction(FinancialTransaction transaction) {
    return _execute(
      (uid) => _updateTransaction(uid: uid, transaction: transaction),
    );
  }

  // Delete transaction

  Future<bool> deleteTransaction(String transactionId) {
    return _execute(
      (uid) => _deleteTransaction(uid: uid, transactionId: transactionId),
    );
  }

  // Handle write operations

  Future<bool> _execute(Future<void> Function(String uid) operation) async {
    final uid = _uid;

    if (uid == null ||
        _isDisposed ||
        _isSaving ||
        _status != TransactionStatus.loaded) {
      return false;
    }

    final version = _sessionVersion;

    _isSaving = true;
    _errorMessage = null;

    _notify();

    try {
      await operation(uid);

      return _isCurrentSession(version);
    } on TransactionFailure catch (error) {
      if (_isCurrentSession(version)) {
        _errorMessage = error.message;
      }

      return false;
    } catch (_) {
      if (_isCurrentSession(version)) {
        _errorMessage = 'Unable to complete transaction operation.';
      }

      return false;
    } finally {
      if (_isCurrentSession(version)) {
        _isSaving = false;

        _notify();
      }
    }
  }

  // Retry loading

  Future<void> retry() {
    return _initializeTransactions();
  }

  void clearError() {
    _errorMessage = null;

    _notify();
  }

  // Handle stream errors

  void _handleError(Object error) {
    _transactions = const [];
    _summary = const FinancialSummary.empty();

    _status = TransactionStatus.error;

    _errorMessage = error is TransactionFailure
        ? error.message
        : 'Unable to load transactions.';

    _notify();
  }

  bool _isCurrentSession(int version) {
    return !_isDisposed && version == _sessionVersion;
  }

  void _notify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _sessionVersion++;

    _subscription?.cancel();

    super.dispose();
  }
}
