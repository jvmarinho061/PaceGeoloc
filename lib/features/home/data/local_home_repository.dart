import '../../activity/data/activity_run_mapper.dart';
import '../../activity/data/local/activity_local_data_source.dart';
import '../domain/home_repository.dart';
import '../domain/home_summary.dart';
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
      today: clock(),
      week: sample.week,
      // A lista já vem da mais recente para a mais antiga.
      lastRun: activities.isEmpty ? null : activities.first.toRun(),
    );
  }
}
