import '../../entities/financial_transaction.dart';
import '../../repositories/transaction_repository.dart';

class WatchTransactions {
  final TransactionRepository _repository;

  const WatchTransactions(this._repository);

  Stream<List<FinancialTransaction>> call(String uid) {
    return _repository.watchTransactions(uid);
  }
}
