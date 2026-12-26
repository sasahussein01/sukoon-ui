// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v32 — interactive social / commerce / media kits as
/// working ledgers.
///
/// v30 made health / travel / food working kits and v31 did the
/// same for education / finance / productivity: a pure-Dart state
/// class with JSON, a [ChangeNotifier] controller that owns the
/// mutations, and one ledger widget whose taps drive the
/// controller. v32 applies the same depth to the three remaining
/// everyday domains:
///
///  * Social ([SukoonSocialStateV32]): posts, follow edges, likes,
///    saves and comments whose counts are derived from the ledger
///    (a recorded base count plus exactly what *you* did — never a
///    typed-twice total), and a composer with honest validation
///    (empty / over-length / hashtag flood are refused by name).
///  * Commerce ([SukoonCommerceStateV32]): catalog and cart in
///    exact integer piastres, coupon discount with a cap, zoned
///    shipping with a free threshold, ١٤٪ VAT, stock refusal by
///    name, and checkout that freezes an order snapshot so later
///    price edits can never rewrite a placed order.
///  * Media ([SukoonMediaStateV32]): a play queue with position in
///    whole seconds and progress in exact permille, repeat modes,
///    a deterministic shuffle, playlists whose durations are sums
///    of their tracks, and download states with byte-exact
///    partial progress against a storage budget.
///
/// Money reuses the v30 exact type through [SukoonMoneyV32]
/// (integer minor units; no doubles near money). Identity
/// unchanged: calm solid surfaces; glass functional only (the
/// black island pill here; dock/sheets/media surfaces in the full
/// library); one sage accent with the gold seed as a micro-accent
/// shape; no glow, blobs, gradient headlines, emoji icons, cards
/// in cards, or identical trios; Arabic RTL first, body
/// line-height 1.8, no letter-spacing on Arabic, spacing on the
/// 4px grid. Each state exposes `auditInput` so
/// `SukoonSlopAudit.check` can re-verify the composition in code.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../v26/sukoon_anti_slop_v26.dart';
import '../v28/sukoon_legacy_subscreens_v28.dart';
import '../v31/sukoon_kits_v31.dart';

/// Version stamp for v32 kits.
const String sukoonKitsV32Version = '32.0.0';

/// Exact money for v32: the v30 integer-minor-unit type (through
/// the v31 alias), so v32 code reads in its own version. All
/// arithmetic stays integer.
typedef SukoonMoneyV32 = SukoonMoneyV31;

/// Arabic-Indic digits (٠١٢٣) for any value's string form.
String sukoonArabicDigitsV32(Object input) => sukoonArabicDigitsV31(input);

/// Grouped integer with Arabic thousands separator: «١٬٢٣٤٬٥٦٧».
String sukoonFormatIntArV32(int value) => sukoonFormatIntArV31(value);

/// Basis points as a percentage: 6250 → «٦٢٫٥٪», 6000 → «٦٠٪».
String sukoonFormatBasisPointsArV32(int basisPoints) =>
    sukoonFormatBasisPointsArV31(basisPoints);

/// Permille as a percentage: 666 → «٦٦٫٦٪», 600 → «٦٠٪».
String sukoonFormatPermilleArV32(int permille) =>
    sukoonFormatPermilleArV31(permille);

/// Exact permille of [part] over [whole]: floor, 0 when [whole]
/// is not positive. 2 of 3 is 666‰, never a flattering 667.
int sukoonPermilleV32(int part, int whole) => sukoonPermilleV31(part, whole);

/// Largest-remainder basis-point shares summing to exactly 10000
/// whenever the total weight is positive.
List<int> sukoonBasisPointSharesV32(List<int> weights) =>
    sukoonBasisPointSharesV31(weights);

/// Minutes as «١ س ٢٥ د»; whole hours stay whole («٢ س»).
String sukoonFormatMinutesArV32(int minutes) =>
    sukoonFormatMinutesArV31(minutes);

/// Whole seconds as a media clock: 754 → «١٢:٣٤», 3725 →
/// «١:٠٢:٠٥». Seconds are the ledger unit; no float position.
String sukoonFormatClockArV32(int seconds) {
  final int s = math.max(0, seconds);
  final int h = s ~/ 3600;
  final int m = (s % 3600) ~/ 60;
  final int r = s % 60;
  String two(int v) => sukoonArabicDigitsV32(v.toString().padLeft(2, '0'));
  if (h == 0) return '${sukoonFormatIntArV32(m)}:${two(r)}';
  return '${sukoonFormatIntArV32(h)}:${two(m)}:${two(r)}';
}

/// Bytes as megabytes with one exact tenth: 5242880 → «٥٫٠ م.ب».
/// Integer math: tenths = bytes×10÷1048576, floored.
String sukoonFormatBytesArV32(int bytes) {
  final int tenths = (math.max(0, bytes) * 10) ~/ 1048576;
  return '${sukoonFormatIntArV32(tenths ~/ 10)}٫'
      '${sukoonArabicDigitsV32(tenths % 10)} م.ب';
}

/// «منذ ٥ دقائق» style age for a post/comment, from whole
/// minutes. Honest buckets, no invented clock time.
String sukoonFormatAgeArV32(int minutesAgo) {
  if (minutesAgo <= 0) return 'دلوقتي';
  if (minutesAgo == 1) return 'منذ دقيقة';
  if (minutesAgo == 2) return 'منذ دقيقتين';
  if (minutesAgo < 60) {
    return 'منذ ${sukoonFormatIntArV32(minutesAgo)} دقيقة';
  }
  final int h = minutesAgo ~/ 60;
  if (h == 1) return 'منذ ساعة';
  if (h == 2) return 'منذ ساعتين';
  if (h < 24) return 'منذ ${sukoonFormatIntArV32(h)} ساعات';
  final int d = h ~/ 24;
  if (d == 1) return 'منذ يوم';
  if (d == 2) return 'منذ يومين';
  return 'منذ ${sukoonFormatIntArV32(d)} أيام';
}

/// The three v32 kits.
enum SukoonKitKindV32 { social, commerce, media }

extension SukoonKitKindV32X on SukoonKitKindV32 {
  String get labelAr => switch (this) {
    SukoonKitKindV32.social => 'التواصل',
    SukoonKitKindV32.commerce => 'التجارة',
    SukoonKitKindV32.media => 'الميديا',
  };

  String get noteAr => switch (this) {
    SukoonKitKindV32.social => 'منشورات ومتابعة وإعجاب وحفظ وتعليقات محسوبة',
    SukoonKitKindV32.commerce =>
      'كتالوج وسلة بالقرش وخصم وشحن وضريبة وطلب مجمّد',
    SukoonKitKindV32.media => 'قائمة تشغيل وقوائم وتنزيلات ببايتات مضبوطة',
  };
}

/// Shared audit description for the three kit ledgers, same
/// geometry as v28–v31: varied 4px-grid spacing, one hero tile
/// (no equal siblings), two radii, the full type scale, nothing
/// centred, zero decorative glass — the island pill is the one
/// functional-glass surface — one accent, flat nesting, body
/// line-height 1.8, tap targets ≥ 48.
SukoonSlopAuditInput sukoonKitAuditInputV32(List<String> copyLines) =>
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

List<Object?> _jsonList<T>(List<T> items, Map<String, Object?> Function(T) f) =>
    <Object?>[for (final T i in items) f(i)];

List<T> _fromJsonList<T>(Object? raw, T Function(Map<String, Object?>) f) =>
    <T>[
      for (final Object? e in raw! as List<Object?>)
        f((e! as Map<Object?, Object?>).cast<String, Object?>()),
    ];

Set<String> _stringSet(Object? raw) => <String>{
  for (final Object? e in (raw as List<Object?>?) ?? const <Object?>[])
    e! as String,
};

// ---------------------------------------------------------------------------
// Social — posts, follow edges, likes/saves/comments derived, composer rules
// ---------------------------------------------------------------------------

/// One person in the social ledger. [baseFollowers] /
/// [baseFollowing] are the counts recorded before *your* actions;
/// the state adds exactly your follow edge on top, so a count is
/// never typed twice.
@immutable
class SukoonProfileV32 {
  const SukoonProfileV32({
    required this.id,
    required this.nameAr,
    required this.handle,
    required this.bioAr,
    this.baseFollowers = 0,
    this.baseFollowing = 0,
  });

  final String id;
  final String nameAr;

  /// Latin handle without the @, e.g. `sara_reads`.
  final String handle;
  final String bioAr;
  final int baseFollowers;
  final int baseFollowing;

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'nameAr': nameAr,
    'handle': handle,
    'bioAr': bioAr,
    'baseFollowers': baseFollowers,
    'baseFollowing': baseFollowing,
  };

  factory SukoonProfileV32.fromJson(Map<String, Object?> json) =>
      SukoonProfileV32(
        id: json['id']! as String,
        nameAr: json['nameAr']! as String,
        handle: json['handle']! as String,
        bioAr: json['bioAr']! as String,
        baseFollowers: (json['baseFollowers'] as num?)?.toInt() ?? 0,
        baseFollowing: (json['baseFollowing'] as num?)?.toInt() ?? 0,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonProfileV32 &&
      other.id == id &&
      other.nameAr == nameAr &&
      other.handle == handle &&
      other.bioAr == bioAr &&
      other.baseFollowers == baseFollowers &&
      other.baseFollowing == baseFollowing;

  @override
  int get hashCode =>
      Object.hash(id, nameAr, handle, bioAr, baseFollowers, baseFollowing);
}

/// One comment on a post. The comment count of a post is the
/// length of its comment list — there is no separate counter.
@immutable
class SukoonCommentV32 {
  const SukoonCommentV32({
    required this.id,
    required this.authorId,
    required this.textAr,
    required this.minutesAgo,
  });

  final String id;
  final String authorId;
  final String textAr;
  final int minutesAgo;

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'authorId': authorId,
    'textAr': textAr,
    'minutesAgo': minutesAgo,
  };

  factory SukoonCommentV32.fromJson(Map<String, Object?> json) =>
      SukoonCommentV32(
        id: json['id']! as String,
        authorId: json['authorId']! as String,
        textAr: json['textAr']! as String,
        minutesAgo: (json['minutesAgo']! as num).toInt(),
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonCommentV32 &&
      other.id == id &&
      other.authorId == authorId &&
      other.textAr == textAr &&
      other.minutesAgo == minutesAgo;

  @override
  int get hashCode => Object.hash(id, authorId, textAr, minutesAgo);
}

/// One post. [baseLikes] is the recorded like count before your
/// own like; the state derives the shown count as base + (you
/// liked it ? ١ : ٠). Comments are the list itself.
@immutable
class SukoonPostV32 {
  SukoonPostV32({
    required this.id,
    required this.authorId,
    required this.textAr,
    required this.minutesAgo,
    this.baseLikes = 0,
    List<SukoonCommentV32> comments = const <SukoonCommentV32>[],
  }) : comments = List<SukoonCommentV32>.unmodifiable(comments);

  final String id;
  final String authorId;
  final String textAr;
  final int minutesAgo;
  final int baseLikes;
  final List<SukoonCommentV32> comments;

  int get commentCount => comments.length;

  /// Hashtags in the text (`#كلمة`), counted, not stored.
  int get hashtagCount => '#'.allMatches(textAr).length;

  SukoonPostV32 copyWith({List<SukoonCommentV32>? comments}) => SukoonPostV32(
    id: id,
    authorId: authorId,
    textAr: textAr,
    minutesAgo: minutesAgo,
    baseLikes: baseLikes,
    comments: comments ?? this.comments,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'authorId': authorId,
    'textAr': textAr,
    'minutesAgo': minutesAgo,
    'baseLikes': baseLikes,
    'comments': _jsonList(comments, (SukoonCommentV32 c) => c.toJson()),
  };

  factory SukoonPostV32.fromJson(Map<String, Object?> json) => SukoonPostV32(
    id: json['id']! as String,
    authorId: json['authorId']! as String,
    textAr: json['textAr']! as String,
    minutesAgo: (json['minutesAgo']! as num).toInt(),
    baseLikes: (json['baseLikes'] as num?)?.toInt() ?? 0,
    comments: _fromJsonList(json['comments'], SukoonCommentV32.fromJson),
  );

  @override
  bool operator ==(Object other) =>
      other is SukoonPostV32 &&
      other.id == id &&
      other.authorId == authorId &&
      other.textAr == textAr &&
      other.minutesAgo == minutesAgo &&
      other.baseLikes == baseLikes &&
      _listEq(other.comments, comments);

  @override
  int get hashCode => Object.hash(
    id,
    authorId,
    textAr,
    minutesAgo,
    baseLikes,
    Object.hashAll(comments),
  );
}

/// Why a composer draft cannot publish yet. Named refusals, so
/// the UI says the exact reason instead of greying a button.
enum SukoonComposerIssueV32 { empty, tooLong, hashtagFlood, linkOnly }

extension SukoonComposerIssueV32X on SukoonComposerIssueV32 {
  String get labelAr => switch (this) {
    SukoonComposerIssueV32.empty => 'المنشور فاضي — اكتب سطرًا على الأقل',
    SukoonComposerIssueV32.tooLong => 'المنشور أطول من الحد المسموح',
    SukoonComposerIssueV32.hashtagFlood => 'وسوم كتير — خمسة بالكتير',
    SukoonComposerIssueV32.linkOnly => 'رابط لوحده مش منشور — اكتب عنه سطرًا',
  };
}

/// Immutable social state: people, posts, and *your* edges
/// (following / liked / saved id sets) plus the composer draft.
/// Every figure shown — followers, likes, comment counts, feed
/// size — is computed here from that data.
@immutable
class SukoonSocialStateV32 {
  SukoonSocialStateV32({
    required this.meId,
    required List<SukoonProfileV32> profiles,
    required List<SukoonPostV32> posts,
    Set<String> followingIds = const <String>{},
    Set<String> likedPostIds = const <String>{},
    Set<String> savedPostIds = const <String>{},
    this.composerDraft = '',
    this.maxPostLength = 280,
    this.maxCommentLength = 140,
    this.nextSeq = 1,
  }) : profiles = List<SukoonProfileV32>.unmodifiable(profiles),
       posts = List<SukoonPostV32>.unmodifiable(posts),
       followingIds = Set<String>.unmodifiable(followingIds),
       likedPostIds = Set<String>.unmodifiable(likedPostIds),
       savedPostIds = Set<String>.unmodifiable(savedPostIds) {
    if (profileById(meId) == null) {
      throw ArgumentError.value(meId, 'meId', 'not in profiles');
    }
    if (maxPostLength <= 0 || maxCommentLength <= 0) {
      throw ArgumentError('length limits must be positive');
    }
    final Set<String> ids = <String>{};
    for (final SukoonPostV32 p in posts) {
      if (!ids.add(p.id)) throw ArgumentError('duplicate post ${p.id}');
      if (profileById(p.authorId) == null) {
        throw ArgumentError('post ${p.id}: unknown author ${p.authorId}');
      }
    }
  }

  final String meId;
  final List<SukoonProfileV32> profiles;
  final List<SukoonPostV32> posts;

  /// People *you* follow. Your following count is this set's
  /// length; each followed person's follower count gains exactly
  /// one from it.
  final Set<String> followingIds;
  final Set<String> likedPostIds;
  final Set<String> savedPostIds;
  final String composerDraft;
  final int maxPostLength;
  final int maxCommentLength;

  /// Sequence for ids of posts/comments you create (`mine-3`).
  final int nextSeq;

  SukoonProfileV32? profileById(String id) {
    for (final SukoonProfileV32 p in profiles) {
      if (p.id == id) return p;
    }
    return null;
  }

  SukoonPostV32? postById(String id) {
    for (final SukoonPostV32 p in posts) {
      if (p.id == id) return p;
    }
    return null;
  }

  SukoonProfileV32 get me => profileById(meId)!;
  bool isFollowing(String profileId) => followingIds.contains(profileId);
  bool isLiked(String postId) => likedPostIds.contains(postId);
  bool isSaved(String postId) => savedPostIds.contains(postId);

