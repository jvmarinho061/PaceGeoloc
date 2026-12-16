import 'local/activity_entity.dart';
import 'local/sync_status.dart';
import 'remote/remote_activity.dart';

enum ActivityConflict {
  nothing,
  keepLocal,
  useRemote;

  static ActivityConflict resolve(
    ActivityEntity? local,
    RemoteActivity remote,
  ) {
    if (local == null) return remote.isDeleted ? nothing : useRemote;
    if (local.updatedAt.isAtSameMomentAs(remote.updatedAt)) return nothing;

    final hasNewerEdit =
        local.syncStatus == SyncStatus.pending &&
        local.updatedAt.isAfter(remote.updatedAt);
    return hasNewerEdit ? keepLocal : useRemote;
  }
}
