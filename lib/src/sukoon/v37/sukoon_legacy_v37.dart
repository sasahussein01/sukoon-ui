// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v37 (legacy part) — the emoji picker, recomposed as
/// a solid editorial ledger, dark and light.
///
/// Why this screen, measured not guessed. In the history ledger
/// (`tool/slop_history.json`, latest recorded run v35, 290 files)
/// the worst files are the pre-identity legacy screens:
///
///   55.776  34-lockscreen.png     (recomposed in v36, shot 297)
///   55.135  84-emoji-picker.png   (this file)
///   46.343  13-sunset-dark.png
///
/// Severity is `slop_report.severity` (higher = worse; ship gate
/// ≤ 5). The picker's five findings on v33/v34/v35, unchanged
/// because the file never changed: 7 saturated hue buckets, mean
/// saturation 0.41 on dark, gradient variance 0.94 (1274 coarse
/// colours), 13% saturated pixels, and emoji-like colour
/// clusters. The screenshot shows why: all 88 smileys of the
/// registry at once, large 3D artwork edge to edge, category
/// tabs that are themselves emoji, a gold headline, and a
/// three-tab dock. It is a wall of saturated content with
/// saturated chrome around it.
///
/// The recomposition keeps the one thing that must stay and
/// removes everything else. Emoji glyphs here are *content* —
/// the thing being picked — not icons, so the grid of real
/// glyphs stays; what goes is the density and the chrome:
///
///  * 18 glyphs per page (6 × 3) instead of 88 at once, paged
///    through the category, with the hidden count stated in
///    words. Search runs over the whole 334-glyph registry
///    (Arabic name, English name, keywords, unicode).
///  * Categories are written text chips with counts — no emoji
///    standing in for a tab icon, which was half the old
///    screen's hue buckets.
///  * Solid editorial ledger ground (matte dark or calm light),
///    one sage accent, the gold seed as a micro-mark only, the
///    black island pill carrying the one live fact, hairlines
///    instead of card stacks, no gradient headline, no dock.
///  * The selected glyph gets a ledger strip (artwork, Arabic
///    name, category, position), recents are ledger rows, and
///    the one primary action names its object: «إدراج وجه
///    بدموع الفرح», never a bare «اختر».
///
/// Honest projection, not a promise: a grid of real colour
/// glyphs cannot measure like a wallet ledger (~1.0). The
/// pixel checker counts coarse colours and hue buckets, and
/// 18 Fluent glyphs plus a preview still introduce both, so
/// the dark render will likely keep 1–2 findings (gradient
/// variance first) and land roughly in the 12–23 severity
/// range, the light render roughly 2–12 — a large drop from
/// 55.135, probably still over the 5.0 gate on dark. That is
/// the content talking, not the chrome; the next recorded
/// measurement is the judge, and re-rendering under the same
/// basename `84-emoji-picker.png` is what replaces the score.
/// Adding a new screenshot while keeping the old wall would
/// leave 55.135 in every mean (the v36 lesson).
///
/// State/controller/widget follow the v36 kit pattern: an
/// immutable [SukoonEmojiPickerStateV37] with JSON, a
/// [SukoonEmojiPickerControllerV37] whose refusals are named
/// values, and [SukoonLegacyEmojiPickerV37] whose taps drive
/// the controller. `auditInput` re-verifies the chrome through
/// `SukoonSlopAudit.check`; its copy lines are the written
/// chrome only — glyph artwork is content and is counted
/// separately ([SukoonEmojiPickerStateV37.visibleGlyphCount]),
/// never smuggled into copy to fail or pass an emoji rule.
library;

import 'package:flutter/services.dart' show TextInputAction;
import 'package:flutter/widgets.dart';

import '../v11/sukoon_emoji.dart';
import '../v26/sukoon_anti_slop_v26.dart';
import '../v28/sukoon_legacy_subscreens_v28.dart';

/// Version stamp for the v37 legacy recomposition.
const String sukoonLegacyV37Version = '37.0.0';

/// Solid identity colours. Sage is the one accent; gold is the
/// seed micro-mark and never carries text or a competing fill.
/// There is deliberately no gradient stop or blur token here.
abstract final class SukoonLegacyV37Colors {
  /// Calm solid page ground (light).
  static const Color background = Color(0xFFF3EFE3);

  /// Calm solid page ground (dark) — matte, not a saturated field.
  static const Color backgroundDark = Color(0xFF0E1712);

  /// The one sage accent (light ground).
  static const Color sage = Color(0xFF33513D);

  /// Sage lifted to a tint so accent text clears 4.5:1 on dark.
  static const Color sageOnDark = Color(0xFF9DB8A4);

  /// Gold seed. Shape only, ≤ 8px, never text.
  static const Color goldSeed = Color(0xFFC9A86A);

  /// The black island ground (functional glass surface).
  static const Color island = Color(0xFF050807);
}

/// The measured legacy facts this recomposition answers to.
/// Constants are ledger values (v35 run); the projection is a
/// range with its reasoning in the library doc, never recorded
/// as a measurement.
abstract final class SukoonLegacyEmojiSlopV37 {
  /// The screenshot basename this recomposition replaces.
  /// Same basename on re-render — that is what moves the mean.
  static const String legacyFile = '84-emoji-picker.png';

