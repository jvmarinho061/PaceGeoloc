import 'package:sqflite/sqflite.dart';

import 'activity_entity.dart';
import 'activity_point_entity.dart';
import 'sync_status.dart';

class ActivityLocalDataSource {
  const ActivityLocalDataSource(this._db);

  final Database _db;

  static const _byId = '${ActivityEntity.colActivityId} = ?';

  Future<void> saveActivity(ActivityEntity activity) {
    return _db.transaction((txn) async {
      final updated = await txn.update(
        ActivityEntity.table,
        activity.toMap(),
        where: _byId,
        whereArgs: [activity.activityId],
      );
      if (updated == 0) {
        await txn.insert(ActivityEntity.table, activity.toMap());
      }
    });
  }

  Future<void> addPoints(List<ActivityPointEntity> points) async {
    if (points.isEmpty) return;
    final batch = _db.batch();
    for (final point in points) {
      batch.insert(ActivityPointEntity.table, point.toMap());
    }
    await batch.commit(noResult: true);
  }

  Future<ActivityEntity?> findActivity(String activityId) async {
    final rows = await _db.query(
      ActivityEntity.table,
      where: _byId,
      whereArgs: [activityId],
      limit: 1,
    );
    return rows.isEmpty ? null : ActivityEntity.fromMap(rows.first);
  }

  Future<List<ActivityEntity>> listActivities() async {
    final rows = await _db.query(
      ActivityEntity.table,
      orderBy: '${ActivityEntity.colStartedAt} DESC',
    );
    return rows.map(ActivityEntity.fromMap).toList();
  }

  Future<List<ActivityPointEntity>> listPoints(String activityId) async {
    final rows = await _db.query(
      ActivityPointEntity.table,
      where: '${ActivityPointEntity.colActivityId} = ?',
      whereArgs: [activityId],
      orderBy: ActivityPointEntity.colSequence,
    );
    return rows.map(ActivityPointEntity.fromMap).toList();
  }

  Future<List<ActivityEntity>> listPendingSync() async {
    final rows = await _db.query(
      ActivityEntity.table,
      where: '${ActivityEntity.colSyncStatus} = ?',
      whereArgs: [SyncStatus.pending.name],
      orderBy: ActivityEntity.colCreatedAt,
    );
    return rows.map(ActivityEntity.fromMap).toList();
  }

  Future<void> markSynced(String activityId, {required DateTime at}) async {
    await _db.update(
      ActivityEntity.table,
      {
        ActivityEntity.colSyncStatus: SyncStatus.synced.name,
        ActivityEntity.colUpdatedAt: at.millisecondsSinceEpoch,
      },
      where: _byId,
      whereArgs: [activityId],
    );
  }

  Future<void> deleteActivity(String activityId) async {
    await _db.delete(
      ActivityEntity.table,
      where: _byId,
      whereArgs: [activityId],
    );
  }
}
