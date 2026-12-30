import 'package:flutter/widgets.dart';

import '../../../../core/formatters/run_formatter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/icon_badge.dart';
import '../../domain/goals_overview.dart';
import '../goal_labels.dart';
import 'goal_progress_bar.dart';

class GoalCard extends StatelessWidget {
  const GoalCard({super.key, required this.goal, required this.today});

  final GoalProgress goal;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final GoalProgress(:period, :distance) = goal;
    final completed = RunFormatter.kilometers(distance.completedKm);
    final target = RunFormatter.kilometers(distance.targetKm);

    return AppCard(
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Row(
            spacing: 10,
            children: [
              IconBadge(icon: period.icon, padding: 8.5, radius: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 1,
                  children: [
                    Text(period.title, style: AppTextStyles.cardTitle),
                    Text(
                      period.intervalLabel(today),
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              Text(
                RunFormatter.percentage(distance.progress),
                style: AppTextStyles.cardPercentage,
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 7,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '$completed km',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    TextSpan(text: ' de $target km'),
                  ],
                ),
                style: AppTextStyles.bodySmall,
              ),
              GoalProgressBar(progress: distance.progress),
            ],
          ),
        ],
      ),
    );
  }
}
