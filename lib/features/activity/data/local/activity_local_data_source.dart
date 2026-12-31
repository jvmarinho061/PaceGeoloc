import 'dart:math';

import 'package:sqflite/sqflite.dart';

import '../activity_conflict.dart';
import '../remote/remote_activity.dart';
import 'activity_entity.dart';
import 'activity_point_entity.dart';
import 'sync_cursor_entity.dart';
import '../../../../core/sync/sync_conflict.dart';
import '../../../../core/sync/sync_status.dart';

// Atividades de uma única conta. Toda consulta filtra por `userId`, para que
// contas diferentes no mesmo aparelho não se misturem.
class ActivityLocalDataSource {
  const ActivityLocalDataSource(this._db, {required this.userId});

  final Database _db;
  final String userId;

  static const _owned = '${ActivityEntity.colUserId} = ?';
  static const _ownedById = '$_owned AND ${ActivityEntity.colActivityId} = ?';
  static const _notDeleted = '${ActivityEntity.colDeletedAt} IS NULL';
  static const _pointsOfOwned =
      '${ActivityPointEntity.colActivityId} = ('
      'SELECT ${ActivityEntity.colActivityId} FROM ${ActivityEntity.table} '
      'WHERE $_ownedById AND $_notDeleted)';

  // Toda gravação da UI passa por aqui e deixa a atividade pendente. O que o
  // sync controla fica como está no banco, porque a UI pode ter uma cópia
  // antiga.
  Future<void> saveActivity(ActivityEntity activity) async {
    if (activity.userId != userId) {
      throw ArgumentError.value(
        activity.userId,
        'activity.userId',
        'a atividade é de outra conta',
      );
    }
    final values = activity.toMap()
      ..remove(ActivityEntity.colSyncedAt)
      ..remove(ActivityEntity.colSyncedSequence)
      ..remove(ActivityEntity.colDeletedAt)
      ..[ActivityEntity.colSyncStatus] = SyncStatus.pending.name;

    await _db.transaction((txn) async {
      final stored = await _find(txn, activity.activityId);
      if (stored == null) {
        await txn.insert(ActivityEntity.table, values);
      } else {
        await _edit(txn, stored, values, at: activity.updatedAt);
      }
    });
  }

  Future<void> addPoints(
    List<ActivityPointEntity> points, {
    required DateTime at,
  }) async {
    if (points.isEmpty) return;

    final firstSequences = <String, int>{};
    for (final point in points) {
      firstSequences.update(
        point.activityId,
        (first) => min(first, point.sequence),
        ifAbsent: () => point.sequence,
      );
    }

    await _db.transaction((txn) async {
      for (final MapEntry(key: activityId, value: first)
          in firstSequences.entries) {
        final stored = await _find(txn, activityId);
        if (stored == null || stored.isDeleted) {
          throw StateError('A atividade $activityId não existe nesta conta.');
        }
        final syncedSequence = stored.syncedSequence;
        await _edit(txn, stored, {
          // Um ponto atrasado precisa ser enviado mesmo que o servidor já
          // tenha os seguintes.
          if (syncedSequence != null && first <= syncedSequence)
            ActivityEntity.colSyncedSequence: first - 1,
        }, at: at);
      }
      await _insertPoints(txn, points);
    });
  }

  Future<ActivityEntity?> findActivity(String activityId) async {
    final activity = await _find(_db, activityId);
    return activity == null || activity.isDeleted ? null : activity;
  }

  Future<List<ActivityEntity>> listActivities() async {
    final rows = await _db.query(
      ActivityEntity.table,
      where: '$_owned AND $_notDeleted',
      whereArgs: [userId],
      orderBy: '${ActivityEntity.colStartedAt} DESC',
    );
    return rows.map(ActivityEntity.fromMap).toList();
  }

  Future<List<ActivityEntity>> listActivitiesBetween(
    DateTime from,
    DateTime to,
  ) async {
    const startedAt = ActivityEntity.colStartedAt;
    final rows = await _db.query(
      ActivityEntity.table,
      where: '$_owned AND $_notDeleted AND $startedAt >= ? AND $startedAt < ?',
      whereArgs: [
        userId,
        from.millisecondsSinceEpoch,
        to.millisecondsSinceEpoch,
      ],
    );
    return rows.map(ActivityEntity.fromMap).toList();
  }

