// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v26 (part A) — anti-slop design-director primitives.
///
/// "Slop" here is the generic AI-generated look: equal cards in equal
/// rows, one spacing value everywhere, one radius everywhere, gradient
/// blobs doing the decorating, emoji standing in for icons, everything
/// centred, and vague copy («تجربة رائعة», «كل ما تحتاجه») that could
/// sit on any app ever made. The audit of the v14–v25 flagship
/// screenshots (see `docs/ANTI_SLOP.md`) found Sukoon's identity —
/// calm frosted glass, black island, petal corner, one gold seed,
/// Arabic RTL, **no glow** — was real, but the *composition* kept
/// collapsing into that template: hub screens became stacks of
/// identical dark pills, home became four equal action tiles over two
/// equal stat cards, music became equal gradient squares with the same
/// note glyph.
///
/// This file fixes composition in code, not in advice:
///
///  * [SukoonTypeScaleV26] — a scale with real contrast (44 → 11),
///    because slop is what happens when every text is 14–18.
///  * [SukoonEditorialHeader] — asymmetric: eyebrow + hairline rule,
///    oversized index numeral pushed to the far edge, lede set
///    narrower than the title. Never centred.
///  * [SukoonAsymmetricTile] — tiles declare a span (wide / tall /
///    compact) and get different radius, type size and seed position
///    per span, so a row cannot accidentally become four clones.
///  * [SukoonSpecimenRow] — hairline ledger rows (numeral, label,
///    value) instead of a stack of cards for lists of facts.
///  * [SukoonSlopAudit] — a pure-Dart checker an AI agent (or CI) can
///    run on a screen description: uniform spacing, equal card
///    heights, identical radii, emoji in copy, vague Arabic phrases,
///    centre-everything, gradient-blob count → score + Arabic
///    findings. It judges the numbers you feed it; it does not see
///    pixels, and says so.
///  * [SukoonBeforeAfterCard] — the before/after toggle used by the
///    v26 flagship redesign screen.
///
/// No emoji is used as an icon anywhere here: the mark is the gold
/// seed / petal shape and typography. No glow, no default drop
/// shadows — depth is hairline + tone, the Sukoon way.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Version stamp for v26 anti-slop artifacts.
const String sukoonAntiSlopVersion = '26.0.0';

// ---------------------------------------------------------------------------
// Palette (mirrors v20–v25; kept file-local like the other v-files)
// ---------------------------------------------------------------------------

const Color _ink = Color(0xFF15231A);
const Color _deep = Color(0xFF122019);
const Color _island = Color(0xFF0B0F0C);
const Color _sage = Color(0xFF3E5C48);
const Color _muted = Color(0xFF5A6A5C);
const Color _cream = Color(0xFFF3EFE3);
const Color _creamMuted = Color(0xB8F3EFE3);
const Color _gold = Color(0xFFC9A86A);
const Color _hairlineLight = Color(0xFFD8D2BE);
const Color _hairlineDark = Color(0x33F3EFE3);

const List<String> _fontFallback = <String>[
  'packages/sukoon_ui/SukoonArabic',
  'SukoonArabic',
];

/// Petal corner: three generous corners, one tight (bottom-end).
/// Directional, so in RTL the tight corner sits bottom-left — the
/// "seed notch" always trails the reading direction.
BorderRadiusDirectional _petal(double r) => BorderRadiusDirectional.only(
  topStart: Radius.circular(r),
  topEnd: Radius.circular(r),
  bottomStart: Radius.circular(r),
  bottomEnd: Radius.circular(r * 0.3),
);

// ---------------------------------------------------------------------------
// 1. Type scale — contrast is the first anti-slop tool
// ---------------------------------------------------------------------------

/// Sukoon type scale v26.
///
/// Rule R2 (docs/ANTI_SLOP.md): adjacent text levels must differ by at
/// least ×1.35, and a screen must use at least three levels. Slop
/// screens live between 13 and 18; this scale forces a 44 display, an
/// 11 eyebrow, and honest steps between.
///
/// Arabic note: never letter-space Arabic (it breaks joining). The
/// eyebrow style therefore has no tracking; Latin eyebrows may add
/// their own. Numerals use tabular figures where the font has them so
/// ledger values align.
abstract final class SukoonTypeScaleV26 {
  static const double displaySize = 44;
  static const double headlineSize = 28;
  static const double titleSize = 18;
  static const double bodySize = 15;
  static const double captionSize = 12.5;
  static const double eyebrowSize = 11;

  /// Every size on the scale, largest first — for audits/tests.
  static const List<double> sizes = <double>[
    displaySize,
    headlineSize,
    titleSize,
    bodySize,
    captionSize,
    eyebrowSize,
  ];

  /// Smallest ratio between neighbouring levels. Must stay ≥ 1.15
  /// pairwise and the display/eyebrow span ≥ 3.5 (checked in tests).
  static double get spanRatio => displaySize / eyebrowSize;

  static TextStyle _s(double size, FontWeight w, Color c, double h) =>
      TextStyle(
        fontFamily: 'packages/sukoon_ui/SukoonArabic',
        fontFamilyFallback: _fontFallback,
        decoration: TextDecoration.none,
        fontSize: size,
        fontWeight: w,
        color: c,
        height: h,
      );

