// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_data/sukoon_data.dart';

/// Scripted Dio transport: each fetch pops the next scripted response
/// (or throws the next scripted error) and records the request.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.script);

  final List<Object> script;
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (requestStream != null) {
      await requestStream.drain<void>();
    }
    final Object next = script.removeAt(0);
    if (next is DioException) throw next;
    return next as ResponseBody;
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(
  Object body,
  int status, {
  Map<String, List<String>> headers = const <String, List<String>>{},
}) {
  return ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: <String, List<String>>{
      'content-type': <String>['application/json'],
      ...headers,
    },
  );
}

SukoonApiClient _client(
  _FakeAdapter adapter, {
  SukoonTokenProvider? tokenProvider,
  FutureOr<bool> Function()? onUnauthorized,
}) {
  final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.example.com'))
    ..httpClientAdapter = adapter;
  return SukoonApiClient(
    baseUrl: 'https://api.example.com',
    dio: dio,
    tokenProvider: tokenProvider,
    onUnauthorized: onUnauthorized,
    retryPolicy: const SukoonRetryPolicy(
      maxRetries: 2,
      backoff: SukoonBackoffPolicy.none,
    ),
  );
}

void main() {
  group('SukoonApiClient', () {
    test('typed get decodes and sends the auth header', () async {
      final _FakeAdapter adapter = _FakeAdapter(<Object>[
        _json(<String, dynamic>{'name': 'سارة'}, 200),
      ]);
      final SukoonApiClient api = _client(
        adapter,
        tokenProvider: () => 'secret-token',
      );

      final String name = await api.get<String>(
        '/me',
        decode: (Object? json) => (json as Map)['name'] as String,
      );

      expect(name, 'سارة');
      expect(
        adapter.requests.single.headers['Authorization'],
        'Bearer secret-token',
      );
    });

    test('GET retries a 500 then succeeds', () async {
      final _FakeAdapter adapter = _FakeAdapter(<Object>[
        _json(<String, dynamic>{'message': 'boom'}, 500),
        _json(<String, dynamic>{'ok': true}, 200),
      ]);
      final SukoonApiClient api = _client(adapter);

      final Map<String, dynamic> result = await api.get<Map<String, dynamic>>(
        '/flaky',
        decode: (Object? json) => Map<String, dynamic>.from(json as Map),
      );

      expect(result['ok'], isTrue);
      expect(adapter.requests, hasLength(2));
    });

    test('POST does not retry by default; failure is Arabic', () async {
      final _FakeAdapter adapter = _FakeAdapter(<Object>[
        _json(<String, dynamic>{}, 500),
      ]);
      final SukoonApiClient api = _client(adapter);

      await expectLater(
        api.post<dynamic>('/orders', data: <String, dynamic>{'item': 1}),
        throwsA(
          isA<SukoonApiException>()
              .having(
                (SukoonApiException e) => e.kind,
                'kind',
                SukoonApiErrorKind.server,
              )
              .having(
                (SukoonApiException e) => e.message,
                'message',
                SukoonApiMessages.arabic.server,
              ),
        ),
      );
      expect(adapter.requests, hasLength(1));
    });

    test('401 refreshes the token once and replays', () async {
      String token = 'old';
      final _FakeAdapter adapter = _FakeAdapter(<Object>[
        _json(<String, dynamic>{}, 401),
        _json(<String, dynamic>{'ok': true}, 200),
      ]);
      final SukoonApiClient api = _client(
        adapter,
        tokenProvider: () => token,
        onUnauthorized: () {
          token = 'new';
          return true;
        },
      );

      final bool ok = await api.get<bool>(
        '/me',
        decode: (Object? json) => (json as Map)['ok'] as bool,
      );

      expect(ok, isTrue);
      expect(adapter.requests, hasLength(2));
      expect(adapter.requests[0].headers['Authorization'], 'Bearer old');
      expect(adapter.requests[1].headers['Authorization'], 'Bearer new');
    });

    test('ETag revalidation: 304 serves the cached body', () async {
      final _FakeAdapter adapter = _FakeAdapter(<Object>[
        _json(
          <String, dynamic>{'v': 1},
          200,
          headers: <String, List<String>>{
            'etag': <String>['"abc"'],
          },
        ),
        ResponseBody.fromString('', 304),
      ]);
      final SukoonApiClient api = _client(adapter);

      final int first = await api.get<int>(
        '/thing',
        decode: (Object? json) => (json as Map)['v'] as int,
      );
      final int second = await api.get<int>(
        '/thing',
        decode: (Object? json) => (json as Map)['v'] as int,
      );

      expect(first, 1);
      expect(second, 1);
      expect(adapter.requests, hasLength(2));
      expect(adapter.requests[1].headers['If-None-Match'], '"abc"');
    });

    test('fresh Cache-Control entry skips the network entirely', () async {
      final _FakeAdapter adapter = _FakeAdapter(<Object>[
        _json(
          <String, dynamic>{'v': 7},
          200,
          headers: <String, List<String>>{
            'cache-control': <String>['public, max-age=60'],
          },
        ),
      ]);
      final SukoonApiClient api = _client(adapter);

      await api.get<dynamic>('/cached');
      final Response<dynamic> again = await api.request('GET', '/cached');

      expect(adapter.requests, hasLength(1));
      expect(again.extra['sukoonFromCache'], isTrue);
      expect((again.data as Map)['v'], 7);
    });

    test('connection error maps to the Arabic network message', () async {
      final _FakeAdapter adapter = _FakeAdapter(<Object>[
        DioException(
          requestOptions: RequestOptions(path: '/x'),
          type: DioExceptionType.connectionError,
        ),
        DioException(
          requestOptions: RequestOptions(path: '/x'),
          type: DioExceptionType.connectionError,
        ),
        DioException(
          requestOptions: RequestOptions(path: '/x'),
          type: DioExceptionType.connectionError,
        ),
      ]);
      final SukoonApiClient api = _client(adapter);

      await expectLater(
        api.get<dynamic>('/x'),
        throwsA(
          isA<SukoonApiException>().having(
            (SukoonApiException e) => e.message,
            'message',
            SukoonApiMessages.arabic.network,
          ),
        ),
      );
      // 1 attempt + 2 retries.
      expect(adapter.requests, hasLength(3));
    });

    test('decode failure is a parse exception, not a cast crash', () async {
      final _FakeAdapter adapter = _FakeAdapter(<Object>[
        _json(<String, dynamic>{'unexpected': true}, 200),
      ]);
      final SukoonApiClient api = _client(adapter);

      await expectLater(
        api.get<String>('/me'),
        throwsA(
          isA<SukoonApiException>().having(
            (SukoonApiException e) => e.kind,
            'kind',
            SukoonApiErrorKind.parse,
          ),
        ),
      );
    });
  });
}
