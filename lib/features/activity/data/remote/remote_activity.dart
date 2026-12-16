import '../local/activity_entity.dart';

class RemoteActivity {
  const RemoteActivity({
    required this.activityId,
    required this.updatedAt,
    required this.cursor,
    this.activity,
  });

  final String activityId;
  final DateTime updatedAt;

  final int cursor;
  final ActivityEntity? activity;

  bool get isDeleted => activity == null;
}
