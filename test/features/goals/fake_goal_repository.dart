import 'package:project/features/goals/domain/goal_period.dart';
import 'package:project/features/goals/domain/goal_repository.dart';
import 'package:project/features/goals/domain/goals_overview.dart';

/// Metas em memória, calculadas sobre corridas fixas em 21/11/2026.
class FakeGoalRepository implements GoalRepository {
  FakeGoalRepository([Map<GoalPeriod, double> targetsKm = const {}])
    : targetsKm = {...targetsKm};

  /// Só a meta mensal, com os valores do design.
  FakeGoalRepository.sample() : this({GoalPeriod.monthly: 80});

  FakeGoalRepository.all()
    : this({
        GoalPeriod.monthly: 80,
        GoalPeriod.weekly: 25,
        GoalPeriod.daily: 5,
      });

  static final today = DateTime(2026, 11, 21, 12);

  final Map<GoalPeriod, double> targetsKm;
  final saved = <(GoalPeriod, double)>[];
  Exception? failure;

  @override
  Future<GoalsOverview> fetchOverview() async {
    if (failure case final failure?) throw failure;
    return GoalsOverview.calculate(
      today: today,
      targetsKm: targetsKm,
      runs: [
        (startedAt: DateTime(2026, 11, 3), distanceKm: 43.6),
        (startedAt: DateTime(2026, 11, 18), distanceKm: 15.9),
        (startedAt: DateTime(2026, 11, 21, 7), distanceKm: 2.5),
      ],
    );
  }

  @override
  Future<void> save(GoalPeriod period, double targetKm) async {
    if (failure case final failure?) throw failure;
    saved.add((period, targetKm));
    targetsKm[period] = targetKm;
  }
}
