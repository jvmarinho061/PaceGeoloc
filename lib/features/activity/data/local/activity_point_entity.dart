class ActivityPointEntity {
  const ActivityPointEntity({
    required this.activityId,
    required this.sequence,
    required this.latitude,
    required this.longitude,
    required this.recordedAt,
    this.altitude,
    this.speed,
    this.accuracy,
  });

  factory ActivityPointEntity.fromMap(Map<String, Object?> map) {
    return ActivityPointEntity(
      activityId: map[colActivityId]! as String,
      sequence: map[colSequence]! as int,
      latitude: (map[colLatitude]! as num).toDouble(),
      longitude: (map[colLongitude]! as num).toDouble(),
      recordedAt: DateTime.fromMillisecondsSinceEpoch(
        map[colRecordedAt]! as int,
      ),
      altitude: (map[colAltitude] as num?)?.toDouble(),
      speed: (map[colSpeed] as num?)?.toDouble(),
      accuracy: (map[colAccuracy] as num?)?.toDouble(),
    );
  }

  static const table = 'activity_points';
  static const colActivityId = 'activity_id';
  static const colSequence = 'sequence';
  static const colLatitude = 'latitude';
  static const colLongitude = 'longitude';
  static const colRecordedAt = 'recorded_at';
  static const colAltitude = 'altitude';
  static const colSpeed = 'speed';
  static const colAccuracy = 'accuracy';

  final String activityId;

  final int sequence;
  final double latitude;
  final double longitude;
  final DateTime recordedAt;

  final double? altitude;

  final double? speed;

  final double? accuracy;

  Map<String, Object?> toMap() => {
    colActivityId: activityId,
    colSequence: sequence,
    colLatitude: latitude,
    colLongitude: longitude,
    colRecordedAt: recordedAt.millisecondsSinceEpoch,
    colAltitude: altitude,
    colSpeed: speed,
    colAccuracy: accuracy,
  };
}
