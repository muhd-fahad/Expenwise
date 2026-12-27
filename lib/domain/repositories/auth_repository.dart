import '../entities/auth_user.dart';

abstract interface class AuthRepository {
  Stream<AuthUser?> watchAuthState();

  Future<void> signIn({required String email, required String password});

  Future<void> signUp({required String email, required String password});

  Future<void> signInWithGoogle();

  Future<void> signOut();

  Future<void> resetPassword(String email);
}
