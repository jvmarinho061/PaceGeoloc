import 'run_history.dart';

abstract interface class ActivityRepository {
  Future<RunHistory> fetchHistory();
}
