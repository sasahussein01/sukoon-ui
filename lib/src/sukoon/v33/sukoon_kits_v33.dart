// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v33 — interactive news / sports / real-estate kits
/// as working ledgers, plus the complete kit map.
///
/// v30 made health / travel / food working kits, v31 did the
/// same for education / finance / productivity, and v32 for
/// social / commerce / media: a pure-Dart state class with JSON,
/// a [ChangeNotifier] controller that owns the mutations, and
/// one ledger widget whose taps drive the controller. v33
/// applies the same depth to the last three everyday domains,
/// which completes the twelve-kit set:
///
///  * News ([SukoonNewsStateV33]): articles and categories whose
///    read / save / bookmark counts are derived (a recorded base
///    plus exactly what *you* did), reading progress in whole
///    words and exact permille, an ordered digest queue with a
///    remaining-minutes total, and source-trust labels that say
///    honestly what they are — a declaration about the source,
///    never a guarantee that a story is true.
///  * Sports ([SukoonSportsStateV33]): match scores derived
///    from the events ledger (goals, penalties and own goals are
///    events; the score is counted, never typed), standings
///    points and goal difference computed from finished matches
///    only, a live minute that advances by hand, scorers counted
///    from goal events, and follow-a-team edges.
///  * Real estate ([SukoonRealEstateStateV33]): listings priced
///    in exact integer piastres through [SukoonMoneyV33],
///    price-per-metre with its remainder stated so the identity
///    holds to the piastre, a mortgage whose monthly payment is
///    found by integer binary search over an exact amortisation
///    schedule (no doubles near money), favourites, a compare
///    tray capped by name, and filters with derived counts.
///
/// [SukoonKitMapV33] lists all twelve kits (v30–v33) with their
/// version, widget / state / controller class names, and the
/// app template that covers each domain where one honestly
/// exists (finance and productivity have no template yet, and
/// the map says so instead of borrowing a name).
///
/// Identity unchanged: calm solid surfaces; glass functional
/// only (the black island pill here; dock/sheets/media surfaces
/// in the full library); one sage accent with the gold seed as a
/// micro-accent shape; no glow, blobs, gradient headlines, emoji
/// icons, cards in cards, or identical trios; Arabic RTL first,
/// body line-height 1.8, no letter-spacing on Arabic, spacing
/// on the 4px grid. Each state exposes `auditInput` so
/// `SukoonSlopAudit.check` can re-verify the composition in code.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../v26/sukoon_anti_slop_v26.dart';
import '../v28/sukoon_legacy_subscreens_v28.dart';
import '../v32/sukoon_kits_v32.dart';

/// Version stamp for v33 kits.
const String sukoonKitsV33Version = '33.0.0';

/// Exact money for v33: the v30 integer-minor-unit type (through
/// the v31/v32 aliases), so v33 code reads in its own version.
/// All arithmetic stays integer; a listing price is piastres.
typedef SukoonMoneyV33 = SukoonMoneyV32;

/// Arabic-Indic digits (٠١٢٣) for any value's string form.
String sukoonArabicDigitsV33(Object input) => sukoonArabicDigitsV32(input);

/// Grouped integer with Arabic thousands separator: «١٬٢٣٤٬٥٦٧».
String sukoonFormatIntArV33(int value) => sukoonFormatIntArV32(value);

/// Basis points as a percentage: 1400 → «١٤٪», 6250 → «٦٢٫٥٪».
String sukoonFormatBasisPointsArV33(int basisPoints) =>
    sukoonFormatBasisPointsArV32(basisPoints);

/// Permille as a percentage: 666 → «٦٦٫٦٪», 600 → «٦٠٪».
String sukoonFormatPermilleArV33(int permille) =>
    sukoonFormatPermilleArV32(permille);

/// Exact permille of [part] over [whole]: floor, 0 when [whole]
/// is not positive. 2 of 3 is 666‰, never a flattering 667.
int sukoonPermilleV33(int part, int whole) => sukoonPermilleV32(part, whole);

/// Largest-remainder basis-point shares summing to exactly 10000
/// whenever the total weight is positive.
List<int> sukoonBasisPointSharesV33(List<int> weights) =>
    sukoonBasisPointSharesV32(weights);

/// Minutes as «١ س ٢٥ د»; whole hours stay whole («٢ س»).
String sukoonFormatMinutesArV33(int minutes) =>
    sukoonFormatMinutesArV32(minutes);

/// «منذ ٥ دقائق» style age, from whole minutes.
String sukoonFormatAgeArV33(int minutesAgo) => sukoonFormatAgeArV32(minutesAgo);

/// Signed goal difference: 2 → «+٢», -1 → «−١», 0 → «٠».
String sukoonFormatSignedArV33(int value) {
  if (value > 0) return '+${sukoonFormatIntArV33(value)}';
  if (value < 0) return '−${sukoonFormatIntArV33(-value)}';
  return sukoonFormatIntArV33(0);
}

/// Ceiling division for non-negative [a] and positive [b]:
/// reading minutes round up, never down to a flattering zero.
int sukoonCeilDivV33(int a, int b) {
  if (b <= 0) throw ArgumentError.value(b, 'b', 'must be positive');
  if (a <= 0) return 0;
  return (a + b - 1) ~/ b;
}

/// The three v33 kits — the last three of the twelve.
enum SukoonKitKindV33 { news, sports, realEstate }

extension SukoonKitKindV33X on SukoonKitKindV33 {
  String get labelAr => switch (this) {
    SukoonKitKindV33.news => 'الأخبار',
    SukoonKitKindV33.sports => 'الرياضة',
    SukoonKitKindV33.realEstate => 'العقارات',
  };

  String get noteAr => switch (this) {
    SukoonKitKindV33.news => 'مقالات وتصنيفات وتقدم قراءة وملخص ومصادر معلنة',
    SukoonKitKindV33.sports => 'نتائج من أحداثها وجدول محسوب ودقيقة حية',
    SukoonKitKindV33.realEstate =>
      'إعلانات بالقرش وسعر متر وتمويل بأعداد صحيحة',
  };
}

/// Shared audit description for the three kit ledgers, same
/// geometry as v28–v32: varied 4px-grid spacing, one hero tile
/// (no equal siblings), two radii, the full type scale, nothing
/// centred, zero decorative glass — the island pill is the one
/// functional-glass surface — one accent, flat nesting, body
/// line-height 1.8, tap targets ≥ 48.
SukoonSlopAuditInput sukoonKitAuditInputV33(List<String> copyLines) =>
    SukoonSlopAuditInput(
      copyLines: copyLines,
      spacings: const <double>[20, 24, 12, 28, 8, 20],
      cardHeights: const <double>[152],
      radii: const <double>[30, 20],
      typeSizes: SukoonTypeScaleV26.sizes,
      centeredBlocks: 0,
      totalBlocks: 6,
      functionalGlassCount: 1,
      minTapTarget: 48,
    );

bool _listEq<T>(List<T> a, List<T> b) =>
    a.length == b.length &&
    <bool>[for (int i = 0; i < a.length; i++) a[i] == b[i]]
        .every((bool e) => e);

bool _mapEq<K, V>(Map<K, V> a, Map<K, V> b) =>
    a.length == b.length &&
    a.entries.every((MapEntry<K, V> e) => b[e.key] == e.value);

List<Object?> _jsonList<T>(List<T> items, Map<String, Object?> Function(T) f) =>
    <Object?>[for (final T i in items) f(i)];

List<T> _fromJsonList<T>(Object? raw, T Function(Map<String, Object?>) f) =>
    <T>[
      for (final Object? e in (raw as List<Object?>?) ?? const <Object?>[])
        f((e! as Map<Object?, Object?>).cast<String, Object?>()),
    ];

Set<String> _stringSet(Object? raw) => <String>{
  for (final Object? e in (raw as List<Object?>?) ?? const <Object?>[])
    e! as String,
};

List<String> _stringList(Object? raw) => <String>[
  for (final Object? e in (raw as List<Object?>?) ?? const <Object?>[])
    e! as String,
];

Map<String, int> _intMap(Object? raw) => <String, int>{
  for (final MapEntry<Object?, Object?> e
      in ((raw as Map<Object?, Object?>?) ?? const <Object?, Object?>{})
          .entries)
    e.key! as String: (e.value! as num).toInt(),
};

// ---------------------------------------------------------------------------
// News — articles/categories, read/save/bookmark derived, digest, trust labels
// ---------------------------------------------------------------------------

/// Article categories. The category count shown anywhere is the
/// number of articles in it — counted, never stored.
enum SukoonNewsCategoryV33 {
  local,
  economy,
  culture,
  technology,
  health,
  world,
}

extension SukoonNewsCategoryV33X on SukoonNewsCategoryV33 {
  String get labelAr => switch (this) {
    SukoonNewsCategoryV33.local => 'محلي',
    SukoonNewsCategoryV33.economy => 'اقتصاد',
    SukoonNewsCategoryV33.culture => 'ثقافة',
    SukoonNewsCategoryV33.technology => 'تقنية',
    SukoonNewsCategoryV33.health => 'صحة',
    SukoonNewsCategoryV33.world => 'عالم',
  };
}

/// What is declared about a source. This labels the *source*,
/// not the truth of any one story: an official source can still
/// be wrong, and an unverified one is labelled so you check it
/// before relying on it. The UI always shows the label.
enum SukoonSourceTrustV33 { official, established, community, unverified }

extension SukoonSourceTrustV33X on SukoonSourceTrustV33 {
  String get labelAr => switch (this) {
    SukoonSourceTrustV33.official => 'مصدر رسمي معلن',
    SukoonSourceTrustV33.established => 'جهة نشر معروفة',
    SukoonSourceTrustV33.community => 'مساهمة مجتمعية — اتأكد قبل ما تنقل',
    SukoonSourceTrustV33.unverified => 'غير مؤكد — ما تعتمدش عليه لوحده',
  };

  /// Why the label exists, said plainly next to it.
  String get noteAr => switch (this) {
    SukoonSourceTrustV33.official =>
      'الجهة معلنة باسمها ومسؤولة عن كلامها، وده مش ضمان إن الخبر صح.',
    SukoonSourceTrustV33.established =>
      'ناشر معروف بسجل سابق، ولسه الخبر الواحد ممكن يغلط.',
    SukoonSourceTrustV33.community =>
      'ناس من المجتمع كاتبينه، فاقرأه كشهادة مش كتقرير مؤكد.',
    SukoonSourceTrustV33.unverified =>
      'مفيش تأكيد لحد دلوقتي — استنى مصدر تاني يقول نفس الكلام.',
  };

  /// Ordering strength, strongest declaration first.
  int get rank => switch (this) {
    SukoonSourceTrustV33.official => 3,
    SukoonSourceTrustV33.established => 2,
    SukoonSourceTrustV33.community => 1,
    SukoonSourceTrustV33.unverified => 0,
  };
}

/// One news source. [baseFollowers] is the count recorded before
/// *your* follow edge; the state adds exactly one on top.
@immutable
class SukoonNewsSourceV33 {
  const SukoonNewsSourceV33({
    required this.id,
    required this.nameAr,
    required this.trust,
    this.baseFollowers = 0,
  });

  final String id;
  final String nameAr;
  final SukoonSourceTrustV33 trust;
  final int baseFollowers;

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'nameAr': nameAr,
    'trust': trust.name,
    'baseFollowers': baseFollowers,
  };

  factory SukoonNewsSourceV33.fromJson(Map<String, Object?> json) =>
      SukoonNewsSourceV33(
        id: json['id']! as String,
        nameAr: json['nameAr']! as String,
        trust: SukoonSourceTrustV33.values.byName(json['trust']! as String),
        baseFollowers: (json['baseFollowers'] as num?)?.toInt() ?? 0,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonNewsSourceV33 &&
      other.id == id &&
      other.nameAr == nameAr &&
      other.trust == trust &&
      other.baseFollowers == baseFollowers;

  @override
  int get hashCode => Object.hash(id, nameAr, trust, baseFollowers);
}

/// One article. [wordCount] is its recorded length in whole
/// words — reading progress is measured against it in words and
/// exact permille. [baseReads] / [baseSaves] are the counts
/// before your own read/save; the state derives the shown count.
@immutable
class SukoonArticleV33 {
  const SukoonArticleV33({
    required this.id,
    required this.sourceId,
    required this.category,
    required this.titleAr,
    required this.summaryAr,
    required this.wordCount,
    required this.minutesAgo,
    this.baseReads = 0,
    this.baseSaves = 0,
  });

  /// Words per minute assumed for reading-time estimates.
  static const int wordsPerMinute = 180;

  final String id;
  final String sourceId;
  final SukoonNewsCategoryV33 category;
  final String titleAr;
  final String summaryAr;
  final int wordCount;
  final int minutesAgo;
  final int baseReads;
  final int baseSaves;

  /// Whole reading minutes, rounded up: ٧٢٠ كلمة = ٤ دقائق.
  int get readingMinutes => sukoonCeilDivV33(wordCount, wordsPerMinute);

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'sourceId': sourceId,
    'category': category.name,
    'titleAr': titleAr,
    'summaryAr': summaryAr,
    'wordCount': wordCount,
    'minutesAgo': minutesAgo,
    'baseReads': baseReads,
    'baseSaves': baseSaves,
  };

  factory SukoonArticleV33.fromJson(Map<String, Object?> json) =>
      SukoonArticleV33(
        id: json['id']! as String,
        sourceId: json['sourceId']! as String,
        category: SukoonNewsCategoryV33.values.byName(
          json['category']! as String,
        ),
        titleAr: json['titleAr']! as String,
        summaryAr: json['summaryAr']! as String,
        wordCount: (json['wordCount']! as num).toInt(),
        minutesAgo: (json['minutesAgo']! as num).toInt(),
        baseReads: (json['baseReads'] as num?)?.toInt() ?? 0,
        baseSaves: (json['baseSaves'] as num?)?.toInt() ?? 0,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonArticleV33 &&
      other.id == id &&
      other.sourceId == sourceId &&
      other.category == category &&
      other.titleAr == titleAr &&
      other.summaryAr == summaryAr &&
      other.wordCount == wordCount &&
      other.minutesAgo == minutesAgo &&
      other.baseReads == baseReads &&
      other.baseSaves == baseSaves;

  @override
  int get hashCode => Object.hash(
    id,
    sourceId,
    category,
    titleAr,
    summaryAr,
    wordCount,
    minutesAgo,
    baseReads,
    baseSaves,
  );
}

/// Why adding to the digest queue did or did not happen. Named
/// results, so the UI says the exact reason.
enum SukoonDigestResultV33 { added, alreadyQueued, queueFull, unknownArticle }

extension SukoonDigestResultV33X on SukoonDigestResultV33 {
  String get labelAr => switch (this) {
    SukoonDigestResultV33.added => 'اتضاف للملخص',
    SukoonDigestResultV33.alreadyQueued => 'موجود في الملخص أصلًا',
    SukoonDigestResultV33.queueFull => 'الملخص مليان — خلّص واحد الأول',
    SukoonDigestResultV33.unknownArticle => 'المقال مش موجود في السجل',
  };
}

/// Immutable news state: sources, articles, and *your* edges
/// (followed sources, saved, bookmarked), your reading progress
/// in whole words per article, the selected category filter, and
/// the ordered digest queue. Every figure shown — reads, saves,
/// category sizes, progress, digest minutes — is computed here.
@immutable
class SukoonNewsStateV33 {
  SukoonNewsStateV33({
    required List<SukoonNewsSourceV33> sources,
    required List<SukoonArticleV33> articles,
    Set<String> followedSourceIds = const <String>{},
    Set<String> savedIds = const <String>{},
    Set<String> bookmarkedIds = const <String>{},
    Map<String, int> readWordsById = const <String, int>{},
    List<String> digestQueueIds = const <String>[],
    this.selectedCategory,
    this.maxDigestSize = 5,
  }) : sources = List<SukoonNewsSourceV33>.unmodifiable(sources),
       articles = List<SukoonArticleV33>.unmodifiable(articles),
       followedSourceIds = Set<String>.unmodifiable(followedSourceIds),
       savedIds = Set<String>.unmodifiable(savedIds),
       bookmarkedIds = Set<String>.unmodifiable(bookmarkedIds),
       readWordsById = Map<String, int>.unmodifiable(readWordsById),
       digestQueueIds = List<String>.unmodifiable(digestQueueIds) {
    if (maxDigestSize <= 0) {
      throw ArgumentError.value(maxDigestSize, 'maxDigestSize', 'must be ≥ 1');
    }
    final Set<String> sourceIds = <String>{};
    for (final SukoonNewsSourceV33 s in sources) {
      if (!sourceIds.add(s.id)) {
        throw ArgumentError('duplicate source ${s.id}');
      }
      if (s.baseFollowers < 0) {
        throw ArgumentError('source ${s.id}: negative followers');
      }
    }
    final Set<String> articleIds = <String>{};
    for (final SukoonArticleV33 a in articles) {
      if (!articleIds.add(a.id)) {
        throw ArgumentError('duplicate article ${a.id}');
      }
      if (!sourceIds.contains(a.sourceId)) {
        throw ArgumentError('article ${a.id}: unknown source ${a.sourceId}');
      }
      if (a.wordCount <= 0 || a.minutesAgo < 0) {
        throw ArgumentError('article ${a.id}: bad length/age');
      }
      if (a.baseReads < 0 || a.baseSaves < 0) {
        throw ArgumentError('article ${a.id}: negative base count');
      }
    }
    for (final String id in <String>[
      ...savedIds,
      ...bookmarkedIds,
      ...digestQueueIds,
    ]) {
      if (!articleIds.contains(id)) {
        throw ArgumentError('unknown article edge $id');
      }
    }
    for (final String id in followedSourceIds) {
      if (!sourceIds.contains(id)) {
        throw ArgumentError('unknown followed source $id');
      }
    }
    if (digestQueueIds.toSet().length != digestQueueIds.length) {
      throw ArgumentError('digest queue has duplicates');
    }
    if (digestQueueIds.length > maxDigestSize) {
      throw ArgumentError('digest queue longer than $maxDigestSize');
    }
    for (final MapEntry<String, int> e in readWordsById.entries) {
      final SukoonArticleV33? a = articleById(e.key);
      if (a == null) throw ArgumentError('progress for unknown ${e.key}');
      if (e.value < 0 || e.value > a.wordCount) {
        throw ArgumentError(
          'progress ${e.value} outside 0..${a.wordCount} for ${e.key}',
        );
      }
    }
  }

  final List<SukoonNewsSourceV33> sources;
  final List<SukoonArticleV33> articles;
  final Set<String> followedSourceIds;

  /// Articles you saved to read later (حفظ).
  final Set<String> savedIds;

  /// Articles you marked as favourites (علامة مفضلة) — a
  /// separate edge from saving, counted separately.
  final Set<String> bookmarkedIds;

  /// Whole words you have read per article id. Absent means ٠.
  final Map<String, int> readWordsById;

  /// The digest queue, in the order you will read it.
  final List<String> digestQueueIds;

  /// Category filter; null shows every category.
  final SukoonNewsCategoryV33? selectedCategory;
  final int maxDigestSize;

  SukoonNewsSourceV33? sourceById(String id) {
    for (final SukoonNewsSourceV33 s in sources) {
      if (s.id == id) return s;
    }
    return null;
  }

  SukoonArticleV33? articleById(String id) {
    for (final SukoonArticleV33 a in articles) {
      if (a.id == id) return a;
    }
    return null;
  }

  bool isFollowingSource(String sourceId) =>
      followedSourceIds.contains(sourceId);
  bool isSaved(String articleId) => savedIds.contains(articleId);
  bool isBookmarked(String articleId) => bookmarkedIds.contains(articleId);
  bool isInDigest(String articleId) => digestQueueIds.contains(articleId);

  /// Followers of a source: recorded base plus your edge.
  int followersOfSource(String sourceId) {
    final SukoonNewsSourceV33? s = sourceById(sourceId);
    if (s == null) return 0;
    return s.baseFollowers + (isFollowingSource(sourceId) ? 1 : 0);
  }

  // Reading progress -------------------------------------------------------
  int readWordsOf(String articleId) => readWordsById[articleId] ?? 0;

  bool isStarted(String articleId) => readWordsOf(articleId) > 0;

  bool isFinished(String articleId) {
    final SukoonArticleV33? a = articleById(articleId);
    return a != null && readWordsOf(articleId) >= a.wordCount;
  }

  /// Progress in exact permille: ٢٧٠ من ٥٤٠ كلمة = ٥٠٠‰.
  int progressPermilleOf(String articleId) {
    final SukoonArticleV33? a = articleById(articleId);
    if (a == null) return 0;
    return sukoonPermilleV33(readWordsOf(articleId), a.wordCount);
  }

  int remainingWordsOf(String articleId) {
    final SukoonArticleV33? a = articleById(articleId);
    if (a == null) return 0;
    return math.max(0, a.wordCount - readWordsOf(articleId));
  }

  /// Minutes still to read, rounded up from remaining words.
  int remainingMinutesOf(String articleId) => sukoonCeilDivV33(
    remainingWordsOf(articleId),
    SukoonArticleV33.wordsPerMinute,
  );

  /// Shown read count: base plus your finished read, exactly one.
  int readsOf(SukoonArticleV33 article) =>
      article.baseReads + (isFinished(article.id) ? 1 : 0);

  /// Shown save count: base plus your save, exactly one.
  int savesOf(SukoonArticleV33 article) =>
      article.baseSaves + (isSaved(article.id) ? 1 : 0);

