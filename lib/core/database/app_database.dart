import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../../features/activity/data/local/activity_entity.dart';
import '../../features/activity/data/local/activity_point_entity.dart';
import '../../features/activity/data/local/sync_cursor_entity.dart';
import '../../features/goals/data/local/goal_entity.dart';
import '../sync/sync_status.dart';

// Banco local do app. No offline first ele é a fonte da verdade.
abstract final class AppDatabase {
  static const _fileName = 'pace.db';
  static const _version = 4;

  static Future<Database> open({DatabaseFactory? factory, String? path}) async {
    final dbFactory = factory ?? databaseFactory;
    final dbPath = path ?? join(await dbFactory.getDatabasesPath(), _fileName);

    return dbFactory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: _version,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: _create,
        onUpgrade: _upgrade,
      ),
    );
  }

  static Future<void> _upgrade(Database db, int oldVersion, int _) async {
    if (oldVersion < 2) {
      await db.execute('DROP TABLE IF EXISTS ${ActivityPointEntity.table}');
      await db.execute('DROP TABLE IF EXISTS ${ActivityEntity.table}');
      // _create já monta o esquema atual inteiro.
      return _create(db, _version);
    }
    if (oldVersion < 3) {
      await db.execute(_createGoals);
    } else if (oldVersion < 4) {
      await db.execute(
        'ALTER TABLE ${GoalEntity.table} ADD COLUMN $_goalSyncStatus',
      );
    }
  }

  static final _goalSyncStatus =
      '${GoalEntity.colSyncStatus} TEXT NOT NULL '
      "DEFAULT '${SyncStatus.pending.name}'";

  static final _createGoals =
      '''
    CREATE TABLE ${GoalEntity.table} (
      ${GoalEntity.colUserId} TEXT NOT NULL,
      ${GoalEntity.colPeriod} TEXT NOT NULL,
      ${GoalEntity.colTargetKm} REAL NOT NULL,
      ${GoalEntity.colUpdatedAt} INTEGER NOT NULL,
      $_goalSyncStatus,
      PRIMARY KEY (${GoalEntity.colUserId}, ${GoalEntity.colPeriod})
    )
  ''';

  static Future<void> _create(Database db, int version) async {
    final batch = db.batch();
    batch.execute('''
      CREATE TABLE ${ActivityEntity.table} (
        ${ActivityEntity.colActivityId} TEXT PRIMARY KEY,
        ${ActivityEntity.colUserId} TEXT NOT NULL,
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
        ${ActivityEntity.colUpdatedAt} INTEGER NOT NULL,
        ${ActivityEntity.colSyncedAt} INTEGER,
        ${ActivityEntity.colSyncedSequence} INTEGER,
        ${ActivityEntity.colDeletedAt} INTEGER
      )
    ''');
    batch.execute('''
      CREATE INDEX idx_activities_user_sync_status
      ON ${ActivityEntity.table} (
        ${ActivityEntity.colUserId},
        ${ActivityEntity.colSyncStatus}
      )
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
    batch.execute('''
      CREATE TABLE ${SyncCursorEntity.table} (
        ${SyncCursorEntity.colUserId} TEXT PRIMARY KEY,
        ${SyncCursorEntity.colPulledUntil} INTEGER NOT NULL
      )
    ''');
    batch.execute(_createGoals);
    await batch.commit(noResult: true);
  }
}
