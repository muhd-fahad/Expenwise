import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../core/errors/auth_failure.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/firebase_auth_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuthDataSource _dataSource;

  const AuthRepositoryImpl(this._dataSource);

  @override
  Stream<AuthUser?> watchAuthState() async* {
    try {
      await for (final user in _dataSource.watchAuthState()) {
        yield user == null
            ? null
            : AuthUser(
                uid: user.uid,
                email: user.email,
                displayName: user.displayName,
                photoUrl: user.photoURL,
              );
      }
    } on FirebaseAuthException catch (error) {
      throw _mapException(error);
    }
  }

  @override
  Future<void> signIn({required String email, required String password}) {
    return _execute(() => _dataSource.signIn(email: email, password: password));
  }

  @override
  Future<void> signUp({required String email, required String password}) {
    return _execute(() => _dataSource.signUp(email: email, password: password));
  }

  @override
  Future<void> signOut() {
    return _execute(_dataSource.signOut);
  }

  @override
  Future<void> resetPassword(String email) {
    return _execute(() => _dataSource.resetPassword(email));
  }

  @override
  Future<void> signInWithGoogle() {
    return _execute(_dataSource.signInWithGoogle);
  }

  Future<void> _execute(Future<void> Function() operation) async {
    try {
      await operation();
    } on FirebaseAuthException catch (error) {
      throw _mapException(error);
    } on GoogleSignInException catch (error) {
      final message = switch (error.code) {
        GoogleSignInExceptionCode.canceled => 'Google sign-in was cancelled.',

        GoogleSignInExceptionCode.interrupted =>
          'Google sign-in was interrupted.',

        GoogleSignInExceptionCode.clientConfigurationError =>
          'Google sign-in configuration error.',

        GoogleSignInExceptionCode.providerConfigurationError =>
          'Google authentication is unavailable.',

        _ => 'Unable to sign in with Google.',
      };

      throw AuthFailure(message, code: error.code.name);
    }
  }

  AuthFailure _mapException(FirebaseAuthException error) {
    final message = switch (error.code) {
      'invalid-email' => 'Please enter a valid email address.',

      'invalid-credential' ||
      'user-not-found' ||
      'wrong-password' => 'Invalid authentication credentials.',

      'email-already-in-use' => 'An account already exists with this email.',

      'weak-password' => 'Please choose a stronger password.',

      'user-disabled' => 'This account has been disabled.',

      'network-request-failed' => 'Please check your internet connection.',

      'too-many-requests' => 'Too many attempts. Please try again later.',

      'operation-not-allowed' => 'This authentication method is unavailable.',

      'account-exists-with-different-credential' =>
        'An account already exists using another sign-in method.',

      _ => 'Authentication failed. Please try again.',
    };

    return AuthFailure(message, code: error.code);
  }
}
