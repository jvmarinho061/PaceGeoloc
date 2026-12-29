import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../domain/home_summary.dart';
import 'home_header.dart';
import 'last_run_section.dart';
import 'monthly_goal_card.dart';
import 'weekly_progress_card.dart';
import 'weekly_stats_section.dart';

class HomeContent extends StatelessWidget {
  const HomeContent({
    super.key,
    required this.summary,
    required this.runnerName,
    required this.onRunPressed,
  });

  final HomeSummary summary;
  final String runnerName;
  final VoidCallback onRunPressed;

  @override
  Widget build(BuildContext context) {
    final lastRun = summary.lastRun;

    return SingleChildScrollView(
      padding: AppInsets.page,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 20,
        children: [
          HomeHeader(
            runnerName: runnerName,
            today: summary.today,
            onRunPressed: onRunPressed,
          ),
          WeeklyProgressCard(week: summary.week, today: summary.today),
          WeeklyStatsSection(week: summary.week),
          MonthlyGoalCard(goal: summary.monthlyGoal, month: summary.today),
          if (lastRun != null)
            LastRunSection(run: lastRun, today: summary.today),
        ],
      ),
    );
  }
}
