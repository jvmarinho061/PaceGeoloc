import 'package:flutter_test/flutter_test.dart';
import 'package:project/core/database/app_database.dart';
import 'package:project/features/activity/data/local/activity_local_data_source.dart';
import 'package:project/features/activity/data/local/sync_status.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'activity_fixtures.dart';

void main() {
  sqfliteFfiInit();

  late Database db;
  late ActivityLocalDataSource dataSource;

  setUp(() async {
    db = await AppDatabase.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    dataSource = ActivityLocalDataSource(db);
  });

  tearDown(() => db.close());

  test('salva e lê a atividade', () async {
    await dataSource.saveActivity(activity());

    final found = await dataSource.findActivity('a1');

    expect(found?.toMap(), activity().toMap());
    expect(await dataSource.findActivity('outra'), isNull);
  });

  test('salvar de novo atualiza sem apagar os pontos', () async {
    await dataSource.saveActivity(activity());
    await dataSource.addPoints([point(0), point(1)]);

    await dataSource.saveActivity(activity(title: 'Corrida moderada'));

    final activities = await dataSource.listActivities();
    expect(activities, hasLength(1));
    expect(activities.single.title, 'Corrida moderada');
    expect(await dataSource.listPoints('a1'), hasLength(2));
  });

  test('lista atividades da mais recente para a mais antiga', () async {
    await dataSource.saveActivity(
      activity(id: 'antiga', startedAt: DateTime(2026, 11, 16, 7)),
    );
    await dataSource.saveActivity(
      activity(id: 'nova', startedAt: DateTime(2026, 11, 20, 7)),
    );

    final ids = (await dataSource.listActivities()).map((a) => a.activityId);

    expect(ids, ['nova', 'antiga']);
  });

  test('pontos voltam ordenados pela sequência', () async {
    await dataSource.saveActivity(activity());
    await dataSource.addPoints([point(2), point(0), point(1)]);

    final points = await dataSource.listPoints('a1');

    expect(points.map((p) => p.sequence), [0, 1, 2]);
    expect(points.first.toMap(), point(0).toMap());
  });

  test('ponto de atividade inexistente é recusado', () async {
    await expectLater(
      dataSource.addPoints([point(0, activityId: 'inexistente')]),
      throwsA(isA<DatabaseException>()),
    );
  });

  test('marcar como sincronizada tira a atividade dos pendentes', () async {
    await dataSource.saveActivity(activity(id: 'a1'));
    await dataSource.saveActivity(
      activity(id: 'a2', syncStatus: SyncStatus.synced),
    );

    final pending = await dataSource.listPendingSync();
    expect(pending.map((a) => a.activityId), ['a1']);

    final syncedAt = DateTime(2026, 11, 21, 9);
    await dataSource.markSynced('a1', at: syncedAt);

    expect(await dataSource.listPendingSync(), isEmpty);
    final synced = await dataSource.findActivity('a1');
    expect(synced?.syncStatus, SyncStatus.synced);
    expect(synced?.updatedAt, syncedAt);
  });

  test('apagar a atividade apaga os pontos', () async {
    await dataSource.saveActivity(activity());
    await dataSource.addPoints([point(0), point(1)]);

    await dataSource.deleteActivity('a1');

    expect(await dataSource.findActivity('a1'), isNull);
    expect(await dataSource.listPoints('a1'), isEmpty);
  });
}