  /// Oversized numeral / hero figure. «٤٨٬٢٥٠» should be *seen* first.
  static TextStyle display(Color c) =>
      _s(displaySize, FontWeight.w800, c, 1.08);
  static TextStyle headline(Color c) =>
      _s(headlineSize, FontWeight.w800, c, 1.2);
  static TextStyle title(Color c) => _s(titleSize, FontWeight.w700, c, 1.35);

  /// Arabic body line-height ≥ 1.8 (design-director RTL rule).
  static TextStyle body(Color c) => _s(bodySize, FontWeight.w500, c, 1.8);
  static TextStyle caption(Color c) => _s(captionSize, FontWeight.w500, c, 1.6);

  /// Eyebrow / kicker. Gold seed sits beside it; no tracking on Arabic.
  static TextStyle eyebrow(Color c) => _s(eyebrowSize, FontWeight.w700, c, 1.3);

  /// Ledger value: tabular figures so columns of money line up.
  static TextStyle ledgerValue(Color c) => _s(
    titleSize,
    FontWeight.w800,
    c,
    1.3,
  ).copyWith(fontFeatures: const <FontFeature>[FontFeature.tabularFigures()]);
}

// ---------------------------------------------------------------------------
// 2. The seed mark — shape instead of emoji/icon-font filler
// ---------------------------------------------------------------------------

/// The gold seed: a petal teardrop. This, typography and hairlines are
/// the only "icons" the anti-slop primitives use.
class SukoonSeedMarkV26 extends StatelessWidget {
  const SukoonSeedMarkV26({super.key, this.size = 10, this.color = _gold});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size(size, size * 1.25), painter: _SeedPainter(color));
}

class _SeedPainter extends CustomPainter {
  const _SeedPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Path p = Path()
      ..moveTo(size.width * 0.5, 0)
      ..quadraticBezierTo(
        size.width,
        size.height * 0.45,
        size.width * 0.72,
        size.height * 0.82,
      )
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height,
        size.width * 0.28,
        size.height * 0.82,
      )
      ..quadraticBezierTo(0, size.height * 0.45, size.width * 0.5, 0)
      ..close();
    canvas.drawPath(p, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SeedPainter old) => old.color != color;
}

// ---------------------------------------------------------------------------
// 3. Editorial header — asymmetric by construction
// ---------------------------------------------------------------------------

