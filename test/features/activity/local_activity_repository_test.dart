import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project/core/database/app_database.dart';
import 'package:project/core/database/database_provider.dart';
import 'package:project/features/activity/activity_providers.dart';
import 'package:project/features/activity/data/local/activity_local_data_source.dart';
import 'package:project/features/activity/data/local_activity_repository.dart';
import 'package:project/features/auth/auth_providers.dart';
import 'package:project/features/auth/domain/auth_user.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'activity_fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late Database db;
  late ActivityLocalDataSource local;

  setUp(() async {
    db = await AppDatabase.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    local = ActivityLocalDataSource(db, userId: 'u1');
  });

  tearDown(() => db.close());

  test('traz só as corridas não excluídas da conta, da mais recente', () async {
    await local.saveActivity(
      activity(id: 'antiga', startedAt: DateTime(2025, 3, 1)),
    );
    await local.saveActivity(
      activity(id: 'nova', title: 'Nova', averagePace: 0),
    );
    await local.saveActivity(activity(id: 'excluida'));
    await local.deleteActivity('excluida', at: DateTime(2026, 11, 22));
    await ActivityLocalDataSource(
      db,
      userId: 'u2',
    ).saveActivity(activity(id: 'alheia', userId: 'u2'));

    final history = await LocalActivityRepository(
      local,
      clock: () => DateTime(2026, 11, 21, 12),
    ).fetchHistory();

    expect(history.runs.map((run) => run.title), ['Nova', 'Corrida leve']);
    expect(history.runs.first.distanceKm, 2.5);
    expect(history.runs.first.duration, const Duration(minutes: 15));
    expect(history.runs.first.averagePace, isNull);
    expect(history.week.runCount, 1);
  });

  test('o histórico recalcula quando as atividades mudam', () async {
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        authSessionProvider.overrideWithValue(
          const AsyncData(AuthUser(id: 'u1')),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(runHistoryProvider, (_, _) {});
    expect((await container.read(runHistoryProvider.future))!.runs, isEmpty);

    await local.saveActivity(activity());
    container.read(activityRevisionProvider.notifier).bump();

    final history = await container.read(runHistoryProvider.future);
    expect(history!.runs, hasLength(1));
  });
}
