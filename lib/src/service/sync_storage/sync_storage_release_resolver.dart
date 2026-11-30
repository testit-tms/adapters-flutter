import 'dart:convert';
import 'dart:io';

import 'package:logger/logger.dart';
import 'package:testit_adapter_flutter/src/manager/log_manager.dart';
import 'package:testit_adapter_flutter/src/service/sync_storage/sync_storage_version.dart';

/// Resolves the newest Sync Storage patch on the floor's major.minor + channel.
class SyncStorageReleaseResolver {
  static const _releasesUrl =
      'https://api.github.com/repos/testit-tms/sync-storage-public/releases?per_page=100';
  static final Logger _logger = getLogger();

  /// Newest matching tag, or the normalized floor on API/list failure.
  static Future<String> resolveLatest(String floorConstraint) async {
    final floor = SyncStorageVersion.parse(floorConstraint);
    try {
      final tags = await _fetchReleaseTags();
      final selected = selectLatest(floor, tags);
      if (selected != null) {
        final channel =
            floor.tmsChannel.isEmpty ? 'numeric' : 'tms-${floor.tmsChannel}';
        _logger.i(
          'Sync Storage: resolved ${SyncStorageVersion.normalizedTag(floor)} → $selected (channel=$channel)',
        );
        return selected;
      }
      _logger.w(
        'Sync Storage: no matching release for ${SyncStorageVersion.normalizedTag(floor)}, using floor',
      );
    } catch (e) {
      _logger.w(
        'Sync Storage: failed to resolve latest for ${SyncStorageVersion.normalizedTag(floor)}, using floor: $e',
      );
    }
    return SyncStorageVersion.normalizedTag(floor);
  }

  /// Pure selection for unit tests.
  static String? selectLatest(
    SyncStorageVersionConstraint floor,
    List<String> tags,
  ) {
    SyncStorageVersionConstraint? best;
    for (final tag in tags) {
      late final SyncStorageVersionConstraint candidate;
      try {
        candidate = SyncStorageVersion.parse(tag);
      } catch (_) {
        continue;
      }
      if (!SyncStorageVersion.matchesChannel(floor, candidate) ||
          !SyncStorageVersion.sameMinorLine(floor, candidate)) {
        continue;
      }
      if (SyncStorageVersion.compareSemver(candidate, floor) < 0) {
        continue;
      }
      if (best == null ||
          SyncStorageVersion.compareSemver(candidate, best) > 0) {
        best = candidate;
      }
    }
    return best == null ? null : SyncStorageVersion.normalizedTag(best);
  }

  static Future<List<String>> _fetchReleaseTags() async {
    final client = HttpClient();
    try {
      final request = await client.getUrl(Uri.parse(_releasesUrl));
      request.headers.set(HttpHeaders.acceptHeader, 'application/vnd.github+json');
      request.headers.set(HttpHeaders.userAgentHeader, 'testit-adapter-flutter');
      final token = Platform.environment['GITHUB_TOKEN'] ??
          Platform.environment['GH_TOKEN'];
      if (token != null && token.isNotEmpty) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      }
      final response = await request.close().timeout(const Duration(seconds: 30));
      final body = await response.transform(utf8.decoder).join();
      if (response.statusCode >= 400) {
        throw HttpException(
          'GitHub releases API HTTP ${response.statusCode}',
          uri: Uri.parse(_releasesUrl),
        );
      }
      final decoded = jsonDecode(body);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .where((item) => item['draft'] != true && item['prerelease'] != true)
          .map((item) => item['tag_name'])
          .whereType<String>()
          .toList();
    } finally {
      client.close();
    }
  }
}