  int get finishedCount =>
      articles.where((SukoonArticleV33 a) => isFinished(a.id)).length;
  int get startedCount => articles
      .where((SukoonArticleV33 a) => isStarted(a.id) && !isFinished(a.id))
      .length;
  int get unreadCount =>
      articles.where((SukoonArticleV33 a) => !isStarted(a.id)).length;

  int get totalWords =>
      articles.fold<int>(0, (int s, SukoonArticleV33 a) => s + a.wordCount);
  int get totalReadWords => articles.fold<int>(
    0,
    (int s, SukoonArticleV33 a) => s + readWordsOf(a.id),
  );

  /// Overall reading progress across the ledger, exact permille.
  int get overallProgressPermille =>
      sukoonPermilleV33(totalReadWords, totalWords);

  int get savedCount => savedIds.length;
  int get bookmarkedCount => bookmarkedIds.length;

  /// Share of the ledger you saved, exact permille.
  int get savedPermille => sukoonPermilleV33(savedCount, articles.length);

  // Categories -------------------------------------------------------------
  List<SukoonArticleV33> articlesIn(SukoonNewsCategoryV33 category) =>
      <SukoonArticleV33>[
        for (final SukoonArticleV33 a in articles)
          if (a.category == category) a,
      ];

  int countIn(SukoonNewsCategoryV33 category) => articlesIn(category).length;

  int unreadIn(SukoonNewsCategoryV33 category) =>
      articlesIn(category)
          .where((SukoonArticleV33 a) => !isFinished(a.id))
          .length;

  /// Articles the filter shows, newest first.
  List<SukoonArticleV33> get visibleArticles {
    final List<SukoonArticleV33> shown =
        <SukoonArticleV33>[
          for (final SukoonArticleV33 a in articles)
            if (selectedCategory == null || a.category == selectedCategory) a,
        ]..sort(
          (SukoonArticleV33 a, SukoonArticleV33 b) =>
              a.minutesAgo.compareTo(b.minutesAgo),
        );
    return List<SukoonArticleV33>.unmodifiable(shown);
  }

  List<SukoonArticleV33> get savedArticles => <SukoonArticleV33>[
    for (final SukoonArticleV33 a in articles)
      if (isSaved(a.id)) a,
  ];

  List<SukoonArticleV33> get bookmarkedArticles => <SukoonArticleV33>[
    for (final SukoonArticleV33 a in articles)
      if (isBookmarked(a.id)) a,
  ];

  /// Most-read article by derived read count (ties: newest).
  SukoonArticleV33? get mostRead {
    SukoonArticleV33? best;
    for (final SukoonArticleV33 a in articles) {
      if (best == null ||
          readsOf(a) > readsOf(best) ||
          (readsOf(a) == readsOf(best) && a.minutesAgo < best.minutesAgo)) {
        best = a;
      }
    }
    return best;
  }

  // Trust, counted honestly -------------------------------------------------
  int countByTrust(SukoonSourceTrustV33 trust) => articles
      .where((SukoonArticleV33 a) => sourceById(a.sourceId)!.trust == trust)
      .length;

  /// Articles from official or established sources, as permille.
  /// A label share, not a truth score — named as such.
  int get labelledSourcePermille => sukoonPermilleV33(
    countByTrust(SukoonSourceTrustV33.official) +
        countByTrust(SukoonSourceTrustV33.established),
    articles.length,
  );

  // Digest ------------------------------------------------------------------
  List<SukoonArticleV33> get digestArticles => <SukoonArticleV33>[
    for (final String id in digestQueueIds) articleById(id)!,
  ];

  SukoonArticleV33? get nextDigestArticle =>
      digestQueueIds.isEmpty ? null : articleById(digestQueueIds.first);

  /// Full reading minutes of the queued articles.
  int get digestTotalMinutes => digestArticles.fold<int>(
    0,
    (int s, SukoonArticleV33 a) => s + a.readingMinutes,
  );

  /// Minutes still unread inside the queue.
  int get digestRemainingMinutes => digestQueueIds.fold<int>(
    0,
    (int s, String id) => s + remainingMinutesOf(id),
  );

  bool get digestIsFull => digestQueueIds.length >= maxDigestSize;

  SukoonNewsStateV33 copyWith({
    Set<String>? followedSourceIds,
    Set<String>? savedIds,
    Set<String>? bookmarkedIds,
    Map<String, int>? readWordsById,
    List<String>? digestQueueIds,
    SukoonNewsCategoryV33? selectedCategory,
    bool clearCategory = false,
  }) => SukoonNewsStateV33(
    sources: sources,
    articles: articles,
    followedSourceIds: followedSourceIds ?? this.followedSourceIds,
    savedIds: savedIds ?? this.savedIds,
    bookmarkedIds: bookmarkedIds ?? this.bookmarkedIds,
    readWordsById: readWordsById ?? this.readWordsById,
    digestQueueIds: digestQueueIds ?? this.digestQueueIds,
    selectedCategory: clearCategory
        ? null
        : (selectedCategory ?? this.selectedCategory),
    maxDigestSize: maxDigestSize,
  );

  List<String> get copyLines => <String>[
    'الأخبار · ${sukoonFormatIntArV33(articles.length)} مقالًا '
        'من ${sukoonFormatIntArV33(sources.length)} مصادر',
    'خلّصت ${sukoonFormatIntArV33(finishedCount)}، وبدأت '
        '${sukoonFormatIntArV33(startedCount)}، ولسه '
        '${sukoonFormatIntArV33(unreadCount)} ما اتفتحوش',
    'تقدم القراءة ${sukoonFormatIntArV33(totalReadWords)} من '
        '${sukoonFormatIntArV33(totalWords)} كلمة '
        '(${sukoonFormatPermilleArV33(overallProgressPermille)})',
    for (final SukoonNewsCategoryV33 c in SukoonNewsCategoryV33.values)
      if (countIn(c) > 0)
        '${c.labelAr}: ${sukoonFormatIntArV33(countIn(c))} مقالات، '
            'منهم ${sukoonFormatIntArV33(unreadIn(c))} لسه ما خلصوش',
    'محفوظ ${sukoonFormatIntArV33(savedCount)} وعلامة مفضلة على '
        '${sukoonFormatIntArV33(bookmarkedCount)}',
    'الملخص فيه ${sukoonFormatIntArV33(digestQueueIds.length)} '
        'مقالات، باقي منها '
        '${sukoonFormatMinutesArV33(digestRemainingMinutes)} قراءة',
    'مقالات من مصادر رسمية أو معروفة: '
        '${sukoonFormatPermilleArV33(labelledSourcePermille)} '
        'من السجل — ده وصف مصدر مش حكم على صحة الخبر',
  ];

  SukoonSlopAuditInput get auditInput => sukoonKitAuditInputV33(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'sources': _jsonList(sources, (SukoonNewsSourceV33 s) => s.toJson()),
    'articles': _jsonList(articles, (SukoonArticleV33 a) => a.toJson()),
    'followedSourceIds': followedSourceIds.toList()..sort(),
    'savedIds': savedIds.toList()..sort(),
    'bookmarkedIds': bookmarkedIds.toList()..sort(),
    'readWordsById': <String, Object?>{
      for (final String k in readWordsById.keys.toList()..sort())
        k: readWordsById[k],
    },
    'digestQueueIds': digestQueueIds,
    'selectedCategory': selectedCategory?.name,
    'maxDigestSize': maxDigestSize,
  };

  factory SukoonNewsStateV33.fromJson(Map<String, Object?> json) =>
      SukoonNewsStateV33(
        sources: _fromJsonList(json['sources'], SukoonNewsSourceV33.fromJson),
        articles: _fromJsonList(json['articles'], SukoonArticleV33.fromJson),
        followedSourceIds: _stringSet(json['followedSourceIds']),
        savedIds: _stringSet(json['savedIds']),
        bookmarkedIds: _stringSet(json['bookmarkedIds']),
        readWordsById: _intMap(json['readWordsById']),
        digestQueueIds: _stringList(json['digestQueueIds']),
        selectedCategory: json['selectedCategory'] == null
            ? null
            : SukoonNewsCategoryV33.values.byName(
                json['selectedCategory']! as String,
              ),
        maxDigestSize: (json['maxDigestSize'] as num?)?.toInt() ?? 5,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonNewsStateV33 &&
      _listEq(other.sources, sources) &&
      _listEq(other.articles, articles) &&
      _mapEq(other.readWordsById, readWordsById) &&
      _listEq(other.digestQueueIds, digestQueueIds) &&
      other.selectedCategory == selectedCategory &&
      other.maxDigestSize == maxDigestSize;

  @override
  int get hashCode => Object.hash(
    Object.hashAll(sources),
    Object.hashAll(articles),
    Object.hashAll(digestQueueIds),
    selectedCategory,
    maxDigestSize,
  );
}

/// Deterministic sample: ٨ مقالات من ٥ مصادر، خلّصت اتنين
/// وبدأت واحد في نصه، والملخص فيه ثلاثة. Sample data, labelled
/// as such in the demo; source names are illustrative.
SukoonNewsStateV33 sukoonNewsSampleV33() => SukoonNewsStateV33(
  sources: const <SukoonNewsSourceV33>[
    SukoonNewsSourceV33(
      id: 'wire',
      nameAr: 'وكالة النيل للأنباء',
      trust: SukoonSourceTrustV33.official,
      baseFollowers: 48200,
    ),
    SukoonNewsSourceV33(
      id: 'paper',
      nameAr: 'جريدة الحي',
      trust: SukoonSourceTrustV33.established,
      baseFollowers: 23150,
    ),
    SukoonNewsSourceV33(
      id: 'lab',
      nameAr: 'مختبر التقنية',
      trust: SukoonSourceTrustV33.established,
      baseFollowers: 9875,
    ),
    SukoonNewsSourceV33(
      id: 'voice',
      nameAr: 'صوت الشارع',
      trust: SukoonSourceTrustV33.community,
      baseFollowers: 6400,
    ),
    SukoonNewsSourceV33(
      id: 'flash',
      nameAr: 'برق الأخبار',
      trust: SukoonSourceTrustV33.unverified,
      baseFollowers: 980,
    ),
  ],
  articles: const <SukoonArticleV33>[
    SukoonArticleV33(
      id: 'a1',
      sourceId: 'wire',
      category: SukoonNewsCategoryV33.local,
      titleAr: 'افتتاح محطة مترو جديدة في شرق القاهرة',
      summaryAr: 'المحطة بتخدم ثلاث أحياء، والتشغيل التجريبي بدأ النهارده.',
      wordCount: 720,
      minutesAgo: 35,
      baseReads: 12400,
      baseSaves: 860,
    ),
    SukoonArticleV33(
      id: 'a2',
      sourceId: 'paper',
      category: SukoonNewsCategoryV33.economy,
      titleAr: 'أسعار الخضار في السوق: إيه اللي نزل وإيه اللي ثبت',
      summaryAr: 'جولة في ثلاثة أسواق ومقارنة بأسعار الشهر اللي فات.',
      wordCount: 1080,
      minutesAgo: 95,
      baseReads: 8300,
      baseSaves: 512,
    ),
    SukoonArticleV33(
      id: 'a3',
      sourceId: 'lab',
      category: SukoonNewsCategoryV33.technology,
      titleAr: 'بطارية الهاتف بتخلص بسرعة؟ الأسباب بالأرقام',
      summaryAr: 'قياس استهلاك التطبيقات الشائعة على ثلاث أجهزة مختلفة.',
      wordCount: 540,
      minutesAgo: 140,
      baseReads: 4100,
      baseSaves: 390,
    ),
    SukoonArticleV33(
      id: 'a4',
      sourceId: 'paper',
      category: SukoonNewsCategoryV33.culture,
      titleAr: 'مكتبة الحي بترجع تفتح أبوابها بعد الترميم',
      summaryAr: 'قاعة قراءة جديدة ومواعيد مسائية لطلاب المدارس.',
      wordCount: 900,
      minutesAgo: 320,
      baseReads: 2600,
      baseSaves: 275,
    ),
    SukoonArticleV33(
      id: 'a5',
      sourceId: 'wire',
      category: SukoonNewsCategoryV33.health,
      titleAr: 'حملة تطعيم موسعة في الوحدات الصحية هذا الأسبوع',
      summaryAr: 'المواعيد والأماكن والفئات المستهدفة بالتفصيل.',
      wordCount: 630,
      minutesAgo: 480,
      baseReads: 5900,
      baseSaves: 441,
    ),
    SukoonArticleV33(
      id: 'a6',
      sourceId: 'flash',
      category: SukoonNewsCategoryV33.world,
      titleAr: 'خبر عاجل متداول عن اتفاق تجاري جديد',
      summaryAr: 'التفاصيل لسه مش مؤكدة من أي جهة رسمية لحد دلوقتي.',
      wordCount: 360,
      minutesAgo: 20,
      baseReads: 15000,
      baseSaves: 120,
    ),
    SukoonArticleV33(
      id: 'a7',
      sourceId: 'lab',
      category: SukoonNewsCategoryV33.economy,
      titleAr: 'الدفع بالهاتف في المواصلات: تجربة أسبوع كامل',
      summaryAr: 'سرعة البوابات وأعطال الشبكة وتكلفة الرحلة الواحدة.',
      wordCount: 810,
      minutesAgo: 700,
      baseReads: 1900,
      baseSaves: 98,
    ),
    SukoonArticleV33(
      id: 'a8',
      sourceId: 'voice',
      category: SukoonNewsCategoryV33.local,
      titleAr: 'أهالي الشارع بيصلحوا الرصيف بنفسهم',
      summaryAr: 'شهادات من السكان وصور قبل وبعد من تصويرهم.',
      wordCount: 450,
      minutesAgo: 55,
      baseReads: 3300,
      baseSaves: 210,
    ),
  ],
  followedSourceIds: const <String>{'wire', 'paper'},
  savedIds: const <String>{'a3', 'a4'},
  bookmarkedIds: const <String>{'a2'},
  readWordsById: const <String, int>{'a2': 1080, 'a3': 270, 'a5': 630},
  digestQueueIds: const <String>['a1', 'a3', 'a6'],
);

/// Owns the news mutations. Refusals are values (false or a
/// named [SukoonDigestResultV33]), never silent no-ops.
class SukoonNewsControllerV33 extends ChangeNotifier {
  SukoonNewsControllerV33([SukoonNewsStateV33? initial])
    : _state = initial ?? sukoonNewsSampleV33();

  SukoonNewsStateV33 _state;
  SukoonNewsStateV33 get state => _state;

  void _replace(SukoonNewsStateV33 next) {
    _state = next;
    notifyListeners();
  }

  bool toggleFollowSource(String sourceId) {
    if (_state.sourceById(sourceId) == null) return false;
    final Set<String> next = <String>{..._state.followedSourceIds};
    if (!next.remove(sourceId)) next.add(sourceId);
    _replace(_state.copyWith(followedSourceIds: next));
    return true;
  }

  bool toggleSave(String articleId) {
    if (_state.articleById(articleId) == null) return false;
    final Set<String> next = <String>{..._state.savedIds};
    if (!next.remove(articleId)) next.add(articleId);
    _replace(_state.copyWith(savedIds: next));
    return true;
  }

  bool toggleBookmark(String articleId) {
    if (_state.articleById(articleId) == null) return false;
    final Set<String> next = <String>{..._state.bookmarkedIds};
    if (!next.remove(articleId)) next.add(articleId);
    _replace(_state.copyWith(bookmarkedIds: next));
    return true;
  }

  /// Advances reading by [words] whole words, clamped at the
  /// article's length. Refused (false) for an unknown article,
  /// a non-positive step, or an already-finished article — so
  /// progress can never pass ١٠٠٠‰ or re-count a finished read.
  bool advanceReading(String articleId, [int words = 180]) {
    final SukoonArticleV33? a = _state.articleById(articleId);
    if (a == null || words <= 0 || _state.isFinished(articleId)) return false;
    final int next = math.min(
      a.wordCount,
      _state.readWordsOf(articleId) + words,
    );
    _replace(
      _state.copyWith(
        readWordsById: <String, int>{..._state.readWordsById, articleId: next},
      ),
    );
    return true;
  }

  /// Marks an article fully read. The derived read count gains
  /// exactly one; calling it again is refused.
  bool markRead(String articleId) {
    final SukoonArticleV33? a = _state.articleById(articleId);
    if (a == null || _state.isFinished(articleId)) return false;
    _replace(
      _state.copyWith(
        readWordsById: <String, int>{
          ..._state.readWordsById,
          articleId: a.wordCount,
        },
      ),
    );
    return true;
  }

  /// Back to unread: progress removed, read count drops its one.
  bool resetProgress(String articleId) {
    if (!_state.isStarted(articleId)) return false;
    _replace(
      _state.copyWith(
        readWordsById: <String, int>{..._state.readWordsById}
          ..remove(articleId),
      ),
    );
    return true;
  }

  void selectCategory(SukoonNewsCategoryV33? category) {
    if (category == _state.selectedCategory) return;
    _replace(
      category == null
          ? _state.copyWith(clearCategory: true)
          : _state.copyWith(selectedCategory: category),
    );
  }

  /// Adds to the digest queue with a named result: a duplicate
  /// or a full queue is refused by name, never silently dropped.
  SukoonDigestResultV33 addToDigest(String articleId) {
    if (_state.articleById(articleId) == null) {
      return SukoonDigestResultV33.unknownArticle;
    }
    if (_state.isInDigest(articleId)) {
      return SukoonDigestResultV33.alreadyQueued;
    }
    if (_state.digestIsFull) return SukoonDigestResultV33.queueFull;
    _replace(
      _state.copyWith(
        digestQueueIds: <String>[..._state.digestQueueIds, articleId],
      ),
    );
    return SukoonDigestResultV33.added;
  }

  bool removeFromDigest(String articleId) {
    if (!_state.isInDigest(articleId)) return false;
    _replace(
      _state.copyWith(
        digestQueueIds: <String>[
          for (final String id in _state.digestQueueIds)
            if (id != articleId) id,
        ],
      ),
    );
    return true;
  }

  /// Moves a queued article by [delta] places (clamped to the
  /// queue). Returns false when it is not queued or already at
  /// the edge it would move past.
  bool moveInDigest(String articleId, int delta) {
    final List<String> queue = <String>[..._state.digestQueueIds];
    final int from = queue.indexOf(articleId);
    if (from < 0 || delta == 0) return false;
    final int to = (from + delta).clamp(0, queue.length - 1);
    if (to == from) return false;
    queue
      ..removeAt(from)
      ..insert(to, articleId);
    _replace(_state.copyWith(digestQueueIds: queue));
    return true;
  }

  /// Finishes the next digest article (marks it read and takes
  /// it off the queue). Returns its id, or null when empty.
  String? finishNextDigest() {
    final SukoonArticleV33? next = _state.nextDigestArticle;
    if (next == null) return null;
    _replace(
      _state.copyWith(
        readWordsById: <String, int>{
          ..._state.readWordsById,
          next.id: next.wordCount,
        },
        digestQueueIds: _state.digestQueueIds.sublist(1),
      ),
    );
    return next.id;
  }

  void clearDigest() {
    if (_state.digestQueueIds.isEmpty) return;
    _replace(_state.copyWith(digestQueueIds: const <String>[]));
  }

  void reset(SukoonNewsStateV33 next) => _replace(next);
}

// ---------------------------------------------------------------------------
// Sports — scores from the events ledger, standings computed, live minute
// ---------------------------------------------------------------------------

/// One team. [baseFollowers] is recorded before your follow
/// edge; the state adds exactly one when you follow.
@immutable
class SukoonTeamV33 {
  const SukoonTeamV33({
    required this.id,
    required this.nameAr,
    required this.shortAr,
    this.baseFollowers = 0,
  });

  final String id;
  final String nameAr;

  /// Short ledger name, e.g. «الأهلي» stays itself, «الاتحاد».
  final String shortAr;
  final int baseFollowers;

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'nameAr': nameAr,
    'shortAr': shortAr,
    'baseFollowers': baseFollowers,
  };

  factory SukoonTeamV33.fromJson(Map<String, Object?> json) => SukoonTeamV33(
    id: json['id']! as String,
    nameAr: json['nameAr']! as String,
    shortAr: json['shortAr']! as String,
    baseFollowers: (json['baseFollowers'] as num?)?.toInt() ?? 0,
  );

  @override
  bool operator ==(Object other) =>
      other is SukoonTeamV33 &&
      other.id == id &&
      other.nameAr == nameAr &&
      other.shortAr == shortAr &&
      other.baseFollowers == baseFollowers;

  @override
  int get hashCode => Object.hash(id, nameAr, shortAr, baseFollowers);
}

/// Where a match stands. Only [finished] matches enter the
/// standings; a live score is shown but never tabled early.
enum SukoonMatchStatusV33 { scheduled, live, finished }

extension SukoonMatchStatusV33X on SukoonMatchStatusV33 {
  String get labelAr => switch (this) {
    SukoonMatchStatusV33.scheduled => 'لسه ما بدأتش',
    SukoonMatchStatusV33.live => 'شغالة دلوقتي',
    SukoonMatchStatusV33.finished => 'انتهت',
  };
}

/// What happened in a match. The score is *counted* from these
/// events: a goal or penalty counts for its team, an own goal
/// counts for the other team, cards count as cards.
enum SukoonMatchEventKindV33 { goal, penaltyGoal, ownGoal, yellowCard, redCard }

