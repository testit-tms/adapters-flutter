import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:http/testing.dart';
import 'package:testit_adapter_flutter/src/service/api/retrying_client.dart';

void main() {
  test('retries socket failure then succeeds', () async {
    var calls = 0;
    final inner = MockClient((request) async {
      calls++;
      if (calls < 3) {
        throw const SocketException('Connection reset');
      }
      return Response('ok', 200);
    });
    final client = RetryingClient(inner, backoffMs: List<int>.filled(14, 0));

    final response = await client.get(Uri.parse('https://tms.example/adapters'));

    expect(response.statusCode, 200);
    expect(calls, 3);
  });

  test('does not retry http 400', () async {
    var calls = 0;
    final inner = MockClient((request) async {
      calls++;
      return Response('bad', 400);
    });
    final client = RetryingClient(inner, backoffMs: List<int>.filled(14, 0));

    final response = await client.get(Uri.parse('https://tms.example/adapters'));

    expect(response.statusCode, 400);
    expect(calls, 1);
  });
}
