// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:sukoon_ui/sukoon_ui.dart'
    show BuildContext, GlobalKey, NavigatorState;

import 'sukoon_backoff.dart';
import 'sukoon_island_feedback.dart';

/// Supplies the current auth token (sync or async). Return `null` when
/// signed out — the auth header is then simply omitted. Called fresh
/// before every attempt, so a refreshed token is picked up on retry.
typedef SukoonTokenProvider = FutureOr<String?> Function();

/// Decodes a JSON payload into a typed model.
typedef SukoonDecoder<T> = T Function(Object? json);

/// رسائل الخطأ — user-facing error strings. Arabic by default
/// ([SukoonApiMessages.arabic]); pass [SukoonApiMessages.english] or a
/// custom instance to localize. Server-provided messages (a `message` /
/// `error` / `detail` field in the response body) always win over these.
class SukoonApiMessages {
  const SukoonApiMessages({
    this.network = 'لا يوجد اتصال بالإنترنت، تحقق من الشبكة وحاول مجددًا',
    this.timeout = 'انتهت مهلة الاتصال، حاول مرة أخرى',
    this.unauthorized = 'انتهت جلستك، سجّل الدخول من جديد',
    this.forbidden = 'ليس لديك صلاحية للوصول إلى هذا المحتوى',
    this.notFound = 'لم نعثر على ما تبحث عنه',
    this.validation = 'بعض البيانات غير صحيحة، راجعها وحاول مجددًا',
    this.rateLimited = 'طلبات كثيرة في وقت قصير، انتظر قليلًا ثم حاول',
    this.server = 'حدث خطأ في الخادم، نعمل على إصلاحه',
    this.cancelled = 'تم إلغاء الطلب',
    this.badCertificate = 'تعذّر التحقق من أمان الاتصال',
    this.parse = 'وصلتنا بيانات غير متوقعة من الخادم',
    this.unknown = 'حدث خطأ غير متوقع، حاول مرة أخرى',
    this.loading = 'جارٍ التحميل…',
  });

  /// Arabic defaults (the Sukoon default).
  static const SukoonApiMessages arabic = SukoonApiMessages();

  /// English preset.
  static const SukoonApiMessages english = SukoonApiMessages(
    network: 'No internet connection. Check your network and try again.',
    timeout: 'The connection timed out. Please try again.',
    unauthorized: 'Your session has expired. Please sign in again.',
    forbidden: 'You do not have permission to access this.',
    notFound: 'We could not find what you were looking for.',
    validation: 'Some data is invalid. Please review and try again.',
    rateLimited: 'Too many requests. Wait a moment and try again.',
    server: 'Something went wrong on the server.',
    cancelled: 'The request was cancelled.',
    badCertificate: 'Could not verify the connection security.',
    parse: 'The server sent unexpected data.',
    unknown: 'An unexpected error occurred. Please try again.',
    loading: 'Loading…',
  );

  final String network;
  final String timeout;
  final String unauthorized;
  final String forbidden;
  final String notFound;
  final String validation;
  final String rateLimited;
  final String server;
  final String cancelled;
  final String badCertificate;
  final String parse;
  final String unknown;

  /// Default loading-Island text.
  final String loading;

  /// The message for a [SukoonApiErrorKind].
  String forKind(SukoonApiErrorKind kind) => switch (kind) {
    SukoonApiErrorKind.network => network,
    SukoonApiErrorKind.timeout => timeout,
    SukoonApiErrorKind.unauthorized => unauthorized,
    SukoonApiErrorKind.forbidden => forbidden,
    SukoonApiErrorKind.notFound => notFound,
    SukoonApiErrorKind.validation => validation,
    SukoonApiErrorKind.rateLimited => rateLimited,
    SukoonApiErrorKind.server => server,
    SukoonApiErrorKind.cancelled => cancelled,
    SukoonApiErrorKind.badCertificate => badCertificate,
    SukoonApiErrorKind.parse => parse,
    SukoonApiErrorKind.unknown => unknown,
  };
}

/// What went wrong, in UI terms — map these to screens/actions without
/// parsing status codes everywhere.
enum SukoonApiErrorKind {
  network,
  timeout,
  unauthorized,
  forbidden,
  notFound,
  validation,
  rateLimited,
  server,
  cancelled,
  badCertificate,
  parse,
  unknown,
}