extension SukoonMatchEventKindV33X on SukoonMatchEventKindV33 {
  String get labelAr => switch (this) {
    SukoonMatchEventKindV33.goal => 'هدف',
    SukoonMatchEventKindV33.penaltyGoal => 'هدف من ضربة جزاء',
    SukoonMatchEventKindV33.ownGoal => 'هدف عكسي',
    SukoonMatchEventKindV33.yellowCard => 'إنذار',
    SukoonMatchEventKindV33.redCard => 'طرد',
  };

  /// True when this event puts a goal on the scoreboard.
  bool get isGoal =>
      this == SukoonMatchEventKindV33.goal ||
      this == SukoonMatchEventKindV33.penaltyGoal ||
      this == SukoonMatchEventKindV33.ownGoal;
}

/// One recorded match event, at a whole minute.
@immutable
class SukoonMatchEventV33 {
  const SukoonMatchEventV33({
    required this.id,
    required this.teamId,
    required this.kind,
    required this.minute,
    required this.playerAr,
  });

  final String id;
  final String teamId;
  final SukoonMatchEventKindV33 kind;

  /// Match minute, ١..١٢٠ (stoppage time included).
  final int minute;
  final String playerAr;

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'teamId': teamId,
    'kind': kind.name,
    'minute': minute,
    'playerAr': playerAr,
  };

  factory SukoonMatchEventV33.fromJson(Map<String, Object?> json) =>
      SukoonMatchEventV33(
        id: json['id']! as String,
        teamId: json['teamId']! as String,
        kind: SukoonMatchEventKindV33.values.byName(json['kind']! as String),
        minute: (json['minute']! as num).toInt(),
        playerAr: json['playerAr']! as String,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonMatchEventV33 &&
      other.id == id &&
      other.teamId == teamId &&
      other.kind == kind &&
      other.minute == minute &&
      other.playerAr == playerAr;

  @override
  int get hashCode => Object.hash(id, teamId, kind, minute, playerAr);
}

/// One match. There is no score field: [homeGoals] and
/// [awayGoals] are counted from [events] every time, so the
/// scoreboard can never disagree with the events ledger.
@immutable
class SukoonMatchV33 {
  SukoonMatchV33({
    required this.id,
    required this.homeTeamId,
    required this.awayTeamId,
    required this.round,
    required this.status,
    this.liveMinute = 0,
    this.startsInMinutes = 0,
    List<SukoonMatchEventV33> events = const <SukoonMatchEventV33>[],
  }) : events = List<SukoonMatchEventV33>.unmodifiable(events);

  final String id;
  final String homeTeamId;
  final String awayTeamId;
  final int round;
  final SukoonMatchStatusV33 status;

  /// Current minute when live, final minute when finished
  /// (٩٠..١٢٠), ٠ when scheduled.
  final int liveMinute;

  /// Minutes until kickoff when scheduled; ٠ otherwise.
  final int startsInMinutes;
  final List<SukoonMatchEventV33> events;

  /// Goals counted for [teamId]: its goals and penalties, plus
  /// the other team's own goals.
  int goalsFor(String teamId) {
    int goals = 0;
    for (final SukoonMatchEventV33 e in events) {
      if (e.kind == SukoonMatchEventKindV33.goal ||
          e.kind == SukoonMatchEventKindV33.penaltyGoal) {
        if (e.teamId == teamId) goals++;
      } else if (e.kind == SukoonMatchEventKindV33.ownGoal) {
        if (e.teamId != teamId) goals++;
      }
    }
    return goals;
  }

  int get homeGoals => goalsFor(homeTeamId);
  int get awayGoals => goalsFor(awayTeamId);
  int get totalGoals => homeGoals + awayGoals;

  bool get isDraw => homeGoals == awayGoals;

  /// Winner's team id, or null for a draw.
  String? get winnerTeamId =>
      isDraw ? null : (homeGoals > awayGoals ? homeTeamId : awayTeamId);

  int cardsFor(String teamId, SukoonMatchEventKindV33 kind) => events
      .where((SukoonMatchEventV33 e) => e.teamId == teamId && e.kind == kind)
      .length;

  int yellowCardsFor(String teamId) =>
      cardsFor(teamId, SukoonMatchEventKindV33.yellowCard);
  int redCardsFor(String teamId) =>
      cardsFor(teamId, SukoonMatchEventKindV33.redCard);

  /// Goal events in minute order — the scorer line.
  List<SukoonMatchEventV33> get goalEvents {
    final List<SukoonMatchEventV33> goals =
        <SukoonMatchEventV33>[
          for (final SukoonMatchEventV33 e in events)
            if (e.kind.isGoal) e,
        ]..sort(
          (SukoonMatchEventV33 a, SukoonMatchEventV33 b) =>
              a.minute.compareTo(b.minute),
        );
    return List<SukoonMatchEventV33>.unmodifiable(goals);
  }

  /// «٢ – ١» with Arabic digits, home first.
  String get scoreAr =>
      '${sukoonFormatIntArV33(homeGoals)} – '
      '${sukoonFormatIntArV33(awayGoals)}';

  /// The clock line: live minute, kickoff countdown, or final.
  String get clockAr => switch (status) {
    SukoonMatchStatusV33.live => 'الدقيقة ${sukoonFormatIntArV33(liveMinute)}',
    SukoonMatchStatusV33.scheduled =>
      'تبدأ بعد ${sukoonFormatMinutesArV33(startsInMinutes)}',
    SukoonMatchStatusV33.finished =>
      'انتهت في الدقيقة ${sukoonFormatIntArV33(liveMinute)}',
  };

  SukoonMatchV33 copyWith({
    SukoonMatchStatusV33? status,
    int? liveMinute,
    int? startsInMinutes,
    List<SukoonMatchEventV33>? events,
  }) => SukoonMatchV33(
    id: id,
    homeTeamId: homeTeamId,
    awayTeamId: awayTeamId,
    round: round,
    status: status ?? this.status,
    liveMinute: liveMinute ?? this.liveMinute,
    startsInMinutes: startsInMinutes ?? this.startsInMinutes,
    events: events ?? this.events,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'homeTeamId': homeTeamId,
    'awayTeamId': awayTeamId,
    'round': round,
    'status': status.name,
    'liveMinute': liveMinute,
    'startsInMinutes': startsInMinutes,
    'events': _jsonList(events, (SukoonMatchEventV33 e) => e.toJson()),
  };

  factory SukoonMatchV33.fromJson(Map<String, Object?> json) => SukoonMatchV33(
    id: json['id']! as String,
    homeTeamId: json['homeTeamId']! as String,
    awayTeamId: json['awayTeamId']! as String,
    round: (json['round']! as num).toInt(),
    status: SukoonMatchStatusV33.values.byName(json['status']! as String),
    liveMinute: (json['liveMinute'] as num?)?.toInt() ?? 0,
    startsInMinutes: (json['startsInMinutes'] as num?)?.toInt() ?? 0,
    events: _fromJsonList(json['events'], SukoonMatchEventV33.fromJson),
  );

  @override
  bool operator ==(Object other) =>
      other is SukoonMatchV33 &&
      other.id == id &&
      other.homeTeamId == homeTeamId &&
      other.awayTeamId == awayTeamId &&
      other.round == round &&
      other.status == status &&
      other.liveMinute == liveMinute &&
      other.startsInMinutes == startsInMinutes &&
      _listEq(other.events, events);

  @override
  int get hashCode => Object.hash(
    id,
    homeTeamId,
    awayTeamId,
    round,
    status,
    liveMinute,
    startsInMinutes,
    Object.hashAll(events),
  );
}

/// One computed standings row. Points are ٣ للفوز وواحدة للتعادل,
/// goal difference is goals for minus goals against — both
/// derived here, never stored on a team.
@immutable
class SukoonStandingRowV33 {
  const SukoonStandingRowV33({
    required this.teamId,
    required this.played,
    required this.won,
    required this.drawn,
    required this.lost,
    required this.goalsFor,
    required this.goalsAgainst,
  });

  final String teamId;
  final int played;
  final int won;
  final int drawn;
  final int lost;
  final int goalsFor;
  final int goalsAgainst;

  int get goalDifference => goalsFor - goalsAgainst;
  int get points => won * 3 + drawn;

  @override
  bool operator ==(Object other) =>
      other is SukoonStandingRowV33 &&
      other.teamId == teamId &&
      other.played == played &&
      other.won == won &&
      other.drawn == drawn &&
      other.lost == lost &&
      other.goalsFor == goalsFor &&
      other.goalsAgainst == goalsAgainst;

  @override
  int get hashCode =>
      Object.hash(teamId, played, won, drawn, lost, goalsFor, goalsAgainst);
}

/// One scorer line, counted from goal events (own goals never
/// credit the scorer).
@immutable
class SukoonScorerRowV33 {
  const SukoonScorerRowV33({
    required this.playerAr,
    required this.teamId,
    required this.goals,
    required this.penalties,
  });

  final String playerAr;
  final String teamId;
  final int goals;

  /// How many of [goals] came from the penalty spot.
  final int penalties;

  @override
  bool operator ==(Object other) =>
      other is SukoonScorerRowV33 &&
      other.playerAr == playerAr &&
      other.teamId == teamId &&
      other.goals == goals &&
      other.penalties == penalties;

  @override
  int get hashCode => Object.hash(playerAr, teamId, goals, penalties);
}

/// Why recording an event did or did not happen.
enum SukoonMatchEventResultV33 {
  recorded,
  unknownMatch,
  notLive,
  teamNotInMatch,
  minuteOutOfRange,
  duplicateEvent,
}

extension SukoonMatchEventResultV33X on SukoonMatchEventResultV33 {
  String get labelAr => switch (this) {
    SukoonMatchEventResultV33.recorded => 'اتسجل الحدث',
    SukoonMatchEventResultV33.unknownMatch => 'المباراة مش موجودة في السجل',
    SukoonMatchEventResultV33.notLive => 'المباراة مش شغالة — الحدث ما يتسجلش',
    SukoonMatchEventResultV33.teamNotInMatch => 'الفريق ده مش طرف في المباراة',
    SukoonMatchEventResultV33.minuteOutOfRange =>
      'دقيقة الحدث برّه وقت المباراة الحالي',
    SukoonMatchEventResultV33.duplicateEvent => 'الحدث ده مسجل قبل كده',
  };
}

/// Immutable sports state: teams, matches with their event
/// ledgers, and your followed teams. Scores, standings, form,
/// scorers and follower counts are all computed here.
@immutable
class SukoonSportsStateV33 {
  SukoonSportsStateV33({
    required List<SukoonTeamV33> teams,
    required List<SukoonMatchV33> matches,
    Set<String> followedTeamIds = const <String>{},
    this.nextEventSeq = 1,
  }) : teams = List<SukoonTeamV33>.unmodifiable(teams),
       matches = List<SukoonMatchV33>.unmodifiable(matches),
       followedTeamIds = Set<String>.unmodifiable(followedTeamIds) {
    final Set<String> teamIds = <String>{};
    for (final SukoonTeamV33 t in teams) {
      if (!teamIds.add(t.id)) throw ArgumentError('duplicate team ${t.id}');
      if (t.baseFollowers < 0) {
        throw ArgumentError('team ${t.id}: negative followers');
      }
    }
    final Set<String> matchIds = <String>{};
    for (final SukoonMatchV33 m in matches) {
      if (!matchIds.add(m.id)) throw ArgumentError('duplicate match ${m.id}');
      if (!teamIds.contains(m.homeTeamId) || !teamIds.contains(m.awayTeamId)) {
        throw ArgumentError('match ${m.id}: unknown team');
      }
      if (m.homeTeamId == m.awayTeamId) {
        throw ArgumentError('match ${m.id}: team against itself');
      }
      switch (m.status) {
        case SukoonMatchStatusV33.scheduled:
          if (m.liveMinute != 0 || m.events.isNotEmpty) {
            throw ArgumentError('match ${m.id}: scheduled with play in it');
          }
          if (m.startsInMinutes < 0) {
            throw ArgumentError('match ${m.id}: negative kickoff wait');
          }
        case SukoonMatchStatusV33.live:
          if (m.liveMinute < 1 || m.liveMinute > 120) {
            throw ArgumentError('match ${m.id}: live minute out of range');
          }
        case SukoonMatchStatusV33.finished:
          if (m.liveMinute < 90 || m.liveMinute > 120) {
            throw ArgumentError('match ${m.id}: final minute out of range');
          }
      }
      final Set<String> eventIds = <String>{};
      for (final SukoonMatchEventV33 e in m.events) {
        if (!eventIds.add(e.id)) {
          throw ArgumentError('match ${m.id}: duplicate event ${e.id}');
        }
        if (e.teamId != m.homeTeamId && e.teamId != m.awayTeamId) {
          throw ArgumentError('match ${m.id}: event team not playing');
        }
        if (e.minute < 1 || e.minute > 120 || e.minute > m.liveMinute) {
          throw ArgumentError(
            'match ${m.id}: event minute ${e.minute} outside play',
          );
        }
      }
    }
    for (final String id in followedTeamIds) {
      if (!teamIds.contains(id)) {
        throw ArgumentError('unknown followed team $id');
      }
    }
  }

  final List<SukoonTeamV33> teams;
  final List<SukoonMatchV33> matches;
  final Set<String> followedTeamIds;

  /// Sequence for ids of events you record (`live-3`).
  final int nextEventSeq;

  SukoonTeamV33? teamById(String id) {
    for (final SukoonTeamV33 t in teams) {
      if (t.id == id) return t;
    }
    return null;
  }

  SukoonMatchV33? matchById(String id) {
    for (final SukoonMatchV33 m in matches) {
      if (m.id == id) return m;
    }
    return null;
  }

  bool isFollowingTeam(String teamId) => followedTeamIds.contains(teamId);

  /// Followers of a team: recorded base plus your edge.
  int followersOfTeam(String teamId) {
    final SukoonTeamV33? t = teamById(teamId);
    if (t == null) return 0;
    return t.baseFollowers + (isFollowingTeam(teamId) ? 1 : 0);
  }

  List<SukoonMatchV33> get liveMatches => <SukoonMatchV33>[
    for (final SukoonMatchV33 m in matches)
      if (m.status == SukoonMatchStatusV33.live) m,
  ];

  List<SukoonMatchV33> get finishedMatches => <SukoonMatchV33>[
    for (final SukoonMatchV33 m in matches)
      if (m.status == SukoonMatchStatusV33.finished) m,
  ];

  /// Upcoming matches, soonest kickoff first.
  List<SukoonMatchV33> get upcomingMatches {
    final List<SukoonMatchV33> up =
        <SukoonMatchV33>[
          for (final SukoonMatchV33 m in matches)
            if (m.status == SukoonMatchStatusV33.scheduled) m,
        ]..sort(
          (SukoonMatchV33 a, SukoonMatchV33 b) =>
              a.startsInMinutes.compareTo(b.startsInMinutes),
        );
    return List<SukoonMatchV33>.unmodifiable(up);
  }

  /// Goals in finished matches only — the table's goals.
  int get finishedGoals => finishedMatches.fold<int>(
    0,
    (int s, SukoonMatchV33 m) => s + m.totalGoals,
  );

  /// Goals in live matches right now, kept separate on purpose.
  int get liveGoals =>
      liveMatches.fold<int>(0, (int s, SukoonMatchV33 m) => s + m.totalGoals);

  /// The table, computed from finished matches: points, then
  /// goal difference, then goals for, then name — deterministic.
  List<SukoonStandingRowV33> get standings {
    final List<SukoonStandingRowV33> rows =
        <SukoonStandingRowV33>[
          for (final SukoonTeamV33 t in teams) _rowFor(t.id),
        ]..sort((SukoonStandingRowV33 a, SukoonStandingRowV33 b) {
          if (a.points != b.points) return b.points.compareTo(a.points);
          if (a.goalDifference != b.goalDifference) {
            return b.goalDifference.compareTo(a.goalDifference);
          }
          if (a.goalsFor != b.goalsFor) return b.goalsFor.compareTo(a.goalsFor);
          return teamById(a.teamId)!.nameAr
              .compareTo(teamById(b.teamId)!.nameAr);
        });
    return List<SukoonStandingRowV33>.unmodifiable(rows);
  }

  SukoonStandingRowV33 _rowFor(String teamId) {
    int played = 0, won = 0, drawn = 0, lost = 0, gf = 0, ga = 0;
    for (final SukoonMatchV33 m in finishedMatches) {
      if (m.homeTeamId != teamId && m.awayTeamId != teamId) continue;
      played++;
      final int mine = m.goalsFor(teamId);
      final int theirs = m.totalGoals - mine;
      gf += mine;
      ga += theirs;
      if (mine > theirs) {
        won++;
      } else if (mine == theirs) {
        drawn++;
      } else {
        lost++;
      }
    }
    return SukoonStandingRowV33(
      teamId: teamId,
      played: played,
      won: won,
      drawn: drawn,
      lost: lost,
      goalsFor: gf,
      goalsAgainst: ga,
    );
  }

  SukoonStandingRowV33 standingOf(String teamId) => _rowFor(teamId);

  /// ١-based table position, or ٠ for an unknown team.
  int positionOf(String teamId) {
    final List<SukoonStandingRowV33> table = standings;
    for (int i = 0; i < table.length; i++) {
      if (table[i].teamId == teamId) return i + 1;
    }
    return 0;
  }

  SukoonTeamV33? get leader =>
      standings.isEmpty ? null : teamById(standings.first.teamId);

  /// Recent form from finished matches, oldest first: «ف ف»,
  /// «ت خ». فوز / تعادل / خسارة, counted from results.
  String formArOf(String teamId, {int last = 5}) {
    final List<String> marks = <String>[];
    for (final SukoonMatchV33 m in finishedMatches) {
      if (m.homeTeamId != teamId && m.awayTeamId != teamId) continue;
      final int mine = m.goalsFor(teamId);
      final int theirs = m.totalGoals - mine;
      marks.add(mine > theirs ? 'ف' : (mine == theirs ? 'ت' : 'خ'));
    }
    final List<String> tail = marks.length <= last
        ? marks
        : marks.sublist(marks.length - last);
    return tail.join(' ');
  }

  /// Scorers counted from goal events in finished and live
  /// matches (own goals excluded), most goals first.
  List<SukoonScorerRowV33> get topScorers {
    final Map<String, SukoonScorerRowV33> byPlayer =
        <String, SukoonScorerRowV33>{};
    for (final SukoonMatchV33 m in matches) {
      if (m.status == SukoonMatchStatusV33.scheduled) continue;
      for (final SukoonMatchEventV33 e in m.events) {
        if (e.kind != SukoonMatchEventKindV33.goal &&
            e.kind != SukoonMatchEventKindV33.penaltyGoal) {
          continue;
        }
        final SukoonScorerRowV33? prev = byPlayer[e.playerAr];
        byPlayer[e.playerAr] = SukoonScorerRowV33(
          playerAr: e.playerAr,
          teamId: e.teamId,
          goals: (prev?.goals ?? 0) + 1,
          penalties:
              (prev?.penalties ?? 0) +
              (e.kind == SukoonMatchEventKindV33.penaltyGoal ? 1 : 0),
        );
      }
    }
    final List<SukoonScorerRowV33> rows = byPlayer.values.toList()
      ..sort((SukoonScorerRowV33 a, SukoonScorerRowV33 b) {
        if (a.goals != b.goals) return b.goals.compareTo(a.goals);
        if (a.penalties != b.penalties) {
          return a.penalties.compareTo(b.penalties);
        }
        return a.playerAr.compareTo(b.playerAr);
      });
    return List<SukoonScorerRowV33>.unmodifiable(rows);
  }

  /// Next scheduled match for a team, soonest first.
  SukoonMatchV33? nextMatchFor(String teamId) {
    for (final SukoonMatchV33 m in upcomingMatches) {
      if (m.homeTeamId == teamId || m.awayTeamId == teamId) return m;
    }
    return null;
  }

  /// Matches involving a team you follow, live first.
  List<SukoonMatchV33> get followedMatches => <SukoonMatchV33>[
    for (final SukoonMatchV33 m in <SukoonMatchV33>[
      ...liveMatches,
      ...upcomingMatches,
      ...finishedMatches,
    ])
      if (isFollowingTeam(m.homeTeamId) || isFollowingTeam(m.awayTeamId)) m,
  ];

  String matchTitleAr(SukoonMatchV33 match) =>
      '${teamById(match.homeTeamId)!.nameAr} × '
      '${teamById(match.awayTeamId)!.nameAr}';

  SukoonSportsStateV33 copyWith({
    List<SukoonMatchV33>? matches,
    Set<String>? followedTeamIds,
    int? nextEventSeq,
  }) => SukoonSportsStateV33(
    teams: teams,
    matches: matches ?? this.matches,
    followedTeamIds: followedTeamIds ?? this.followedTeamIds,
    nextEventSeq: nextEventSeq ?? this.nextEventSeq,
  );

  List<String> get copyLines => <String>[
    'الرياضة · ${sukoonFormatIntArV33(teams.length)} فرق و'
        '${sukoonFormatIntArV33(matches.length)} مباريات في السجل',
    if (leader != null)
      'المتصدر ${leader!.nameAr} بـ'
          '${sukoonFormatIntArV33(standings.first.points)} نقاط '
          'وفارق أهداف '
          '${sukoonFormatSignedArV33(standings.first.goalDifference)}',
    for (int i = 0; i < standings.length; i++)
      '${sukoonFormatIntArV33(i + 1)}. '
          '${teamById(standings[i].teamId)!.nameAr}: '
          '${sukoonFormatIntArV33(standings[i].points)} نقاط، '
          'لعب ${sukoonFormatIntArV33(standings[i].played)}، '
          'فارق ${sukoonFormatSignedArV33(standings[i].goalDifference)}',
    'أهداف المباريات المنتهية '
        '${sukoonFormatIntArV33(finishedGoals)}، '
        'والشغالة دلوقتي فيها '
        '${sukoonFormatIntArV33(liveGoals)} — الجدول بيحسب المنتهية بس',
    for (final SukoonMatchV33 m in liveMatches)
      '${matchTitleAr(m)}: ${m.scoreAr} في ${m.clockAr}',
    'بتتابع ${sukoonFormatIntArV33(followedTeamIds.length)} فرق',
  ];

