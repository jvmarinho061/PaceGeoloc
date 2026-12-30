import 'package:flutter_test/flutter_test.dart';
import 'package:project/features/goals/domain/goal_period.dart';
import 'package:project/features/goals/domain/goals_overview.dart';
import 'package:project/features/goals/presentation/goal_distance_input.dart';
import 'package:project/features/goals/presentation/goal_labels.dart';

void main() {
  test('os intervalos seguem o calendário', () {
    // 01/01/2027 é uma sexta-feira, da semana que começa em 28/12/2026.
    final today = DateTime(2027, 1, 1, 15);

    expect(GoalPeriod.monthly.intervalOf(today), (
      start: DateTime(2027),
      end: DateTime(2027, 2),
    ));
    expect(GoalPeriod.weekly.intervalOf(today), (
      start: DateTime(2026, 12, 28),
      end: DateTime(2027, 1, 4),
    ));
    expect(GoalPeriod.daily.intervalOf(today), (
      start: DateTime(2027),
      end: DateTime(2027, 1, 2),
    ));
    expect(GoalPeriod.weekly.intervalLabel(today), '28 dez–3 jan');
    expect(GoalPeriod.monthly.intervalLabel(today), 'Janeiro');
  });

  test('cada meta soma só as corridas do seu período, na ordem', () {
    final overview = GoalsOverview.calculate(
      today: DateTime(2026, 11, 21, 12),
      targetsKm: {GoalPeriod.daily: 5, GoalPeriod.monthly: 80},
      runs: [
        (startedAt: DateTime(2026, 10, 31, 23, 59), distanceKm: 100),
        (startedAt: DateTime(2026, 11), distanceKm: 10),
        (startedAt: DateTime(2026, 11, 21), distanceKm: 6),
        (startedAt: DateTime(2026, 11, 22), distanceKm: 1),
      ],
    );

    expect(overview.goals.map((goal) => goal.period), [
      GoalPeriod.monthly,
      GoalPeriod.daily,
    ]);
    expect(overview.goals.first.distance.completedKm, 17);
    expect(overview.goals.last.distance.progress, 1.2);
    expect(overview.targetKmOf(GoalPeriod.weekly), isNull);
  });

  test('só aceita distâncias maiores que zero', () {
    expect(GoalDistanceInput.parse('12,5'), 12.5);
    expect(GoalDistanceInput.parse('12.5'), 12.5);
    for (final text in ['', '0', '-1', 'abc', 'Infinity', 'NaN']) {
      expect(GoalDistanceInput.parse(text), isNull, reason: text);
    }
  });
}