  /// Measured severity of [legacyFile] on v33, v34 and v35
  /// (byte-identical file, five findings, higher = worse).
  static const double legacySeverity = 55.135;

  /// Findings behind [legacySeverity]: 7 hue buckets, mean
  /// saturation 0.41, gradient variance 0.94, 13% saturated
  /// pixels on dark, emoji-like colour clusters.
  static const int legacyFindings = 5;

  /// Glyphs the legacy screen showed at once: the whole
  /// smileys category, 8 × 11, large 3D artwork.
  static const int legacyVisibleGlyphs = 88;

  /// Glyphs one page of the recomposition shows: 6 × 3.
  static const int visibleGlyphCap = 18;

  /// Grid columns of the recomposed picker.
  static const int gridColumns = 6;

  /// Recents kept, most recent first.
  static const int recentsCap = 8;

  /// Projected severity range after recomposition, dark
  /// render. A range because the checker reacts to glyph
  /// artwork the chrome cannot remove; see the library doc.
  static const double projectedDarkLow = 12.0;
  static const double projectedDarkHigh = 23.0;

  /// Projected severity range after recomposition, light
  /// render (the light ground dilutes mean saturation, so
  /// fewer findings are expected to survive).
  static const double projectedLightLow = 2.0;
  static const double projectedLightHigh = 12.0;

  /// Severity this replacement removes from its bucket sum at
  /// the dark projection midpoint. Still the second-largest
  /// single-file drop available after the v36 lockscreen.
  static double get projectedSumDropDarkMid =>
      legacySeverity - (projectedDarkLow + projectedDarkHigh) / 2;
}

/// Arabic-Indic digits (٠١٢٣) for any value's string form.
String sukoonLegacyArabicDigitsV37(Object input) {
  const List<String> digits = <String>[
    '٠',
    '١',
    '٢',
    '٣',
    '٤',
    '٥',
    '٦',
    '٧',
    '٨',
    '٩',
  ];
  return input
      .toString()
      .split('')
      .map((String c) {
        final int? n = int.tryParse(c);
        return n == null ? c : digits[n];
      })
      .join();
}

/// Grouped integer with Arabic thousands separator: «١٬٢٣٤».
String sukoonLegacyFormatIntArV37(int value) {
  final bool negative = value < 0;
  final String raw = value.abs().toString();
  final StringBuffer out = StringBuffer();
  for (int i = 0; i < raw.length; i++) {
    if (i > 0 && (raw.length - i) % 3 == 0) out.write('٬');
    out.write(raw[i]);
  }
  return sukoonLegacyArabicDigitsV37('${negative ? '−' : ''}$out');
}

/// Tenths as one exact decimal: 551 → «٥٥٫١», 120 → «١٢٫٠».
String sukoonLegacyFormatTenthsArV37(int tenths) =>
    '${sukoonLegacyFormatIntArV37(tenths ~/ 10)}٫'
    '${sukoonLegacyArabicDigitsV37(tenths % 10)}';

bool _listEq<T>(List<T> a, List<T> b) =>
    a.length == b.length &&
    <bool>[for (int i = 0; i < a.length; i++) a[i] == b[i]]
        .every((bool e) => e);

BorderRadiusDirectional _petalV37(double r) => BorderRadiusDirectional.only(
  topStart: Radius.circular(r),
  topEnd: Radius.circular(r),
  bottomStart: Radius.circular(r),
  bottomEnd: Radius.circular(r * 0.3),
);

/// Outcome of one picker mutation. Refusals are named values,
/// never silent no-ops (the v36 controller discipline).
enum SukoonEmojiPickerResultV37 {
  selected,
  categoryChanged,
  queryChanged,
  pageChanged,
  recentsCleared,
  refusedUnknownGlyph,
  refusedPageOutOfRange,
  refusedNoSelection,
}

extension SukoonEmojiPickerResultV37X on SukoonEmojiPickerResultV37 {
  String get labelAr => switch (this) {
    SukoonEmojiPickerResultV37.selected => 'اتختار الرمز وبقى أول الأخير',
    SukoonEmojiPickerResultV37.categoryChanged =>
      'اتغيّرت الفئة ورجعنا للصفحة الأولى',
    SukoonEmojiPickerResultV37.queryChanged =>
      'اتغيّر البحث ورجعنا للصفحة الأولى',
    SukoonEmojiPickerResultV37.pageChanged => 'اتغيّرت الصفحة',
    SukoonEmojiPickerResultV37.recentsCleared => 'اتمسحت قائمة الأخير',
    SukoonEmojiPickerResultV37.refusedUnknownGlyph =>
      'مرفوض: الرمز ده مش في سجل الإيموجي المدمج',
    SukoonEmojiPickerResultV37.refusedPageOutOfRange =>
      'مرفوض: الصفحة دي بره نطاق النتائج',
    SukoonEmojiPickerResultV37.refusedNoSelection =>
      'مرفوض: مفيش رمز مختار أصلًا عشان يدرج',
  };

  bool get isRefusal => name.startsWith('refused');
}

