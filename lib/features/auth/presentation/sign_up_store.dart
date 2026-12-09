import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth_providers.dart';
import '../domain/auth_failure.dart';
import '../domain/auth_repository.dart';
import 'sign_up_state.dart';

final signUpStoreProvider =
    NotifierProvider.autoDispose<SignUpStore, SignUpState>(SignUpStore.new);

class SignUpStore extends Notifier<SignUpState> {
  @override
  SignUpState build() => const SignUpIdle();

  Future<void> signUpWithEmail(String name, String email, String password) =>
      _submit(
        SignUpAction.email,
        (repository) => repository.signUpWithEmail(
          name: name,
          email: email,
          password: password,
        ),
      );

  Future<void> signUpWithGoogle() => _submit(
    SignUpAction.google,
    (repository) => repository.signInWithGoogle(),
  );

  Future<void> _submit(
    SignUpAction action,
    Future<void> Function(AuthRepository repository) operation,
  ) async {
    if (state is SignUpSubmitting) return;
    state = SignUpSubmitting(action);

    SignUpState result;
    try {
      await operation(ref.read(authRepositoryProvider));
      result = const SignUpIdle();
    } on AuthFailure catch (failure) {
      result = SignUpFailed(failure);
    }
    if (ref.mounted) state = result;
  }
}
