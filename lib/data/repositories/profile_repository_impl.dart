import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/errors/profile_failure.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';

import '../datasources/firestore_profile_datasource.dart';
import '../models/user_profile_model.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final FirestoreProfileDataSource _dataSource;

  const ProfileRepositoryImpl(this._dataSource);

  @override
  Future<void> ensureProfile(AuthUser user) {
    return _execute(() async {
      final authName = user.displayName?.trim();

      final name = authName != null && authName.isNotEmpty
          ? authName
          : 'Expenwise User';

      final profile = UserProfile(
        uid: user.uid,
        displayName: name.length > 60 ? name.substring(0, 60) : name,
        email: user.email,
        photoUrl: user.photoUrl,
        currencyCode: 'INR',
        createdAt: null,
        updatedAt: null,
      );

      final model = UserProfileModel.fromEntity(profile);

      await _dataSource.ensureProfile(model);
    });
  }

  @override
  Future<UserProfile?> getProfile(String uid) {
    return _execute(() async {
      final model = await _dataSource.getProfile(uid);

      return model?.toEntity();
    });
  }

  @override
  Stream<UserProfile?> watchProfile(String uid) async* {
    try {
      await for (final model in _dataSource.watchProfile(uid)) {
        yield model?.toEntity();
      }
    } on FirebaseException catch (error) {
      throw _mapException(error);
    } on FormatException {
      throw const ProfileFailure('Invalid profile data.');
    } on TypeError {
      throw const ProfileFailure('Invalid profile data format.');
    }
  }

  @override
  Future<void> updateProfile({
    required String uid,
    required String displayName,
    required String currencyCode,
  }) {
    return _execute(
      () => _dataSource.updateProfile(
        uid: uid,
        displayName: displayName,
        currencyCode: currencyCode,
      ),
    );
  }

  Future<T> _execute<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on FirebaseException catch (error) {
      throw _mapException(error);
    } on FormatException {
      throw const ProfileFailure('Invalid profile data.');
    } on TypeError {
      throw const ProfileFailure('Invalid profile data format.');
    }
  }

  ProfileFailure _mapException(FirebaseException error) {
    final message = switch (error.code) {
      'permission-denied' =>
        'You do not have permission to access this profile.',
      'unavailable' => 'Service unavailable. Please check your connection.',
      'not-found' => 'User profile was not found.',
      'unauthenticated' => 'Please sign in again.',
      'deadline-exceeded' => 'The request timed out. Please try again.',
      'resource-exhausted' => 'Service limit reached. Please try again later.',
      'aborted' => 'The operation could not be completed. Try again.',

      _ => 'Unable to complete the profile operation.',
    };

    return ProfileFailure(message, code: error.code);
  }
}
