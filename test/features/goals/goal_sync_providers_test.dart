import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project/core/database/app_database.dart';
import 'package:project/core/database/database_provider.dart';
import 'package:project/features/auth/auth_providers.dart';
import 'package:project/features/goals/data/local/goal_local_data_source.dart';
import 'package:project/features/goals/data/remote/remote_goal.dart';
import 'package:project/features/goals/domain/goal_period.dart';
import 'package:project/features/goals/goals_providers.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'fake_goal_remote_data_source.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  final at = DateTime(2026, 11, 21, 8);
  final account = NotifierProvider<_Account, String?>(_Account.new);

  late Database db;
  late Map<String, FakeGoalRemoteDataSource> servers;
  late ProviderContainer container;

  setUp(() async {
    db = await AppDatabase.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    servers = {
      '1': FakeGoalRemoteDataSource(),
      '2': FakeGoalRemoteDataSource(),
    };
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        userIdProvider.overrideWith((ref) => ref.watch(account)),
        goalRemoteDataSourceProvider.overrideWith(
          (ref) => servers[ref.watch(userIdProvider)],
        ),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 100));

  void signIn(String id) => container.read(account.notifier).set(id);

  RemoteGoal weekly() =>
      RemoteGoal(period: GoalPeriod.weekly, targetKm: 25, updatedAt: at);

  test('sem sessão não há o que sincronizar', () {
    expect(container.read(goalSyncProvider), isNull);
  });

  test('trocar de conta no meio do envio não mistura as metas', () async {
    final local = GoalLocalDataSource(db, userId: '1');
    await local.saveGoal(GoalPeriod.weekly, 25, at: at);
    await local.saveGoal(GoalPeriod.daily, 5, at: at);
    final sending = Completer<void>();
    final release = Completer<void>();
    servers['1']!.onPush = (_) async {
      if (!sending.isCompleted) sending.complete();
      await release.future;
    };
    signIn('1');
    container.listen(goalSyncProvider, (_, _) {});
    await sending.future;

    signIn('2');
    await container.pump();
    release.complete();
    await settle();

    expect(servers['1']!.sent.map((goal) => goal.userId), ['1', '1']);
    expect(servers['2']!.sent, isEmpty);
    expect(await GoalLocalDataSource(db, userId: '2').listGoals(), isEmpty);
  });

  test('trocar de conta no meio da busca grava só na conta buscada', () async {
    servers['1']!.goals[GoalPeriod.weekly] = weekly();
    final fetching = Completer<void>();
    final release = Completer<void>();
    servers['1']!.onFetch = () async {
      fetching.complete();
      await release.future;
    };
    signIn('1');
    container.listen(goalSyncProvider, (_, _) {});
    await fetching.future;

    signIn('2');
    await container.pump();
    release.complete();
    await settle();

    expect(
      await GoalLocalDataSource(db, userId: '1').listGoals(),
      hasLength(1),
    );
    expect(await GoalLocalDataSource(db, userId: '2').listGoals(), isEmpty);
    expect(servers['2']!.sent, isEmpty);
  });

  test('o que chega do servidor atualiza as metas na tela', () async {
    servers['1']!.goals[GoalPeriod.weekly] = weekly();
    final release = Completer<void>();
    servers['1']!.onFetch = () => release.future;
    signIn('1');
    container.listen(goalsOverviewProvider, (_, _) {});
    expect(
      (await container.read(goalsOverviewProvider.future))!.goals,
      isEmpty,
    );

    container.listen(goalSyncProvider, (_, _) {});
    release.complete();
    await settle();

    final overview = await container.read(goalsOverviewProvider.future);
    expect(overview!.goals.single.distance.targetKm, 25);
  });
}

class _Account extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String id) => state = id;
}
