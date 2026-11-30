/// Parsed Sync Storage release tag: `vMAJOR.MINOR.PATCH` or `…-tms-CHANNEL`.
class SyncStorageVersionConstraint {
  final int major;
  final int minor;
  final int patch;

  /// Empty = numeric-only channel (excludes `-tms-*` tags).
  final String tmsChannel;
  final String raw;

  const SyncStorageVersionConstraint({
    required this.major,
    required this.minor,
    required this.patch,
    required this.tmsChannel,
    required this.raw,
  });
}

class SyncStorageVersion {
  // Numbered groups: keep older Dart SDKs happy.
  static final RegExp _tag = RegExp(r'^v?(\d+)\.(\d+)\.(\d+)(?:-tms-([\d.]+))?$');

  static SyncStorageVersionConstraint parse(String tag) {
    final trimmed = tag.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Sync Storage version is empty');
    }
    final match = _tag.firstMatch(trimmed);
    if (match == null) {
      throw ArgumentError('Unsupported Sync Storage version: $trimmed');
    }
    final raw = trimmed.startsWith('v') ? trimmed : 'v$trimmed';
    return SyncStorageVersionConstraint(
      major: int.parse(match.group(1)!),
      minor: int.parse(match.group(2)!),
      patch: int.parse(match.group(3)!),
      tmsChannel: match.group(4) ?? '',
      raw: raw,
    );
  }

  static String normalizedTag(SyncStorageVersionConstraint v) {
    final base = 'v${v.major}.${v.minor}.${v.patch}';
    return v.tmsChannel.isEmpty ? base : '$base-tms-${v.tmsChannel}';
  }

  static bool matchesChannel(
    SyncStorageVersionConstraint a,
    SyncStorageVersionConstraint b,
  ) =>
      a.tmsChannel == b.tmsChannel;

  static bool sameMinorLine(
    SyncStorageVersionConstraint a,
    SyncStorageVersionConstraint b,
  ) =>
      a.major == b.major && a.minor == b.minor;

  static int compareSemver(
    SyncStorageVersionConstraint a,
    SyncStorageVersionConstraint b,
  ) {
    if (a.major != b.major) return a.major - b.major;
    if (a.minor != b.minor) return a.minor - b.minor;
    return a.patch - b.patch;
  }
}
