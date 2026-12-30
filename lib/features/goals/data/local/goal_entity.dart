import '../../domain/goal_period.dart';

class GoalEntity {
  const GoalEntity({
    required this.userId,
    required this.period,
    required this.targetKm,
    required this.updatedAt,
  });

  factory GoalEntity.fromMap(Map<String, Object?> map) {
    return GoalEntity(
      userId: map[colUserId]! as String,
      period: GoalPeriod.values.byName(map[colPeriod]! as String),
      targetKm: (map[colTargetKm]! as num).toDouble(),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map[colUpdatedAt]! as int),
    );
  }

  static const table = 'goals';
  static const colUserId = 'user_id';
  static const colPeriod = 'period';
  static const colTargetKm = 'target_km';
  static const colUpdatedAt = 'updated_at';

  final String userId;
  final GoalPeriod period;
  final double targetKm;
  final DateTime updatedAt;

  Map<String, Object?> toMap() => {
    colUserId: userId,
    colPeriod: period.name,
    colTargetKm: targetKm,
    colUpdatedAt: updatedAt.millisecondsSinceEpoch,
  };
}
