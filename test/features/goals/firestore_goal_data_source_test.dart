import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project/features/goals/data/local/goal_entity.dart';
import 'package:project/features/goals/data/remote/firestore_goal_data_source.dart';
import 'package:project/features/goals/domain/goal_period.dart';

void main() {
  final at = DateTime(2026, 11, 21, 8);

  late FakeFirebaseFirestore firestore;

  setUp(() => firestore = FakeFirebaseFirestore());

  FirestoreGoalDataSource source([String userId = 'u1']) =>
      FirestoreGoalDataSource(firestore, userId: userId);

  GoalEntity goal() => GoalEntity(
    userId: 'u1',
    period: GoalPeriod.weekly,
    targetKm: 25,
    updatedAt: at,
  );

  test('grava só distância e data, no documento do período', () async {
    await source().pushGoal(goal());

    final doc = await firestore.doc('users/u1/goals/weekly').get();
    expect(doc.data(), {'targetKm': 25, 'updatedAt': Timestamp.fromDate(at)});

    final read = (await source().fetchGoals()).single;
    expect(read.period, GoalPeriod.weekly);
    expect(read.targetKm, 25);
    expect(read.updatedAt, at);
    expect(await source('u2').fetchGoals(), isEmpty);
  });

  test('ignora documentos inválidos sem derrubar a busca', () async {
    final goals = firestore.collection('users/u1/goals');
    final date = Timestamp.fromDate(at);
    await goals.doc('yearly').set({'targetKm': 5, 'updatedAt': date});
    await goals.doc('monthly').set({'targetKm': '80', 'updatedAt': date});
    await goals.doc('daily').set({'targetKm': 5, 'updatedAt': 'ontem'});
    await goals.doc('weekly').set({'targetKm': 25, 'updatedAt': date});

    expect((await source().fetchGoals()).single.period, GoalPeriod.weekly);

    for (final target in [0, -1, 10000, double.nan, double.infinity, null]) {
      await goals.doc('weekly').set({'targetKm': target, 'updatedAt': date});
      expect(await source().fetchGoals(), isEmpty, reason: '$target');
    }
  });
}
