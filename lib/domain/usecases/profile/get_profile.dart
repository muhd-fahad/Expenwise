import '../../entities/user_profile.dart';
import '../../repositories/profile_repository.dart';

class GetProfile {
  final ProfileRepository _repository;

  const GetProfile(this._repository);

  Future<UserProfile?> call(String uid) {
    return _repository.getProfile(uid);
  }
}