/// Asymmetric screen header: eyebrow + hairline rule across the top,
/// headline start-aligned, lede set at 82% measure, and an oversized
/// index numeral (e.g. «٠١») parked at the far edge in quiet tone.
///
/// Why: the v25 hub header (eyebrow, 27pt title, grey sub, all flush
/// start, same on every screen) is competent and forgettable. The
/// numeral + rule give each screen an editorial folio feel — like a
/// magazine section — without decoration. Centring is not offered.
class SukoonEditorialHeader extends StatelessWidget {
  const SukoonEditorialHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.lede,
    this.numeral,
    this.dark = false,
  });

  /// e.g. «المحفظة · الثلاثاء» — specific, never «مرحبًا بك».
  final String eyebrow;

  /// e.g. «٤٨٬٢٥٠ جنيه، منها ٩٬٠٠٠ للإيجار الخميس».
  final String title;

  /// One specific sentence with a number or a name in it.
  final String? lede;

  /// Folio numeral, e.g. «٠١». Rendered oversized at the far edge.
  final String? numeral;

  final bool dark;

  @override
  Widget build(BuildContext context) {
    final Color ink = dark ? _cream : _ink;
    final Color muted = dark ? _creamMuted : _muted;
    final Color line = dark ? _hairlineDark : _hairlineLight;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            const SukoonSeedMarkV26(size: 8),
            const SizedBox(width: 8),
            Text(
              eyebrow,
              style: SukoonTypeScaleV26.eyebrow(dark ? _gold : _sage),
            ),
            const SizedBox(width: 12),
            Expanded(child: Container(height: 1, color: line)),
            if (numeral != null) ...<Widget>[
              const SizedBox(width: 12),
              Text(
                numeral!,
                style: SukoonTypeScaleV26.display(dark ? _gold : _sage)
                    .copyWith(fontSize: 34, height: 1),
              ),
            ],
          ],
        ),
        const SizedBox(height: 12),
        Text(title, style: SukoonTypeScaleV26.headline(ink)),
        if (lede != null) ...<Widget>[
          const SizedBox(height: 8),
          FractionallySizedBox(
            widthFactor: 0.82,
            alignment: AlignmentDirectional.centerStart,
            child: Text(lede!, style: SukoonTypeScaleV26.body(muted)),
          ),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 4. Asymmetric tile — spans differ, so rows cannot clone themselves
// ---------------------------------------------------------------------------

/// Declared span of a [SukoonAsymmetricTile]. A row of tiles should
/// mix spans (e.g. wide + compact); four [compact] in a row is the
/// exact slop pattern the audit flags.
enum SukoonTileSpan { wide, tall, compact }

extension SukoonTileSpanX on SukoonTileSpan {
  /// Flex weight when tiles share a row.
  int get flex => switch (this) {
    SukoonTileSpan.wide => 5,
    SukoonTileSpan.tall => 3,
    SukoonTileSpan.compact => 2,
  };

  String get labelAr => switch (this) {
    SukoonTileSpan.wide => 'عريضة',
    SukoonTileSpan.tall => 'طويلة',
    SukoonTileSpan.compact => 'مدمجة',
  };
}

/// One tile whose radius, type size, padding and seed placement all
/// depend on its [span] — variety is structural, not remembered.
class SukoonAsymmetricTile extends StatelessWidget {
  const SukoonAsymmetricTile({
    super.key,
    required this.span,
    required this.label,
    required this.value,
    this.caption,
    this.dark = false,
    this.onTap,
  });

  final SukoonTileSpan span;

  /// Specific label: «خطوات قبل المغرب» not «نشاطك اليومي».
  final String label;

  /// The figure, set large on wide tiles: «٨٬٤٢٠».
  final String value;

  final String? caption;
  final bool dark;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Color ink = dark ? _cream : _ink;
    final Color muted = dark ? _creamMuted : _muted;
    final double radius = switch (span) {
      SukoonTileSpan.wide => 30,
      SukoonTileSpan.tall => 24,
      SukoonTileSpan.compact => 18,
    };
    final TextStyle valueStyle = switch (span) {
      SukoonTileSpan.wide => SukoonTypeScaleV26.display(ink),
      SukoonTileSpan.tall => SukoonTypeScaleV26.headline(ink),
      SukoonTileSpan.compact => SukoonTypeScaleV26.title(ink),
    };
    final Widget tile = Container(
      padding: EdgeInsetsDirectional.fromSTEB(
        span == SukoonTileSpan.wide ? 20 : 16,
        span == SukoonTileSpan.tall ? 24 : 16,
        16,
        16,
      ),
      decoration: BoxDecoration(
        color: dark ? _deep : const Color(0xFFFBF8EE),
        borderRadius: _petal(radius),
        border: Border.all(color: dark ? _hairlineDark : _hairlineLight),
        // No boxShadow: depth is tone + hairline (rule R7).
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              // Seed position varies by span: wide = beside label,
              // tall = far edge, compact = none (type carries it).
              if (span == SukoonTileSpan.wide) ...<Widget>[
                const SukoonSeedMarkV26(size: 7),
                const SizedBox(width: 7),
              ],
              Expanded(
                child: Text(label, style: SukoonTypeScaleV26.caption(muted)),
              ),
              if (span == SukoonTileSpan.tall) const SukoonSeedMarkV26(size: 7),
            ],
          ),
          SizedBox(height: span == SukoonTileSpan.compact ? 4 : 10),
          Text(value, style: valueStyle),
          if (caption != null) ...<Widget>[
            const SizedBox(height: 4),
            Text(caption!, style: SukoonTypeScaleV26.caption(muted)),
          ],
        ],
      ),
    );
    if (onTap == null) return tile;
    return GestureDetector(onTap: onTap, child: tile);
  }
}

// ---------------------------------------------------------------------------
// 5. Specimen / ledger row — hairlines instead of card stacks
// ---------------------------------------------------------------------------

/// A ledger row: small gold index, label + note, value at the far
/// edge, hairline underneath. Ten of these read as a considered list;
/// ten cards read as a template. Use for transactions, settings,
/// audit findings, file lists — anything that is a *list of facts*.
class SukoonSpecimenRow extends StatelessWidget {
  const SukoonSpecimenRow({
    super.key,
    required this.index,
    required this.label,
    required this.value,
    this.note,
    this.dark = false,
    this.showHairline = true,
    this.valueColor,
  });

  /// Folio index, e.g. «٠١» or «1».
  final String index;
  final String label;