/// The one exception [SukoonApiClient] throws. [message] is already
/// localized (Arabic by default) and safe to show to the user.
class SukoonApiException implements Exception {
  const SukoonApiException({
    required this.kind,
    required this.message,
    this.statusCode,
    this.serverMessage,
    this.cause,
  });

  final SukoonApiErrorKind kind;

  /// User-facing, localized message (server message when available).
  final String message;

  /// HTTP status, when the server answered at all.
  final int? statusCode;

  /// Raw message extracted from the response body, if any.
  final String? serverMessage;

  /// The underlying [DioException] (or decode error), for logging.
  final Object? cause;

  /// Whether retrying the same request could plausibly succeed.
  bool get isRetryable =>
      kind == SukoonApiErrorKind.network ||
      kind == SukoonApiErrorKind.timeout ||
      kind == SukoonApiErrorKind.rateLimited ||
      kind == SukoonApiErrorKind.server;

  @override
  String toString() =>
      'SukoonApiException(${kind.name}'
      '${statusCode == null ? '' : ' $statusCode'}): $message';
}

/// Pure error mapping — status/type → kind + localized message.
/// Exposed for tests and for callers wrapping their own Dio calls.
abstract final class SukoonApiErrorMapper {
  /// Kind for an HTTP [statusCode] (null/unknown → [SukoonApiErrorKind.unknown]).
  static SukoonApiErrorKind kindForStatus(int? statusCode) {
    if (statusCode == null) return SukoonApiErrorKind.unknown;
    return switch (statusCode) {
      400 || 422 => SukoonApiErrorKind.validation,
      401 => SukoonApiErrorKind.unauthorized,
      403 => SukoonApiErrorKind.forbidden,
      404 || 410 => SukoonApiErrorKind.notFound,
      408 => SukoonApiErrorKind.timeout,
      429 => SukoonApiErrorKind.rateLimited,
      >= 500 && < 600 => SukoonApiErrorKind.server,
      _ => SukoonApiErrorKind.unknown,
    };
  }

  /// Kind for a Dio failure [type] (+ optional [statusCode]).
  static SukoonApiErrorKind kindForDio(
    DioExceptionType type, {
    int? statusCode,
  }) => switch (type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.transformTimeout => SukoonApiErrorKind.timeout,
    DioExceptionType.connectionError => SukoonApiErrorKind.network,
    DioExceptionType.badCertificate => SukoonApiErrorKind.badCertificate,
    DioExceptionType.cancel => SukoonApiErrorKind.cancelled,
    DioExceptionType.badResponse => kindForStatus(statusCode),
    DioExceptionType.unknown => SukoonApiErrorKind.unknown,
  };

  /// Extract a human message from a response [body]: checks `message`,
  /// `error` (string or `{message}`), `detail`, and the first entry of
  /// an `errors` list/map. Returns null when nothing usable is present.
  static String? serverMessageFrom(Object? body) {
    if (body is String && body.trim().isNotEmpty && body.length <= 300) {
      return body.trim();
    }
    if (body is! Map) return null;
    for (final String key in <String>['message', 'detail', 'title']) {
      final Object? value = body[key];
      if (value is String && value.trim().isNotEmpty) return value.trim();
    }
    final Object? error = body['error'];
    if (error is String && error.trim().isNotEmpty) return error.trim();
    if (error is Map) return serverMessageFrom(error);
    final Object? errors = body['errors'];
    if (errors is List && errors.isNotEmpty) {
      final Object? first = errors.first;
      if (first is String && first.trim().isNotEmpty) return first.trim();
      if (first is Map) return serverMessageFrom(first);
    }
    if (errors is Map && errors.isNotEmpty) {
      final Object? first = errors.values.first;
      if (first is List && first.isNotEmpty && first.first is String) {
        return (first.first as String).trim();
      }
      if (first is String && first.trim().isNotEmpty) return first.trim();
    }
    return null;
  }

