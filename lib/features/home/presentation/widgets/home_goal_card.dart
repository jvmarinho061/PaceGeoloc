import 'package:flutter/widgets.dart';

import '../../../../core/formatters/run_formatter.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/icon_badge.dart';
import '../../../goals/domain/goals_overview.dart';
import '../../../goals/presentation/goal_labels.dart';
import '../../../goals/presentation/widgets/goal_progress_bar.dart';

class HomeGoalCard extends StatelessWidget {
  const HomeGoalCard({super.key, required this.goal, required this.today});

  final GoalProgress goal;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final GoalProgress(:period, :distance) = goal;

    return AppCard(
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 16),
      child: Column(
        spacing: 10,
        children: [
          Row(
            spacing: 9,
            children: [
              IconBadge(icon: period.icon, padding: 7, radius: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 1,
                  children: [
                    Text(period.title, style: AppTextStyles.cardTitle),
                    Text(
                      period.summary(distance, today),
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              Text(
                RunFormatter.percentage(distance.progress),
                style: AppTextStyles.percentage,
              ),
            ],
          ),
          GoalProgressBar(progress: distance.progress),
        ],
      ),
    );
  }
}
