import '../domain/activity_repository.dart';
import '../domain/run_history.dart';
import 'activity_run_mapper.dart';
import 'local/activity_local_data_source.dart';

class LocalActivityRepository implements ActivityRepository {
  const LocalActivityRepository(this._activities, {this.clock = DateTime.now});

  final ActivityLocalDataSource _activities;
  final DateTime Function() clock;

  @override
  Future<RunHistory> fetchHistory() async {
    final activities = await _activities.listActivities();
    return RunHistory.calculate(
      today: clock(),
      runs: [for (final activity in activities) activity.toRun()],
    );
  }
}
