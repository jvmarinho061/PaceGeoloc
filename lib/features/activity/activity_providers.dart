import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database_provider.dart';
import '../auth/auth_providers.dart';
import 'data/activity_sync_scheduler.dart';
import 'data/activity_sync_service.dart';
import 'data/local/activity_local_data_source.dart';
import 'data/remote/activity_remote_data_source.dart';
import 'data/remote/firestore_activity_data_source.dart';

final _userIdProvider = Provider<String?>(
  (ref) => ref.watch(authSessionProvider).value?.id,
);

final activityLocalDataSourceProvider = Provider<ActivityLocalDataSource?>((
  ref,
) {
  final userId = ref.watch(_userIdProvider);
  if (userId == null) return null;
  return ActivityLocalDataSource(ref.watch(databaseProvider), userId: userId);
});

final activityRemoteDataSourceProvider = Provider<ActivityRemoteDataSource?>((
  ref,
) {
  final userId = ref.watch(_userIdProvider);
  if (userId == null) return null;
  return FirestoreActivityDataSource(
    FirebaseFirestore.instance,
    userId: userId,
  );
});

final activitySyncProvider = Provider<ActivitySyncScheduler?>((ref) {
  final local = ref.watch(activityLocalDataSourceProvider);
  final remote = ref.watch(activityRemoteDataSourceProvider);
  if (local == null || remote == null) return null;

  final service = ActivitySyncService(local: local, remote: remote);
  final scheduler = ActivitySyncScheduler(service.sync);
  ref.onDispose(scheduler.dispose);
  unawaited(scheduler.syncNow());
  return scheduler;
});
