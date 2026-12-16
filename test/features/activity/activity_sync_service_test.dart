import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:project/core/database/app_database.dart';
import 'package:project/features/activity/data/activity_sync_service.dart';
import 'package:project/features/activity/data/local/activity_local_data_source.dart';
import 'package:project/features/activity/data/local/sync_status.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'activity_fixtures.dart';
import 'fake_activity_remote_data_source.dart';

typedef _Device = ({ActivityLocalDataSource local, ActivitySyncService sync});

void main() {
  sqfliteFfiInit();

  DateTime at(int minute) => DateTime(2026, 11, 21, 9, minute);

  late FakeActivityRemoteDataSource remote;
  late _Device phone;
  late _Device tablet;

  // Cada aparelho tem o próprio arquivo: o sqflite abre uma vez só cada
  // caminho, e em memória os dois dividiriam o mesmo banco.
  Future<_Device> openDevice() async {
    final folder = await Directory.systemTemp.createTemp('pace_test');
    final db = await AppDatabase.open(
      factory: databaseFactoryFfi,
      path: join(folder.path, 'pace.db'),
    );
    addTearDown(() async {
      await db.close();
      await folder.delete(recursive: true);
    });
    final local = ActivityLocalDataSource(db, userId: 'u1');
    return (
      local: local,
      sync: ActivitySyncService(
        local: local,
        remote: remote,
        now: () => at(59),
      ),
    );
  }

  setUp(() async {
    remote = FakeActivityRemoteDataSource(maxPointsPerPush: 3);
    phone = await openDevice();
    tablet = await openDevice();
  });

  Future<void> record(int count) async {
    await phone.local.saveActivity(activity());
    await phone.local.addPoints(points(count), at: at(0));
  }

  Future<List<int>> sequences(_Device device) async => [
    for (final point in await device.local.listPoints('a1')) point.sequence,
  ];

  group('envio', () {
    test('manda a atividade só no último lote de pontos', () async {
      await record(8);

      expect(await phone.sync.sync(), isTrue);

      expect(remote.calls, [
        'pontos a1 0-2',
        'pontos a1 3-5',
        'atividade a1 6-7',
      ]);
      final sent = await phone.local.findActivity('a1');
      expect(sent?.syncStatus, SyncStatus.synced);
      expect(sent?.syncedAt, at(59));
      expect(sent?.updatedAt, at(0));
      expect(sent?.syncedSequence, 7);
    });

    test('lote cheio ainda manda a atividade', () async {
      await record(3);

      expect(await phone.sync.sync(), isTrue);

      expect(remote.calls, ['pontos a1 0-2', 'atividade a1']);
    });

    test('mudar o título não reenvia os pontos', () async {
      await record(5);
      await phone.sync.sync();
      remote.calls.clear();

      await phone.local.saveActivity(activity(title: 'Corrida moderada'));
      await phone.sync.sync();

      expect(remote.calls, ['atividade a1']);
      expect(remote.changes['a1']?.activity?.title, 'Corrida moderada');
    });

    test('falha no meio continua de onde parou', () async {
      await record(8);
      remote.beforePush = (call) async {
        if (call == 'pontos a1 3-5') throw Exception('sem rede');
      };

      expect(await phone.sync.sync(), isFalse);
      expect(remote.changes, isEmpty);

      remote.beforePush = (_) async {};
      expect(await phone.sync.sync(), isTrue);

      expect(remote.calls, [
        'pontos a1 0-2',
        'pontos a1 3-5',
        'atividade a1 6-7',
      ]);
    });

    test('falha de uma atividade não impede as outras', () async {
      await phone.local.saveActivity(activity(id: 'a1'));
      await phone.local.saveActivity(activity(id: 'a2'));
      remote.beforePush = (call) async {
        if (call.contains('a1')) throw Exception('recusada');
      };

      expect(await phone.sync.sync(), isFalse);

      expect(remote.changes.keys, ['a2']);
      final pending = await phone.local.listPendingSync();
      expect(pending.map((a) => a.activityId), ['a1']);
    });

    test('tempo esgotado interrompe o envio das outras', () async {
      await phone.local.saveActivity(activity(id: 'a1'));
      await phone.local.saveActivity(activity(id: 'a2'));
      var attempts = 0;
      remote.beforePush = (_) async {
        attempts++;
        throw TimeoutException('sem rede');
      };

      await expectLater(phone.sync.sync(), throwsA(isA<TimeoutException>()));

      expect(attempts, 1);
      expect(await phone.local.listPendingSync(), hasLength(2));
    });

    test('edição durante o envio é mandada na próxima vez', () async {
      await record(2);
      remote.beforePush = (_) async {
        remote.beforePush = (_) async {};
        await phone.local.saveActivity(
          activity(title: 'Corrida moderada', updatedAt: at(1)),
        );
        await phone.local.addPoints([point(2)], at: at(2));
      };

      expect(await phone.sync.sync(), isFalse);
      expect(remote.changes['a1']?.activity?.title, 'Corrida leve');

      expect(await phone.sync.sync(), isTrue);
      expect(remote.changes['a1']?.activity?.title, 'Corrida moderada');
      expect(remote.calls, ['atividade a1 0-1', 'atividade a1 2-2']);
    });

    test('exclusão durante o envio não é perdida', () async {
      await record(8);
      remote.beforePush = (_) async {
        remote.beforePush = (_) async {};
        await phone.local.deleteActivity('a1', at: at(1));
      };

      expect(await phone.sync.sync(), isFalse);
      expect(await phone.sync.sync(), isTrue);

      expect(remote.changes['a1']?.isDeleted, isTrue);
      expect(remote.points['a1'], isNull);
    });

    test('excluída avisa o servidor e só então sai do aparelho', () async {
      await record(2);
      await phone.sync.sync();
      await phone.local.deleteActivity('a1', at: at(1));
      remote.beforePush = (_) async => throw Exception('sem rede');

      expect(await phone.sync.sync(), isFalse);
      expect(await phone.local.findForSync('a1'), isNotNull);

      remote.beforePush = (_) async {};
      expect(await phone.sync.sync(), isTrue);
      expect(await phone.local.findForSync('a1'), isNull);
      expect(remote.changes['a1']?.isDeleted, isTrue);
    });
  });

  group('recebimento', () {
    test('outro aparelho recebe a atividade com os pontos', () async {
      await record(8);
      await phone.sync.sync();

      expect(await tablet.sync.sync(), isTrue);

      final received = await tablet.local.findActivity('a1');
      expect(received?.title, 'Corrida leve');
      expect(received?.syncStatus, SyncStatus.synced);
      expect(received?.updatedAt, at(0));
      expect(await sequences(tablet), [0, 1, 2, 3, 4, 5, 6, 7]);
    });

    test('a própria mudança, ao voltar, não baixa nada', () async {
      await record(2);
      await phone.sync.sync();
      remote.calls.clear();

      await phone.sync.sync();

      expect(remote.calls, isEmpty);
    });

    test('falha no meio da leitura continua de onde parou', () async {
      for (final id in ['a1', 'a2', 'a3']) {
        await phone.local.saveActivity(activity(id: id));
      }
      await phone.sync.sync();
      remote.beforeFetchPoints = (id) async {
        if (id == 'a2') throw Exception('sem rede');
      };

      await expectLater(tablet.sync.sync(), throwsException);
      expect(await tablet.local.listActivities(), hasLength(1));

      remote.beforeFetchPoints = (_) async {};
      remote.cursors.clear();
      await tablet.sync.sync();
      await tablet.sync.sync();

      expect(remote.cursors, [1, 3]);
      expect(await tablet.local.listActivities(), hasLength(3));
    });

    test('mudança no servidor baixa só os pontos que faltam', () async {
      await record(2);
      await phone.sync.sync();
      await tablet.sync.sync();
      await phone.local.addPoints([point(2)], at: at(1));
      await phone.sync.sync();
      remote.calls.clear();

      await tablet.sync.sync();

      expect(remote.calls, ['baixar a1 depois de 1']);
      expect(await sequences(tablet), [0, 1, 2]);
    });

    test('exclusão em um aparelho apaga no outro', () async {
      await record(2);
      await phone.sync.sync();
      await tablet.sync.sync();

      await phone.local.deleteActivity('a1', at: at(1));
      await phone.sync.sync();
      await tablet.sync.sync();

      expect(await tablet.local.findForSync('a1'), isNull);
    });

    test('exclusão de atividade desconhecida é ignorada', () async {
      await record(2);
      await phone.local.deleteActivity('a1', at: at(1));
      await phone.sync.sync();

      expect(await tablet.sync.sync(), isTrue);

      expect(await tablet.local.findForSync('a1'), isNull);
    });
  });

  group('conflito', () {
    setUp(() async {
      await record(2);
      await phone.sync.sync();
      await tablet.sync.sync();
    });

    test('edição local mais recente é mantida e reenviada', () async {
      await phone.local.saveActivity(
        activity(title: 'Do celular', updatedAt: at(5)),
      );
      await phone.sync.sync();
      await tablet.local.saveActivity(
        activity(title: 'Do tablet', updatedAt: at(6)),
      );

      await tablet.sync.sync();
      await phone.sync.sync();

      for (final device in [phone, tablet]) {
        final found = await device.local.findActivity('a1');
        expect(found?.title, 'Do tablet');
        expect(found?.syncStatus, SyncStatus.synced);
      }
    });

    test('edição local mais antiga perde para a do servidor', () async {
      await tablet.local.saveActivity(
        activity(title: 'Do tablet', updatedAt: at(4)),
      );
      await phone.local.saveActivity(
        activity(title: 'Do celular', updatedAt: at(5)),
      );
      await phone.sync.sync();

      expect(await tablet.sync.sync(), isTrue);

      final found = await tablet.local.findActivity('a1');
      expect(found?.title, 'Do celular');
      expect(remote.changes['a1']?.activity?.title, 'Do celular');
    });

    test('edição mais recente desfaz a exclusão, com os pontos', () async {
      await phone.local.deleteActivity('a1', at: at(5));
      await phone.sync.sync();
      await tablet.local.saveActivity(
        activity(title: 'Do tablet', updatedAt: at(6)),
      );

      await tablet.sync.sync();
      await phone.sync.sync();

      expect((await phone.local.findActivity('a1'))?.title, 'Do tablet');
      expect(await sequences(phone), [0, 1]);
    });

    test('exclusão mais antiga perde para a edição do servidor', () async {
      await tablet.local.deleteActivity('a1', at: at(4));
      await phone.local.saveActivity(
        activity(title: 'Do celular', updatedAt: at(5)),
      );
      await phone.sync.sync();

      await tablet.sync.sync();

      expect((await tablet.local.findActivity('a1'))?.title, 'Do celular');
      expect(await sequences(tablet), [0, 1]);
    });

    test('pontos não enviados sobrevivem à versão do servidor', () async {
      await phone.local.addPoints([point(2)], at: at(4));
      await tablet.local.saveActivity(
        activity(title: 'Do tablet', updatedAt: at(5)),
      );
      await tablet.sync.sync();

      expect(await phone.sync.sync(), isTrue);
      await tablet.sync.sync();

      for (final device in [phone, tablet]) {
        expect((await device.local.findActivity('a1'))?.title, 'Do tablet');
        expect(await sequences(device), [0, 1, 2]);
      }
    });
  });
}
