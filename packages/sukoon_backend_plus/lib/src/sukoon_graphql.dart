// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// جراف كيو إل بهوية سكون: عميل جاهز + ويدجت استعلام بحالات عربية هادئة.
// GraphQL (graphql_flutter ^5.3): guarded client setup + Sukoon query /
// mutation widget helpers with calm Arabic loading/error/empty states.
// No endpoint = demo mode serving caller-supplied mock data.

import 'dart:async';

import 'package:graphql_flutter/graphql_flutter.dart' as gqlf;
import 'package:sukoon_ui/sukoon_ui.dart';

import 'plus_core.dart';

/// إعداد عميل GraphQL — client setup result.
///
/// ```dart
/// final graphql = SukoonGraphQL.init(
///   endpoint: const String.fromEnvironment('GRAPHQL_URL'),
///   tokenProvider: () async => 'Bearer ${await auth.token()}',
/// );
/// runApp(graphql.wrap(child: SukoonApp(home: Home())));
/// // anywhere below:
/// SukoonQuery(
///   document: r'query { wallet { id title amount } }',
///   mockData: const {'wallet': []},
///   builder: (context, data, refetch) => WalletList(data),
/// )
/// ```
///
/// The cache is in-memory by default (no Hive files, safe in tests);
/// pass `persistentCache: true` in the host app after
/// `initHiveForFlutter()` for a Hive-backed cache.
class SukoonGraphQL {
  SukoonGraphQL._(this.state, this._client);

  factory SukoonGraphQL.init({
    String endpoint = '',
    FutureOr<String?> Function()? tokenProvider,
    Map<String, String> defaultHeaders = const <String, String>{},
    bool persistentCache = false,
  }) {
    if (sukoonPlusIsBlankConfig(endpoint)) {
      return SukoonGraphQL._(
        const SukoonPlusState.demo(
          SukoonPlusService.graphql,
          messageAr: 'وضع تجريبي: GRAPHQL_URL غير مُعدّ، البيانات وهمية.',
        ),
        null,
      );
    }
    final Uri? uri = Uri.tryParse(endpoint.trim());
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      return SukoonGraphQL._(
        const SukoonPlusState.failed(
          SukoonPlusService.graphql,
          messageAr: 'رابط GraphQL غير صحيح، راجع GRAPHQL_URL.',
          errorCode: 'bad-url',
        ),
        null,
      );
    }
    try {
      gqlf.Link link = gqlf.HttpLink(
        endpoint.trim(),
        defaultHeaders: defaultHeaders,
      );
      if (tokenProvider != null) {
        link = gqlf.AuthLink(getToken: tokenProvider).concat(link);
      }
      final gqlf.GraphQLClient client = gqlf.GraphQLClient(
        link: link,
        cache: gqlf.GraphQLCache(
          store: persistentCache ? gqlf.HiveStore() : gqlf.InMemoryStore(),
        ),
      );
      return SukoonGraphQL._(
        const SukoonPlusState.live(SukoonPlusService.graphql),
        ValueNotifier<gqlf.GraphQLClient>(client),
      );
    } catch (e) {
      return SukoonGraphQL._(
        SukoonPlusState.failed(
          SukoonPlusService.graphql,
          messageAr: sukoonPlusArabicError(message: '$e'),
          errorCode: 'init-failed',
        ),
        null,
      );
    }
  }

  factory SukoonGraphQL.demo() => SukoonGraphQL.init();

  final SukoonPlusState state;
  final ValueNotifier<gqlf.GraphQLClient>? _client;

  bool get isLive => state.isLive && _client != null;

  /// The notifier `GraphQLProvider` expects (null in demo/failed).
  ValueNotifier<gqlf.GraphQLClient>? get clientNotifier => _client;

  /// Raw client escape hatch (null in demo/failed).
  gqlf.GraphQLClient? get client => _client?.value;

  /// Wrap [child] in `GraphQLProvider` when live; in demo the child is
  /// returned untouched and [SukoonQuery] serves its mock data.
  Widget wrap({required Widget child}) {
    if (!isLive) return _SukoonGraphQLScope(graphql: this, child: child);
    return gqlf.GraphQLProvider(
      client: _client,
      child: _SukoonGraphQLScope(graphql: this, child: child),
    );
  }

  /// Imperative query (no widget). Demo returns [mockData].
  Future<Map<String, dynamic>> query(
    String document, {
    Map<String, dynamic> variables = const <String, dynamic>{},
    Map<String, dynamic> mockData = const <String, dynamic>{},
    String? operationName,
  }) async {
    if (!isLive) return mockData;
    final gqlf.QueryResult<Object?> result = await client!.query(
      gqlf.QueryOptions<Object?>(
        document: gqlf.gql(document),
        variables: variables,
        operationName: operationName,
      ),
    );
    if (result.hasException) {
      throw SukoonPlusException(
        messageAr: sukoonPlusArabicError(message: result.exception.toString()),
        code: 'graphql',
        service: SukoonPlusService.graphql,
        cause: result.exception,
      );
    }
    return result.data ?? const <String, dynamic>{};
  }

  /// Imperative mutation. Demo echoes [mockData] (or the variables).
  Future<Map<String, dynamic>> mutate(
    String document, {
    Map<String, dynamic> variables = const <String, dynamic>{},
    Map<String, dynamic>? mockData,
    String? operationName,
  }) async {
    if (!isLive) return mockData ?? variables;
    final gqlf.QueryResult<Object?> result = await client!.mutate(
      gqlf.MutationOptions<Object?>(
        document: gqlf.gql(document),
        variables: variables,
        operationName: operationName,
      ),
    );
    if (result.hasException) {
      throw SukoonPlusException(
        messageAr: sukoonPlusArabicError(message: result.exception.toString()),
        code: 'graphql',
        service: SukoonPlusService.graphql,
        cause: result.exception,
      );
    }
    return result.data ?? const <String, dynamic>{};
  }

  static SukoonGraphQL? of(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_SukoonGraphQLScope>()
      ?.graphql;
}

