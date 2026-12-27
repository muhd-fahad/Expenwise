import '../../../core/errors/auth_failure.dart';
import '../../repositories/auth_repository.dart';

class SignUp {
  final AuthRepository _repository;

  const SignUp(this._repository);

  Future<void> call({required String email, required String password}) {
    if (email.trim().isEmpty) {
      throw const AuthFailure('Email is required');
    }

    if (password.length < 6) {
      throw const AuthFailure('Password must contain at least 6 characters');
    }

    return _repository.signUp(email: email.trim(), password: password);
  }
}