  /// Followers of [profileId]: recorded base plus your edge.
  int followersOf(String profileId) {
    final SukoonProfileV32? p = profileById(profileId);
    if (p == null) return 0;
    return p.baseFollowers + (isFollowing(profileId) ? 1 : 0);
  }

  /// Following count: yours is the edge set itself; anyone
  /// else's is their recorded base.
  int followingOf(String profileId) {
    if (profileId == meId) return followingIds.length;
    return profileById(profileId)?.baseFollowing ?? 0;
  }

  /// Shown like count of a post: base plus your like.
  int likesOf(SukoonPostV32 post) =>
      post.baseLikes + (isLiked(post.id) ? 1 : 0);

  List<SukoonPostV32> postsBy(String authorId) => <SukoonPostV32>[
    for (final SukoonPostV32 p in posts)
      if (p.authorId == authorId) p,
  ];

  /// Your feed: your posts and followed people's, newest first.
  List<SukoonPostV32> get feedPosts {
    final List<SukoonPostV32> feed =
        <SukoonPostV32>[
          for (final SukoonPostV32 p in posts)
            if (p.authorId == meId || isFollowing(p.authorId)) p,
        ]..sort(
          (SukoonPostV32 a, SukoonPostV32 b) =>
              a.minutesAgo.compareTo(b.minutesAgo),
        );
    return List<SukoonPostV32>.unmodifiable(feed);
  }

  /// Everyone else's posts, newest first — the discover shelf.
  List<SukoonPostV32> get discoverPosts {
    final List<SukoonPostV32> rest =
        <SukoonPostV32>[
          for (final SukoonPostV32 p in posts)
            if (p.authorId != meId && !isFollowing(p.authorId)) p,
        ]..sort(
          (SukoonPostV32 a, SukoonPostV32 b) =>
              a.minutesAgo.compareTo(b.minutesAgo),
        );
    return List<SukoonPostV32>.unmodifiable(rest);
  }

  /// Suggested people: not you, not followed, most followers
  /// first (derived count, so following reorders honestly).
  List<SukoonProfileV32> get suggestions {
    final List<SukoonProfileV32> people =
        <SukoonProfileV32>[
          for (final SukoonProfileV32 p in profiles)
            if (p.id != meId && !isFollowing(p.id)) p,
        ]..sort(
          (SukoonProfileV32 a, SukoonProfileV32 b) =>
              followersOf(b.id).compareTo(followersOf(a.id)),
        );
    return List<SukoonProfileV32>.unmodifiable(people);
  }

  List<SukoonPostV32> get savedPosts => <SukoonPostV32>[
    for (final SukoonPostV32 p in posts)
      if (isSaved(p.id)) p,
  ];

  int get myPostCount => postsBy(meId).length;

  /// Likes your own posts received, derived per post.
  int get myReceivedLikes =>
      postsBy(meId).fold<int>(0, (int a, SukoonPostV32 p) => a + likesOf(p));

  int get myReceivedComments =>
      postsBy(meId)
          .fold<int>(0, (int a, SukoonPostV32 p) => a + p.commentCount);

  int get totalComments =>
      posts.fold<int>(0, (int a, SukoonPostV32 p) => a + p.commentCount);

  /// Share of the ledger you have saved, exact permille.
  int get savedPermille => sukoonPermilleV32(savedPostIds.length, posts.length);

  // Composer --------------------------------------------------------------
  int get draftLength => composerDraft.trim().length;
  int get draftRemaining => maxPostLength - draftLength;
  int get draftHashtags => '#'.allMatches(composerDraft).length;
  int get draftMentions => '@'.allMatches(composerDraft).length;

  /// Every reason [text] (default: the draft) cannot publish.
  List<SukoonComposerIssueV32> composerIssues([String? text]) {
    final String t = (text ?? composerDraft).trim();
    final List<SukoonComposerIssueV32> issues = <SukoonComposerIssueV32>[];
    if (t.isEmpty) issues.add(SukoonComposerIssueV32.empty);
    if (t.length > maxPostLength) issues.add(SukoonComposerIssueV32.tooLong);
    if ('#'.allMatches(t).length > 5) {
      issues.add(SukoonComposerIssueV32.hashtagFlood);
    }
    final bool hasLink = t.contains('http://') || t.contains('https://');
    if (hasLink && t.split(RegExp(r'\s+')).length <= 1) {
      issues.add(SukoonComposerIssueV32.linkOnly);
    }
    return List<SukoonComposerIssueV32>.unmodifiable(issues);
  }

  bool get canPublish => composerIssues().isEmpty;

  /// Why a comment text is refused, or null when it is fine.
  String? commentRefusalAr(String text) {
    final String t = text.trim();
    if (t.isEmpty) return 'التعليق فاضي';
    if (t.length > maxCommentLength) {
      return 'التعليق أطول من ${sukoonFormatIntArV32(maxCommentLength)} حرفًا';
    }
    return null;
  }

  SukoonSocialStateV32 copyWith({
    List<SukoonPostV32>? posts,
    Set<String>? followingIds,
    Set<String>? likedPostIds,
    Set<String>? savedPostIds,
    String? composerDraft,
    int? nextSeq,
  }) => SukoonSocialStateV32(
    meId: meId,
    profiles: profiles,
    posts: posts ?? this.posts,
    followingIds: followingIds ?? this.followingIds,
    likedPostIds: likedPostIds ?? this.likedPostIds,
    savedPostIds: savedPostIds ?? this.savedPostIds,
    composerDraft: composerDraft ?? this.composerDraft,
    maxPostLength: maxPostLength,
    maxCommentLength: maxCommentLength,
    nextSeq: nextSeq ?? this.nextSeq,
  );

  List<String> get copyLines => <String>[
    'التواصل · ${me.nameAr}',
    'بتتابع ${sukoonFormatIntArV32(followingOf(meId))}، '
        'وبيتابعك ${sukoonFormatIntArV32(followersOf(meId))}',
    'الخلاصة فيها ${sukoonFormatIntArV32(feedPosts.length)} منشورًا '
        'من ${sukoonFormatIntArV32(posts.length)} في السجل',
    for (final SukoonPostV32 p in feedPosts)
      '${profileById(p.authorId)!.nameAr}: ${p.textAr} — '
          'إعجاب ${sukoonFormatIntArV32(likesOf(p))}، '
          'تعليقات ${sukoonFormatIntArV32(p.commentCount)}',
    'محفوظ ${sukoonFormatIntArV32(savedPostIds.length)} منشورًا '
        '(${sukoonFormatPermilleArV32(savedPermille)})',
    'منشوراتك ${sukoonFormatIntArV32(myPostCount)}، وصلها '
        '${sukoonFormatIntArV32(myReceivedLikes)} إعجاب و'
        '${sukoonFormatIntArV32(myReceivedComments)} تعليق',
    canPublish
        ? 'المسودة جاهزة للنشر: ${sukoonFormatIntArV32(draftLength)} حرفًا'
        : 'المسودة لسه: ${composerIssues().first.labelAr}',
  ];

  SukoonSlopAuditInput get auditInput => sukoonKitAuditInputV32(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'meId': meId,
    'profiles': _jsonList(profiles, (SukoonProfileV32 p) => p.toJson()),
    'posts': _jsonList(posts, (SukoonPostV32 p) => p.toJson()),
    'followingIds': followingIds.toList()..sort(),
    'likedPostIds': likedPostIds.toList()..sort(),
    'savedPostIds': savedPostIds.toList()..sort(),
    'composerDraft': composerDraft,
    'maxPostLength': maxPostLength,
    'maxCommentLength': maxCommentLength,
    'nextSeq': nextSeq,
  };

  factory SukoonSocialStateV32.fromJson(Map<String, Object?> json) =>
      SukoonSocialStateV32(
        meId: json['meId']! as String,
        profiles: _fromJsonList(json['profiles'], SukoonProfileV32.fromJson),
        posts: _fromJsonList(json['posts'], SukoonPostV32.fromJson),
        followingIds: _stringSet(json['followingIds']),
        likedPostIds: _stringSet(json['likedPostIds']),
        savedPostIds: _stringSet(json['savedPostIds']),
        composerDraft: (json['composerDraft'] as String?) ?? '',
        maxPostLength: (json['maxPostLength'] as num?)?.toInt() ?? 280,
        maxCommentLength: (json['maxCommentLength'] as num?)?.toInt() ?? 140,
        nextSeq: (json['nextSeq'] as num?)?.toInt() ?? 1,
      );
}

/// Deterministic sample: you follow ٢ of ٤ people, خلاصة فيها
/// ٤ منشورات، واحد معجبك وواحد محفوظ، ومسودة صالحة للنشر.
/// Sample data, labelled as such in the demo.
SukoonSocialStateV32 sukoonSocialSampleV32() => SukoonSocialStateV32(
  meId: 'me',
  profiles: const <SukoonProfileV32>[
    SukoonProfileV32(
      id: 'me',
      nameAr: 'أنت',
      handle: 'you',
      bioAr: 'حسابك في سجل التواصل التجريبي.',
      baseFollowers: 128,
    ),
    SukoonProfileV32(
      id: 'sara',
      nameAr: 'سارة محمود',
      handle: 'sara_reads',
      bioAr: 'بتكتب عن الكتب والمشي الصبح بدري.',
      baseFollowers: 1240,
      baseFollowing: 312,
    ),
    SukoonProfileV32(
      id: 'omar',
      nameAr: 'عمر فاروق',
      handle: 'omar_builds',
      bioAr: 'مبرمج واجهات، بيشارك ملاحظات قصيرة.',
      baseFollowers: 864,
      baseFollowing: 190,
    ),
    SukoonProfileV32(
      id: 'nour',
      nameAr: 'نور الدين',
      handle: 'nour_cooks',
      bioAr: 'وصفات بيتية بمقادير مضبوطة بالجرام.',
      baseFollowers: 2315,
      baseFollowing: 98,
    ),
    SukoonProfileV32(
      id: 'layla',
      nameAr: 'ليلى حسن',
      handle: 'layla_frames',
      bioAr: 'مصورة شوارع القاهرة القديمة.',
      baseFollowers: 512,
      baseFollowing: 441,
    ),
  ],
  posts: <SukoonPostV32>[
    SukoonPostV32(
      id: 'p-sara-1',
      authorId: 'sara',
      textAr: 'خلصت فصلين من رواية جديدة قبل الشغل، والصبح بقى أهدى.',
      minutesAgo: 35,
      baseLikes: 42,
      comments: const <SukoonCommentV32>[
        SukoonCommentV32(
          id: 'c1',
          authorId: 'omar',
          textAr: 'الصبح بدري أحسن وقت للقراءة فعلًا.',
          minutesAgo: 20,
        ),
        SukoonCommentV32(
          id: 'c2',
          authorId: 'layla',
          textAr: 'اسم الرواية إيه؟',
          minutesAgo: 12,
        ),
      ],
    ),
    SukoonPostV32(
      id: 'p-omar-1',
      authorId: 'omar',
      textAr: 'قاعدة صغيرة: كل رقم في الواجهة لازم يكون محسوب من بياناته.',
      minutesAgo: 95,
      baseLikes: 87,
      comments: const <SukoonCommentV32>[
        SukoonCommentV32(
          id: 'c3',
          authorId: 'sara',
          textAr: 'ده بيوفّر أسئلة كتير بعدين.',
          minutesAgo: 60,
        ),
      ],
    ),
    SukoonPostV32(
      id: 'p-me-1',
      authorId: 'me',
      textAr: 'بدأت أرتب مكتبتي على الرفوف من جديد، رف لكل شهر.',
      minutesAgo: 180,
      baseLikes: 19,
      comments: const <SukoonCommentV32>[
        SukoonCommentV32(
          id: 'c4',
          authorId: 'nour',
          textAr: 'فكرة حلوة، هجربها.',
          minutesAgo: 150,
        ),
      ],
    ),
    SukoonPostV32(
      id: 'p-sara-2',
      authorId: 'sara',
      textAr: 'مشوار المشي النهارده كان على الكورنيش، والهوا نضيف.',
      minutesAgo: 320,
      baseLikes: 63,
    ),
    SukoonPostV32(
      id: 'p-nour-1',
      authorId: 'nour',
      textAr: 'شوربة عدس بـ ٢٥٠ جرام عدس وملعقة كمون واحدة، من غير زيادة.',
      minutesAgo: 50,
      baseLikes: 154,
      comments: const <SukoonCommentV32>[
        SukoonCommentV32(
          id: 'c5',
          authorId: 'layla',
          textAr: 'جربتها، مظبوطة.',
          minutesAgo: 30,
        ),
      ],
    ),
    SukoonPostV32(
      id: 'p-layla-1',
      authorId: 'layla',
      textAr: 'صورة من باب زويلة وقت العصر، النور كان في مكانه.',
      minutesAgo: 240,
      baseLikes: 98,
    ),
  ],
  followingIds: const <String>{'sara', 'omar'},
  likedPostIds: const <String>{'p-omar-1'},
  savedPostIds: const <String>{'p-omar-1'},
  composerDraft: 'ملاحظة النهارده: الهدوء في التصميم مش فراغ، ده ترتيب.',
);

/// Owns the social mutations. Refusals are values (false / null
/// plus the named issue on the state), never silent no-ops the
/// UI cannot explain.
class SukoonSocialControllerV32 extends ChangeNotifier {
  SukoonSocialControllerV32([SukoonSocialStateV32? initial])
    : _state = initial ?? sukoonSocialSampleV32();

  SukoonSocialStateV32 _state;
  SukoonSocialStateV32 get state => _state;

  void _replace(SukoonSocialStateV32 next) {
    _state = next;
    notifyListeners();
  }

  /// Follows/unfollows. Following yourself or an unknown id is
  /// refused (false); the follower count moves by exactly one.
  bool toggleFollow(String profileId) {
    if (profileId == _state.meId || _state.profileById(profileId) == null) {
      return false;
    }
    final Set<String> next = <String>{..._state.followingIds};
    if (!next.remove(profileId)) next.add(profileId);
    _replace(_state.copyWith(followingIds: next));
    return true;
  }

  bool toggleLike(String postId) {
    if (_state.postById(postId) == null) return false;
    final Set<String> next = <String>{..._state.likedPostIds};
    if (!next.remove(postId)) next.add(postId);
    _replace(_state.copyWith(likedPostIds: next));
    return true;
  }

  bool toggleSave(String postId) {
    if (_state.postById(postId) == null) return false;
    final Set<String> next = <String>{..._state.savedPostIds};
    if (!next.remove(postId)) next.add(postId);
    _replace(_state.copyWith(savedPostIds: next));
    return true;
  }

  void setDraft(String text) {
    if (text == _state.composerDraft) return;
    _replace(_state.copyWith(composerDraft: text));
  }

  /// Publishes the draft (or [text] when given) as your newest
  /// post. Returns the new post id, or null when validation
  /// refuses — read `state.composerIssues` for the named reason.
  String? publish([String? text]) {
    final String body = (text ?? _state.composerDraft).trim();
    if (_state.composerIssues(body).isNotEmpty) return null;
    final String id = 'mine-${_state.nextSeq}';
    final SukoonPostV32 post = SukoonPostV32(
      id: id,
      authorId: _state.meId,
      textAr: body,
      minutesAgo: 0,
    );
    _replace(
      _state.copyWith(
        posts: <SukoonPostV32>[post, ..._state.posts],
        composerDraft: '',
        nextSeq: _state.nextSeq + 1,
      ),
    );
    return id;
  }

  /// Adds your comment. Refused (false) when the post is unknown
  /// or the text breaks the comment rules.
  bool addComment(String postId, String text) {
    final SukoonPostV32? post = _state.postById(postId);
    if (post == null || _state.commentRefusalAr(text) != null) return false;
    final SukoonCommentV32 comment = SukoonCommentV32(
      id: 'comment-${_state.nextSeq}',
      authorId: _state.meId,
      textAr: text.trim(),
      minutesAgo: 0,
    );
    _replace(
      _state.copyWith(
        posts: <SukoonPostV32>[
          for (final SukoonPostV32 p in _state.posts)
            if (p.id == postId)
              p.copyWith(comments: <SukoonCommentV32>[...p.comments, comment])
            else
              p,
        ],
        nextSeq: _state.nextSeq + 1,
      ),
    );
    return true;
  }

