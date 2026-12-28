import '../../../core/errors/transaction_failure.dart';

import '../../entities/financial_transaction.dart';
import '../../repositories/transaction_repository.dart';
import '../../validators/transaction_validator.dart';

class AddTransaction {
  final TransactionRepository _repository;

  const AddTransaction(this._repository);

  Future<void> call({
    required String uid,
    required FinancialTransaction transaction,
  }) {
    if (uid.trim().isEmpty) {
      throw const TransactionFailure('Invalid user session.');
    }

    final normalized = transaction.copyWith(
      title: transaction.title.trim(),
      note: transaction.note.trim(),
    );

    TransactionValidator.validate(normalized);

    return _repository.addTransaction(uid: uid, transaction: normalized);
  }
}