  SukoonSlopAuditInput get auditInput => sukoonKitAuditInputV33(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'teams': _jsonList(teams, (SukoonTeamV33 t) => t.toJson()),
    'matches': _jsonList(matches, (SukoonMatchV33 m) => m.toJson()),
    'followedTeamIds': followedTeamIds.toList()..sort(),
    'nextEventSeq': nextEventSeq,
  };

  factory SukoonSportsStateV33.fromJson(Map<String, Object?> json) =>
      SukoonSportsStateV33(
        teams: _fromJsonList(json['teams'], SukoonTeamV33.fromJson),
        matches: _fromJsonList(json['matches'], SukoonMatchV33.fromJson),
        followedTeamIds: _stringSet(json['followedTeamIds']),
        nextEventSeq: (json['nextEventSeq'] as num?)?.toInt() ?? 1,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonSportsStateV33 &&
      _listEq(other.teams, teams) &&
      _listEq(other.matches, matches) &&
      other.nextEventSeq == nextEventSeq;

  @override
  int get hashCode =>
      Object.hash(Object.hashAll(teams), Object.hashAll(matches), nextEventSeq);
}

/// Deterministic sample: ٦ فرق، ٦ مباريات منتهية بجدول محسوب،
/// واحدة شغالة في الدقيقة ٦٧، واتنين جايين. Sample data with
/// illustrative fixtures and scorers, labelled in the demo.
SukoonSportsStateV33 sukoonSportsSampleV33() {
  SukoonMatchEventV33 goal(
    String id,
    String team,
    int minute,
    String player, [
    SukoonMatchEventKindV33 kind = SukoonMatchEventKindV33.goal,
  ]) => SukoonMatchEventV33(
    id: id,
    teamId: team,
    kind: kind,
    minute: minute,
    playerAr: player,
  );
  return SukoonSportsStateV33(
    teams: const <SukoonTeamV33>[
      SukoonTeamV33(
        id: 'ahly',
        nameAr: 'الأهلي',
        shortAr: 'الأهلي',
        baseFollowers: 912000,
      ),
      SukoonTeamV33(
        id: 'zamalek',
        nameAr: 'الزمالك',
        shortAr: 'الزمالك',
        baseFollowers: 845000,
      ),
      SukoonTeamV33(
        id: 'pyramids',
        nameAr: 'بيراميدز',
        shortAr: 'بيراميدز',
        baseFollowers: 210000,
      ),
      SukoonTeamV33(
        id: 'ismaili',
        nameAr: 'الإسماعيلي',
        shortAr: 'الإسماعيلي',
        baseFollowers: 156000,
      ),
      SukoonTeamV33(
        id: 'masry',
        nameAr: 'المصري',
        shortAr: 'المصري',
        baseFollowers: 143000,
      ),
      SukoonTeamV33(
        id: 'ittihad',
        nameAr: 'الاتحاد',
        shortAr: 'الاتحاد',
        baseFollowers: 98000,
      ),
    ],
    matches: <SukoonMatchV33>[
      SukoonMatchV33(
        id: 'm1',
        homeTeamId: 'ahly',
        awayTeamId: 'zamalek',
        round: 1,
        status: SukoonMatchStatusV33.finished,
        liveMinute: 94,
        events: <SukoonMatchEventV33>[
          goal('m1-e1', 'ahly', 12, 'كريم سامي'),
          goal('m1-e2', 'ahly', 55, 'كريم سامي'),
          goal('m1-e3', 'zamalek', 70, 'يوسف ناصر'),
          goal(
            'm1-e4',
            'zamalek',
            81,
            'طارق حلمي',
            SukoonMatchEventKindV33.yellowCard,
          ),
        ],
      ),
      SukoonMatchV33(
        id: 'm2',
        homeTeamId: 'pyramids',
        awayTeamId: 'masry',
        round: 1,
        status: SukoonMatchStatusV33.finished,
        liveMinute: 92,
        events: <SukoonMatchEventV33>[
          goal('m2-e1', 'masry', 30, 'حسام عادل'),
          goal(
            'm2-e2',
            'pyramids',
            78,
            'عمر رشاد',
            SukoonMatchEventKindV33.penaltyGoal,
          ),
        ],
      ),
      SukoonMatchV33(
        id: 'm3',
        homeTeamId: 'ismaili',
        awayTeamId: 'ittihad',
        round: 1,
        status: SukoonMatchStatusV33.finished,
        liveMinute: 91,
        events: <SukoonMatchEventV33>[
          goal('m3-e1', 'ittihad', 18, 'ماجد سمير'),
          goal('m3-e2', 'ittihad', 64, 'ماجد سمير'),
        ],
      ),
      SukoonMatchV33(
        id: 'm4',
        homeTeamId: 'zamalek',
        awayTeamId: 'ismaili',
        round: 2,
        status: SukoonMatchStatusV33.finished,
        liveMinute: 93,
        events: <SukoonMatchEventV33>[
          goal('m4-e1', 'zamalek', 9, 'يوسف ناصر'),
          goal('m4-e2', 'zamalek', 41, 'أحمد فؤاد'),
          goal(
            'm4-e3',
            'zamalek',
            88,
            'يوسف ناصر',
            SukoonMatchEventKindV33.penaltyGoal,
          ),
        ],
      ),
      SukoonMatchV33(
        id: 'm5',
        homeTeamId: 'ahly',
        awayTeamId: 'pyramids',
        round: 2,
        status: SukoonMatchStatusV33.finished,
        liveMinute: 95,
        events: <SukoonMatchEventV33>[
          goal('m5-e1', 'ahly', 73, 'سيف الدين'),
          goal(
            'm5-e2',
            'pyramids',
            85,
            'رامي جلال',
            SukoonMatchEventKindV33.redCard,
          ),
        ],
      ),
      SukoonMatchV33(
        id: 'm6',
        homeTeamId: 'masry',
        awayTeamId: 'ittihad',
        round: 2,
        status: SukoonMatchStatusV33.finished,
        liveMinute: 96,
        events: <SukoonMatchEventV33>[
          goal('m6-e1', 'masry', 22, 'حسام عادل'),
          goal('m6-e2', 'ittihad', 47, 'ماجد سمير'),
          goal(
            'm6-e3',
            'ittihad',
            59,
            'وليد منصور',
            SukoonMatchEventKindV33.ownGoal,
          ),
          goal('m6-e4', 'ittihad', 90, 'نادر حسان'),
        ],
      ),
      SukoonMatchV33(
        id: 'm7',
        homeTeamId: 'zamalek',
        awayTeamId: 'pyramids',
        round: 3,
        status: SukoonMatchStatusV33.live,
        liveMinute: 67,
        events: <SukoonMatchEventV33>[
          goal('m7-e1', 'zamalek', 23, 'أحمد فؤاد'),
          goal(
            'm7-e2',
            'pyramids',
            51,
            'عمر رشاد',
            SukoonMatchEventKindV33.penaltyGoal,
          ),
          goal(
            'm7-e3',
            'pyramids',
            63,
            'رامي جلال',
            SukoonMatchEventKindV33.yellowCard,
          ),
        ],
      ),
      SukoonMatchV33(
        id: 'm8',
        homeTeamId: 'ahly',
        awayTeamId: 'masry',
        round: 3,
        status: SukoonMatchStatusV33.scheduled,
        startsInMinutes: 180,
      ),
      SukoonMatchV33(
        id: 'm9',
        homeTeamId: 'ittihad',
        awayTeamId: 'zamalek',
        round: 3,
        status: SukoonMatchStatusV33.scheduled,
        startsInMinutes: 1440,
      ),
    ],
    followedTeamIds: const <String>{'ahly'},
  );
}

/// Owns the sports mutations: follow edges, the live clock,
/// recording events into a live match, and starting/finishing
/// matches. The table recomputes itself from the ledger.
class SukoonSportsControllerV33 extends ChangeNotifier {
  SukoonSportsControllerV33([SukoonSportsStateV33? initial])
    : _state = initial ?? sukoonSportsSampleV33();

  SukoonSportsStateV33 _state;
  SukoonSportsStateV33 get state => _state;

  void _replace(SukoonSportsStateV33 next) {
    _state = next;
    notifyListeners();
  }

  void _replaceMatch(SukoonMatchV33 match, {int? nextEventSeq}) {
    _replace(
      _state.copyWith(
        matches: <SukoonMatchV33>[
          for (final SukoonMatchV33 m in _state.matches)
            if (m.id == match.id) match else m,
        ],
        nextEventSeq: nextEventSeq,
      ),
    );
  }

  bool toggleFollowTeam(String teamId) {
    if (_state.teamById(teamId) == null) return false;
    final Set<String> next = <String>{..._state.followedTeamIds};
    if (!next.remove(teamId)) next.add(teamId);
    _replace(_state.copyWith(followedTeamIds: next));
    return true;
  }

  /// Starts a scheduled match at minute ١. Refused otherwise.
  bool startMatch(String matchId) {
    final SukoonMatchV33? m = _state.matchById(matchId);
    if (m == null || m.status != SukoonMatchStatusV33.scheduled) return false;
    _replaceMatch(
      m.copyWith(
        status: SukoonMatchStatusV33.live,
        liveMinute: 1,
        startsInMinutes: 0,
      ),
    );
    return true;
  }

  /// Advances the live minute by [minutes] (default one),
  /// clamped at ١٢٠. Refused when the match is not live.
  bool advanceLiveMinute(String matchId, [int minutes = 1]) {
    final SukoonMatchV33? m = _state.matchById(matchId);
    if (m == null || m.status != SukoonMatchStatusV33.live || minutes <= 0) {
      return false;
    }
    if (m.liveMinute >= 120) return false;
    _replaceMatch(
      m.copyWith(liveMinute: math.min(120, m.liveMinute + minutes)),
    );
    return true;
  }

  /// Records an event into a live match with a named result.
  /// The event minute must not be ahead of the live clock, so
  /// the ledger can never contain a goal from the future.
  SukoonMatchEventResultV33 recordEvent(
    String matchId, {
    required String teamId,
    required SukoonMatchEventKindV33 kind,
    required String playerAr,
    int? minute,
  }) {
    final SukoonMatchV33? m = _state.matchById(matchId);
    if (m == null) return SukoonMatchEventResultV33.unknownMatch;
    if (m.status != SukoonMatchStatusV33.live) {
      return SukoonMatchEventResultV33.notLive;
    }
    if (teamId != m.homeTeamId && teamId != m.awayTeamId) {
      return SukoonMatchEventResultV33.teamNotInMatch;
    }
    final int at = minute ?? m.liveMinute;
    if (at < 1 || at > m.liveMinute) {
      return SukoonMatchEventResultV33.minuteOutOfRange;
    }
    final String id = 'live-${_state.nextEventSeq}';
    if (m.events.any((SukoonMatchEventV33 e) => e.id == id)) {
      return SukoonMatchEventResultV33.duplicateEvent;
    }
    _replaceMatch(
      m.copyWith(
        events: <SukoonMatchEventV33>[
          ...m.events,
          SukoonMatchEventV33(
            id: id,
            teamId: teamId,
            kind: kind,
            minute: at,
            playerAr: playerAr,
          ),
        ],
      ),
      nextEventSeq: _state.nextEventSeq + 1,
    );
    return SukoonMatchEventResultV33.recorded;
  }

  /// Finishes a live match: the final minute is at least ٩٠,
  /// and only now does the result enter the standings.
  bool finishMatch(String matchId) {
    final SukoonMatchV33? m = _state.matchById(matchId);
    if (m == null || m.status != SukoonMatchStatusV33.live) return false;
    _replaceMatch(
      m.copyWith(
        status: SukoonMatchStatusV33.finished,
        liveMinute: math.max(90, m.liveMinute),
      ),
    );
    return true;
  }

  void reset(SukoonSportsStateV33 next) => _replace(next);
}

// ---------------------------------------------------------------------------
// Real estate — exact piastres, price per metre, integer mortgage, compare
// ---------------------------------------------------------------------------

/// What a listing is. Land honestly has ٠ rooms and no floor.
enum SukoonListingKindV33 { apartment, villa, duplex, studio, land }

extension SukoonListingKindV33X on SukoonListingKindV33 {
  String get labelAr => switch (this) {
    SukoonListingKindV33.apartment => 'شقة',
    SukoonListingKindV33.villa => 'فيلا',
    SukoonListingKindV33.duplex => 'دوبلكس',
    SukoonListingKindV33.studio => 'استوديو',
    SukoonListingKindV33.land => 'أرض',
  };
}

/// Whether a listing can still be bought. Sold and reserved
/// listings stay in the ledger, labelled, never silently hidden
/// unless the available-only filter is on.
enum SukoonListingStatusV33 { available, reserved, sold }

extension SukoonListingStatusV33X on SukoonListingStatusV33 {
  String get labelAr => switch (this) {
    SukoonListingStatusV33.available => 'متاحة',
    SukoonListingStatusV33.reserved => 'محجوزة',
    SukoonListingStatusV33.sold => 'اتباعت',
  };
}

/// How filtered listings are ordered. Ties break by id, so the
/// order is deterministic for the same ledger.
enum SukoonListingSortV33 {
  priceAsc,
  priceDesc,
  pricePerSqmAsc,
  areaDesc,
  newest,
}

extension SukoonListingSortV33X on SukoonListingSortV33 {
  String get labelAr => switch (this) {
    SukoonListingSortV33.priceAsc => 'السعر: من الأقل',
    SukoonListingSortV33.priceDesc => 'السعر: من الأعلى',
    SukoonListingSortV33.pricePerSqmAsc => 'سعر المتر: من الأقل',
    SukoonListingSortV33.areaDesc => 'المساحة: من الأكبر',
    SukoonListingSortV33.newest => 'الأحدث إعلانًا',
  };
}

/// One listing. [pricePiasters] is exact integer money;
/// [pricePerSqmPiasters] floors and [pricePerSqmRemainderPiasters]
/// states the rest, so `perSqm × area + remainder == price`
/// holds to the piastre instead of a rounded metre price.
@immutable
class SukoonListingV33 {
  const SukoonListingV33({
    required this.id,
    required this.titleAr,
    required this.districtAr,
    required this.cityAr,
    required this.kind,
    required this.status,
    required this.pricePiasters,
    required this.areaSqm,
    required this.rooms,
    required this.bathrooms,
    required this.finishingAr,
    required this.listedDaysAgo,
    this.floor,
    this.baseViews = 0,
    this.baseFavorites = 0,
  });

  final String id;
  final String titleAr;
  final String districtAr;
  final String cityAr;
  final SukoonListingKindV33 kind;
  final SukoonListingStatusV33 status;

  /// Exact price in piastres: 485000000 = ٤٬٨٥٠٬٠٠٠ ج.م.
  final int pricePiasters;

  /// Whole square metres.
  final int areaSqm;
  final int rooms;
  final int bathrooms;

  /// Floor number, or null for land / ground-level kinds.
  final int? floor;
  final String finishingAr;
  final int listedDaysAgo;
  final int baseViews;
  final int baseFavorites;

  SukoonMoneyV33 get price => SukoonMoneyV33(pricePiasters);

  /// Floored price per square metre, in piastres.
  int get pricePerSqmPiasters => pricePiasters ~/ areaSqm;

  /// What the floored metre price leaves over, in piastres.
  int get pricePerSqmRemainderPiasters => pricePiasters % areaSqm;

  SukoonMoneyV33 get pricePerSqm => SukoonMoneyV33(pricePerSqmPiasters);

  bool get isAvailable => status == SukoonListingStatusV33.available;

  String get roomsAr => kind == SukoonListingKindV33.land
      ? 'أرض ${sukoonFormatIntArV33(areaSqm)} م²'
      : '${sukoonFormatIntArV33(areaSqm)} م² · '
            '${sukoonFormatIntArV33(rooms)} غرف · '
            '${sukoonFormatIntArV33(bathrooms)} حمام'
            '${floor == null ? '' : ' · دور ${sukoonFormatIntArV33(floor!)}'}';

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'titleAr': titleAr,
    'districtAr': districtAr,
    'cityAr': cityAr,
    'kind': kind.name,
    'status': status.name,
    'pricePiasters': pricePiasters,
    'areaSqm': areaSqm,
    'rooms': rooms,
    'bathrooms': bathrooms,
    'floor': floor,
    'finishingAr': finishingAr,
    'listedDaysAgo': listedDaysAgo,
    'baseViews': baseViews,
    'baseFavorites': baseFavorites,
  };

  factory SukoonListingV33.fromJson(Map<String, Object?> json) =>
      SukoonListingV33(
        id: json['id']! as String,
        titleAr: json['titleAr']! as String,
        districtAr: json['districtAr']! as String,
        cityAr: json['cityAr']! as String,
        kind: SukoonListingKindV33.values.byName(json['kind']! as String),
        status: SukoonListingStatusV33.values.byName(json['status']! as String),
        pricePiasters: (json['pricePiasters']! as num).toInt(),
        areaSqm: (json['areaSqm']! as num).toInt(),
        rooms: (json['rooms']! as num).toInt(),
        bathrooms: (json['bathrooms']! as num).toInt(),
        floor: (json['floor'] as num?)?.toInt(),
        finishingAr: json['finishingAr']! as String,
        listedDaysAgo: (json['listedDaysAgo']! as num).toInt(),
        baseViews: (json['baseViews'] as num?)?.toInt() ?? 0,
        baseFavorites: (json['baseFavorites'] as num?)?.toInt() ?? 0,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonListingV33 &&
      other.id == id &&
      other.titleAr == titleAr &&
      other.districtAr == districtAr &&
      other.cityAr == cityAr &&
      other.kind == kind &&
      other.status == status &&
      other.pricePiasters == pricePiasters &&
      other.areaSqm == areaSqm &&
      other.rooms == rooms &&
      other.bathrooms == bathrooms &&
      other.floor == floor &&
      other.finishingAr == finishingAr &&
      other.listedDaysAgo == listedDaysAgo &&
      other.baseViews == baseViews &&
      other.baseFavorites == baseFavorites;

  @override
  int get hashCode => Object.hash(
    id,
    titleAr,
    districtAr,
    cityAr,
    kind,
    status,
    pricePiasters,
    areaSqm,
    rooms,
    bathrooms,
    floor,
    finishingAr,
    listedDaysAgo,
    baseViews,
    baseFavorites,
  );
}

/// One month of an amortisation schedule, all piastres:
/// `payment == interest + principal` and the balance walks to
/// exactly zero on the last row.
@immutable
class SukoonMortgageInstallmentV33 {
  const SukoonMortgageInstallmentV33({
    required this.month,
    required this.paymentPiasters,
    required this.interestPiasters,
    required this.principalPiasters,
    required this.balanceAfterPiasters,
  });

  final int month;
  final int paymentPiasters;
  final int interestPiasters;
  final int principalPiasters;
  final int balanceAfterPiasters;

  @override
  bool operator ==(Object other) =>
      other is SukoonMortgageInstallmentV33 &&
      other.month == month &&
      other.paymentPiasters == paymentPiasters &&
      other.interestPiasters == interestPiasters &&
      other.principalPiasters == principalPiasters &&
      other.balanceAfterPiasters == balanceAfterPiasters;

  @override
  int get hashCode => Object.hash(
    month,
    paymentPiasters,
    interestPiasters,
    principalPiasters,
    balanceAfterPiasters,
  );
}

/// An exact-integer mortgage. The monthly payment is the
/// smallest whole-piastre amount that amortises the principal
/// within [months] when each month's interest is
/// `balance × annualRateBasisPoints ~/ 120000` (floored) —
/// found by binary search over integers, so no double ever
/// touches the money and the schedule sums exactly:
/// `totalPaid == principal + totalInterest`.
@immutable
class SukoonMortgageV33 {
  SukoonMortgageV33({
    required this.principalPiasters,
    required this.annualRateBasisPoints,
    required this.months,
  }) {
    if (principalPiasters < 0) {
      throw ArgumentError.value(
        principalPiasters,
        'principalPiasters',
        'must be ≥ 0',
      );
    }
    if (annualRateBasisPoints < 0) {
      throw ArgumentError.value(
        annualRateBasisPoints,
        'annualRateBasisPoints',
        'must be ≥ 0',
      );
    }
    if (months <= 0) {
      throw ArgumentError.value(months, 'months', 'must be ≥ 1');
    }
  }

  final int principalPiasters;

  /// Annual rate in basis points: 1400 = ١٤٪ سنويًا.
  final int annualRateBasisPoints;
  final int months;

  /// Interest for one month on [balancePiasters], floored.
  int interestForMonth(int balancePiasters) =>
      (balancePiasters * annualRateBasisPoints) ~/ 120000;

  bool _amortises(int paymentPiasters) {
    int balance = principalPiasters;
    for (int m = 0; m < months && balance > 0; m++) {
      final int due = balance + interestForMonth(balance);
      final int pay = math.min(paymentPiasters, due);
      balance -= pay - interestForMonth(balance);
    }
    return balance <= 0;
  }

