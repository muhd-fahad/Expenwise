import '../../../core/errors/profile_failure.dart';
import '../../repositories/profile_repository.dart';

class UpdateProfile {
  final ProfileRepository _repository;

  const UpdateProfile(this._repository);

  Future<void> call({
    required String uid,
    required String displayName,
    required String currencyCode,
  }) {
    final name = displayName.trim();
    final currency = currencyCode.trim().toUpperCase();

    if (uid.isEmpty) {
      throw const ProfileFailure('Invalid user account.');
    }

    if (name.isEmpty) {
      throw const ProfileFailure('Display name is required.');
    }

    if (name.length > 60) {
      throw const ProfileFailure('Display name is too long.');
    }

    const supportedCurrencies = {'INR', 'USD', 'AED', 'EUR', 'GBP'};

    if (!supportedCurrencies.contains(currency)) {
      throw const ProfileFailure('Unsupported currency.');
    }

    return _repository.updateProfile(
      uid: uid,
      displayName: name,
      currencyCode: currency,
    );
  }
}
