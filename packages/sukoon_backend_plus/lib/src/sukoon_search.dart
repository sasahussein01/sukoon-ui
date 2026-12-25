// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// بحث سكون: جسر REST لـ Algolia و Typesense + حقل ونتائج بهوية سكون.
// Sukoon Search: REST-based Algolia / Typesense bridge (no vendor SDK,
// keys stay in --dart-define) + Sukoon search field/results widgets.
// No keys = mock mode over Arabic seed data; tests need no network.

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:sukoon_ui/sukoon_ui.dart';

import 'plus_core.dart';

/// مزوّد البحث — search provider.
enum SukoonSearchProvider {
  algolia('Algolia', 'ألجوليا'),
  typesense('Typesense', 'تايب سينس'),
  mock('Mock', 'تجريبي');

  const SukoonSearchProvider(this.label, this.arabicLabel);
  final String label;
  final String arabicLabel;
}

/// نتيجة بحث واحدة — one normalized hit.
@immutable
class SukoonSearchHit {
  const SukoonSearchHit({
    required this.id,
    required this.title,
    this.subtitle,
    this.imageUrl,
    this.score,
    this.raw = const <String, dynamic>{},
  });

  final String id;
  final String title;
  final String? subtitle;
  final String? imageUrl;
  final double? score;
  final Map<String, dynamic> raw;

  /// Map a vendor record using common field names (title/name,
  /// subtitle/description, image/imageUrl). Pure + testable.
  factory SukoonSearchHit.fromRecord(Map<String, dynamic> record) {
    String pick(List<String> keys) {
      for (final String k in keys) {
        final Object? v = record[k];
        if (v != null && '$v'.trim().isNotEmpty) return '$v';
      }
      return '';
    }

    final String subtitle = pick(<String>[
      'subtitle',
      'description',
      'desc',
      'category',
    ]);
    final String image = pick(<String>['imageUrl', 'image', 'thumbnail']);
    final Object? scoreRaw =
        record['_score'] ?? record['text_match'] ?? record['score'];
    return SukoonSearchHit(
      id: pick(<String>['objectID', 'id', '_id']),
      title: pick(<String>['title', 'name', 'label']),
      subtitle: subtitle.isEmpty ? null : subtitle,
      imageUrl: image.isEmpty ? null : image,
      score: scoreRaw is num ? scoreRaw.toDouble() : null,
      raw: record,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonSearchHit && other.id == id && other.title == title;

  @override
  int get hashCode => Object.hash(id, title);
}

/// صفحة نتائج — one page of results.
@immutable
class SukoonSearchPage {
  const SukoonSearchPage({
    required this.query,
    required this.hits,
    required this.total,
    required this.page,
    required this.provider,
    this.tookMs,
  });

  final String query;
  final List<SukoonSearchHit> hits;
  final int total;
  final int page;
  final SukoonSearchProvider provider;
  final int? tookMs;

  bool get isEmpty => hits.isEmpty;
}

/// Arabic seed corpus for mock mode (also the default test fixture).
const List<Map<String, dynamic>> sukoonSearchMockCorpus =
    <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 'm1',
        'title': 'محفظة سكون',
        'subtitle': 'تحويلات هادئة ومدخرات',
        'category': 'ماليات',
      },
      <String, dynamic>{
        'id': 'm2',
        'title': 'قهوة مختصة',
        'subtitle': 'بن عربي فاخر',
        'category': 'مشروبات',
      },
      <String, dynamic>{
        'id': 'm3',
        'title': 'سماعات لاسلكية',
        'subtitle': 'عزل ضوضاء وبطارية طويلة',
        'category': 'إلكترونيات',
      },
      <String, dynamic>{
        'id': 'm4',
        'title': 'كتاب التصميم الهادئ',
        'subtitle': 'واجهات عربية أولًا',
        'category': 'كتب',
      },
      <String, dynamic>{
        'id': 'm5',
        'title': 'ساعة ذكية',
        'subtitle': 'تتبع نوم ونشاط',
        'category': 'إلكترونيات',
      },
      <String, dynamic>{
        'id': 'm6',
        'title': 'عطر المسك',
        'subtitle': 'رائحة هادئة تدوم',
        'category': 'عناية',
      },
    ];

/// Pure mock search: substring match over title/subtitle/category,
/// empty query returns the whole corpus (browse mode).
List<SukoonSearchHit> sukoonSearchMock(
  String query, {
  List<Map<String, dynamic>> corpus = sukoonSearchMockCorpus,
}) {
  final String q = query.trim().toLowerCase();
  final Iterable<Map<String, dynamic>> matches = q.isEmpty
      ? corpus
      : corpus.where((Map<String, dynamic> r) {
          final String hay =
              '${r['title'] ?? ''} ${r['subtitle'] ?? ''} '
                      '${r['category'] ?? ''}'
                  .toLowerCase();
          return q.split(RegExp(r'\s+')).every(hay.contains);
        });
  return matches.map(SukoonSearchHit.fromRecord).toList();
}