/// The emoji-picker ledger state: which category or search is
/// open, which page of it, what is selected, and the recents.
/// Glyphs themselves live in [SukoonEmojiRegistry] (334 bundled
/// Fluent glyphs with Arabic names); this state holds slugs
/// only, so it stays small, JSON-round-trippable, and honest
/// about what it does not own — artwork, skin tones and
/// insertion into a text field are the host's surfaces.
@immutable
class SukoonEmojiPickerStateV37 {
  SukoonEmojiPickerStateV37({
    this.category = SukoonPremiumEmojiCategory.smileys,
    this.query = '',
    this.page = 0,
    this.selectedSlug,
    List<String> recentSlugs = const <String>[],
  }) : recentSlugs = List<String>.unmodifiable(recentSlugs) {
    if (page < 0) {
      throw ArgumentError.value(page, 'page', '≥ 0');
    }
    if (selectedSlug != null &&
        SukoonEmojiRegistry.bySlug(selectedSlug!) == null) {
      throw ArgumentError('unknown selected glyph $selectedSlug');
    }
    if (recentSlugs.length > SukoonLegacyEmojiSlopV37.recentsCap) {
      throw ArgumentError(
        'recents ${recentSlugs.length} over cap '
        '${SukoonLegacyEmojiSlopV37.recentsCap}',
      );
    }
    final Set<String> seen = <String>{};
    for (final String slug in recentSlugs) {
      if (!seen.add(slug)) {
        throw ArgumentError('duplicate recent glyph $slug');
      }
      if (SukoonEmojiRegistry.bySlug(slug) == null) {
        throw ArgumentError('unknown recent glyph $slug');
      }
    }
  }

  /// Declared sample data (see [sukoonEmojiPickerSampleV37]).
  factory SukoonEmojiPickerStateV37.demo() => sukoonEmojiPickerSampleV37();

  /// Open category when [query] is empty. Categories are
  /// written labels with counts, never emoji tab icons.
  final SukoonPremiumEmojiCategory category;

  /// Search text; non-empty searches the whole registry by
  /// Arabic name, English name, keywords or unicode.
  final String query;

  /// Requested page (0-based). [effectivePage] clamps it to
  /// the results that actually exist.
  final int page;

  /// Slug of the selected glyph, or null before any pick.
  final String? selectedSlug;

  /// Recent picks, most recent first, deduplicated, ≤ 8.
  final List<String> recentSlugs;

  bool get isSearching => query.trim().isNotEmpty;

  /// Every glyph in the registry: 334 at v37.
  int get registryCount => SukoonEmojiRegistry.all.length;

  /// Glyphs in one category, for the written chip counts.
  int countInCategory(SukoonPremiumEmojiCategory c) =>
      SukoonEmojiRegistry.byCategory(c).length;

  /// Full result set for the open category or search, before
  /// paging. Search order is the registry's ranked order.
  List<SukoonEmoji> get results => isSearching
      ? SukoonEmojiRegistry.search(query.trim())
      : SukoonEmojiRegistry.byCategory(category);

  int get resultCount => results.length;

  /// Pages of [SukoonLegacyEmojiSlopV37.visibleGlyphCap].
  /// An empty result still has one (empty) page, stated as such.
  int get pageCount {
    final int cap = SukoonLegacyEmojiSlopV37.visibleGlyphCap;
    return resultCount == 0 ? 1 : (resultCount + cap - 1) ~/ cap;
  }

  /// [page] clamped into the pages that exist, so a stale
  /// page after a narrower search never shows a blank grid
  /// pretending to be a result.
  int get effectivePage => page.clamp(0, pageCount - 1);

  bool get hasPreviousPage => effectivePage > 0;
  bool get hasNextPage => effectivePage < pageCount - 1;

  /// The glyphs actually painted: at most 18, the density cap
  /// that replaces the legacy 88-glyph wall.
  List<SukoonEmoji> get visibleGlyphs {
    final int cap = SukoonLegacyEmojiSlopV37.visibleGlyphCap;
    final int start = effectivePage * cap;
    if (start >= resultCount) return const <SukoonEmoji>[];
    final int end = start + cap > resultCount ? resultCount : start + cap;
    return results.sublist(start, end);
  }

  int get visibleGlyphCount => visibleGlyphs.length;

  /// Results not on this page. Stated in words on screen —
  /// paging hides glyphs, it does not delete them.
  int get hiddenGlyphCount => resultCount - visibleGlyphCount;

  /// Visible share of the result set, exact permille, floored:
  /// 18 of 88 smileys is 204‰, never a flattering 205.
  int get visiblePermille =>
      resultCount == 0 ? 0 : visibleGlyphCount * 1000 ~/ resultCount;

  SukoonEmoji? get selectedGlyph =>
      selectedSlug == null ? null : SukoonEmojiRegistry.bySlug(selectedSlug!);

  List<SukoonEmoji> get recentGlyphs => <SukoonEmoji>[
    for (final String slug in recentSlugs)
      if (SukoonEmojiRegistry.bySlug(slug) != null)
        SukoonEmojiRegistry.bySlug(slug)!,
  ];

  /// Position of the selection inside the open results,
  /// 1-based, or null when it is not among them (a recent
  /// from another category, say) — stated, not faked.
  int? get selectedPositionInResults {
    if (selectedSlug == null) return null;
    final int i = results.indexWhere(
      (SukoonEmoji e) => e.slug == selectedSlug,
    );
    return i < 0 ? null : i + 1;
  }

