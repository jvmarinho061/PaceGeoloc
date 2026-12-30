import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

class GoalProgressBar extends StatelessWidget {
  const GoalProgressBar({super.key, required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return LinearProgressIndicator(
      value: progress.clamp(0, 1),
      minHeight: 6,
      color: AppColors.accent,
      backgroundColor: AppColors.progressTrack,
      borderRadius: BorderRadius.circular(3),
    );
  }
}
