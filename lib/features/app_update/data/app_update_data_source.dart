import 'dart:convert';
import 'dart:io';

import '../../../core/constants/about_info.dart';
import '../domain/app_update_info.dart';

/// Where releases are published. Put the app's GitHub repository name here;
/// the repository must be public.
class AppUpdateConfig {
  const AppUpdateConfig._();

  static const String owner = 'MohamedEmad223';
  static const String repo = 'U-Download';
}

/// Asks GitHub for the latest release. Returns null when there is nothing
/// newer or the check fails for any reason (offline, rate limit, no release).
class AppUpdateDataSource {
  Future<AppUpdateInfo?> latestIfNewer() async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 8);
    try {
      final uri = Uri.https(
        'api.github.com',
        '/repos/${AppUpdateConfig.owner}/${AppUpdateConfig.repo}/releases/latest',
      );
      final request = await client.getUrl(uri);
      request.headers.set('Accept', 'application/vnd.github+json');
      final response = await request.close().timeout(
        const Duration(seconds: 10),
      );
      if (response.statusCode != 200) return null;
      final body = await response.transform(utf8.decoder).join();
      final json = jsonDecode(body);
      if (json is! Map<String, dynamic>) return null;

      final tag = json['tag_name'] as String?;
      if (tag == null || !isNewerVersion(tag, AboutInfo.version)) return null;

      return AppUpdateInfo(
        version: tag.replaceFirst(RegExp(r'^[vV]'), ''),
        notes: (json['body'] as String? ?? '').trim(),
        url: _downloadUrl(json),
      );
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }

  String _downloadUrl(Map<String, dynamic> json) {
    final assets = json['assets'];
    if (assets is List) {
      for (final asset in assets) {
        if (asset is Map<String, dynamic>) {
          final url = asset['browser_download_url'] as String?;
          if (url != null && url.endsWith('.apk')) return url;
        }
      }
    }
    return json['html_url'] as String? ??
        'https://github.com/${AppUpdateConfig.owner}/${AppUpdateConfig.repo}'
            '/releases/latest';
  }
}
