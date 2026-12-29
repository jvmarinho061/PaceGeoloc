import '../../activity/data/local/activity_entity.dart';
import '../../activity/data/local/activity_local_data_source.dart';
import '../domain/home_repository.dart';
import '../domain/home_summary.dart';
import '../domain/run.dart';
import 'in_memory_home_repository.dart';

class LocalHomeRepository implements HomeRepository {
  const LocalHomeRepository(this._activities, {this.clock = DateTime.now});

  final ActivityLocalDataSource _activities;
  final DateTime Function() clock;

  @override
  Future<HomeSummary> fetchSummary() async {
    final sample = await const InMemoryHomeRepository().fetchSummary();
    final activities = await _activities.listActivities();

    return HomeSummary(
      runnerName: sample.runnerName,
      today: clock(),
      week: sample.week,
      monthlyGoal: sample.monthlyGoal,
      // A lista já vem da mais recente para a mais antiga.
      lastRun: activities.isEmpty ? null : _toRun(activities.first),
    );
  }

  static Run _toRun(ActivityEntity activity) {
    final pace = activity.averagePace;
    return Run(
      title: activity.title,
      startedAt: activity.startedAt,
      distanceKm: activity.distanceInMeters / 1000,
      duration: Duration(seconds: activity.durationInSeconds),
      // Zero quando a corrida tem menos de 50 m e não há ritmo.
      averagePace: pace > 0
          ? Duration(milliseconds: (pace * 1000).round())
          : null,
    );
  }
}
