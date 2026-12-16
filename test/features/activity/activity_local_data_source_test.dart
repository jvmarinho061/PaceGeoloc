import 'package:flutter_test/flutter_test.dart';
import 'package:project/core/database/app_database.dart';
import 'package:project/features/activity/data/local/activity_local_data_source.dart';
import 'package:project/features/activity/data/local/sync_status.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'activity_fixtures.dart';

void main() {
  sqfliteFfiInit();

  final later = DateTime(2026, 11, 21, 9);

  late Database db;
  late ActivityLocalDataSource dataSource;

  setUp(() async {
    db = await AppDatabase.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    dataSource = ActivityLocalDataSource(db, userId: 'u1');
  });

  tearDown(() => db.close());

  Future<void> saveSynced() async {
    await dataSource.saveActivity(activity());
    await dataSource.markSynced(activity(), at: later);
  }

  test('salva e lê a atividade', () async {
    await dataSource.saveActivity(activity());

    final found = await dataSource.findActivity('a1');

    expect(found?.toMap(), activity().toMap());
    expect(await dataSource.findActivity('outra'), isNull);
  });

  test('salvar de novo atualiza sem apagar os pontos', () async {
    await dataSource.saveActivity(activity());
    await dataSource.addPoints([point(0), point(1)], at: later);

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
    await dataSource.addPoints([point(2), point(0), point(1)], at: later);

    final points = await dataSource.listPoints('a1');

    expect(points.map((p) => p.sequence), [0, 1, 2]);
    expect(points.first.toMap(), point(0).toMap());
  });

  group('contas no mesmo aparelho', () {
    late ActivityLocalDataSource other;

    setUp(() async {
      other = ActivityLocalDataSource(db, userId: 'u2');
      await dataSource.saveActivity(activity());
      await dataSource.addPoints([point(0)], at: later);
    });

    test('uma não vê as atividades da outra', () async {
      expect(await other.listActivities(), isEmpty);
      expect(await other.findActivity('a1'), isNull);
      expect(await other.listPoints('a1'), isEmpty);
      expect(await other.listPendingSync(), isEmpty);
    });

    test('uma não altera as atividades da outra', () async {
      await other.deleteActivity('a1', at: later);
      await expectLater(
        other.addPoints([point(1)], at: later),
        throwsStateError,
      );
      await expectLater(other.saveActivity(activity()), throwsArgumentError);

      expect(await dataSource.findActivity('a1'), isNotNull);
      expect(await dataSource.listPoints('a1'), hasLength(1));
    });

    test('cada uma tem o próprio cursor', () async {
      await dataSource.savePullCursor(10);
      await dataSource.savePullCursor(20);

      expect(await dataSource.readPullCursor(), 20);
      expect(await other.readPullCursor(), isNull);
    });
  });

  test('ponto de atividade inexistente é recusado', () async {
    await expectLater(
      dataSource.addPoints([point(0, activityId: 'inexistente')], at: later),
      throwsStateError,
    );
  });

  test('sincronizar não altera a data da última mudança', () async {
    await saveSynced();

    expect(await dataSource.listPendingSync(), isEmpty);
    final synced = await dataSource.findActivity('a1');
    expect(synced?.syncStatus, SyncStatus.synced);
    expect(synced?.syncedAt, later);
    expect(synced?.updatedAt, activity().updatedAt);
  });

  test('atividade editada durante o envio continua pendente', () async {
    await dataSource.saveActivity(activity());
    final sent = (await dataSource.listPendingSync()).single;

    await dataSource.saveActivity(activity(title: 'Corrida moderada'));
    await dataSource.markSynced(sent, at: later);

    final pending = (await dataSource.listPendingSync()).single;
    expect(pending.title, 'Corrida moderada');
    expect(pending.syncedAt, isNull);
  });

  test('editar volta para pendente e mantém o que já foi enviado', () async {
    await dataSource.saveActivity(activity());
    await dataSource.addPoints([point(0), point(1)], at: later);
    await dataSource.markPointsSynced('a1', points(2), after: null);
    await dataSource.markSynced(
      (await dataSource.findActivity('a1'))!,
      at: later,
    );

    // A cópia da UI é de antes da sincronização.
    await dataSource.saveActivity(
      activity(title: 'Corrida moderada', syncStatus: SyncStatus.synced),
    );

    final edited = (await dataSource.listPendingSync()).single;
    expect(edited.title, 'Corrida moderada');
    expect(edited.syncedAt, later);
    expect(edited.syncedSequence, 1);
  });

  test('edição avança a versão mesmo com o relógio atrasado', () async {
    await dataSource.saveActivity(activity(updatedAt: later));

    await dataSource.saveActivity(
      activity(updatedAt: later.subtract(const Duration(hours: 1))),
    );

    final edited = await dataSource.findActivity('a1');
    expect(edited?.updatedAt, later.add(const Duration(milliseconds: 1)));
  });

  test('receber pontos volta a atividade para pendente', () async {
    await saveSynced();

    await dataSource.addPoints([point(0)], at: later);

    final pending = (await dataSource.listPendingSync()).single;
    expect(pending.updatedAt, later);
  });

  test('ponto atrasado volta para a fila de envio', () async {
    await dataSource.saveActivity(activity());
    await dataSource.addPoints([point(0), point(2)], at: later);
    await dataSource.markPointsSynced('a1', [point(0), point(2)], after: null);

    await dataSource.addPoints([point(1)], at: later);

    final pending = (await dataSource.listPendingSync()).single;
    expect(pending.syncedSequence, 0);
  });

  test('ponto que entra durante o envio não é dado como enviado', () async {
    await dataSource.saveActivity(activity());
    await dataSource.addPoints([point(0), point(2)], at: later);
    final sent = await dataSource.listPoints('a1');

    await dataSource.addPoints([point(1)], at: later);

    expect(await dataSource.markPointsSynced('a1', sent, after: null), isFalse);
    expect((await dataSource.findActivity('a1'))?.syncedSequence, isNull);
  });

  test('excluída some das listas mas continua pendente', () async {
    await dataSource.saveActivity(activity());
    await dataSource.addPoints([point(0), point(1)], at: later);

    final deletedAt = later.add(const Duration(minutes: 1));
    await dataSource.deleteActivity('a1', at: deletedAt);

    expect(await dataSource.findActivity('a1'), isNull);
    expect(await dataSource.listActivities(), isEmpty);
    expect(await dataSource.listPoints('a1'), isEmpty);
    final pending = (await dataSource.listPendingSync()).single;
    expect(pending.deletedAt, deletedAt);
    expect(pending.updatedAt, deletedAt);
    await expectLater(
      dataSource.addPoints([point(2)], at: deletedAt),
      throwsStateError,
    );
  });

  test('só apaga de vez, com os pontos, o que foi excluído', () async {
    await dataSource.saveActivity(activity());
    await dataSource.addPoints([point(0), point(1)], at: later);

    await dataSource.purgeDeleted((await dataSource.findActivity('a1'))!);
    expect(await dataSource.findActivity('a1'), isNotNull);

    await dataSource.deleteActivity('a1', at: later);
    await dataSource.purgeDeleted((await dataSource.listPendingSync()).single);

    expect(await dataSource.findForSync('a1'), isNull);
    expect(await db.query('activity_points'), isEmpty);
  });
}