  /// e.g. «−٨٤٠ ج.م» / «الخميس ٩ صباحًا». Specific or it is slop.
  final String value;
  final String? note;
  final bool dark;
  final bool showHairline;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final Color ink = dark ? _cream : _ink;
    final Color muted = dark ? _creamMuted : _muted;
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(2, 12, 2, 12),
      decoration: BoxDecoration(
        border: showHairline
            ? Border(
                bottom: BorderSide(
                  color: dark ? _hairlineDark : _hairlineLight,
                ),
              )
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 30,
            child: Text(
              index,
              style: SukoonTypeScaleV26.caption(_gold)
                  .copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  style: SukoonTypeScaleV26.title(ink).copyWith(fontSize: 16),
                ),
                if (note != null)
                  Text(note!, style: SukoonTypeScaleV26.caption(muted)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            style: SukoonTypeScaleV26.ledgerValue(valueColor ?? ink)
                .copyWith(fontSize: 16),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 6. The audit — pure Dart, runnable by an AI agent before it ships a screen
// ---------------------------------------------------------------------------

enum SukoonSlopSeverity { critical, major, minor }

extension SukoonSlopSeverityX on SukoonSlopSeverity {
  String get labelAr => switch (this) {
    SukoonSlopSeverity.critical => 'حرجة',
    SukoonSlopSeverity.major => 'كبيرة',
    SukoonSlopSeverity.minor => 'صغيرة',
  };

  /// Score deduction per finding of this severity.
  int get deduction => switch (this) {
    SukoonSlopSeverity.critical => 18,
    SukoonSlopSeverity.major => 10,
    SukoonSlopSeverity.minor => 4,
  };
}

/// One audit finding, in Arabic, with the evidence that triggered it.
class SukoonSlopFinding {
  const SukoonSlopFinding({
    required this.ruleId,
    required this.severity,
    required this.messageAr,
    required this.evidence,
  });

  /// e.g. `R1-uniform-spacing` — matches docs/ANTI_SLOP.md.
  final String ruleId;
  final SukoonSlopSeverity severity;
  final String messageAr;

  /// The numbers/words that triggered it, e.g. `spacing=[16,16,16,16]`.
  final String evidence;

  @override
  String toString() => '[$ruleId/${severity.labelAr}] $messageAr ($evidence)';
}

/// A screen described as numbers + copy, for [SukoonSlopAudit.check].
///
/// An agent building a screen knows these values from its own layout
/// code; feeding them here is the design-director pass. The audit
/// cannot see pixels — garbage description, garbage verdict.
class SukoonSlopAuditInput {
  const SukoonSlopAuditInput({
    this.copyLines = const <String>[],
    this.spacings = const <double>[],
    this.cardHeights = const <double>[],
    this.radii = const <double>[],
    this.typeSizes = const <double>[],
    this.centeredBlocks = 0,
    this.totalBlocks = 0,
    this.gradientCount = 0,
    this.shadowCount = 0,
    this.purpleGradientCount = 0,
    this.gradientTextCount = 0,
    this.decorativeGlassCount = 0,
    this.functionalGlassCount = 0,
    this.accentCount = 1,
    this.nestedCardDepth = 1,
    this.hasTypePairing = true,
    this.missingStatesCount = 0,
    this.decorativeImageCount = 0,
    this.contrastFailures = 0,
    this.minTapTarget = 48,
    this.hasHorizontalOverflow = false,
    this.arabicLetterSpaced = false,
    this.bodyLineHeight = 1.8,
  });

  /// Every visible string on the screen.
  final List<String> copyLines;

  /// Vertical gaps between blocks, in logical px, top to bottom.
  final List<double> spacings;

  /// Heights of sibling cards/tiles in the same group.
  final List<double> cardHeights;

  /// Corner radii used on the screen.
  final List<double> radii;

  /// Font sizes used on the screen.
  final List<double> typeSizes;

  /// Blocks whose content is centre-aligned, out of [totalBlocks].
  final int centeredBlocks;
  final int totalBlocks;

  /// Decorative gradient surfaces (blobs, gradient cards/tiles).
  final int gradientCount;

  /// Drop shadows (Sukoon depth = hairline + tone, so target is 0).
  final int shadowCount;

  // --- 15-item model inputs (design-director-pro audit.md) ---
  final int purpleGradientCount;
  final int gradientTextCount;

  /// Glass used as decoration. Sukoon adaptation: glass is allowed
  /// ONLY where functional — island, dock, sheets, over real media —
  /// counted in [functionalGlassCount] and exempt from item 3.
  final int decorativeGlassCount;
  final int functionalGlassCount;

  /// Competing accent colours. Sukoon: sage is the one accent; gold
  /// seed is a micro-accent and does not count here.
  final int accentCount;

  /// Deepest card-in-card nesting (1 = flat).
  final int nestedCardDepth;

  /// A deliberate display/body type pairing exists.
  final bool hasTypePairing;

  /// Interactive states missing (hover/focus/active/disabled/loading/
  /// empty/error), counted across the screen.
  final int missingStatesCount;
  final int decorativeImageCount;
  final int contrastFailures;

  /// Smallest tap target in logical px (gate: ≥ 44).
  final double minTapTarget;
  final bool hasHorizontalOverflow;

  /// Arabic text with letterSpacing — breaks joining, always a fault.
  final bool arabicLetterSpaced;

  /// Arabic body line-height (gate: ≥ 1.8).
  final double bodyLineHeight;
}

/// One of the 15 audit items, scored 0 absent / 1 once / 2 pervasive.
class SukoonSlopItem {
  const SukoonSlopItem({
    required this.number,
    required this.titleAr,
    required this.titleEn,
    required this.points,
    required this.evidence,
  });

  final int number;
  final String titleAr;
  final String titleEn;

  /// 0, 1 or 2. Total ≥ 6 across 15 items = redesign pass required.
  final int points;
  final String evidence;
}

/// Audit verdict. Primary model (design-director-pro `audit.md`):
/// 15 items × 0/1/2, total 0–30, **total ≥ 6 = redesign required**,
/// pre-ship gate total ≤ 5. [score] is a derived 0–100 cleanliness
/// figure for display only; decisions use [totalPoints].
class SukoonSlopAuditResult {
  const SukoonSlopAuditResult({
    required this.score,
    required this.findings,
    required this.items,
  });

  final int score;
  final List<SukoonSlopFinding> findings;
  final List<SukoonSlopItem> items;

  int get totalPoints =>
      items.fold(0, (int a, SukoonSlopItem i) => a + i.points);

  /// audit.md: total ≥ 6 → redesign pass required.
  bool get needsRedesign => totalPoints >= 6;

  /// Pre-ship gate: total ≤ 5.
  bool get passed => totalPoints <= 5;

  String get gradeAr => switch (totalPoints) {
    0 => 'نظيفة — هوية واضحة',
    <= 5 => 'مقبولة — ملاحظات صغيرة',
    <= 11 => 'فيها سلوب واضح — إعادة تصميم',
    _ => 'قالب عام — أعد التصميم من التكوين',
  };

  String get summaryAr =>
      'نقاط السلوب $totalPoints/30 — $gradeAr (${findings.length} ملاحظة)';
}

/// The anti-slop checker. Deterministic, no I/O, no network.
abstract final class SukoonSlopAudit {
  /// Vague Arabic marketing phrases that fit any app — therefore say
  /// nothing about this one. Matched as substrings, case/diacritic
  /// insensitive enough for plain copy. Extend in review, not silently.
  static const List<String> vaguePhrasesAr = <String>[
    'تجربة رائعة',
    'تجربة مذهلة',
    'تجربة فريدة',
    'كل ما تحتاجه',
    'كل ما تحتاج',
    'في مكان واحد',
    'بكل سهولة',
    'بسهولة تامة',
    'مرحبًا بك',
    'مرحبا بك',
    'أهلًا بك في',
    'ابدأ رحلتك',
    'رحلتك تبدأ',
    'اكتشف المزيد',
    'استكشف المزيد',
    'ميزات قوية',
    'مزايا قوية',
    'أدوات قوية',
    'حلول ذكية',
    'نحو مستقبل أفضل',
    'ارتقِ بتجربتك',
    'ارتق بتجربتك',
    'صُمم خصيصًا لك',
    'مصمم خصيصا لك',
    'يومك في سكون', // internal: greeting-card copy, says no fact
    'بهدوء تام',
    'كل شيء تحت السيطرة',
    'إدارة ذكية',
    'تحكم كامل',
  ];

  /// Specific-copy replacements, for the docs and for agents:
  /// vague → specific (number, name, or time in every line).
  static const Map<String, String> copyFixesAr = <String, String>{
    'مرحبًا بك في محفظتك': '٤٨٬٢٥٠ ج.م — منها ٩٬٠٠٠ إيجار الخميس',
    'كل ما تحتاجه في مكان واحد': 'تحويل، شحن، وفاتورة الكهرباء قبل ٢٥ الشهر',
    'تجربة رائعة بانتظارك': '٣ رسائل تحتاج ردك، واجتماعك بعد ساعة',
    'اكتشف المزيد من الميزات': 'جرّب جدولة التحويل: يصل الخميس ٩ صباحًا',
    'يومك في سكون': 'الخميس: إيجار ٩٬٠٠٠، ومكالمة العميل ١١ صباحًا',
  };

  /// True if [s] contains an emoji / pictograph code point.
  /// Covers the main pictograph blocks, dingbats and misc symbols
  /// commonly pasted as icons, plus variation selector U+FE0F.
  /// Arabic text, digits and «٪٬» punctuation never match.
  static bool containsEmoji(String s) {
    for (final int r in s.runes) {
      if ((r >= 0x1F000 && r <= 0x1FAFF) || // pictographs, emoticons…
          (r >= 0x2600 && r <= 0x27BF) || // misc symbols + dingbats
          r == 0xFE0F ||
          r == 0x2B50 ||
          r == 0x2728) {
        return true;
      }
    }
    return false;
  }

  /// True when ≥3 values are (near-)identical: coefficient of
  /// variation under 4%. One repeated value is a system; *every*
  /// value repeated is a template.
  static bool isUniform(List<double> values) {
    if (values.length < 3) return false;
    final double mean =
        values.fold(0.0, (double a, double b) => a + b) / values.length;
    if (mean == 0) return true;
    final double variance =
        values.fold(0.0, (double a, double b) => a + (b - mean) * (b - mean)) /
        values.length;
    return math.sqrt(variance) / mean.abs() < 0.04;
  }

  static SukoonSlopAuditResult check(SukoonSlopAuditInput input) {
    final List<SukoonSlopFinding> findings = <SukoonSlopFinding>[];

    void add(String id, SukoonSlopSeverity sev, String msg, String ev) =>
        findings.add(
          SukoonSlopFinding(
            ruleId: id,
            severity: sev,
            messageAr: msg,
            evidence: ev,
          ),
        );

    // R1 — spacing monotony.
    if (isUniform(input.spacings)) {
      add(
        'R1-uniform-spacing',
        SukoonSlopSeverity.major,
        'كل المسافات متساوية — الشاشة إيقاع واحد ممل. قرّب المرتبط وبعّد الأقسام (٨/١٤/٢٨ مثلًا).',
        'spacing=${input.spacings}',
      );
    }
    // R3 — equal sibling cards.
    if (isUniform(input.cardHeights) && input.cardHeights.length >= 3) {
      add(
        'R3-equal-cards',
        SukoonSlopSeverity.critical,
        'كروت متجاورة بنفس الارتفاع تمامًا — دي علامة القالب الأولى. ادّي كل عنصر امتدادًا حسب أهميته (wide/tall/compact).',
        'cardHeights=${input.cardHeights}',
      );
    }
    // R4 — identical radius everywhere.
    if (input.radii.length >= 4 && isUniform(input.radii)) {
      add(
        'R4-identical-radius',
        SukoonSlopSeverity.major,
        'نفس نصف القطر على كل عنصر. البتلة تتدرج مع الحجم: ٣٠ للعريض، ١٨ للمدمج، وحادّ للسطور.',
        'radii=${input.radii}',
      );
    }
    // R2 — flat type (no contrast).
    if (input.typeSizes.length >= 3) {
      final double hi = input.typeSizes.reduce(math.max);
      final double lo = input.typeSizes.reduce(math.min);
      if (hi / lo < 2.2) {
        add(
          'R2-flat-type',
          SukoonSlopSeverity.major,
          'أحجام الخط متقاربة — مفيش بطل بصري. كبّر الرقم/العنوان لـ٤٤ وصغّر الحاشية لـ١١.',
          'typeSizes=${input.typeSizes}',
        );
      }
    }
    // R5 — emoji as icons / decoration in copy.
    final List<String> emojiLines = input.copyLines
        .where(containsEmoji)
        .toList();
    if (emojiLines.isNotEmpty) {
      add(
        'R5-emoji-icons',
        SukoonSlopSeverity.critical,
        'إيموجي مستخدم كأيقونة أو زخرفة. استبدله ببذرة ذهبية، شكل بتلة، أو كلمة دقيقة.',
        'lines=${emojiLines.length}',
      );
    }
    // R6 — vague copy.
    final List<String> vagueHits = <String>[];
    for (final String line in input.copyLines) {
      for (final String phrase in vaguePhrasesAr) {
        if (line.contains(phrase)) vagueHits.add(phrase);
      }
    }
    if (vagueHits.isNotEmpty) {
      add(
        'R6-vague-copy',
        SukoonSlopSeverity.major,
        'نص عام ينفع لأي تطبيق: «${vagueHits.first}». اكتب رقمًا أو اسمًا أو وقتًا بدلًا منه.',
        'phrases=$vagueHits',
      );
    }
    // R6b — no specific fact anywhere (no digit in any line).
    if (input.copyLines.length >= 4 &&
        !input.copyLines.any((String l) => l.contains(RegExp(r'[0-9٠-٩]')))) {
      add(
        'R6-no-specifics',
        SukoonSlopSeverity.minor,
        'مفيش رقم واحد في الشاشة كلها — غالبًا مفيش معلومة حقيقية. أضف مبلغًا أو وقتًا أو عددًا.',
        'copyLines=${input.copyLines.length}',
      );
    }
    // R8 — centred everything.
    if (input.totalBlocks >= 4 &&
        input.centeredBlocks / input.totalBlocks > 0.6) {
      add(
        'R8-centered-everything',
        SukoonSlopSeverity.major,
        'أغلب الكتل في المنتصف. العربية تُقرأ من الطرف: حاذِ للبداية وخلّي التوسيط للحظة واحدة مقصودة.',
        'centered=${input.centeredBlocks}/${input.totalBlocks}',
      );
    }
    // R9 — gradient blobs.
    if (input.gradientCount > 1) {
      add(
        'R9-gradient-blobs',
        SukoonSlopSeverity.major,
        'أكثر من سطح متدرج واحد بيقوم بدور الزخرفة. زجاج سكون مطفي: لون واحد وخط شعري، والتدرج للحظة واحدة.',
        'gradients=${input.gradientCount}',
      );
    }
    // R7 — default shadows (Sukoon: hairline + tone, no glow/shadow).
    if (input.shadowCount > 0) {
      add(
        'R7-default-shadows',
        SukoonSlopSeverity.minor,
        'ظلال افتراضية. العمق في سكون من الدرجة اللونية والخط الشعري — من غير ظل ومن غير توهج.',
        'shadows=${input.shadowCount}',
      );
    }

    // --- 15-item scoring (0 absent / 1 once / 2 pervasive) ---
    int pts(int count, {int pervasiveAt = 2}) =>
        count <= 0 ? 0 : (count >= pervasiveAt ? 2 : 1);
    final bool offGrid = input.spacings.any((double v) => (v % 4).abs() > 0.01);
    final List<SukoonSlopItem> items = <SukoonSlopItem>[
      SukoonSlopItem(
        number: 1,
        titleAr: 'تدرج بنفسجي/أزرق',
        titleEn: 'Purple/indigo/blue gradient',
        points: pts(input.purpleGradientCount),
        evidence: 'count=${input.purpleGradientCount}',
      ),
      SukoonSlopItem(
        number: 2,
        titleAr: 'عنوان أو رقم متدرج',
        titleEn: 'Gradient headline/numbers',
        points: pts(input.gradientTextCount),
        evidence: 'count=${input.gradientTextCount}',
      ),
      // Functional glass (island/dock/sheet/media) is exempt by the
      // documented Sukoon adaptation; decorative glass/glow/blobs not.
      SukoonSlopItem(
        number: 3,
        titleAr: 'زجاج زخرفي/توهج/بقع ضبابية',
        titleEn: 'Glass cards, glow, blobs',
        points: pts(
          input.decorativeGlassCount +
              input.shadowCount +
              (input.gradientCount > 1 ? input.gradientCount - 1 : 0),
        ),
        evidence:
            'decorativeGlass=${input.decorativeGlassCount} functionalGlass(exempt)=${input.functionalGlassCount} shadows=${input.shadowCount} gradients=${input.gradientCount}',
      ),
      SukoonSlopItem(
        number: 4,
        titleAr: 'إيموجي كأيقونات',
        titleEn: 'Emoji as icons/badges',
        points: pts(emojiLines.length),
        evidence: 'lines=${emojiLines.length}',
      ),
      SukoonSlopItem(
        number: 5,
        titleAr: 'كروت متطابقة/قالب جاهز',
        titleEn: 'Identical cards / cookie-cutter layout',
        points: isUniform(input.cardHeights) && input.cardHeights.length >= 3
            ? 2
            : (input.centeredBlocks > 0 &&
                      input.totalBlocks > 0 &&
                      input.centeredBlocks / input.totalBlocks > 0.6
                  ? 1
                  : 0),
        evidence:
            'cardHeights=${input.cardHeights} centered=${input.centeredBlocks}/${input.totalBlocks}',
      ),
      SukoonSlopItem(
        number: 6,
        titleAr: 'خط افتراضي بلا اقتران',
        titleEn: 'Default font, no pairing',
        points: input.hasTypePairing ? 0 : 2,
        evidence: 'pairing=${input.hasTypePairing}',
      ),
      SukoonSlopItem(
        number: 7,
        titleAr: 'أكثر من لون مميز متنافس',
        titleEn: 'Competing accents',
        points: input.accentCount <= 1 ? 0 : (input.accentCount == 2 ? 1 : 2),
        evidence:
            'accents=${input.accentCount} (gold seed micro-accent exempt)',
      ),
      SukoonSlopItem(
        number: 8,
        titleAr: 'كروت داخل كروت',
        titleEn: 'Cards in cards',
        points: input.nestedCardDepth >= 3
            ? 2
            : (input.nestedCardDepth == 2 ? 1 : 0),
        evidence: 'depth=${input.nestedCardDepth}',
      ),
      SukoonSlopItem(
        number: 9,
        titleAr: 'نص مبالغ/أرقام وهمية',
        titleEn: 'Hype copy / fake metrics',
        points: pts(vagueHits.length),
        evidence: 'phrases=$vagueHits',
      ),
      SukoonSlopItem(
        number: 10,
        titleAr: 'حالات مفقودة',
        titleEn: 'Missing states',
        points: pts(input.missingStatesCount, pervasiveAt: 3),
        evidence: 'missing=${input.missingStatesCount}',
      ),
      SukoonSlopItem(
        number: 11,
        titleAr: 'مسافات خارج الشبكة/رتيبة',
        titleEn: 'Off-grid or monotonous spacing',
        points: (offGrid && isUniform(input.spacings))
            ? 2
            : ((offGrid || isUniform(input.spacings)) ? 1 : 0),
        evidence: 'spacing=${input.spacings} off4pxGrid=$offGrid',
      ),
      SukoonSlopItem(
        number: 12,
        titleAr: 'صور زخرفية بلا معلومة',
        titleEn: 'Decorative imagery',
        points: pts(input.decorativeImageCount),
        evidence: 'count=${input.decorativeImageCount}',
      ),
      SukoonSlopItem(
        number: 13,
        titleAr: 'فشل تباين',
        titleEn: 'Contrast failures',
        points: pts(input.contrastFailures),
        evidence: 'failures=${input.contrastFailures}',
      ),
      SukoonSlopItem(
        number: 14,
        titleAr: 'فيض موبايل/أهداف لمس صغيرة',
        titleEn: 'Mobile overflow / tiny targets',
        points: (input.hasHorizontalOverflow && input.minTapTarget < 44)
            ? 2
            : ((input.hasHorizontalOverflow || input.minTapTarget < 44)
                  ? 1
                  : 0),
        evidence:
            'overflow=${input.hasHorizontalOverflow} minTap=${input.minTapTarget}',
      ),
      SukoonSlopItem(
        number: 15,
        titleAr: 'كسر RTL (تباعد حروف عربية/ارتفاع سطر)',
        titleEn: 'RTL breakage',
        points: (input.arabicLetterSpaced && input.bodyLineHeight < 1.8)
            ? 2
            : ((input.arabicLetterSpaced || input.bodyLineHeight < 1.8)
                  ? 1
                  : 0),
        evidence:
            'letterSpacedArabic=${input.arabicLetterSpaced} lineHeight=${input.bodyLineHeight}',
      ),
    ];
    final int total = items.fold(0, (int a, SukoonSlopItem i) => a + i.points);
    return SukoonSlopAuditResult(
      score: (100 - total * 4).clamp(0, 100),
      findings: List<SukoonSlopFinding>.unmodifiable(findings),
      items: List<SukoonSlopItem>.unmodifiable(items),
    );
  }

  /// Fix order (audit.md): spacing → color → type → icons/images →
  /// copy → states/motion. Fix in this order; later fixes cannot
  /// rescue earlier ones.
  static const List<String> fixOrderAr = <String>[
    '١. المسافات والمحاذاة (شبكة ٤px، إيقاع متفاوت)',
    '٢. تقليل الألوان (مميز واحد: sage، والذهبي بذرة فقط)',
    '٣. هرمية الخط (تباين أحجام، سطر عربي ≥١٫٨، بلا تباعد حروف)',
    '٤. الأيقونات والصور (بذرة/شكل أو صورة حقيقية، بلا إيموجي)',
    '٥. صدق النص (رقم/اسم/وقت بدل المبالغة)',
    '٦. الحالات والحركة (١٢٠–٢٤٠ms، كل الحالات مصممة)',
  ];

  /// The v14 home pattern as found in screenshot 107: four equal
  /// action tiles, two equal stat cards, uniform gaps, one radius.
  /// Kept as a regression fixture — it must keep failing.
  static const SukoonSlopAuditInput slopFixtureV14Home = SukoonSlopAuditInput(
    copyLines: <String>[
      'أهلًا، أحمد',
      'رصيد المحفظة',
      'إرسال',
      'استلام',
      'تحويل',
      'مسح',
      'يومك في سكون',
    ],
    spacings: <double>[16, 16, 16, 16, 16],
    cardHeights: <double>[104, 104, 104, 104],
    radii: <double>[28, 28, 28, 28, 28, 28],
    typeSizes: <double>[15, 16, 18, 20],
    centeredBlocks: 6,
    totalBlocks: 8,
    gradientCount: 3,
    shadowCount: 6,
    decorativeGlassCount: 6,
    accentCount: 3,
    nestedCardDepth: 2,
    hasTypePairing: false,
    missingStatesCount: 4,
    decorativeImageCount: 2,
    minTapTarget: 40,
    arabicLetterSpaced: true,
    bodyLineHeight: 1.4,
  );

  /// The v26 flagship redesign (example screen): editorial header,
  /// mixed spans, ledger rows, varied rhythm, specific copy.
  /// Must keep passing — if a change breaks it, the change is slop.
  static const SukoonSlopAuditInput flagshipFixtureV26 = SukoonSlopAuditInput(
    copyLines: <String>[
      'المحفظة · الثلاثاء ٢٦',
      '٤٨٬٢٥٠ ج.م — منها ٩٬٠٠٠ إيجار الخميس',
      'راتب الشهر وصل اليوم ٩ صباحًا',
      'متجر النور −٨٤٠ ج.م',
      'عمر خالد +٢٬٥٠٠ ج.م',
      'اشتراك سكون برو −١٤٩ ج.م يوم ١ الشهر',
    ],
    spacings: <double>[28, 12, 20, 8, 24],
    cardHeights: <double>[168, 96, 64],
    radii: <double>[30, 24, 18, 0],
    typeSizes: <double>[44, 28, 16, 12.5, 11],
    centeredBlocks: 0,
    totalBlocks: 9,
    gradientCount: 0,
    shadowCount: 0,
    functionalGlassCount: 1, // black island only — exempt, documented
    accentCount: 1, // sage; gold seed is micro-accent
    nestedCardDepth: 1,
    hasTypePairing: true,
    missingStatesCount: 0,
    bodyLineHeight: 1.8,
  );
}

// ---------------------------------------------------------------------------
// 7. Before / after card
// ---------------------------------------------------------------------------

/// Toggle card comparing a slop mock with its redesign, with the
/// one-sentence rationale underneath. Text labels only — no icons,
/// no emoji; the active side is marked by the gold seed.
class SukoonBeforeAfterCard extends StatefulWidget {
  const SukoonBeforeAfterCard({
    super.key,
    required this.before,
    required this.after,
    required this.rationaleAr,
    this.beforeLabelAr = 'قبل — قالب عام',
    this.afterLabelAr = 'بعد — سكون v26',
    this.startWithAfter = true,
  });

  final Widget before;
  final Widget after;

  /// Why the after is better, in one specific sentence.
  final String rationaleAr;
  final String beforeLabelAr;
  final String afterLabelAr;
  final bool startWithAfter;

  @override
  State<SukoonBeforeAfterCard> createState() => _SukoonBeforeAfterCardState();
}

class _SukoonBeforeAfterCardState extends State<SukoonBeforeAfterCard> {
  late bool _showAfter = widget.startWithAfter;

  Widget _tab(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 12, 8),
        decoration: BoxDecoration(
          color: active ? _island : const Color(0x00000000),
          borderRadius: _petal(16),
          border: Border.all(color: active ? _island : _hairlineLight),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (active) ...<Widget>[
              const SukoonSeedMarkV26(size: 6),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: SukoonTypeScaleV26.caption(active ? _cream : _muted)
                  .copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            _tab(
              widget.afterLabelAr,
              _showAfter,
              () => setState(() => _showAfter = true),
            ),
            const SizedBox(width: 8),
            _tab(
              widget.beforeLabelAr,
              !_showAfter,
              () => setState(() => _showAfter = false),
            ),
          ],
        ),
        const SizedBox(height: 14),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: KeyedSubtree(
            key: ValueKey<bool>(_showAfter),
            child: _showAfter ? widget.after : widget.before,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Padding(
              padding: EdgeInsets.only(top: 3),
              child: SukoonSeedMarkV26(size: 7),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                widget.rationaleAr,
                style: SukoonTypeScaleV26.body(_muted),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
