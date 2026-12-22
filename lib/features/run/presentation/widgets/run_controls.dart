import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class RunControls extends StatelessWidget {
  const RunControls({
    super.key,
    required this.isPaused,
    required this.onTogglePause,
    required this.onFinish,
  });

  final bool isPaused;
  final VoidCallback onTogglePause;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 10,
      children: [
        Expanded(
          child: _ControlButton(
            icon: isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
            label: isPaused ? 'Retomar' : 'Pausar',
            color: AppColors.accent,
            foregroundColor: AppColors.onAccent,
            onPressed: onTogglePause,
          ),
        ),
        SizedBox(
          width: 120,
          child: _ControlButton(
            icon: Icons.crop_square_rounded,
            label: 'Encerrar',
            color: AppColors.surface,
            foregroundColor: AppColors.textPrimary,
            borderColor: AppColors.surfaceHighlightBorder,
            onPressed: onFinish,
          ),
        ),
      ],
    );
  }
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.foregroundColor,
    required this.onPressed,
    this.borderColor,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color foregroundColor;
  final Color? borderColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final borderColor = this.borderColor;

    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: color,
        foregroundColor: foregroundColor,
        minimumSize: const Size.fromHeight(53),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        side: borderColor == null ? null : BorderSide(color: borderColor),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          spacing: 8,
          children: [
            Icon(icon, size: 18),
            Text(
              label,
              style: AppTextStyles.buttonMedium.copyWith(
                color: foregroundColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
