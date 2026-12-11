import '../domain/auth_failure.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_user.dart';
import 'auth_data_source.dart';

class RemoteAuthRepository implements AuthRepository {
  const RemoteAuthRepository(this._dataSource);

  final AuthDataSource _dataSource;

  @override
  Stream<AuthUser?> watchUser() =>
      _dataSource.authStateChanges().map((user) => user?.toDomain());

  @override
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) => _run(
    () => _dataSource.signInWithEmailAndPassword(
      email: email,
      password: password,
    ),
  );

  @override
  Future<void> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) => _run(
    () => _dataSource.createUserWithEmailAndPassword(
      name: name,
      email: email,
      password: password,
    ),
  );

  @override
  Future<void> signInWithGoogle() => _run(
    _dataSource.signInWithGoogle,
    ignoredCode: AuthDataSourceException.canceled,
  );

  // Ignorar o usuário inexistente evita revelar quais e-mails têm conta.
  @override
  Future<void> sendPasswordReset(String email) => _run(
    () => _dataSource.sendPasswordResetEmail(email),
    ignoredCode: 'user-not-found',
  );

  @override
  Future<void> signOut() => _run(_dataSource.signOut);

  Future<void> _run(
    Future<void> Function() operation, {
    String? ignoredCode,
  }) async {
    try {
      await operation();
    } on AuthDataSourceException catch (exception) {
      if (exception.code != ignoredCode) throw _failureFrom(exception.code);
    } on Exception {
      throw AuthFailure.unknown;
    }
  }

  AuthFailure _failureFrom(String code) => switch (code) {
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' => AuthFailure.invalidCredentials,
    'invalid-email' => AuthFailure.invalidEmail,
    'email-already-in-use' => AuthFailure.emailAlreadyInUse,
    'weak-password' => AuthFailure.weakPassword,
    'user-disabled' => AuthFailure.userDisabled,
    'too-many-requests' => AuthFailure.tooManyRequests,
    'network-request-failed' => AuthFailure.network,
    _ => AuthFailure.unknown,
  };
}
