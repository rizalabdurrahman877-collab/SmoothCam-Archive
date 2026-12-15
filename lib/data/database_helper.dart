import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static Database? _db;
  static const _dbName = 'smoothcam_archive.db';
  static const _dbVersion = 2;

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
        await _seed(db);
      },
      onUpgrade: (db, oldV, newV) async {
        if (oldV < 2) {
          await db.execute('DROP TABLE IF EXISTS versions');
          await db.execute('DROP TABLE IF EXISTS announcements');
          await _createAll(db);
          await _seed(db);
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

  static Future<void> _seed(Database db) async {
    final now = DateTime.now();
    final versions = [
      {
        'version': '6.0',
        'app_name': 'SmoothCam Archive',
        'release_date': DateTime(2025, 7, 25).millisecondsSinceEpoch,
        'status': 'stable',
        'changelog': 'Perbaikan bug dan peningkatan performa.',
        'apk_size_mb': 45,
        'download_url': 'https://smoothcam.example/v6.0.apk',
        'rating': 4.8,
        'time_release': '15:00 WIB',
        'features': 'Akses cepat|Update berkala|Ringan dan stabil',
      },
      {
        'version': '5.0',
        'app_name': 'SmoothCam Archive',
        'release_date': DateTime(2025, 4, 10).millisecondsSinceEpoch,
        'status': 'stable',
        'changelog': 'Penambahan fitur kamera AI dan desain baru.',
        'apk_size_mb': 42,
        'download_url': 'https://smoothcam.example/v5.0.apk',
        'rating': 4.7,
        'time_release': '14:00 WIB',
        'features': 'Fitur AI Camera|Desain lebih modern',
      },
      {
        'version': '4.0',
        'app_name': 'SmoothCam Archive',
        'release_date': DateTime(2024, 12, 20).millisecondsSinceEpoch,
        'status': 'stable',
        'changelog': 'Stabilisasi video dan perbaikan fokus.',
        'apk_size_mb': 40,
        'download_url': 'https://smoothcam.example/v4.0.apk',
        'rating': 4.6,
        'time_release': '13:00 WIB',
        'features': 'Stabilisasi video|Fokus lebih akurat',
      },
      {
        'version': '3.0',
        'app_name': 'SmoothCam Archive',
        'release_date': DateTime(2024, 6, 15).millisecondsSinceEpoch,
        'status': 'stable',
        'changelog': 'Rilis awal dengan fitur dasar kamera.',
        'apk_size_mb': 38,
        'download_url': 'https://smoothcam.example/v3.0.apk',
        'rating': 4.5,
        'time_release': '12:00 WIB',
        'features': 'Kamera dasar|Galeri internal',
      },
      {
        'version': '7.0',
        'app_name': 'SmoothCam Archive',
        'release_date': DateTime(2026, 1, 25).millisecondsSinceEpoch,
        'status': 'upcoming',
        'changelog':
            'Pembaruan besar dengan fitur lebih lengkap dan performa lebih stabil.',
        'apk_size_mb': 50,
        'download_url': null,
        'rating': 4.9,
        'time_release': '15:00 WIB',
        'features':
            'Peningkatan performa|Fitur AI Camera|Desain lebih modern',
      },
    ];
    for (final v in versions) {
      await db.insert('versions', v);
    }
    await db.insert('announcements', {
      'title': 'SmoothCam Archive v7.0 Segera Hadir!',
      'description':
          'Pembaruan besar dengan fitur AI Camera dan performa lebih stabil.',
      'apk_size_mb': 50,
      'release_date': DateTime(2025, 7, 25).millisecondsSinceEpoch,
      'time_release': '15:00',
    });
    // ignore: unused_local_variable
    final _ = now;
  }
}
