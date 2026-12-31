import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/distance_goal.dart';
import '../../domain/goal_period.dart';
import '../local/goal_entity.dart';
import 'remote_goal.dart';

abstract final class GoalDocument {
  static const targetKm = 'targetKm';
  static const updatedAt = 'updatedAt';

  static Map<String, Object?> fromEntity(GoalEntity goal) => {
    targetKm: goal.targetKm,
    updatedAt: Timestamp.fromDate(goal.updatedAt),
  };

  static RemoteGoal? toRemote(String id, Map<String, dynamic> data) {
    final period = GoalPeriod.values.asNameMap()[id];
    final target = data[targetKm];
    final changedAt = data[updatedAt];
    if (period == null ||
        target is! num ||
        !(target > 0 && target < DistanceGoal.maxTargetKm) ||
        changedAt is! Timestamp) {
      return null;
    }
    return RemoteGoal(
      period: period,
      targetKm: target.toDouble(),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        changedAt.millisecondsSinceEpoch,
      ),
    );
  }
}