  /// Build a [SukoonApiException] from a [DioException].
  static SukoonApiException fromDio(
    DioException error, {
    SukoonApiMessages messages = SukoonApiMessages.arabic,
  }) {
    final int? status = error.response?.statusCode;
    final SukoonApiErrorKind kind = kindForDio(error.type, statusCode: status);
    final String? server = serverMessageFrom(error.response?.data);
    return SukoonApiException(
      kind: kind,
      // A cancelled request never shows a server message.
      message: kind == SukoonApiErrorKind.cancelled
          ? messages.cancelled
          : (server ?? messages.forKind(kind)),
      statusCode: status,
      serverMessage: server,
      cause: error,
    );
  }
}

/// سياسة إعادة المحاولة — when and how often a failed request retries.
///
/// By default only idempotent methods (GET/HEAD/OPTIONS/PUT/DELETE)
/// retry, on timeouts, connection errors and 408/425/429/5xx, up to
/// [maxRetries] extra attempts with [SukoonBackoffPolicy.api] pacing.
/// A server `Retry-After` header (seconds) overrides the schedule.
class SukoonRetryPolicy {
  const SukoonRetryPolicy({
    this.maxRetries = 2,
    this.backoff = SukoonBackoffPolicy.api,
    this.retryableStatusCodes = const <int>{408, 425, 429, 500, 502, 503, 504},
    this.idempotentMethods = const <String>{
      'GET',
      'HEAD',
      'OPTIONS',
      'PUT',
      'DELETE',
    },
    this.retryOnTimeout = true,
    this.retryOnConnectionError = true,
  });

  /// Never retry.
  static const SukoonRetryPolicy none = SukoonRetryPolicy(maxRetries: 0);

  /// Extra attempts after the first failure.
  final int maxRetries;

  /// Pacing between attempts.
  final SukoonBackoffPolicy backoff;

  /// HTTP statuses worth another attempt.
  final Set<int> retryableStatusCodes;

  /// Methods safe to replay without an explicit per-request opt-in.
  final Set<String> idempotentMethods;

  final bool retryOnTimeout;
  final bool retryOnConnectionError;

  /// Pure decision: may attempt number [attempt] (0-based count of
  /// failures so far) of a [method] request that failed with [error]
  /// be retried? [allowNonIdempotent] is the per-request opt-in.
  bool shouldRetry({
    required String method,
    required DioException error,
    required int attempt,
    bool allowNonIdempotent = false,
  }) {
    if (attempt >= maxRetries) return false;
    if (!allowNonIdempotent &&
        !idempotentMethods.contains(method.toUpperCase())) {
      return false;
    }
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout => retryOnTimeout,
      DioExceptionType.connectionError => retryOnConnectionError,
      DioExceptionType.badResponse => retryableStatusCodes.contains(
        error.response?.statusCode,
      ),
      DioExceptionType.cancel ||
      DioExceptionType.badCertificate ||
      DioExceptionType.unknown => false,
    };
  }

  /// Wait before retry [attempt], honoring a `Retry-After` (seconds)
  /// response header when present. Pure given [jitterSample].
  Duration delayFor(int attempt, {DioException? error, double? jitterSample}) {
    final String? retryAfter = error?.response?.headers.value('retry-after');
    final int? seconds = retryAfter == null
        ? null
        : int.tryParse(retryAfter.trim());
    if (seconds != null && seconds >= 0) {
      final Duration asked = Duration(seconds: seconds);
      return asked > backoff.maxDelay ? backoff.maxDelay : asked;
    }
    return backoff.delayFor(attempt, jitterSample: jitterSample);
  }
}

/// Parsed `Cache-Control` directives (the subset the client honors).
class SukoonCacheControl {
  const SukoonCacheControl({
    this.maxAge,
    this.noStore = false,
    this.noCache = false,
  });

  final Duration? maxAge;
  final bool noStore;
  final bool noCache;

  /// Pure parser: `max-age=60, public` → 60s; `no-store` / `no-cache`
  /// set their flags; anything unrecognized is ignored.
  static SukoonCacheControl parse(String? header) {
    if (header == null || header.trim().isEmpty) {
      return const SukoonCacheControl();
    }
    Duration? maxAge;
    bool noStore = false;
    bool noCache = false;
    for (final String part in header.split(',')) {
      final String directive = part.trim().toLowerCase();
      if (directive == 'no-store') noStore = true;
      if (directive == 'no-cache') noCache = true;
      if (directive.startsWith('max-age=')) {
        final int? seconds = int.tryParse(directive.substring(8).trim());
        if (seconds != null && seconds >= 0) {
          maxAge = Duration(seconds: seconds);
        }
      }
    }
    return SukoonCacheControl(
      maxAge: maxAge,
      noStore: noStore,
      noCache: noCache,
    );
  }
}

