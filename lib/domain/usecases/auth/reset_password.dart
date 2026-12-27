import '../../../core/errors/auth_failure.dart';
import '../../repositories/auth_repository.dart';

class ResetPassword {
  final AuthRepository _repository;

  const ResetPassword(this._repository);

  Future<void> call(String email) {
    if (email.trim().isEmpty) {
      throw const AuthFailure('Email is required');
    }

    return _repository.resetPassword(email.trim());
  }
}
