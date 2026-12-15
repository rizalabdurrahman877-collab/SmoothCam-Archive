import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static Database? _db;
  static const _dbName = 'smoothcam_archive.db';
  static const _dbVersion = 3;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _init();
    return _db!;
  }

  static Future<Database> _init() async {
    final dbPath = await getDatabasesPath();
    return openDatabase(
      join(dbPath, _dbName),
      version: _dbVersion,
      onCreate: (db, v) async {
        await _createAll(db);
      },
      onUpgrade: (db, oldV, newV) async {
        if (oldV < 2) {
          await db.execute('DROP TABLE IF EXISTS versions');
          await db.execute('DROP TABLE IF EXISTS announcements');
          await _createAll(db);
        }
        if (oldV < 3) {
          // Hapus seluruh data contoh lama; daftar APK kini bersumber dari GitHub Releases.
          await db.delete('versions');
          await db.delete('announcements');
        }
      },
    );
  }

  static Future<void> _createAll(Database db) async {
    await db.execute('''
      CREATE TABLE versions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        version TEXT NOT NULL UNIQUE,
        app_name TEXT NOT NULL,
        release_date INTEGER NOT NULL,
        status TEXT NOT NULL,
        changelog TEXT NOT NULL,
        apk_size_mb INTEGER NOT NULL,
        download_url TEXT,
        rating REAL DEFAULT 4.8,
        is_favorite INTEGER DEFAULT 0,
        time_release TEXT,
        features TEXT DEFAULT ''
      )
    ''');
    await db.execute('''
      CREATE TABLE announcements (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        apk_size_mb INTEGER NOT NULL,
        release_date INTEGER NOT NULL,
        time_release TEXT NOT NULL
      )
    ''');
  }

}