/// One cached GET response with its validators.
class SukoonCacheEntry {
  SukoonCacheEntry({
    required this.data,
    required this.storedAt,
    this.etag,
    this.lastModified,
    this.maxAge = Duration.zero,
    this.statusCode = 200,
  });

  final Object? data;
  final DateTime storedAt;
  final String? etag;
  final String? lastModified;
  final Duration maxAge;
  final int statusCode;

  /// Fresh enough to serve without touching the network at [now].
  bool isFreshAt(DateTime now) =>
      maxAge > Duration.zero && now.difference(storedAt) < maxAge;

  /// Has a validator (ETag / Last-Modified) for conditional requests.
  bool get hasValidator => etag != null || lastModified != null;

  SukoonCacheEntry refreshedAt(DateTime now, {Duration? maxAge}) =>
      SukoonCacheEntry(
        data: data,
        storedAt: now,
        etag: etag,
        lastModified: lastModified,
        maxAge: maxAge ?? this.maxAge,
        statusCode: statusCode,
      );
}

/// In-memory HTTP cache honoring `ETag` / `Last-Modified` /
/// `Cache-Control`. Bounded ([maxEntries], oldest evicted first);
/// nothing is persisted to disk.
class SukoonHttpCache {
  SukoonHttpCache({this.maxEntries = 128});

  final int maxEntries;
  final Map<String, SukoonCacheEntry> _entries = <String, SukoonCacheEntry>{};

  int get length => _entries.length;

  SukoonCacheEntry? lookup(String key) => _entries[key];

  void store(String key, SukoonCacheEntry entry) {
    _entries.remove(key);
    _entries[key] = entry;
    while (_entries.length > maxEntries) {
      _entries.remove(_entries.keys.first);
    }
  }

  void invalidate(String key) => _entries.remove(key);

  void clear() => _entries.clear();

  /// Cache key for a GET: full URL + sorted query, so parameter order
  /// never splits an entry. Pure.
  static String keyFor(String url, Map<String, dynamic>? query) {
    if (query == null || query.isEmpty) return 'GET $url';
    final List<String> keys = query.keys.toList()..sort();
    final String qs = keys.map((String k) => '$k=${query[k]}').join('&');
    return 'GET $url?$qs';
  }
}

/// Per-request knobs; every field falls back to the client's defaults.
class SukoonRequestOptions {
  const SukoonRequestOptions({
    this.headers,
    this.showErrorIsland,
    this.showLoadingIsland,
    this.loadingMessage,
    this.successMessage,
    this.useCache,
    this.forceRefresh = false,
    this.allowRetry,
    this.extra,
  });

  final Map<String, dynamic>? headers;

  /// Override the client's error-Island default for this request.
  final bool? showErrorIsland;

  /// Override the client's loading-Island default for this request.
  final bool? showLoadingIsland;

  final String? loadingMessage;

  /// When set, a success Island with this text shows on completion.
  final String? successMessage;

  /// Override cache use (GET only).
  final bool? useCache;

  /// Skip a fresh cache entry and revalidate/fetch anyway.
  final bool forceRefresh;

  /// Allow retrying a non-idempotent method (e.g. a safe POST), or
  /// `false` to forbid retries for this request entirely.
  final bool? allowRetry;

  /// Passed through to Dio `Options.extra`.
  final Map<String, dynamic>? extra;
}

