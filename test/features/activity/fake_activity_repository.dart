import 'package:project/features/activity/domain/activity_repository.dart';
import 'package:project/features/activity/domain/run_history.dart';
import 'package:project/features/home/domain/run.dart';

class FakeActivityRepository implements ActivityRepository {
  FakeActivityRepository([List<Run>? runs]) : runs = runs ?? [];

  /// Os dados de exemplo do design.
  FakeActivityRepository.sample()
    : this([
        _run('Corrida leve', DateTime(2026, 11, 21, 7, 12), 2.5, 900),
        _run('Treino de ritmo', DateTime(2026, 11, 20, 6, 42), 6.1, 2050),
        _run('Corrida no parque', DateTime(2026, 11, 18, 7, 5), 5.6, 1882),
        _run('Corrida matinal', DateTime(2026, 11, 16, 6, 50), 4.2, 1461),
      ]);

  List<Run> runs;
  DateTime today = DateTime(2026, 11, 21, 12);
  Object? failure;

  static Run _run(String title, DateTime startedAt, double km, int seconds) =>
      Run(
        title: title,
        startedAt: startedAt,
        distanceKm: km,
        duration: Duration(seconds: seconds),
      );

  @override
  Future<RunHistory> fetchHistory() async {
    if (failure case final failure?) throw failure;
    return RunHistory.calculate(today: today, runs: runs);
  }
}
