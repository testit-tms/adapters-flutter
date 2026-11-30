import 'dart:async';
import 'dart:io';

import 'package:logger/logger.dart';
import 'package:testit_adapter_flutter/src/manager/log_manager.dart';
import 'package:testit_adapter_flutter/src/service/sync_storage/sync_storage_client.dart';
import 'package:testit_adapter_flutter/src/service/sync_storage/sync_storage_port_policy.dart';
import 'package:testit_adapter_flutter/src/service/sync_storage/sync_storage_release_resolver.dart';

/// Sync Storage lifecycle: port bump, keep-alive, wait-completion, resolve-latest.
///
/// Final status is Work X / send-test-result — never `PUT /testResults/{id}`.
class SyncStorageRunner {
  /// Floor pin; resolve-latest raises patch on the same major.minor + channel.
  static const versionFloor = 'v0.4.3-tms-6.0';
  static const _repoUrl =
      'https://github.com/testit-tms/sync-storage-public/releases/download/';
  static const _startupTimeoutSeconds = 30;
  static const _cacheDir = 'build/.caches';
  static const _keepAliveInterval = Duration(seconds: 25);

  final String testRunId;
  final String preferredPort;
  final String baseUrl;
  final String projectId;
  final String privateToken;

  /// When true (adapterMode=2), attach to a healthy SS even if `/health.testRunId`
  /// differs — Mode 2 creates a fresh testRunId per isolate/file.
  final bool allowForeignAttach;

  final Logger _logger = getLogger();
  late SyncStorageClient _client;

  String port;
  String? _resolvedVersion;

  final String _workerPid;

  bool _isMaster = false;
  bool isAlreadyInProgress = false;
  bool _isRunning = false;
  bool _isExternal = false;

  Process? _process;
  Timer? _keepAliveTimer;

  bool get isMaster => _isMaster;
  bool get isRunning => _isRunning;

  SyncStorageRunner({
    required this.testRunId,
    String? port,
    required this.baseUrl,
    required this.projectId,
    required this.privateToken,
    this.allowForeignAttach = false,
  })  : preferredPort =
            '${SyncStoragePortPolicy.parsePreferredPort(port)}',
        port = '${SyncStoragePortPolicy.parsePreferredPort(port)}',
        _workerPid =
            'worker-$pid-${DateTime.now().millisecondsSinceEpoch}' {
    _client = SyncStorageClient('http://localhost:${this.port}');
  }

  /// Start or attach. Foreign testRunId / bind-register race → port+1 .. +maxBump.
  Future<bool> start() async {
    try {
      if (_isRunning) return true;

      final preferred = int.parse(preferredPort);
      final maxBump = SyncStoragePortPolicy.resolvePortMaxBump();

      for (var offset = 0; offset <= maxBump; offset++) {
        final candidate = preferred + offset;
        port = '$candidate';
        _client.rebind('http://localhost:$port');

        final healthOk = await _client.isHealthyAsync();
        final runningId =
            healthOk ? await _client.fetchHealthTestRunIdAsync() : null;
        final action = SyncStoragePortPolicy.resolvePortAction(
          healthOk: healthOk,
          runningTestRunId: runningId,
          myTestRunId: testRunId,
          allowForeignAttach: allowForeignAttach,
        );

        if (action == SyncStoragePortAction.tryNext) {
          _logger.i(
            'Port $candidate busy with testRunId=${runningId ?? '?'}; trying ${candidate + 1}',
          );
          continue;
        }

        if (candidate != preferred) {
          _logger.i(
            'syncStoragePort effective=$port (preferred=$preferredPort)',
          );
        }

        if (action == SyncStoragePortAction.attach) {
          if (runningId != null &&
              runningId.isNotEmpty &&
              runningId != testRunId) {
            _logger.w(
              'Attaching to sync-storage on port $port with foreign '
              'testRunId=$runningId (mine=$testRunId)',
            );
          } else if (runningId == null) {
            _logger.w(
              'Existing sync-storage on port $port does not report testRunId in /health; '
              'compatibility cannot be verified. Current testRunId: $testRunId',
            );
          }
          _isExternal = true;
          if (await _tryRegister()) {
            _isRunning = true;
            return true;
          }
          _isExternal = false;
          _logger.i(
            'Attach/register failed on port $candidate (race or incompatible); trying next',
          );
          continue;
        }

        if (await _tryStartOwnedProcess()) {
          _isExternal = false;
          if (await _tryRegister()) {
            _isRunning = true;
            return true;
          }
          await _cleanupFailedSpawn();
          _logger.i(
            'Could not claim port $candidate for testRunId=$testRunId; trying next',
          );
          continue;
        }

        await _cleanupFailedSpawn();

        // Health flake / bind race: port already has foreign SS — Mode 2 attaches.
        if (allowForeignAttach && await _client.isHealthyAsync()) {
          final foreignId = await _client.fetchHealthTestRunIdAsync();
          _logger.w(
            'Start race on port $candidate (health.testRunId=${foreignId ?? '?'}); '
            'attaching (allowForeignAttach)',
          );
          _isExternal = true;
          if (await _tryRegister()) {
            _isRunning = true;
            return true;
          }
          _isExternal = false;
        }

        _logger.i('Could not start sync-storage on port $candidate; trying next');
      }

      _logger.w(
        'No free sync-storage port in $preferredPort..${preferred + maxBump} for testRunId $testRunId',
      );
      return false;
    } catch (e, st) {
      _logger.e('Failed to start SyncStorage', error: e, stackTrace: st);
      await _cleanupFailedSpawn();
      return false;
    }
  }

