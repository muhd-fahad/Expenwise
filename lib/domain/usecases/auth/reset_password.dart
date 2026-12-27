import '../../repositories/auth_repository.dart';

class ResetPassword {
  final AuthRepository repository;

  const ResetPassword(this.repository);

  Future<void> call(String email) {
    return repository.resetPassword(email.trim());
  }
}