/// عميل API سكون — a calm, Arabic-first Dio wrapper.
///
/// ```dart
/// final api = SukoonApiClient(
///   baseUrl: 'https://api.example.com/v1',
///   tokenProvider: () => auth.token,
///   contextProvider: () => navigatorKey.currentContext,
/// );
/// final user = await api.get<User>('/me', decode: User.fromJson);
/// await api.post('/orders', data: {'item': 42},
///     options: const SukoonRequestOptions(successMessage: 'تم إرسال طلبك'));
/// ```
///
/// Built in: auth header from [tokenProvider] (refreshed per attempt,
/// plus a one-shot [onUnauthorized] refresh-and-retry on 401), retries
/// with exponential backoff for idempotent requests, an in-memory
/// ETag/Cache-Control cache for GETs, localized [SukoonApiException]s,
/// and optional error/loading/success Islands. Everything degrades
/// gracefully: no context → no Island, no token → no auth header.
class SukoonApiClient {
  SukoonApiClient({
    required String baseUrl,
    this.tokenProvider,
    this.onUnauthorized,
    this.authHeader = 'Authorization',
    this.authScheme = 'Bearer',
    Duration connectTimeout = const Duration(seconds: 15),
    Duration receiveTimeout = const Duration(seconds: 30),
    Duration sendTimeout = const Duration(seconds: 30),
    Map<String, dynamic>? headers,
    this.retryPolicy = const SukoonRetryPolicy(),
    this.cacheEnabled = true,
    this.cacheDefaultMaxAge = Duration.zero,
    SukoonHttpCache? cache,
    this.messages = SukoonApiMessages.arabic,
    this.contextProvider,
    this.showErrorsOnIsland = true,
    this.showLoadingIsland = false,
    Dio? dio,
  }) : cache = cache ?? SukoonHttpCache(),
       _dio =
           dio ??
           Dio(
             BaseOptions(
               baseUrl: baseUrl,
               connectTimeout: connectTimeout,
               receiveTimeout: receiveTimeout,
               sendTimeout: sendTimeout,
               headers: <String, dynamic>{
                 'Accept': 'application/json',
                 ...?headers,
               },
             ),
           ) {
    if (dio != null && dio.options.baseUrl.isEmpty) {
      dio.options.baseUrl = baseUrl;
    }
  }

  final Dio _dio;

  /// The underlying Dio, for interceptors/adapters beyond this API.
  Dio get dio => _dio;

  final SukoonTokenProvider? tokenProvider;

  /// Called once on a 401; return `true` after refreshing the token to
  /// replay the request once with the new token.
  final FutureOr<bool> Function()? onUnauthorized;

  final String authHeader;
  final String authScheme;
  final SukoonRetryPolicy retryPolicy;

  /// Master switch for the GET cache.
  final bool cacheEnabled;

  /// Freshness window used when the server sends no `Cache-Control:
  /// max-age`. Zero (default) means: always revalidate, but let the
  /// ETag turn unchanged responses into a cheap 304.
  final Duration cacheDefaultMaxAge;

  final SukoonHttpCache cache;
  final SukoonApiMessages messages;

  /// Where Islands are shown from; null disables Island feedback.
  final SukoonContextProvider? contextProvider;

  /// Show final failures on the Island (Arabic message). Default true
  /// when a [contextProvider] is given; harmless without one.
  final bool showErrorsOnIsland;

  /// Show a persistent loading Island during requests. Off by default
  /// (most requests are fast); opt in per client or per request.
  final bool showLoadingIsland;

  /// Add a Dio interceptor (logging, signing, …).
  void addInterceptor(Interceptor interceptor) =>
      _dio.interceptors.add(interceptor);

  /// Close the underlying Dio. The client must not be used afterwards.
  void close({bool force = false}) => _dio.close(force: force);

  // -------------------------------------------------------------------
  // Typed helpers — return the decoded payload, throw SukoonApiException.
  // -------------------------------------------------------------------

  Future<T> get<T>(
    String path, {
    Map<String, dynamic>? query,
    SukoonDecoder<T>? decode,
    CancelToken? cancelToken,
    SukoonRequestOptions? options,
  }) async {
    final Response<dynamic> response = await _send(
      'GET',
      path,
      query: query,
      cancelToken: cancelToken,
      options: options,
    );
    return _decode<T>(response.data, decode);
  }

