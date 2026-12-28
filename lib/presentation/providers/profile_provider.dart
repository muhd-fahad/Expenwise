import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/errors/profile_failure.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/usecases/profile/ensure_profile.dart';
import '../../domain/usecases/profile/watch_profile.dart';
import '../../domain/usecases/profile/update_profile.dart';

enum ProfileStatus { initial, loading, loaded, error }

class ProfileProvider extends ChangeNotifier {
  final EnsureProfile _ensureProfile;
  final WatchProfile _watchProfile;
  final UpdateProfile _updateProfile;

  ProfileProvider({
    required this._ensureProfile,
    required this._watchProfile,
    required this._updateProfile,
  });

  ProfileStatus _status = ProfileStatus.initial;

  UserProfile? _profile;
  AuthUser? _authUser;

  String? _errorMessage;
  bool _isUpdating = false;
  bool _isDisposed = false;

  int _sessionVersion = 0;

  StreamSubscription<UserProfile?>? _subscription;

  // Getters

  ProfileStatus get status => _status;

  UserProfile? get profile => _profile;

  String? get errorMessage => _errorMessage;

  bool get isUpdating => _isUpdating;

  bool get isLoading => _status == ProfileStatus.loading;

  // Synchronize authenticated user

  void syncUser(AuthUser? user) {
    if (_isDisposed) return;

    if (_authUser?.uid == user?.uid) return;

    _authUser = user;

    unawaited(_initializeProfile());
  }

  // Initialize profile

  Future<void> _initializeProfile() async {
    final version = ++_sessionVersion;
    final user = _authUser;

    final previousSubscription = _subscription;
    _subscription = null;

    _profile = null;
    _errorMessage = null;
    _isUpdating = false;

    _status = user == null ? ProfileStatus.initial : ProfileStatus.loading;

    // Avoid notifying listeners during ProxyProvider.update.

    await Future<void>.value();

    if (!_isCurrentSession(version)) return;

    _notify();

    try {
      await previousSubscription?.cancel();

      if (!_isCurrentSession(version)) return;

      if (user == null) return;

      await _ensureProfile(user);

      if (!_isCurrentSession(version)) return;

      _subscription = _watchProfile(user.uid).listen(
        (profile) {
          if (!_isCurrentSession(version)) return;

          _profile = profile;

          if (profile == null) {
            _status = ProfileStatus.error;
            _errorMessage = 'User profile was not found.';
          } else {
            _status = ProfileStatus.loaded;
            _errorMessage = null;
          }

          _notify();
        },
        onError: (Object error) {
          if (!_isCurrentSession(version)) return;

          _handleError(error);
        },
      );
    } catch (error) {
      if (!_isCurrentSession(version)) return;

      _handleError(error);
    }
  }

  // Update profile

  Future<bool> updateProfile({
    required String displayName,
    required String currencyCode,
  }) async {
    final user = _authUser;

    if (user == null ||
        _isUpdating ||
        _isDisposed ||
        _status != ProfileStatus.loaded) {
      return false;
    }

    final version = _sessionVersion;

    _isUpdating = true;
    _errorMessage = null;
    _notify();

    try {
      await _updateProfile(
        uid: user.uid,
        displayName: displayName,
        currencyCode: currencyCode,
      );

      return _isCurrentSession(version);
    } on ProfileFailure catch (error) {
      if (_isCurrentSession(version)) {
        _errorMessage = error.message;
      }

      return false;
    } catch (_) {
      if (_isCurrentSession(version)) {
        _errorMessage = 'Unable to update profile.';
      }

      return false;
    } finally {
      if (_isCurrentSession(version)) {
        _isUpdating = false;
        _notify();
      }
    }
  }

  // Retry initialization

  Future<void> retry() {
    return _initializeProfile();
  }

  // Handle initialization errors

  void _handleError(Object error) {
    _status = ProfileStatus.error;

    _errorMessage = error is ProfileFailure
        ? error.message
        : 'Unable to load user profile.';

    _notify();
  }

  // Verify active session

  bool _isCurrentSession(int version) {
    return !_isDisposed && version == _sessionVersion;
  }

  void _notify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _sessionVersion++;

    _subscription?.cancel();

    super.dispose();
  }
}
