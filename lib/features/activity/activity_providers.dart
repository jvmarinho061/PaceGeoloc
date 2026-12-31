import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database_provider.dart';
import '../auth/auth_providers.dart';
import 'data/activity_sync_scheduler.dart';
import 'data/activity_sync_service.dart';
import 'data/local/activity_local_data_source.dart';
import 'data/local_activity_repository.dart';
import 'data/remote/activity_remote_data_source.dart';
import 'data/remote/firestore_activity_data_source.dart';
import 'domain/activity_repository.dart';
import 'domain/run_history.dart';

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

final activityRevisionProvider = NotifierProvider<ActivityRevision, int>(
  ActivityRevision.new,
);

class ActivityRevision extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final activityRepositoryProvider = Provider<ActivityRepository?>((ref) {
  final local = ref.watch(activityLocalDataSourceProvider);
  return local == null ? null : LocalActivityRepository(local);
});

final runHistoryProvider = FutureProvider.autoDispose<RunHistory?>(
  (ref) async {
    final repository = ref.watch(activityRepositoryProvider);
    ref.watch(activityRevisionProvider);
    // A semana muda com o dia, então recalcula ao voltar para o app.
    final lifecycle = AppLifecycleListener(onResume: ref.invalidateSelf);
    ref.onDispose(lifecycle.dispose);
    return repository?.fetchHistory();
  },
  // A tela já oferece "Tentar novamente", então o erro aparece de imediato.
  retry: (_, _) => null,
);

final activitySyncProvider = Provider<ActivitySyncScheduler?>((ref) {
  final local = ref.watch(activityLocalDataSourceProvider);
  final remote = ref.watch(activityRemoteDataSourceProvider);
  if (local == null || remote == null) return null;

  final service = ActivitySyncService(local: local, remote: remote);
  final scheduler = ActivitySyncScheduler(() async {
    try {
      return await service.sync();
    } finally {
      // Mesmo com falha no envio, o pull pode ter trazido atividades.
      if (ref.mounted) ref.read(activityRevisionProvider.notifier).bump();
    }
  });
  ref.onDispose(scheduler.dispose);
  unawaited(scheduler.syncNow());
  return scheduler;
});
