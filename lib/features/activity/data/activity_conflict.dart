import '../../../core/sync/sync_conflict.dart';
import 'local/activity_entity.dart';
import 'remote/remote_activity.dart';

abstract final class ActivityConflict {
  static SyncConflict resolve(ActivityEntity? local, RemoteActivity remote) {
    if (local == null) {
      return remote.isDeleted ? SyncConflict.nothing : SyncConflict.useRemote;
    }
    return SyncConflict.resolve(
      localUpdatedAt: local.updatedAt,
      localStatus: local.syncStatus,
      remoteUpdatedAt: remote.updatedAt,
    );
  }
}
