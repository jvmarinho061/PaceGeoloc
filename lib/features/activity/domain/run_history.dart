import '../../goals/domain/goal_period.dart';
import '../../home/domain/run.dart';

class RunHistory {
  const RunHistory._({
    required this.today,
    required this.runs,
    required this.week,
  });

  factory RunHistory.calculate({
    required DateTime today,
    required List<Run> runs,
  }) {
    return RunHistory._(
      today: today,
      runs: runs,
      week: WeeklyActivity.of(today, runs),
    );
  }

  final DateTime today;
  final List<Run> runs;
  final WeeklyActivity week;
}

class WeeklyActivity {
  const WeeklyActivity._({
    required this.startDate,
    required this.endDate,
    required this.runCount,
    required this.distanceKm,
    required this.duration,
  });

  factory WeeklyActivity.of(DateTime today, Iterable<Run> runs) {
    final (:start, :end) = GoalPeriod.weekly.intervalOf(today);
    var runCount = 0;
    var distanceKm = 0.0;
    var duration = Duration.zero;

    for (final run in runs) {
      if (run.startedAt.isBefore(start) || !run.startedAt.isBefore(end)) {
        continue;
      }
      runCount++;
      distanceKm += run.distanceKm;
      duration += run.duration;
    }

    return WeeklyActivity._(
      startDate: start,
      endDate: DateTime(end.year, end.month, end.day - 1),
      runCount: runCount,
      distanceKm: distanceKm,
      duration: duration,
    );
  }

  static const _minPaceDistanceKm = 0.05;

  final DateTime startDate;
  final DateTime endDate;
  final int runCount;
  final double distanceKm;
  final Duration duration;

  Duration? get averagePace {
    if (distanceKm < _minPaceDistanceKm) return null;
    return Duration(seconds: (duration.inSeconds / distanceKm).round());
  }
}
