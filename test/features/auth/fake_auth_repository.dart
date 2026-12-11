import 'dart:async';

import 'package:project/features/auth/domain/auth_repository.dart';
import 'package:project/features/auth/domain/auth_user.dart';

class FakeAuthRepository implements AuthRepository {
  final _session = StreamController<AuthUser?>()..add(null);
  final calls = <String>[];

  /// Resposta das operações; por padrão, elas são concluídas sem criar sessão.
  Future<void> Function() answer = () async {};

  void startSession() => _session.add(const AuthUser(id: '1'));

  @override
  Stream<AuthUser?> watchUser() => _session.stream;

  @override
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) {
    calls.add('entrar $email $password');
    return answer();
  }

  @override
  Future<void> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) {
    calls.add('cadastrar $name $email $password');
    return answer();
  }

  @override
  Future<void> signInWithGoogle() {
    calls.add('google');
    return answer();
  }

  @override
  Future<void> sendPasswordReset(String email) {
    calls.add('redefinir $email');
    return answer();
  }

  @override
  Future<void> signOut() async {
    calls.add('sair');
    await answer();
    _session.add(null);
  }
}