  /// Deletes one of your own posts (and its like/save edges).
  /// Someone else's post is refused.
  bool deleteOwnPost(String postId) {
    final SukoonPostV32? post = _state.postById(postId);
    if (post == null || post.authorId != _state.meId) return false;
    _replace(
      _state.copyWith(
        posts: <SukoonPostV32>[
          for (final SukoonPostV32 p in _state.posts)
            if (p.id != postId) p,
        ],
        likedPostIds: <String>{..._state.likedPostIds}..remove(postId),
        savedPostIds: <String>{..._state.savedPostIds}..remove(postId),
      ),
    );
    return true;
  }

  void reset(SukoonSocialStateV32 next) => _replace(next);
}

// ---------------------------------------------------------------------------
// Commerce — catalog/cart in exact piastres, coupon, shipping, VAT, frozen order
// ---------------------------------------------------------------------------

/// One catalog product. Price and stock are integers (piastres /
/// units); [compareAtPiasters] is the struck-through price when
/// there honestly is one, and savings are derived from it.
@immutable
class SukoonProductV32 {
  const SukoonProductV32({
    required this.id,
    required this.nameAr,
    required this.categoryAr,
    required this.pricePiasters,
    this.compareAtPiasters,
    required this.stock,
    this.noteAr = '',
  });

  final String id;
  final String nameAr;
  final String categoryAr;
  final int pricePiasters;
  final int? compareAtPiasters;
  final int stock;
  final String noteAr;

  SukoonMoneyV32 get price => SukoonMoneyV32(pricePiasters);
  bool get inStock => stock > 0;

  /// Per-unit saving against the compare-at price, 0 when none.
  int get savingPiasters {
    final int? c = compareAtPiasters;
    if (c == null || c <= pricePiasters) return 0;
    return c - pricePiasters;
  }

  /// Discount permille against compare-at (250 = ٢٥٪), floor.
  int get discountPermille => compareAtPiasters == null
      ? 0
      : sukoonPermilleV32(savingPiasters, compareAtPiasters!);

  SukoonProductV32 copyWith({int? stock, int? pricePiasters}) =>
      SukoonProductV32(
        id: id,
        nameAr: nameAr,
        categoryAr: categoryAr,
        pricePiasters: pricePiasters ?? this.pricePiasters,
        compareAtPiasters: compareAtPiasters,
        stock: stock ?? this.stock,
        noteAr: noteAr,
      );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'nameAr': nameAr,
    'categoryAr': categoryAr,
    'pricePiasters': pricePiasters,
    'compareAtPiasters': compareAtPiasters,
    'stock': stock,
    'noteAr': noteAr,
  };

  factory SukoonProductV32.fromJson(Map<String, Object?> json) =>
      SukoonProductV32(
        id: json['id']! as String,
        nameAr: json['nameAr']! as String,
        categoryAr: json['categoryAr']! as String,
        pricePiasters: (json['pricePiasters']! as num).toInt(),
        compareAtPiasters: (json['compareAtPiasters'] as num?)?.toInt(),
        stock: (json['stock']! as num).toInt(),
        noteAr: (json['noteAr'] as String?) ?? '',
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonProductV32 &&
      other.id == id &&
      other.nameAr == nameAr &&
      other.categoryAr == categoryAr &&
      other.pricePiasters == pricePiasters &&
      other.compareAtPiasters == compareAtPiasters &&
      other.stock == stock &&
      other.noteAr == noteAr;

  @override
  int get hashCode => Object.hash(
    id,
    nameAr,
    categoryAr,
    pricePiasters,
    compareAtPiasters,
    stock,
    noteAr,
  );
}

/// One cart line: a product id and a quantity. The line total is
/// always price × quantity from the catalog, never stored.
@immutable
class SukoonCartLineV32 {
  const SukoonCartLineV32({required this.productId, required this.quantity});

  final String productId;
  final int quantity;

  SukoonCartLineV32 copyWith({int? quantity}) => SukoonCartLineV32(
    productId: productId,
    quantity: quantity ?? this.quantity,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'productId': productId,
    'quantity': quantity,
  };

  factory SukoonCartLineV32.fromJson(Map<String, Object?> json) =>
      SukoonCartLineV32(
        productId: json['productId']! as String,
        quantity: (json['quantity']! as num).toInt(),
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonCartLineV32 &&
      other.productId == productId &&
      other.quantity == quantity;

  @override
  int get hashCode => Object.hash(productId, quantity);
}

/// A coupon: percent in basis points (1000 = ١٠٪), capped in
/// piastres, with a minimum subtotal. All three limits are
/// checked and named when they refuse.
@immutable
class SukoonCouponV32 {
  const SukoonCouponV32({
    required this.code,
    required this.percentBasisPoints,
    required this.capPiasters,
    required this.minSubtotalPiasters,
  });

  final String code;
  final int percentBasisPoints;
  final int capPiasters;
  final int minSubtotalPiasters;

  /// Discount on [subtotalPiasters]: percent (half-up integer
  /// math through [SukoonMoneyV32.percentBasisPoints]), capped,
  /// and 0 below the minimum — never negative, never over cap.
  int discountFor(int subtotalPiasters) {
    if (subtotalPiasters < minSubtotalPiasters || subtotalPiasters <= 0) {
      return 0;
    }
    final int raw = SukoonMoneyV32(subtotalPiasters)
        .percentBasisPoints(percentBasisPoints)
        .minorUnits;
    return math.min(capPiasters, raw);
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'code': code,
    'percentBasisPoints': percentBasisPoints,
    'capPiasters': capPiasters,
    'minSubtotalPiasters': minSubtotalPiasters,
  };

  factory SukoonCouponV32.fromJson(Map<String, Object?> json) =>
      SukoonCouponV32(
        code: json['code']! as String,
        percentBasisPoints: (json['percentBasisPoints']! as num).toInt(),
        capPiasters: (json['capPiasters']! as num).toInt(),
        minSubtotalPiasters: (json['minSubtotalPiasters']! as num).toInt(),
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonCouponV32 &&
      other.code == code &&
      other.percentBasisPoints == percentBasisPoints &&
      other.capPiasters == capPiasters &&
      other.minSubtotalPiasters == minSubtotalPiasters;

  @override
  int get hashCode =>
      Object.hash(code, percentBasisPoints, capPiasters, minSubtotalPiasters);
}

/// Delivery zones with their exact fees in piastres.
enum SukoonShippingZoneV32 {
  cairo('القاهرة والجيزة', 4500),
  delta('الدلتا والإسكندرية', 6500),
  upper('الصعيد والبحر الأحمر', 9000);

  const SukoonShippingZoneV32(this.labelAr, this.feePiasters);

  final String labelAr;
  final int feePiasters;
}

/// Named result of a cart mutation — stock refusal is a value
/// the UI can read out, not a silently clamped quantity.
enum SukoonCartResultV32 { done, unknownProduct, outOfStock, exceedsStock }

extension SukoonCartResultV32X on SukoonCartResultV32 {
  String get labelAr => switch (this) {
    SukoonCartResultV32.done => 'اتعملت',
    SukoonCartResultV32.unknownProduct => 'المنتج مش في الكتالوج',
    SukoonCartResultV32.outOfStock => 'المنتج خلص من المخزون',
    SukoonCartResultV32.exceedsStock => 'الكمية أكبر من المخزون المتاح',
  };
}

/// Named result of applying a coupon code.
enum SukoonCouponResultV32 { applied, unknownCode, belowMinimum, emptyCart }

extension SukoonCouponResultV32X on SukoonCouponResultV32 {
  String get labelAr => switch (this) {
    SukoonCouponResultV32.applied => 'الكوبون اتطبق',
    SukoonCouponResultV32.unknownCode => 'الكود مش معروف',
    SukoonCouponResultV32.belowMinimum => 'السلة أقل من حد الكوبون الأدنى',
    SukoonCouponResultV32.emptyCart => 'السلة فاضية',
  };
}

/// Order lifecycle steps, in order. Progress is permille of the
/// step index over the last step — computed, not typed.
enum SukoonOrderStepV32 { placed, preparing, shipped, delivered }

extension SukoonOrderStepV32X on SukoonOrderStepV32 {
  String get labelAr => switch (this) {
    SukoonOrderStepV32.placed => 'اتسجل الطلب',
    SukoonOrderStepV32.preparing => 'بيتجهز',
    SukoonOrderStepV32.shipped => 'طلع للتوصيل',
    SukoonOrderStepV32.delivered => 'وصل',
  };

  int get progressPermille =>
      sukoonPermilleV32(index, SukoonOrderStepV32.values.length - 1);
}

/// One frozen order line: name and unit price copied at
/// checkout, so a later catalog edit cannot rewrite the order.
@immutable
class SukoonOrderLineV32 {
  const SukoonOrderLineV32({
    required this.productId,
    required this.nameAr,
    required this.unitPricePiasters,
    required this.quantity,
  });

  final String productId;
  final String nameAr;
  final int unitPricePiasters;
  final int quantity;

  int get lineTotalPiasters => unitPricePiasters * quantity;

  Map<String, Object?> toJson() => <String, Object?>{
    'productId': productId,
    'nameAr': nameAr,
    'unitPricePiasters': unitPricePiasters,
    'quantity': quantity,
  };

  factory SukoonOrderLineV32.fromJson(Map<String, Object?> json) =>
      SukoonOrderLineV32(
        productId: json['productId']! as String,
        nameAr: json['nameAr']! as String,
        unitPricePiasters: (json['unitPricePiasters']! as num).toInt(),
        quantity: (json['quantity']! as num).toInt(),
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonOrderLineV32 &&
      other.productId == productId &&
      other.nameAr == nameAr &&
      other.unitPricePiasters == unitPricePiasters &&
      other.quantity == quantity;

  @override
  int get hashCode =>
      Object.hash(productId, nameAr, unitPricePiasters, quantity);
}

/// A placed order: frozen lines and frozen totals. The identity
/// total = subtotal − discount + shipping + tax holds by
/// construction and is re-checkable from the fields.
@immutable
class SukoonOrderV32 {
  SukoonOrderV32({
    required this.id,
    required List<SukoonOrderLineV32> lines,
    required this.subtotalPiasters,
    required this.discountPiasters,
    required this.shippingPiasters,
    required this.taxPiasters,
    required this.zone,
    this.couponCode,
    this.step = SukoonOrderStepV32.placed,
  }) : lines = List<SukoonOrderLineV32>.unmodifiable(lines);

  final String id;
  final List<SukoonOrderLineV32> lines;
  final int subtotalPiasters;
  final int discountPiasters;
  final int shippingPiasters;
  final int taxPiasters;
  final SukoonShippingZoneV32 zone;
  final String? couponCode;
  final SukoonOrderStepV32 step;

  int get totalPiasters =>
      subtotalPiasters - discountPiasters + shippingPiasters + taxPiasters;
  SukoonMoneyV32 get total => SukoonMoneyV32(totalPiasters);
  int get itemCount =>
      lines.fold<int>(0, (int a, SukoonOrderLineV32 l) => a + l.quantity);

  /// Frozen lines re-sum to the frozen subtotal.
  bool get linesSumToSubtotal =>
      lines.fold<int>(
        0,
        (int a, SukoonOrderLineV32 l) => a + l.lineTotalPiasters,
      ) ==
      subtotalPiasters;

  SukoonOrderV32 copyWith({SukoonOrderStepV32? step}) => SukoonOrderV32(
    id: id,
    lines: lines,
    subtotalPiasters: subtotalPiasters,
    discountPiasters: discountPiasters,
    shippingPiasters: shippingPiasters,
    taxPiasters: taxPiasters,
    zone: zone,
    couponCode: couponCode,
    step: step ?? this.step,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'lines': _jsonList(lines, (SukoonOrderLineV32 l) => l.toJson()),
    'subtotalPiasters': subtotalPiasters,
    'discountPiasters': discountPiasters,
    'shippingPiasters': shippingPiasters,
    'taxPiasters': taxPiasters,
    'zone': zone.name,
    'couponCode': couponCode,
    'step': step.name,
  };

  factory SukoonOrderV32.fromJson(Map<String, Object?> json) => SukoonOrderV32(
    id: json['id']! as String,
    lines: _fromJsonList(json['lines'], SukoonOrderLineV32.fromJson),
    subtotalPiasters: (json['subtotalPiasters']! as num).toInt(),
    discountPiasters: (json['discountPiasters']! as num).toInt(),
    shippingPiasters: (json['shippingPiasters']! as num).toInt(),
    taxPiasters: (json['taxPiasters']! as num).toInt(),
    zone: SukoonShippingZoneV32.values.byName(json['zone']! as String),
    couponCode: json['couponCode'] as String?,
    step: SukoonOrderStepV32.values.byName(
      (json['step'] as String?) ?? 'placed',
    ),
  );

  @override
  bool operator ==(Object other) =>
      other is SukoonOrderV32 &&
      other.id == id &&
      _listEq(other.lines, lines) &&
      other.subtotalPiasters == subtotalPiasters &&
      other.discountPiasters == discountPiasters &&
      other.shippingPiasters == shippingPiasters &&
      other.taxPiasters == taxPiasters &&
      other.zone == zone &&
      other.couponCode == couponCode &&
      other.step == step;

  @override
  int get hashCode => Object.hash(
    id,
    Object.hashAll(lines),
    subtotalPiasters,
    discountPiasters,
    shippingPiasters,
    taxPiasters,
    zone,
    couponCode,
    step,
  );
}

/// Immutable commerce state: catalog, cart, applied coupon code,
/// delivery zone, placed orders. Every total is computed here in
/// integer piastres; checkout freezes them into an order.
@immutable
class SukoonCommerceStateV32 {
  SukoonCommerceStateV32({
    required List<SukoonProductV32> products,
    List<SukoonCartLineV32> cart = const <SukoonCartLineV32>[],
    List<SukoonCouponV32> coupons = const <SukoonCouponV32>[],
    this.appliedCouponCode,
    this.zone = SukoonShippingZoneV32.cairo,
    List<SukoonOrderV32> orders = const <SukoonOrderV32>[],
    this.freeShippingThresholdPiasters = 50000,
    this.taxBasisPoints = 1400,
    this.nextOrderSeq = 1,
  }) : products = List<SukoonProductV32>.unmodifiable(products),
       cart = List<SukoonCartLineV32>.unmodifiable(cart),
       coupons = List<SukoonCouponV32>.unmodifiable(coupons),
       orders = List<SukoonOrderV32>.unmodifiable(orders) {
    final Set<String> ids = <String>{};
    for (final SukoonProductV32 p in products) {
      if (!ids.add(p.id)) throw ArgumentError('duplicate product ${p.id}');
      if (p.pricePiasters < 0 || p.stock < 0) {
        throw ArgumentError('product ${p.id}: negative price/stock');
      }
    }
    for (final SukoonCartLineV32 l in cart) {
      final SukoonProductV32? p = productById(l.productId);
      if (p == null) {
        throw ArgumentError('cart line: unknown product ${l.productId}');
      }
      if (l.quantity <= 0 || l.quantity > p.stock) {
        throw ArgumentError(
          'cart line ${l.productId}: quantity ${l.quantity} '
          'outside stock ${p.stock}',
        );
      }
    }
  }

  final List<SukoonProductV32> products;
  final List<SukoonCartLineV32> cart;
  final List<SukoonCouponV32> coupons;
  final String? appliedCouponCode;
  final SukoonShippingZoneV32 zone;
  final List<SukoonOrderV32> orders;

  /// Discounted subtotal at/above which shipping is free.
  final int freeShippingThresholdPiasters;

  /// VAT in basis points (1400 = ١٤٪), on the discounted
  /// subtotal. Shipping is not taxed — stated, not hidden.
  final int taxBasisPoints;
  final int nextOrderSeq;

  SukoonProductV32? productById(String id) {
    for (final SukoonProductV32 p in products) {
      if (p.id == id) return p;
    }
    return null;
  }