/// Parse an Algolia search response body. Pure + testable.
SukoonSearchPage sukoonParseAlgoliaResponse(
  String query,
  Map<String, dynamic> json, {
  int page = 0,
}) {
  final List<dynamic> hits = (json['hits'] as List<dynamic>?) ?? const [];
  return SukoonSearchPage(
    query: query,
    page: (json['page'] as num?)?.toInt() ?? page,
    total: (json['nbHits'] as num?)?.toInt() ?? hits.length,
    tookMs: (json['processingTimeMS'] as num?)?.toInt(),
    provider: SukoonSearchProvider.algolia,
    hits: hits
        .whereType<Map<dynamic, dynamic>>()
        .map(
          (Map<dynamic, dynamic> h) =>
              SukoonSearchHit.fromRecord(Map<String, dynamic>.from(h)),
        )
        .toList(),
  );
}

/// Parse a Typesense search response body. Pure + testable.
SukoonSearchPage sukoonParseTypesenseResponse(
  String query,
  Map<String, dynamic> json, {
  int page = 1,
}) {
  final List<dynamic> hits = (json['hits'] as List<dynamic>?) ?? const [];
  return SukoonSearchPage(
    query: query,
    page: (json['page'] as num?)?.toInt() ?? page,
    total: (json['found'] as num?)?.toInt() ?? hits.length,
    tookMs: (json['search_time_ms'] as num?)?.toInt(),
    provider: SukoonSearchProvider.typesense,
    hits: hits.whereType<Map<dynamic, dynamic>>().map((
      Map<dynamic, dynamic> h,
    ) {
      final Map<String, dynamic> hit = Map<String, dynamic>.from(h);
      final Object? doc = hit['document'];
      final Map<String, dynamic> record = doc is Map
          ? Map<String, dynamic>.from(doc)
          : hit;
      if (hit['text_match'] != null) record['text_match'] = hit['text_match'];
      return SukoonSearchHit.fromRecord(record);
    }).toList(),
  );
}

/// Search client abstraction. Construct via [SukoonSearch.algolia],
/// [SukoonSearch.typesense] or [SukoonSearch.mock]; missing keys fall
/// back to mock automatically (state says so).
///
/// ```dart
/// final search = SukoonSearch.algolia(
///   appId: const String.fromEnvironment('ALGOLIA_APP_ID'),
///   apiKey: const String.fromEnvironment('ALGOLIA_SEARCH_KEY'),
///   index: 'products',
/// );
/// final page = await search.search('قهوة');
/// ```
///
/// Use a **search-only** Algolia key / scoped Typesense key in apps —
/// never an admin key. [httpClient] is injectable for tests.
class SukoonSearch {
  SukoonSearch._({
    required this.state,
    required this.provider,
    this._httpClient,
    this._algoliaAppId = '',
    this._algoliaApiKey = '',
    this._index = '',
    this._typesenseHost = '',
    this._typesenseApiKey = '',
    this._collection = '',
    this._queryBy = 'title,subtitle',
    this._mockCorpus = sukoonSearchMockCorpus,
  });

  factory SukoonSearch.algolia({
    String appId = '',
    String apiKey = '',
    String index = '',
    http.Client? httpClient,
    List<Map<String, dynamic>> mockCorpus = sukoonSearchMockCorpus,
  }) {
    final bool live =
        !sukoonPlusIsBlankConfig(appId) &&
        !sukoonPlusIsBlankConfig(apiKey) &&
        !sukoonPlusIsBlankConfig(index);
    return SukoonSearch._(
      state: live
          ? const SukoonPlusState.live(SukoonPlusService.search)
          : const SukoonPlusState.demo(
              SukoonPlusService.search,
              messageAr: 'وضع تجريبي: مفاتيح Algolia غير مُعدّة، البحث محلي.',
            ),
      provider: live ? SukoonSearchProvider.algolia : SukoonSearchProvider.mock,
      httpClient: httpClient,
      algoliaAppId: appId.trim(),
      algoliaApiKey: apiKey.trim(),
      index: index.trim(),
      mockCorpus: mockCorpus,
    );
  }

