import 'package:firebase_auth/firebase_auth.dart';

import '../../core/errors/auth_failure.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/firebase_auth_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuthDataSource _dataSource;

  const AuthRepositoryImpl(this._dataSource);

  @override
  Stream<AuthUser?> watchAuthState() {
    return _dataSource.watchAuthState().map((user) {
      if (user == null) return null;

      return AuthUser(uid: user.uid, email: user.email);
    });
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

  Future<void> _execute(Future<void> Function() operation) async {
    try {
      await operation();
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_getErrorMessage(e.code));
    }
  }

  String _getErrorMessage(String code) {
    return switch (code) {
      'invalid-email' => 'Enter a valid email address.',
      'invalid-credential' => 'Incorrect email or password.',
      'user-not-found' => 'Incorrect email or password.',
      'wrong-password' => 'Incorrect email or password.',
      'weak-password' => 'Choose a stronger password.',
      'email-already-in-use' => 'Unable to create this account.',
      'network-request-failed' => 'Check your internet connection.',
      'too-many-requests' => 'Too many attempts. Try again later.',
      _ => 'Authentication failed. Please try again.',
    };
  }
}
