import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../local/goal_entity.dart';
import 'goal_document.dart';
import 'goal_remote_data_source.dart';
import 'remote_goal.dart';

class FirestoreGoalDataSource implements GoalRemoteDataSource {
  const FirestoreGoalDataSource(this._firestore, {required this.userId});

  static const _timeout = Duration(seconds: 30);

  static const _fromServer = GetOptions(source: Source.server);

  final FirebaseFirestore _firestore;
  final String userId;

  CollectionReference<Map<String, dynamic>> get _goals =>
      _firestore.collection('users').doc(userId).collection('goals');

  @override
  Future<List<RemoteGoal>> fetchGoals() async {
    final snapshot = await _goals.get(_fromServer).timeout(_timeout);
    final goals = <RemoteGoal>[];
    for (final doc in snapshot.docs) {
      if (doc.metadata.hasPendingWrites) continue;
      final goal = GoalDocument.toRemote(doc.id, doc.data());
      if (goal == null) {
        log('Meta inválida ignorada no servidor', name: 'sync');
        continue;
      }
      goals.add(goal);
    }
    return goals;
  }

  @override
  Future<void> pushGoal(GoalEntity goal) => _goals
      .doc(goal.period.name)
      .set(GoalDocument.fromEntity(goal))
      .timeout(_timeout);
}
