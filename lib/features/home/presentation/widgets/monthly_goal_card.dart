import 'package:material_ui/material_ui.dart';

import '../../../../core/formatters/date_formatter.dart';
import '../../../../core/formatters/run_formatter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/icon_badge.dart';
import '../../domain/distance_goal.dart';

class MonthlyGoalCard extends StatelessWidget {
  const MonthlyGoalCard({super.key, required this.goal, required this.month});

  final DistanceGoal goal;
  final DateTime month;

  String get _description {
    final completed = RunFormatter.kilometers(goal.completedKm);
    final target = RunFormatter.kilometers(goal.targetKm);
    return '$completed de $target km em ${DateFormatter.month(month)}';
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 16),
      child: Column(
        spacing: 10,
        children: [
          Row(
            spacing: 9,
            children: [
              const IconBadge(icon: AppIcons.target, padding: 7, radius: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 1,
                  children: [
                    const Text('Meta mensal', style: AppTextStyles.cardTitle),
                    Text(_description, style: AppTextStyles.caption),
                  ],
                ),
              ),
              Text(
                RunFormatter.percentage(goal.progress),
                style: AppTextStyles.percentage,
              ),
            ],
          ),
          LinearProgressIndicator(
            value: goal.progress.clamp(0, 1),
            minHeight: 6,
            color: AppColors.accent,
            backgroundColor: AppColors.progressTrack,
            borderRadius: BorderRadius.circular(3),
          ),
        ],
      ),
    );
  }
}
