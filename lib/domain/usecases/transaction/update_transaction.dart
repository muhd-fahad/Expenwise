import '../../../core/errors/transaction_failure.dart';

import '../../entities/financial_transaction.dart';
import '../../repositories/transaction_repository.dart';
import '../../validators/transaction_validator.dart';

class UpdateTransaction {
  final TransactionRepository _repository;

  const UpdateTransaction(this._repository);

  Future<void> call({
    required String uid,
    required FinancialTransaction transaction,
  }) {
    if (uid.trim().isEmpty || transaction.id.trim().isEmpty) {
      throw const TransactionFailure('Invalid transaction.');
    }

    final normalized = transaction.copyWith(
      title: transaction.title.trim(),
      note: transaction.note.trim(),
    );

    TransactionValidator.validate(normalized);

    return _repository.updateTransaction(uid: uid, transaction: normalized);
  }
}
