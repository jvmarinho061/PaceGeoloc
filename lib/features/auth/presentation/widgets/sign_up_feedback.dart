import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';
import '../auth_failure_message.dart';
import '../sign_up_state.dart';
import 'auth_message.dart';

class SignUpFeedback extends StatelessWidget {
  const SignUpFeedback({super.key, required this.state});

  final SignUpState state;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      SignUpIdle() || SignUpSubmitting() => const SizedBox.shrink(),
      SignUpFailed(:final failure) => AuthMessage(
        failure.message,
        color: AppColors.error,
      ),
    };
  }
}
