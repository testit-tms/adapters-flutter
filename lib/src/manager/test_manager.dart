#!/usr/bin/env dart

import 'package:meta/meta.dart';
import 'package:testit_adapter_flutter/src/manager/api_manager_.dart';
import 'package:testit_adapter_flutter/src/manager/config_manager.dart';
import 'package:testit_adapter_flutter/src/manager/log_manager.dart';
import 'package:testit_adapter_flutter/src/model/api/link_api_model.dart';
import 'package:testit_adapter_flutter/src/model/test_result_model.dart';
import 'package:testit_adapter_flutter/src/service/config/file_config_service.dart';
import 'package:testit_adapter_flutter/src/service/validation_service.dart';
import 'package:testit_adapter_flutter/src/storage/test_result_storage.dart';
import 'package:testit_adapter_flutter/src/util/platform_util.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logger/logger.dart';
import 'package:path/path.dart';
import 'package:synchronized/synchronized.dart';
import 'package:test_api/src/backend/invoker.dart'; // ignore: depend_on_referenced_packages, implementation_imports
import 'package:testit_adapter_flutter/src/adaptersapi/api.dart' as api;
import 'package:universal_io/io.dart';

final Lock _lock = Lock();
final Logger _logger = getLogger();
final ApiManager _apiManager = ApiManager();

bool _isWarningsLogged = false;
bool _batchImportConfigured = false;
bool _syncStorageTeardownConfigured = false;

/// Call at the start of [main] when using importRealtime=false.
/// Registers a root tearDownAll that flushes remaining results and notifies Sync Storage.
void tmsConfigureBatchImport() {
  if (_batchImportConfigured) return;
  _batchImportConfigured = true;
  _registerSyncStorageTeardownAtDeclaration();

  tearDownAll(() async {
    final config = await createConfigOnceAsync();
    if ((config.testIt ?? true) && !(config.importRealtime ?? true)) {
      await _apiManager.flushPendingResultsAsync(config);
    }
  });
}

/// Registers suite-end wait-completion for Sync Storage (owned child).
void _registerSyncStorageTeardownAtDeclaration() {
  if (_syncStorageTeardownConfigured) return;
  _syncStorageTeardownConfigured = true;
  tearDownAll(() async {
    await _apiManager.completeSyncStorageAsync();
  });
}

/// Flushes buffered test results when [importRealtime] is false.
/// May be invoked explicitly in CI after all test files complete.
Future<void> tmsFlushPendingResultsAsync() async {
  final config = await createConfigOnceAsync();
  if (config.testIt ?? true) {
    await _apiManager.flushPendingResultsAsync(config);
  }
}

/// Registers a group-level flush hook at test declaration time (not during test run).
void _registerBatchFlushHookAtDeclaration() {
  if (!_batchImportConfigured) return;

  tearDownAll(() async {
    final config = await createConfigOnceAsync();
    if ((config.testIt ?? true) && !(config.importRealtime ?? true)) {
      await _apiManager.flushPendingResultsAsync(config,
          notifySyncStorage: false);
    }
  });
}

/// Run flutter test [body] with [description] and, optional, [externalId], [links], [onPlatform], [retry], [skip], [tags], [testOn], [timeout], [title], [workItemId] or [workItemsIds], then upload result to Test IT.
void tmsTest(final String description, final dynamic Function() body,
        {final String? externalId,
        final Set<Link>? links,
        final String? layer,
        final Map<String, dynamic>? onPlatform,
        final int? retry,
        final String? skip,
        final Set<String>? labels,
        final Set<String>? tags,
        final String? testOn,
        final Timeout? timeout,
        final String? title,
        final String? workItemId,
        final Set<String>? workItemsIds}) {
  _registerBatchFlushHookAtDeclaration();
  _registerSyncStorageTeardownAtDeclaration();
  test(
        description,
        onPlatform: onPlatform,
        retry: retry,
        tags: tags,
        testOn: testOn,
        timeout: timeout,
        () async => await testAsync(description, () async => await body.call(),
            externalId: externalId,
            links: links,
            layer: layer,
            skip: skip,
            labels: labels,
            tags: tags,
            title: title,
            workItemId: workItemId,
            workItemsIds: workItemsIds));
}

/// Run flutter testWidgets [callback] with [description] and, optional, [externalId], [links], [semanticsEnabled], [skip], [tags], [timeout], [title], [variant], [workItemId] or [workItemsIds], then upload result to Test IT.
void tmsTestWidgets(
        final String description, final WidgetTesterCallback callback,
        {final String? externalId,
        final Set<Link>? links,
        final String? layer,
        final bool semanticsEnabled = true,
        final String? skip,
        final Set<String>? labels,
        final Set<String>? tags,
        final Timeout? timeout,
        final String? title,
        final TestVariant<Object?> variant = const DefaultTestVariant(),
        final String? workItemId,
        final Set<String>? workItemsIds}) {
  _registerBatchFlushHookAtDeclaration();
  _registerSyncStorageTeardownAtDeclaration();
  testWidgets(
        description,
        semanticsEnabled: semanticsEnabled,
        skip: skip?.isNotEmpty,
        tags: tags,
        timeout: timeout,
        variant: variant,
        (tester) async => await tester.runAsync(() async => await testAsync(
            description, () async => await callback(tester),
            externalId: externalId,
            links: links,
            layer: layer,
            skip: skip,
            labels: labels,
            tags: tags,
            title: title,
            workItemId: workItemId,
            workItemsIds: workItemsIds)));
}

