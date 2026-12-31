import 'package:project/features/goals/data/local/goal_entity.dart';
import 'package:project/features/goals/data/remote/goal_remote_data_source.dart';
import 'package:project/features/goals/data/remote/remote_goal.dart';
import 'package:project/features/goals/domain/goal_period.dart';

/// Servidor de uma conta, com a mesma recusa de data antiga das regras.
class FakeGoalRemoteDataSource implements GoalRemoteDataSource {
  final goals = <GoalPeriod, RemoteGoal>{};
  final sent = <GoalEntity>[];
  final failing = <GoalPeriod>{};

  /// Permitem agir no meio de uma busca ou de um envio.
  Future<void> Function()? onFetch;
  Future<void> Function(GoalEntity goal)? onPush;

  @override
  Future<List<RemoteGoal>> fetchGoals() async {
    final snapshot = goals.values.toList();
    await onFetch?.call();
    return snapshot;
  }

  @override
  Future<void> pushGoal(GoalEntity goal) async {
    await onPush?.call(goal);
    if (failing.contains(goal.period)) throw Exception('sem rede');
    final current = goals[goal.period];
    if (current != null && goal.updatedAt.isBefore(current.updatedAt)) {
      throw Exception('permissão negada');
    }
    sent.add(goal);
    goals[goal.period] = RemoteGoal(
      period: goal.period,
      targetKm: goal.targetKm,
      updatedAt: goal.updatedAt,
    );
  }
}
