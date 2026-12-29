import '../domain/distance_goal.dart';
import '../domain/home_repository.dart';
import '../domain/home_summary.dart';
import '../domain/run.dart';
import '../domain/weekly_progress.dart';

class InMemoryHomeRepository implements HomeRepository {
  const InMemoryHomeRepository();

  @override
  Future<HomeSummary> fetchSummary() async {
    final runs = [
      Run(
        title: 'Corrida leve',
        startedAt: DateTime(2026, 11, 16, 7),
        distanceKm: 4.2,
        duration: const Duration(minutes: 24),
      ),
      Run(
        title: 'Corrida moderada',
        startedAt: DateTime(2026, 11, 18, 7),
        distanceKm: 5.6,
        duration: const Duration(minutes: 32),
      ),
      Run(
        title: 'Corrida longa',
        startedAt: DateTime(2026, 11, 20, 7),
        distanceKm: 6.1,
        duration: const Duration(minutes: 34),
      ),
      Run(
        title: 'Corrida leve',
        startedAt: DateTime(2026, 11, 21, 7, 12),
        distanceKm: 2.5,
        duration: const Duration(minutes: 15),
      ),
    ];

    return HomeSummary(
      today: DateTime(2026, 11, 21),
      week: WeeklyProgress(
        startDate: DateTime(2026, 11, 16),
        targetKm: 25,
        runs: runs,
      ),
      monthlyGoal: const DistanceGoal(completedKm: 62, targetKm: 80),
      lastRun: runs.last,
    );
  }
}
