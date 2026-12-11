import 'package:project/features/activity/data/local/activity_entity.dart';
import 'package:project/features/activity/data/local/activity_point_entity.dart';
import 'package:project/features/activity/data/local/sync_status.dart';

ActivityEntity activity({
  String id = 'a1',
  String title = 'Corrida leve',
  DateTime? startedAt,
  SyncStatus syncStatus = SyncStatus.pending,
}) {
  final start = startedAt ?? DateTime(2026, 11, 21, 7, 12);
  return ActivityEntity(
    activityId: id,
    title: title,
    distanceInMeters: 2500,
    durationInSeconds: 900,
    averagePace: 360,
    averageSpeed: 2.78,
    startedAt: start,
    createdAt: start,
    status: 'finished',
    syncStatus: syncStatus,
    updatedAt: start,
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
