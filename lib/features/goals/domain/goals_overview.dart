import 'distance_goal.dart';
import 'goal_period.dart';

/// O que o cálculo das metas precisa saber de uma corrida.
typedef GoalRun = ({DateTime startedAt, double distanceKm});

class GoalProgress {
  const GoalProgress({required this.period, required this.distance});

  final GoalPeriod period;
  final DistanceGoal distance;
}

class GoalsOverview {
  const GoalsOverview({required this.today, this.goals = const []});

  factory GoalsOverview.calculate({
    required DateTime today,
    required Map<GoalPeriod, double> targetsKm,
    required Iterable<GoalRun> runs,
  }) {
    return GoalsOverview(
      today: today,
      goals: [
        for (final period in GoalPeriod.values)
          if (targetsKm[period] case final targetKm?)
            GoalProgress(
              period: period,
              distance: DistanceGoal(
                completedKm: _distanceWithin(period.intervalOf(today), runs),
                targetKm: targetKm,
              ),
            ),
      ],
    );
  }

  final DateTime today;
  final List<GoalProgress> goals;

  double? targetKmOf(GoalPeriod period) {
    for (final goal in goals) {
      if (goal.period == period) return goal.distance.targetKm;
    }
    return null;
  }

  static double _distanceWithin(DateInterval interval, Iterable<GoalRun> runs) {
    return runs
        .where(
          (run) =>
              !run.startedAt.isBefore(interval.start) &&
              run.startedAt.isBefore(interval.end),
        )
        .fold(0, (total, run) => total + run.distanceKm);
  }
}
