import 'package:path/path.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../models/history_entry.dart';

class HistoryDb {
  HistoryDb._();
  static final HistoryDb instance = HistoryDb._();

  static const _dbName = 'calculator.db';
  static const _dbVersion = 1;

  static const table = 'history';

  Database? _db;

  Future<Database> get database async {
    final existing = _db;
    if (existing != null) return existing;

    final dbPath = await databaseFactory.getDatabasesPath();
    final path = join(dbPath, _dbName);

    final db = await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: _dbVersion,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE $table (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              line TEXT NOT NULL,
              created_at TEXT NOT NULL
            )
          ''');
        },
      ),
    );

    _db = db;
    return db;
  }

  Future<int> insert(HistoryEntry entry) async {
    final db = await database;
    return db.insert(table, entry.toMap());
  }

  Future<List<HistoryEntry>> getAll() async {
    final db = await database;
    final rows = await db.query(table, orderBy: 'id DESC');
    return rows.map((m) => HistoryEntry.fromMap(m)).toList();
  }

  Future<int> clear() async {
    final db = await database;
    return db.delete(table);
  }

  Future<int> deleteById(int id) async {
    final db = await database;
    return db.delete(table, where: 'id = ?', whereArgs: [id]);
  }
}
