import 'package:sqflite/sqflite.dart';

import '../../domain/goal_period.dart';
import 'goal_entity.dart';

class GoalLocalDataSource {
  const GoalLocalDataSource(this._db, {required this.userId});

  final Database _db;
  final String userId;

  Future<List<GoalEntity>> listGoals() async {
    final rows = await _db.query(
      GoalEntity.table,
      where: '${GoalEntity.colUserId} = ?',
      whereArgs: [userId],
    );
    return rows.map(GoalEntity.fromMap).toList();
  }

  Future<void> saveGoal(
    GoalPeriod period,
    double targetKm, {
    required DateTime at,
  }) async {
    await _db.insert(
      GoalEntity.table,
      GoalEntity(
        userId: userId,
        period: period,
        targetKm: targetKm,
        updatedAt: at,
      ).toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
