import '../local/goal_entity.dart';
import 'remote_goal.dart';

abstract interface class GoalRemoteDataSource {
  Future<List<RemoteGoal>> fetchGoals();

  Future<void> pushGoal(GoalEntity goal);
}