  SukoonCouponV32? couponByCode(String code) {
    for (final SukoonCouponV32 c in coupons) {
      if (c.code == code.trim().toUpperCase()) return c;
    }
    return null;
  }

  SukoonCouponV32? get appliedCoupon =>
      appliedCouponCode == null ? null : couponByCode(appliedCouponCode!);

  int quantityInCart(String productId) {
    for (final SukoonCartLineV32 l in cart) {
      if (l.productId == productId) return l.quantity;
    }
    return 0;
  }

  /// Stock left after the cart's claim (orders already decremented
  /// the catalog stock at checkout).
  int availableOf(String productId) {
    final SukoonProductV32? p = productById(productId);
    if (p == null) return 0;
    return p.stock - quantityInCart(productId);
  }

  int lineTotalPiasters(SukoonCartLineV32 line) =>
      productById(line.productId)!.pricePiasters * line.quantity;

  bool get cartIsEmpty => cart.isEmpty;
  int get cartItemCount =>
      cart.fold<int>(0, (int a, SukoonCartLineV32 l) => a + l.quantity);
  int get cartDistinctCount => cart.length;

  int get subtotalPiasters => cart.fold<int>(
    0,
    (int a, SukoonCartLineV32 l) => a + lineTotalPiasters(l),
  );

  /// What the compare-at prices would have added, derived.
  int get compareAtSavingsPiasters => cart.fold<int>(
    0,
    (int a, SukoonCartLineV32 l) =>
        a + productById(l.productId)!.savingPiasters * l.quantity,
  );

  int get discountPiasters => appliedCoupon?.discountFor(subtotalPiasters) ?? 0;

  /// True when a coupon is applied but the cart dropped below
  /// its minimum — discount reads ٠ and the UI can say why.
  bool get couponBelowMinimum {
    final SukoonCouponV32? c = appliedCoupon;
    return c != null && subtotalPiasters < c.minSubtotalPiasters;
  }

  int get discountedSubtotalPiasters => subtotalPiasters - discountPiasters;

  bool get freeShipping =>
      !cartIsEmpty &&
      discountedSubtotalPiasters >= freeShippingThresholdPiasters;

  /// Piastres still needed for free shipping, 0 when reached.
  int get toFreeShippingPiasters =>
      math.max(0, freeShippingThresholdPiasters - discountedSubtotalPiasters);

  int get shippingPiasters =>
      cartIsEmpty || freeShipping ? 0 : zone.feePiasters;

  int get taxPiasters =>
      SukoonMoneyV32(discountedSubtotalPiasters)
          .percentBasisPoints(taxBasisPoints)
          .minorUnits;

  int get totalPiasters =>
      discountedSubtotalPiasters + shippingPiasters + taxPiasters;

  SukoonMoneyV32 get subtotal => SukoonMoneyV32(subtotalPiasters);
  SukoonMoneyV32 get discount => SukoonMoneyV32(discountPiasters);
  SukoonMoneyV32 get shipping => SukoonMoneyV32(shippingPiasters);
  SukoonMoneyV32 get tax => SukoonMoneyV32(taxPiasters);
  SukoonMoneyV32 get total => SukoonMoneyV32(totalPiasters);

  /// Cart subtotal share per category, basis points summing to
  /// exactly 10000 when the cart is non-empty.
  Map<String, int> get categorySharesBasisPoints {
    final Map<String, int> byCategory = <String, int>{};
    for (final SukoonCartLineV32 l in cart) {
      final SukoonProductV32 p = productById(l.productId)!;
      byCategory[p.categoryAr] =
          (byCategory[p.categoryAr] ?? 0) + lineTotalPiasters(l);
    }
    final List<String> keys = byCategory.keys.toList();
    final List<int> shares = sukoonBasisPointSharesV32(<int>[
      for (final String k in keys) byCategory[k]!,
    ]);
    return Map<String, int>.unmodifiable(<String, int>{
      for (int i = 0; i < keys.length; i++) keys[i]: shares[i],
    });
  }

  SukoonOrderV32? get lastOrder => orders.isEmpty ? null : orders.last;
  int get ordersTotalPiasters =>
      orders.fold<int>(0, (int a, SukoonOrderV32 o) => a + o.totalPiasters);

  SukoonCommerceStateV32 copyWith({
    List<SukoonProductV32>? products,
    List<SukoonCartLineV32>? cart,
    String? appliedCouponCode,
    bool clearCoupon = false,
    SukoonShippingZoneV32? zone,
    List<SukoonOrderV32>? orders,
    int? nextOrderSeq,
  }) => SukoonCommerceStateV32(
    products: products ?? this.products,
    cart: cart ?? this.cart,
    coupons: coupons,
    appliedCouponCode: clearCoupon
        ? null
        : (appliedCouponCode ?? this.appliedCouponCode),
    zone: zone ?? this.zone,
    orders: orders ?? this.orders,
    freeShippingThresholdPiasters: freeShippingThresholdPiasters,
    taxBasisPoints: taxBasisPoints,
    nextOrderSeq: nextOrderSeq ?? this.nextOrderSeq,
  );

  List<String> get copyLines => <String>[
    'التجارة · الكتالوج ${sukoonFormatIntArV32(products.length)} منتجًا',
    for (final SukoonProductV32 p in products)
      '${p.nameAr}: ${p.price.formatAr()} — '
          '${p.inStock ? 'متاح ${sukoonFormatIntArV32(availableOf(p.id))}' : 'خلص من المخزون'}',
    'السلة ${sukoonFormatIntArV32(cartItemCount)} قطعة، '
        'المجموع الفرعي ${subtotal.formatAr()}',
    if (discountPiasters > 0)
      'خصم الكوبون ${appliedCouponCode ?? ''}: '
          '−${discount.formatAr()}',
    freeShipping
        ? 'الشحن مجاني — عديت حد ${SukoonMoneyV32(freeShippingThresholdPiasters).formatAr()}'
        : 'الشحن لـ${zone.labelAr}: ${shipping.formatAr()}، '
              'ومجاني من ${SukoonMoneyV32(freeShippingThresholdPiasters).formatAr()}',
    'ضريبة القيمة المضافة ${sukoonFormatBasisPointsArV32(taxBasisPoints)}: '
        '${tax.formatAr()}',
    'الإجمالي المستحق ${total.formatAr()}',
    if (lastOrder != null)
      'آخر طلب ${lastOrder!.id}: ${lastOrder!.total.formatAr()} — '
          '${lastOrder!.step.labelAr}',
  ];

  SukoonSlopAuditInput get auditInput => sukoonKitAuditInputV32(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'products': _jsonList(products, (SukoonProductV32 p) => p.toJson()),
    'cart': _jsonList(cart, (SukoonCartLineV32 l) => l.toJson()),
    'coupons': _jsonList(coupons, (SukoonCouponV32 c) => c.toJson()),
    'appliedCouponCode': appliedCouponCode,
    'zone': zone.name,
    'orders': _jsonList(orders, (SukoonOrderV32 o) => o.toJson()),
    'freeShippingThresholdPiasters': freeShippingThresholdPiasters,
    'taxBasisPoints': taxBasisPoints,
    'nextOrderSeq': nextOrderSeq,
  };

  factory SukoonCommerceStateV32.fromJson(Map<String, Object?> json) =>
      SukoonCommerceStateV32(
        products: _fromJsonList(json['products'], SukoonProductV32.fromJson),
        cart: _fromJsonList(json['cart'], SukoonCartLineV32.fromJson),
        coupons: _fromJsonList(json['coupons'], SukoonCouponV32.fromJson),
        appliedCouponCode: json['appliedCouponCode'] as String?,
        zone: SukoonShippingZoneV32.values.byName(
          (json['zone'] as String?) ?? 'cairo',
        ),
        orders: _fromJsonList(json['orders'], SukoonOrderV32.fromJson),
        freeShippingThresholdPiasters:
            (json['freeShippingThresholdPiasters'] as num?)?.toInt() ?? 50000,
        taxBasisPoints: (json['taxBasisPoints'] as num?)?.toInt() ?? 1400,
        nextOrderSeq: (json['nextOrderSeq'] as num?)?.toInt() ?? 1,
      );
}

/// Deterministic sample: ٦ منتجات (واحد خلص)، سلة فيها قطعتين،
/// كوبون AHLAN10 لسه ما اتطبقش، وشحن القاهرة. Sample data,
/// labelled as such in the demo.
SukoonCommerceStateV32 sukoonCommerceSampleV32() => SukoonCommerceStateV32(
  products: const <SukoonProductV32>[
    SukoonProductV32(
      id: 'notebook',
      nameAr: 'دفتر ملاحظات ورق معاد تدويره',
      categoryAr: 'مكتبية',
      pricePiasters: 14500,
      compareAtPiasters: 18000,
      stock: 24,
      noteAr: '١٦٠ صفحة، غلاف صلب',
    ),
    SukoonProductV32(
      id: 'pen',
      nameAr: 'قلم حبر سائل أسود',
      categoryAr: 'مكتبية',
      pricePiasters: 6200,
      stock: 60,
      noteAr: 'سن ٠٫٥ مم',
    ),
    SukoonProductV32(
      id: 'mug',
      nameAr: 'مج خزف مطفي',
      categoryAr: 'بيت',
      pricePiasters: 21000,
      compareAtPiasters: 26000,
      stock: 9,
      noteAr: '٣٥٠ مل، لون حجري',
    ),
    SukoonProductV32(
      id: 'lamp',
      nameAr: 'مصباح مكتب خشب زان',
      categoryAr: 'بيت',
      pricePiasters: 68500,
      stock: 4,
      noteAr: 'إضاءة دافئة بدرجتين',
    ),
    SukoonProductV32(
      id: 'bag',
      nameAr: 'شنطة قماش قطن ثقيل',
      categoryAr: 'خروج',
      pricePiasters: 17500,
      stock: 0,
      noteAr: 'خلصت — هترجع قريب',
    ),
    SukoonProductV32(
      id: 'bottle',
      nameAr: 'زجاجة ماء ستانلس',
      categoryAr: 'خروج',
      pricePiasters: 32000,
      compareAtPiasters: 40000,
      stock: 15,
      noteAr: '٧٥٠ مل، بتحفظ البرودة',
    ),
  ],
  cart: const <SukoonCartLineV32>[
    SukoonCartLineV32(productId: 'notebook', quantity: 2),
    SukoonCartLineV32(productId: 'mug', quantity: 1),
  ],
  coupons: const <SukoonCouponV32>[
    SukoonCouponV32(
      code: 'AHLAN10',
      percentBasisPoints: 1000,
      capPiasters: 10000,
      minSubtotalPiasters: 30000,
    ),
    SukoonCouponV32(
      code: 'SUKOON15',
      percentBasisPoints: 1500,
      capPiasters: 20000,
      minSubtotalPiasters: 80000,
    ),
  ],
);

/// Owns the commerce mutations. Stock and coupon refusals are
/// named enum values; checkout freezes the order and decrements
/// catalog stock in the same step.
class SukoonCommerceControllerV32 extends ChangeNotifier {
  SukoonCommerceControllerV32([SukoonCommerceStateV32? initial])
    : _state = initial ?? sukoonCommerceSampleV32();

  SukoonCommerceStateV32 _state;
  SukoonCommerceStateV32 get state => _state;

  void _replace(SukoonCommerceStateV32 next) {
    _state = next;
    notifyListeners();
  }

  /// Adds [quantity] of a product. Refused by name when the
  /// product is unknown, out of stock, or the cart would exceed
  /// the stock — the quantity is never silently clamped.
  SukoonCartResultV32 addToCart(String productId, [int quantity = 1]) {
    if (quantity <= 0) {
      throw ArgumentError.value(quantity, 'quantity', 'must be positive');
    }
    final SukoonProductV32? p = _state.productById(productId);
    if (p == null) return SukoonCartResultV32.unknownProduct;
    if (!p.inStock) return SukoonCartResultV32.outOfStock;
    final int next = _state.quantityInCart(productId) + quantity;
    if (next > p.stock) return SukoonCartResultV32.exceedsStock;
    _replace(_state.copyWith(cart: _withLine(productId, next)));
    return SukoonCartResultV32.done;
  }

  /// Sets an exact quantity; ٠ removes the line. Over-stock is
  /// refused and the cart is left untouched.
  SukoonCartResultV32 setQuantity(String productId, int quantity) {
    if (quantity < 0) {
      throw ArgumentError.value(quantity, 'quantity', 'must be ≥ 0');
    }
    final SukoonProductV32? p = _state.productById(productId);
    if (p == null) return SukoonCartResultV32.unknownProduct;
    if (quantity > p.stock) {
      return p.inStock
          ? SukoonCartResultV32.exceedsStock
          : SukoonCartResultV32.outOfStock;
    }
    _replace(_state.copyWith(cart: _withLine(productId, quantity)));
    return SukoonCartResultV32.done;
  }

  List<SukoonCartLineV32> _withLine(String productId, int quantity) {
    bool seen = false;
    final List<SukoonCartLineV32> lines = <SukoonCartLineV32>[
      for (final SukoonCartLineV32 l in _state.cart)
        if (l.productId == productId)
          () {
            seen = true;
            return l.copyWith(quantity: quantity);
          }()
        else
          l,
    ];
    if (!seen && quantity > 0) {
      lines.add(SukoonCartLineV32(productId: productId, quantity: quantity));
    }
    return <SukoonCartLineV32>[
      for (final SukoonCartLineV32 l in lines)
        if (l.quantity > 0) l,
    ];
  }

  void removeFromCart(String productId) {
    if (_state.quantityInCart(productId) == 0) return;
    _replace(_state.copyWith(cart: _withLine(productId, 0)));
  }

  void clearCart() {
    if (_state.cartIsEmpty && _state.appliedCouponCode == null) return;
    _replace(
      _state.copyWith(cart: const <SukoonCartLineV32>[], clearCoupon: true),
    );
  }

  /// Applies a coupon code (case-insensitive). Below-minimum and
  /// unknown codes are refused by name and change nothing.
  SukoonCouponResultV32 applyCoupon(String code) {
    if (_state.cartIsEmpty) return SukoonCouponResultV32.emptyCart;
    final SukoonCouponV32? coupon = _state.couponByCode(code);
    if (coupon == null) return SukoonCouponResultV32.unknownCode;
    if (_state.subtotalPiasters < coupon.minSubtotalPiasters) {
      return SukoonCouponResultV32.belowMinimum;
    }
    _replace(_state.copyWith(appliedCouponCode: coupon.code));
    return SukoonCouponResultV32.applied;
  }

  void removeCoupon() {
    if (_state.appliedCouponCode == null) return;
    _replace(_state.copyWith(clearCoupon: true));
  }

  void setZone(SukoonShippingZoneV32 zone) {
    if (zone == _state.zone) return;
    _replace(_state.copyWith(zone: zone));
  }

  /// Freezes the cart into an order: lines snapshot name + unit
  /// price, totals snapshot the exact piastre figures, catalog
  /// stock is decremented, cart and coupon clear. Empty cart
  /// returns null and changes nothing.
  SukoonOrderV32? checkout() {
    if (_state.cartIsEmpty) return null;
    final SukoonOrderV32 order = SukoonOrderV32(
      id: 'order-${_state.nextOrderSeq}',
      lines: <SukoonOrderLineV32>[
        for (final SukoonCartLineV32 l in _state.cart)
          SukoonOrderLineV32(
            productId: l.productId,
            nameAr: _state.productById(l.productId)!.nameAr,
            unitPricePiasters: _state.productById(l.productId)!.pricePiasters,
            quantity: l.quantity,
          ),
      ],
      subtotalPiasters: _state.subtotalPiasters,
      discountPiasters: _state.discountPiasters,
      shippingPiasters: _state.shippingPiasters,
      taxPiasters: _state.taxPiasters,
      zone: _state.zone,
      couponCode: _state.discountPiasters > 0 ? _state.appliedCouponCode : null,
    );
    _replace(
      _state.copyWith(
        products: <SukoonProductV32>[
          for (final SukoonProductV32 p in _state.products)
            p.copyWith(stock: p.stock - _state.quantityInCart(p.id)),
        ],
        cart: const <SukoonCartLineV32>[],
        clearCoupon: true,
        orders: <SukoonOrderV32>[..._state.orders, order],
        nextOrderSeq: _state.nextOrderSeq + 1,
      ),
    );
    return order;
  }

