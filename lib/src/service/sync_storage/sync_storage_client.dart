import 'dart:convert';
import 'dart:io';

import 'package:logger/logger.dart';
import 'package:testit_adapter_flutter/src/converter/test_result_converter.dart';
import 'package:testit_adapter_flutter/src/manager/log_manager.dart';
import 'package:testit_adapter_flutter/src/service/sync_storage/openapi/api.dart'
    as api;

/// HTTP client for Sync Storage (generated OpenAPI + a few raw 0.4.x calls).
class SyncStorageClient {
  api.ApiClient _apiClient;
  late api.HealthApi _healthApi;
  late api.WorkersApi _workersApi;
  late api.TestResultsApi _testResultsApi;
  late api.CompletionApi _completionApi;
  String _baseUrl;
  final Logger _logger = getLogger();

  SyncStorageClient(String baseUrl)
      : _baseUrl = baseUrl.replaceAll(RegExp(r'/$'), ''),
        _apiClient = api.ApiClient(
          basePath: baseUrl.replaceAll(RegExp(r'/$'), ''),
        ) {
    _bindApis();
  }

  void rebind(String baseUrl) {
    _baseUrl = baseUrl.replaceAll(RegExp(r'/$'), '');
    _apiClient.client.close();
    _apiClient = api.ApiClient(basePath: _baseUrl);
    _bindApis();
  }

  void _bindApis() {
    _healthApi = api.HealthApi(_apiClient);
    _workersApi = api.WorkersApi(_apiClient);
    _testResultsApi = api.TestResultsApi(_apiClient);
    _completionApi = api.CompletionApi(_apiClient);
  }

  Future<bool> isHealthyAsync() async {
    try {
      final response = await _healthApi
          .healthGetWithHttpInfo()
          .timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// Raw `/health` may include `testRunId` (0.4.x); generated model may omit it.
  Future<String?> fetchHealthTestRunIdAsync() async {
    final client = HttpClient();
    try {
      final request = await client.getUrl(Uri.parse('$_baseUrl/health'));
      final response =
          await request.close().timeout(const Duration(seconds: 1));
      final body = await response.transform(utf8.decoder).join();
      if (response.statusCode != 200) return null;
      final json = jsonDecode(body);
      if (json is Map && json['testRunId'] is String) {
        final id = json['testRunId'] as String;
        return id.isEmpty ? null : id;
      }
      return null;
    } catch (_) {
      return null;
    } finally {
      client.close();
    }
  }

  Future<RegisterResponse?> registerAsync({
    required String pid,
    required String testRunId,
    required String baseUrl,
    required String privateToken,
  }) async {
    try {
      final resp = await _workersApi
          .registerPost(
            api.RegisterRequest(
              pid: pid,
              testRunId: testRunId,
              baseUrl: baseUrl,
              privateToken: privateToken,
            ),
          )
          .timeout(const Duration(seconds: 10));

      return RegisterResponse(isMaster: resp?.isMaster == true);
    } catch (e) {
      _logger.w('SyncStorage register failed: $e');
      return null;
    }
  }

  Future<void> setWorkerStatusAsync({
    required String pid,
    required String testRunId,
    required String status,
  }) async {
    try {
      await _workersApi
          .setWorkerStatusPost(
            api.SetWorkerStatusRequest(
              pid: pid,
              testRunId: testRunId,
              status: status,
            ),
          )
          .timeout(const Duration(seconds: 10));
    } catch (e) {
      _logger.w('SyncStorage setWorkerStatus failed: $e');
    }
  }

  Future<bool> sendInProgressTestResultAsync({
    required String testRunId,
    required String projectId,
    required String autoTestExternalId,
    required String statusCode,
    DateTime? startedOn,
  }) async {
    try {
      final type = mapToStatusType(statusCode).toString();
      _logger.d(
        'sendInProgressTestResultAsync projectId=$projectId type=$type status=$statusCode',
      );

      final response = await _testResultsApi
          .inProgressTestResultPostWithHttpInfo(
            testRunId,
            api.TestResultCutApiModel(
              projectId: projectId,
              autoTestExternalId: autoTestExternalId,
              statusCode: statusCode,
              statusType: mapToStatusType(statusCode).toString(),
              startedOn: startedOn,
            ),
          )
          .timeout(const Duration(seconds: 10));

      final ok = response.statusCode >= 200 && response.statusCode < 300;
      if (!ok) {
        _logger.w(
          'SyncStorage inProgressTestResult not accepted: HTTP ${response.statusCode}',
        );
      }
      return ok;
    } catch (e) {
      _logger.w('SyncStorage sendInProgressTestResult failed: $e');
      return false;
    }
  }

  /// POST `/keep_alive` — quiet generic 404; WARN only on "Worker not found".
  Future<void> sendKeepAliveAsync({
    required String pid,
    required String testRunId,
  }) async {
    final client = HttpClient();
    try {
      final request = await client.postUrl(Uri.parse('$_baseUrl/keep_alive'));
      request.headers.contentType = ContentType.json;
      request.add(utf8.encode(jsonEncode({'pid': pid, 'testRunId': testRunId})));
      final response =
          await request.close().timeout(const Duration(seconds: 5));
      final body = await response.transform(utf8.decoder).join();
      if (response.statusCode == 404) {
        if (body.contains('Worker not found')) {
          _logger.w('keep_alive: worker not found (pid=$pid)');
        }
      }
    } catch (e) {
      _logger.d('keep_alive failed for pid=$pid: $e');
    } finally {
      client.close();
    }
  }

  Future<bool> waitCompletionAsync(String testRunId) async {
    try {
      await _completionApi
          .waitCompletionGet(testRunId)
          .timeout(const Duration(seconds: 120));
      return true;
    } catch (_) {
      try {
        await _completionApi
            .forceCompletionGet(testRunId)
            .timeout(const Duration(seconds: 30));
        return true;
      } catch (e) {
        _logger.w('SyncStorage completion failed: $e');
        return false;
      }
    }
  }

  void close() => _apiClient.client.close();
}

class RegisterResponse {
  final bool isMaster;
  const RegisterResponse({required this.isMaster});
}