  /// Smallest whole-piastre monthly payment that clears the
  /// loan inside the term. Zero principal pays zero.
  int get monthlyPaymentPiasters {
    if (principalPiasters == 0) return 0;
    int lo = sukoonCeilDivV33(principalPiasters, months);
    int hi = principalPiasters + interestForMonth(principalPiasters);
    while (lo < hi) {
      final int mid = (lo + hi) ~/ 2;
      if (_amortises(mid)) {
        hi = mid;
      } else {
        lo = mid + 1;
      }
    }
    return lo;
  }

  SukoonMoneyV33 get monthlyPayment => SukoonMoneyV33(monthlyPaymentPiasters);

  /// The full schedule. The last payment is the exact remainder
  /// due, never more than [monthlyPaymentPiasters].
  List<SukoonMortgageInstallmentV33> get schedule {
    final int payment = monthlyPaymentPiasters;
    final List<SukoonMortgageInstallmentV33> rows =
        <SukoonMortgageInstallmentV33>[];
    int balance = principalPiasters;
    for (int month = 1; month <= months && balance > 0; month++) {
      final int interest = interestForMonth(balance);
      final int pay = math.min(payment, balance + interest);
      final int principal = pay - interest;
      balance -= principal;
      rows.add(
        SukoonMortgageInstallmentV33(
          month: month,
          paymentPiasters: pay,
          interestPiasters: interest,
          principalPiasters: principal,
          balanceAfterPiasters: balance,
        ),
      );
    }
    return List<SukoonMortgageInstallmentV33>.unmodifiable(rows);
  }

  int get totalPaidPiasters => schedule.fold<int>(
    0,
    (int s, SukoonMortgageInstallmentV33 r) => s + r.paymentPiasters,
  );

  int get totalInterestPiasters => totalPaidPiasters - principalPiasters;

  int get lastPaymentPiasters =>
      schedule.isEmpty ? 0 : schedule.last.paymentPiasters;

  Map<String, Object?> toJson() => <String, Object?>{
    'principalPiasters': principalPiasters,
    'annualRateBasisPoints': annualRateBasisPoints,
    'months': months,
    'monthlyPaymentPiasters': monthlyPaymentPiasters,
    'totalPaidPiasters': totalPaidPiasters,
    'totalInterestPiasters': totalInterestPiasters,
  };

  @override
  bool operator ==(Object other) =>
      other is SukoonMortgageV33 &&
      other.principalPiasters == principalPiasters &&
      other.annualRateBasisPoints == annualRateBasisPoints &&
      other.months == months;

  @override
  int get hashCode =>
      Object.hash(principalPiasters, annualRateBasisPoints, months);
}

/// Why toggling the compare tray did what it did.
enum SukoonCompareResultV33 { added, removed, compareFull, unknownListing }

extension SukoonCompareResultV33X on SukoonCompareResultV33 {
  String get labelAr => switch (this) {
    SukoonCompareResultV33.added => 'اتضاف للمقارنة',
    SukoonCompareResultV33.removed => 'اتشال من المقارنة',
    SukoonCompareResultV33.compareFull => 'المقارنة مليانة — شيل واحد الأول',
    SukoonCompareResultV33.unknownListing => 'الإعلان مش موجود في السجل',
  };
}

/// Immutable real-estate state: listings, your favourites /
/// compare tray / viewed edges, the active filters and sort,
/// and the mortgage assumptions (down payment, rate, term,
/// income) every monthly figure is computed from.
@immutable
class SukoonRealEstateStateV33 {
  SukoonRealEstateStateV33({
    required List<SukoonListingV33> listings,
    Set<String> favoriteIds = const <String>{},
    List<String> compareIds = const <String>[],
    Set<String> viewedIds = const <String>{},
    this.kindFilter,
    this.districtFilter,
    this.maxPricePiasters,
    this.minRooms = 0,
    this.onlyAvailable = false,
    this.sort = SukoonListingSortV33.pricePerSqmAsc,
    this.downPaymentPermille = 300,
    this.annualRateBasisPoints = 1400,
    this.termYears = 20,
    this.monthlyIncomePiasters = 12500000,
    this.maxCompareSize = 3,
  }) : listings = List<SukoonListingV33>.unmodifiable(listings),
       favoriteIds = Set<String>.unmodifiable(favoriteIds),
       compareIds = List<String>.unmodifiable(compareIds),
       viewedIds = Set<String>.unmodifiable(viewedIds) {
    if (maxCompareSize <= 0) {
      throw ArgumentError.value(
        maxCompareSize,
        'maxCompareSize',
        'must be ≥ 1',
      );
    }
    if (downPaymentPermille < 0 || downPaymentPermille > 1000) {
      throw ArgumentError.value(
        downPaymentPermille,
        'downPaymentPermille',
        'must be 0..1000',
      );
    }
    if (annualRateBasisPoints < 0 || termYears <= 0) {
      throw ArgumentError('rate must be ≥ 0 and term ≥ 1 year');
    }
    if (minRooms < 0 || monthlyIncomePiasters < 0) {
      throw ArgumentError('minRooms/income must be ≥ 0');
    }
    final Set<String> ids = <String>{};
    for (final SukoonListingV33 l in listings) {
      if (!ids.add(l.id)) throw ArgumentError('duplicate listing ${l.id}');
      if (l.pricePiasters < 0 || l.areaSqm <= 0) {
        throw ArgumentError('listing ${l.id}: bad price/area');
      }
      if (l.rooms < 0 || l.bathrooms < 0 || l.listedDaysAgo < 0) {
        throw ArgumentError('listing ${l.id}: negative rooms/age');
      }
      if (l.baseViews < 0 || l.baseFavorites < 0) {
        throw ArgumentError('listing ${l.id}: negative base count');
      }
    }
    for (final String id in <String>[
      ...favoriteIds,
      ...compareIds,
      ...viewedIds,
    ]) {
      if (!ids.contains(id)) throw ArgumentError('unknown listing edge $id');
    }
    if (compareIds.toSet().length != compareIds.length) {
      throw ArgumentError('compare tray has duplicates');
    }
    if (compareIds.length > maxCompareSize) {
      throw ArgumentError('compare tray longer than $maxCompareSize');
    }
  }

  final List<SukoonListingV33> listings;
  final Set<String> favoriteIds;

  /// The compare tray, in the order you added listings.
  final List<String> compareIds;
  final Set<String> viewedIds;

  // Filters ---------------------------------------------------------------
  final SukoonListingKindV33? kindFilter;
  final String? districtFilter;
  final int? maxPricePiasters;
  final int minRooms;
  final bool onlyAvailable;
  final SukoonListingSortV33 sort;

  // Mortgage assumptions ----------------------------------------------------
  /// Down payment as permille of price: 300 = ٣٠٪ مقدم.
  final int downPaymentPermille;
  final int annualRateBasisPoints;
  final int termYears;

  /// Your monthly income in piastres, for the housing ratio.
  final int monthlyIncomePiasters;
  final int maxCompareSize;

  SukoonListingV33? listingById(String id) {
    for (final SukoonListingV33 l in listings) {
      if (l.id == id) return l;
    }
    return null;
  }

  bool isFavorite(String id) => favoriteIds.contains(id);
  bool isCompared(String id) => compareIds.contains(id);
  bool isViewed(String id) => viewedIds.contains(id);

  /// Shown views: base plus your view, exactly one.
  int viewsOf(SukoonListingV33 listing) =>
      listing.baseViews + (isViewed(listing.id) ? 1 : 0);

  /// Shown favourites: base plus your favourite, exactly one.
  int favoritesOf(SukoonListingV33 listing) =>
      listing.baseFavorites + (isFavorite(listing.id) ? 1 : 0);

  List<String> get districts {
    final List<String> all = <String>{
      for (final SukoonListingV33 l in listings) l.districtAr,
    }.toList()..sort();
    return List<String>.unmodifiable(all);
  }

  int countOfKind(SukoonListingKindV33 kind) =>
      listings.where((SukoonListingV33 l) => l.kind == kind).length;

  int get availableCount =>
      listings.where((SukoonListingV33 l) => l.isAvailable).length;

  bool _passes(SukoonListingV33 l) =>
      (kindFilter == null || l.kind == kindFilter) &&
      (districtFilter == null || l.districtAr == districtFilter) &&
      (maxPricePiasters == null || l.pricePiasters <= maxPricePiasters!) &&
      l.rooms >= minRooms &&
      (!onlyAvailable || l.isAvailable);

  /// Listings the filters show, in the chosen sort order.
  List<SukoonListingV33> get filteredListings {
    final List<SukoonListingV33> shown =
        <SukoonListingV33>[
          for (final SukoonListingV33 l in listings)
            if (_passes(l)) l,
        ]..sort((SukoonListingV33 a, SukoonListingV33 b) {
          final int by = switch (sort) {
            SukoonListingSortV33.priceAsc => a.pricePiasters.compareTo(
              b.pricePiasters,
            ),
            SukoonListingSortV33.priceDesc => b.pricePiasters.compareTo(
              a.pricePiasters,
            ),
            SukoonListingSortV33.pricePerSqmAsc =>
              a.pricePerSqmPiasters.compareTo(b.pricePerSqmPiasters),
            SukoonListingSortV33.areaDesc => b.areaSqm.compareTo(a.areaSqm),
            SukoonListingSortV33.newest => a.listedDaysAgo.compareTo(
              b.listedDaysAgo,
            ),
          };
          return by != 0 ? by : a.id.compareTo(b.id);
        });
    return List<SukoonListingV33>.unmodifiable(shown);
  }

  bool get hasActiveFilters =>
      kindFilter != null ||
      districtFilter != null ||
      maxPricePiasters != null ||
      minRooms > 0 ||
      onlyAvailable;

  List<SukoonListingV33> get favoriteListings => <SukoonListingV33>[
    for (final SukoonListingV33 l in listings)
      if (isFavorite(l.id)) l,
  ];

  int get favoritesTotalPiasters => favoriteListings.fold<int>(
    0,
    (int s, SukoonListingV33 l) => s + l.pricePiasters,
  );

  List<SukoonListingV33> get compareListings => <SukoonListingV33>[
    for (final String id in compareIds) listingById(id)!,
  ];

  bool get compareIsFull => compareIds.length >= maxCompareSize;

  /// Cheapest metre among the compare tray, or null when empty.
  SukoonListingV33? get cheapestComparedPerSqm {
    SukoonListingV33? best;
    for (final SukoonListingV33 l in compareListings) {
      if (best == null || l.pricePerSqmPiasters < best.pricePerSqmPiasters) {
        best = l;
      }
    }
    return best;
  }

  /// Largest area in the compare tray, or null when empty.
  SukoonListingV33? get largestCompared {
    SukoonListingV33? best;
    for (final SukoonListingV33 l in compareListings) {
      if (best == null || l.areaSqm > best.areaSqm) best = l;
    }
    return best;
  }

  /// Weighted average metre price over available listings:
  /// total price ÷ total area, floored — stated as weighted,
  /// not a mean of metre prices.
  int get averagePricePerSqmPiasters {
    int price = 0, area = 0;
    for (final SukoonListingV33 l in listings) {
      if (!l.isAvailable) continue;
      price += l.pricePiasters;
      area += l.areaSqm;
    }
    return area == 0 ? 0 : price ~/ area;
  }

  /// Cheapest available metre in the whole ledger.
  SukoonListingV33? get cheapestAvailablePerSqm {
    SukoonListingV33? best;
    for (final SukoonListingV33 l in listings) {
      if (!l.isAvailable) continue;
      if (best == null || l.pricePerSqmPiasters < best.pricePerSqmPiasters) {
        best = l;
      }
    }
    return best;
  }

  // Mortgage figures ---------------------------------------------------------
  /// Down payment in piastres, floored from the permille.
  int downPaymentPiastersFor(SukoonListingV33 listing) =>
      (listing.pricePiasters * downPaymentPermille) ~/ 1000;

  int loanPrincipalPiastersFor(SukoonListingV33 listing) =>
      listing.pricePiasters - downPaymentPiastersFor(listing);

  SukoonMortgageV33 mortgageFor(SukoonListingV33 listing) => SukoonMortgageV33(
    principalPiasters: loanPrincipalPiastersFor(listing),
    annualRateBasisPoints: annualRateBasisPoints,
    months: termYears * 12,
  );

  int monthlyPaymentPiastersFor(SukoonListingV33 listing) =>
      mortgageFor(listing).monthlyPaymentPiasters;

  /// Monthly payment as permille of income, floored.
  int housingRatioPermilleFor(SukoonListingV33 listing) => sukoonPermilleV33(
    monthlyPaymentPiastersFor(listing),
    monthlyIncomePiasters,
  );

  /// The ٣٥٪ rule of thumb, named as a rule of thumb.
  bool isAffordable(SukoonListingV33 listing) =>
      monthlyIncomePiasters > 0 && housingRatioPermilleFor(listing) <= 350;

  SukoonRealEstateStateV33 copyWith({
    Set<String>? favoriteIds,
    List<String>? compareIds,
    Set<String>? viewedIds,
    SukoonListingKindV33? kindFilter,
    bool clearKindFilter = false,
    String? districtFilter,
    bool clearDistrictFilter = false,
    int? maxPricePiasters,
    bool clearMaxPrice = false,
    int? minRooms,
    bool? onlyAvailable,
    SukoonListingSortV33? sort,
    int? downPaymentPermille,
    int? annualRateBasisPoints,
    int? termYears,
    int? monthlyIncomePiasters,
  }) => SukoonRealEstateStateV33(
    listings: listings,
    favoriteIds: favoriteIds ?? this.favoriteIds,
    compareIds: compareIds ?? this.compareIds,
    viewedIds: viewedIds ?? this.viewedIds,
    kindFilter: clearKindFilter ? null : (kindFilter ?? this.kindFilter),
    districtFilter: clearDistrictFilter
        ? null
        : (districtFilter ?? this.districtFilter),
    maxPricePiasters: clearMaxPrice
        ? null
        : (maxPricePiasters ?? this.maxPricePiasters),
    minRooms: minRooms ?? this.minRooms,
    onlyAvailable: onlyAvailable ?? this.onlyAvailable,
    sort: sort ?? this.sort,
    downPaymentPermille: downPaymentPermille ?? this.downPaymentPermille,
    annualRateBasisPoints: annualRateBasisPoints ?? this.annualRateBasisPoints,
    termYears: termYears ?? this.termYears,
    monthlyIncomePiasters: monthlyIncomePiasters ?? this.monthlyIncomePiasters,
    maxCompareSize: maxCompareSize,
  );

  List<String> get copyLines => <String>[
    'العقارات · ${sukoonFormatIntArV33(listings.length)} إعلانات، '
        'منها ${sukoonFormatIntArV33(availableCount)} متاحة',
    'الفلتر بيوري ${sukoonFormatIntArV33(filteredListings.length)} '
        'إعلانات مرتبة: ${sort.labelAr}',
    'متوسط سعر المتر المرجح للمتاح '
        '${SukoonMoneyV33(averagePricePerSqmPiasters).formatAr()}',
    for (final SukoonListingV33 l in filteredListings)
      '${l.titleAr} — ${l.districtAr}: ${l.price.formatAr()}، '
          'المتر ${l.pricePerSqm.formatAr()}، ${l.roomsAr}، '
          '${l.status.labelAr}',
    'المفضلة ${sukoonFormatIntArV33(favoriteIds.length)} بإجمالي '
        '${SukoonMoneyV33(favoritesTotalPiasters).formatAr()}',
    'المقارنة فيها ${sukoonFormatIntArV33(compareIds.length)} '
        'من ${sukoonFormatIntArV33(maxCompareSize)}',
    'التمويل: مقدم ${sukoonFormatPermilleArV33(downPaymentPermille)}، '
        'فايدة ${sukoonFormatBasisPointsArV33(annualRateBasisPoints)} '
        'سنويًا، على ${sukoonFormatIntArV33(termYears)} سنة',
  ];

  SukoonSlopAuditInput get auditInput => sukoonKitAuditInputV33(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'listings': _jsonList(listings, (SukoonListingV33 l) => l.toJson()),
    'favoriteIds': favoriteIds.toList()..sort(),
    'compareIds': compareIds,
    'viewedIds': viewedIds.toList()..sort(),
    'kindFilter': kindFilter?.name,
    'districtFilter': districtFilter,
    'maxPricePiasters': maxPricePiasters,
    'minRooms': minRooms,
    'onlyAvailable': onlyAvailable,
    'sort': sort.name,
    'downPaymentPermille': downPaymentPermille,
    'annualRateBasisPoints': annualRateBasisPoints,
    'termYears': termYears,
    'monthlyIncomePiasters': monthlyIncomePiasters,
    'maxCompareSize': maxCompareSize,
  };

  factory SukoonRealEstateStateV33.fromJson(Map<String, Object?> json) =>
      SukoonRealEstateStateV33(
        listings: _fromJsonList(json['listings'], SukoonListingV33.fromJson),
        favoriteIds: _stringSet(json['favoriteIds']),
        compareIds: _stringList(json['compareIds']),
        viewedIds: _stringSet(json['viewedIds']),
        kindFilter: json['kindFilter'] == null
            ? null
            : SukoonListingKindV33.values.byName(json['kindFilter']! as String),
        districtFilter: json['districtFilter'] as String?,
        maxPricePiasters: (json['maxPricePiasters'] as num?)?.toInt(),
        minRooms: (json['minRooms'] as num?)?.toInt() ?? 0,
        onlyAvailable: (json['onlyAvailable'] as bool?) ?? false,
        sort: json['sort'] == null
            ? SukoonListingSortV33.pricePerSqmAsc
            : SukoonListingSortV33.values.byName(json['sort']! as String),
        downPaymentPermille:
            (json['downPaymentPermille'] as num?)?.toInt() ?? 300,
        annualRateBasisPoints:
            (json['annualRateBasisPoints'] as num?)?.toInt() ?? 1400,
        termYears: (json['termYears'] as num?)?.toInt() ?? 20,
        monthlyIncomePiasters:
            (json['monthlyIncomePiasters'] as num?)?.toInt() ?? 12500000,
        maxCompareSize: (json['maxCompareSize'] as num?)?.toInt() ?? 3,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonRealEstateStateV33 &&
      _listEq(other.listings, listings) &&
      _listEq(other.compareIds, compareIds) &&
      other.kindFilter == kindFilter &&
      other.districtFilter == districtFilter &&
      other.maxPricePiasters == maxPricePiasters &&
      other.minRooms == minRooms &&
      other.onlyAvailable == onlyAvailable &&
      other.sort == sort &&
      other.downPaymentPermille == downPaymentPermille &&
      other.annualRateBasisPoints == annualRateBasisPoints &&
      other.termYears == termYears &&
      other.monthlyIncomePiasters == monthlyIncomePiasters &&
      other.maxCompareSize == maxCompareSize;

  @override
  int get hashCode => Object.hash(
    Object.hashAll(listings),
    Object.hashAll(compareIds),
    kindFilter,
    districtFilter,
    maxPricePiasters,
    sort,
    downPaymentPermille,
    termYears,
  );
}

/// Deterministic sample: ٧ إعلانات، خمسة متاحة وواحد محجوز
/// وواحد اتباع، مفضلتين واتنين في المقارنة. Sample data with
/// illustrative prices, labelled as such in the demo.
SukoonRealEstateStateV33 sukoonRealEstateSampleV33() =>
    SukoonRealEstateStateV33(
      listings: const <SukoonListingV33>[
        SukoonListingV33(
          id: 'l1',
          titleAr: 'شقة هادية بإطلالة مفتوحة',
          districtAr: 'التجمع الخامس',
          cityAr: 'القاهرة',
          kind: SukoonListingKindV33.apartment,
          status: SukoonListingStatusV33.available,
          pricePiasters: 485000000,
          areaSqm: 145,
          rooms: 3,
          bathrooms: 2,
          floor: 4,
          finishingAr: 'تشطيب كامل',
          listedDaysAgo: 3,
          baseViews: 1840,
          baseFavorites: 96,
        ),
        SukoonListingV33(
          id: 'l2',
          titleAr: 'شقة قريبة من المترو',
          districtAr: 'مدينة نصر',
          cityAr: 'القاهرة',
          kind: SukoonListingKindV33.apartment,
          status: SukoonListingStatusV33.available,
          pricePiasters: 320000000,
          areaSqm: 118,
          rooms: 3,
          bathrooms: 1,
          floor: 7,
          finishingAr: 'تشطيب كامل',
          listedDaysAgo: 6,
          baseViews: 2215,
          baseFavorites: 121,
        ),
        SukoonListingV33(
          id: 'l3',
          titleAr: 'فيلا بحديقة خاصة',
          districtAr: 'الشيخ زايد',
          cityAr: 'الجيزة',
          kind: SukoonListingKindV33.villa,
          status: SukoonListingStatusV33.available,
          pricePiasters: 1275000000,
          areaSqm: 340,
          rooms: 5,
          bathrooms: 4,
          finishingAr: 'تشطيب فاخر',
          listedDaysAgo: 12,
          baseViews: 987,
          baseFavorites: 64,
        ),
        SukoonListingV33(
          id: 'l4',
          titleAr: 'استوديو لشخص أو اتنين',
          districtAr: 'وسط البلد',
          cityAr: 'القاهرة',
          kind: SukoonListingKindV33.studio,
          status: SukoonListingStatusV33.available,
          pricePiasters: 145000000,
          areaSqm: 52,
          rooms: 1,
          bathrooms: 1,
          floor: 2,
          finishingAr: 'مفروش',
          listedDaysAgo: 1,
          baseViews: 3120,
          baseFavorites: 203,
        ),
        SukoonListingV33(
          id: 'l5',
          titleAr: 'دوبلكس بسطح خاص',
          districtAr: 'المعادي',
          cityAr: 'القاهرة',
          kind: SukoonListingKindV33.duplex,
          status: SukoonListingStatusV33.reserved,
          pricePiasters: 790000000,
          areaSqm: 230,
          rooms: 4,
          bathrooms: 3,
          floor: 9,
          finishingAr: 'تشطيب كامل',
          listedDaysAgo: 20,
          baseViews: 1450,
          baseFavorites: 88,
        ),
        SukoonListingV33(
          id: 'l6',
          titleAr: 'شقة في عمارة قديمة متجددة',
          districtAr: 'مصر الجديدة',
          cityAr: 'القاهرة',
          kind: SukoonListingKindV33.apartment,
          status: SukoonListingStatusV33.sold,
          pricePiasters: 410000000,
          areaSqm: 132,
          rooms: 3,
          bathrooms: 2,
          floor: 3,
          finishingAr: 'تشطيب كامل',
          listedDaysAgo: 45,
          baseViews: 4022,
          baseFavorites: 176,
        ),
        SukoonListingV33(
          id: 'l7',
          titleAr: 'قطعة أرض على شارع رئيسي',
          districtAr: 'العاصمة الإدارية',
          cityAr: 'القاهرة',
          kind: SukoonListingKindV33.land,
          status: SukoonListingStatusV33.available,
          pricePiasters: 260000000,
          areaSqm: 400,
          rooms: 0,
          bathrooms: 0,
          finishingAr: 'أرض فضاء',
          listedDaysAgo: 9,
          baseViews: 764,
          baseFavorites: 41,
        ),
      ],
      favoriteIds: const <String>{'l1', 'l3'},
      compareIds: const <String>['l1', 'l2'],
      viewedIds: const <String>{'l1'},
    );

/// Owns the real-estate mutations: favourite/compare/viewed
/// edges, filters and sort, and the mortgage assumptions.
/// Out-of-range assumptions are refused, never clamped silently.
class SukoonRealEstateControllerV33 extends ChangeNotifier {
  SukoonRealEstateControllerV33([SukoonRealEstateStateV33? initial])
    : _state = initial ?? sukoonRealEstateSampleV33();