  Future<List<ActivityPointEntity>> listPoints(
    String activityId, {
    int? afterSequence,
    int? limit,
  }) async {
    final rows = await _db.query(
      ActivityPointEntity.table,
      where: '$_pointsOfOwned AND ${ActivityPointEntity.colSequence} > ?',
      whereArgs: [userId, activityId, afterSequence ?? -1],
      orderBy: ActivityPointEntity.colSequence,
      limit: limit,
    );
    return rows.map(ActivityPointEntity.fromMap).toList();
  }

  // Exclusão lógica: a linha fica até o servidor saber da exclusão.
  Future<void> deleteActivity(String activityId, {required DateTime at}) {
    return _db.transaction((txn) async {
      final stored = await _find(txn, activityId);
      if (stored == null || stored.isDeleted) return;
      await _edit(txn, stored, {
        ActivityEntity.colDeletedAt: at.millisecondsSinceEpoch,
      }, at: at);
    });
  }

  // Inclui as excluídas, que também precisam chegar ao servidor.
  Future<List<ActivityEntity>> listPendingSync() async {
    final rows = await _db.query(
      ActivityEntity.table,
      where: '$_owned AND ${ActivityEntity.colSyncStatus} = ?',
      whereArgs: [userId, SyncStatus.pending.name],
      orderBy: ActivityEntity.colCreatedAt,
    );
    return rows.map(ActivityEntity.fromMap).toList();
  }

  // Só vale para a versão enviada: se a atividade mudou durante o envio, ela
  // continua pendente.
  Future<void> markSynced(ActivityEntity sent, {required DateTime at}) async {
    await _db.update(
      ActivityEntity.table,
      {
        ActivityEntity.colSyncStatus: SyncStatus.synced.name,
        ActivityEntity.colSyncedAt: at.millisecondsSinceEpoch,
      },
      where: '$_ownedById AND ${ActivityEntity.colUpdatedAt} = ?',
      whereArgs: [
        userId,
        sent.activityId,
        sent.updatedAt.millisecondsSinceEpoch,
      ],
    );
  }

  // Registra que o servidor já tem os pontos `sent`, lidos a partir de `after`.
  // Devolve false, sem registrar nada, se a atividade foi excluída ou se um
  // ponto entrou no meio desse intervalo durante o envio.
  Future<bool> markPointsSynced(
    String activityId,
    List<ActivityPointEntity> sent, {
    required int? after,
  }) {
    return _db.transaction((txn) async {
      final stored = await _find(txn, activityId);
      if (stored == null || stored.isDeleted) return false;
      if (stored.syncedSequence != after) return false;
      if (sent.isEmpty) return true;

      final last = sent.last.sequence;
      final stillSame =
          await _countPoints(txn, activityId, after: after, upTo: last) ==
          sent.length;
      if (!stillSame) return false;

      await _update(txn, activityId, {ActivityEntity.colSyncedSequence: last});
      return true;
    });
  }

  // Apaga de vez uma atividade cuja exclusão o servidor já confirmou. Os
  // pontos vão junto, pelo ON DELETE CASCADE.
  Future<void> purgeDeleted(ActivityEntity sent) async {
    await _db.delete(
      ActivityEntity.table,
      where:
          '$_ownedById AND ${ActivityEntity.colUpdatedAt} = ? '
          'AND ${ActivityEntity.colDeletedAt} IS NOT NULL',
      whereArgs: [
        userId,
        sent.activityId,
        sent.updatedAt.millisecondsSinceEpoch,
      ],
    );
  }

  // Para o sync: ao contrário de findActivity, também encontra as excluídas.
  Future<ActivityEntity?> findForSync(String activityId) =>
      _find(_db, activityId);

  // O conflito é resolvido aqui dentro, e não só antes de baixar os pontos,
  // porque a atividade pode ter mudado nesse meio tempo.
  Future<void> applyRemote(
    RemoteActivity remote, {
    List<ActivityPointEntity> points = const [],
    required DateTime at,
  }) {
    return _db.transaction((txn) async {
      final local = await _find(txn, remote.activityId);
      switch (ActivityConflict.resolve(local, remote)) {
        case SyncConflict.nothing:
          return;
        case SyncConflict.keepLocal:
          // Os pontos foram apagados no servidor e precisam ir todos de novo.
          if (remote.isDeleted) {
            await _update(txn, remote.activityId, {
              ActivityEntity.colSyncedSequence: null,
            });
          }
        case SyncConflict.useRemote:
          if (remote.activity case final activity?) {
            await _replaceWithRemote(txn, local, activity, points, at: at);
          } else {
            await txn.delete(
              ActivityEntity.table,
              where: _ownedById,
              whereArgs: [userId, remote.activityId],
            );
          }
      }
    });
  }

