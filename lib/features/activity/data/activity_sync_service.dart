import 'dart:async';
import 'dart:developer';

import '../../../core/sync/sync_conflict.dart';
import 'activity_conflict.dart';
import 'local/activity_entity.dart';
import 'local/activity_local_data_source.dart';
import 'remote/activity_remote_data_source.dart';

class ActivitySyncService {
  ActivitySyncService({
    required this._local,
    required this._remote,
    this._now = DateTime.now,
  });

  final ActivityLocalDataSource _local;
  final ActivityRemoteDataSource _remote;
  final DateTime Function() _now;

  Future<bool> sync() async {
    await _pull();
    await _push();
    return (await _local.listPendingSync()).isEmpty;
  }

  Future<void> _pull() async {
    final changes = await _remote.fetchChanges(
      after: await _local.readPullCursor(),
    );
    for (final change in changes) {
      final local = await _local.findForSync(change.activityId);
      final needsPoints =
          !change.isDeleted &&
          ActivityConflict.resolve(local, change) == SyncConflict.useRemote;

      await _local.applyRemote(
        change,
        points: needsPoints
            ? await _remote.fetchPoints(
                change.activityId,
                afterSequence: local?.syncedSequence,
              )
            : const [],
        at: _now(),
      );
      await _local.savePullCursor(change.cursor);
    }
  }

  Future<void> _push() async {
    for (final activity in await _local.listPendingSync()) {
      try {
        await (activity.isDeleted
            ? _pushDeletion(activity)
            : _pushActivity(activity));
      } on TimeoutException {
        rethrow;
      } on Exception catch (error, stackTrace) {
        log(
          'Falha ao enviar a atividade ${activity.activityId}',
          name: 'sync',
          error: error,
          stackTrace: stackTrace,
        );
      }
    }
  }

  Future<void> _pushActivity(ActivityEntity activity) async {
    final id = activity.activityId;
    final limit = _remote.maxPointsPerPush;
    var sent = activity.syncedSequence;

    while (true) {
      final points = await _local.listPoints(
        id,
        afterSequence: sent,
        limit: limit,
      );
      final isLast = points.length < limit;
      await (isLast
          ? _remote.pushActivity(activity, points)
          : _remote.pushPoints(id, points));

      final marked = await _local.markPointsSynced(id, points, after: sent);
      if (!marked) return;
      if (isLast) return _local.markSynced(activity, at: _now());
      sent = points.last.sequence;
    }
  }

  Future<void> _pushDeletion(ActivityEntity activity) async {
    await _remote.pushDeletion(activity);
    await _local.purgeDeleted(activity);
  }
}
