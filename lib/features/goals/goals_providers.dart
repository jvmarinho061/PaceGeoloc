import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database_provider.dart';
import '../activity/activity_providers.dart';
import 'data/local/goal_local_data_source.dart';
import 'data/local_goal_repository.dart';
import 'domain/goal_repository.dart';
import 'domain/goals_overview.dart';

final goalRepositoryProvider = Provider<GoalRepository?>((ref) {
  final activities = ref.watch(activityLocalDataSourceProvider);
  if (activities == null) return null;
  return LocalGoalRepository(
    GoalLocalDataSource(ref.watch(databaseProvider), userId: activities.userId),
    activities,
  );
});

final goalsOverviewProvider = FutureProvider.autoDispose<GoalsOverview?>(
  (ref) async {
    final repository = ref.watch(goalRepositoryProvider);
    ref.watch(activityRevisionProvider);
    final lifecycle = AppLifecycleListener(onResume: ref.invalidateSelf);
    ref.onDispose(lifecycle.dispose);
    return repository?.fetchOverview();
  },
  retry: (_, _) => null,
);