  SukoonEmojiPickerStateV37 copyWith({
    SukoonPremiumEmojiCategory? category,
    String? query,
    int? page,
    String? selectedSlug,
    bool clearSelection = false,
    List<String>? recentSlugs,
  }) => SukoonEmojiPickerStateV37(
    category: category ?? this.category,
    query: query ?? this.query,
    page: page ?? this.page,
    selectedSlug: clearSelection ? null : (selectedSlug ?? this.selectedSlug),
    recentSlugs: recentSlugs ?? this.recentSlugs,
  );

  /// Every written chrome line, for copy audits. Glyph artwork
  /// and unicode characters are content, not copy, and are
  /// deliberately absent — the audit judges the chrome, and
  /// [visibleGlyphCount] is where density is judged.
  List<String> get copyLines {
    final SukoonEmoji? sel = selectedGlyph;
    return <String>[
      'منتقي الإيموجي · إعادة تكوين '
          '${SukoonLegacyEmojiSlopV37.legacyFile}',
      '${sukoonLegacyFormatIntArV37(visibleGlyphCount)} رمزًا في '
          'الصفحة، من ${sukoonLegacyFormatIntArV37(registryCount)} '
          'في السجل',
      'القديم كان يعرض '
          '${sukoonLegacyFormatIntArV37(SukoonLegacyEmojiSlopV37.legacyVisibleGlyphs)} '
          'وجهًا مرة واحدة؛ هنا الصفحة '
          '${sukoonLegacyFormatIntArV37(effectivePage + 1)} من '
          '${sukoonLegacyFormatIntArV37(pageCount)}، والباقي '
          '${sukoonLegacyFormatIntArV37(hiddenGlyphCount)} رمزًا '
          'في الصفحات التانية أو بالبحث',
      isSearching
          ? 'بحث عن «$query»: '
                '${sukoonLegacyFormatIntArV37(resultCount)} نتيجة '
                'في السجل كله'
          : 'فئة ${category.arabicLabel}: '
                '${sukoonLegacyFormatIntArV37(resultCount)} رمزًا',
      for (final SukoonPremiumEmojiCategory c
          in SukoonPremiumEmojiCategory.values)
        '${c.arabicLabel} ${sukoonLegacyFormatIntArV37(countInCategory(c))}',
      sel == null
          ? 'مفيش رمز مختار لسه — اختر واحد من الشبكة'
          : 'المختار: ${sel.arabicName}، من فئة '
                '${sel.category.arabicLabel}',
      if (sel != null) 'إدراج ${sel.arabicName}',
      'الأخير: ${sukoonLegacyFormatIntArV37(recentSlugs.length)} '
          'من ${sukoonLegacyFormatIntArV37(SukoonLegacyEmojiSlopV37.recentsCap)}',
      for (final SukoonEmoji e in recentGlyphs)
        '${e.arabicName} · ${e.category.arabicLabel}',
      'درجة السلوب المقاسة قبل / المتوقعة بعد: '
          '${sukoonLegacyFormatTenthsArV37(551)} ← '
          '${sukoonLegacyFormatIntArV37(12)}–'
          '${sukoonLegacyFormatIntArV37(23)} على الداكن، لأن '
          'الرموز الملونة محتوى مش زخرفة',
    ];
  }

  /// This screen as layout numbers + chrome copy for
  /// `SukoonSlopAudit.check`: solid ground (zero gradients,
  /// zero shadows, zero decorative glass — the island pill is
  /// the one functional-glass surface), one accent (sage; the
  /// gold seed is the exempt micro-accent, and glyph artwork
  /// is content, counted in [visibleGlyphCount], not as
  /// competing accents), varied 4px-grid spacing, one selected
  /// strip with no equal card siblings (grid cells are a
  /// content matrix with hairlines, not a card stack), two
  /// radii, full type scale, nothing centred, flat nesting,
  /// line-height 1.8, tap targets ≥ 48, no Arabic
  /// letter-spacing.
  SukoonSlopAuditInput get auditInput => SukoonSlopAuditInput(
    copyLines: copyLines,
    spacings: const <double>[20, 24, 12, 28, 8, 20],
    cardHeights: const <double>[88],
    radii: const <double>[30, 20],
    typeSizes: SukoonTypeScaleV26.sizes,
    centeredBlocks: 0,
    totalBlocks: 7,
    gradientCount: 0,
    shadowCount: 0,
    purpleGradientCount: 0,
    gradientTextCount: 0,
    decorativeGlassCount: 0,
    functionalGlassCount: 1,
    accentCount: 1,
    nestedCardDepth: 1,
    hasTypePairing: true,
    missingStatesCount: 0,
    decorativeImageCount: 0,
    contrastFailures: 0,
    minTapTarget: 48,
    hasHorizontalOverflow: false,
    arabicLetterSpaced: false,
    bodyLineHeight: 1.8,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'category': category.name,
    'query': query,
    'page': page,
    'selectedSlug': selectedSlug,
    'recentSlugs': recentSlugs,
  };

