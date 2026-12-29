import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'auth_data_source.dart';
import 'auth_user_dto.dart';

class FirebaseAuthDataSource implements AuthDataSource {
  FirebaseAuthDataSource({FirebaseAuth? auth, GoogleSignIn? googleSignIn})
    : _auth = auth ?? FirebaseAuth.instance,
      _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;

  // O google_sign_in exige uma única inicialização antes de qualquer chamada.
  Future<void>? _googleInitialization;

  // userChanges também emite quando o displayName é atualizado no cadastro.
  @override
  Stream<AuthUserDto?> authStateChanges() => _auth.userChanges().map(
    (user) => user == null
        ? null
        : AuthUserDto(
            uid: user.uid,
            email: user.email,
            displayName: user.displayName,
          ),
  );

  @override
  Future<void> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) => _guard(
    () => _auth.signInWithEmailAndPassword(email: email, password: password),
  );

  @override
  Future<void> createUserWithEmailAndPassword({
    required String name,
    required String email,
    required String password,
  }) => _guard(() async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await credential.user?.updateDisplayName(name);
  });

  @override
  Future<void> signInWithGoogle() => _guard(() async {
    await _initializeGoogle();
    final account = await _googleSignIn.authenticate();
    final credential = GoogleAuthProvider.credential(
      idToken: account.authentication.idToken,
    );
    await _auth.signInWithCredential(credential);
  });

  // Se a inicialização falhar, a próxima tentativa tenta de novo.
  Future<void> _initializeGoogle() => _googleInitialization ??= _googleSignIn
      .initialize()
      .onError((Object error, StackTrace stackTrace) {
        _googleInitialization = null;
        Error.throwWithStackTrace(error, stackTrace);
      });

  @override
  Future<void> sendPasswordResetEmail(String email) =>
      _guard(() => _auth.sendPasswordResetEmail(email: email));

  @override
  Future<void> signOut() => _guard(() async {
    await _auth.signOut();
    try {
      await _initializeGoogle();
      await _googleSignIn.signOut();
    } on Exception {
      return;
    }
  });

  Future<void> _guard(Future<void> Function() operation) async {
    try {
      await operation();
    } on FirebaseAuthException catch (exception) {
      throw AuthDataSourceException(exception.code);
    } on GoogleSignInException catch (exception) {
      throw AuthDataSourceException(switch (exception.code) {
        GoogleSignInExceptionCode.canceled ||
        GoogleSignInExceptionCode.interrupted =>
          AuthDataSourceException.canceled,
        _ => 'google-sign-in-failed',
      });
    }
  }
}
