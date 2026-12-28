import '../entities/auth_user.dart';
import '../entities/user_profile.dart';

abstract interface class ProfileRepository {
  Future<void> ensureProfile(AuthUser user);

  Future<UserProfile?> getProfile(String uid);

  Stream<UserProfile?> watchProfile(String uid);

  Future<void> updateProfile({
    required String uid,
    required String displayName,
    required String currencyCode,
  });
}
