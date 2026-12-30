import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../goals/domain/goals_overview.dart';
import '../../domain/home_summary.dart';
import 'home_goal_card.dart';
import 'home_header.dart';
import 'last_run_section.dart';
import 'weekly_progress_card.dart';
import 'weekly_stats_section.dart';

class HomeContent extends StatelessWidget {
  const HomeContent({
    super.key,
    required this.summary,
    required this.runnerName,
    required this.onRunPressed,
    this.goals,
  });

  final HomeSummary summary;
  final String runnerName;
  final VoidCallback onRunPressed;

  /// Nulo enquanto as metas não foram carregadas.
  final GoalsOverview? goals;

  @override
  Widget build(BuildContext context) {
    final lastRun = summary.lastRun;
    final overview = goals;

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
          if (overview != null && overview.goals.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                for (final goal in overview.goals)
                  HomeGoalCard(
                    key: ValueKey(goal.period),
                    goal: goal,
                    today: overview.today,
                  ),
              ],
            ),
          if (lastRun != null)
            LastRunSection(run: lastRun, today: summary.today),
        ],
      ),
    );
  }
}