class _SukoonGraphQLScope extends InheritedWidget {
  const _SukoonGraphQLScope({required this.graphql, required super.child});

  final SukoonGraphQL graphql;

  @override
  bool updateShouldNotify(_SukoonGraphQLScope oldWidget) =>
      oldWidget.graphql != graphql;
}

/// Builder for [SukoonQuery]: parsed [data] plus a calm [refetch].
typedef SukoonQueryBuilder = Widget Function(
  BuildContext context,
  Map<String, dynamic> data,
  Future<void> Function() refetch,
);

/// ويدجت استعلام سكون — query widget with Sukoon states.
///
/// Live: delegates to graphql_flutter's `Query`. Demo/failed (or no
/// [SukoonGraphQL.wrap] ancestor): renders [builder] with [mockData]
/// after a short calm delay, so screens design-review offline.
/// Loading shows a seed spinner; errors show an Arabic retry seed.
class SukoonQuery extends StatelessWidget {
  const SukoonQuery({
    super.key,
    required this.document,
    required this.builder,
    this.variables = const <String, dynamic>{},
    this.mockData = const <String, dynamic>{},
    this.operationName,
    this.loadingLabel = 'بنحمّل بهدوء…',
    this.errorLabel = 'تعذّر تحميل البيانات',
    this.pollInterval,
  });

  final String document;
  final SukoonQueryBuilder builder;
  final Map<String, dynamic> variables;
  final Map<String, dynamic> mockData;
  final String? operationName;
  final String loadingLabel;
  final String errorLabel;
  final Duration? pollInterval;

  @override
  Widget build(BuildContext context) {
    final SukoonGraphQL? graphql = SukoonGraphQL.of(context);
    if (graphql == null || !graphql.isLive) {
      return FutureBuilder<Map<String, dynamic>>(
        future: Future<Map<String, dynamic>>.delayed(
          const Duration(milliseconds: 60),
          () => mockData,
        ),
        builder:
            (BuildContext context, AsyncSnapshot<Map<String, dynamic>> snap) {
              if (!snap.hasData) return _SukoonQueryLoading(loadingLabel);
              return builder(context, snap.data!, () async {});
            },
      );
    }
    return gqlf.Query<Object?>(
      options: gqlf.QueryOptions<Object?>(
        document: gqlf.gql(document),
        variables: variables,
        operationName: operationName,
        pollInterval: pollInterval,
      ),
      builder:
          (
            gqlf.QueryResult<Object?> result, {
            gqlf.Refetch<Object?>? refetch,
            gqlf.FetchMore<Object?>? fetchMore,
          }) {
            Future<void> doRefetch() async {
              await refetch?.call();
            }

            if (result.isLoading && result.data == null) {
              return _SukoonQueryLoading(loadingLabel);
            }
            if (result.hasException && result.data == null) {
              return _SukoonQueryError(
                label: errorLabel,
                detail: sukoonPlusArabicError(
                  message: result.exception.toString(),
                ),
                onRetry: doRefetch,
              );
            }
            return builder(
              context,
              result.data ?? const <String, dynamic>{},
              doRefetch,
            );
          },
    );
  }
}

class _SukoonQueryLoading extends StatelessWidget {
  const _SukoonQueryLoading(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(SukoonSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const CircularProgressIndicator(),
          const SizedBox(height: SukoonSpacing.md),
          Text(label, style: context.textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _SukoonQueryError extends StatelessWidget {
  const _SukoonQueryError({
    required this.label,
    required this.detail,
    required this.onRetry,
  });

  final String label;
  final String detail;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    return Padding(
      padding: const EdgeInsets.all(SukoonSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 56,
            height: 56,
            decoration: ShapeDecoration(
              color: colors.errorContainer,
              shape: const SukoonPetalBorder(radius: 20, seedRadius: 9),
            ),
            child: Icon(
              Icons.cloud_off_rounded,
              color: colors.onErrorContainer,
              size: 27,
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          Text(label, style: context.textTheme.titleSmall),
          const SizedBox(height: SukoonSpacing.xs),
          Text(
            detail,
            textAlign: TextAlign.center,
            style: context.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          FilledButton.tonalIcon(
            onPressed: () => unawaited(onRetry()),
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('حاول مرة أخرى'),
          ),
        ],
      ),
    );
  }
}