  Future<int?> readPullCursor() async {
    final rows = await _db.query(
      SyncCursorEntity.table,
      where: '${SyncCursorEntity.colUserId} = ?',
      whereArgs: [userId],
    );
    return rows.isEmpty
        ? null
        : SyncCursorEntity.fromMap(rows.first).pulledUntil;
  }

  Future<void> savePullCursor(int pulledUntil) async {
    await _db.insert(
      SyncCursorEntity.table,
      SyncCursorEntity(userId: userId, pulledUntil: pulledUntil).toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> _replaceWithRemote(
    Transaction txn,
    ActivityEntity? local,
    ActivityEntity remote,
    List<ActivityPointEntity> points, {
    required DateTime at,
  }) async {
    final values = remote.toMap();
    if (local == null) {
      await txn.insert(ActivityEntity.table, values);
    } else {
      await _update(txn, remote.activityId, values);
    }
    await _insertPoints(txn, points, onConflict: ConflictAlgorithm.ignore);

    final syncedSequence = points.isEmpty
        ? local?.syncedSequence
        : points.last.sequence;
    final hasUnsentPoints =
        await _countPoints(txn, remote.activityId, after: syncedSequence) > 0;
    await _update(txn, remote.activityId, {
      ActivityEntity.colSyncedSequence: syncedSequence,
      ActivityEntity.colSyncedAt: at.millisecondsSinceEpoch,
      // Com pontos que o servidor não tem, esta já é uma versão nova. Sem
      // isso, os outros aparelhos não viriam buscá-los.
      if (hasUnsentPoints) ...{
        ActivityEntity.colSyncStatus: SyncStatus.pending.name,
        ActivityEntity.colUpdatedAt:
            remote.updatedAt.millisecondsSinceEpoch + 1,
      } else
        ActivityEntity.colSyncStatus: SyncStatus.synced.name,
    });
  }

  Future<ActivityEntity?> _find(
    DatabaseExecutor executor,
    String activityId,
  ) async {
    final rows = await executor.query(
      ActivityEntity.table,
      where: _ownedById,
      whereArgs: [userId, activityId],
      limit: 1,
    );
    return rows.isEmpty ? null : ActivityEntity.fromMap(rows.first);
  }

  // Toda edição avança updatedAt, mesmo que o relógio do aparelho tenha
  // voltado: é ele que diz se a versão enviada ainda é a atual.
  Future<void> _edit(
    Transaction txn,
    ActivityEntity stored,
    Map<String, Object?> values, {
    required DateTime at,
  }) => _update(txn, stored.activityId, {
    ...values,
    ActivityEntity.colSyncStatus: SyncStatus.pending.name,
    ActivityEntity.colUpdatedAt: max(
      stored.updatedAt.millisecondsSinceEpoch + 1,
      at.millisecondsSinceEpoch,
    ),
  });

  Future<void> _update(
    Transaction txn,
    String activityId,
    Map<String, Object?> values,
  ) async {
    await txn.update(
      ActivityEntity.table,
      values,
      where: _ownedById,
      whereArgs: [userId, activityId],
    );
  }

  Future<void> _insertPoints(
    Transaction txn,
    List<ActivityPointEntity> points, {
    ConflictAlgorithm? onConflict,
  }) async {
    final batch = txn.batch();
    for (final point in points) {
      batch.insert(
        ActivityPointEntity.table,
        point.toMap(),
        conflictAlgorithm: onConflict,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<int> _countPoints(
    Transaction txn,
    String activityId, {
    required int? after,
    int? upTo,
  }) async {
    const sequence = ActivityPointEntity.colSequence;
    final rows = await txn.query(
      ActivityPointEntity.table,
      columns: ['COUNT(*)'],
      where:
          '${ActivityPointEntity.colActivityId} = ? AND $sequence > ?'
          '${upTo == null ? '' : ' AND $sequence <= ?'}',
      whereArgs: [activityId, after ?? -1, ?upTo],
    );
    return Sqflite.firstIntValue(rows) ?? 0;
  }
}
