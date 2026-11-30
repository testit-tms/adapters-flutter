import 'dart:io';

enum SyncStoragePortAction { startNew, attach, tryNext }

class SyncStoragePortPolicy {
  static const defaultPort = 49152;
  static const defaultPortMaxBump = 10;

  static SyncStoragePortAction resolvePortAction({
    required bool healthOk,
    String? runningTestRunId,
    required String myTestRunId,
    bool allowForeignAttach = false,
  }) {
    if (!healthOk) return SyncStoragePortAction.startNew;
    if (runningTestRunId == null || runningTestRunId.isEmpty) {
      return SyncStoragePortAction.attach;
    }
    if (runningTestRunId == myTestRunId) return SyncStoragePortAction.attach;
    // Mode 2: each isolate creates its own testRunId; CI reuses one SS process.
    if (allowForeignAttach) return SyncStoragePortAction.attach;
    return SyncStoragePortAction.tryNext;
  }

  static int resolvePortMaxBump([Map<String, String>? environment]) {
    final env = environment ?? Platform.environment;
    final raw =
        env['SYNC_STORAGE_PORT_MAX_BUMP'] ?? env['TMS_SYNC_STORAGE_PORT_MAX_BUMP'];
    if (raw == null) return defaultPortMaxBump;
    final value = int.tryParse(raw);
    if (value == null || value < 0) return defaultPortMaxBump;
    return value;
  }

  static int parsePreferredPort(String? raw) {
    if (raw == null || raw.isEmpty || raw.toLowerCase() == 'null') {
      return defaultPort;
    }
    final value = int.tryParse(raw);
    if (value == null || value <= 0 || value > 65535) {
      return defaultPort;
    }
    return value;
  }
}