  Future<bool> sendInProgressTestResultAsync({
    required String autoTestExternalId,
    required String statusCode,
    DateTime? startedOn,
  }) async {
    if (!_isMaster) {
      _logger.d('Not master — skipping sendInProgressTestResult');
      return false;
    }
    if (isAlreadyInProgress) {
      _logger.d('Test already in-progress — skipping duplicate send');
      return false;
    }

    final ok = await _client.sendInProgressTestResultAsync(
      testRunId: testRunId,
      projectId: projectId,
      autoTestExternalId: autoTestExternalId,
      statusCode: statusCode,
      startedOn: startedOn,
    );

    if (ok) {
      isAlreadyInProgress = true;
      _logger.d('Sent in-progress result for $autoTestExternalId');
    }
    return ok;
  }

  /// Updates worker status. `completed` stops keep-alive only (no wait mid-run).
  Future<void> setWorkerStatusAsync(String status) async {
    if (!_isRunning) return;
    await _client.setWorkerStatusAsync(
      pid: _workerPid,
      testRunId: testRunId,
      status: status,
    );
    if (status == 'completed') {
      _stopKeepAlive();
    } else if (status == 'in_progress') {
      _startKeepAlive();
    }
  }

  /// Master waits for Work X; then destroys owned child. Call once from suite teardown.
  /// External/CI SS and Mode 2 (`allowForeignAttach`): no wait — CI curl owns it;
  /// Mode 2 must not complete a per-isolate partial test run via wait-completion.
  Future<void> completeProcessingAsync() async {
    _stopKeepAlive();
    if (!_isRunning) return;
    if (_isExternal || allowForeignAttach || !_isMaster) {
      _isRunning = false;
      if (!_isExternal && allowForeignAttach) {
        await _destroyOwnedProcess();
      }
      return;
    }
    await _client.waitCompletionAsync(testRunId);
    _isRunning = false;
    isAlreadyInProgress = false;
    await _destroyOwnedProcess();
  }

  Future<void> stopAsync() async {
    _stopKeepAlive();
    _isRunning = false;
    isAlreadyInProgress = false;
    _isMaster = false;
    await _destroyOwnedProcess();
    _client.close();
  }

  Future<bool> _tryRegister() async {
    final response = await _client.registerAsync(
      pid: _workerPid,
      testRunId: testRunId,
      baseUrl: baseUrl,
      privateToken: privateToken,
    );
    if (response == null) return false;
    _isMaster = response.isMaster;
    _logger.i('Worker registered (pid=$_workerPid, master=$_isMaster)');
    _startKeepAlive();
    return true;
  }

  Future<bool> _tryStartOwnedProcess() async {
    try {
      final executablePath = await _prepareExecutable();
      final args = [
        '--testRunId',
        testRunId,
        '--port',
        port,
        '--baseURL',
        baseUrl,
        '--privateToken',
        privateToken,
      ];

      _logger.i('Starting SyncStorage: $executablePath ${args.join(' ')}');

      _process = await Process.start(
        executablePath,
        args,
        workingDirectory: Directory(_cacheDir).absolute.path,
      );
      // Discard pipes so the isolate is not blocked on unread SS logs.
      unawaited(_process!.stdout.drain());
      unawaited(_process!.stderr.drain());

      if (!await _waitForStartup(_startupTimeoutSeconds)) {
        _logger.e('SyncStorage did not start within ${_startupTimeoutSeconds}s');
        return false;
      }

      final runningId = await _client.fetchHealthTestRunIdAsync();
      if (runningId != null && runningId != testRunId) {
        _logger.i(
          'Port $port became sync-storage for other testRunId=$runningId after start race',
        );
        return false;
      }

      await Future.delayed(const Duration(seconds: 2));
      return true;
    } catch (e) {
      _logger.w('Sync storage local process start failed: $e');
      return false;
    }
  }

