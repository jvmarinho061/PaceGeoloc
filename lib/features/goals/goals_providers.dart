import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database_provider.dart';
import '../../core/sync/sync_scheduler.dart';
import '../activity/activity_providers.dart';
import '../auth/auth_providers.dart';
import 'data/goal_sync_service.dart';
import 'data/local/goal_local_data_source.dart';
import 'data/local_goal_repository.dart';
import 'data/remote/firestore_goal_data_source.dart';
import 'data/remote/goal_remote_data_source.dart';
import 'domain/goal_repository.dart';
import 'domain/goals_overview.dart';

final goalLocalDataSourceProvider = Provider<GoalLocalDataSource?>((ref) {
  final userId = ref.watch(userIdProvider);
  if (userId == null) return null;
  return GoalLocalDataSource(ref.watch(databaseProvider), userId: userId);
});

final goalRemoteDataSourceProvider = Provider<GoalRemoteDataSource?>((ref) {
  final userId = ref.watch(userIdProvider);
  if (userId == null) return null;
  return FirestoreGoalDataSource(FirebaseFirestore.instance, userId: userId);
});

final goalRepositoryProvider = Provider<GoalRepository?>((ref) {
  final activities = ref.watch(activityLocalDataSourceProvider);
  if (activities == null) return null;
  final goals = ref.watch(goalLocalDataSourceProvider);
  return goals == null ? null : LocalGoalRepository(goals, activities);
});

final goalsOverviewProvider = FutureProvider.autoDispose<GoalsOverview?>((
  ref,
) async {
  final repository = ref.watch(goalRepositoryProvider);
  ref.watch(activityRevisionProvider);
  final lifecycle = AppLifecycleListener(onResume: ref.invalidateSelf);
  ref.onDispose(lifecycle.dispose);
  return repository?.fetchOverview();
}, retry: (_, _) => null);

final goalSyncProvider = Provider<SyncScheduler?>((ref) {
  final local = ref.watch(goalLocalDataSourceProvider);
  final remote = ref.watch(goalRemoteDataSourceProvider);
  if (local == null || remote == null) return null;

  final service = GoalSyncService(
    local: local,
    remote: remote,
    onPulled: () {
      // A sessão pode ter mudado enquanto o servidor respondia.
      if (ref.mounted) ref.invalidate(goalsOverviewProvider);
    },
  );
  final scheduler = SyncScheduler(service.sync);
  ref.onDispose(scheduler.dispose);
  unawaited(scheduler.syncNow());
  return scheduler;
});
