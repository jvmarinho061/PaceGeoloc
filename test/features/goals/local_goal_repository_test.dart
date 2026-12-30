import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project/core/database/app_database.dart';
import 'package:project/features/activity/activity_providers.dart';
import 'package:project/features/activity/data/local/activity_local_data_source.dart';
import 'package:project/features/goals/data/local/goal_local_data_source.dart';
import 'package:project/features/goals/data/local_goal_repository.dart';
import 'package:project/features/goals/domain/goal_period.dart';
import 'package:project/features/goals/goals_providers.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../activity/activity_fixtures.dart';
import 'fake_goal_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  final today = DateTime(2027, 1, 1, 12);
  late Database db;
  late ActivityLocalDataSource activities;

  setUp(() async {
    db = await AppDatabase.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    activities = ActivityLocalDataSource(db, userId: 'u1');
  });

  tearDown(() => db.close());

  LocalGoalRepository repository([String userId = 'u1']) => LocalGoalRepository(
    GoalLocalDataSource(db, userId: userId),
    ActivityLocalDataSource(db, userId: userId),
    clock: () => today,
  );

  test('salvar de novo o mesmo período troca a distância', () async {
    await repository().save(GoalPeriod.monthly, 80);
    await repository().save(GoalPeriod.monthly, 100);

    final goal = (await repository().fetchOverview()).goals.single;

    expect(goal.distance.targetKm, 100);
  });

  test('cada conta vê só as próprias metas e corridas', () async {
    await repository().save(GoalPeriod.daily, 5);
    await activities.saveActivity(activity(startedAt: today));

    expect((await repository('u2').fetchOverview()).goals, isEmpty);
    await repository('u2').save(GoalPeriod.daily, 3);
    final other = (await repository('u2').fetchOverview()).goals.single;
    expect(other.distance.completedKm, 0);
  });

  test('a semana conta corridas do ano anterior e ignora excluídas', () async {
    await activities.saveActivity(
      activity(id: 'semana', startedAt: DateTime(2026, 12, 28, 7)),
    );
    await activities.saveActivity(activity(id: 'excluida', startedAt: today));
    await activities.deleteActivity('excluida', at: today);
    await repository().save(GoalPeriod.monthly, 80);
    await repository().save(GoalPeriod.weekly, 25);

    final goals = (await repository().fetchOverview()).goals;

    expect(goals.first.distance.completedKm, 0);
    expect(goals.last.distance.completedKm, 2.5);
  });

  test('as metas são lidas de novo quando as atividades mudam', () async {
    final fake = FakeGoalRepository.sample();
    final container = ProviderContainer(
      overrides: [goalRepositoryProvider.overrideWithValue(fake)],
    );
    addTearDown(container.dispose);
    container.listen(goalsOverviewProvider, (_, _) {});
    await container.read(goalsOverviewProvider.future);

    fake.targetsKm[GoalPeriod.daily] = 5;
    container.read(activityRevisionProvider.notifier).bump();
    final overview = await container.read(goalsOverviewProvider.future);

    expect(overview!.goals, hasLength(2));
  });

  test('sem conta, não há repositório de metas', () {
    final container = ProviderContainer(
      overrides: [activityLocalDataSourceProvider.overrideWithValue(null)],
    );
    addTearDown(container.dispose);

    expect(container.read(goalRepositoryProvider), isNull);
  });
}
