import '../../../core/errors/auth_failure.dart';
import '../../repositories/auth_repository.dart';

class SignIn {
  final AuthRepository _repository;

  const SignIn(this._repository);

  Future<void> call({required String email, required String password}) {
    if (email.trim().isEmpty) {
      throw const AuthFailure('Email is required');
    }

    if (password.isEmpty) {
      throw const AuthFailure('Password is required');
    }

    return _repository.signIn(email: email.trim(), password: password);
  }
}
