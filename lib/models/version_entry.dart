enum ReleaseStatus { stable, beta, upcoming }

class VersionEntry {
  final int? id;
  final String version;
  final String appName;
  final DateTime releaseDate;
  final ReleaseStatus status;
  final String changelog;
  final int apkSizeMB;
  final String? downloadUrl;
  final double rating;
  final bool isFavorite;
  final String? timeRelease;
  final List<String> features;

  const VersionEntry({
    this.id,
    required this.version,
    this.appName = 'SmoothCam Archive',
    required this.releaseDate,
    required this.status,
    required this.changelog,
    required this.apkSizeMB,
    this.downloadUrl,
    this.rating = 4.8,
    this.isFavorite = false,
    this.timeRelease,
    this.features = const [],
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'version': version,
        'app_name': appName,
        'release_date': releaseDate.millisecondsSinceEpoch,
        'status': status.name,
        'changelog': changelog,
        'apk_size_mb': apkSizeMB,
        'download_url': downloadUrl,
        'rating': rating,
        'is_favorite': isFavorite ? 1 : 0,
        'time_release': timeRelease,
        'features': features.join('|'),
      };

  factory VersionEntry.fromMap(Map<String, dynamic> m) => VersionEntry(
        id: m['id'] as int?,
        version: m['version'] as String,
        appName: (m['app_name'] as String?) ?? 'SmoothCam Archive',
        releaseDate:
            DateTime.fromMillisecondsSinceEpoch(m['release_date'] as int),
        status: ReleaseStatus.values.firstWhere(
          (e) => e.name == m['status'],
          orElse: () => ReleaseStatus.stable,
        ),
        changelog: m['changelog'] as String,
        apkSizeMB: (m['apk_size_mb'] as int?) ?? 0,
        downloadUrl: m['download_url'] as String?,
        rating: ((m['rating'] as num?) ?? 4.8).toDouble(),
        isFavorite: ((m['is_favorite'] as int?) ?? 0) == 1,
        timeRelease: m['time_release'] as String?,
        features: (m['features'] as String? ?? '').isEmpty
            ? []
            : (m['features'] as String).split('|'),
      );
}
