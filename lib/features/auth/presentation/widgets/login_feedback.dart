import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';
import '../auth_failure_message.dart';
import '../login_state.dart';
import 'auth_message.dart';

class LoginFeedback extends StatelessWidget {
  const LoginFeedback({super.key, required this.state});

  final LoginState state;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      LoginIdle() || LoginSubmitting() => const SizedBox.shrink(),
      LoginFailed(:final failure) => AuthMessage(
        failure.message,
        color: AppColors.error,
      ),
      LoginPasswordResetSent() => const AuthMessage(
        'Se houver uma conta com este e-mail, você receberá um link para '
        'criar uma nova senha.',
        color: AppColors.accent,
      ),
    };
  }
}
