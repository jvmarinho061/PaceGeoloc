import 'auth_user_dto.dart';

abstract interface class AuthDataSource {
  Stream<AuthUserDto?> authStateChanges();

  Future<void> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  Future<void> createUserWithEmailAndPassword({
    required String name,
    required String email,
    required String password,
  });

  Future<void> signInWithGoogle();

  Future<void> sendPasswordResetEmail(String email);

  Future<void> signOut();
}

class AuthDataSourceException implements Exception {
  const AuthDataSourceException(this.code);

  static const canceled = 'canceled';

  final String code;
}
