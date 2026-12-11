import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../../features/activity/data/local/activity_entity.dart';
import '../../features/activity/data/local/activity_point_entity.dart';

// Banco local do app. No offline first ele é a fonte da verdade.
abstract final class AppDatabase {
  static const _fileName = 'pace.db';
  static const _version = 1;

  static Future<Database> open({DatabaseFactory? factory, String? path}) async {
    final dbFactory = factory ?? databaseFactory;
    final dbPath = path ?? join(await dbFactory.getDatabasesPath(), _fileName);

    return dbFactory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: _version,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: _create,
      ),
    );
  }

  static Future<void> _create(Database db, int version) async {
    final batch = db.batch();
    batch.execute('''
      CREATE TABLE ${ActivityEntity.table} (
        ${ActivityEntity.colActivityId} TEXT PRIMARY KEY,
        ${ActivityEntity.colTitle} TEXT NOT NULL,
        ${ActivityEntity.colDistanceInMeters} REAL NOT NULL,
        ${ActivityEntity.colDurationInSeconds} INTEGER NOT NULL,
        ${ActivityEntity.colAveragePace} REAL NOT NULL,
        ${ActivityEntity.colAverageSpeed} REAL NOT NULL,
        ${ActivityEntity.colMaxSpeed} REAL,
        ${ActivityEntity.colElevationGain} REAL,
        ${ActivityEntity.colStartedAt} INTEGER NOT NULL,
        ${ActivityEntity.colFinishedAt} INTEGER,
        ${ActivityEntity.colCreatedAt} INTEGER NOT NULL,
        ${ActivityEntity.colStatus} TEXT NOT NULL,
        ${ActivityEntity.colSyncStatus} TEXT NOT NULL,
        ${ActivityEntity.colUpdatedAt} INTEGER NOT NULL
      )
    ''');
    batch.execute('''
      CREATE INDEX idx_activities_sync_status
      ON ${ActivityEntity.table} (${ActivityEntity.colSyncStatus})
    ''');
    batch.execute('''
      CREATE TABLE ${ActivityPointEntity.table} (
        ${ActivityPointEntity.colActivityId} TEXT NOT NULL
          REFERENCES ${ActivityEntity.table} (${ActivityEntity.colActivityId})
          ON DELETE CASCADE,
        ${ActivityPointEntity.colSequence} INTEGER NOT NULL,
        ${ActivityPointEntity.colLatitude} REAL NOT NULL,
        ${ActivityPointEntity.colLongitude} REAL NOT NULL,
        ${ActivityPointEntity.colRecordedAt} INTEGER NOT NULL,
        ${ActivityPointEntity.colAltitude} REAL,
        ${ActivityPointEntity.colSpeed} REAL,
        ${ActivityPointEntity.colAccuracy} REAL,
        PRIMARY KEY (
          ${ActivityPointEntity.colActivityId},
          ${ActivityPointEntity.colSequence}
        )
      )
    ''');
    await batch.commit(noResult: true);
  }
}
