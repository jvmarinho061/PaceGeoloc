import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project/core/database/app_database.dart';
import 'package:project/core/database/database_provider.dart';
import 'package:project/features/activity/activity_providers.dart';
import 'package:project/features/activity/data/local/activity_local_data_source.dart';
import 'package:project/features/auth/auth_providers.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../auth/fake_auth_repository.dart';
import 'activity_fixtures.dart';
import 'fake_activity_remote_data_source.dart';

void main() {
  sqfliteFfiInit();

  late Database db;
  late FakeAuthRepository auth;
  late FakeActivityRemoteDataSource remote;
  late ProviderContainer container;

  setUp(() async {
    db = await AppDatabase.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    auth = FakeAuthRepository();
    remote = FakeActivityRemoteDataSource();
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        authRepositoryProvider.overrideWithValue(auth),
        activityRemoteDataSourceProvider.overrideWithValue(remote),
      ],
    );
    container.listen(activitySyncProvider, (_, _) {});
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 100));

  test('sem sessão não há o que sincronizar', () async {
    await settle();

    expect(container.read(activityLocalDataSourceProvider), isNull);
    expect(container.read(activitySyncProvider), isNull);
  });

  test('começar a sessão envia só o que é da conta', () async {
    await ActivityLocalDataSource(
      db,
      userId: '1',
    ).saveActivity(activity(id: 'minha', userId: '1'));
    await ActivityLocalDataSource(
      db,
      userId: '2',
    ).saveActivity(activity(id: 'de outra conta', userId: '2'));

    auth.startSession();
    await settle();

    expect(remote.calls, ['atividade minha']);
  });

  test('sair da conta encerra a sincronização', () async {
    auth.startSession();
    await settle();
    expect(container.read(activitySyncProvider), isNotNull);

    await auth.signOut();
    await settle();

    expect(container.read(activitySyncProvider), isNull);
    expect(container.read(activityLocalDataSourceProvider), isNull);
  });
}