  SukoonRealEstateStateV33 _state;
  SukoonRealEstateStateV33 get state => _state;

  void _replace(SukoonRealEstateStateV33 next) {
    _state = next;
    notifyListeners();
  }

  bool toggleFavorite(String listingId) {
    if (_state.listingById(listingId) == null) return false;
    final Set<String> next = <String>{..._state.favoriteIds};
    if (!next.remove(listingId)) next.add(listingId);
    _replace(_state.copyWith(favoriteIds: next));
    return true;
  }

  /// Adds/removes from the compare tray with a named result: a
  /// full tray refuses the fourth listing by name.
  SukoonCompareResultV33 toggleCompare(String listingId) {
    if (_state.listingById(listingId) == null) {
      return SukoonCompareResultV33.unknownListing;
    }
    if (_state.isCompared(listingId)) {
      _replace(
        _state.copyWith(
          compareIds: <String>[
            for (final String id in _state.compareIds)
              if (id != listingId) id,
          ],
        ),
      );
      return SukoonCompareResultV33.removed;
    }
    if (_state.compareIsFull) return SukoonCompareResultV33.compareFull;
    _replace(
      _state.copyWith(compareIds: <String>[..._state.compareIds, listingId]),
    );
    return SukoonCompareResultV33.added;
  }

  /// Records your view; the shown view count gains exactly one,
  /// and viewing again does not count twice.
  bool markViewed(String listingId) {
    if (_state.listingById(listingId) == null || _state.isViewed(listingId)) {
      return false;
    }
    _replace(
      _state.copyWith(viewedIds: <String>{..._state.viewedIds, listingId}),
    );
    return true;
  }

  void setKindFilter(SukoonListingKindV33? kind) {
    if (kind == _state.kindFilter) return;
    _replace(
      kind == null
          ? _state.copyWith(clearKindFilter: true)
          : _state.copyWith(kindFilter: kind),
    );
  }

  void setDistrictFilter(String? districtAr) {
    if (districtAr == _state.districtFilter) return;
    _replace(
      districtAr == null
          ? _state.copyWith(clearDistrictFilter: true)
          : _state.copyWith(districtFilter: districtAr),
    );
  }

  bool setMaxPricePiasters(int? piasters) {
    if (piasters != null && piasters < 0) return false;
    if (piasters == _state.maxPricePiasters) return true;
    _replace(
      piasters == null
          ? _state.copyWith(clearMaxPrice: true)
          : _state.copyWith(maxPricePiasters: piasters),
    );
    return true;
  }

  bool setMinRooms(int rooms) {
    if (rooms < 0) return false;
    if (rooms == _state.minRooms) return true;
    _replace(_state.copyWith(minRooms: rooms));
    return true;
  }

  void setOnlyAvailable(bool only) {
    if (only == _state.onlyAvailable) return;
    _replace(_state.copyWith(onlyAvailable: only));
  }

  void setSort(SukoonListingSortV33 sort) {
    if (sort == _state.sort) return;
    _replace(_state.copyWith(sort: sort));
  }

  void clearFilters() {
    if (!_state.hasActiveFilters) return;
    _replace(
      _state.copyWith(
        clearKindFilter: true,
        clearDistrictFilter: true,
        clearMaxPrice: true,
        minRooms: 0,
        onlyAvailable: false,
      ),
    );
  }

  /// Down payment permille, ٠..٩٠٠. Outside is refused.
  bool setDownPaymentPermille(int permille) {
    if (permille < 0 || permille > 900) return false;
    if (permille == _state.downPaymentPermille) return true;
    _replace(_state.copyWith(downPaymentPermille: permille));
    return true;
  }

  /// Annual rate basis points, ٠..٥٠٠٠ (٥٠٪). Outside refused.
  bool setAnnualRateBasisPoints(int basisPoints) {
    if (basisPoints < 0 || basisPoints > 5000) return false;
    if (basisPoints == _state.annualRateBasisPoints) return true;
    _replace(_state.copyWith(annualRateBasisPoints: basisPoints));
    return true;
  }

  /// Term in whole years, ١..٣٠. Outside is refused.
  bool setTermYears(int years) {
    if (years < 1 || years > 30) return false;
    if (years == _state.termYears) return true;
    _replace(_state.copyWith(termYears: years));
    return true;
  }

  bool setMonthlyIncomePiasters(int piasters) {
    if (piasters < 0) return false;
    if (piasters == _state.monthlyIncomePiasters) return true;
    _replace(_state.copyWith(monthlyIncomePiasters: piasters));
    return true;
  }

  void reset(SukoonRealEstateStateV33 next) => _replace(next);
}

// ---------------------------------------------------------------------------
// The complete kit map — all twelve kits, v30 through v33
// ---------------------------------------------------------------------------

/// One row of the kit map: a domain, the version that turned it
/// into a working ledger kit, its class names, and the app
/// template that covers it — or an honest null when no template
/// exists yet for that domain.
@immutable
class SukoonKitMapEntryV33 {
  const SukoonKitMapEntryV33({
    required this.domainId,
    required this.labelAr,
    required this.version,
    required this.kitClassName,
    required this.stateClassName,
    required this.controllerClassName,
    required this.noteAr,
    this.templateId,
    this.templateLabelAr,
    this.templateAppNameAr,
    this.templateVersion,
  });

  /// Stable domain id: `health`, `news`, `realEstate`, …
  final String domainId;
  final String labelAr;

  /// Sukoon version that shipped this kit (30..33).
  final int version;
  final String kitClassName;
  final String stateClassName;
  final String controllerClassName;
  final String noteAr;

  /// Template covering this domain, when one honestly exists.
  final String? templateId;
  final String? templateLabelAr;
  final String? templateAppNameAr;
  final int? templateVersion;

  bool get hasTemplate => templateId != null;

  String get versionLabelAr => 'الإصدار ${sukoonFormatIntArV33(version)}';

  String get templateLineAr => hasTemplate
      ? 'القالب: $templateLabelAr «$templateAppNameAr» '
            '(الإصدار ${sukoonFormatIntArV33(templateVersion!)})'
      : 'لسه مفيش قالب تطبيق للدومين ده — الكيت موجودة لوحدها';

  Map<String, Object?> toJson() => <String, Object?>{
    'domainId': domainId,
    'labelAr': labelAr,
    'version': version,
    'kitClassName': kitClassName,
    'stateClassName': stateClassName,
    'controllerClassName': controllerClassName,
    'noteAr': noteAr,
    'templateId': templateId,
    'templateLabelAr': templateLabelAr,
    'templateAppNameAr': templateAppNameAr,
    'templateVersion': templateVersion,
  };

  @override
  bool operator ==(Object other) =>
      other is SukoonKitMapEntryV33 &&
      other.domainId == domainId &&
      other.version == version &&
      other.kitClassName == kitClassName &&
      other.templateId == templateId;

  @override
  int get hashCode => Object.hash(domainId, version, kitClassName, templateId);
}

/// The complete map of Sukoon's twelve interactive ledger kits:
/// v30 health/travel/food, v31 education/finance/productivity,
/// v32 social/commerce/media, v33 news/sports/real-estate.
///
/// Template coverage is stated honestly: health/travel/food
/// templates shipped in v31, education in v30, social/commerce/
/// media in v32, news/sports/real-estate in v33 — while finance
/// and productivity have kits but no app template yet. The v30
/// store and agent templates are template-only domains (no
/// ledger kit), listed in [templateOnlyAr] so nothing is lost.
abstract final class SukoonKitMapV33 {
  static const List<SukoonKitMapEntryV33> entries = <SukoonKitMapEntryV33>[
    SukoonKitMapEntryV33(
      domainId: 'health',
      labelAr: 'الصحة',
      version: 30,
      kitClassName: 'SukoonHealthKitV30',
      stateClassName: 'SukoonHealthStateV30',
      controllerClassName: 'SukoonHealthControllerV30',
      noteAr: 'خطوات ونوم وماء وجرعات، بسجل يومي',
      templateId: 'health',
      templateLabelAr: 'تطبيق صحة',
      templateAppNameAr: 'سكون صحة',
      templateVersion: 31,
    ),
    SukoonKitMapEntryV33(
      domainId: 'travel',
      labelAr: 'السفر',
      version: 30,
      kitClassName: 'SukoonTravelKitV30',
      stateClassName: 'SukoonTravelStateV30',
      controllerClassName: 'SukoonTravelControllerV30',
      noteAr: 'خط سير وميزانية وقائمة تجهيز وعدّ تنازلي',
      templateId: 'travel',
      templateLabelAr: 'تطبيق سفر',
      templateAppNameAr: 'سكون سفر',
      templateVersion: 31,
    ),
    SukoonKitMapEntryV33(
      domainId: 'food',
      labelAr: 'الطعام',
      version: 30,
      kitClassName: 'SukoonFoodKitV30',
      stateClassName: 'SukoonFoodStateV30',
      controllerClassName: 'SukoonFoodControllerV30',
      noteAr: 'قائمة وسلة وحساب دقيق وتتبع طلب',
      templateId: 'food',
      templateLabelAr: 'تطبيق أكل',
      templateAppNameAr: 'سكون أكل',
      templateVersion: 31,
    ),
    SukoonKitMapEntryV33(
      domainId: 'education',
      labelAr: 'التعليم',
      version: 31,
      kitClassName: 'SukoonEducationKitV31',
      stateClassName: 'SukoonEducationStateV31',
      controllerClassName: 'SukoonEducationControllerV31',
      noteAr: 'دروس واختبار وسلسلة مذاكرة ومراجعة مجدولة',
      templateId: 'education',
      templateLabelAr: 'تطبيق تعليم',
      templateAppNameAr: 'سكون تعليم',
      templateVersion: 30,
    ),
    SukoonKitMapEntryV33(
      domainId: 'finance',
      labelAr: 'المالية',
      version: 31,
      kitClassName: 'SukoonFinanceKitV31',
      stateClassName: 'SukoonFinanceStateV31',
      controllerClassName: 'SukoonFinanceControllerV31',
      noteAr: 'ميزانية بالقرش ومعاملات وهدف ادخار',
    ),
    SukoonKitMapEntryV33(
      domainId: 'productivity',
      labelAr: 'الإنتاجية',
      version: 31,
      kitClassName: 'SukoonProductivityKitV31',
      stateClassName: 'SukoonProductivityStateV31',
      controllerClassName: 'SukoonProductivityControllerV31',
      noteAr: 'مهام بأولويات وجلسات تركيز ولوحة متابعة',
    ),
    SukoonKitMapEntryV33(
      domainId: 'social',
      labelAr: 'التواصل',
      version: 32,
      kitClassName: 'SukoonSocialKitV32',
      stateClassName: 'SukoonSocialStateV32',
      controllerClassName: 'SukoonSocialControllerV32',
      noteAr: 'منشورات ومتابعة وإعجاب وحفظ وتعليقات محسوبة',
      templateId: 'social',
      templateLabelAr: 'تطبيق تواصل',
      templateAppNameAr: 'سكون تواصل',
      templateVersion: 32,
    ),
    SukoonKitMapEntryV33(
      domainId: 'commerce',
      labelAr: 'التجارة',
      version: 32,
      kitClassName: 'SukoonCommerceKitV32',
      stateClassName: 'SukoonCommerceStateV32',
      controllerClassName: 'SukoonCommerceControllerV32',
      noteAr: 'كتالوج وسلة بالقرش وخصم وشحن وضريبة وطلب مجمّد',
      templateId: 'commerce',
      templateLabelAr: 'تطبيق تجارة',
      templateAppNameAr: 'سكون تجارة',
      templateVersion: 32,
    ),
    SukoonKitMapEntryV33(
      domainId: 'media',
      labelAr: 'الميديا',
      version: 32,
      kitClassName: 'SukoonMediaKitV32',
      stateClassName: 'SukoonMediaStateV32',
      controllerClassName: 'SukoonMediaControllerV32',
      noteAr: 'قائمة تشغيل وقوائم وتنزيلات ببايتات مضبوطة',
      templateId: 'media',
      templateLabelAr: 'تطبيق ميديا',
      templateAppNameAr: 'سكون ميديا',
      templateVersion: 32,
    ),
    SukoonKitMapEntryV33(
      domainId: 'news',
      labelAr: 'الأخبار',
      version: 33,
      kitClassName: 'SukoonNewsKitV33',
      stateClassName: 'SukoonNewsStateV33',
      controllerClassName: 'SukoonNewsControllerV33',
      noteAr: 'مقالات وتصنيفات وتقدم قراءة وملخص ومصادر معلنة',
      templateId: 'news',
      templateLabelAr: 'تطبيق أخبار',
      templateAppNameAr: 'سكون أخبار',
      templateVersion: 33,
    ),
    SukoonKitMapEntryV33(
      domainId: 'sports',
      labelAr: 'الرياضة',
      version: 33,
      kitClassName: 'SukoonSportsKitV33',
      stateClassName: 'SukoonSportsStateV33',
      controllerClassName: 'SukoonSportsControllerV33',
      noteAr: 'نتائج من أحداثها وجدول محسوب ودقيقة حية',
      templateId: 'sports',
      templateLabelAr: 'تطبيق رياضة',
      templateAppNameAr: 'سكون رياضة',
      templateVersion: 33,
    ),
    SukoonKitMapEntryV33(
      domainId: 'realEstate',
      labelAr: 'العقارات',
      version: 33,
      kitClassName: 'SukoonRealEstateKitV33',
      stateClassName: 'SukoonRealEstateStateV33',
      controllerClassName: 'SukoonRealEstateControllerV33',
      noteAr: 'إعلانات بالقرش وسعر متر وتمويل بأعداد صحيحة',
      templateId: 'real-estate',
      templateLabelAr: 'تطبيق عقارات',
      templateAppNameAr: 'سكون عقارات',
      templateVersion: 33,
    ),
  ];

  /// Template-only domains: full app templates with no ledger
  /// kit behind them, named so the map stays complete.
  static const List<String> templateOnlyAr = <String>[
    'تطبيق متجر «سكون متجر» — قالب الإصدار ٣٠، من غير كيت دفترية',
    'تطبيق وكيل ذكاء «سكون وكيل» — قالب الإصدار ٣٠، من غير كيت دفترية',
  ];

  static int get count => entries.length;

  static List<String> get domainIds => <String>[
    for (final SukoonKitMapEntryV33 e in entries) e.domainId,
  ];

  static SukoonKitMapEntryV33? byDomain(String domainId) {
    for (final SukoonKitMapEntryV33 e in entries) {
      if (e.domainId == domainId) return e;
    }
    return null;
  }

  static List<SukoonKitMapEntryV33> byVersion(int version) =>
      <SukoonKitMapEntryV33>[
        for (final SukoonKitMapEntryV33 e in entries)
          if (e.version == version) e,
      ];

  static int get withTemplateCount =>
      entries.where((SukoonKitMapEntryV33 e) => e.hasTemplate).length;

  static List<SukoonKitMapEntryV33> get withoutTemplate =>
      <SukoonKitMapEntryV33>[
        for (final SukoonKitMapEntryV33 e in entries)
          if (!e.hasTemplate) e,
      ];

  static String get summaryAr =>
      'خريطة الكيتات كاملة: ${sukoonFormatIntArV33(count)} كيتات '
      'دفترية من الإصدار ٣٠ للإصدار ٣٣، منها '
      '${sukoonFormatIntArV33(withTemplateCount)} ليها قالب تطبيق '
      'كامل، و${sukoonFormatIntArV33(withoutTemplate.length)} '
      'لسه من غير قالب (${withoutTemplate.map((SukoonKitMapEntryV33 e) => e.labelAr).join(' و')}).';

  static List<String> get copyLines => <String>[
    summaryAr,
    for (final SukoonKitMapEntryV33 e in entries)
      '${e.labelAr} — ${e.versionLabelAr}: ${e.noteAr}. '
          '${e.templateLineAr}',
    ...templateOnlyAr,
  ];

  static SukoonSlopAuditInput get auditInput =>
      sukoonKitAuditInputV33(copyLines);

  static Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonKitsV33Version,
    'count': count,
    'withTemplateCount': withTemplateCount,
    'entries': _jsonList(entries, (SukoonKitMapEntryV33 e) => e.toJson()),
    'templateOnlyAr': templateOnlyAr,
  };
}

// ---------------------------------------------------------------------------
// Ledger widgets — calm solid surfaces; island pill is the functional glass
// ---------------------------------------------------------------------------

/// Petal corner (v26/v28 mark): three generous corners, one
/// tight bottom-end corner trailing the reading direction.
BorderRadiusDirectional _petalV33(double r) => BorderRadiusDirectional.only(
  topStart: Radius.circular(r),
  topEnd: Radius.circular(r),
  bottomStart: Radius.circular(r),
  bottomEnd: Radius.circular(r * 0.3),
);

class _SectionRuleV33 extends StatelessWidget {
  const _SectionRuleV33({
    required this.titleAr,
    required this.trailingAr,
    required this.palette,
  });

  final String titleAr;
  final String trailingAr;
  final SukoonV28Palette palette;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Text(titleAr, style: SukoonTypeScaleV26.title(palette.ink)),
        const SizedBox(width: 12),
        Expanded(child: Container(height: 1, color: palette.hairline)),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            trailingAr,
            textAlign: TextAlign.end,
            style: SukoonTypeScaleV26.caption(palette.muted)
                .copyWith(height: 1.8),
          ),
        ),
      ],
    );
  }
}

/// Computed progress bar: solid track, sage fill, petal corner,
/// 86% measure for the ledger asymmetry. [fraction] is capped
/// for drawing only; labels keep the honest figure.
class _ProgressBarV33 extends StatelessWidget {
  const _ProgressBarV33({required this.fraction, required this.palette});

  final double fraction;
  final SukoonV28Palette palette;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: 0.86,
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        height: 8,
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: _petalV33(8),
          border: Border.all(color: palette.hairline),
        ),
        child: FractionallySizedBox(
          widthFactor: fraction.clamp(0.0, 1.0),
          alignment: AlignmentDirectional.centerStart,
          child: Container(
            decoration: BoxDecoration(
              color: palette.accent,
              borderRadius: _petalV33(8),
            ),
          ),
        ),
      ),
    );
  }
}

/// A 48px tap chip with a written label. Text, not icons.
class _TapChipV33 extends StatelessWidget {
  const _TapChipV33({
    super.key,
    required this.labelAr,
    required this.palette,
    required this.onTap,
    this.filled = false,
  });

