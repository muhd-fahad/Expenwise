import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/errors/transaction_failure.dart';

import '../models/transaction_model.dart';

class FirestoreTransactionDataSource {
  final FirebaseFirestore _firestore;

  const FirestoreTransactionDataSource(this._firestore);

  // User document reference

  DocumentReference<Map<String, dynamic>> _userDocument(String uid) {
    return _firestore.collection('users').doc(uid);
  }

  // Transactions collection reference

  CollectionReference<Map<String, dynamic>> _transactionsCollection(
    String uid,
  ) {
    return _userDocument(uid).collection('transactions');
  }

  // Individual transaction document reference

  DocumentReference<Map<String, dynamic>> _transactionDocument(
    String uid,
    String transactionId,
  ) {
    return _transactionsCollection(uid).doc(transactionId);
  }

  // Category document reference

  DocumentReference<Map<String, dynamic>> _categoryDocument(
    String uid,
    String categoryId,
  ) {
    return _userDocument(uid).collection('categories').doc(categoryId);
  }

  // Watch all financial transactions

  Stream<List<TransactionModel>> watchTransactions(String uid) {
    return _transactionsCollection(uid)
        .orderBy('occurredAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map(TransactionModel.fromFirestore).toList(),
        );
  }

  // Get individual financial transaction

  Future<TransactionModel?> getTransaction({
    required String uid,
    required String transactionId,
  }) async {
    final snapshot = await _transactionDocument(uid, transactionId).get();

    if (!snapshot.exists) return null;

    return TransactionModel.fromFirestore(snapshot);
  }

  // Create financial transaction

  Future<void> addTransaction({
    required String uid,
    required TransactionModel transaction,
  }) async {
    final document = _transactionsCollection(uid).doc();

    final userDocument = _userDocument(uid);

    await _firestore.runTransaction((operation) async {
      final userSnapshot = await operation.get(userDocument);

      final userData = userSnapshot.data();

      if (userData == null) {
        throw const TransactionFailure('User profile was not found.');
      }

      _validateCurrency(userData, transaction.currencyCode);

      final categorySnapshot = await operation.get(
        _categoryDocument(uid, transaction.categoryId),
      );

      _validateCategory(
        categorySnapshot.data(),
        transaction,
        allowArchived: false,
      );

      // Lock the user's base currency after the first
      // financial transaction.

      if (userData['currencyLocked'] != true) {
        operation.update(userDocument, {
          'currencyLocked': true,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      operation.set(document, {
        ...transaction.toFirestore(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  // Update financial transaction

  Future<void> updateTransaction({
    required String uid,
    required TransactionModel transaction,
  }) async {
    final document = _transactionDocument(uid, transaction.id);

    await _firestore.runTransaction((operation) async {
      final existingSnapshot = await operation.get(document);

      final existingData = existingSnapshot.data();

      if (existingData == null) {
        throw const TransactionFailure('Transaction was not found.');
      }

      if (existingData['currencyCode'] != transaction.currencyCode) {
        throw const TransactionFailure(
          'Transaction currency cannot be changed.',
        );
      }

      final userSnapshot = await operation.get(_userDocument(uid));

      final userData = userSnapshot.data();

      if (userData == null) {
        throw const TransactionFailure('User profile was not found.');
      }

      _validateCurrency(userData, transaction.currencyCode);

      final categorySnapshot = await operation.get(
        _categoryDocument(uid, transaction.categoryId),
      );

      final categoryUnchanged =
          existingData['categoryId'] == transaction.categoryId;

      _validateCategory(
        categorySnapshot.data(),
        transaction,
        allowArchived: categoryUnchanged,
      );

      operation.update(document, {
        'title': transaction.title,
        'amountMinor': transaction.amountMinor,
        'type': transaction.type.name,
        'categoryId': transaction.categoryId,
        'occurredAt': Timestamp.fromDate(transaction.occurredAt),
        'note': transaction.note,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  // Delete financial transaction

  Future<void> deleteTransaction({
    required String uid,
    required String transactionId,
  }) async {
    await _transactionDocument(uid, transactionId).delete();
  }

  // Currency validation

  void _validateCurrency(Map<String, dynamic> userData, String currencyCode) {
    if (userData['currencyCode'] != currencyCode) {
      throw const TransactionFailure('Currency does not match your profile.');
    }
  }

  // Category relationship validation

  void _validateCategory(
    Map<String, dynamic>? categoryData,
    TransactionModel transaction, {
    required bool allowArchived,
  }) {
    if (categoryData == null) {
      throw const TransactionFailure('Selected category was not found.');
    }

    if (categoryData['type'] != transaction.type.name) {
      throw const TransactionFailure(
        'Category does not match the transaction type.',
      );
    }

    if (categoryData['isArchived'] != false && !allowArchived) {
      throw const TransactionFailure('Selected category is archived.');
    }
  }
}
