import 'package:flutter/foundation.dart';
import '../data/version_repository.dart';
import '../data/github_release_repository.dart';
import '../models/version_entry.dart';
import '../models/announcement.dart';

class ArchiveProvider extends ChangeNotifier {
  final VersionRepository _repo = VersionRepository();
  final GitHubReleaseRepository _githubRepo = GitHubReleaseRepository();
  List<VersionEntry> _versions = [];
  List<Announcement> _announcements = [];
  String _query = '';
  ReleaseStatus? _filterStatus;
  bool _loading = false;

  List<VersionEntry> get versions => _versions;
  List<Announcement> get announcements => _announcements;
  String get query => _query;
  ReleaseStatus? get filterStatus => _filterStatus;
  bool get loading => _loading;

  VersionEntry? get latestStable {
    final list = _versions.where((v) => v.status != ReleaseStatus.upcoming).toList();
    if (list.isEmpty) return null;
    list.sort((a, b) => b.releaseDate.compareTo(a.releaseDate));
    return list.first;
  }

  List<VersionEntry> get otherVersions {
    final latest = latestStable;
    final list = _versions
        .where((v) => v.status != ReleaseStatus.upcoming && v.id != latest?.id)
        .toList();
    list.sort((a, b) => b.releaseDate.compareTo(a.releaseDate));
    return list;
  }

  VersionEntry? get upcoming {
    final list = _versions.where((v) => v.status == ReleaseStatus.upcoming).toList();
    if (list.isEmpty) return null;
    list.sort((a, b) => a.releaseDate.compareTo(b.releaseDate));
    return list.first;
  }

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    try {
      // GitHub Releases menjadi sumber utama seluruh APK yang bisa diunduh.
      // Data lokal tetap digabung agar entri admin yang sudah ada tidak hilang.
      List<VersionEntry> remoteVersions = [];
      try {
        remoteVersions = await _githubRepo.getAll();
      } catch (_) {
        // Arsip lokal tetap bisa dibuka saat GitHub sedang tidak tersedia.
      }

      final localVersions = await _repo.getAll();
      final merged = <VersionEntry>[
        ...remoteVersions,
        ...localVersions.where(
          (local) => !remoteVersions.any(
            (remote) =>
                local.downloadUrl != null &&
                local.downloadUrl == remote.downloadUrl,
          ),
        ),
      ];

      _versions = merged.where((entry) {
        final matchesQuery = _query.isEmpty ||
            entry.version.toLowerCase().contains(_query.toLowerCase()) ||
            entry.appName.toLowerCase().contains(_query.toLowerCase()) ||
            entry.changelog.toLowerCase().contains(_query.toLowerCase());
        final matchesStatus =
            _filterStatus == null || entry.status == _filterStatus;
        return matchesQuery && matchesStatus;
      }).toList()
        ..sort((a, b) => b.releaseDate.compareTo(a.releaseDate));

      _announcements = await _repo.getAnnouncements();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> setQuery(String q) async { _query = q; await load(); }
  Future<void> setFilter(ReleaseStatus? s) async { _filterStatus = s; await load(); }
  Future<void> add(VersionEntry e) async { await _repo.insert(e); await load(); }
  Future<void> update(VersionEntry e) async { await _repo.update(e); await load(); }
  Future<void> remove(int id) async { await _repo.delete(id); await load(); }
  Future<void> toggleFavorite(VersionEntry e) async { await _repo.toggleFavorite(e); await load(); }
  Future<void> addAnnouncement(Announcement a) async { await _repo.insertAnnouncement(a); await load(); }
  Future<void> removeAnnouncement(int id) async { await _repo.deleteAnnouncement(id); await load(); }
}
