import '../../../core/errors/transaction_failure.dart';

import '../../repositories/transaction_repository.dart';

class DeleteTransaction {
  final TransactionRepository _repository;

  const DeleteTransaction(this._repository);

  Future<void> call({required String uid, required String transactionId}) {
    if (uid.trim().isEmpty || transactionId.trim().isEmpty) {
      throw const TransactionFailure('Invalid transaction.');
    }

    return _repository.deleteTransaction(
      uid: uid,
      transactionId: transactionId,
    );
  }
}
