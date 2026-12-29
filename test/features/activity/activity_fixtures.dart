import 'package:project/features/activity/data/local/activity_entity.dart';
import 'package:project/features/activity/data/local/activity_point_entity.dart';
import 'package:project/features/activity/data/local/sync_status.dart';

ActivityEntity activity({
  String id = 'a1',
  String userId = 'u1',
  String title = 'Corrida leve',
  DateTime? startedAt,
  DateTime? updatedAt,
  SyncStatus syncStatus = SyncStatus.pending,
  DateTime? deletedAt,
  double distanceInMeters = 2500,
  int durationInSeconds = 900,
  double averagePace = 360,
}) {
  final start = startedAt ?? DateTime(2026, 11, 21, 7, 12);
  return ActivityEntity(
    activityId: id,
    userId: userId,
    title: title,
    distanceInMeters: distanceInMeters,
    durationInSeconds: durationInSeconds,
    averagePace: averagePace,
    averageSpeed: 2.78,
    startedAt: start,
    createdAt: start,
    status: 'finished',
    syncStatus: syncStatus,
    updatedAt: updatedAt ?? start,
    deletedAt: deletedAt,
  );
}

ActivityPointEntity point(int sequence, {String activityId = 'a1'}) {
  return ActivityPointEntity(
    activityId: activityId,
    sequence: sequence,
    latitude: -23.55 + sequence / 1000,
    longitude: -46.63,
    recordedAt: DateTime(2026, 11, 21, 7, 12, sequence),
  );
}

List<ActivityPointEntity> points(int count, {int from = 0}) => [
  for (var i = from; i < from + count; i++) point(i),
];
