import '../domain/auth_failure.dart';

enum SignUpAction { email, google }

sealed class SignUpState {
  const SignUpState();

  bool isRunning(SignUpAction action) => switch (this) {
    SignUpSubmitting(action: final running) => running == action,
    _ => false,
  };
}

class SignUpIdle extends SignUpState {
  const SignUpIdle();
}

class SignUpSubmitting extends SignUpState {
  const SignUpSubmitting(this.action);

  final SignUpAction action;
}

class SignUpFailed extends SignUpState {
  const SignUpFailed(this.failure);

  final AuthFailure failure;
}
