import '../../entities/auth_user.dart';
import '../../repositories/auth_repository.dart';

class WatchAuthState {
  final AuthRepository _repository;

  const WatchAuthState(this._repository);

  Stream<AuthUser?> call() {
    return _repository.watchAuthState();
  }
}
