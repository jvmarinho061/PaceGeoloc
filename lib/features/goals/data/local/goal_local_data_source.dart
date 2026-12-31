import 'package:sqflite/sqflite.dart';

import '../../../../core/sync/sync_conflict.dart';
import '../../../../core/sync/sync_status.dart';
import '../../domain/goal_period.dart';
import '../remote/remote_goal.dart';
import 'goal_entity.dart';

/// Metas de uma única conta: toda consulta é filtrada por [userId].
class GoalLocalDataSource {
  const GoalLocalDataSource(this._db, {required this.userId});

  static const _owned = '${GoalEntity.colUserId} = ?';

  final Database _db;
  final String userId;

  Future<List<GoalEntity>> listGoals() => _list(_owned, [userId]);

  Future<List<GoalEntity>> listPendingSync() => _list(
    '$_owned AND ${GoalEntity.colSyncStatus} = ?',
    [userId, SyncStatus.pending.name],
  );

  Future<void> saveGoal(
    GoalPeriod period,
    double targetKm, {
    required DateTime at,
  }) {
    return _db.transaction((txn) async {
      final previous = await _find(txn, period);
      await _write(
        txn,
        GoalEntity(
          userId: userId,
          period: period,
          targetKm: targetKm,
          updatedAt: _versionAfter(previous?.updatedAt, at),
        ),
      );
    });
  }

  /// Só marca se a meta não mudou desde que [sent] foi lida para o envio.
  Future<void> markSynced(GoalEntity sent) async {
    await _db.update(
      GoalEntity.table,
      {GoalEntity.colSyncStatus: SyncStatus.synced.name},
      where:
          '$_owned AND ${GoalEntity.colPeriod} = ? '
          'AND ${GoalEntity.colUpdatedAt} = ?',
      whereArgs: [
        userId,
        sent.period.name,
        sent.updatedAt.millisecondsSinceEpoch,
      ],
    );
  }

  /// Grava a meta do servidor, se ela vencer a local. Diz se gravou.
  Future<bool> applyRemote(RemoteGoal remote) {
    return _db.transaction((txn) async {
      final local = await _find(txn, remote.period);
      if (local != null &&
          SyncConflict.resolve(
                localUpdatedAt: local.updatedAt,
                localStatus: local.syncStatus,
                remoteUpdatedAt: remote.updatedAt,
              ) !=
              SyncConflict.useRemote) {
        return false;
      }
      await _write(
        txn,
        GoalEntity(
          userId: userId,
          period: remote.period,
          targetKm: remote.targetKm,
          updatedAt: remote.updatedAt,
          syncStatus: SyncStatus.synced,
        ),
      );
      return true;
    });
  }

  // A data é também a versão: cada edição precisa ser mais nova que a anterior,
  // mesmo com o relógio atrasado. O banco guarda só até milissegundos.
  static DateTime _versionAfter(DateTime? previous, DateTime at) {
    final now = DateTime.fromMillisecondsSinceEpoch(at.millisecondsSinceEpoch);
    if (previous == null || now.isAfter(previous)) return now;
    return previous.add(const Duration(milliseconds: 1));
  }

  Future<List<GoalEntity>> _list(String where, List<Object> args) async {
    final rows = await _db.query(
      GoalEntity.table,
      where: where,
      whereArgs: args,
    );
    return rows.map(GoalEntity.fromMap).toList();
  }

  Future<GoalEntity?> _find(DatabaseExecutor db, GoalPeriod period) async {
    final rows = await db.query(
      GoalEntity.table,
      where: '$_owned AND ${GoalEntity.colPeriod} = ?',
      whereArgs: [userId, period.name],
    );
    return rows.isEmpty ? null : GoalEntity.fromMap(rows.first);
  }

  // REPLACE é seguro aqui: a tabela de metas não tem filhas.
  Future<void> _write(DatabaseExecutor db, GoalEntity goal) async {
    await db.insert(
      GoalEntity.table,
      goal.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
