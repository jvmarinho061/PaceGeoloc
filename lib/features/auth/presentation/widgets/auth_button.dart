import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_icon.dart';

class AuthButton extends StatelessWidget {
  const AuthButton.primary({
    super.key,
    required this.label,
    required this.isLoading,
    required this.onPressed,
  }) : icon = null,
       labelStyle = AppTextStyles.buttonLarge,
       color = AppColors.accent,
       borderColor = null;

  const AuthButton.google({
    super.key,
    required this.label,
    required this.isLoading,
    required this.onPressed,
  }) : icon = AppIcons.google,
       labelStyle = AppTextStyles.googleButton,
       color = AppColors.googleSurface,
       borderColor = AppColors.googleBorder;

  final String label;
  final bool isLoading;
  final VoidCallback? onPressed;
  final AppIcons? icon;
  final TextStyle labelStyle;
  final Color color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final borderColor = this.borderColor;

    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: color,
        disabledBackgroundColor: color,
        foregroundColor: labelStyle.color,
        minimumSize: const Size.fromHeight(50),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        side: borderColor == null ? null : BorderSide(color: borderColor),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: isLoading ? _buildProgress() : _buildLabel(),
    );
  }

  Widget _buildProgress() {
    return SizedBox.square(
      dimension: 20,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        color: labelStyle.color,
        semanticsLabel: 'Carregando',
      ),
    );
  }

  Widget _buildLabel() {
    final icon = this.icon;

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 10,
      children: [
        if (icon != null) AppIcon(icon),
        Flexible(child: Text(label, style: labelStyle)),
      ],
    );
  }
}
