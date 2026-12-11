import 'sync_status.dart';

class ActivityEntity {
  const ActivityEntity({
    required this.activityId,
    required this.title,
    required this.distanceInMeters,
    required this.durationInSeconds,
    required this.averagePace,
    required this.averageSpeed,
    this.maxSpeed,
    this.elevationGain,
    required this.startedAt,
    this.finishedAt,
    required this.createdAt,
    required this.status,
    this.syncStatus = SyncStatus.pending,
    required this.updatedAt,
  });

  factory ActivityEntity.fromMap(Map<String, Object?> map) {
    return ActivityEntity(
      activityId: map[colActivityId]! as String,
      title: map[colTitle]! as String,
      distanceInMeters: (map[colDistanceInMeters]! as num).toDouble(),
      durationInSeconds: map[colDurationInSeconds]! as int,
      averagePace: (map[colAveragePace]! as num).toDouble(),
      averageSpeed: (map[colAverageSpeed]! as num).toDouble(),
      maxSpeed: (map[colMaxSpeed] as num?)?.toDouble(),
      elevationGain: (map[colElevationGain] as num?)?.toDouble(),
      startedAt: _readDate(map[colStartedAt])!,
      finishedAt: _readDate(map[colFinishedAt]),
      createdAt: _readDate(map[colCreatedAt])!,
      status: map[colStatus]! as String,
      syncStatus: SyncStatus.fromName(map[colSyncStatus]! as String),
      updatedAt: _readDate(map[colUpdatedAt])!,
    );
  }

  static const table = 'activities';
  static const colActivityId = 'activity_id';
  static const colTitle = 'title';
  static const colDistanceInMeters = 'distance_in_meters';
  static const colDurationInSeconds = 'duration_in_seconds';
  static const colAveragePace = 'average_pace';
  static const colAverageSpeed = 'average_speed';
  static const colMaxSpeed = 'max_speed';
  static const colElevationGain = 'elevation_gain';
  static const colStartedAt = 'started_at';
  static const colFinishedAt = 'finished_at';
  static const colCreatedAt = 'created_at';
  static const colStatus = 'status';
  static const colSyncStatus = 'sync_status';
  static const colUpdatedAt = 'updated_at';

  final String activityId;
  final String title;
  final double distanceInMeters;
  final int durationInSeconds;

  // Segundos por quilômetro.
  final double averagePace;

  // Metros por segundo, assim como maxSpeed.
  final double averageSpeed;
  final double? maxSpeed;

  // Em metros.
  final double? elevationGain;
  final DateTime startedAt;
  final DateTime? finishedAt;
  final DateTime createdAt;

  // Estado da atividade.
  final String status;
  final SyncStatus syncStatus;
  final DateTime updatedAt;

  Map<String, Object?> toMap() => {
    colActivityId: activityId,
    colTitle: title,
    colDistanceInMeters: distanceInMeters,
    colDurationInSeconds: durationInSeconds,
    colAveragePace: averagePace,
    colAverageSpeed: averageSpeed,
    colMaxSpeed: maxSpeed,
    colElevationGain: elevationGain,
    colStartedAt: startedAt.millisecondsSinceEpoch,
    colFinishedAt: finishedAt?.millisecondsSinceEpoch,
    colCreatedAt: createdAt.millisecondsSinceEpoch,
    colStatus: status,
    colSyncStatus: syncStatus.name,
    colUpdatedAt: updatedAt.millisecondsSinceEpoch,
  };
}

DateTime? _readDate(Object? value) =>
    value == null ? null : DateTime.fromMillisecondsSinceEpoch(value as int);
