// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_data/sukoon_data.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

DioException _dioError(DioExceptionType type, {int? status}) {
  final RequestOptions options = RequestOptions(path: '/x');
  return DioException(
    requestOptions: options,
    type: type,
    response: status == null
        ? null
        : Response<dynamic>(requestOptions: options, statusCode: status),
  );
}

void main() {
  group('SukoonBackoffPolicy — retry schedule', () {
    test('api preset doubles from 400ms and caps at 8s', () {
      expect(SukoonBackoffPolicy.api.schedule(6), <Duration>[
        const Duration(milliseconds: 400),
        const Duration(milliseconds: 800),
        const Duration(milliseconds: 1600),
        const Duration(milliseconds: 3200),
        const Duration(milliseconds: 6400),
        const Duration(seconds: 8),
      ]);
    });

    test('reconnect preset doubles from 1s and caps at 30s', () {
      expect(SukoonBackoffPolicy.reconnect.schedule(7), <Duration>[
        const Duration(seconds: 1),
        const Duration(seconds: 2),
        const Duration(seconds: 4),
        const Duration(seconds: 8),
        const Duration(seconds: 16),
        const Duration(seconds: 30),
        const Duration(seconds: 30),
      ]);
    });

    test('jitter sample 0.5 is neutral, extremes stay within bounds', () {
      const SukoonBackoffPolicy policy = SukoonBackoffPolicy(
        initialDelay: Duration(seconds: 1),
        maxDelay: Duration(seconds: 30),
        jitter: 0.2,
      );
      expect(policy.delayFor(0, jitterSample: 0.5), const Duration(seconds: 1));
      expect(
        policy.delayFor(0, jitterSample: 0),
        const Duration(milliseconds: 800),
      );
      expect(
        policy.delayFor(0, jitterSample: 1),
        const Duration(milliseconds: 1200),
      );
      // Jitter never breaks the cap.
      expect(policy.delayFor(20, jitterSample: 1), const Duration(seconds: 30));
    });

    test('none policy never waits', () {
      expect(SukoonBackoffPolicy.none.delayFor(3), Duration.zero);
    });
  });

  group('SukoonRetryPolicy', () {
    const SukoonRetryPolicy policy = SukoonRetryPolicy(maxRetries: 2);

    test('retries idempotent 5xx / timeout / connection errors', () {
      expect(
        policy.shouldRetry(
          method: 'GET',
          error: _dioError(DioExceptionType.badResponse, status: 503),
          attempt: 0,
        ),
        isTrue,
      );
      expect(
        policy.shouldRetry(
          method: 'PUT',
          error: _dioError(DioExceptionType.receiveTimeout),
          attempt: 1,
        ),
        isTrue,
      );
      expect(
        policy.shouldRetry(
          method: 'DELETE',
          error: _dioError(DioExceptionType.connectionError),
          attempt: 0,
        ),
        isTrue,
      );
    });

    test('never retries POST by default, 4xx, cancels, or past the cap', () {
      expect(
        policy.shouldRetry(
          method: 'POST',
          error: _dioError(DioExceptionType.badResponse, status: 500),
          attempt: 0,
        ),
        isFalse,
      );
      expect(
        policy.shouldRetry(
          method: 'POST',
          error: _dioError(DioExceptionType.badResponse, status: 500),
          attempt: 0,
          allowNonIdempotent: true,
        ),
        isTrue,
      );
      expect(
        policy.shouldRetry(
          method: 'GET',
          error: _dioError(DioExceptionType.badResponse, status: 404),
          attempt: 0,
        ),
        isFalse,
      );
      expect(
        policy.shouldRetry(
          method: 'GET',
          error: _dioError(DioExceptionType.cancel),
          attempt: 0,
        ),
        isFalse,
      );
      expect(
        policy.shouldRetry(
          method: 'GET',
          error: _dioError(DioExceptionType.badResponse, status: 500),
          attempt: 2,
        ),
        isFalse,
      );
    });

    test('Retry-After header overrides the schedule (capped)', () {
      final RequestOptions options = RequestOptions(path: '/x');
      final DioException error = DioException(
        requestOptions: options,
        type: DioExceptionType.badResponse,
        response: Response<dynamic>(
          requestOptions: options,
          statusCode: 429,
          headers: Headers.fromMap(<String, List<String>>{
            'retry-after': <String>['3'],
          }),
        ),
      );
      expect(policy.delayFor(0, error: error), const Duration(seconds: 3));
    });
  });

  group('SukoonApiErrorMapper — Arabic error mapping', () {
    test('status codes map to kinds', () {
      expect(
        SukoonApiErrorMapper.kindForStatus(401),
        SukoonApiErrorKind.unauthorized,
      );
      expect(
        SukoonApiErrorMapper.kindForStatus(403),
        SukoonApiErrorKind.forbidden,
      );
      expect(
        SukoonApiErrorMapper.kindForStatus(404),
        SukoonApiErrorKind.notFound,
      );
      expect(
        SukoonApiErrorMapper.kindForStatus(422),
        SukoonApiErrorKind.validation,
      );
      expect(
        SukoonApiErrorMapper.kindForStatus(429),
        SukoonApiErrorKind.rateLimited,
      );
      expect(
        SukoonApiErrorMapper.kindForStatus(502),
        SukoonApiErrorKind.server,
      );
      expect(
        SukoonApiErrorMapper.kindForStatus(null),
        SukoonApiErrorKind.unknown,
      );
    });

    test('dio types map to Arabic messages by default', () {
      final SukoonApiException offline = SukoonApiErrorMapper.fromDio(
        _dioError(DioExceptionType.connectionError),
      );
      expect(offline.kind, SukoonApiErrorKind.network);
      expect(offline.message, SukoonApiMessages.arabic.network);
      expect(offline.isRetryable, isTrue);

      final SukoonApiException timeout = SukoonApiErrorMapper.fromDio(
        _dioError(DioExceptionType.receiveTimeout),
      );
      expect(timeout.message, contains('مهلة'));

      final SukoonApiException cancelled = SukoonApiErrorMapper.fromDio(
        _dioError(DioExceptionType.cancel),
      );
      expect(cancelled.kind, SukoonApiErrorKind.cancelled);
      expect(cancelled.isRetryable, isFalse);
    });

    test('english preset localizes', () {
      final SukoonApiException error = SukoonApiErrorMapper.fromDio(
        _dioError(DioExceptionType.badResponse, status: 401),
        messages: SukoonApiMessages.english,
      );
      expect(error.message, SukoonApiMessages.english.unauthorized);
    });

    test('server message wins over the localized default', () {
      final RequestOptions options = RequestOptions(path: '/x');
      final SukoonApiException error = SukoonApiErrorMapper.fromDio(
        DioException(
          requestOptions: options,
          type: DioExceptionType.badResponse,
          response: Response<dynamic>(
            requestOptions: options,
            statusCode: 422,
            data: <String, dynamic>{'message': 'رقم الهاتف غير صحيح'},
          ),
        ),
      );
      expect(error.message, 'رقم الهاتف غير صحيح');
      expect(error.serverMessage, 'رقم الهاتف غير صحيح');
      expect(error.statusCode, 422);
    });

    test('serverMessageFrom understands common body shapes', () {
      expect(
        SukoonApiErrorMapper.serverMessageFrom(<String, dynamic>{
          'error': <String, dynamic>{'message': 'nested'},
        }),
        'nested',
      );
      expect(
        SukoonApiErrorMapper.serverMessageFrom(<String, dynamic>{
          'errors': <String>['first', 'second'],
        }),
        'first',
      );
      expect(
        SukoonApiErrorMapper.serverMessageFrom(<String, dynamic>{
          'errors': <String, dynamic>{
            'email': <String>['مطلوب'],
          },
        }),
        'مطلوب',
      );
      expect(SukoonApiErrorMapper.serverMessageFrom(null), isNull);
      expect(SukoonApiErrorMapper.serverMessageFrom(42), isNull);
    });
  });

  group('cache headers', () {
    test('Cache-Control parsing', () {
      final SukoonCacheControl a = SukoonCacheControl.parse(
        'public, max-age=60',
      );
      expect(a.maxAge, const Duration(seconds: 60));
      expect(a.noStore, isFalse);

      final SukoonCacheControl b = SukoonCacheControl.parse('no-store');
      expect(b.noStore, isTrue);
      expect(b.maxAge, isNull);

      expect(SukoonCacheControl.parse(null).maxAge, isNull);
      expect(SukoonCacheControl.parse('garbage').noCache, isFalse);
    });

    test('cache key is query-order independent', () {
      expect(
        SukoonHttpCache.keyFor('/x', <String, dynamic>{'b': 2, 'a': 1}),
        SukoonHttpCache.keyFor('/x', <String, dynamic>{'a': 1, 'b': 2}),
      );
    });

    test('freshness window and validators', () {
      final DateTime now = DateTime(2026, 12, 24, 12);
      final SukoonCacheEntry entry = SukoonCacheEntry(
        data: 'x',
        storedAt: now,
        etag: '"abc"',
        maxAge: const Duration(seconds: 30),
      );
      expect(entry.isFreshAt(now.add(const Duration(seconds: 10))), isTrue);
      expect(entry.isFreshAt(now.add(const Duration(seconds: 31))), isFalse);
      expect(entry.hasValidator, isTrue);
    });

    test('cache evicts oldest beyond capacity', () {
      final SukoonHttpCache cache = SukoonHttpCache(maxEntries: 2);
      SukoonCacheEntry entry() =>
          SukoonCacheEntry(data: 1, storedAt: DateTime.now());
      cache.store('a', entry());
      cache.store('b', entry());
      cache.store('c', entry());
      expect(cache.lookup('a'), isNull);
      expect(cache.length, 2);
    });
  });

  group('live stream decoding + agent tokens', () {
    test('JSON frames decode, plain text passes through', () {
      final SukoonLiveMessage json = sukoonDecodeLiveMessage(
        '{"type":"token","text":"مر"}',
      );
      expect(json.type, 'token');
      expect(json.map?['text'], 'مر');

      final SukoonLiveMessage plain = sukoonDecodeLiveMessage('hello');
      expect(plain.json, isNull);
      expect(plain.text, 'hello');
    });

    test('token extraction across server shapes', () {
      String? tokenOf(String frame) =>
          sukoonExtractAgentToken(sukoonDecodeLiveMessage(frame));

      expect(tokenOf('{"type":"token","text":"أهلًا"}'), 'أهلًا');
      expect(tokenOf('{"type":"delta","delta":"بك"}'), 'بك');
      expect(tokenOf('{"delta":{"content":"في"}}'), 'في');
      expect(tokenOf('{"choices":[{"delta":{"content":"سكون"}}]}'), 'سكون');
      expect(tokenOf('plain token'), 'plain token');
      expect(tokenOf('{"type":"ping"}'), isNull);
      expect(tokenOf('[DONE]'), isNull);
    });

    test('done frames are recognized', () {
      expect(
        sukoonIsAgentDone(sukoonDecodeLiveMessage('{"type":"done"}')),
        isTrue,
      );
      expect(sukoonIsAgentDone(sukoonDecodeLiveMessage('[DONE]')), isTrue);
      expect(
        sukoonIsAgentDone(sukoonDecodeLiveMessage('{"type":"token"}')),
        isFalse,
      );
    });

    test('reconnect delay schedule is the backoff policy', () {
      // The stream waits policy.delayFor(attempt) before each retry.
      const SukoonBackoffPolicy policy = SukoonBackoffPolicy.reconnect;
      expect(policy.delayFor(0, jitterSample: 0.5), const Duration(seconds: 1));
      expect(policy.delayFor(3, jitterSample: 0.5), const Duration(seconds: 8));
      expect(
        sukoonLiveStatusArabic(SukoonLiveStatus.reconnecting),
        contains('نحاول'),
      );
    });
  });

  group('SukoonAuthGuard — route guard logic', () {
    bool signedIn = false;
    final SukoonAuthGuard guard = SukoonAuthGuard(
      isAuthenticated: () => signedIn,
      publicPaths: const <String>{'/about', '/register'},
    );

    test('signed-out users are sent to login with a return path', () {
      signedIn = false;
      expect(
        guard.redirectFor(Uri.parse('/wallet?tab=1')),
        '/login?from=%2Fwallet%3Ftab%3D1',
      );
      expect(guard.redirectFor(Uri.parse('/')), '/login?from=%2F');
    });

    test('public paths (and their children) pass while signed out', () {
      signedIn = false;
      expect(guard.redirectFor(Uri.parse('/login')), isNull);
      expect(guard.redirectFor(Uri.parse('/about')), isNull);
      expect(guard.redirectFor(Uri.parse('/about/team')), isNull);
      expect(guard.redirectFor(Uri.parse('/aboutus')), isNotNull);
    });

    test('signed-in users leave login for `from` or home', () {
      signedIn = true;
      expect(guard.redirectFor(Uri.parse('/login?from=%2Fwallet')), '/wallet');
      expect(guard.redirectFor(Uri.parse('/login')), '/');
      expect(guard.redirectFor(Uri.parse('/wallet')), isNull);
    });

    test('open-redirect `from` values are rejected', () {
      signedIn = true;
      expect(
        guard.redirectFor(Uri.parse('/login?from=https%3A%2F%2Fevil.example')),
        '/',
      );
      expect(
        guard.redirectFor(Uri.parse('/login?from=%2F%2Fevil.example')),
        '/',
      );
      expect(guard.isSafeReturnPath('/login'), isFalse);
      expect(guard.isSafeReturnPath('/settings'), isTrue);
    });
  });

  group('SukoonMarkdown stylesheet config', () {
    final ColorScheme scheme = SukoonPreset.sukoon.colorScheme(
      Brightness.light,
    );
    final TextTheme textTheme = SukoonTheme.textTheme(Brightness.light);

    test('body uses Sukoon Arabic type at the configured size', () {
      final sheet = SukoonMarkdownStylesheet.build(
        scheme: scheme,
        textTheme: textTheme,
        style: const SukoonMarkdownStyle(bodyFontSize: 16),
      );
      expect(sheet.p?.fontFamily, SukoonType.arabicFamily);
      expect(sheet.p?.fontSize, 16);
      expect(sheet.p?.color, scheme.onSurface);
      expect(sheet.a?.color, scheme.primary);
    });

    test('code is monospace on a Sukoon surface, headings scale', () {
      final sheet = SukoonMarkdownStylesheet.build(
        scheme: scheme,
        textTheme: textTheme,
        style: const SukoonMarkdownStyle(headingScale: 2),
      );
      expect(sheet.code?.fontFamily, 'monospace');
      expect(sheet.code?.backgroundColor, scheme.surfaceContainerHigh);
      expect(sheet.h1?.fontSize, 54);
      expect(sheet.codeblockDecoration, isNotNull);
      expect(sheet.blockquoteDecoration, isNotNull);
      expect(sheet.tableBorder, isNotNull);
    });

    test('presets differ in density', () {
      expect(
        SukoonMarkdownStyle.compact.bodyFontSize,
        lessThan(SukoonMarkdownStyle.reading.bodyFontSize),
      );
    });
  });

  group('guarded island feedback', () {
    test('no context → no throw, reports not delivered', () {
      expect(SukoonIslandFeedback.error(null, 'خطأ'), isFalse);
      expect(SukoonIslandFeedback.success(() => null, 'تم'), isFalse);
      final SukoonLoadingIsland loading = SukoonIslandFeedback.loading(
        null,
        'جارٍ…',
      );
      expect(loading.isShowing, isFalse);
      loading.dismiss();
      loading.dismiss(); // idempotent
    });
  });
}
