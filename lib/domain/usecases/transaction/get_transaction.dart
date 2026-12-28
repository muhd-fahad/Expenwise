import '../../../core/errors/transaction_failure.dart';

import '../../entities/financial_transaction.dart';
import '../../repositories/transaction_repository.dart';

class GetTransaction {
  final TransactionRepository _repository;

  const GetTransaction(this._repository);

  Future<FinancialTransaction?> call({
    required String uid,
    required String transactionId,
  }) {
    if (uid.trim().isEmpty || transactionId.trim().isEmpty) {
      throw const TransactionFailure('Invalid transaction.');
    }

    return _repository.getTransaction(uid: uid, transactionId: transactionId);
  }
}
