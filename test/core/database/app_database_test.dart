import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:project/core/database/app_database.dart';
import 'package:project/features/activity/data/local/activity_local_data_source.dart';
import 'package:project/features/goals/data/local/goal_local_data_source.dart';
import 'package:project/features/goals/domain/goal_period.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../features/activity/activity_fixtures.dart';

void main() {
  sqfliteFfiInit();

  test('banco da versão 1 ganha o dono e os campos de sincronização', () async {
    final folder = await Directory.systemTemp.createTemp('pace_test');
    addTearDown(() => folder.delete(recursive: true));
    final path = join(folder.path, 'pace.db');

    final old = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) async {
          await db.execute('''
            CREATE TABLE activities (
              activity_id TEXT PRIMARY KEY,
              title TEXT NOT NULL,
              sync_status TEXT NOT NULL
            )
          ''');
          await db.execute(
            'CREATE INDEX idx_activities_sync_status '
            'ON activities (sync_status)',
          );
          await db.execute('''
            CREATE TABLE activity_points (
              activity_id TEXT NOT NULL
                REFERENCES activities (activity_id) ON DELETE CASCADE,
              sequence INTEGER NOT NULL,
              PRIMARY KEY (activity_id, sequence)
            )
          ''');
        },
      ),
    );
    await old.close();

    final db = await AppDatabase.open(factory: databaseFactoryFfi, path: path);
    addTearDown(db.close);

    final dataSource = ActivityLocalDataSource(db, userId: 'u1');
    await dataSource.saveActivity(activity());
    await dataSource.addPoints([point(0)], at: DateTime(2026, 11, 21, 8));
    await dataSource.savePullCursor(10);

    expect((await dataSource.listActivities()).single.userId, 'u1');
    expect(await dataSource.listPoints('a1'), hasLength(1));
    expect(await dataSource.readPullCursor(), 10);
    final goals = GoalLocalDataSource(db, userId: 'u1');
    await goals.saveGoal(GoalPeriod.daily, 5, at: DateTime(2026, 11, 21));
    expect(await goals.listGoals(), hasLength(1));
  });

  test('banco da versão 2 ganha as metas sem perder atividades', () async {
    final folder = await Directory.systemTemp.createTemp('pace_test');
    addTearDown(() => folder.delete(recursive: true));
    final path = join(folder.path, 'pace.db');

    // Volta um banco novo ao esquema da versão 2.
    final old = await AppDatabase.open(factory: databaseFactoryFfi, path: path);
    await ActivityLocalDataSource(old, userId: 'u1').saveActivity(activity());
    await old.execute('DROP TABLE goals');
    await old.setVersion(2);
    await old.close();

    final db = await AppDatabase.open(factory: databaseFactoryFfi, path: path);
    addTearDown(db.close);

    final activities = ActivityLocalDataSource(db, userId: 'u1');
    expect(await activities.listActivities(), hasLength(1));
    expect(await GoalLocalDataSource(db, userId: 'u1').listGoals(), isEmpty);
  });

  test('banco da versão 3 mantém as metas, pendentes de envio', () async {
    final folder = await Directory.systemTemp.createTemp('pace_test');
    addTearDown(() => folder.delete(recursive: true));
    final path = join(folder.path, 'pace.db');
    final savedAt = DateTime(2026, 11, 20, 9);

    // Volta um banco novo ao esquema da versão 3.
    final old = await AppDatabase.open(factory: databaseFactoryFfi, path: path);
    await old.execute('DROP TABLE goals');
    await old.execute('''
      CREATE TABLE goals (
        user_id TEXT NOT NULL,
        period TEXT NOT NULL,
        target_km REAL NOT NULL,
        updated_at INTEGER NOT NULL,
        PRIMARY KEY (user_id, period)
      )
    ''');
    await old.insert('goals', {
      'user_id': 'u1',
      'period': 'weekly',
      'target_km': 25,
      'updated_at': savedAt.millisecondsSinceEpoch,
    });
    await old.setVersion(3);
    await old.close();

    final db = await AppDatabase.open(factory: databaseFactoryFfi, path: path);
    addTearDown(db.close);

    final goal = (await GoalLocalDataSource(
      db,
      userId: 'u1',
    ).listPendingSync()).single;
    expect(goal.period, GoalPeriod.weekly);
    expect(goal.targetKm, 25);
    expect(goal.updatedAt, savedAt);
  });
}
