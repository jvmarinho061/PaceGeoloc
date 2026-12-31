import 'dart:async';
import 'dart:developer';

import 'local/goal_local_data_source.dart';
import 'remote/goal_remote_data_source.dart';

class GoalSyncService {
  const GoalSyncService({
    required this._local,
    required this._remote,
    required this._onPulled,
  });

  final GoalLocalDataSource _local;
  final GoalRemoteDataSource _remote;

  final void Function() _onPulled;

  Future<bool> sync() async {
    await _pull();
    await _push();
    return (await _local.listPendingSync()).isEmpty;
  }

  Future<void> _pull() async {
    var changed = false;
    for (final goal in await _remote.fetchGoals()) {
      if (await _local.applyRemote(goal)) changed = true;
    }
    if (changed) _onPulled();
  }

  Future<void> _push() async {
    for (final goal in await _local.listPendingSync()) {
      try {
        await _remote.pushGoal(goal);
        await _local.markSynced(goal);
      } on TimeoutException {
        rethrow;
      } on Exception catch (error, stackTrace) {
        log(
          'Falha ao enviar a meta ${goal.period.name}',
          name: 'sync',
          error: error,
          stackTrace: stackTrace,
        );
      }
    }
  }
}
