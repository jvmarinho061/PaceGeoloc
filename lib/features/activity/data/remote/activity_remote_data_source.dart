import '../local/activity_entity.dart';
import '../local/activity_point_entity.dart';
import 'remote_activity.dart';

abstract interface class ActivityRemoteDataSource {
  int get maxPointsPerPush;

  Future<List<RemoteActivity>> fetchChanges({int? after});

  Future<List<ActivityPointEntity>> fetchPoints(
    String activityId, {
    int? afterSequence,
  });

  Future<void> pushPoints(String activityId, List<ActivityPointEntity> points);

  Future<void> pushActivity(
    ActivityEntity activity,
    List<ActivityPointEntity> points,
  );

  // Registra a exclusão e apaga os pontos no servidor.
  Future<void> pushDeletion(ActivityEntity activity);
}
