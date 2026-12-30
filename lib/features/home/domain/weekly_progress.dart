import '../../goals/domain/distance_goal.dart';
import 'run.dart';

class WeeklyProgress {
  const WeeklyProgress({
    required this.startDate,
    required this.targetKm,
    required this.runs,
  });

  final DateTime startDate;
  final double targetKm;
  final List<Run> runs;

  DateTime get endDate =>
      DateTime(startDate.year, startDate.month, startDate.day + 6);

  double get distanceKm => _sumDistance(runs);

  Duration get duration =>
      runs.fold(Duration.zero, (total, run) => total + run.duration);

  DistanceGoal get goal =>
      DistanceGoal(completedKm: distanceKm, targetKm: targetKm);

  Duration? get averagePace {
    final distance = distanceKm;
    if (distance == 0) return null;
    return Duration(seconds: (duration.inSeconds / distance).round());
  }

  List<double> get dailyDistancesKm => [
    for (var day = DateTime.monday; day <= DateTime.sunday; day++)
      _sumDistance(runs.where((run) => run.startedAt.weekday == day)),
  ];

  static double _sumDistance(Iterable<Run> runs) =>
      runs.fold(0, (total, run) => total + run.distanceKm);
}