  factory SukoonSearch.typesense({
    String host = '',
    String apiKey = '',
    String collection = '',
    String queryBy = 'title,subtitle',
    http.Client? httpClient,
    List<Map<String, dynamic>> mockCorpus = sukoonSearchMockCorpus,
  }) {
    final bool live =
        !sukoonPlusIsBlankConfig(host) &&
        !sukoonPlusIsBlankConfig(apiKey) &&
        !sukoonPlusIsBlankConfig(collection);
    return SukoonSearch._(
      state: live
          ? const SukoonPlusState.live(SukoonPlusService.search)
          : const SukoonPlusState.demo(
              SukoonPlusService.search,
              messageAr:
                  'وضع تجريبي: إعدادات Typesense غير مُعدّة، البحث محلي.',
            ),
      provider: live
          ? SukoonSearchProvider.typesense
          : SukoonSearchProvider.mock,
      httpClient: httpClient,
      typesenseHost: host.trim(),
      typesenseApiKey: apiKey.trim(),
      collection: collection.trim(),
      queryBy: queryBy,
      mockCorpus: mockCorpus,
    );
  }

  factory SukoonSearch.mock({
    List<Map<String, dynamic>> corpus = sukoonSearchMockCorpus,
  }) => SukoonSearch._(
    state: const SukoonPlusState.demo(SukoonPlusService.search),
    provider: SukoonSearchProvider.mock,
    mockCorpus: corpus,
  );

  final SukoonPlusState state;
  final SukoonSearchProvider provider;
  final http.Client? _httpClient;
  final String _algoliaAppId;
  final String _algoliaApiKey;
  final String _index;
  final String _typesenseHost;
  final String _typesenseApiKey;
  final String _collection;
  final String _queryBy;
  final List<Map<String, dynamic>> _mockCorpus;

  bool get isLive => state.isLive && provider != SukoonSearchProvider.mock;

  Future<SukoonSearchPage> search(
    String query, {
    int page = 0,
    int hitsPerPage = 20,
  }) async {
    final Stopwatch watch = Stopwatch()..start();
    if (!isLive) {
      await Future<void>.delayed(const Duration(milliseconds: 40));
      final List<SukoonSearchHit> all = sukoonSearchMock(
        query,
        corpus: _mockCorpus,
      );
      final int start = page * hitsPerPage;
      final List<SukoonSearchHit> slice = start >= all.length
          ? const <SukoonSearchHit>[]
          : all.sublist(start, (start + hitsPerPage).clamp(0, all.length));
      return SukoonSearchPage(
        query: query,
        hits: slice,
        total: all.length,
        page: page,
        provider: SukoonSearchProvider.mock,
        tookMs: watch.elapsedMilliseconds,
      );
    }
    final http.Client client = _httpClient ?? http.Client();
    final bool ownClient = _httpClient == null;
    try {
      if (provider == SukoonSearchProvider.algolia) {
        final Uri uri = Uri.https(
          '${_algoliaAppId.toLowerCase()}-dsn.algolia.net',
          '/1/indexes/$_index/query',
        );
        final http.Response res = await client.post(
          uri,
          headers: <String, String>{
            'X-Algolia-Application-Id': _algoliaAppId,
            'X-Algolia-API-Key': _algoliaApiKey,
            'Content-Type': 'application/json',
          },
          body: jsonEncode(<String, dynamic>{
            'query': query,
            'page': page,
            'hitsPerPage': hitsPerPage,
          }),
        );
        _throwIfBad(res);
        return sukoonParseAlgoliaResponse(
          query,
          Map<String, dynamic>.from(jsonDecode(res.body) as Map),
          page: page,
        );
      }
      // Typesense pages are 1-based.
      final String host = _typesenseHost.replaceAll(RegExp(r'/$'), '');
      final Uri uri =
          Uri.parse('$host/collections/$_collection/documents/search').replace(
            queryParameters: <String, String>{
              'q': query.isEmpty ? '*' : query,
              'query_by': _queryBy,
              'page': '${page + 1}',
              'per_page': '$hitsPerPage',
            },
          );
      final http.Response res = await client.get(
        uri,
        headers: <String, String>{'X-TYPESENSE-API-KEY': _typesenseApiKey},
      );
      _throwIfBad(res);
      return sukoonParseTypesenseResponse(
        query,
        Map<String, dynamic>.from(jsonDecode(res.body) as Map),
        page: page + 1,
      );
    } on SukoonPlusException {
      rethrow;
    } catch (e) {
      throw SukoonPlusException(
        messageAr: sukoonPlusArabicError(message: '$e'),
        service: SukoonPlusService.search,
        cause: e,
      );
    } finally {
      if (ownClient) client.close();
    }
  }

  void _throwIfBad(http.Response res) {
    if (res.statusCode >= 200 && res.statusCode < 300) return;
    throw SukoonPlusException(
      messageAr: sukoonPlusArabicError(
        code: '${res.statusCode}',
        message: res.body,
      ),
      code: '${res.statusCode}',
      service: SukoonPlusService.search,
    );
  }
}

