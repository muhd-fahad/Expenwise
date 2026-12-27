import '../../repositories/auth_repository.dart';

class SignUp {
  final AuthRepository repository;

  const SignUp(this.repository);

  Future<void> call({required String email, required String password}) {
    return repository.signUp(email: email.trim(), password: password);
  }
}