  Future<void> _cleanupFailedSpawn() async {
    _stopKeepAlive();
    await _destroyOwnedProcess();
    _isRunning = false;
    _isMaster = false;
    _isExternal = false;
  }

  Future<void> _destroyOwnedProcess() async {
    if (_isExternal) return;
    final process = _process;
    _process = null;
    if (process == null) return;
    try {
      process.kill();
    } catch (_) {}
  }

  Future<bool> _waitForStartup(int timeoutSeconds) async {
    final deadline = DateTime.now().add(Duration(seconds: timeoutSeconds));
    while (DateTime.now().isBefore(deadline)) {
      if (await _client.isHealthyAsync()) return true;
      await Future.delayed(const Duration(seconds: 1));
    }
    return false;
  }

  void _startKeepAlive() {
    _stopKeepAlive();
    _keepAliveTimer = Timer.periodic(_keepAliveInterval, (_) {
      unawaited(
        _client.sendKeepAliveAsync(pid: _workerPid, testRunId: testRunId),
      );
    });
  }

  void _stopKeepAlive() {
    _keepAliveTimer?.cancel();
    _keepAliveTimer = null;
  }

  Future<String> _prepareExecutable() async {
    final version = _resolvedVersion ??
        await SyncStorageReleaseResolver.resolveLatest(versionFloor);
    _resolvedVersion = version;

    final fileName = await _getFileName(version);
    final cacheDirectory = Directory(_cacheDir);
    await cacheDirectory.create(recursive: true);

    final targetPath = '${cacheDirectory.absolute.path}/$fileName';
    final targetFile = File(targetPath);

    if (await targetFile.exists()) {
      _logger.i('Using cached SyncStorage binary: $targetPath');
      await _makeExecutable(targetPath);
      return targetPath;
    }

    _logger.i('Downloading SyncStorage binary…');
    await _downloadBinary(targetPath, fileName, version);
    return targetPath;
  }

  Future<void> _downloadBinary(
    String targetPath,
    String fileName,
    String version,
  ) async {
    final downloadUrl = '$_repoUrl$version/$fileName';
    _logger.i('Download URL: $downloadUrl');

    final client = HttpClient();
    try {
      final request = await client.getUrl(Uri.parse(downloadUrl));
      request.headers.set(HttpHeaders.userAgentHeader, 'TestIT Flutter Adapter');
      final response = await request.close();

      if (response.statusCode != 200) {
        throw Exception(
          'Download failed with HTTP ${response.statusCode}: $downloadUrl',
        );
      }

      final file = File(targetPath);
      final sink = file.openWrite();
      await response.pipe(sink);
      await sink.flush();
      await sink.close();
    } finally {
      client.close();
    }

    _logger.i('Binary downloaded to $targetPath');
    await _makeExecutable(targetPath);
  }

  Future<void> _makeExecutable(String path) async {
    if (!Platform.isWindows) {
      await Process.run('chmod', ['+x', path]);
    }
  }

  Future<String> _getFileName(String version) async {
    final os = _getOsPart();
    final arch = await _getArchPart();
    var name = 'syncstorage-$version-${os}_$arch';
    if (Platform.isWindows) name += '.exe';
    return name;
  }

  String _getOsPart() {
    if (Platform.isLinux) return 'linux';
    if (Platform.isMacOS) return 'darwin';
    if (Platform.isWindows) return 'windows';
    throw UnsupportedError(
      'Unsupported OS: ${Platform.operatingSystem}. Please contact the dev team.',
    );
  }

  Future<String> _getArchPart() async {
    if (Platform.isWindows) {
      final env = Platform.environment['PROCESSOR_ARCHITECTURE'] ?? 'AMD64';
      return env.toLowerCase().contains('arm') ? 'arm64' : 'amd64';
    }

    final result = await Process.run('uname', ['-m']);
    final arch = result.stdout.toString().trim().toLowerCase();

    if (arch.contains('x86_64') || arch.contains('amd64')) return 'amd64';
    if (arch.contains('aarch64') || arch.contains('arm64')) return 'arm64';

    throw UnsupportedError(
      'Unsupported architecture: $arch. Please contact the dev team.',
    );
  }
}