/// حقل بحث سكون — debounced Sukoon search field (petal, RTL first).
class SukoonPlusSearchField extends StatefulWidget {
  const SukoonPlusSearchField({
    super.key,
    required this.onQuery,
    this.hint = 'ابحث بهدوء…',
    this.debounce = const Duration(milliseconds: 280),
    this.autofocus = false,
    this.initialQuery = '',
  });

  final ValueChanged<String> onQuery;
  final String hint;
  final Duration debounce;
  final bool autofocus;
  final String initialQuery;

  @override
  State<SukoonPlusSearchField> createState() => _SukoonPlusSearchFieldState();
}

class _SukoonPlusSearchFieldState extends State<SukoonPlusSearchField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialQuery,
  );
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _changed(String value) {
    _timer?.cancel();
    _timer = Timer(widget.debounce, () => widget.onQuery(value.trim()));
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    return TextField(
      controller: _controller,
      autofocus: widget.autofocus,
      textInputAction: TextInputAction.search,
      onChanged: _changed,
      onSubmitted: (String v) {
        _timer?.cancel();
        widget.onQuery(v.trim());
      },
      decoration: InputDecoration(
        hintText: widget.hint,
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.close_rounded),
                tooltip: 'مسح',
                onPressed: () {
                  _controller.clear();
                  _changed('');
                },
              ),
        filled: true,
        fillColor: colors.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(SukoonRadius.pill),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: SukoonSpacing.md,
          vertical: SukoonSpacing.sm,
        ),
      ),
    );
  }
}

/// قائمة نتائج بحث سكون — results list with calm empty/error states.
///
/// Owns the query lifecycle: rebuild with a new [query] and it
/// re-searches (stale responses are dropped).
class SukoonSearchResults extends StatefulWidget {
  const SukoonSearchResults({
    super.key,
    required this.search,
    required this.query,
    this.onHitTap,
    this.emptyLabel = 'لا نتائج بهدوء — جرّب كلمة تانية.',
    this.hitsPerPage = 20,
  });

  final SukoonSearch search;
  final String query;
  final ValueChanged<SukoonSearchHit>? onHitTap;
  final String emptyLabel;
  final int hitsPerPage;

  @override
  State<SukoonSearchResults> createState() => _SukoonSearchResultsState();
}

class _SukoonSearchResultsState extends State<SukoonSearchResults> {
  SukoonSearchPage? _page;
  Object? _error;
  bool _loading = true;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_run());
  }

  @override
  void didUpdateWidget(SukoonSearchResults oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.query != widget.query || oldWidget.search != widget.search) {
      unawaited(_run());
    }
  }

  Future<void> _run() async {
    final int gen = ++_generation;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final SukoonSearchPage page = await widget.search.search(
        widget.query,
        hitsPerPage: widget.hitsPerPage,
      );
      if (!mounted || gen != _generation) return;
      setState(() {
        _page = page;
        _loading = false;
      });
    } catch (e) {
      if (!mounted || gen != _generation) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    if (_loading && _page == null) {
      return const Padding(
        padding: EdgeInsets.all(SukoonSpacing.xl),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      final String message = _error is SukoonPlusException
          ? (_error! as SukoonPlusException).messageAr
          : sukoonPlusArabicError(message: '$_error');
      return Padding(
        padding: const EdgeInsets.all(SukoonSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.search_off_rounded, color: colors.error, size: 32),
            const SizedBox(height: SukoonSpacing.sm),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: SukoonSpacing.md),
            FilledButton.tonalIcon(
              onPressed: () => unawaited(_run()),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('حاول مرة أخرى'),
            ),
          ],
        ),
      );
    }
    final SukoonSearchPage page = _page!;
    if (page.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(SukoonSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const SukoonSeedDot(size: 10),
            const SizedBox(height: SukoonSpacing.sm),
            Text(widget.emptyLabel, textAlign: TextAlign.center),
          ],
        ),
      );
    }
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: page.hits.length,
      separatorBuilder: (_, _) => const SizedBox(height: SukoonSpacing.xs),
      itemBuilder: (BuildContext context, int i) {
        final SukoonSearchHit hit = page.hits[i];
        return Material(
          color: colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(SukoonRadius.md),
          child: ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(SukoonRadius.md),
            ),
            leading: Container(
              width: 44,
              height: 44,
              decoration: ShapeDecoration(
                color: colors.primaryContainer,
                shape: const SukoonPetalBorder(radius: 16, seedRadius: 7),
              ),
              child: Icon(
                Icons.spa_rounded,
                color: colors.onPrimaryContainer,
                size: 20,
              ),
            ),
            title: Text(hit.title),
            subtitle: hit.subtitle == null ? null : Text(hit.subtitle!),
            trailing: const Icon(Icons.chevron_left_rounded),
            onTap: widget.onHitTap == null ? null : () => widget.onHitTap!(hit),
          ),
        );
      },
    );
  }
}
