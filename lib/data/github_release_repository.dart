import 'dart:convert';
import 'dart:io';

import '../models/version_entry.dart';

class GitHubReleaseRepository {
  static const String _apiUrl =
      'https://api.github.com/repos/rizalabdurrahman877-collab/SmoothCam-Archive/releases?per_page=100';

  Future<List<VersionEntry>> getAll() async {
    final client = HttpClient();
    try {
      final request = await client.getUrl(Uri.parse(_apiUrl)).timeout(
            const Duration(seconds: 15),
          );
      request.headers
        ..set(HttpHeaders.userAgentHeader, 'SmoothCamArchive')
        ..set(HttpHeaders.acceptHeader, 'application/vnd.github+json');

      final response = await request.close().timeout(
            const Duration(seconds: 20),
          );
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException(
          'GitHub API mengembalikan status ${response.statusCode}',
        );
      }

      final body = await utf8.decoder.bind(response).join();
      final releases = jsonDecode(body) as List<dynamic>;
      final entries = <VersionEntry>[];

      for (final item in releases) {
        final release = item as Map<String, dynamic>;
        if (release['draft'] == true) continue;

        final tag = (release['tag_name'] as String? ?? 'unknown')
            .replaceFirst(RegExp(r'^v'), '');
        final date = DateTime.tryParse(
              release['published_at'] as String? ??
                  release['created_at'] as String? ??
                  '',
            ) ??
            DateTime.now();
        final changelog = (release['body'] as String?)?.trim();
        final assets = release['assets'] as List<dynamic>? ?? const [];

        for (final itemAsset in assets) {
          final asset = itemAsset as Map<String, dynamic>;
          final name = asset['name'] as String? ?? '';
          if (!name.toLowerCase().endsWith('.apk')) continue;

          final url = asset['browser_download_url'] as String?;
          if (url == null || url.isEmpty) continue;

          final bytes = (asset['size'] as num?)?.toInt() ?? 0;
          entries.add(
            VersionEntry(
              id: (asset['id'] as num?)?.toInt(),
              version: tag,
              appName: name,
              releaseDate: date,
              status: release['prerelease'] == true
                  ? ReleaseStatus.beta
                  : ReleaseStatus.stable,
              changelog: (changelog == null || changelog.isEmpty)
                  ? 'File APK dari GitHub Release.'
                  : changelog,
              apkSizeMB: (bytes / (1024 * 1024)).ceil(),
              downloadUrl: url,
              features: [
                'File resmi dari GitHub Release',
                'Nama file: $name',
                'Unduhan langsung melalui GitHub',
              ],
            ),
          );
        }
      }

      entries.sort((a, b) => b.releaseDate.compareTo(a.releaseDate));
      return entries;
    } finally {
      client.close(force: true);
    }
  }
}
