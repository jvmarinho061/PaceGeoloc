import 'package:project/features/activity/data/local/activity_entity.dart';
import 'package:project/features/activity/data/local/activity_local_data_source.dart';
import 'package:project/features/activity/data/local/activity_point_entity.dart';

class FakeActivityLocalDataSource implements ActivityLocalDataSource {
  FakeActivityLocalDataSource({this.userId = 'marina'});

  @override
  final String userId;

  final activities = <ActivityEntity>[];
  final points = <ActivityPointEntity>[];

  @override
  Future<void> saveActivity(ActivityEntity activity) async {
    activities
      ..removeWhere((stored) => stored.activityId == activity.activityId)
      ..add(activity);
  }

  @override
  Future<void> addPoints(
    List<ActivityPointEntity> newPoints, {
    required DateTime at,
  }) async {
    points.addAll(newPoints);
  }

  @override
  Future<List<ActivityEntity>> listActivities() async {
    return [...activities]..sort((a, b) => b.startedAt.compareTo(a.startedAt));
  }

  @override
  Future<List<ActivityEntity>> listActivitiesBetween(
    DateTime from,
    DateTime to,
  ) async => [
    for (final activity in activities)
      if (!activity.startedAt.isBefore(from) && activity.startedAt.isBefore(to))
        activity,
  ];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
