import '../../activity/data/local/activity_local_data_source.dart';
import '../domain/goal_period.dart';
import '../domain/goal_repository.dart';
import '../domain/goals_overview.dart';
import 'local/goal_local_data_source.dart';

class LocalGoalRepository implements GoalRepository {
  const LocalGoalRepository(
    this._goals,
    this._activities, {
    this.clock = DateTime.now,
  });

  final GoalLocalDataSource _goals;
  final ActivityLocalDataSource _activities;
  final DateTime Function() clock;

  @override
  Future<GoalsOverview> fetchOverview() async {
    final today = clock();
    final targetsKm = {
      for (final goal in await _goals.listGoals()) goal.period: goal.targetKm,
    };
    return GoalsOverview.calculate(
      today: today,
      targetsKm: targetsKm,
      runs: await _runsFor(targetsKm.keys, today),
    );
  }

  @override
  Future<void> save(GoalPeriod period, double targetKm) =>
      _goals.saveGoal(period, targetKm, at: clock());

  Future<List<GoalRun>> _runsFor(
    Iterable<GoalPeriod> periods,
    DateTime today,
  ) async {
    if (periods.isEmpty) return const [];

    final intervals = [for (final period in periods) period.intervalOf(today)];
    final activities = await _activities.listActivitiesBetween(
      intervals.map((i) => i.start).reduce((a, b) => a.isBefore(b) ? a : b),
      intervals.map((i) => i.end).reduce((a, b) => a.isAfter(b) ? a : b),
    );
    return [
      for (final activity in activities)
        (
          startedAt: activity.startedAt,
          distanceKm: activity.distanceInMeters / 1000,
        ),
    ];
  }
}
