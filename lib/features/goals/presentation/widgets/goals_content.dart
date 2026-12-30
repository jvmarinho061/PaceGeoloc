import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/section_header.dart';
import '../../domain/goals_overview.dart';
import 'goal_card.dart';
import 'goals_header.dart';
import 'goals_intro_card.dart';

class GoalsContent extends StatelessWidget {
  const GoalsContent({
    super.key,
    required this.overview,
    required this.onAddPressed,
    this.onRetry,
  });

  final GoalsOverview? overview;
  final VoidCallback onAddPressed;

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final overview = this.overview;
    final onRetry = this.onRetry;

    return SingleChildScrollView(
      padding: AppInsets.page,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xl,
        children: [
          GoalsHeader(onAddPressed: onAddPressed),
          const GoalsIntroCard(),
          if (onRetry != null)
            Column(
              spacing: AppSpacing.sm,
              children: [
                const Text(
                  'Não foi possível carregar suas metas.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body,
                ),
                TextButton(
                  onPressed: onRetry,
                  child: const Text('Tentar novamente'),
                ),
              ],
            )
          else if (overview != null && overview.goals.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                const SectionHeader(
                  title: 'Minhas metas',
                  detail: 'Por distância',
                ),
                for (final goal in overview.goals)
                  GoalCard(
                    key: ValueKey(goal.period),
                    goal: goal,
                    today: overview.today,
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
