import '../models/version_entry.dart';
import '../models/announcement.dart';
import 'package:sqflite/sqflite.dart' show ConflictAlgorithm;
import 'database_helper.dart';

class VersionRepository {
  Future<List<VersionEntry>> getAll({
    String? query,
    ReleaseStatus? status,
  }) async {
    final db = await DatabaseHelper.database;
    final where = <String>[];
    final args = <dynamic>[];
    if (query != null && query.isNotEmpty) {
      where.add('(version LIKE ? OR app_name LIKE ? OR changelog LIKE ?)');
      final q = '%$query%';
      args.addAll([q, q, q]);
    }
    if (status != null) {
      where.add('status = ?');
      args.add(status.name);
    }
    final maps = await db.query(
      'versions',
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'release_date DESC',
    );
    return maps.map(VersionEntry.fromMap).toList();
  }

  Future<int> insert(VersionEntry e) async {
    final db = await DatabaseHelper.database;
    return db.insert('versions', e.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> update(VersionEntry e) async {
    final db = await DatabaseHelper.database;
    return db.update('versions', e.toMap(),
        where: 'id = ?', whereArgs: [e.id]);
  }

  Future<int> delete(int id) async {
    final db = await DatabaseHelper.database;
    return db.delete('versions', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> toggleFavorite(VersionEntry e) async {
    final db = await DatabaseHelper.database;
    return db.update('versions', {'is_favorite': e.isFavorite ? 0 : 1},
        where: 'id = ?', whereArgs: [e.id]);
  }

  Future<List<Announcement>> getAnnouncements() async {
    final db = await DatabaseHelper.database;
    final maps = await db.query('announcements', orderBy: 'release_date DESC');
    return maps.map(Announcement.fromMap).toList();
  }

  Future<int> insertAnnouncement(Announcement a) async {
    final db = await DatabaseHelper.database;
    return db.insert('announcements', a.toMap());
  }

  Future<int> deleteAnnouncement(int id) async {
    final db = await DatabaseHelper.database;
    return db.delete('announcements', where: 'id = ?', whereArgs: [id]);
  }
}