  Future<T> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? query,
    SukoonDecoder<T>? decode,
    CancelToken? cancelToken,
    SukoonRequestOptions? options,
  }) async {
    final Response<dynamic> response = await _send(
      'POST',
      path,
      data: data,
      query: query,
      cancelToken: cancelToken,
      options: options,
    );
    return _decode<T>(response.data, decode);
  }

  Future<T> put<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? query,
    SukoonDecoder<T>? decode,
    CancelToken? cancelToken,
    SukoonRequestOptions? options,
  }) async {
    final Response<dynamic> response = await _send(
      'PUT',
      path,
      data: data,
      query: query,
      cancelToken: cancelToken,
      options: options,
    );
    return _decode<T>(response.data, decode);
  }

  Future<T> patch<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? query,
    SukoonDecoder<T>? decode,
    CancelToken? cancelToken,
    SukoonRequestOptions? options,
  }) async {
    final Response<dynamic> response = await _send(
      'PATCH',
      path,
      data: data,
      query: query,
      cancelToken: cancelToken,
      options: options,
    );
    return _decode<T>(response.data, decode);
  }

  Future<T> delete<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? query,
    SukoonDecoder<T>? decode,
    CancelToken? cancelToken,
    SukoonRequestOptions? options,
  }) async {
    final Response<dynamic> response = await _send(
      'DELETE',
      path,
      data: data,
      query: query,
      cancelToken: cancelToken,
      options: options,
    );
    return _decode<T>(response.data, decode);
  }

  /// Raw escape hatch: full Dio [Response] (status, headers, …) with
  /// the same auth/retry/cache/Island behavior.
  Future<Response<dynamic>> request(
    String method,
    String path, {
    Object? data,
    Map<String, dynamic>? query,
    CancelToken? cancelToken,
    SukoonRequestOptions? options,
  }) => _send(
    method.toUpperCase(),
    path,
    data: data,
    query: query,
    cancelToken: cancelToken,
    options: options,
  );

  T _decode<T>(Object? data, SukoonDecoder<T>? decode) {
    try {
      if (decode != null) return decode(data);
      if (data is T) return data;
      if (data == null && null is T) return null as T;
      throw SukoonApiException(
        kind: SukoonApiErrorKind.parse,
        message: messages.parse,
      );
    } on SukoonApiException {
      rethrow;
    } catch (error) {
      throw SukoonApiException(
        kind: SukoonApiErrorKind.parse,
        message: messages.parse,
        cause: error,
      );
    }
  }

  Future<Response<dynamic>> _send(
    String method,
    String path, {
    Object? data,
    Map<String, dynamic>? query,
    CancelToken? cancelToken,
    SukoonRequestOptions? options,
  }) async {
    final bool wantLoading = options?.showLoadingIsland ?? showLoadingIsland;
    final SukoonLoadingIsland? loading = wantLoading
        ? SukoonIslandFeedback.loading(
            contextProvider,
            options?.loadingMessage ?? messages.loading,
          )
        : null;
    try {
      final Response<dynamic> response = await _sendWithRetries(
        method,
        path,
        data: data,
        query: query,
        cancelToken: cancelToken,
        options: options,
      );
      final String? success = options?.successMessage;
      if (success != null) {
        SukoonIslandFeedback.success(contextProvider, success);
      }
      return response;
    } on SukoonApiException catch (error) {
      final bool wantError = options?.showErrorIsland ?? showErrorsOnIsland;
      if (wantError && error.kind != SukoonApiErrorKind.cancelled) {
        SukoonIslandFeedback.error(contextProvider, error.message);
      }
      rethrow;
    } finally {
      loading?.dismiss();
    }
  }

  Future<Response<dynamic>> _sendWithRetries(
    String method,
    String path, {
    Object? data,
    Map<String, dynamic>? query,
    CancelToken? cancelToken,
    SukoonRequestOptions? options,
  }) async {
    final bool useCache =
        method == 'GET' && cacheEnabled && (options?.useCache ?? true);
    final String cacheKey = SukoonHttpCache.keyFor(
      '${_dio.options.baseUrl}$path',
      query,
    );
    SukoonCacheEntry? cached = useCache ? cache.lookup(cacheKey) : null;
    if (cached != null &&
        !(options?.forceRefresh ?? false) &&
        cached.isFreshAt(DateTime.now())) {
      return _cachedResponse(path, cached, fromCache: true);
    }

    int attempt = 0;
    bool refreshedAuth = false;
    while (true) {
      try {
        final Map<String, dynamic> headers = <String, dynamic>{
          ...?options?.headers,
        };
        final String? token = await _safeToken();
        if (token != null && token.isNotEmpty) {
          headers[authHeader] = authScheme.isEmpty
              ? token
              : '$authScheme $token';
        }
        if (cached != null && cached.hasValidator) {
          if (cached.etag != null) headers['If-None-Match'] = cached.etag;
          if (cached.lastModified != null) {
            headers['If-Modified-Since'] = cached.lastModified;
          }
        }
        final Response<dynamic> response = await _dio.request<dynamic>(
          path,
          data: data,
          queryParameters: query,
          cancelToken: cancelToken,
          options: Options(
            method: method,
            headers: headers,
            extra: options?.extra,
            // A 304 is a success for us when we sent a validator.
            validateStatus: cached != null && cached.hasValidator
                ? (int? status) =>
                      status != null &&
                      ((status >= 200 && status < 300) || status == 304)
                : null,
          ),
        );
        if (response.statusCode == 304 && cached != null) {
          final SukoonCacheControl control = SukoonCacheControl.parse(
            response.headers.value('cache-control'),
          );
          cached = cached.refreshedAt(
            DateTime.now(),
            maxAge: control.maxAge ?? cacheDefaultMaxAge,
          );
          cache.store(cacheKey, cached);
          return _cachedResponse(path, cached, fromCache: true);
        }
        if (useCache) _storeInCache(cacheKey, response);
        return response;
      } on DioException catch (error) {
        // One-shot auth refresh on 401.
        if (error.response?.statusCode == 401 &&
            onUnauthorized != null &&
            !refreshedAuth &&
            !(cancelToken?.isCancelled ?? false)) {
          refreshedAuth = true;
          bool refreshed = false;
          try {
            refreshed = await onUnauthorized!();
          } catch (_) {
            refreshed = false;
          }
          if (refreshed) continue;
        }
        final bool mayRetry =
            (options?.allowRetry ?? true) &&
            retryPolicy.shouldRetry(
              method: method,
              error: error,
              attempt: attempt,
              allowNonIdempotent: options?.allowRetry ?? false,
            );
        if (!mayRetry) {
          throw SukoonApiErrorMapper.fromDio(error, messages: messages);
        }
        final Duration delay = retryPolicy.delayFor(attempt, error: error);
        attempt++;
        if (delay > Duration.zero) {
          await Future<void>.delayed(delay);
        }
        if (cancelToken?.isCancelled ?? false) {
          throw SukoonApiException(
            kind: SukoonApiErrorKind.cancelled,
            message: messages.cancelled,
            cause: error,
          );
        }
      }
    }
  }

  Future<String?> _safeToken() async {
    if (tokenProvider == null) return null;
    try {
      return await tokenProvider!();
    } catch (_) {
      // A broken token store must not break public endpoints.
      return null;
    }
  }

  void _storeInCache(String key, Response<dynamic> response) {
    try {
      final SukoonCacheControl control = SukoonCacheControl.parse(
        response.headers.value('cache-control'),
      );
      if (control.noStore) {
        cache.invalidate(key);
        return;
      }
      final String? etag = response.headers.value('etag');
      final String? lastModified = response.headers.value('last-modified');
      final Duration maxAge = control.noCache
          ? Duration.zero
          : (control.maxAge ?? cacheDefaultMaxAge);
      if (etag == null && lastModified == null && maxAge == Duration.zero) {
        return; // Nothing reusable — don't hold the payload.
      }
      cache.store(
        key,
        SukoonCacheEntry(
          data: response.data,
          storedAt: DateTime.now(),
          etag: etag,
          lastModified: lastModified,
          maxAge: maxAge,
          statusCode: response.statusCode ?? 200,
        ),
      );
    } catch (_) {
      // Caching is best-effort; never fail a good response over it.
    }
  }

  Response<dynamic> _cachedResponse(
    String path,
    SukoonCacheEntry entry, {
    required bool fromCache,
  }) {
    return Response<dynamic>(
      data: entry.data,
      statusCode: entry.statusCode,
      requestOptions: RequestOptions(path: path, method: 'GET'),
      extra: <String, dynamic>{'sukoonFromCache': fromCache},
    );
  }
}

/// Convenience: a [BuildContext] provider bound to a navigator key, the
/// usual way to give data-layer objects Island access.
///
/// ```dart
/// final navigatorKey = GlobalKey<NavigatorState>();
/// final api = SukoonApiClient(
///   baseUrl: '…',
///   contextProvider: sukoonContextFromNavigator(navigatorKey),
/// );
/// ```
SukoonContextProvider sukoonContextFromNavigator(
  GlobalKey<NavigatorState> navigatorKey,
) {
  return () => navigatorKey.currentContext;
}
