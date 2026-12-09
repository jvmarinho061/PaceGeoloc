import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import 'auth_button.dart';

class GoogleAuthSection extends StatelessWidget {
  const GoogleAuthSection({
    super.key,
    required this.isLoading,
    required this.onPressed,
  });

  final bool isLoading;

  /// Nulo enquanto outra ação está em andamento.
  final VoidCallback? onPressed;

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
        AuthButton.google(
          label: 'Continuar com o Google',
          isLoading: isLoading,
          onPressed: onPressed,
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