  /// Advances an order one step; delivered (or unknown) is a
  /// no-op returning false.
  bool advanceOrder(String orderId) {
    bool changed = false;
    final List<SukoonOrderV32> orders = <SukoonOrderV32>[
      for (final SukoonOrderV32 o in _state.orders)
        if (o.id == orderId &&
            o.step.index < SukoonOrderStepV32.values.length - 1)
          () {
            changed = true;
            return o.copyWith(
              step: SukoonOrderStepV32.values[o.step.index + 1],
            );
          }()
        else
          o,
    ];
    if (changed) _replace(_state.copyWith(orders: orders));
    return changed;
  }

  void reset(SukoonCommerceStateV32 next) => _replace(next);
}

// ---------------------------------------------------------------------------
// Media — queue/play state in whole seconds, playlists, download states
// ---------------------------------------------------------------------------

/// What a track is. The label is written text, never an icon.
enum SukoonTrackKindV32 { audio, podcast, video }

extension SukoonTrackKindV32X on SukoonTrackKindV32 {
  String get labelAr => switch (this) {
    SukoonTrackKindV32.audio => 'صوت',
    SukoonTrackKindV32.podcast => 'بودكاست',
    SukoonTrackKindV32.video => 'فيديو',
  };
}

/// One media track. Duration in whole seconds, size in whole
/// bytes — progress and storage math stay integer.
@immutable
class SukoonTrackV32 {
  const SukoonTrackV32({
    required this.id,
    required this.titleAr,
    required this.artistAr,
    required this.durationSeconds,
    required this.sizeBytes,
    this.kind = SukoonTrackKindV32.audio,
  });

  final String id;
  final String titleAr;
  final String artistAr;
  final int durationSeconds;
  final int sizeBytes;
  final SukoonTrackKindV32 kind;

  String get durationLabelAr => sukoonFormatClockArV32(durationSeconds);
  String get sizeLabelAr => sukoonFormatBytesArV32(sizeBytes);

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'titleAr': titleAr,
    'artistAr': artistAr,
    'durationSeconds': durationSeconds,
    'sizeBytes': sizeBytes,
    'kind': kind.name,
  };

  factory SukoonTrackV32.fromJson(Map<String, Object?> json) => SukoonTrackV32(
    id: json['id']! as String,
    titleAr: json['titleAr']! as String,
    artistAr: json['artistAr']! as String,
    durationSeconds: (json['durationSeconds']! as num).toInt(),
    sizeBytes: (json['sizeBytes']! as num).toInt(),
    kind: SukoonTrackKindV32.values.byName(
      (json['kind'] as String?) ?? 'audio',
    ),
  );

  @override
  bool operator ==(Object other) =>
      other is SukoonTrackV32 &&
      other.id == id &&
      other.titleAr == titleAr &&
      other.artistAr == artistAr &&
      other.durationSeconds == durationSeconds &&
      other.sizeBytes == sizeBytes &&
      other.kind == kind;

  @override
  int get hashCode =>
      Object.hash(id, titleAr, artistAr, durationSeconds, sizeBytes, kind);
}

/// A playlist: an ordered id list. Count and duration are sums
/// over the tracks it names — removing a track from the library
/// would shrink it honestly (unknown ids are skipped in sums
/// and reported by [SukoonMediaStateV32.playlistMissingCount]).
@immutable
class SukoonPlaylistV32 {
  SukoonPlaylistV32({
    required this.id,
    required this.titleAr,
    required List<String> trackIds,
  }) : trackIds = List<String>.unmodifiable(trackIds);

  final String id;
  final String titleAr;
  final List<String> trackIds;

  bool contains(String trackId) => trackIds.contains(trackId);

  SukoonPlaylistV32 copyWith({List<String>? trackIds}) => SukoonPlaylistV32(
    id: id,
    titleAr: titleAr,
    trackIds: trackIds ?? this.trackIds,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'titleAr': titleAr,
    'trackIds': trackIds,
  };

  factory SukoonPlaylistV32.fromJson(Map<String, Object?> json) =>
      SukoonPlaylistV32(
        id: json['id']! as String,
        titleAr: json['titleAr']! as String,
        trackIds: <String>[
          for (final Object? e in json['trackIds']! as List<Object?>)
            e! as String,
        ],
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonPlaylistV32 &&
      other.id == id &&
      other.titleAr == titleAr &&
      _listEq(other.trackIds, trackIds);

  @override
  int get hashCode => Object.hash(id, titleAr, Object.hashAll(trackIds));
}

/// Download lifecycle of one track. Partial progress lives in
/// the state's permille map; `done` means the full size counts.
enum SukoonDownloadStateV32 { none, queued, downloading, paused, done, failed }

extension SukoonDownloadStateV32X on SukoonDownloadStateV32 {
  String get labelAr => switch (this) {
    SukoonDownloadStateV32.none => 'مش متنزّل',
    SukoonDownloadStateV32.queued => 'في قائمة التنزيل',
    SukoonDownloadStateV32.downloading => 'بيتنزّل',
    SukoonDownloadStateV32.paused => 'التنزيل واقف مؤقتًا',
    SukoonDownloadStateV32.done => 'متنزّل على الجهاز',
    SukoonDownloadStateV32.failed => 'التنزيل وقع — حاول تاني',
  };
}

/// Repeat behaviour at the end of a track / the queue.
enum SukoonRepeatModeV32 { off, all, one }

extension SukoonRepeatModeV32X on SukoonRepeatModeV32 {
  String get labelAr => switch (this) {
    SukoonRepeatModeV32.off => 'التكرار مقفول',
    SukoonRepeatModeV32.all => 'تكرار القائمة كلها',
    SukoonRepeatModeV32.one => 'تكرار المقطع الحالي',
  };
}

/// Immutable media state: library, playlists, play queue with
/// position, and per-track download state + permille. Position
/// is whole seconds; progress is exact permille.
@immutable
class SukoonMediaStateV32 {
  SukoonMediaStateV32({
    required List<SukoonTrackV32> tracks,
    List<SukoonPlaylistV32> playlists = const <SukoonPlaylistV32>[],
    List<String> queueIds = const <String>[],
    this.currentTrackId,
    this.isPlaying = false,
    this.positionSeconds = 0,
    this.repeatMode = SukoonRepeatModeV32.off,
    this.shuffle = false,
    Map<String, SukoonDownloadStateV32> downloads =
        const <String, SukoonDownloadStateV32>{},
    Map<String, int> downloadPermille = const <String, int>{},
    this.storageBudgetBytes = 524288000,
  }) : tracks = List<SukoonTrackV32>.unmodifiable(tracks),
       playlists = List<SukoonPlaylistV32>.unmodifiable(playlists),
       queueIds = List<String>.unmodifiable(queueIds),
       downloads = Map<String, SukoonDownloadStateV32>.unmodifiable(downloads),
       downloadPermille = Map<String, int>.unmodifiable(downloadPermille) {
    final Set<String> ids = <String>{};
    for (final SukoonTrackV32 t in tracks) {
      if (!ids.add(t.id)) throw ArgumentError('duplicate track ${t.id}');
      if (t.durationSeconds <= 0 || t.sizeBytes < 0) {
        throw ArgumentError('track ${t.id}: bad duration/size');
      }
    }
    for (final String id in queueIds) {
      if (trackById(id) == null) {
        throw ArgumentError('queue: unknown track $id');
      }
    }
    if (currentTrackId != null && trackById(currentTrackId!) == null) {
      throw ArgumentError('current: unknown track $currentTrackId');
    }
    if (positionSeconds < 0) {
      throw ArgumentError.value(positionSeconds, 'positionSeconds', '≥ 0');
    }
    for (final int p in downloadPermille.values) {
      if (p < 0 || p > 1000) {
        throw ArgumentError('download permille $p outside 0..1000');
      }
    }
  }

  final List<SukoonTrackV32> tracks;
  final List<SukoonPlaylistV32> playlists;

  /// Play order (track ids). Current track is named separately
  /// so reordering the queue never loses the playing track.
  final List<String> queueIds;
  final String? currentTrackId;
  final bool isPlaying;

  /// Whole seconds into the current track.
  final int positionSeconds;
  final SukoonRepeatModeV32 repeatMode;
  final bool shuffle;
  final Map<String, SukoonDownloadStateV32> downloads;

  /// Partial download progress per track, permille 0..1000.
  final Map<String, int> downloadPermille;

  /// Storage the downloads may use, in bytes (٥٠٠ م.ب sample).
  final int storageBudgetBytes;

  SukoonTrackV32? trackById(String id) {
    for (final SukoonTrackV32 t in tracks) {
      if (t.id == id) return t;
    }
    return null;
  }

  SukoonPlaylistV32? playlistById(String id) {
    for (final SukoonPlaylistV32 p in playlists) {
      if (p.id == id) return p;
    }
    return null;
  }

  SukoonTrackV32? get currentTrack =>
      currentTrackId == null ? null : trackById(currentTrackId!);

  int get queueIndex =>
      currentTrackId == null ? -1 : queueIds.indexOf(currentTrackId!);

  List<SukoonTrackV32> get queueTracks => <SukoonTrackV32>[
    for (final String id in queueIds) trackById(id)!,
  ];

  int get queueDurationSeconds => queueTracks.fold<int>(
    0,
    (int a, SukoonTrackV32 t) => a + t.durationSeconds,
  );

  /// Seconds of queue already played: full tracks before the
  /// current one plus the position inside it.
  int get queueElapsedSeconds {
    int sum = positionSeconds;
    final int idx = queueIndex;
    for (int i = 0; i < idx && i < queueIds.length; i++) {
      sum += trackById(queueIds[i])!.durationSeconds;
    }
    return sum;
  }

  int get queueProgressPermille =>
      sukoonPermilleV32(queueElapsedSeconds, queueDurationSeconds);

  int get currentDurationSeconds => currentTrack?.durationSeconds ?? 0;

  /// Progress inside the current track, exact permille (floor).
  int get progressPermille =>
      sukoonPermilleV32(positionSeconds, currentDurationSeconds);

  int get remainingSeconds =>
      math.max(0, currentDurationSeconds - positionSeconds);

  bool get atQueueEnd => queueIndex >= 0 && queueIndex == queueIds.length - 1;
  bool get hasNext =>
      queueIndex >= 0 &&
      (queueIndex < queueIds.length - 1 ||
          repeatMode == SukoonRepeatModeV32.all);
  bool get hasPrevious => queueIndex > 0 || positionSeconds > 3;

  String? get nextTrackId {
    final int idx = queueIndex;
    if (idx < 0 || queueIds.isEmpty) return null;
    if (idx < queueIds.length - 1) return queueIds[idx + 1];
    if (repeatMode == SukoonRepeatModeV32.all) return queueIds.first;
    return null;
  }

  // Playlists -------------------------------------------------------------
  List<SukoonTrackV32> playlistTracks(SukoonPlaylistV32 playlist) =>
      <SukoonTrackV32>[
        for (final String id in playlist.trackIds)
          if (trackById(id) != null) trackById(id)!,
      ];

  int playlistDurationSeconds(SukoonPlaylistV32 playlist) =>
      playlistTracks(playlist)
          .fold<int>(0, (int a, SukoonTrackV32 t) => a + t.durationSeconds);

  int playlistMissingCount(SukoonPlaylistV32 playlist) =>
      playlist.trackIds.where((String id) => trackById(id) == null).length;

  // Downloads -------------------------------------------------------------
  SukoonDownloadStateV32 downloadStateOf(String trackId) =>
      downloads[trackId] ?? SukoonDownloadStateV32.none;

  int downloadPermilleOf(String trackId) =>
      downloadStateOf(trackId) == SukoonDownloadStateV32.done
      ? 1000
      : (downloadPermille[trackId] ?? 0);

  /// Bytes on device for one track: full size when done, else
  /// size×permille÷1000 floored — byte-exact partial progress.
  int downloadedBytesOf(String trackId) {
    final SukoonTrackV32? t = trackById(trackId);
    if (t == null) return 0;
    if (downloadStateOf(trackId) == SukoonDownloadStateV32.done) {
      return t.sizeBytes;
    }
    return (t.sizeBytes * downloadPermilleOf(trackId)) ~/ 1000;
  }

  int get downloadedCount => tracks
      .where(
        (SukoonTrackV32 t) =>
            downloadStateOf(t.id) == SukoonDownloadStateV32.done,
      )
      .length;

  int get downloadingCount => tracks
      .where(
        (SukoonTrackV32 t) =>
            downloadStateOf(t.id) == SukoonDownloadStateV32.downloading,
      )
      .length;

  int get downloadedBytes => tracks.fold<int>(
    0,
    (int a, SukoonTrackV32 t) => a + downloadedBytesOf(t.id),
  );

  int get storagePermille =>
      sukoonPermilleV32(downloadedBytes, storageBudgetBytes);

  int get libraryDurationSeconds =>
      tracks.fold<int>(0, (int a, SukoonTrackV32 t) => a + t.durationSeconds);

  SukoonMediaStateV32 copyWith({
    List<SukoonPlaylistV32>? playlists,
    List<String>? queueIds,
    String? currentTrackId,
    bool clearCurrent = false,
    bool? isPlaying,
    int? positionSeconds,
    SukoonRepeatModeV32? repeatMode,
    bool? shuffle,
    Map<String, SukoonDownloadStateV32>? downloads,
    Map<String, int>? downloadPermille,
  }) => SukoonMediaStateV32(
    tracks: tracks,
    playlists: playlists ?? this.playlists,
    queueIds: queueIds ?? this.queueIds,
    currentTrackId: clearCurrent
        ? null
        : (currentTrackId ?? this.currentTrackId),
    isPlaying: isPlaying ?? this.isPlaying,
    positionSeconds: positionSeconds ?? this.positionSeconds,
    repeatMode: repeatMode ?? this.repeatMode,
    shuffle: shuffle ?? this.shuffle,
    downloads: downloads ?? this.downloads,
    downloadPermille: downloadPermille ?? this.downloadPermille,
    storageBudgetBytes: storageBudgetBytes,
  );

  List<String> get copyLines => <String>[
    'الميديا · المكتبة ${sukoonFormatIntArV32(tracks.length)} مقطعًا '
        'في ${sukoonFormatClockArV32(libraryDurationSeconds)}',
    if (currentTrack != null)
      '${isPlaying ? 'بيشتغل' : 'واقف'}: ${currentTrack!.titleAr} — '
          '${sukoonFormatClockArV32(positionSeconds)} من '
          '${currentTrack!.durationLabelAr} '
          '(${sukoonFormatPermilleArV32(progressPermille)})'
    else
      'مفيش مقطع شغال دلوقتي',
    'قائمة التشغيل ${sukoonFormatIntArV32(queueIds.length)} مقطعًا، '
        'تقدمها ${sukoonFormatPermilleArV32(queueProgressPermille)}',
    repeatMode.labelAr,
    for (final SukoonPlaylistV32 p in playlists)
      '${p.titleAr}: ${sukoonFormatIntArV32(playlistTracks(p).length)} '
          'مقطعًا في ${sukoonFormatClockArV32(playlistDurationSeconds(p))}',
    'متنزّل ${sukoonFormatIntArV32(downloadedCount)} من '
        '${sukoonFormatIntArV32(tracks.length)}، '
        'على الجهاز ${sukoonFormatBytesArV32(downloadedBytes)} '
        'من ${sukoonFormatBytesArV32(storageBudgetBytes)} '
        '(${sukoonFormatPermilleArV32(storagePermille)})',
  ];

