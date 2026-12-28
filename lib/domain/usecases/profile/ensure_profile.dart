import '../../entities/auth_user.dart';
import '../../repositories/profile_repository.dart';

class EnsureProfile {
  final ProfileRepository _repository;

  const EnsureProfile(this._repository);

  Future<void> call(AuthUser user) {
    return _repository.ensureProfile(user);
  }
}
