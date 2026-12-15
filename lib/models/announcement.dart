class Announcement {
  final int? id;
  final String title;
  final String description;
  final int apkSizeMB;
  final DateTime releaseDate;
  final String timeRelease;

  const Announcement({
    this.id,
    required this.title,
    required this.description,
    required this.apkSizeMB,
    required this.releaseDate,
    required this.timeRelease,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'description': description,
        'apk_size_mb': apkSizeMB,
        'release_date': releaseDate.millisecondsSinceEpoch,
        'time_release': timeRelease,
      };

  factory Announcement.fromMap(Map<String, dynamic> m) => Announcement(
        id: m['id'] as int?,
        title: m['title'] as String,
        description: m['description'] as String,
        apkSizeMB: m['apk_size_mb'] as int,
        releaseDate:
            DateTime.fromMillisecondsSinceEpoch(m['release_date'] as int),
        timeRelease: m['time_release'] as String,
      );
}