  SukoonSlopAuditInput get auditInput => sukoonKitAuditInputV32(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'tracks': _jsonList(tracks, (SukoonTrackV32 t) => t.toJson()),
    'playlists': _jsonList(playlists, (SukoonPlaylistV32 p) => p.toJson()),
    'queueIds': queueIds,
    'currentTrackId': currentTrackId,
    'isPlaying': isPlaying,
    'positionSeconds': positionSeconds,
    'repeatMode': repeatMode.name,
    'shuffle': shuffle,
    'downloads': <String, Object?>{
      for (final MapEntry<String, SukoonDownloadStateV32> e
          in downloads.entries)
        e.key: e.value.name,
    },
    'downloadPermille': downloadPermille,
    'storageBudgetBytes': storageBudgetBytes,
  };

  factory SukoonMediaStateV32.fromJson(Map<String, Object?> json) =>
      SukoonMediaStateV32(
        tracks: _fromJsonList(json['tracks'], SukoonTrackV32.fromJson),
        playlists: _fromJsonList(json['playlists'], SukoonPlaylistV32.fromJson),
        queueIds: <String>[
          for (final Object? e
              in (json['queueIds'] as List<Object?>?) ?? const <Object?>[])
            e! as String,
        ],
        currentTrackId: json['currentTrackId'] as String?,
        isPlaying: (json['isPlaying'] as bool?) ?? false,
        positionSeconds: (json['positionSeconds'] as num?)?.toInt() ?? 0,
        repeatMode: SukoonRepeatModeV32.values.byName(
          (json['repeatMode'] as String?) ?? 'off',
        ),
        shuffle: (json['shuffle'] as bool?) ?? false,
        downloads: <String, SukoonDownloadStateV32>{
          for (final MapEntry<Object?, Object?> e
              in ((json['downloads'] as Map<Object?, Object?>?) ??
                      const <Object?, Object?>{})
                  .entries)
            e.key! as String: SukoonDownloadStateV32.values.byName(
              e.value! as String,
            ),
        },
        downloadPermille: <String, int>{
          for (final MapEntry<Object?, Object?> e
              in ((json['downloadPermille'] as Map<Object?, Object?>?) ??
                      const <Object?, Object?>{})
                  .entries)
            e.key! as String: (e.value! as num).toInt(),
        },
        storageBudgetBytes:
            (json['storageBudgetBytes'] as num?)?.toInt() ?? 524288000,
      );
}

/// Deterministic sample: ٦ مقاطع، قائمتين، مقطع واقف عند
/// ١:١٥، وتنزيلات بحالات مختلفة. Sample data, labelled as
/// such in the demo.
SukoonMediaStateV32 sukoonMediaSampleV32() => SukoonMediaStateV32(
  tracks: const <SukoonTrackV32>[
    SukoonTrackV32(
      id: 'oud-1',
      titleAr: 'تقاسيم عود على مقام الحجاز',
      artistAr: 'فرقة النيل',
      durationSeconds: 214,
      sizeBytes: 5242880,
    ),
    SukoonTrackV32(
      id: 'piano-1',
      titleAr: 'بيانو هادئ للقراءة',
      artistAr: 'مريم سامي',
      durationSeconds: 187,
      sizeBytes: 4194304,
    ),
    SukoonTrackV32(
      id: 'pod-1',
      titleAr: 'حكايات العمارة القديمة — حلقة ٤',
      artistAr: 'بودكاست المدينة',
      durationSeconds: 1830,
      sizeBytes: 26214400,
      kind: SukoonTrackKindV32.podcast,
    ),
    SukoonTrackV32(
      id: 'qanun-1',
      titleAr: 'قانون وكونترباص',
      artistAr: 'فرقة النيل',
      durationSeconds: 243,
      sizeBytes: 6291456,
    ),
    SukoonTrackV32(
      id: 'vid-1',
      titleAr: 'جولة في سوق الخيامية',
      artistAr: 'قناة الحرفة',
      durationSeconds: 542,
      sizeBytes: 125829120,
      kind: SukoonTrackKindV32.video,
    ),
    SukoonTrackV32(
      id: 'ney-1',
      titleAr: 'ناي على ضفة النيل',
      artistAr: 'حسام رمزي',
      durationSeconds: 176,
      sizeBytes: 3670016,
    ),
  ],
  playlists: <SukoonPlaylistV32>[
    SukoonPlaylistV32(
      id: 'morning',
      titleAr: 'صبح هادئ',
      trackIds: const <String>['piano-1', 'ney-1', 'oud-1'],
    ),
    SukoonPlaylistV32(
      id: 'evening',
      titleAr: 'سهرة طويلة',
      trackIds: const <String>['pod-1', 'qanun-1', 'vid-1'],
    ),
  ],
  queueIds: const <String>['piano-1', 'ney-1', 'oud-1', 'qanun-1'],
  currentTrackId: 'ney-1',
  isPlaying: false,
  positionSeconds: 75,
  downloads: const <String, SukoonDownloadStateV32>{
    'piano-1': SukoonDownloadStateV32.done,
    'ney-1': SukoonDownloadStateV32.done,
    'oud-1': SukoonDownloadStateV32.downloading,
    'pod-1': SukoonDownloadStateV32.paused,
    'vid-1': SukoonDownloadStateV32.failed,
  },
  downloadPermille: const <String, int>{'oud-1': 640, 'pod-1': 250},
);

/// Owns the media mutations: play/pause/seek/tick with repeat
/// rules, queue edits, deterministic shuffle, playlist toggles,
/// and the download lifecycle.
class SukoonMediaControllerV32 extends ChangeNotifier {
  SukoonMediaControllerV32([SukoonMediaStateV32? initial])
    : _state = initial ?? sukoonMediaSampleV32();

  SukoonMediaStateV32 _state;
  SukoonMediaStateV32 get state => _state;

  void _replace(SukoonMediaStateV32 next) {
    _state = next;
    notifyListeners();
  }

  /// Plays [trackId]. With [queueIds] the queue becomes that
  /// list (a playlist, say); without it the track is queued if
  /// absent. Unknown ids are refused.
  bool playTrack(String trackId, {List<String>? queueIds}) {
    if (_state.trackById(trackId) == null) return false;
    List<String> queue = queueIds ?? _state.queueIds;
    for (final String id in queue) {
      if (_state.trackById(id) == null) return false;
    }
    if (!queue.contains(trackId)) queue = <String>[...queue, trackId];
    _replace(
      _state.copyWith(
        queueIds: queue,
        currentTrackId: trackId,
        isPlaying: true,
        positionSeconds: 0,
      ),
    );
    return true;
  }

  bool playPlaylist(String playlistId) {
    final SukoonPlaylistV32? p = _state.playlistById(playlistId);
    if (p == null) return false;
    final List<SukoonTrackV32> tracks = _state.playlistTracks(p);
    if (tracks.isEmpty) return false;
    return playTrack(
      tracks.first.id,
      queueIds: <String>[for (final SukoonTrackV32 t in tracks) t.id],
    );
  }

  void togglePlay() {
    if (_state.currentTrack == null) {
      if (_state.queueIds.isNotEmpty) playTrack(_state.queueIds.first);
      return;
    }
    _replace(_state.copyWith(isPlaying: !_state.isPlaying));
  }

  /// Seeks inside the current track, clamped to its duration.
  void seek(int seconds) {
    if (_state.currentTrack == null) return;
    _replace(
      _state.copyWith(
        positionSeconds: seconds.clamp(0, _state.currentDurationSeconds),
      ),
    );
  }

  void seekBy(int deltaSeconds) => seek(_state.positionSeconds + deltaSeconds);

  /// Advances playback by [seconds] (a timer tick in a host).
  /// Crossing the track end follows the repeat mode: one
  /// restarts, all wraps, off moves on or stops at the queue
  /// end with position parked at the duration — stated, not
  /// silently reset. Returns true when the track changed.
  bool tick(int seconds) {
    if (seconds <= 0) {
      throw ArgumentError.value(seconds, 'seconds', 'must be positive');
    }
    final SukoonTrackV32? current = _state.currentTrack;
    if (current == null || !_state.isPlaying) return false;
    int position = _state.positionSeconds + seconds;
    if (position < current.durationSeconds) {
      _replace(_state.copyWith(positionSeconds: position));
      return false;
    }
    // Crossed the end (possibly by a lot): walk the queue.
    String trackId = current.id;
    while (true) {
      final SukoonTrackV32 track = _state.trackById(trackId)!;
      if (position < track.durationSeconds) break;
      position -= track.durationSeconds;
      if (_state.repeatMode == SukoonRepeatModeV32.one) {
        // Same track again; position already carries the overflow.
        if (position < track.durationSeconds) break;
        continue;
      }
      final int idx = _state.queueIds.indexOf(trackId);
      if (idx >= 0 && idx < _state.queueIds.length - 1) {
        trackId = _state.queueIds[idx + 1];
      } else if (_state.repeatMode == SukoonRepeatModeV32.all &&
          _state.queueIds.isNotEmpty) {
        trackId = _state.queueIds.first;
      } else {
        _replace(
          _state.copyWith(
            currentTrackId: trackId,
            positionSeconds: track.durationSeconds,
            isPlaying: false,
          ),
        );
        return trackId != current.id;
      }
    }
    _replace(
      _state.copyWith(
        currentTrackId: trackId,
        positionSeconds: position,
        isPlaying: true,
      ),
    );
    return trackId != current.id;
  }

  /// Next track (repeat-all wraps). False at the end with
  /// repeat off — playback stops there honestly.
  bool next() {
    final String? id = _state.nextTrackId;
    if (id == null) return false;
    _replace(
      _state.copyWith(
        currentTrackId: id,
        positionSeconds: 0,
        isPlaying: _state.isPlaying,
      ),
    );
    return true;
  }

  /// Previous: past ٣ seconds it restarts the track (the usual
  /// rule, stated in the kit copy); before that it steps back.
  bool previous() {
    final int idx = _state.queueIndex;
    if (idx < 0) return false;
    if (_state.positionSeconds > 3 || idx == 0) {
      _replace(_state.copyWith(positionSeconds: 0));
      return true;
    }
    _replace(
      _state.copyWith(
        currentTrackId: _state.queueIds[idx - 1],
        positionSeconds: 0,
      ),
    );
    return true;
  }

  void cycleRepeat() {
    final SukoonRepeatModeV32 next =
        SukoonRepeatModeV32.values[(_state.repeatMode.index + 1) %
            SukoonRepeatModeV32.values.length];
    _replace(_state.copyWith(repeatMode: next));
  }

  /// Deterministic shuffle: the current track stays first, the
  /// rest are reordered by a fixed-seed LCG so the same queue
  /// always shuffles the same way (testable, no surprise).
  /// Turning shuffle off restores library order for queued ids.
  void toggleShuffle() {
    if (_state.shuffle) {
      final List<String> restored = <String>[
        for (final SukoonTrackV32 t in _state.tracks)
          if (_state.queueIds.contains(t.id)) t.id,
      ];
      _replace(_state.copyWith(queueIds: restored, shuffle: false));
      return;
    }
    final List<String> rest = <String>[
      for (final String id in _state.queueIds)
        if (id != _state.currentTrackId) id,
    ];
    int seed = 32;
    for (int i = rest.length - 1; i > 0; i--) {
      seed = (seed * 1103515245 + 12345) & 0x7fffffff;
      final int j = seed % (i + 1);
      final String tmp = rest[i];
      rest[i] = rest[j];
      rest[j] = tmp;
    }
    _replace(
      _state.copyWith(
        queueIds: <String>[
          if (_state.currentTrackId != null &&
              _state.queueIds.contains(_state.currentTrackId))
            _state.currentTrackId!,
          ...rest,
        ],
        shuffle: true,
      ),
    );
  }

  /// Appends a track to the queue (duplicates refused).
  bool enqueue(String trackId) {
    if (_state.trackById(trackId) == null ||
        _state.queueIds.contains(trackId)) {
      return false;
    }
    _replace(_state.copyWith(queueIds: <String>[..._state.queueIds, trackId]));
    return true;
  }

  /// Removes a queued track; the playing track is refused so
  /// playback never loses its place silently.
  bool removeFromQueue(String trackId) {
    if (trackId == _state.currentTrackId ||
        !_state.queueIds.contains(trackId)) {
      return false;
    }
    _replace(
      _state.copyWith(
        queueIds: <String>[
          for (final String id in _state.queueIds)
            if (id != trackId) id,
        ],
      ),
    );
    return true;
  }

  /// Adds/removes a track in a playlist. Returns the new
  /// membership, or null for unknown playlist/track.
  bool? togglePlaylistTrack(String playlistId, String trackId) {
    final SukoonPlaylistV32? p = _state.playlistById(playlistId);
    if (p == null || _state.trackById(trackId) == null) return null;
    final bool member = p.contains(trackId);
    _replace(
      _state.copyWith(
        playlists: <SukoonPlaylistV32>[
          for (final SukoonPlaylistV32 x in _state.playlists)
            if (x.id == playlistId)
              x.copyWith(
                trackIds: member
                    ? <String>[
                        for (final String id in x.trackIds)
                          if (id != trackId) id,
                      ]
                    : <String>[...x.trackIds, trackId],
              )
            else
              x,
        ],
      ),
    );
    return !member;
  }

  // Downloads ---------------------------------------------------------------
  /// Starts (or resumes/retries) a download. Already-done is a
  /// no-op false; failed keeps its partial permille on retry.
  bool startDownload(String trackId) {
    if (_state.trackById(trackId) == null) return false;
    final SukoonDownloadStateV32 s = _state.downloadStateOf(trackId);
    if (s == SukoonDownloadStateV32.done ||
        s == SukoonDownloadStateV32.downloading) {
      return false;
    }
    _replace(
      _state.copyWith(
        downloads: <String, SukoonDownloadStateV32>{
          ..._state.downloads,
          trackId: SukoonDownloadStateV32.downloading,
        },
      ),
    );
    return true;
  }

  bool pauseDownload(String trackId) {
    if (_state.downloadStateOf(trackId) != SukoonDownloadStateV32.downloading) {
      return false;
    }
    _replace(
      _state.copyWith(
        downloads: <String, SukoonDownloadStateV32>{
          ..._state.downloads,
          trackId: SukoonDownloadStateV32.paused,
        },
      ),
    );
    return true;
  }

  /// Advances a downloading track by [permilleDelta]; reaching
  /// ١٠٠٠‰ flips it to done and pins permille at exactly 1000.
  bool advanceDownload(String trackId, int permilleDelta) {
    if (permilleDelta <= 0) {
      throw ArgumentError.value(permilleDelta, 'permilleDelta', 'positive');
    }
    if (_state.downloadStateOf(trackId) != SukoonDownloadStateV32.downloading) {
      return false;
    }
    final int next = math.min(
      1000,
      _state.downloadPermilleOf(trackId) + permilleDelta,
    );
    _replace(
      _state.copyWith(
        downloads: <String, SukoonDownloadStateV32>{
          ..._state.downloads,
          trackId: next >= 1000
              ? SukoonDownloadStateV32.done
              : SukoonDownloadStateV32.downloading,
        },
        downloadPermille: <String, int>{
          ..._state.downloadPermille,
          trackId: next,
        },
      ),
    );
    return true;
  }

  bool failDownload(String trackId) {
    if (_state.downloadStateOf(trackId) != SukoonDownloadStateV32.downloading) {
      return false;
    }
    _replace(
      _state.copyWith(
        downloads: <String, SukoonDownloadStateV32>{
          ..._state.downloads,
          trackId: SukoonDownloadStateV32.failed,
        },
      ),
    );
    return true;
  }

  /// Deletes a download: state back to none, permille cleared,
  /// bytes freed from the storage figure.
  bool deleteDownload(String trackId) {
    if (_state.downloadStateOf(trackId) == SukoonDownloadStateV32.none) {
      return false;
    }
    _replace(
      _state.copyWith(
        downloads: <String, SukoonDownloadStateV32>{..._state.downloads}
          ..remove(trackId),
        downloadPermille: <String, int>{..._state.downloadPermille}
          ..remove(trackId),
      ),
    );
    return true;
  }

