import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:project/core/database/app_database.dart';
import 'package:project/core/sync/sync_status.dart';
import 'package:project/features/goals/data/goal_sync_service.dart';
import 'package:project/features/goals/data/local/goal_local_data_source.dart';
import 'package:project/features/goals/domain/goal_period.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'fake_goal_remote_data_source.dart';

void main() {
  sqfliteFfiInit();

  const weekly = GoalPeriod.weekly;
  final morning = DateTime(2026, 11, 21, 8);
  final noon = DateTime(2026, 11, 21, 12);

  late FakeGoalRemoteDataSource remote;
  late Directory folder;
  var pulls = 0;

  setUp(() async {
    remote = FakeGoalRemoteDataSource();
    folder = await Directory.systemTemp.createTemp('pace_test');
    pulls = 0;
  });

  tearDown(() => folder.delete(recursive: true));

  // Cada aparelho tem o próprio arquivo de banco.
  Future<({GoalLocalDataSource local, GoalSyncService sync})> device(
    String name,
  ) async {
    final db = await AppDatabase.open(
      factory: databaseFactoryFfi,
      path: join(folder.path, '$name.db'),
    );
    addTearDown(db.close);
    final local = GoalLocalDataSource(db, userId: 'u1');
    return (
      local: local,
      sync: GoalSyncService(
        local: local,
        remote: remote,
        onPulled: () => pulls++,
      ),
    );
  }

  test('envia a meta e outro aparelho a recebe uma única vez', () async {
    final phone = await device('phone');
    final tablet = await device('tablet');
    await phone.local.saveGoal(weekly, 25, at: morning);

    expect(await phone.sync.sync(), isTrue);
    expect(await tablet.sync.sync(), isTrue);
    await tablet.sync.sync();

    final received = (await tablet.local.listGoals()).single;
    expect(received.targetKm, 25);
    expect(received.updatedAt, morning);
    expect(received.syncStatus, SyncStatus.synced);
    expect(remote.sent, hasLength(1));
    expect(pulls, 1);
  });

  test('entre dois aparelhos vence a última edição', () async {
    final phone = await device('phone');
    final tablet = await device('tablet');
    await tablet.local.saveGoal(weekly, 40, at: noon);
    await phone.local.saveGoal(weekly, 25, at: morning);

    await tablet.sync.sync();
    await phone.sync.sync();

    expect((await phone.local.listGoals()).single.targetKm, 40);
    expect(remote.goals[weekly]!.targetKm, 40);
    expect(await phone.local.listPendingSync(), isEmpty);
  });

  test('edição feita durante o envio continua pendente', () async {
    final phone = await device('phone');
    await phone.local.saveGoal(weekly, 25, at: noon);
    remote.onPush = (_) async {
      remote.onPush = null;
      // Relógio atrasado: a versão avança mesmo assim.
      await phone.local.saveGoal(weekly, 30, at: morning);
    };

    expect(await phone.sync.sync(), isFalse);
    final pending = (await phone.local.listPendingSync()).single;
    expect(pending.targetKm, 30);
    expect(pending.updatedAt.isAfter(noon), isTrue);

    expect(await phone.sync.sync(), isTrue);
    expect(remote.goals[weekly]!.targetKm, 30);
  });

  test('edição feita durante a busca não é sobrescrita', () async {
    final phone = await device('phone');
    final tablet = await device('tablet');
    await tablet.local.saveGoal(weekly, 40, at: morning);
    await tablet.sync.sync();
    remote.onFetch = () => phone.local.saveGoal(weekly, 30, at: noon);

    await phone.sync.sync();

    expect((await phone.local.listGoals()).single.targetKm, 30);
    expect(remote.goals[weekly]!.targetKm, 30);
  });

  test(
    'envio recusado por ser antigo converge na tentativa seguinte',
    () async {
      final phone = await device('phone');
      final tablet = await device('tablet');
      await phone.local.saveGoal(weekly, 25, at: morning);
      await tablet.local.saveGoal(weekly, 40, at: noon);
      // O outro aparelho grava entre a busca e o envio deste.
      remote.onPush = (_) async {
        remote.onPush = null;
        await tablet.sync.sync();
      };

      expect(await phone.sync.sync(), isFalse);
      expect(await phone.sync.sync(), isTrue);
      expect((await phone.local.listGoals()).single.targetKm, 40);
    },
  );

  test('a falha de uma meta não impede as outras', () async {
    final phone = await device('phone');
    await phone.local.saveGoal(GoalPeriod.monthly, 80, at: morning);
    await phone.local.saveGoal(weekly, 25, at: morning);
    remote.failing.add(GoalPeriod.monthly);

    expect(await phone.sync.sync(), isFalse);
    expect(remote.goals.keys, [weekly]);
    expect(
      (await phone.local.listPendingSync()).single.period,
      GoalPeriod.monthly,
    );
  });

  test('tempo esgotado interrompe o envio', () async {
    final phone = await device('phone');
    await phone.local.saveGoal(weekly, 25, at: morning);
    remote.onPush = (_) async => throw TimeoutException('lento');

    await expectLater(phone.sync.sync(), throwsA(isA<TimeoutException>()));
    expect(await phone.local.listPendingSync(), hasLength(1));
  });
}
