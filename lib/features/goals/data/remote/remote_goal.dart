import '../../domain/goal_period.dart';

class RemoteGoal {
  const RemoteGoal({
    required this.period,
    required this.targetKm,
    required this.updatedAt,
  });

  final GoalPeriod period;
  final double targetKm;
  final DateTime updatedAt;
}