  void reset(SukoonMediaStateV32 next) => _replace(next);
}

// ---------------------------------------------------------------------------
// Widgets — three interactive ledgers on the v28 palette and parts.
// Solid surfaces; the island pill is the only functional-glass element.
// ---------------------------------------------------------------------------

/// Petal corner (v26/v28 mark): three generous corners, one
/// tight bottom-end corner trailing the reading direction.
BorderRadiusDirectional _petalV32(double r) => BorderRadiusDirectional.only(
  topStart: Radius.circular(r),
  topEnd: Radius.circular(r),
  bottomStart: Radius.circular(r),
  bottomEnd: Radius.circular(r * 0.3),
);

class _SectionRuleV32 extends StatelessWidget {
  const _SectionRuleV32({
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
class _ProgressBarV32 extends StatelessWidget {
  const _ProgressBarV32({required this.fraction, required this.palette});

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
          borderRadius: _petalV32(8),
          border: Border.all(color: palette.hairline),
        ),
        child: FractionallySizedBox(
          widthFactor: fraction.clamp(0.0, 1.0),
          alignment: AlignmentDirectional.centerStart,
          child: Container(
            decoration: BoxDecoration(
              color: palette.accent,
              borderRadius: _petalV32(8),
            ),
          ),
        ),
      ),
    );
  }
}

/// A 48px tap chip with a written label. Text, not icons.
class _TapChipV32 extends StatelessWidget {
  const _TapChipV32({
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
            borderRadius: _petalV32(20),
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
/// an optional chip row under it (like/save, +/−, play…).
class _LedgerRowV32 extends StatelessWidget {
  const _LedgerRowV32({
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
class _KitScaffoldV32 extends StatelessWidget {
  const _KitScaffoldV32({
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
abstract class _KitStateV32<W extends StatefulWidget, C extends ChangeNotifier>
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

/// The social kit as an interactive ledger: your counts hero,
/// the composer draft with its validation verdict and publish
/// chip, the feed with like/save/comment chips whose counts move
/// by exactly one, and suggested people with follow chips.
///
/// Pass [controller] to own the state; omit it and the kit runs
/// on the sample internally. [onEventAr] receives one Arabic
/// line per meaningful action.
class SukoonSocialKitV32 extends StatefulWidget {
  const SukoonSocialKitV32({
    super.key,
    this.controller,
    this.dark = false,
    this.onEventAr,
  });

  final SukoonSocialControllerV32? controller;
  final bool dark;
  final ValueChanged<String>? onEventAr;

  @override
  State<SukoonSocialKitV32> createState() => _SukoonSocialKitV32State();
}

class _SukoonSocialKitV32State
    extends _KitStateV32<SukoonSocialKitV32, SukoonSocialControllerV32> {
  @override
  SukoonSocialControllerV32 createController() => SukoonSocialControllerV32();

  @override
  SukoonSocialControllerV32? get providedController => widget.controller;

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette palette = SukoonV28Palette.of(widget.dark);
    final SukoonSocialStateV32 s = controller.state;
    final List<SukoonPostV32> feed = s.feedPosts;
    return _KitScaffoldV32(
      palette: palette,
      islandAr:
          'الخلاصة ${sukoonFormatIntArV32(feed.length)} منشورًا · '
          'محفوظ ${sukoonFormatIntArV32(s.savedPostIds.length)}',
      eyebrowAr: 'سكون · الإصدار ٣٢ · التواصل',
      titleAr:
          'بتتابع ${sukoonFormatIntArV32(s.followingOf(s.meId))}، '
          'وبيتابعك ${sukoonFormatIntArV32(s.followersOf(s.meId))}',
      ledeAr:
          'كل عدد هنا محسوب: الأساس المسجل زائد اللي عملته أنت '
          'بالضبط. بيانات تجريبية، والأزرار بتغيّر السجل فعلًا.',
      numeral: '32',
      children: <Widget>[
        SukoonHeroTileV28(
          label:
              'منشوراتك ${sukoonFormatIntArV32(s.myPostCount)} — '
              'وصلها إعجاب وتعليقات',
          value:
              '${sukoonFormatIntArV32(s.myReceivedLikes)} إعجاب · '
              '${sukoonFormatIntArV32(s.myReceivedComments)} تعليق',
          caption:
              'المحفوظ ${sukoonFormatIntArV32(s.savedPostIds.length)} '
              'من ${sukoonFormatIntArV32(s.posts.length)} '
              '(${sukoonFormatPermilleArV32(s.savedPermille)})',
          palette: palette,
        ),
        const SizedBox(height: 28),
        _SectionRuleV32(
          titleAr: 'منشور جديد',
          trailingAr:
              'باقي ${sukoonFormatIntArV32(s.draftRemaining)} حرفًا '
              'من ${sukoonFormatIntArV32(s.maxPostLength)}',
          palette: palette,
        ),
        const SizedBox(height: 12),
        Text(
          s.composerDraft.isEmpty ? 'المسودة فاضية.' : s.composerDraft,
          style: SukoonTypeScaleV26.body(palette.ink).copyWith(height: 1.8),
        ),
        const SizedBox(height: 8),
        Text(
          s.canPublish
              ? 'المسودة صالحة للنشر.'
              : s.composerIssues().first.labelAr,
          style: SukoonTypeScaleV26.caption(palette.muted)
              .copyWith(height: 1.8),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            _TapChipV32(
              key: const ValueKey<String>('v32-social-publish'),
              labelAr: 'انشر المسودة',
              palette: palette,
              filled: true,
              onTap: s.canPublish
                  ? () {
                      final String? id = controller.publish();
                      if (id != null) {
                        widget.onEventAr?.call(
                          'اتنشر منشورك — منشوراتك بقت '
                          '${sukoonFormatIntArV32(controller.state.myPostCount)}',
                        );
                      }
                    }
                  : null,
            ),
            _TapChipV32(
              key: const ValueKey<String>('v32-social-draft-sample'),
              labelAr: 'مسودة جديدة جاهزة',
              palette: palette,
              onTap: () {
                controller.setDraft(
                  'سطر واحد واضح أحسن من فقرة ملخبطة، في الكتابة والتصميم.',
                );
                widget.onEventAr?.call('اتكتبت مسودة جديدة');
              },
            ),
          ],
        ),
        const SizedBox(height: 28),
        _SectionRuleV32(
          titleAr: 'الخلاصة',
          trailingAr:
              '${sukoonFormatIntArV32(feed.length)} منشورًا، الأحدث أولًا',
          palette: palette,
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < feed.length; i++)
          _LedgerRowV32(
            key: ValueKey<String>('v32-post-${feed[i].id}'),
            labelAr:
                '${s.profileById(feed[i].authorId)!.nameAr} · '
                '${sukoonFormatAgeArV32(feed[i].minutesAgo)}',
            noteAr: feed[i].textAr,
            valueAr:
                'إعجاب ${sukoonFormatIntArV32(s.likesOf(feed[i]))} · '
                'تعليقات ${sukoonFormatIntArV32(feed[i].commentCount)}',
            palette: palette,
            showHairline: i < feed.length - 1,
            chips: <Widget>[
              _TapChipV32(
                key: ValueKey<String>('v32-like-${feed[i].id}'),
                labelAr: s.isLiked(feed[i].id) ? 'شيل الإعجاب' : 'إعجاب',
                palette: palette,
                filled: s.isLiked(feed[i].id),
                onTap: () {
                  controller.toggleLike(feed[i].id);
                  widget.onEventAr?.call(
                    'إعجاب منشور ${s.profileById(feed[i].authorId)!.nameAr} '
                    'بقى ${sukoonFormatIntArV32(controller.state.likesOf(controller.state.postById(feed[i].id)!))}',
                  );
                },
              ),
              _TapChipV32(
                key: ValueKey<String>('v32-save-${feed[i].id}'),
                labelAr: s.isSaved(feed[i].id) ? 'شيل الحفظ' : 'احفظ',
                palette: palette,
                filled: s.isSaved(feed[i].id),
                onTap: () {
                  controller.toggleSave(feed[i].id);
                  widget.onEventAr?.call(
                    controller.state.isSaved(feed[i].id)
                        ? 'اتحفظ المنشور'
                        : 'اتشال المنشور من المحفوظ',
                  );
                },
              ),
              _TapChipV32(
                key: ValueKey<String>('v32-comment-${feed[i].id}'),
                labelAr: 'علّق: نقطة واضحة، شكرًا',
                palette: palette,
                onTap: () {
                  final bool ok = controller.addComment(
                    feed[i].id,
                    'نقطة واضحة، شكرًا.',
                  );
                  if (ok) {
                    widget.onEventAr?.call(
                      'تعليقات المنشور بقت '
                      '${sukoonFormatIntArV32(controller.state.postById(feed[i].id)!.commentCount)}',
                    );
                  }
                },
              ),
            ],
          ),
        const SizedBox(height: 28),
        _SectionRuleV32(
          titleAr: 'ناس ممكن تتابعهم',
          trailingAr: 'مرتبين بعدد المتابعين المحسوب',
          palette: palette,
        ),
        const SizedBox(height: 8),
        if (s.suggestions.isEmpty)
          Text(
            'بتتابع كل الناس اللي في السجل.',
            style: SukoonTypeScaleV26.body(palette.ink).copyWith(height: 1.8),
          ),
        for (int i = 0; i < s.suggestions.length; i++)
          _LedgerRowV32(
            key: ValueKey<String>('v32-person-${s.suggestions[i].id}'),
            labelAr: s.suggestions[i].nameAr,
            noteAr: s.suggestions[i].bioAr,
            valueAr:
                'متابعين ${sukoonFormatIntArV32(s.followersOf(s.suggestions[i].id))}',
            palette: palette,
            showHairline: i < s.suggestions.length - 1,
            chips: <Widget>[
              _TapChipV32(
                key: ValueKey<String>('v32-follow-${s.suggestions[i].id}'),
                labelAr: 'تابع ${s.suggestions[i].nameAr}',
                palette: palette,
                filled: true,
                onTap: () {
                  controller.toggleFollow(s.suggestions[i].id);
                  widget.onEventAr?.call(
                    'بقيت بتتابع ${s.suggestions[i].nameAr} — '
                    'متابعينها ${sukoonFormatIntArV32(controller.state.followersOf(s.suggestions[i].id))}',
                  );
                },
              ),
            ],
          ),
        const SizedBox(height: 20),
        SukoonPrimaryActionV28(
          labelAr: s.canPublish
              ? 'انشر المسودة دلوقتي'
              : 'المسودة لسه مش جاهزة',
          palette: palette,
          onTap: () {
            final String? id = controller.publish();
            widget.onEventAr?.call(
              id != null
                  ? 'اتنشر منشورك'
                  : controller.state.composerIssues().first.labelAr,
            );
          },
        ),
      ],
    );
  }
}

/// The commerce kit as an interactive ledger: total hero with
/// the exact breakdown, catalog rows with add chips (stock
/// refusal read out), cart lines with quantity chips, coupon
/// and zone chips, checkout that freezes the order, and the
/// last order with its step-advance chip.
class SukoonCommerceKitV32 extends StatefulWidget {
  const SukoonCommerceKitV32({
    super.key,
    this.controller,
    this.dark = false,
    this.onEventAr,
  });

  final SukoonCommerceControllerV32? controller;
  final bool dark;
  final ValueChanged<String>? onEventAr;

  @override
  State<SukoonCommerceKitV32> createState() => _SukoonCommerceKitV32State();
}

class _SukoonCommerceKitV32State
    extends _KitStateV32<SukoonCommerceKitV32, SukoonCommerceControllerV32> {
  @override
  SukoonCommerceControllerV32 createController() =>
      SukoonCommerceControllerV32();

  @override
  SukoonCommerceControllerV32? get providedController => widget.controller;

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette palette = SukoonV28Palette.of(widget.dark);
    final SukoonCommerceStateV32 s = controller.state;
    final SukoonOrderV32? order = s.lastOrder;
    return _KitScaffoldV32(
      palette: palette,
      islandAr: s.cartIsEmpty
          ? 'السلة فاضية'
          : 'السلة ${sukoonFormatIntArV32(s.cartItemCount)} قطعة · '
                '${s.total.formatAr()}',
      eyebrowAr: 'سكون · الإصدار ٣٢ · التجارة',
      titleAr: s.cartIsEmpty
          ? 'الكتالوج جاهز، والسلة فاضية'
          : 'إجمالي السلة ${s.total.formatAr()} بالقرش المضبوط',
      ledeAr:
          'خصم وشحن وضريبة ١٤٪ بأعداد صحيحة، والمخزون بيرفض '
          'بالاسم. بيانات تجريبية، والإتمام بيجمّد الطلب.',
      numeral: '32',
      children: <Widget>[
        SukoonHeroTileV28(
          label:
              'المستحق — فرعي ${s.subtotal.formatAr()}'
              '${s.discountPiasters > 0 ? '، خصم −${s.discount.formatAr()}' : ''}',
          value: s.total.formatAr(),
          caption:
              'شحن ${s.freeShipping ? 'مجاني' : s.shipping.formatAr()} '
              'لـ${s.zone.labelAr} · ضريبة ${s.tax.formatAr()}'
              '${s.freeShipping ? '' : ' · باقي ${SukoonMoneyV32(s.toFreeShippingPiasters).formatAr()} للشحن المجاني'}',
          palette: palette,
        ),
        const SizedBox(height: 28),
        _SectionRuleV32(
          titleAr: 'الكتالوج',
          trailingAr: 'اضغط «ضيف» — المخزون بيتحسب',
          palette: palette,
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < s.products.length; i++)
          _LedgerRowV32(
            key: ValueKey<String>('v32-product-${s.products[i].id}'),
            labelAr: s.products[i].nameAr,
            noteAr:
                '${s.products[i].categoryAr} · ${s.products[i].noteAr} · '
                '${s.products[i].inStock ? 'متاح ${sukoonFormatIntArV32(s.availableOf(s.products[i].id))} من ${sukoonFormatIntArV32(s.products[i].stock)}' : 'خلص من المخزون'}'
                '${s.products[i].savingPiasters > 0 ? ' · وفّر ${SukoonMoneyV32(s.products[i].savingPiasters).formatAr()} (${sukoonFormatPermilleArV32(s.products[i].discountPermille)})' : ''}',
            valueAr: s.products[i].price.formatAr(),
            palette: palette,
            showHairline: i < s.products.length - 1,
            chips: <Widget>[
              _TapChipV32(
                key: ValueKey<String>('v32-add-${s.products[i].id}'),
                labelAr: 'ضيف للسلة',
                palette: palette,
                filled: s.quantityInCart(s.products[i].id) > 0,
                onTap: () {
                  final SukoonCartResultV32 r = controller.addToCart(
                    s.products[i].id,
                  );
                  widget.onEventAr?.call(
                    r == SukoonCartResultV32.done
                        ? 'اتضاف ${s.products[i].nameAr} — الإجمالي '
                              '${controller.state.total.formatAr()}'
                        : '${s.products[i].nameAr}: ${r.labelAr}',
                  );
                },
              ),
            ],
          ),
        const SizedBox(height: 28),
        _SectionRuleV32(
          titleAr: 'السلة',
          trailingAr:
              '${sukoonFormatIntArV32(s.cartItemCount)} قطعة · '
              'فرعي ${s.subtotal.formatAr()}',
          palette: palette,
        ),
        const SizedBox(height: 8),
        if (s.cartIsEmpty)
          Text(
            'مفيش حاجة في السلة لسه.',
            style: SukoonTypeScaleV26.body(palette.ink).copyWith(height: 1.8),
          ),
        for (int i = 0; i < s.cart.length; i++)
          _LedgerRowV32(
            key: ValueKey<String>('v32-cart-${s.cart[i].productId}'),
            labelAr: s.productById(s.cart[i].productId)!.nameAr,
            noteAr:
                '${sukoonFormatIntArV32(s.cart[i].quantity)} × '
                '${s.productById(s.cart[i].productId)!.price.formatAr()}',
            valueAr: SukoonMoneyV32(s.lineTotalPiasters(s.cart[i])).formatAr(),
            palette: palette,
            showHairline: i < s.cart.length - 1,
            chips: <Widget>[
              _TapChipV32(
                key: ValueKey<String>('v32-inc-${s.cart[i].productId}'),
                labelAr: 'زوّد واحدة',
                palette: palette,
                onTap: () {
                  final SukoonCartResultV32 r = controller.addToCart(
                    s.cart[i].productId,
                  );
                  widget.onEventAr?.call(
                    r == SukoonCartResultV32.done
                        ? 'الإجمالي بقى ${controller.state.total.formatAr()}'
                        : r.labelAr,
                  );
                },
              ),
              _TapChipV32(
                key: ValueKey<String>('v32-dec-${s.cart[i].productId}'),
                labelAr: 'نقّص واحدة',
                palette: palette,
                onTap: () {
                  controller.setQuantity(
                    s.cart[i].productId,
                    s.cart[i].quantity - 1,
                  );
                  widget.onEventAr?.call(
                    'الإجمالي بقى ${controller.state.total.formatAr()}',
                  );
                },
              ),
            ],
          ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final SukoonCouponV32 c in s.coupons)
              _TapChipV32(
                key: ValueKey<String>('v32-coupon-${c.code}'),
                labelAr:
                    'كوبون ${c.code} '
                    '(${sukoonFormatBasisPointsArV32(c.percentBasisPoints)})',
                palette: palette,
                filled: s.appliedCouponCode == c.code,
                onTap: () {
                  final SukoonCouponResultV32 r = controller.applyCoupon(
                    c.code,
                  );
                  widget.onEventAr?.call(
                    r == SukoonCouponResultV32.applied
                        ? 'خصم ${controller.state.discount.formatAr()} — '
                              'الإجمالي ${controller.state.total.formatAr()}'
                        : '${c.code}: ${r.labelAr}',
                  );
                },
              ),
            for (final SukoonShippingZoneV32 z in SukoonShippingZoneV32.values)
              _TapChipV32(
                key: ValueKey<String>('v32-zone-${z.name}'),
                labelAr: 'شحن ${z.labelAr}',
                palette: palette,
                filled: s.zone == z,
                onTap: () {
                  controller.setZone(z);
                  widget.onEventAr?.call(
                    'الشحن لـ${z.labelAr} — الإجمالي '
                    '${controller.state.total.formatAr()}',
                  );
                },
              ),
          ],
        ),
        if (order != null) ...<Widget>[
          const SizedBox(height: 28),
          _SectionRuleV32(
            titleAr: 'آخر طلب',
            trailingAr:
                '${order.id} · ${order.step.labelAr} '
                '(${sukoonFormatPermilleArV32(order.step.progressPermille)})',
            palette: palette,
          ),
          const SizedBox(height: 8),
          _LedgerRowV32(
            key: ValueKey<String>('v32-order-${order.id}'),
            labelAr:
                '${sukoonFormatIntArV32(order.itemCount)} قطعة لـ${order.zone.labelAr}',
            noteAr:
                'فرعي ${SukoonMoneyV32(order.subtotalPiasters).formatAr()}'
                '${order.discountPiasters > 0 ? ' · خصم −${SukoonMoneyV32(order.discountPiasters).formatAr()}' : ''}'
                ' · شحن ${SukoonMoneyV32(order.shippingPiasters).formatAr()}'
                ' · ضريبة ${SukoonMoneyV32(order.taxPiasters).formatAr()}',
            valueAr: order.total.formatAr(),
            palette: palette,
            showHairline: false,
            chips: <Widget>[
              _TapChipV32(
                key: const ValueKey<String>('v32-order-advance'),
                labelAr: 'قدّم خطوة الطلب',
                palette: palette,
                onTap: () {
                  final bool ok = controller.advanceOrder(order.id);
                  widget.onEventAr?.call(
                    ok
                        ? 'الطلب بقى: ${controller.state.lastOrder!.step.labelAr}'
                        : 'الطلب وصل خلاص',
                  );
                },
              ),
            ],
          ),
        ],
        const SizedBox(height: 20),
        SukoonPrimaryActionV28(
          labelAr: s.cartIsEmpty
              ? 'السلة فاضية — ضيف منتج الأول'
              : 'إتمام الشراء بـ${s.total.formatAr()}',
          palette: palette,
          onTap: () {
            final SukoonOrderV32? placed = controller.checkout();
            widget.onEventAr?.call(
              placed != null
                  ? 'اتسجل ${placed.id} بـ${placed.total.formatAr()} '
                        'واتجمّدت أسعاره'
                  : 'السلة فاضية، مفيش طلب يتعمل',
            );
          },
        ),
      ],
    );
  }
}

/// The media kit as an interactive ledger: now-playing hero
/// with exact progress, transport chips (play/pause, ±١٥ ثانية،
/// التالي/السابق، تكرار، خلط)، the queue rows, playlists with
/// summed durations, and download rows with byte progress.
class SukoonMediaKitV32 extends StatefulWidget {
  const SukoonMediaKitV32({
    super.key,
    this.controller,
    this.dark = false,
    this.onEventAr,
  });

  final SukoonMediaControllerV32? controller;
  final bool dark;
  final ValueChanged<String>? onEventAr;

  @override
  State<SukoonMediaKitV32> createState() => _SukoonMediaKitV32State();
}

class _SukoonMediaKitV32State
    extends _KitStateV32<SukoonMediaKitV32, SukoonMediaControllerV32> {
  @override
  SukoonMediaControllerV32 createController() => SukoonMediaControllerV32();

  @override
  SukoonMediaControllerV32? get providedController => widget.controller;

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette palette = SukoonV28Palette.of(widget.dark);
    final SukoonMediaStateV32 s = controller.state;
    final SukoonTrackV32? current = s.currentTrack;
    return _KitScaffoldV32(
      palette: palette,
      islandAr: current == null
          ? 'مفيش مقطع شغال'
          : '${s.isPlaying ? 'بيشتغل' : 'واقف'}: ${current.titleAr} '
                '${sukoonFormatClockArV32(s.positionSeconds)}',
      eyebrowAr: 'سكون · الإصدار ٣٢ · الميديا',
      titleAr: current == null
          ? 'المكتبة جاهزة للتشغيل'
          : '${current.titleAr} — ${sukoonFormatPermilleArV32(s.progressPermille)}',
      ledeAr:
          'الموضع بالثانية والتقدم بالألف المضبوط، والتنزيلات '
          'بالبايت. بيانات تجريبية، والأزرار بتحرك السجل فعلًا.',
      numeral: '32',
      children: <Widget>[
        SukoonHeroTileV28(
          label: current == null
              ? 'المكتبة ${sukoonFormatIntArV32(s.tracks.length)} مقطعًا'
              : '${current.artistAr} · ${current.kind.labelAr} · '
                    '${s.isPlaying ? 'بيشتغل' : 'واقف مؤقتًا'}',
          value: current == null
              ? sukoonFormatClockArV32(s.libraryDurationSeconds)
              : '${sukoonFormatClockArV32(s.positionSeconds)} / '
                    '${current.durationLabelAr}',
          caption:
              'باقي ${sukoonFormatClockArV32(s.remainingSeconds)} في '
              'المقطع · القائمة ${sukoonFormatPermilleArV32(s.queueProgressPermille)} · '
              '${s.repeatMode.labelAr}',
          palette: palette,
        ),
        const SizedBox(height: 12),
        _ProgressBarV32(fraction: s.progressPermille / 1000, palette: palette),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            _TapChipV32(
              key: const ValueKey<String>('v32-media-toggle'),
              labelAr: s.isPlaying ? 'وقّف مؤقتًا' : 'شغّل',
              palette: palette,
              filled: true,
              onTap: () {
                controller.togglePlay();
                widget.onEventAr?.call(
                  controller.state.isPlaying ? 'اشتغل' : 'وقف مؤقتًا',
                );
              },
            ),
            _TapChipV32(
              key: const ValueKey<String>('v32-media-back15'),
              labelAr: 'ارجع ١٥ ثانية',
              palette: palette,
              onTap: () {
                controller.seekBy(-15);
                widget.onEventAr?.call(
                  'الموضع ${sukoonFormatClockArV32(controller.state.positionSeconds)}',
                );
              },
            ),
            _TapChipV32(
              key: const ValueKey<String>('v32-media-fwd15'),
              labelAr: 'قدّم ١٥ ثانية',
              palette: palette,
              onTap: () {
                controller.seekBy(15);
                widget.onEventAr?.call(
                  'الموضع ${sukoonFormatClockArV32(controller.state.positionSeconds)}',
                );
              },
            ),
            _TapChipV32(
              key: const ValueKey<String>('v32-media-next'),
              labelAr: 'المقطع التالي',
              palette: palette,
              onTap: () {
                final bool ok = controller.next();
                widget.onEventAr?.call(
                  ok
                      ? 'التالي: ${controller.state.currentTrack!.titleAr}'
                      : 'القائمة خلصت والتكرار مقفول',
                );
              },
            ),
            _TapChipV32(
              key: const ValueKey<String>('v32-media-prev'),
              labelAr: 'السابق (بعد ٣ ثواني يعيد المقطع)',
              palette: palette,
              onTap: () {
                controller.previous();
                widget.onEventAr?.call(
                  'دلوقتي: ${controller.state.currentTrack?.titleAr ?? 'مفيش'}',
                );
              },
            ),
            _TapChipV32(
              key: const ValueKey<String>('v32-media-repeat'),
              labelAr: s.repeatMode.labelAr,
              palette: palette,
              filled: s.repeatMode != SukoonRepeatModeV32.off,
              onTap: () {
                controller.cycleRepeat();
                widget.onEventAr?.call(controller.state.repeatMode.labelAr);
              },
            ),
            _TapChipV32(
              key: const ValueKey<String>('v32-media-shuffle'),
              labelAr: s.shuffle ? 'الخلط شغال' : 'اخلط القائمة',
              palette: palette,
              filled: s.shuffle,
              onTap: () {
                controller.toggleShuffle();
                widget.onEventAr?.call(
                  controller.state.shuffle
                      ? 'اتخلطت القائمة بنفس الترتيب كل مرة'
                      : 'رجع ترتيب المكتبة',
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 28),
        _SectionRuleV32(
          titleAr: 'قائمة التشغيل',
          trailingAr:
              '${sukoonFormatIntArV32(s.queueIds.length)} مقطعًا في '
              '${sukoonFormatClockArV32(s.queueDurationSeconds)}',
          palette: palette,
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < s.queueTracks.length; i++)
          _LedgerRowV32(
            key: ValueKey<String>('v32-queue-${s.queueTracks[i].id}'),
            labelAr: s.queueTracks[i].titleAr,
            noteAr:
                '${s.queueTracks[i].artistAr} · ${s.queueTracks[i].kind.labelAr}'
                '${s.queueTracks[i].id == s.currentTrackId ? ' · ده الحالي' : ''}',
            valueAr: s.queueTracks[i].durationLabelAr,
            palette: palette,
            valueAccent: s.queueTracks[i].id == s.currentTrackId,
            showHairline: i < s.queueTracks.length - 1,
            onTap: () {
              controller.playTrack(s.queueTracks[i].id);
              widget.onEventAr?.call('بيشتغل: ${s.queueTracks[i].titleAr}');
            },
          ),
        const SizedBox(height: 28),
        _SectionRuleV32(
          titleAr: 'القوائم',
          trailingAr: 'المدة مجموع مقاطعها بالضبط',
          palette: palette,
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < s.playlists.length; i++)
          _LedgerRowV32(
            key: ValueKey<String>('v32-playlist-${s.playlists[i].id}'),
            labelAr: s.playlists[i].titleAr,
            noteAr:
                '${sukoonFormatIntArV32(s.playlistTracks(s.playlists[i]).length)} '
                'مقطعًا',
            valueAr: sukoonFormatClockArV32(
              s.playlistDurationSeconds(s.playlists[i]),
            ),
            palette: palette,
            showHairline: i < s.playlists.length - 1,
            chips: <Widget>[
              _TapChipV32(
                key: ValueKey<String>('v32-play-playlist-${s.playlists[i].id}'),
                labelAr: 'شغّل القائمة',
                palette: palette,
                filled: true,
                onTap: () {
                  controller.playPlaylist(s.playlists[i].id);
                  widget.onEventAr?.call(
                    'بتشتغل قائمة ${s.playlists[i].titleAr}',
                  );
                },
              ),
            ],
          ),
        const SizedBox(height: 28),
        _SectionRuleV32(
          titleAr: 'التنزيلات',
          trailingAr:
              'على الجهاز ${sukoonFormatBytesArV32(s.downloadedBytes)} '
              'من ${sukoonFormatBytesArV32(s.storageBudgetBytes)} '
              '(${sukoonFormatPermilleArV32(s.storagePermille)})',
          palette: palette,
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < s.tracks.length; i++)
          _LedgerRowV32(
            key: ValueKey<String>('v32-download-${s.tracks[i].id}'),
            labelAr: s.tracks[i].titleAr,
            noteAr:
                '${s.downloadStateOf(s.tracks[i].id).labelAr} · '
                '${sukoonFormatBytesArV32(s.downloadedBytesOf(s.tracks[i].id))} '
                'من ${s.tracks[i].sizeLabelAr}',
            valueAr: sukoonFormatPermilleArV32(
              s.downloadPermilleOf(s.tracks[i].id),
            ),
            palette: palette,
            showHairline: i < s.tracks.length - 1,
            chips: <Widget>[
              if (s.downloadStateOf(s.tracks[i].id) ==
                  SukoonDownloadStateV32.downloading) ...<Widget>[
                _TapChipV32(
                  key: ValueKey<String>('v32-dl-advance-${s.tracks[i].id}'),
                  labelAr: 'كمّل التنزيل خطوة',
                  palette: palette,
                  filled: true,
                  onTap: () {
                    controller.advanceDownload(s.tracks[i].id, 200);
                    widget.onEventAr?.call(
                      '${s.tracks[i].titleAr}: '
                      '${controller.state.downloadStateOf(s.tracks[i].id).labelAr} '
                      '(${sukoonFormatPermilleArV32(controller.state.downloadPermilleOf(s.tracks[i].id))})',
                    );
                  },
                ),
                _TapChipV32(
                  key: ValueKey<String>('v32-dl-pause-${s.tracks[i].id}'),
                  labelAr: 'وقّف التنزيل',
                  palette: palette,
                  onTap: () {
                    controller.pauseDownload(s.tracks[i].id);
                    widget.onEventAr?.call('وقف تنزيل ${s.tracks[i].titleAr}');
                  },
                ),
              ] else if (s.downloadStateOf(s.tracks[i].id) !=
                  SukoonDownloadStateV32.done)
                _TapChipV32(
                  key: ValueKey<String>('v32-dl-start-${s.tracks[i].id}'),
                  labelAr:
                      s.downloadStateOf(s.tracks[i].id) ==
                          SukoonDownloadStateV32.failed
                      ? 'حاول التنزيل تاني'
                      : 'نزّل على الجهاز',
                  palette: palette,
                  onTap: () {
                    controller.startDownload(s.tracks[i].id);
                    widget.onEventAr?.call('بدأ تنزيل ${s.tracks[i].titleAr}');
                  },
                )
              else
                _TapChipV32(
                  key: ValueKey<String>('v32-dl-delete-${s.tracks[i].id}'),
                  labelAr: 'امسح من الجهاز',
                  palette: palette,
                  onTap: () {
                    controller.deleteDownload(s.tracks[i].id);
                    widget.onEventAr?.call(
                      'اتمسح ${s.tracks[i].titleAr} — على الجهاز '
                      '${sukoonFormatBytesArV32(controller.state.downloadedBytes)}',
                    );
                  },
                ),
            ],
          ),
        const SizedBox(height: 20),
        SukoonPrimaryActionV28(
          labelAr: s.isPlaying ? 'وقّف مؤقتًا' : 'شغّل المقطع الحالي',
          palette: palette,
          onTap: () {
            controller.togglePlay();
            widget.onEventAr?.call(
              controller.state.isPlaying
                  ? 'بيشتغل: ${controller.state.currentTrack?.titleAr ?? ''}'
                  : 'وقف مؤقتًا عند '
                        '${sukoonFormatClockArV32(controller.state.positionSeconds)}',
            );
          },
        ),
      ],
    );
  }
}
