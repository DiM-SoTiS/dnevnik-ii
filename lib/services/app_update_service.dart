import 'package:dio/dio.dart';

const String kAppVersion = '1.1.0';
const String kGithubRepo = '88888x88888x88888-ops/dnevnik-ii';

class AppUpdateInfo {
  final bool hasUpdate;
  final String currentVersion;
  final String latestVersion;
  final String downloadUrl;
  final String releaseUrl;

  const AppUpdateInfo({
    required this.hasUpdate,
    required this.currentVersion,
    required this.latestVersion,
    required this.downloadUrl,
    required this.releaseUrl,
  });
}

class AppUpdateService {
  final Dio _dio;

  AppUpdateService({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 12),
                receiveTimeout: const Duration(seconds: 15),
                headers: const {
                  'Accept': 'application/vnd.github+json',
                  'User-Agent': 'dnevnik-ii-app/$kAppVersion',
                },
              ),
            );

  Future<AppUpdateInfo> checkForUpdate() async {
    final response = await _dio.get<Map<String, dynamic>>(
      'https://api.github.com/repos/$kGithubRepo/releases/latest',
    );
    final data = response.data ?? const <String, dynamic>{};
    final rawTag = (data['tag_name'] as String?)?.trim() ?? kAppVersion;
    final latest = rawTag.startsWith('v') || rawTag.startsWith('V')
        ? rawTag.substring(1)
        : rawTag;
    final htmlUrl = (data['html_url'] as String?) ??
        'https://github.com/$kGithubRepo/releases/latest';

    String downloadUrl = htmlUrl;
    final assets = data['assets'];
    if (assets is List) {
      for (final item in assets) {
        if (item is Map<String, dynamic>) {
          final name = (item['name'] as String?)?.toLowerCase() ?? '';
          final url = item['browser_download_url'] as String?;
          if (name.endsWith('.apk') && url != null && url.isNotEmpty) {
            downloadUrl = url;
            break;
          }
        }
      }
    }

    return AppUpdateInfo(
      hasUpdate: _isNewerVersion(latest, kAppVersion),
      currentVersion: kAppVersion,
      latestVersion: latest,
      downloadUrl: downloadUrl,
      releaseUrl: htmlUrl,
    );
  }

  static bool _isNewerVersion(String candidate, String current) {
    List<int> parse(String v) => v
        .split('+')
        .first
        .split('-')
        .first
        .split('.')
        .map((e) => int.tryParse(e) ?? 0)
        .toList();

    final a = parse(candidate);
    final b = parse(current);
    final len = a.length > b.length ? a.length : b.length;
    for (int i = 0; i < len; i++) {
      final av = i < a.length ? a[i] : 0;
      final bv = i < b.length ? b[i] : 0;
      if (av != bv) return av > bv;
    }
    return false;
  }
}