  final String labelAr;
  final SukoonV28Palette palette;
  final VoidCallback? onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: labelAr,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 10),
          decoration: BoxDecoration(
            color: filled ? palette.buttonBackground : palette.surface,
            borderRadius: _petalV33(20),
            border: Border.all(
              color: filled ? palette.buttonBackground : palette.hairline,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SukoonSeedMarkV26(size: 7, color: palette.seed),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  labelAr,
                  style: SukoonTypeScaleV26.title(
                    filled ? palette.buttonForeground : palette.ink,
                  ).copyWith(fontSize: 15, height: 1.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A ledger row: title, note, trailing value, optional tap and
/// an optional chip row under it (read/save, follow, compare…).
class _LedgerRowV33 extends StatelessWidget {
  const _LedgerRowV33({
    super.key,
    required this.labelAr,
    required this.noteAr,
    required this.valueAr,
    required this.palette,
    this.onTap,
    this.chips = const <Widget>[],
    this.showHairline = true,
    this.valueAccent = false,
  });

  final String labelAr;
  final String noteAr;
  final String valueAr;
  final SukoonV28Palette palette;
  final VoidCallback? onTap;
  final List<Widget> chips;
  final bool showHairline;
  final bool valueAccent;

  @override
  Widget build(BuildContext context) {
    final Widget row = Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsetsDirectional.fromSTEB(2, 12, 2, 12),
      decoration: BoxDecoration(
        border: showHairline
            ? Border(bottom: BorderSide(color: palette.hairline))
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      labelAr,
                      style: SukoonTypeScaleV26.title(palette.ink)
                          .copyWith(fontSize: 16, height: 1.8),
                    ),
                    Text(
                      noteAr,
                      style: SukoonTypeScaleV26.caption(palette.muted)
                          .copyWith(height: 1.8),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  valueAr,
                  textAlign: TextAlign.end,
                  style: SukoonTypeScaleV26.ledgerValue(
                    valueAccent ? palette.accent : palette.ink,
                  ).copyWith(fontSize: 16, height: 1.8),
                ),
              ),
            ],
          ),
          if (chips.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: chips),
          ],
        ],
      ),
    );
    if (onTap == null) return row;
    return Semantics(
      button: true,
      label: '$labelAr $valueAr',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: row,
      ),
    );
  }
}

/// Shared kit scaffold: solid ground, island pill with the one
/// live fact, editorial header, then the kit's ledger blocks.
class _KitScaffoldV33 extends StatelessWidget {
  const _KitScaffoldV33({
    required this.palette,
    required this.islandAr,
    required this.eyebrowAr,
    required this.titleAr,
    required this.ledeAr,
    required this.numeral,
    required this.children,
  });

  final SukoonV28Palette palette;
  final String islandAr;
  final String eyebrowAr;
  final String titleAr;
  final String ledeAr;
  final String numeral;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: palette.background,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
          children: <Widget>[
            SukoonIslandPillV28(textAr: islandAr, palette: palette),
            const SizedBox(height: 24),
            SukoonEditorialHeaderV28(
              eyebrow: eyebrowAr,
              title: titleAr,
              lede: ledeAr,
              numeral: numeral,
              palette: palette,
            ),
            const SizedBox(height: 24),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// Base state plumbing shared by the three kits: own or borrow
/// the controller, rebuild on notify, dispose only if owned.
abstract class _KitStateV33<W extends StatefulWidget, C extends ChangeNotifier>
    extends State<W> {
  late final C controller;
  late final bool _owns;

  C createController();
  C? get providedController;

  @override
  void initState() {
    super.initState();
    _owns = providedController == null;
    controller = providedController ?? createController();
    controller.addListener(_onChanged);
  }

  @override
  void dispose() {
    controller.removeListener(_onChanged);
    if (_owns) controller.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }
}

/// The news kit as an interactive ledger: reading-progress hero,
/// category filter chips with derived counts, article rows with
/// source-trust labels and read/save/bookmark/digest chips, the
/// digest queue with its remaining minutes, and source rows
/// with follow chips.
///
/// Pass [controller] to own the state; omit it and the kit runs
/// on the sample internally. [onEventAr] receives one Arabic
/// line per meaningful action.
class SukoonNewsKitV33 extends StatefulWidget {
  const SukoonNewsKitV33({
    super.key,
    this.controller,
    this.dark = false,
    this.onEventAr,
  });

  final SukoonNewsControllerV33? controller;
  final bool dark;
  final ValueChanged<String>? onEventAr;

  @override
  State<SukoonNewsKitV33> createState() => _SukoonNewsKitV33State();
}

class _SukoonNewsKitV33State
    extends _KitStateV33<SukoonNewsKitV33, SukoonNewsControllerV33> {
  @override
  SukoonNewsControllerV33 createController() => SukoonNewsControllerV33();

  @override
  SukoonNewsControllerV33? get providedController => widget.controller;

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette palette = SukoonV28Palette.of(widget.dark);
    final SukoonNewsStateV33 s = controller.state;
    final List<SukoonArticleV33> shown = s.visibleArticles;
    return _KitScaffoldV33(
      palette: palette,
      islandAr:
          'خلّصت ${sukoonFormatIntArV33(s.finishedCount)} من '
          '${sukoonFormatIntArV33(s.articles.length)} · الملخص '
          '${sukoonFormatIntArV33(s.digestQueueIds.length)}',
      eyebrowAr: 'سكون · الإصدار ٣٣ · الأخبار',
      titleAr:
          'قريت ${sukoonFormatPermilleArV33(s.overallProgressPermille)} '
          'من سجل الأخبار',
      ledeAr:
          'كل عدد هنا محسوب: القراءات والحفظ أساس مسجل زائد اللي '
          'عملته أنت، وتقدم القراءة بالكلمة وبالألف. وصف المصدر '
          'مكتوب جنب كل خبر — ده تعريف بالمصدر مش ضمان لصحة الخبر. '
          'بيانات تجريبية، والأزرار بتغيّر السجل فعلًا.',
      numeral: '33',
      children: <Widget>[
        SukoonHeroTileV28(
          label:
              'خلّصت ${sukoonFormatIntArV33(s.finishedCount)} مقالات، '
              'وبدأت ${sukoonFormatIntArV33(s.startedCount)}، '
              'ولسه ${sukoonFormatIntArV33(s.unreadCount)}',
          value:
              '${sukoonFormatIntArV33(s.totalReadWords)} من '
              '${sukoonFormatIntArV33(s.totalWords)} كلمة',
          caption:
              'محفوظ ${sukoonFormatIntArV33(s.savedCount)} '
              '(${sukoonFormatPermilleArV33(s.savedPermille)}) · '
              'علامة مفضلة على '
              '${sukoonFormatIntArV33(s.bookmarkedCount)}',
          palette: palette,
        ),
        const SizedBox(height: 12),
        _ProgressBarV33(
          fraction: s.overallProgressPermille / 1000,
          palette: palette,
        ),
        const SizedBox(height: 28),
        _SectionRuleV33(
          titleAr: 'التصنيفات',
          trailingAr: s.selectedCategory == null
              ? 'بيوري الكل: ${sukoonFormatIntArV33(shown.length)} مقالات'
              : '${s.selectedCategory!.labelAr}: '
                    '${sukoonFormatIntArV33(shown.length)} مقالات',
          palette: palette,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            _TapChipV33(
              key: const ValueKey<String>('v33-news-cat-all'),
              labelAr: 'الكل (${sukoonFormatIntArV33(s.articles.length)})',
              palette: palette,
              filled: s.selectedCategory == null,
              onTap: () {
                controller.selectCategory(null);
                widget.onEventAr?.call('الفلتر بقى بيوري كل التصنيفات');
              },
            ),
            for (final SukoonNewsCategoryV33 c in SukoonNewsCategoryV33.values)
              if (s.countIn(c) > 0)
                _TapChipV33(
                  key: ValueKey<String>('v33-news-cat-${c.name}'),
                  labelAr:
                      '${c.labelAr} (${sukoonFormatIntArV33(s.countIn(c))})',
                  palette: palette,
                  filled: s.selectedCategory == c,
                  onTap: () {
                    controller.selectCategory(c);
                    widget.onEventAr?.call(
                      'الفلتر بقى ${c.labelAr}: '
                      '${sukoonFormatIntArV33(controller.state.visibleArticles.length)} مقالات',
                    );
                  },
                ),
          ],
        ),
        const SizedBox(height: 28),
        _SectionRuleV33(
          titleAr: 'المقالات',
          trailingAr: 'الأحدث أولًا، ووصف المصدر مكتوب',
          palette: palette,
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < shown.length; i++)
          _LedgerRowV33(
            key: ValueKey<String>('v33-article-${shown[i].id}'),
            labelAr: shown[i].titleAr,
            noteAr:
                '${s.sourceById(shown[i].sourceId)!.nameAr} · '
                '${s.sourceById(shown[i].sourceId)!.trust.labelAr} · '
                '${sukoonFormatAgeArV33(shown[i].minutesAgo)} · '
                '${shown[i].summaryAr}',
            valueAr: s.isFinished(shown[i].id)
                ? 'خلّصته · قراءات '
                      '${sukoonFormatIntArV33(s.readsOf(shown[i]))}'
                : 'تقدم '
                      '${sukoonFormatPermilleArV33(s.progressPermilleOf(shown[i].id))} · '
                      'باقي ${sukoonFormatMinutesArV33(s.remainingMinutesOf(shown[i].id))}',
            palette: palette,
            showHairline: i < shown.length - 1,
            chips: <Widget>[
              _TapChipV33(
                key: ValueKey<String>('v33-read-${shown[i].id}'),
                labelAr: s.isFinished(shown[i].id)
                    ? 'اقرأ من الأول'
                    : 'اقرأ دقيقة',
                palette: palette,
                filled: s.isFinished(shown[i].id),
                onTap: () {
                  if (controller.state.isFinished(shown[i].id)) {
                    controller.resetProgress(shown[i].id);
                    widget.onEventAr?.call('رجع المقال لغير مقروء');
                  } else {
                    controller.advanceReading(shown[i].id);
                    widget.onEventAr?.call(
                      'تقدم المقال بقى '
                      '${sukoonFormatPermilleArV33(controller.state.progressPermilleOf(shown[i].id))}',
                    );
                  }
                },
              ),
              _TapChipV33(
                key: ValueKey<String>('v33-finish-${shown[i].id}'),
                labelAr: 'خلّص قراءته',
                palette: palette,
                onTap: s.isFinished(shown[i].id)
                    ? null
                    : () {
                        controller.markRead(shown[i].id);
                        widget.onEventAr?.call(
                          'خلّصت المقال — قراءاته بقت '
                          '${sukoonFormatIntArV33(controller.state.readsOf(controller.state.articleById(shown[i].id)!))}',
                        );
                      },
              ),
              _TapChipV33(
                key: ValueKey<String>('v33-save-${shown[i].id}'),
                labelAr: s.isSaved(shown[i].id) ? 'شيل الحفظ' : 'احفظ',
                palette: palette,
                filled: s.isSaved(shown[i].id),
                onTap: () {
                  controller.toggleSave(shown[i].id);
                  widget.onEventAr?.call(
                    controller.state.isSaved(shown[i].id)
                        ? 'اتحفظ المقال — حفظه بقى '
                              '${sukoonFormatIntArV33(controller.state.savesOf(controller.state.articleById(shown[i].id)!))}'
                        : 'اتشال المقال من المحفوظ',
                  );
                },
              ),
              _TapChipV33(
                key: ValueKey<String>('v33-bookmark-${shown[i].id}'),
                labelAr: s.isBookmarked(shown[i].id)
                    ? 'شيل العلامة'
                    : 'علامة مفضلة',
                palette: palette,
                filled: s.isBookmarked(shown[i].id),
                onTap: () {
                  controller.toggleBookmark(shown[i].id);
                  widget.onEventAr?.call(
                    controller.state.isBookmarked(shown[i].id)
                        ? 'اتعلم المقال كمفضل'
                        : 'اتشالت العلامة',
                  );
                },
              ),
              _TapChipV33(
                key: ValueKey<String>('v33-digest-${shown[i].id}'),
                labelAr: s.isInDigest(shown[i].id)
                    ? 'شيل من الملخص'
                    : 'ضيف للملخص',
                palette: palette,
                filled: s.isInDigest(shown[i].id),
                onTap: () {
                  if (controller.state.isInDigest(shown[i].id)) {
                    controller.removeFromDigest(shown[i].id);
                    widget.onEventAr?.call('اتشال المقال من الملخص');
                  } else {
                    final SukoonDigestResultV33 r = controller.addToDigest(
                      shown[i].id,
                    );
                    widget.onEventAr?.call(r.labelAr);
                  }
                },
              ),
            ],
          ),
        const SizedBox(height: 28),
        _SectionRuleV33(
          titleAr: 'ملخص القراءة',
          trailingAr:
              '${sukoonFormatIntArV33(s.digestQueueIds.length)} من '
              '${sukoonFormatIntArV33(s.maxDigestSize)} · باقي '
              '${sukoonFormatMinutesArV33(s.digestRemainingMinutes)}',
          palette: palette,
        ),
        const SizedBox(height: 8),
        if (s.digestArticles.isEmpty)
          Text(
            'الملخص فاضي — ضيف مقالات من فوق وهتتقرأ بالترتيب ده.',
            style: SukoonTypeScaleV26.body(palette.ink).copyWith(height: 1.8),
          ),
        for (int i = 0; i < s.digestArticles.length; i++)
          _LedgerRowV33(
            key: ValueKey<String>('v33-digest-row-${s.digestArticles[i].id}'),
            labelAr:
                '${sukoonFormatIntArV33(i + 1)}. '
                '${s.digestArticles[i].titleAr}',
            noteAr:
                '${s.digestArticles[i].category.labelAr} · '
                '${s.sourceById(s.digestArticles[i].sourceId)!.trust.labelAr}',
            valueAr:
                'باقي '
                '${sukoonFormatMinutesArV33(s.remainingMinutesOf(s.digestArticles[i].id))} '
                'من ${sukoonFormatMinutesArV33(s.digestArticles[i].readingMinutes)}',
            palette: palette,
            showHairline: i < s.digestArticles.length - 1,
            chips: <Widget>[
              _TapChipV33(
                key: ValueKey<String>(
                  'v33-digest-up-${s.digestArticles[i].id}',
                ),
                labelAr: 'قدّمه',
                palette: palette,
                onTap: i == 0
                    ? null
                    : () {
                        controller.moveInDigest(s.digestArticles[i].id, -1);
                        widget.onEventAr?.call('اتقدم المقال في الملخص');
                      },
              ),
            ],
          ),
        const SizedBox(height: 28),
        _SectionRuleV33(
          titleAr: 'المصادر',
          trailingAr: 'الوصف تعريف بالمصدر، مش حكم على الخبر',
          palette: palette,
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < s.sources.length; i++)
          _LedgerRowV33(
            key: ValueKey<String>('v33-source-${s.sources[i].id}'),
            labelAr: s.sources[i].nameAr,
            noteAr:
                '${s.sources[i].trust.labelAr} — '
                '${s.sources[i].trust.noteAr}',
            valueAr:
                'متابعين '
                '${sukoonFormatIntArV33(s.followersOfSource(s.sources[i].id))}',
            palette: palette,
            showHairline: i < s.sources.length - 1,
            chips: <Widget>[
              _TapChipV33(
                key: ValueKey<String>('v33-follow-source-${s.sources[i].id}'),
                labelAr: s.isFollowingSource(s.sources[i].id)
                    ? 'شيل المتابعة'
                    : 'تابع المصدر',
                palette: palette,
                filled: s.isFollowingSource(s.sources[i].id),
                onTap: () {
                  controller.toggleFollowSource(s.sources[i].id);
                  widget.onEventAr?.call(
                    'متابعين ${s.sources[i].nameAr} بقوا '
                    '${sukoonFormatIntArV33(controller.state.followersOfSource(s.sources[i].id))}',
                  );
                },
              ),
            ],
          ),
        const SizedBox(height: 20),
        SukoonPrimaryActionV28(
          labelAr: s.nextDigestArticle == null
              ? 'الملخص فاضي — مفيش اللي يخلص'
              : 'خلّص اللي جاي في الملخص',
          palette: palette,
          onTap: () {
            final String? id = controller.finishNextDigest();
            widget.onEventAr?.call(
              id != null
                  ? 'خلّصت مقال من الملخص — باقي '
                        '${sukoonFormatIntArV33(controller.state.digestQueueIds.length)}'
                  : 'الملخص فاضي',
            );
          },
        ),
      ],
    );
  }
}

/// The sports kit as an interactive ledger: leader hero, the
/// live match with minute/goal/finish chips (the score moves
/// because an event was recorded, not because a number was
/// typed), the computed standings with follow chips, upcoming
/// fixtures, and scorers counted from goal events.
class SukoonSportsKitV33 extends StatefulWidget {
  const SukoonSportsKitV33({
    super.key,
    this.controller,
    this.dark = false,
    this.onEventAr,
  });

  final SukoonSportsControllerV33? controller;
  final bool dark;
  final ValueChanged<String>? onEventAr;

  @override
  State<SukoonSportsKitV33> createState() => _SukoonSportsKitV33State();
}

