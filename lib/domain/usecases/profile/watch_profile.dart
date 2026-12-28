import '../../entities/user_profile.dart';
import '../../repositories/profile_repository.dart';

class WatchProfile {
  final ProfileRepository _repository;

  const WatchProfile(this._repository);

  Stream<UserProfile?> call(String uid) {
    return _repository.watchProfile(uid);
  }
}
