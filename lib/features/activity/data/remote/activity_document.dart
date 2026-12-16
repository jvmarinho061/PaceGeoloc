import 'package:cloud_firestore/cloud_firestore.dart';

import '../local/activity_entity.dart';
import '../local/activity_point_entity.dart';
import 'remote_activity.dart';

// Conversão entre as entidades locais e os documentos do Firestore.
abstract final class ActivityDocument {
  static const title = 'title';
  static const distanceInMeters = 'distanceInMeters';
  static const durationInSeconds = 'durationInSeconds';
  static const averagePace = 'averagePace';
  static const averageSpeed = 'averageSpeed';
  static const maxSpeed = 'maxSpeed';
  static const elevationGain = 'elevationGain';
  static const startedAt = 'startedAt';
  static const finishedAt = 'finishedAt';
  static const createdAt = 'createdAt';
  static const status = 'status';
  static const updatedAt = 'updatedAt';
  static const deletedAt = 'deletedAt';

  static const serverUpdatedAt = 'serverUpdatedAt';

  static Map<String, Object?> fromEntity(ActivityEntity activity) => {
    title: activity.title,
    distanceInMeters: activity.distanceInMeters,
    durationInSeconds: activity.durationInSeconds,
    averagePace: activity.averagePace,
    averageSpeed: activity.averageSpeed,
    maxSpeed: activity.maxSpeed,
    elevationGain: activity.elevationGain,
    startedAt: Timestamp.fromDate(activity.startedAt),
    finishedAt: _writeDate(activity.finishedAt),
    createdAt: Timestamp.fromDate(activity.createdAt),
    status: activity.status,
    updatedAt: Timestamp.fromDate(activity.updatedAt),
    serverUpdatedAt: FieldValue.serverTimestamp(),
  };

  static Map<String, Object?> fromDeleted(ActivityEntity activity) => {
    updatedAt: Timestamp.fromDate(activity.updatedAt),
    deletedAt: _writeDate(activity.deletedAt),
    serverUpdatedAt: FieldValue.serverTimestamp(),
  };

  static RemoteActivity toRemote(
    Map<String, dynamic> data, {
    required String activityId,
    required String userId,
  }) {
    final changedAt = _readDate(data[updatedAt])!;
    return RemoteActivity(
      activityId: activityId,
      updatedAt: changedAt,
      cursor: (data[serverUpdatedAt] as Timestamp).microsecondsSinceEpoch,
      activity: data[deletedAt] != null
          ? null
          : ActivityEntity(
              activityId: activityId,
              userId: userId,
              title: data[title] as String,
              distanceInMeters: _readDouble(data[distanceInMeters])!,
              durationInSeconds: data[durationInSeconds] as int,
              averagePace: _readDouble(data[averagePace])!,
              averageSpeed: _readDouble(data[averageSpeed])!,
              maxSpeed: _readDouble(data[maxSpeed]),
              elevationGain: _readDouble(data[elevationGain]),
              startedAt: _readDate(data[startedAt])!,
              finishedAt: _readDate(data[finishedAt]),
              createdAt: _readDate(data[createdAt])!,
              status: data[status] as String,
              updatedAt: changedAt,
            ),
    );
  }
}

abstract final class ActivityPointDocument {
  static const sequence = 'sequence';
  static const latitude = 'latitude';
  static const longitude = 'longitude';
  static const recordedAt = 'recordedAt';
  static const altitude = 'altitude';
  static const speed = 'speed';
  static const accuracy = 'accuracy';

  static Map<String, Object?> fromEntity(ActivityPointEntity point) => {
    sequence: point.sequence,
    latitude: point.latitude,
    longitude: point.longitude,
    recordedAt: Timestamp.fromDate(point.recordedAt),
    altitude: ?point.altitude,
    speed: ?point.speed,
    accuracy: ?point.accuracy,
  };

  static ActivityPointEntity toEntity(
    Map<String, dynamic> data, {
    required String activityId,
  }) => ActivityPointEntity(
    activityId: activityId,
    sequence: data[sequence] as int,
    latitude: _readDouble(data[latitude])!,
    longitude: _readDouble(data[longitude])!,
    recordedAt: _readDate(data[recordedAt])!,
    altitude: _readDouble(data[altitude]),
    speed: _readDouble(data[speed]),
    accuracy: _readDouble(data[accuracy]),
  );
}

Timestamp? _writeDate(DateTime? date) =>
    date == null ? null : Timestamp.fromDate(date);

DateTime? _readDate(Object? value) => (value as Timestamp?)?.toDate();

double? _readDouble(Object? value) => (value as num?)?.toDouble();
