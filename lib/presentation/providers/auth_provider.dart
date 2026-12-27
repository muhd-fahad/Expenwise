import 'dart:async';

import 'package:expenwise/domain/usecases/auth/sign_in_with_google.dart';
import 'package:flutter/foundation.dart';

import '../../core/errors/auth_failure.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/usecases/auth/sign_in.dart';
import '../../domain/usecases/auth/sign_up.dart';
import '../../domain/usecases/auth/sign_out.dart';
import '../../domain/usecases/auth/reset_password.dart';
import '../../domain/usecases/auth/watch_auth_state.dart';

enum AuthStatus { initial, authenticated, unauthenticated, error }

class AuthProvider extends ChangeNotifier {
  final SignIn _signIn;
  final SignUp _signUp;
  final SignOut _signOut;
  final ResetPassword _resetPassword;
  final WatchAuthState _watchAuthState;
  final SignInWithGoogle _signInWithGoogle;

  AuthProvider({
    required this._signIn,
    required this._signUp,
    required this._signOut,
    required this._resetPassword,
    required this._watchAuthState,
    required this._signInWithGoogle,
  }) {
    _observeAuthState();
  }

  AuthStatus _status = AuthStatus.initial;
  AuthUser? _user;

  bool _isLoading = false;
  bool _isDisposed = false;

  String? _errorMessage;

  StreamSubscription<AuthUser?>? _authSubscription;

  // Getters

  AuthStatus get status => _status;
  AuthUser? get user => _user;

  bool get isLoading => _isLoading;

  bool get isAuthenticated => _status == AuthStatus.authenticated;

  String? get errorMessage => _errorMessage;

  // Observe authentication state

  void _observeAuthState() {
    _authSubscription = _watchAuthState().listen(
      (user) {
        _user = user;

        _status = user == null
            ? AuthStatus.unauthenticated
            : AuthStatus.authenticated;

        _errorMessage = null;

        _notify();
      },
      onError: (Object error) {
        _user = null;
        _status = AuthStatus.error;

        _errorMessage = error is AuthFailure
            ? error.message
            : 'Unable to check authentication status.';

        _notify();
      },
    );
  }

  // Sign in

  Future<bool> signIn({required String email, required String password}) {
    return _execute(() => _signIn(email: email, password: password));
  }

  // Sign up

  Future<bool> signUp({required String email, required String password}) {
    return _execute(() => _signUp(email: email, password: password));
  }

  // Sign out

  Future<bool> signOut() {
    return _execute(_signOut.call);
  }

  // Reset password

  Future<bool> resetPassword(String email) {
    return _execute(() => _resetPassword(email));
  }

  // sign in with google

  Future<bool> signInWithGoogle() {
    return _execute(_signInWithGoogle.call);
  }

  // Common operation handler

  Future<bool> _execute(Future<void> Function() operation) async {
    if (_isLoading || _isDisposed) return false;

    _isLoading = true;
    _errorMessage = null;
    _notify();

    try {
      await operation();
      return true;
    } on AuthFailure catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (_) {
      _errorMessage = 'Something went wrong. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  // Retry authentication observation

  Future<void> retryAuthState() async {
    await _authSubscription?.cancel();

    if (_isDisposed) return;

    _status = AuthStatus.initial;
    _errorMessage = null;

    _notify();
    _observeAuthState();
  }

  // Clear error

  void clearError() {
    _errorMessage = null;
    _notify();
  }

  void _notify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _authSubscription?.cancel();

    super.dispose();
  }
}
