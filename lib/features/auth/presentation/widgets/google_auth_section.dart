import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../login_state.dart';
import 'login_button.dart';

class GoogleLoginSection extends StatelessWidget {
  const GoogleLoginSection({
    super.key,
    required this.state,
    required this.onPressed,
  });

  final LoginState state;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Row(
          spacing: 12,
          children: [
            const Expanded(child: _Line()),
            Text(
              'ou',
              style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w500),
            ),
            const Expanded(child: _Line()),
          ],
        ),
        LoginButton.google(
          label: 'Continuar com o Google',
          isLoading: state.isRunning(LoginAction.google),
          onPressed: state is LoginSubmitting ? null : onPressed,
        ),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 1,
      child: ColoredBox(color: AppColors.surfaceHighlightBorder),
    );
  }
}
