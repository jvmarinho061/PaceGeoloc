class SyncCursorEntity {
  const SyncCursorEntity({required this.userId, required this.pulledUntil});

  factory SyncCursorEntity.fromMap(Map<String, Object?> map) {
    return SyncCursorEntity(
      userId: map[colUserId]! as String,
      pulledUntil: map[colPulledUntil]! as int,
    );
  }

  static const table = 'sync_cursors';
  static const colUserId = 'user_id';
  static const colPulledUntil = 'pulled_until';

  final String userId;

  final int pulledUntil;

  Map<String, Object?> toMap() => {
    colUserId: userId,
    colPulledUntil: pulledUntil,
  };
}