@internal
String? getSafeExternalId(final String? externalId, final String? testName) {
  var output =
      (externalId == null || externalId.isEmpty) ? testName : externalId;

  if (output == null || output.isEmpty) {
    return output;
  }

  final buffer = StringBuffer();
  final expression = RegExp(r'^[a-zA-Z0-9]+$');

  for (final rune in output.runes) {
    final char = String.fromCharCode(rune);

    if (char == '<' || char == '>') {
      buffer.write(char);
      continue;
    }

    if (expression.hasMatch(char)) {
      buffer.write(char);
    }
  }

  output = buffer.toString().toLowerCase();

  return output;
}

@internal
String? getGroupName() {
  final liveTest = Invoker.current?.liveTest;

  var className = liveTest?.groups
          .where((final group) => group.name.isNotEmpty)
          .lastOrNull
          ?.name ??
      liveTest?.suite.group.name;

  if (className?.isEmpty ?? false) {
    className = null;
  }

  return className;
}

@internal
Future<void> testAsync(
    final String description, final Future<void> Function() body,
    {final String? externalId,
    final Set<Link>? links,
    final String? layer,
    final String? skip,
    final Set<String>? labels,
    final Set<String>? tags,
    final String? title,
    final String? workItemId,
    final Set<String>? workItemsIds}) async {
  HttpOverrides.global = null;
  final config = await createConfigOnceAsync();
  await tryLogWarningsOnceAsync();

  if (config.testIt ?? true) {
    final liveTest = Invoker.current?.liveTest;
    final safeExternalId = getSafeExternalId(externalId, liveTest?.test.name);

    if (!await _apiManager.isTestNeedsToBeRunAsync(config, safeExternalId)) {
      await _apiManager.tryCompleteTestRunAsync(config);
      await excludeTestIdFromProcessingAsync();

      return;
    }

    validateStringArgument('Description', description);
    links?.forEach((final link) => validateUriArgument('Link url', link.url));
    labels?.forEach((final label) => validateStringArgument('Label', label));
    if (layer != null && layer.isNotEmpty) {
      validateStringArgument('Layer', layer);
    }
    tags?.forEach((final tag) => validateStringArgument('Tag', tag));
    final resolvedWorkItemIds = resolveWorkItemIds(workItemId, workItemsIds);

    await _apiManager.tryCreateTestRunOnceAsync(config);
    await _apiManager.tryUpdateTestRunAsync(config);
    // Initialise Sync Storage once the test-run ID is guaranteed to be set.
    await _apiManager.initSyncStorageAsync(config);
    await createEmptyTestResultAsync();

    final localResult = TestResultModel();
    final startedOn = DateTime.now();

    localResult.classname = getGroupName();
    localResult.description = description;
    localResult.externalId = safeExternalId;
    if (layer != null && layer.trim().isNotEmpty) {
      localResult.layer = layer.trim();
    }
    localResult.labels = liveTest?.test.metadata.tags ?? {};
    localResult.tags = tags ?? {};
    localResult.links = links ?? {};
    localResult.methodName = liveTest?.test.name ?? '';
    localResult.name = (liveTest?.test.name ?? '')
        .replaceAll(getGroupName() ?? '', '')
        .trim();
    localResult.namespace =
        basenameWithoutExtension(liveTest?.suite.path ?? '');
    localResult.startedOn = startedOn;
    localResult.title = title ?? liveTest?.test.name ?? '';
    localResult.workItemIds = resolvedWorkItemIds ?? {};

    Exception? exception;
    StackTrace? stacktrace;

    // Notify Sync Storage that this worker is now actively running a test.
    await _apiManager.onRunningStartedAsync(config);

    try {
      if (skip != null && skip.isNotEmpty) {
        localResult.message = skip;
        localResult.outcome = api.AvailableTestResultOutcome.skipped;
      } else {
        await body.call();
        localResult.outcome = api.AvailableTestResultOutcome.passed;
      }
    } on Exception catch (e, s) {
      localResult.message = e.toString();
      localResult.outcome = api.AvailableTestResultOutcome.failed;
      localResult.traces = s.toString();

      exception = e;
      stacktrace = s;
    } finally {
      final completedOn = DateTime.now();
      localResult.completedOn = completedOn;
      localResult.duration = completedOn.difference(startedOn).inMilliseconds;

      try {
        await updateTestResultAsync(localResult);
        final testId = getTestIdForProcessing();

        if (testId != null) {
          await addSetupAllsToTestResultAsync(testId);
          await addTeardownAllsToTestResultAsync(testId);
          final testResult = await removeTestResultByTestIdAsync(testId);

          if (testResult != null) {
            await _apiManager.processTestResultAsync(config, testResult);
          }
        }
      } finally {
        if (config.importRealtime ?? true) {
          await _apiManager.onBlockCompletedAsync(config);
        }
      }
    }

    if (exception != null) {
      _logger.e('$exception$lineSeparator$stacktrace.');
      throw exception;
    }
  } else {
    await body.call();
  }
}

@internal
Future<void> tryLogWarningsOnceAsync() async {
  await _lock.synchronized(() async {
    if (!_isWarningsLogged) {
      for (final warning in getConfigFileWarnings()) {
        _logger.w(warning);
      }

      _isWarningsLogged = true;
    }
  });
}

Set<String>? resolveWorkItemIds(final String? workItemId, final Set<String>? workItemsIds) {
  if (workItemId != null && workItemId.isNotEmpty) {
    return {workItemId};
  }
  return workItemsIds;
}
