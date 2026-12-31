import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/goal_period.dart';
import '../goals_providers.dart';
import 'widgets/add_goal_sheet.dart';
import 'widgets/goals_content.dart';

class GoalsPage extends ConsumerWidget {
  const GoalsPage({super.key});

  Future<void> _addGoal(BuildContext context, WidgetRef ref) {
    final overview = ref.read(goalsOverviewProvider).value;

    return AddGoalSheet.show(
      context,
      targetsKm: {
        for (final period in GoalPeriod.values)
          period: ?overview?.targetKmOf(period),
      },
      onSave: (period, targetKm) async {
        await ref.read(goalRepositoryProvider)?.save(period, targetKm);
        if (!context.mounted) return;
        ref.invalidate(goalsOverviewProvider);
        unawaited(ref.read(goalSyncProvider)?.syncNow());
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(goalsOverviewProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: GoalsContent(
          overview: overview.value,
          onAddPressed: () => _addGoal(context, ref),
          onRetry: overview.hasError && !overview.isLoading
              ? () => ref.invalidate(goalsOverviewProvider)
              : null,
        ),
      ),
    );
  }
}
