import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/announcement.dart';

class SupabaseArchiveRepository {
  SupabaseClient get _client => Supabase.instance.client;

  Future<List<Announcement>> getAnnouncements() async {
    final rows = await _client
        .from('announcements')
        .select()
        .order('created_at', ascending: false);

    return rows.map<Announcement>((row) {
      final data = Map<String, dynamic>.from(row);
      final rawDate = data['release_date'] ??
          data['published_at'] ??
          data['created_at'];
      final date = rawDate is int
          ? DateTime.fromMillisecondsSinceEpoch(rawDate)
          : DateTime.tryParse(rawDate?.toString() ?? '') ?? DateTime.now();

      return Announcement(
        id: _asInt(data['id']),
        title: _firstText(data, ['title', 'judul', 'name'], 'Pengumuman'),
        description: _firstText(
          data,
          ['description', 'content', 'message', 'keterangan'],
          '',
        ),
        apkSizeMB: _asInt(
          data['apk_size_mb'] ?? data['size_mb'] ?? data['apk_size'],
        ),
        releaseDate: date,
        timeRelease: _firstText(
          data,
          ['time_release', 'release_time'],
          '',
        ),
      );
    }).toList();
  }

  static int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.round();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static String _firstText(
    Map<String, dynamic> data,
    List<String> keys,
    String fallback,
  ) {
    for (final key in keys) {
      final value = data[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString();
      }
    }
    return fallback;
  }
}
