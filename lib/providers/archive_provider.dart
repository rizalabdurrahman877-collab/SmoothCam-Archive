import 'package:flutter/foundation.dart';

import '../data/github_release_repository.dart';
import '../data/supabase_archive_repository.dart';
import '../models/version_entry.dart';
import '../models/announcement.dart';

class ArchiveProvider extends ChangeNotifier {
  final GitHubReleaseRepository _githubRepo = GitHubReleaseRepository();
  final SupabaseArchiveRepository _supabaseRepo = SupabaseArchiveRepository();

  List<VersionEntry> _versions = [];
  List<Announcement> _announcements = [];
  String _query = '';
  ReleaseStatus? _filterStatus;
  bool _loading = false;
  String? _error;

  List<VersionEntry> get versions => _versions;
  List<Announcement> get announcements => _announcements;
  String get query => _query;
  ReleaseStatus? get filterStatus => _filterStatus;
  bool get loading => _loading;
  String? get error => _error;

  VersionEntry? get latestStable {
    final list = _versions
        .where((v) => v.status != ReleaseStatus.upcoming)
        .toList()
      ..sort((a, b) => b.releaseDate.compareTo(a.releaseDate));
    return list.isEmpty ? null : list.first;
  }

  List<VersionEntry> get otherVersions {
    final latest = latestStable;
    return _versions
        .where((v) =>
            v.status != ReleaseStatus.upcoming && v.id != latest?.id)
        .toList()
      ..sort((a, b) => b.releaseDate.compareTo(a.releaseDate));
  }

  VersionEntry? get upcoming {
    final list = _versions
        .where((v) => v.status == ReleaseStatus.upcoming)
        .toList()
      ..sort((a, b) => a.releaseDate.compareTo(b.releaseDate));
    return list.isEmpty ? null : list.first;
  }

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      // Semua APK yang ditampilkan berasal dari GitHub Releases.
      final remoteVersions = await _githubRepo.getAll();
      _versions = remoteVersions.where((entry) {
        final q = _query.toLowerCase();
        final matchesQuery = q.isEmpty ||
            entry.version.toLowerCase().contains(q) ||
            entry.appName.toLowerCase().contains(q) ||
            entry.changelog.toLowerCase().contains(q);
        final matchesStatus =
            _filterStatus == null || entry.status == _filterStatus;
        return matchesQuery && matchesStatus;
      }).toList()
        ..sort((a, b) => b.releaseDate.compareTo(a.releaseDate));

      // Pengumuman dibaca langsung dari Supabase.
      _announcements = await _supabaseRepo.getAnnouncements()
        ..sort((a, b) => b.releaseDate.compareTo(a.releaseDate));
    } catch (e) {
      _error = e.toString();
      // Jangan tampilkan data contoh/lokal jika layanan gagal.
      _versions = [];
      _announcements = [];
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> setQuery(String q) async {
    _query = q;
    await load();
  }

  Future<void> setFilter(ReleaseStatus? status) async {
    _filterStatus = status;
    await load();
  }

  // Pengelolaan pengumuman dilakukan melalui Supabase Dashboard.
  Future<void> addAnnouncement(Announcement announcement) async {
    throw UnsupportedError(
      'Tambah pengumuman melalui tabel announcements di Supabase.',
    );
  }

  Future<void> removeAnnouncement(int id) async {
    throw UnsupportedError(
      'Hapus pengumuman melalui tabel announcements di Supabase.',
    );
  }
}
