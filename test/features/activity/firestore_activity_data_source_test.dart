import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project/features/activity/data/local/activity_entity.dart';
import 'package:project/features/activity/data/local/activity_point_entity.dart';
import 'package:project/features/activity/data/remote/firestore_activity_data_source.dart';

import 'activity_fixtures.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late FirestoreActivityDataSource dataSource;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    dataSource = FirestoreActivityDataSource(firestore, userId: 'u1');
  });

  DocumentReference<Map<String, dynamic>> document([String id = 'a1']) =>
      firestore.doc('users/u1/activities/$id');

  Future<int> countPoints() async =>
      (await document().collection('points').get()).size;

  test('grava na conta do usuário, sem o estado local', () async {
    await dataSource.pushActivity(activity(), [point(0), point(1)]);

    final data = (await document().get()).data()!;
    expect(data['title'], 'Corrida leve');
    expect(data['startedAt'], isA<Timestamp>());
    expect(data['serverUpdatedAt'], isA<Timestamp>());
    expect(data.keys, isNot(contains('syncStatus')));
    expect(data.keys, isNot(contains('syncedSequence')));

    final saved = await document().collection('points').doc('1').get();
    expect(saved.data()?['latitude'], point(1).latitude);
    expect(saved.data()?.keys, isNot(contains('altitude')));
  });

  test('o que foi gravado volta igual', () async {
    final sent = ActivityEntity(
      activityId: 'a2',
      userId: 'u1',
      title: 'Corrida longa',
      distanceInMeters: 6100,
      durationInSeconds: 2040,
      averagePace: 334.4,
      averageSpeed: 2.99,
      maxSpeed: 4.2,
      elevationGain: 38.5,
      startedAt: DateTime(2026, 11, 20, 7),
      finishedAt: DateTime(2026, 11, 20, 7, 34),
      createdAt: DateTime(2026, 11, 20, 7),
      status: 'finished',
      updatedAt: DateTime(2026, 11, 20, 8, 0, 0, 123),
    );
    final sentPoint = ActivityPointEntity(
      activityId: 'a2',
      sequence: 0,
      latitude: -23.5505,
      longitude: -46.6333,
      recordedAt: DateTime(2026, 11, 20, 7, 0, 5),
      altitude: 760,
      speed: 2.8,
      accuracy: 4.5,
    );
    await dataSource.pushActivity(sent, [sentPoint]);

    final change = (await dataSource.fetchChanges()).single;
    final received = (await dataSource.fetchPoints('a2')).single;

    expect(change.updatedAt, sent.updatedAt);
    expect(change.activity?.toMap(), sent.toMap());
    expect(received.toMap(), sentPoint.toMap());
  });

  test('um envio cheio não passa do limite do lote', () {
    expect(dataSource.maxPointsPerPush, 499);
  });

  test('reenviar os mesmos pontos não os duplica', () async {
    await dataSource.pushPoints('a1', points(3));
    await dataSource.pushPoints('a1', points(3));

    expect(await countPoints(), 3);
  });

  test('lê todos os pontos, página por página', () async {
    await dataSource.pushPoints('a1', points(499));
    await dataSource.pushPoints('a1', points(499, from: 499));
    await dataSource.pushPoints('a1', points(10, from: 998));

    final all = await dataSource.fetchPoints('a1');
    final rest = await dataSource.fetchPoints('a1', afterSequence: 1004);

    expect(all.map((p) => p.sequence), List.generate(1008, (i) => i));
    expect(rest.map((p) => p.sequence), [1005, 1006, 1007]);
  });

  test('lê só as mudanças depois do cursor', () async {
    Future<void> put(String id, DateTime receivedAt) async {
      await dataSource.pushActivity(activity(id: id), const []);
      await document(id)
          .update({'serverUpdatedAt': Timestamp.fromDate(receivedAt)});
    }

    await put('nova', DateTime(2026, 11, 21, 10));
    await put('antiga', DateTime(2026, 11, 21, 9));

    final all = await dataSource.fetchChanges();
    final rest = await dataSource.fetchChanges(after: all.first.cursor);

    expect(all.map((change) => change.activityId), ['antiga', 'nova']);
    expect(rest.map((change) => change.activityId), ['nova']);
  });

  test('exclusão apaga os pontos e deixa só o aviso', () async {
    await dataSource.pushPoints('a1', points(499));
    await dataSource.pushActivity(activity(), points(10, from: 499));
    final deletedAt = DateTime(2026, 11, 21, 9);

    await dataSource.pushDeletion(
      activity(updatedAt: deletedAt, deletedAt: deletedAt),
    );

    expect(await countPoints(), 0);
    final data = (await document().get()).data()!;
    expect(
      data.keys,
      unorderedEquals(['updatedAt', 'deletedAt', 'serverUpdatedAt']),
    );
    final change = (await dataSource.fetchChanges()).single;
    expect(change.isDeleted, isTrue);
    expect(change.updatedAt, deletedAt);
  });
}
