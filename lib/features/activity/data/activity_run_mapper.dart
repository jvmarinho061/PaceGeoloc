import '../../home/domain/run.dart';
import 'local/activity_entity.dart';

extension ActivityToRun on ActivityEntity {
  Run toRun() {
    return Run(
      title: title,
      startedAt: startedAt,
      distanceKm: distanceInMeters / 1000,
      duration: Duration(seconds: durationInSeconds),
      // regras para contabilizar a corrida
      averagePace: averagePace > 0
          ? Duration(milliseconds: (averagePace * 1000).round())
          : null,
    );
  }
}
