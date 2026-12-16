import 'package:cloud_firestore/cloud_firestore.dart';

import '../local/activity_entity.dart';
import '../local/activity_point_entity.dart';
import 'activity_document.dart';
import 'activity_remote_data_source.dart';
import 'remote_activity.dart';

class FirestoreActivityDataSource implements ActivityRemoteDataSource {
  const FirestoreActivityDataSource(this._firestore, {required this.userId});

  static const _maxOperationsPerBatch = 500;

  static const _timeout = Duration(seconds: 30);

  static const _fromServer = GetOptions(source: Source.server);

  final FirebaseFirestore _firestore;
  final String userId;

  @override
  int get maxPointsPerPush => _maxOperationsPerBatch - 1;

  CollectionReference<Map<String, dynamic>> get _activities =>
      _firestore.collection('users').doc(userId).collection('activities');

  CollectionReference<Map<String, dynamic>> _pointsOf(String activityId) =>
      _activities.doc(activityId).collection('points');

  @override
  Future<List<RemoteActivity>> fetchChanges({int? after}) async {
    Query<Map<String, dynamic>> query = _activities.orderBy(
      ActivityDocument.serverUpdatedAt,
    );
    if (after != null) {
      query = query.where(
        ActivityDocument.serverUpdatedAt,
        isGreaterThan: Timestamp.fromMicrosecondsSinceEpoch(after),
      );
    }
    final snapshot = await query.get(_fromServer).timeout(_timeout);
    return [
      for (final doc in snapshot.docs)
        if (!doc.metadata.hasPendingWrites)
          ActivityDocument.toRemote(
            doc.data(),
            activityId: doc.id,
            userId: userId,
          ),
    ];
  }

  @override
  Future<List<ActivityPointEntity>> fetchPoints(
    String activityId, {
    int? afterSequence,
  }) async {
    final points = <ActivityPointEntity>[];
    var last = afterSequence ?? -1;
    while (true) {
      final snapshot = await _pointsOf(activityId)
          .where(ActivityPointDocument.sequence, isGreaterThan: last)
          .orderBy(ActivityPointDocument.sequence)
          .limit(_maxOperationsPerBatch)
          .get(_fromServer)
          .timeout(_timeout);
      for (final doc in snapshot.docs) {
        points.add(
          ActivityPointDocument.toEntity(doc.data(), activityId: activityId),
        );
      }
      if (snapshot.docs.length < _maxOperationsPerBatch) return points;
      last = points.last.sequence;
    }
  }

  @override
  Future<void> pushPoints(
    String activityId,
    List<ActivityPointEntity> points,
  ) async {
    final batch = _firestore.batch();
    _setPoints(batch, activityId, points);
    await _commit(batch);
  }

  @override
  Future<void> pushActivity(
    ActivityEntity activity,
    List<ActivityPointEntity> points,
  ) async {
    final batch = _firestore.batch();
    _setPoints(batch, activity.activityId, points);
    batch.set(
      _activities.doc(activity.activityId),
      ActivityDocument.fromEntity(activity),
    );
    await _commit(batch);
  }

  @override
  Future<void> pushDeletion(ActivityEntity activity) async {
    final tombstone = _firestore.batch()
      ..set(
        _activities.doc(activity.activityId),
        ActivityDocument.fromDeleted(activity),
      );
    await _commit(tombstone);

    while (true) {
      final snapshot = await _pointsOf(activity.activityId)
          .limit(_maxOperationsPerBatch)
          .get(_fromServer)
          .timeout(_timeout);
      if (snapshot.docs.isEmpty) return;

      final batch = _firestore.batch();
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await _commit(batch);
      if (snapshot.docs.length < _maxOperationsPerBatch) return;
    }
  }

  void _setPoints(
    WriteBatch batch,
    String activityId,
    List<ActivityPointEntity> points,
  ) {
    final collection = _pointsOf(activityId);
    for (final point in points) {
      batch.set(
        collection.doc('${point.sequence}'),
        ActivityPointDocument.fromEntity(point),
      );
    }
  }

  Future<void> _commit(WriteBatch batch) => batch.commit().timeout(_timeout);
}
