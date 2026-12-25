import 'dart:async';
import 'dart:io';

import 'package:http/http.dart';
import 'package:meta/meta.dart';
import 'package:testit_adapter_flutter/src/manager/log_manager.dart';

const _maxAttempts = 15;
const _backoffMs = <int>[
  1000, 2000, 4000, 4000, 4000, 4000, 4000,
  4000, 4000, 4000, 4000, 4000, 4000, 4000,
];

/// Unit tests set this to 1 so unreachable-host cases fail immediately.
@visibleForTesting
int? debugRetryMaxAttempts;

/// Retries TMS HTTP calls on connection reset, timeout, and similar I/O errors.
class RetryingClient extends BaseClient {
  RetryingClient(this._inner, {List<int>? backoffMs})
      : backoffMs = backoffMs ?? _backoffMs;

  final Client _inner;
  final List<int> backoffMs;

  @override
  Future<StreamedResponse> send(BaseRequest request) async {
    if (request is! Request) {
      return _inner.send(request);
    }

    final maxAttempts = debugRetryMaxAttempts ?? _maxAttempts;
    for (var attempt = 1; ; attempt++) {
      final copy = Request(request.method, request.url)
        ..headers.addAll(request.headers)
        ..bodyBytes = request.bodyBytes
        ..followRedirects = request.followRedirects
        ..maxRedirects = request.maxRedirects
        ..persistentConnection = request.persistentConnection;
      try {
        final response = await _inner.send(copy);
        final bytes = await response.stream.toBytes();
        return StreamedResponse(
          Stream<List<int>>.value(bytes),
          response.statusCode,
          contentLength: bytes.length,
          request: request,
          headers: response.headers,
          isRedirect: response.isRedirect,
          persistentConnection: response.persistentConnection,
          reasonPhrase: response.reasonPhrase,
        );
      } catch (e) {
        if (!_isTransient(e) || attempt >= maxAttempts) rethrow;
        final delay = backoffMs[attempt - 1];
        getLogger().w(
          'TMS ${request.method} ${request.url.path} failed (attempt $attempt/$maxAttempts): $e; retry in ${delay}ms',
        );
        await Future<void>.delayed(Duration(milliseconds: delay));
      }
    }
  }

  bool _isTransient(Object error) =>
      error is SocketException ||
      error is TlsException ||
      error is HttpException ||
      error is IOException ||
      error is ClientException ||
      error is TimeoutException;

  @override
  void close() => _inner.close();
}
