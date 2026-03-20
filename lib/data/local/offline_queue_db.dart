import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class OfflineQueueDB {
  static const String tableName = 'tap_events';
  
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  static Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'offline_sync.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $tableName (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            symbol_id TEXT NOT NULL,
            room TEXT NOT NULL,
            hour_of_day INTEGER NOT NULL,
            day_of_week INTEGER NOT NULL
          )
        ''');
      },
    );
  }

  static Future<void> insertTapEvent({
    required String symbolId,
    required String room,
    required DateTime timestamp,
  }) async {
    final db = await database;
    await db.insert(
      tableName,
      {
        'symbol_id': symbolId,
        'room': room,
        'hour_of_day': timestamp.hour,
        'day_of_week': timestamp.weekday,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<List<Map<String, dynamic>>> getPendingEvents() async {
    final db = await database;
    return await db.query(tableName);
  }

  static Future<void> clearEvents(List<int> ids) async {
    if (ids.isEmpty) return;
    final db = await database;
    await db.delete(
      tableName,
      where: 'id IN (${List.filled(ids.length, '?').join(',')})',
      whereArgs: ids,
    );
  }
}