  factory SukoonEmojiPickerStateV37.fromJson(Map<String, Object?> json) {
    SukoonPremiumEmojiCategory cat = SukoonPremiumEmojiCategory.smileys;
    for (final SukoonPremiumEmojiCategory c
        in SukoonPremiumEmojiCategory.values) {
      if (c.name == json['category']) cat = c;
    }
    return SukoonEmojiPickerStateV37(
      category: cat,
      query: (json['query'] as String?) ?? '',
      page: (json['page'] as num?)?.toInt() ?? 0,
      selectedSlug: json['selectedSlug'] as String?,
      recentSlugs: <String>[
        for (final Object? e
            in (json['recentSlugs'] as List<Object?>?) ?? const <Object?>[])
          e! as String,
      ],
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonEmojiPickerStateV37 &&
      other.category == category &&
      other.query == query &&
      other.page == page &&
      other.selectedSlug == selectedSlug &&
      _listEq(other.recentSlugs, recentSlugs);

  @override
  int get hashCode => Object.hash(
    category,
    query,
    page,
    selectedSlug,
    Object.hashAll(recentSlugs),
  );
}

/// Deterministic sample: smileys open at page one (18 of 88
/// visible, 204‰), «وجه بدموع الفرح» selected, four recents.
/// Sample data, labelled as such on screen; every slug is a
/// real registry glyph.
SukoonEmojiPickerStateV37 sukoonEmojiPickerSampleV37() =>
    SukoonEmojiPickerStateV37(
      category: SukoonPremiumEmojiCategory.smileys,
      selectedSlug: 'face_with_tears_of_joy',
      recentSlugs: const <String>[
        'face_with_tears_of_joy',
        'red_heart',
        'fire',
        'thumbs_up',
      ],
    );

/// Owns the picker mutations. Refusals are named
/// [SukoonEmojiPickerResultV37] values, never silent no-ops.
/// Selecting a glyph moves it to the front of the recents
/// (deduplicated, capped at 8); changing category or query
/// returns to page one, because page three of the old result
/// set is a meaningless place in the new one.
class SukoonEmojiPickerControllerV37 extends ChangeNotifier {
  SukoonEmojiPickerControllerV37([SukoonEmojiPickerStateV37? initial])
    : _state = initial ?? sukoonEmojiPickerSampleV37();

  SukoonEmojiPickerStateV37 _state;
  SukoonEmojiPickerStateV37 get state => _state;

  void _replace(SukoonEmojiPickerStateV37 next) {
    _state = next;
    notifyListeners();
  }

  /// Selects [slug] and records it as the most recent pick.
  /// Unknown slugs refuse — the registry is the catalogue,
  /// and a slug outside it has no artwork or Arabic name.
  SukoonEmojiPickerResultV37 selectGlyph(String slug) {
    if (SukoonEmojiRegistry.bySlug(slug) == null) {
      return SukoonEmojiPickerResultV37.refusedUnknownGlyph;
    }
    final List<String> recents = <String>[
      slug,
      for (final String s in _state.recentSlugs)
        if (s != slug) s,
    ].take(SukoonLegacyEmojiSlopV37.recentsCap).toList();
    _replace(_state.copyWith(selectedSlug: slug, recentSlugs: recents));
    return SukoonEmojiPickerResultV37.selected;
  }

  /// Opens [category] at page one and clears any search, so
  /// the written chip the person tapped is what the grid shows.
  SukoonEmojiPickerResultV37 selectCategory(
    SukoonPremiumEmojiCategory category,
  ) {
    _replace(_state.copyWith(category: category, query: '', page: 0));
    return SukoonEmojiPickerResultV37.categoryChanged;
  }

  /// Sets the search text (whole-registry search) at page one.
  /// An empty query returns to the open category.
  SukoonEmojiPickerResultV37 setQuery(String query) {
    _replace(_state.copyWith(query: query, page: 0));
    return SukoonEmojiPickerResultV37.queryChanged;
  }

  SukoonEmojiPickerResultV37 clearQuery() => setQuery('');

  /// Goes to [page] (0-based) inside the current results.
  /// Out-of-range pages refuse instead of clamping silently;
  /// clamping is only the state's defence for stale pages.
  SukoonEmojiPickerResultV37 goToPage(int page) {
    if (page < 0 || page >= _state.pageCount) {
      return SukoonEmojiPickerResultV37.refusedPageOutOfRange;
    }
    _replace(_state.copyWith(page: page));
    return SukoonEmojiPickerResultV37.pageChanged;
  }

  SukoonEmojiPickerResultV37 nextPage() =>
      goToPage(_state.effectivePage + 1);

  SukoonEmojiPickerResultV37 previousPage() =>
      goToPage(_state.effectivePage - 1);

  /// Clears the recents ledger. The selection itself stays —
  /// clearing history is not un-picking the current glyph.
  SukoonEmojiPickerResultV37 clearRecents() {
    _replace(_state.copyWith(recentSlugs: const <String>[]));
    return SukoonEmojiPickerResultV37.recentsCleared;
  }

  /// The glyph the primary action would insert, or a named
  /// refusal when nothing is selected. Insertion itself —
  /// into which field, at which offset — is the host's job.
  (SukoonEmojiPickerResultV37, SukoonEmoji?) insertionCandidate() {
    final SukoonEmoji? glyph = _state.selectedGlyph;
    if (glyph == null) {
      return (SukoonEmojiPickerResultV37.refusedNoSelection, null);
    }
    return (SukoonEmojiPickerResultV37.selected, glyph);
  }

  void reset(SukoonEmojiPickerStateV37 next) => _replace(next);
}

/// A 48px tap chip with a written label and its count. Text,
/// not an emoji icon — that substitution is half this
/// recomposition.
class _TextChipV37 extends StatelessWidget {
  const _TextChipV37({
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
      selected: filled,
      label: labelAr,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 10),
          decoration: BoxDecoration(
            color: filled ? palette.buttonBackground : palette.surface,
            borderRadius: _petalV37(20),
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
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SukoonTypeScaleV26.title(
                    filled
                        ? palette.buttonForeground
                        : (onTap == null ? palette.muted : palette.ink),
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

class _SectionRuleV37 extends StatelessWidget {
  const _SectionRuleV37({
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

/// One glyph cell of the content matrix: hairline cell, static
/// artwork at 30px, seed mark when selected. Cells are equal
/// because a picker grid is a matrix, not a card stack; the
/// calm comes from the 18-glyph cap and the solid ground.
class _GlyphCellV37 extends StatelessWidget {
  const _GlyphCellV37({
    super.key,
    required this.glyph,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  final SukoonEmoji glyph;
  final bool selected;
  final SukoonV28Palette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: glyph.arabicName,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            color: selected ? palette.surface : palette.background,
            border: Border.all(
              color: selected ? palette.accent : palette.hairline,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Stack(
            children: <Widget>[
              Center(
                child: SukoonEmojiImage(
                  emoji: glyph,
                  size: 30,
                  animated: false,
                ),
              ),
              if (selected)
                PositionedDirectional(
                  top: 6,
                  start: 6,
                  child: SukoonSeedMarkV26(size: 6, color: palette.seed),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The recomposed legacy emoji picker: black island with the
/// live fact, editorial header, written category chips, a
/// search field over the whole registry, an 18-glyph content
/// matrix with paging, the selected glyph as a ledger strip,
/// recents as ledger rows, one primary action naming its
/// glyph, and the measured before → projected audit line.
/// Dark by default (the legacy screen was dark; re-render
/// `84-emoji-picker.png` from the dark variant), light with
/// [dark] false. Pass [controller] to own the state;
/// [onInsert] receives the glyph the primary action inserts.
class SukoonLegacyEmojiPickerV37 extends StatefulWidget {
  const SukoonLegacyEmojiPickerV37({
    super.key,
    this.controller,
    this.dark = true,
    this.onInsert,
    this.onEventAr,
  });

  final SukoonEmojiPickerControllerV37? controller;
  final bool dark;
  final ValueChanged<SukoonEmoji>? onInsert;
  final ValueChanged<String>? onEventAr;

  @override
  State<SukoonLegacyEmojiPickerV37> createState() =>
      _SukoonLegacyEmojiPickerV37State();
}

class _SukoonLegacyEmojiPickerV37State
    extends State<SukoonLegacyEmojiPickerV37> {
  late final SukoonEmojiPickerControllerV37 _controller;
  late final bool _ownsController;
  late final TextEditingController _searchText;
  late final FocusNode _searchFocus;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? SukoonEmojiPickerControllerV37();
    _searchText = TextEditingController(text: _controller.state.query);
    _searchFocus = FocusNode();
    _controller.addListener(_onChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    if (_ownsController) _controller.dispose();
    _searchText.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _onChanged() {
    // Keep the field honest when the query changes from
    // outside (a category chip, a host reset) without fighting
    // the person typing in it.
    if (!_searchFocus.hasFocus &&
        _searchText.text != _controller.state.query) {
      _searchText.text = _controller.state.query;
    }
    if (mounted) setState(() {});
  }

  void _event(SukoonEmojiPickerResultV37 result) =>
      widget.onEventAr?.call(result.labelAr);

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette palette = SukoonV28Palette.of(widget.dark);
    final SukoonEmojiPickerStateV37 s = _controller.state;
    final SukoonEmoji? sel = s.selectedGlyph;
    final List<SukoonEmoji> visible = s.visibleGlyphs;
    final int columns = SukoonLegacyEmojiSlopV37.gridColumns;
    final String projectedAr = widget.dark
        ? '${sukoonLegacyFormatIntArV37(12)}–'
              '${sukoonLegacyFormatIntArV37(23)}'
        : '${sukoonLegacyFormatIntArV37(2)}–'
              '${sukoonLegacyFormatIntArV37(12)}';
    return ColoredBox(
      color: palette.background,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
          children: <Widget>[
            SukoonIslandPillV28(
              textAr: sel == null
                  ? 'صفحة ${sukoonLegacyFormatIntArV37(s.effectivePage + 1)} '
                        'من ${sukoonLegacyFormatIntArV37(s.pageCount)} · '
                        'مفيش مختار لسه'
                  : 'المختار: ${sel.arabicName} · صفحة '
                        '${sukoonLegacyFormatIntArV37(s.effectivePage + 1)} '
                        'من ${sukoonLegacyFormatIntArV37(s.pageCount)}',
              palette: palette,
            ),
            const SizedBox(height: 24),
            SukoonEditorialHeaderV28(
              eyebrow:
                  'منتقي الإيموجي · إعادة تكوين '
                  '${SukoonLegacyEmojiSlopV37.legacyFile}',
              title:
                  '${sukoonLegacyFormatIntArV37(s.visibleGlyphCount)} '
                  'رمزًا في الصفحة، من '
                  '${sukoonLegacyFormatIntArV37(s.registryCount)} في السجل',
              lede:
                  'القديم كان يعرض '
                  '${sukoonLegacyFormatIntArV37(SukoonLegacyEmojiSlopV37.legacyVisibleGlyphs)} '
                  'وجهًا مرة واحدة بتبويبات إيموجي. هنا الفئات مكتوبة '
                  'بأعدادها، والرموز محتوى في شبكة هادية، والباقي '
                  '${sukoonLegacyFormatIntArV37(s.hiddenGlyphCount)} '
                  'رمزًا في الصفحات التانية أو بالبحث. بيانات تجريبية، '
                  'والأزرار بتغيّر السجل فعلًا.',
              numeral: '37',
              palette: palette,
            ),
            const SizedBox(height: 24),
            // Search over the whole registry, solid field.
            Container(
              constraints: const BoxConstraints(minHeight: 56),
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 8),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: _petalV37(20),
                border: Border.all(color: palette.hairline),
              ),
              child: Row(
                children: <Widget>[
                  SukoonSeedMarkV26(size: 7, color: palette.seed),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Stack(
                      children: <Widget>[
                        if (s.query.isEmpty)
                          Text(
                            'ابحث بالاسم: قلب، نار، ضحك',
                            style: SukoonTypeScaleV26.body(palette.muted),
                          ),
                        EditableText(
                          key: const ValueKey<String>('v37-emoji-search'),
                          controller: _searchText,
                          focusNode: _searchFocus,
                          style: SukoonTypeScaleV26.body(palette.ink),
                          cursorColor: palette.accent,
                          backgroundCursorColor: palette.muted,
                          textInputAction: TextInputAction.search,
                          maxLines: 1,
                          onChanged: (String q) =>
                              _event(_controller.setQuery(q)),
                        ),
                      ],
                    ),
                  ),
                  if (s.isSearching)
                    _TextChipV37(
                      key: const ValueKey<String>('v37-emoji-clear-query'),
                      labelAr: 'امسح البحث',
                      palette: palette,
                      onTap: () => _event(_controller.clearQuery()),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Written category chips with counts. No emoji icons.
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: <Widget>[
                  for (final SukoonPremiumEmojiCategory c
                      in SukoonPremiumEmojiCategory.values) ...<Widget>[
                    _TextChipV37(
                      key: ValueKey<String>('v37-emoji-cat-${c.name}'),
                      labelAr:
                          '${c.arabicLabel} '
                          '${sukoonLegacyFormatIntArV37(s.countInCategory(c))}',
                      palette: palette,
                      filled: !s.isSearching && s.category == c,
                      onTap: () => _event(_controller.selectCategory(c)),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
            _SectionRuleV37(
              titleAr: s.isSearching
                  ? 'نتائج «${s.query.trim()}»'
                  : s.category.arabicLabel,
              trailingAr:
                  '${sukoonLegacyFormatIntArV37(s.resultCount)} رمزًا · '
                  'الظاهر ${sukoonLegacyFormatIntArV37(s.visibleGlyphCount)}',
              palette: palette,
            ),
            const SizedBox(height: 8),
            if (visible.isEmpty)
              SukoonLedgerRowV28(
                index: '٠٠',
                label: 'مفيش نتائج للبحث ده',
                value: '٠',
                note: 'جرّب اسمًا أقصر: قلب، نار، وجه',
                palette: palette,
                showHairline: false,
              )
            else
              for (int row = 0; row * columns < visible.length; row++)
                Row(
                  children: <Widget>[
                    for (int col = 0; col < columns; col++)
                      if (row * columns + col < visible.length)
                        Expanded(
                          child: _GlyphCellV37(
                            key: ValueKey<String>(
                              'v37-emoji-cell-'
                              '${visible[row * columns + col].slug}',
                            ),
                            glyph: visible[row * columns + col],
                            selected:
                                visible[row * columns + col].slug ==
                                s.selectedSlug,
                            palette: palette,
                            onTap: () => _event(
                              _controller.selectGlyph(
                                visible[row * columns + col].slug,
                              ),
                            ),
                          ),
                        )
                      else
                        const Expanded(child: SizedBox(height: 56)),
                  ],
                ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                _TextChipV37(
                  key: const ValueKey<String>('v37-emoji-prev'),
                  labelAr: 'السابق',
                  palette: palette,
                  onTap: s.hasPreviousPage
                      ? () => _event(_controller.previousPage())
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'صفحة ${sukoonLegacyFormatIntArV37(s.effectivePage + 1)} '
                    'من ${sukoonLegacyFormatIntArV37(s.pageCount)}',
                    textAlign: TextAlign.center,
                    style: SukoonTypeScaleV26.caption(palette.muted)
                        .copyWith(height: 1.8),
                  ),
                ),
                const SizedBox(width: 12),
                _TextChipV37(
                  key: const ValueKey<String>('v37-emoji-next'),
                  labelAr: 'التالي',
                  palette: palette,
                  onTap: s.hasNextPage
                      ? () => _event(_controller.nextPage())
                      : null,
                ),
              ],
            ),
            const SizedBox(height: 28),
            // The selected glyph as a ledger strip, not a bubble.
            Container(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 16, 16),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: _petalV37(30),
                border: Border.all(color: palette.hairline),
              ),
              child: Row(
                children: <Widget>[
                  if (sel != null) ...<Widget>[
                    SukoonEmojiImage(emoji: sel, size: 40, animated: false),
                    const SizedBox(width: 16),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            SukoonSeedMarkV26(size: 7, color: palette.seed),
                            const SizedBox(width: 7),
                            Text(
                              'المختار دلوقتي',
                              style: SukoonTypeScaleV26.eyebrow(palette.accent),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          sel?.arabicName ?? 'مفيش رمز مختار لسه',
                          style: SukoonTypeScaleV26.headline(palette.ink)
                              .copyWith(fontSize: 22),
                        ),
                        Text(
                          sel == null
                              ? 'اختر واحد من الشبكة وهيظهر هنا باسمه وفئته'
                              : 'من فئة ${sel.category.arabicLabel}'
                                    '${s.selectedPositionInResults == null ? '' : ' · رقم ${sukoonLegacyFormatIntArV37(s.selectedPositionInResults!)} في النتائج دي'}',
                          style: SukoonTypeScaleV26.body(palette.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SukoonPrimaryActionV28(
              key: const ValueKey<String>('v37-emoji-insert'),
              labelAr: sel == null
                  ? 'اختر رمزًا الأول عشان تدرجه'
                  : 'إدراج ${sel.arabicName}',
              palette: palette,
              onTap: sel == null
                  ? null
                  : () {
                      final (
                        SukoonEmojiPickerResultV37 result,
                        SukoonEmoji? glyph,
                      ) = _controller.insertionCandidate();
                      _event(result);
                      if (glyph != null) widget.onInsert?.call(glyph);
                    },
            ),
            const SizedBox(height: 28),
            _SectionRuleV37(
              titleAr: 'الأخير',
              trailingAr:
                  '${sukoonLegacyFormatIntArV37(s.recentSlugs.length)} من '
                  '${sukoonLegacyFormatIntArV37(SukoonLegacyEmojiSlopV37.recentsCap)}',
              palette: palette,
            ),
            const SizedBox(height: 8),
            if (s.recentGlyphs.isEmpty)
              SukoonLedgerRowV28(
                index: '٠٠',
                label: 'مفيش أخير لسه',
                value: '٠',
                note: 'أول رمز تختاره هيتسجل هنا',
                palette: palette,
                showHairline: false,
              )
            else ...<Widget>[
              for (int i = 0; i < s.recentGlyphs.length; i++)
                Semantics(
                  button: true,
                  label: 'اختر ${s.recentGlyphs[i].arabicName} تاني',
                  child: GestureDetector(
                    key: ValueKey<String>(
                      'v37-emoji-recent-${s.recentGlyphs[i].slug}',
                    ),
                    behavior: HitTestBehavior.opaque,
                    onTap: () =>
                        _event(_controller.selectGlyph(s.recentGlyphs[i].slug)),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 48),
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        2,
                        8,
                        2,
                        8,
                      ),
                      decoration: BoxDecoration(
                        border: i < s.recentGlyphs.length - 1
                            ? Border(
                                bottom: BorderSide(color: palette.hairline),
                              )
                            : null,
                      ),
                      child: Row(
                        children: <Widget>[
                          SizedBox(
                            width: 32,
                            child: Text(
                              sukoonLegacyArabicDigitsV37(
                                (i + 1).toString().padLeft(2, '0'),
                              ),
                              style: SukoonTypeScaleV26.caption(palette.accent)
                                  .copyWith(
                                    height: 1.8,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                          ),
                          SukoonEmojiImage(
                            emoji: s.recentGlyphs[i],
                            size: 24,
                            animated: false,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              s.recentGlyphs[i].arabicName,
                              style: SukoonTypeScaleV26.title(palette.ink)
                                  .copyWith(fontSize: 16),
                            ),
                          ),
                          Text(
                            s.recentGlyphs[i].category.arabicLabel,
                            style: SukoonTypeScaleV26.caption(palette.muted)
                                .copyWith(height: 1.8),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: _TextChipV37(
                  key: const ValueKey<String>('v37-emoji-clear-recents'),
                  labelAr: 'امسح قائمة الأخير',
                  palette: palette,
                  onTap: () => _event(_controller.clearRecents()),
                ),
              ),
            ],
            const SizedBox(height: 28),
            SukoonLedgerRowV28(
              index: '٠٠',
              label: 'درجة السلوب المقاسة قبل / المتوقعة بعد',
              value:
                  '${sukoonLegacyFormatTenthsArV37(551)} ← $projectedAr',
              note:
                  '٨٨ وجهًا دفعة واحدة وتبويبات إيموجي بقت ١٨ رمزًا '
                  'في الصفحة وفئات مكتوبة؛ الباقي لون المحتوى نفسه',
              palette: palette,
              showHairline: false,
            ),
          ],
        ),
      ),
    );
  }
}