class _SukoonSportsKitV33State
    extends _KitStateV33<SukoonSportsKitV33, SukoonSportsControllerV33> {
  @override
  SukoonSportsControllerV33 createController() => SukoonSportsControllerV33();

  @override
  SukoonSportsControllerV33? get providedController => widget.controller;

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette palette = SukoonV28Palette.of(widget.dark);
    final SukoonSportsStateV33 s = controller.state;
    final List<SukoonStandingRowV33> table = s.standings;
    final SukoonMatchV33? live = s.liveMatches.isEmpty
        ? null
        : s.liveMatches.first;
    return _KitScaffoldV33(
      palette: palette,
      islandAr: live == null
          ? 'المتصدر ${s.leader?.nameAr ?? '—'}'
          : '${s.matchTitleAr(live)} ${live.scoreAr} · ${live.clockAr}',
      eyebrowAr: 'سكون · الإصدار ٣٣ · الرياضة',
      titleAr: s.leader == null
          ? 'لسه مفيش جدول'
          : '${s.leader!.nameAr} متصدر بـ'
                '${sukoonFormatIntArV33(table.first.points)} نقاط',
      ledeAr:
          'النتيجة محسوبة من أحداث المباراة — هدف وجزاء وهدف '
          'عكسي — والجدول بيتحسب من المباريات المنتهية بس، '
          'فالمباراة الشغالة ما بتدخلش الجدول قبل ما تخلص. '
          'بيانات تجريبية، والأزرار بتسجل أحداث فعلًا.',
      numeral: '33',
      children: <Widget>[
        SukoonHeroTileV28(
          label: s.leader == null
              ? 'مفيش فرق في السجل'
              : 'المتصدر ${s.leader!.nameAr} — لعب '
                    '${sukoonFormatIntArV33(table.first.played)}، '
                    'فاز ${sukoonFormatIntArV33(table.first.won)}، '
                    'اتعادل ${sukoonFormatIntArV33(table.first.drawn)}',
          value: s.leader == null
              ? '٠ نقاط'
              : '${sukoonFormatIntArV33(table.first.points)} نقاط · '
                    'فارق ${sukoonFormatSignedArV33(table.first.goalDifference)}',
          caption:
              'أهداف المنتهية ${sukoonFormatIntArV33(s.finishedGoals)} · '
              'بتتابع ${sukoonFormatIntArV33(s.followedTeamIds.length)} فرق',
          palette: palette,
        ),
        const SizedBox(height: 28),
        _SectionRuleV33(
          titleAr: 'الشغالة دلوقتي',
          trailingAr: live == null
              ? 'مفيش مباراة شغالة'
              : '${live.clockAr} · الجولة '
                    '${sukoonFormatIntArV33(live.round)}',
          palette: palette,
        ),
        const SizedBox(height: 8),
        if (live == null)
          Text(
            'مفيش مباراة شغالة — ابدأ واحدة من اللي جايين تحت.',
            style: SukoonTypeScaleV26.body(palette.ink).copyWith(height: 1.8),
          )
        else
          _LedgerRowV33(
            key: ValueKey<String>('v33-live-${live.id}'),
            labelAr: s.matchTitleAr(live),
            noteAr: live.goalEvents.isEmpty
                ? 'لسه مفيش أهداف — ${live.clockAr}'
                : live.goalEvents
                      .map(
                        (SukoonMatchEventV33 e) =>
                            '${e.playerAr} '
                            '(${sukoonFormatIntArV33(e.minute)}'
                            '${e.kind == SukoonMatchEventKindV33.penaltyGoal ? '، جزاء' : ''}'
                            '${e.kind == SukoonMatchEventKindV33.ownGoal ? '، عكسي' : ''})',
                      )
                      .join(' · '),
            valueAr: '${live.scoreAr} · ${live.clockAr}',
            valueAccent: true,
            palette: palette,
            showHairline: false,
            chips: <Widget>[
              _TapChipV33(
                key: const ValueKey<String>('v33-live-advance'),
                labelAr: 'قدّم الدقيقة',
                palette: palette,
                filled: true,
                onTap: () {
                  controller.advanceLiveMinute(live.id);
                  widget.onEventAr?.call(
                    'المباراة بقت في '
                    '${controller.state.matchById(live.id)!.clockAr}',
                  );
                },
              ),
              _TapChipV33(
                key: const ValueKey<String>('v33-live-goal-home'),
                labelAr: 'هدف لـ${s.teamById(live.homeTeamId)!.shortAr}',
                palette: palette,
                onTap: () {
                  final SukoonMatchEventResultV33 r = controller.recordEvent(
                    live.id,
                    teamId: live.homeTeamId,
                    kind: SukoonMatchEventKindV33.goal,
                    playerAr: 'مسجل من الدفتر',
                  );
                  widget.onEventAr?.call(
                    r == SukoonMatchEventResultV33.recorded
                        ? 'اتسجل هدف — النتيجة بقت '
                              '${controller.state.matchById(live.id)!.scoreAr}'
                        : r.labelAr,
                  );
                },
              ),
              _TapChipV33(
                key: const ValueKey<String>('v33-live-goal-away'),
                labelAr: 'هدف لـ${s.teamById(live.awayTeamId)!.shortAr}',
                palette: palette,
                onTap: () {
                  final SukoonMatchEventResultV33 r = controller.recordEvent(
                    live.id,
                    teamId: live.awayTeamId,
                    kind: SukoonMatchEventKindV33.goal,
                    playerAr: 'مسجل من الدفتر',
                  );
                  widget.onEventAr?.call(
                    r == SukoonMatchEventResultV33.recorded
                        ? 'اتسجل هدف — النتيجة بقت '
                              '${controller.state.matchById(live.id)!.scoreAr}'
                        : r.labelAr,
                  );
                },
              ),
              _TapChipV33(
                key: const ValueKey<String>('v33-live-finish'),
                labelAr: 'اختم المباراة',
                palette: palette,
                onTap: () {
                  controller.finishMatch(live.id);
                  widget.onEventAr?.call(
                    'انتهت المباراة ودخلت الجدول — المتصدر '
                    '${controller.state.leader!.nameAr}',
                  );
                },
              ),
            ],
          ),
        const SizedBox(height: 28),
        _SectionRuleV33(
          titleAr: 'الجدول',
          trailingAr: 'نقاط ثم فارق أهداف ثم أهداف مسجلة',
          palette: palette,
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < table.length; i++)
          _LedgerRowV33(
            key: ValueKey<String>('v33-standing-${table[i].teamId}'),
            labelAr:
                '${sukoonFormatIntArV33(i + 1)}. '
                '${s.teamById(table[i].teamId)!.nameAr}',
            noteAr:
                'لعب ${sukoonFormatIntArV33(table[i].played)} · '
                'فاز ${sukoonFormatIntArV33(table[i].won)} · '
                'اتعادل ${sukoonFormatIntArV33(table[i].drawn)} · '
                'خسر ${sukoonFormatIntArV33(table[i].lost)} · '
                'سجل ${sukoonFormatIntArV33(table[i].goalsFor)} '
                'واستقبل ${sukoonFormatIntArV33(table[i].goalsAgainst)} · '
                'آخر نتائج: ${s.formArOf(table[i].teamId)}',
            valueAr:
                '${sukoonFormatIntArV33(table[i].points)} نقاط · '
                'فارق ${sukoonFormatSignedArV33(table[i].goalDifference)}',
            valueAccent: i == 0,
            palette: palette,
            showHairline: i < table.length - 1,
            chips: <Widget>[
              _TapChipV33(
                key: ValueKey<String>('v33-follow-team-${table[i].teamId}'),
                labelAr: s.isFollowingTeam(table[i].teamId)
                    ? 'شيل متابعة ${s.teamById(table[i].teamId)!.shortAr}'
                    : 'تابع ${s.teamById(table[i].teamId)!.shortAr}',
                palette: palette,
                filled: s.isFollowingTeam(table[i].teamId),
                onTap: () {
                  controller.toggleFollowTeam(table[i].teamId);
                  widget.onEventAr?.call(
                    'متابعين ${s.teamById(table[i].teamId)!.nameAr} بقوا '
                    '${sukoonFormatIntArV33(controller.state.followersOfTeam(table[i].teamId))}',
                  );
                },
              ),
            ],
          ),
        const SizedBox(height: 28),
        _SectionRuleV33(
          titleAr: 'اللي جاي',
          trailingAr: 'الأقرب في البداية أولًا',
          palette: palette,
        ),
        const SizedBox(height: 8),
        if (s.upcomingMatches.isEmpty)
          Text(
            'مفيش مباريات جاية في السجل.',
            style: SukoonTypeScaleV26.body(palette.ink).copyWith(height: 1.8),
          ),
        for (int i = 0; i < s.upcomingMatches.length; i++)
          _LedgerRowV33(
            key: ValueKey<String>('v33-upcoming-${s.upcomingMatches[i].id}'),
            labelAr: s.matchTitleAr(s.upcomingMatches[i]),
            noteAr:
                'الجولة '
                '${sukoonFormatIntArV33(s.upcomingMatches[i].round)} · '
                '${s.upcomingMatches[i].clockAr}',
            valueAr: s.upcomingMatches[i].status.labelAr,
            palette: palette,
            showHairline: i < s.upcomingMatches.length - 1,
            chips: <Widget>[
              _TapChipV33(
                key: ValueKey<String>('v33-start-${s.upcomingMatches[i].id}'),
                labelAr: 'ابدأها دلوقتي',
                palette: palette,
                onTap: live != null
                    ? null
                    : () {
                        controller.startMatch(s.upcomingMatches[i].id);
                        widget.onEventAr?.call('بدأت المباراة');
                      },
              ),
            ],
          ),
        const SizedBox(height: 28),
        _SectionRuleV33(
          titleAr: 'الهدافون',
          trailingAr: 'محسوبين من أحداث الأهداف، العكسي مش بيتحسب',
          palette: palette,
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < math.min(5, s.topScorers.length); i++)
          _LedgerRowV33(
            key: ValueKey<String>('v33-scorer-$i'),
            labelAr: s.topScorers[i].playerAr,
            noteAr:
                '${s.teamById(s.topScorers[i].teamId)!.nameAr}'
                '${s.topScorers[i].penalties > 0 ? ' · منها ${sukoonFormatIntArV33(s.topScorers[i].penalties)} من جزاء' : ''}',
            valueAr: '${sukoonFormatIntArV33(s.topScorers[i].goals)} أهداف',
            palette: palette,
            showHairline: i < math.min(5, s.topScorers.length) - 1,
          ),
        const SizedBox(height: 20),
        SukoonPrimaryActionV28(
          labelAr: live == null
              ? 'مفيش مباراة شغالة دلوقتي'
              : 'قدّم دقيقة المباراة الشغالة',
          palette: palette,
          onTap: () {
            if (live == null) {
              widget.onEventAr?.call('مفيش مباراة شغالة');
              return;
            }
            controller.advanceLiveMinute(live.id);
            widget.onEventAr?.call(
              'المباراة بقت في '
              '${controller.state.matchById(live.id)!.clockAr}',
            );
          },
        ),
      ],
    );
  }
}

/// The real-estate kit as an interactive ledger: filtered-count
/// hero with the weighted metre average, kind/availability
/// filter chips, listing rows priced in exact piastres with
/// favourite/compare/view chips, the compare tray with its
/// cheapest metre, and the mortgage assumptions with the
/// monthly payment for the first compared listing.
class SukoonRealEstateKitV33 extends StatefulWidget {
  const SukoonRealEstateKitV33({
    super.key,
    this.controller,
    this.dark = false,
    this.onEventAr,
  });

  final SukoonRealEstateControllerV33? controller;
  final bool dark;
  final ValueChanged<String>? onEventAr;

  @override
  State<SukoonRealEstateKitV33> createState() => _SukoonRealEstateKitV33State();
}

class _SukoonRealEstateKitV33State
    extends
        _KitStateV33<SukoonRealEstateKitV33, SukoonRealEstateControllerV33> {
  @override
  SukoonRealEstateControllerV33 createController() =>
      SukoonRealEstateControllerV33();

  @override
  SukoonRealEstateControllerV33? get providedController => widget.controller;

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette palette = SukoonV28Palette.of(widget.dark);
    final SukoonRealEstateStateV33 s = controller.state;
    final List<SukoonListingV33> shown = s.filteredListings;
    final SukoonListingV33? mortgageTarget = s.compareListings.isEmpty
        ? (shown.isEmpty ? null : shown.first)
        : s.compareListings.first;
    return _KitScaffoldV33(
      palette: palette,
      islandAr:
          'الفلتر بيوري ${sukoonFormatIntArV33(shown.length)} · '
          'المقارنة ${sukoonFormatIntArV33(s.compareIds.length)}',
      eyebrowAr: 'سكون · الإصدار ٣٣ · العقارات',
      titleAr:
          '${sukoonFormatIntArV33(s.availableCount)} إعلانات متاحة '
          'من ${sukoonFormatIntArV33(s.listings.length)}',
      ledeAr:
          'الأسعار بالقرش المضبوط، وسعر المتر مقسوم وباقيه '
          'معلن، والقسط الشهري محسوب بأعداد صحيحة على جدول '
          'استهلاك كامل. المحجوز والمتباع مكتوبين كده مش '
          'مخفيين. بيانات تجريبية، والأزرار بتغيّر السجل فعلًا.',
      numeral: '33',
      children: <Widget>[
        SukoonHeroTileV28(
          label:
              'الفلتر بيوري ${sukoonFormatIntArV33(shown.length)} '
              'إعلانات — ${s.sort.labelAr}',
          value:
              'متوسط المتر '
              '${SukoonMoneyV33(s.averagePricePerSqmPiasters).formatAr()}',
          caption:
              'المفضلة ${sukoonFormatIntArV33(s.favoriteIds.length)} '
              'بإجمالي '
              '${SukoonMoneyV33(s.favoritesTotalPiasters).formatAr()} · '
              'أرخص متر متاح: '
              '${s.cheapestAvailablePerSqm?.titleAr ?? '—'}',
          palette: palette,
        ),
        const SizedBox(height: 28),
        _SectionRuleV33(
          titleAr: 'الفلاتر',
          trailingAr: s.hasActiveFilters ? 'فيه فلتر شغال' : 'من غير فلاتر',
          palette: palette,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            _TapChipV33(
              key: const ValueKey<String>('v33-kind-all'),
              labelAr: 'كل الأنواع',
              palette: palette,
              filled: s.kindFilter == null,
              onTap: () {
                controller.setKindFilter(null);
                widget.onEventAr?.call('الفلتر بقى بيوري كل الأنواع');
              },
            ),
            for (final SukoonListingKindV33 k in SukoonListingKindV33.values)
              if (s.countOfKind(k) > 0)
                _TapChipV33(
                  key: ValueKey<String>('v33-kind-${k.name}'),
                  labelAr:
                      '${k.labelAr} (${sukoonFormatIntArV33(s.countOfKind(k))})',
                  palette: palette,
                  filled: s.kindFilter == k,
                  onTap: () {
                    controller.setKindFilter(k);
                    widget.onEventAr?.call(
                      'الفلتر بقى ${k.labelAr}: '
                      '${sukoonFormatIntArV33(controller.state.filteredListings.length)} إعلانات',
                    );
                  },
                ),
            _TapChipV33(
              key: const ValueKey<String>('v33-only-available'),
              labelAr: 'المتاح بس',
              palette: palette,
              filled: s.onlyAvailable,
              onTap: () {
                controller.setOnlyAvailable(!s.onlyAvailable);
                widget.onEventAr?.call(
                  controller.state.onlyAvailable
                      ? 'الفلتر بقى المتاح بس'
                      : 'الفلتر بقى بيوري الكل بحالته',
                );
              },
            ),
            _TapChipV33(
              key: const ValueKey<String>('v33-sort-cycle'),
              labelAr: 'الترتيب: ${s.sort.labelAr}',
              palette: palette,
              onTap: () {
                final List<SukoonListingSortV33> all =
                    SukoonListingSortV33.values;
                final SukoonListingSortV33 next =
                    all[(s.sort.index + 1) % all.length];
                controller.setSort(next);
                widget.onEventAr?.call('الترتيب بقى ${next.labelAr}');
              },
            ),
          ],
        ),
        const SizedBox(height: 28),
        _SectionRuleV33(
          titleAr: 'الإعلانات',
          trailingAr: '${sukoonFormatIntArV33(shown.length)} بعد الفلتر',
          palette: palette,
        ),
        const SizedBox(height: 8),
        if (shown.isEmpty)
          Text(
            'مفيش إعلانات مطابقة للفلتر ده — وسّعه شوية.',
            style: SukoonTypeScaleV26.body(palette.ink).copyWith(height: 1.8),
          ),
        for (int i = 0; i < shown.length; i++)
          _LedgerRowV33(
            key: ValueKey<String>('v33-listing-${shown[i].id}'),
            labelAr: shown[i].titleAr,
            noteAr:
                '${shown[i].kind.labelAr} · ${shown[i].districtAr}، '
                '${shown[i].cityAr} · ${shown[i].roomsAr} · '
                '${shown[i].finishingAr} · ${shown[i].status.labelAr} · '
                'مشاهدات ${sukoonFormatIntArV33(s.viewsOf(shown[i]))}',
            valueAr:
                '${shown[i].price.formatAr()} · المتر '
                '${shown[i].pricePerSqm.formatAr()}',
            valueAccent: shown[i].isAvailable,
            palette: palette,
            showHairline: i < shown.length - 1,
            chips: <Widget>[
              _TapChipV33(
                key: ValueKey<String>('v33-fav-${shown[i].id}'),
                labelAr: s.isFavorite(shown[i].id)
                    ? 'شيل من المفضلة'
                    : 'ضيف للمفضلة',
                palette: palette,
                filled: s.isFavorite(shown[i].id),
                onTap: () {
                  controller.toggleFavorite(shown[i].id);
                  widget.onEventAr?.call(
                    controller.state.isFavorite(shown[i].id)
                        ? 'اتضاف للمفضلة — مفضلاته بقت '
                              '${sukoonFormatIntArV33(controller.state.favoritesOf(controller.state.listingById(shown[i].id)!))}'
                        : 'اتشال من المفضلة',
                  );
                },
              ),
              _TapChipV33(
                key: ValueKey<String>('v33-compare-${shown[i].id}'),
                labelAr: s.isCompared(shown[i].id) ? 'شيل من المقارنة' : 'قارن',
                palette: palette,
                filled: s.isCompared(shown[i].id),
                onTap: () {
                  final SukoonCompareResultV33 r = controller.toggleCompare(
                    shown[i].id,
                  );
                  widget.onEventAr?.call(r.labelAr);
                },
              ),
              _TapChipV33(
                key: ValueKey<String>('v33-view-${shown[i].id}'),
                labelAr: s.isViewed(shown[i].id) ? 'شفته' : 'افتح الإعلان',
                palette: palette,
                onTap: s.isViewed(shown[i].id)
                    ? null
                    : () {
                        controller.markViewed(shown[i].id);
                        widget.onEventAr?.call(
                          'مشاهدات الإعلان بقت '
                          '${sukoonFormatIntArV33(controller.state.viewsOf(controller.state.listingById(shown[i].id)!))}',
                        );
                      },
              ),
            ],
          ),
        const SizedBox(height: 28),
        _SectionRuleV33(
          titleAr: 'المقارنة',
          trailingAr:
              '${sukoonFormatIntArV33(s.compareIds.length)} من '
              '${sukoonFormatIntArV33(s.maxCompareSize)}',
          palette: palette,
        ),
        const SizedBox(height: 8),
        if (s.compareListings.isEmpty)
          Text(
            'المقارنة فاضية — ضيف إعلانات من فوق عشان تقارن سعر '
            'المتر والمساحة جنب بعض.',
            style: SukoonTypeScaleV26.body(palette.ink).copyWith(height: 1.8),
          ),
        for (int i = 0; i < s.compareListings.length; i++)
          _LedgerRowV33(
            key: ValueKey<String>('v33-compare-row-${s.compareListings[i].id}'),
            labelAr: s.compareListings[i].titleAr,
            noteAr:
                '${s.compareListings[i].districtAr} · '
                '${s.compareListings[i].roomsAr}'
                '${s.cheapestComparedPerSqm?.id == s.compareListings[i].id ? ' · أرخص متر في المقارنة' : ''}'
                '${s.largestCompared?.id == s.compareListings[i].id ? ' · أكبر مساحة' : ''}',
            valueAr:
                '${s.compareListings[i].price.formatAr()} · المتر '
                '${s.compareListings[i].pricePerSqm.formatAr()}',
            palette: palette,
            showHairline: i < s.compareListings.length - 1,
          ),
        const SizedBox(height: 28),
        _SectionRuleV33(
          titleAr: 'التمويل',
          trailingAr: 'افتراضات معلنة وقابلة للتعديل',
          palette: palette,
        ),
        const SizedBox(height: 8),
        if (mortgageTarget == null)
          Text(
            'مفيش إعلان نحسب له قسط — وسّع الفلتر.',
            style: SukoonTypeScaleV26.body(palette.ink).copyWith(height: 1.8),
          )
        else
          _LedgerRowV33(
            key: const ValueKey<String>('v33-mortgage-row'),
            labelAr: 'قسط «${mortgageTarget.titleAr}» الشهري',
            noteAr:
                'مقدم '
                '${SukoonMoneyV33(s.downPaymentPiastersFor(mortgageTarget)).formatAr()} '
                '(${sukoonFormatPermilleArV33(s.downPaymentPermille)}) · '
                'قرض '
                '${SukoonMoneyV33(s.loanPrincipalPiastersFor(mortgageTarget)).formatAr()} · '
                'فايدة '
                '${sukoonFormatBasisPointsArV33(s.annualRateBasisPoints)} '
                'سنويًا على ${sukoonFormatIntArV33(s.termYears)} سنة · '
                'القسط '
                '${sukoonFormatPermilleArV33(s.housingRatioPermilleFor(mortgageTarget))} '
                'من دخلك'
                '${s.isAffordable(mortgageTarget) ? ' — جوه قاعدة ٣٥٪' : ' — فوق قاعدة ٣٥٪'}',
            valueAr:
                '${SukoonMoneyV33(s.monthlyPaymentPiastersFor(mortgageTarget)).formatAr()} '
                'شهريًا',
            valueAccent: true,
            palette: palette,
            showHairline: false,
            chips: <Widget>[
              _TapChipV33(
                key: const ValueKey<String>('v33-term-minus'),
                labelAr: 'سنة أقل',
                palette: palette,
                onTap: () {
                  final bool ok = controller.setTermYears(s.termYears - 1);
                  widget.onEventAr?.call(
                    ok
                        ? 'المدة بقت '
                              '${sukoonFormatIntArV33(controller.state.termYears)} سنة'
                        : 'المدة ما تنزلش عن سنة',
                  );
                },
              ),
              _TapChipV33(
                key: const ValueKey<String>('v33-term-plus'),
                labelAr: 'سنة زيادة',
                palette: palette,
                onTap: () {
                  final bool ok = controller.setTermYears(s.termYears + 1);
                  widget.onEventAr?.call(
                    ok
                        ? 'المدة بقت '
                              '${sukoonFormatIntArV33(controller.state.termYears)} سنة'
                        : 'المدة ما تزيدش عن ٣٠ سنة',
                  );
                },
              ),
              _TapChipV33(
                key: const ValueKey<String>('v33-down-plus'),
                labelAr: 'مقدم أكبر ٥٪',
                palette: palette,
                onTap: () {
                  final bool ok = controller.setDownPaymentPermille(
                    s.downPaymentPermille + 50,
                  );
                  widget.onEventAr?.call(
                    ok
                        ? 'المقدم بقى '
                              '${sukoonFormatPermilleArV33(controller.state.downPaymentPermille)}'
                        : 'المقدم وصل لآخره',
                  );
                },
              ),
            ],
          ),
        const SizedBox(height: 20),
        SukoonPrimaryActionV28(
          labelAr: s.hasActiveFilters
              ? 'امسح الفلاتر ووري الكل'
              : 'مفيش فلاتر شغالة',
          palette: palette,
          onTap: () {
            controller.clearFilters();
            widget.onEventAr?.call('اتمسحت الفلاتر');
          },
        ),
      ],
    );
  }
}

/// The complete kit map as a ledger card: all twelve kits with
/// version, class names and template coverage, plus the two
/// template-only domains. Solid surface, ledger rows, gold seed
/// micro only — the same identity as the kits themselves.
class SukoonKitMapCardV33 extends StatelessWidget {
  const SukoonKitMapCardV33({super.key, this.dark = false, this.onEntryTap});

  final bool dark;
  final ValueChanged<SukoonKitMapEntryV33>? onEntryTap;

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette palette = SukoonV28Palette.of(dark);
    return ColoredBox(
      color: palette.background,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
          children: <Widget>[
            SukoonIslandPillV28(
              textAr:
                  'الكيتات ${sukoonFormatIntArV33(SukoonKitMapV33.count)} · '
                  'بقالب '
                  '${sukoonFormatIntArV33(SukoonKitMapV33.withTemplateCount)}',
              palette: palette,
            ),
            const SizedBox(height: 24),
            SukoonEditorialHeaderV28(
              eyebrow: 'سكون · الإصدار ٣٣ · خريطة الكيتات',
              title: 'اتناشر كيت دفترية كاملة',
              lede: SukoonKitMapV33.summaryAr,
              numeral: '12',
              palette: palette,
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < SukoonKitMapV33.entries.length; i++)
              _LedgerRowV33(
                key: ValueKey<String>(
                  'v33-kitmap-${SukoonKitMapV33.entries[i].domainId}',
                ),
                labelAr:
                    '${SukoonKitMapV33.entries[i].labelAr} — '
                    '${SukoonKitMapV33.entries[i].versionLabelAr}',
                noteAr:
                    '${SukoonKitMapV33.entries[i].noteAr} · '
                    '${SukoonKitMapV33.entries[i].kitClassName} · '
                    '${SukoonKitMapV33.entries[i].templateLineAr}',
                valueAr: SukoonKitMapV33.entries[i].hasTemplate
                    ? 'بقالب'
                    : 'من غير قالب',
                valueAccent: SukoonKitMapV33.entries[i].hasTemplate,
                palette: palette,
                showHairline: i < SukoonKitMapV33.entries.length - 1,
                onTap: onEntryTap == null
                    ? null
                    : () => onEntryTap!(SukoonKitMapV33.entries[i]),
              ),
            const SizedBox(height: 28),
            _SectionRuleV33(
              titleAr: 'قوالب من غير كيت',
              trailingAr: 'مذكورة عشان الخريطة تبقى كاملة',
              palette: palette,
            ),
            const SizedBox(height: 8),
            for (final String line in SukoonKitMapV33.templateOnlyAr)
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(2, 6, 2, 6),
                child: Text(
                  line,
                  style: SukoonTypeScaleV26.body(palette.ink)
                      .copyWith(height: 1.8),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
