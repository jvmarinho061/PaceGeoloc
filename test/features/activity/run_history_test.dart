import 'package:flutter_test/flutter_test.dart';
import 'package:project/features/activity/domain/run_history.dart';
import 'package:project/features/home/domain/run.dart';

import 'fake_activity_repository.dart';

void main() {
  Run run(DateTime startedAt, {double km = 5, int seconds = 1500}) => Run(
    title: 'Corrida',
    startedAt: startedAt,
    distanceKm: km,
    duration: Duration(seconds: seconds),
  );

  test('resume a semana com os valores do design', () async {
    final week = (await FakeActivityRepository.sample().fetchHistory()).week;

    expect(week.startDate, DateTime(2026, 11, 16));
    expect(week.endDate, DateTime(2026, 11, 22));
    expect(week.runCount, 4);
    expect(week.distanceKm, closeTo(18.4, 1e-9));
    expect(week.duration, const Duration(seconds: 6293));
    expect(week.averagePace, const Duration(minutes: 5, seconds: 42));
  });

  test('conta de segunda 00:00 até domingo, mesmo entre anos', () {
    final history = RunHistory.calculate(
      today: DateTime(2026, 12, 31),
      runs: [
        run(DateTime(2027, 1, 4)),
        run(DateTime(2027, 1, 3, 23, 59)),
        run(DateTime(2026, 12, 28)),
        run(DateTime(2026, 12, 27, 23, 59)),
      ],
    );

    expect(history.week.startDate, DateTime(2026, 12, 28));
    expect(history.week.endDate, DateTime(2027, 1, 3));
    expect(history.week.runCount, 2);
    expect(history.week.distanceKm, 10);
    // A lista continua com todas as corridas.
    expect(history.runs, hasLength(4));
  });

  test('o ritmo é ponderado pela distância', () {
    final week = WeeklyActivity.of(DateTime(2026, 11, 21), [
      run(DateTime(2026, 11, 20), km: 1, seconds: 600),
      run(DateTime(2026, 11, 19), km: 9, seconds: 2400),
    ]);

    expect(week.averagePace, const Duration(minutes: 5));
  });

  test('sem distância suficiente não há ritmo', () {
    final today = DateTime(2026, 11, 21);

    expect(WeeklyActivity.of(today, const []).averagePace, isNull);
    expect(
      WeeklyActivity.of(today, [run(today, km: 0.04)]).averagePace,
      isNull,
    );
  });
}
