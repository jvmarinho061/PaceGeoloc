import 'goal_period.dart';
import 'goals_overview.dart';

abstract interface class GoalRepository {
  Future<GoalsOverview> fetchOverview();

  Future<void> save(GoalPeriod period, double targetKm);
}
