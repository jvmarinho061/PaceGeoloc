import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:project/core/database/app_database.dart';
import 'package:project/features/activity/data/local/activity_local_data_source.dart';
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
  });
}
