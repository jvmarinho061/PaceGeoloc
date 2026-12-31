import '../../../../core/sync/sync_status.dart';

class ActivityEntity {
  const ActivityEntity({
    required this.activityId,
    required this.userId,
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
    this.syncedAt,
    this.syncedSequence,
    this.deletedAt,
  });

  factory ActivityEntity.fromMap(Map<String, Object?> map) {
    return ActivityEntity(
      activityId: map[colActivityId]! as String,
      userId: map[colUserId]! as String,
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
      syncedAt: _readDate(map[colSyncedAt]),
      syncedSequence: map[colSyncedSequence] as int?,
      deletedAt: _readDate(map[colDeletedAt]),
    );
  }

  static const table = 'activities';
  static const colActivityId = 'activity_id';
  static const colUserId = 'user_id';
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
  static const colSyncedAt = 'synced_at';
  static const colSyncedSequence = 'synced_sequence';
  static const colDeletedAt = 'deleted_at';

  final String activityId;

  // Dono da atividade: o id da conta em que ela foi gravada.
  final String userId;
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

  // Última mudança nos dados. Também é a versão usada para resolver conflitos,
  // então sincronizar não altera este campo.
  final DateTime updatedAt;
  final DateTime? syncedAt;

  // Sequência do último ponto que o servidor já confirmou.
  final int? syncedSequence;

  // Preenchido quando a atividade foi excluída mas o servidor ainda não sabe.
  final DateTime? deletedAt;

  bool get isDeleted => deletedAt != null;

  Map<String, Object?> toMap() => {
    colActivityId: activityId,
    colUserId: userId,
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
    colSyncedAt: syncedAt?.millisecondsSinceEpoch,
    colSyncedSequence: syncedSequence,
    colDeletedAt: deletedAt?.millisecondsSinceEpoch,
  };
}

DateTime? _readDate(Object? value) =>
    value == null ? null : DateTime.fromMillisecondsSinceEpoch(value as int);
