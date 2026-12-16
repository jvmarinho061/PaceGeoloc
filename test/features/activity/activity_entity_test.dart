import 'package:flutter_test/flutter_test.dart';
import 'package:project/features/activity/data/local/activity_entity.dart';
import 'package:project/features/activity/data/local/activity_point_entity.dart';
import 'package:project/features/activity/data/local/sync_status.dart';

import 'activity_fixtures.dart';

void main() {
  test('atividade sem campos opcionais volta igual do map', () {
    final entity = activity();
    final restored = ActivityEntity.fromMap(entity.toMap());

    expect(restored.toMap(), entity.toMap());
    expect(restored.maxSpeed, isNull);
    expect(restored.finishedAt, isNull);
    expect(restored.startedAt, DateTime(2026, 11, 21, 7, 12));
  });

  test('atividade com campos opcionais volta igual do map', () {
    final entity = ActivityEntity(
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
      syncStatus: SyncStatus.synced,
      updatedAt: DateTime(2026, 11, 20, 8),
      syncedAt: DateTime(2026, 11, 20, 9),
      syncedSequence: 120,
      deletedAt: DateTime(2026, 11, 20, 10),
    );
    final restored = ActivityEntity.fromMap(entity.toMap());

    expect(restored.toMap(), entity.toMap());
    expect(restored.finishedAt, DateTime(2026, 11, 20, 7, 34));
    expect(restored.syncStatus, SyncStatus.synced);
    expect(restored.userId, 'u1');
    expect(restored.syncedSequence, 120);
    expect(restored.isDeleted, isTrue);
  });

  test('atividade nova fica pendente de sincronização', () {
    final entity = ActivityEntity(
      activityId: 'a3',
      userId: 'u1',
      title: 'Corrida',
      distanceInMeters: 0,
      durationInSeconds: 0,
      averagePace: 0,
      averageSpeed: 0,
      startedAt: DateTime(2026, 11, 21),
      createdAt: DateTime(2026, 11, 21),
      status: 'recording',
      updatedAt: DateTime(2026, 11, 21),
    );

    expect(entity.syncStatus, SyncStatus.pending);
  });

  test('ponto volta igual do map, com e sem campos opcionais', () {
    final simple = point(1);
    final complete = ActivityPointEntity(
      activityId: 'a1',
      sequence: 2,
      latitude: -23.5505,
      longitude: -46.6333,
      recordedAt: DateTime(2026, 11, 21, 7, 12, 5),
      altitude: 760,
      speed: 2.8,
      accuracy: 4.5,
    );

    for (final entity in [simple, complete]) {
      final restored = ActivityPointEntity.fromMap(entity.toMap());
      expect(restored.toMap(), entity.toMap());
    }
  });
}
