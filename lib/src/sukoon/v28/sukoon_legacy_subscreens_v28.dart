// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v28 (part A) — legacy sub-screens, recomposed anti-slop.
///
/// v27 rebuilt every legacy *hub* (v11–v26) as an editorial ledger and
/// said so plainly in docs/ANTI_SLOP.md: the legacy *sub-screens*
/// underneath those hubs — wallet send/earn/transactions/asset, agent
/// thread/model/history/settings, and the music/health/travel/food
/// kits — still carried their era's composition (equal contact tiles,
/// glass on every bubble, identical gradient squares, stacked pills).
/// Only their letter-spacing and line-height had been fixed in place.
///
/// This file closes that gap for twelve of those sub-screens. Each one
/// is data first ([SukoonLegacySubScreenDataV28]): one hero figure with a
/// specific number in it, ledger rows instead of card stacks, a single
/// primary action set off-centre, and its 15-item audit score before
/// (visual audit of the legacy pattern, docs/ANTI_SLOP.md) and after
/// (this recomposition). Every "after" score is at or under the ≤ 5
/// ship gate, and [SukoonLegacySubScreenDataV28.auditInput] lets
/// `SukoonSlopAudit.check` re-verify the recomposed layout in code.
///
/// Identity, unchanged: calm solid surfaces; glass is functional only
/// (the black island pill here — dock/sheets/media belong to the host);
/// one sage accent with the gold seed as a micro-accent shape, never a
/// competing colour; no glow, no blobs, no gradient headlines, no
/// emoji as icons; Arabic RTL first, body line-height 1.8, and no
/// letter-spacing on Arabic anywhere in this file.
library;

import 'package:flutter/widgets.dart';

import '../v26/sukoon_anti_slop_v26.dart';

/// Version stamp for v28 legacy sub-screens.
const String sukoonLegacySubScreensV28Version = '28.0.0';

// ---------------------------------------------------------------------------
// Palette — solid, calibrated. Contrast is computed, not asserted.
// ---------------------------------------------------------------------------

/// Solid light/dark palette for the v28 recompositions.
///
/// The dark variant is not "light colours on black": the sage accent
/// is lifted to a sage tint so accent *text* still clears 4.5:1 on the
/// dark ground, muted text is a pale sage-grey rather than an alpha of
/// cream, and the island stays near-black so it reads as a separate
/// functional surface against the dark background. The gold seed is a
/// shape only — it never carries text, so it needs no text contrast.
///
/// Every text pairing is exposed as a ratio ([inkContrast] and
/// friends) so tests and the dark archive can verify the calibration
/// instead of trusting this comment.
@immutable
class SukoonV28Palette {
  const SukoonV28Palette({
    required this.dark,
    required this.background,
    required this.surface,
    required this.ink,
    required this.muted,
    required this.accent,
    required this.seed,
    required this.hairline,
    required this.island,
    required this.onIsland,
    required this.buttonBackground,
    required this.buttonForeground,
  });

  final bool dark;

  /// Page ground. Solid, always — no gradient, no blob.
  final Color background;

  /// The one hero tile's tone. Depth is this tone + hairline.
  final Color surface;

  /// Primary text.
  final Color ink;

  /// Secondary text (captions, notes). Still ≥ 4.5:1 on [background].
  final Color muted;

  /// The single accent: sage (lifted to a tint in dark for contrast).
  final Color accent;

  /// Gold seed. Micro-accent shape only; never text, never a fill
  /// competing with [accent].
  final Color seed;

  /// Ledger hairlines and the header rule.
  final Color hairline;

  /// Functional-glass island ground (rendered solid black here; the
  /// host may blur behind it — that is the functional exception).
  final Color island;
  final Color onIsland;

  /// Primary action: sage fill, contrasting label.
  final Color buttonBackground;
  final Color buttonForeground;

  static const SukoonV28Palette light = SukoonV28Palette(
    dark: false,
    background: Color(0xFFF3EFE3),
    surface: Color(0xFFFBF8EE),
    ink: Color(0xFF15231A),
    muted: Color(0xFF46564A),
    accent: Color(0xFF33513D),
    seed: Color(0xFFC9A86A),
    hairline: Color(0xFFD8D2BE),
    island: Color(0xFF0B0F0C),
    onIsland: Color(0xFFF3EFE3),
    buttonBackground: Color(0xFF33513D),
    buttonForeground: Color(0xFFF3EFE3),
  );

  static const SukoonV28Palette darkPalette = SukoonV28Palette(
    dark: true,
    background: Color(0xFF0E1712),
    surface: Color(0xFF16221B),
    ink: Color(0xFFF3EFE3),
    muted: Color(0xFFB7C2B2),
    accent: Color(0xFF9DB8A4),
    seed: Color(0xFFC9A86A),
    hairline: Color(0xFF334239),
    island: Color(0xFF050807),
    onIsland: Color(0xFFF3EFE3),
    buttonBackground: Color(0xFF9DB8A4),
    buttonForeground: Color(0xFF0E1712),
  );

  static SukoonV28Palette of(bool dark) => dark ? darkPalette : light;

  /// WCAG contrast ratio between two colours, 1.0–21.0.
  static double contrastRatio(Color a, Color b) {
    final double la = a.computeLuminance();
    final double lb = b.computeLuminance();
    final double hi = la > lb ? la : lb;
    final double lo = la > lb ? lb : la;
    return (hi + 0.05) / (lo + 0.05);
  }

  double get inkContrast => contrastRatio(ink, background);
  double get mutedContrast => contrastRatio(muted, background);
  double get accentContrast => contrastRatio(accent, background);
  double get surfaceInkContrast => contrastRatio(ink, surface);
  double get surfaceMutedContrast => contrastRatio(muted, surface);
  double get buttonContrast =>
      contrastRatio(buttonForeground, buttonBackground);
  double get islandContrast => contrastRatio(onIsland, island);

  /// True when every text pairing clears the 4.5:1 body gate.
  bool get passesBodyContrast =>
      inkContrast >= 4.5 &&
      mutedContrast >= 4.5 &&
      accentContrast >= 4.5 &&
      surfaceInkContrast >= 4.5 &&
      surfaceMutedContrast >= 4.5 &&
      buttonContrast >= 4.5 &&
      islandContrast >= 4.5;
}

/// Petal corner: three generous corners, one tight bottom-end corner
/// trailing the reading direction (same mark as v26).
BorderRadiusDirectional _petal(double r) => BorderRadiusDirectional.only(
  topStart: Radius.circular(r),
  topEnd: Radius.circular(r),
  bottomStart: Radius.circular(r),
  bottomEnd: Radius.circular(r * 0.3),
);

// ---------------------------------------------------------------------------
// Data model
// ---------------------------------------------------------------------------

/// The three legacy families recomposed in v28 part A.
enum SukoonLegacyGroupV28 { wallet, agent, kits }

extension SukoonLegacyGroupV28X on SukoonLegacyGroupV28 {
  String get labelAr => switch (this) {
    SukoonLegacyGroupV28.wallet => 'المحفظة',
    SukoonLegacyGroupV28.agent => 'الوكيل',
    SukoonLegacyGroupV28.kits => 'الكيتس',
  };

  String get noteAr => switch (this) {
    SukoonLegacyGroupV28.wallet => 'إرسال وعائد وحركات وأصل',
    SukoonLegacyGroupV28.agent => 'محادثة ونموذج وسجل وإعدادات',
    SukoonLegacyGroupV28.kits => 'موسيقى وصحة وسفر وطعام',
  };
}

/// One ledger row of a recomposed sub-screen: a fact, its value, and
/// the specific note (a time, a name, a threshold) that makes it true
/// for this screen and no other.
@immutable
class SukoonLegacyRowV28 {
  const SukoonLegacyRowV28(this.label, this.value, this.note);

  final String label;

  /// Specific or it is slop: «−٩٬٠٠٠ ج.م», «الخميس ٩ صباحًا».
  final String value;
  final String note;
}

/// A legacy sub-screen recomposed to the anti-slop rules.
@immutable
class SukoonLegacySubScreenDataV28 {
  const SukoonLegacySubScreenDataV28({
    required this.id,
    required this.group,
    required this.legacySourceAr,
    required this.titleAr,
    required this.heroAr,
    required this.heroLabelAr,
    required this.heroValue,
    required this.heroCaptionAr,
    required this.islandAr,
    required this.primaryActionAr,
    required this.rows,
    required this.scoreBefore,
    required this.scoreAfter,
    required this.mainFixAr,
  });

  /// Stable id, e.g. `wallet-send`. Used for lookup and tests.
  final String id;
  final SukoonLegacyGroupV28 group;

  /// Where the legacy screen lived, e.g. «محفظة v14–v17».
  final String legacySourceAr;

  /// Headline with a fact in it, never a greeting.
  final String titleAr;

  /// One specific lede sentence: a number, a name, or a time.
  final String heroAr;

  /// Label over the hero figure, e.g. «يصل لسارة محمود».
  final String heroLabelAr;

  /// The one hero figure. Always carries a digit; set at display size,
  /// at least twice the next text level on the screen.
  final String heroValue;
  final String heroCaptionAr;

  /// The single line the black island pill carries on this screen.
  final String islandAr;

  /// The one primary action, labelled with its amount/object.
  final String primaryActionAr;

  /// Ledger rows (facts), 4–5 per screen. Never equal cards.
  final List<SukoonLegacyRowV28> rows;

  /// 15-item audit totals (/30). Ship gate: [scoreAfter] ≤ 5.
  /// [scoreBefore] is the visual audit of the legacy pattern recorded
  /// in docs/ANTI_SLOP.md; [scoreAfter] is this recomposition.
  final int scoreBefore;
  final int scoreAfter;

  /// The single biggest fix, in Arabic, for the audit line.
  final String mainFixAr;

  String get eyebrowAr => '${group.labelAr} · $legacySourceAr';

  /// Every visible string, for copy audits (emoji / vague phrases).
  List<String> get copyLines => <String>[
    eyebrowAr,
    titleAr,
    heroAr,
    heroLabelAr,
    heroValue,
    heroCaptionAr,
    islandAr,
    primaryActionAr,
    mainFixAr,
    for (final SukoonLegacyRowV28 r in rows) ...<String>[
      r.label,
      r.value,
      r.note,
    ],
  ];

  /// This screen described as layout numbers + copy, so
  /// `SukoonSlopAudit.check` can re-verify the recomposition: varied
  /// 4px-grid spacing, one hero tile (no equal siblings), two radii,
  /// the full type scale, nothing centred, zero decorative glass —
  /// the island pill is the one functional-glass surface — one accent,
  /// flat nesting, body line-height 1.8, tap targets ≥ 48.
  SukoonSlopAuditInput get auditInput => SukoonSlopAuditInput(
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
}

/// The twelve recomposed legacy sub-screens: wallet ×4, agent ×4,
/// kits ×4. Order is the index order (folio 01–12).
const List<SukoonLegacySubScreenDataV28>
sukoonLegacySubScreensV28 = <SukoonLegacySubScreenDataV28>[
  // --- Wallet -----------------------------------------------------
  SukoonLegacySubScreenDataV28(
    id: 'wallet-send',
    group: SukoonLegacyGroupV28.wallet,
    legacySourceAr: 'محفظة v14–v17',
    titleAr: '٢٬٥٠٠ جنيه لسارة، توصل النهارده ٦:٤٠ مساءً',
    heroAr: 'من حسابك الجاري، والرسوم ٥ جنيه بس — الرصيد بعدها ٤٥٬٧٥٠.',
    heroLabelAr: 'يصل لسارة محمود',
    heroValue: '٢٬٥٠٠ ج.م',
    heroCaptionAr: 'اليوم ٦:٤٠ مساءً، من غير ما تستنى يوم عمل',
    islandAr: 'التحويل لسارة جاهز للتأكيد',
    primaryActionAr: 'تأكيد إرسال ٢٬٥٠٠',
    rows: <SukoonLegacyRowV28>[
      SukoonLegacyRowV28(
        'المستلمة',
        'سارة محمود',
        'آخر تحويل لها ١٬٢٠٠ في فبراير',
      ),
      SukoonLegacyRowV28('الرسوم', '٥ ج.م', 'ثابتة لحد ١٠٬٠٠٠ في التحويلة'),
      SukoonLegacyRowV28('من حساب', 'الجاري ••٤٢١', 'رصيده ٤٨٬٢٥٠ قبل التحويل'),
      SukoonLegacyRowV28('حد اليوم المتبقي', '٧٬٥٠٠ ج.م', 'من حد يومي ١٠٬٠٠٠'),
      SukoonLegacyRowV28(
        'إلغاء مجاني',
        'لحد ٦:٣٠ مساءً',
        'قبل ما يخرج من حسابك',
      ),
    ],
    scoreBefore: 9,
    scoreAfter: 2,
    mainFixAr: 'بلاطات جهات متساوية وزجاج على كروت بقوا مبلغًا بطلًا ودفترًا',
  ),
  SukoonLegacySubScreenDataV28(
    id: 'wallet-earn',
    group: SukoonLegacyGroupV28.wallet,
    legacySourceAr: 'محفظة v15–v17',
    titleAr: 'عائد مارس ١٬٨٤٠ جنيه، يتصرف ١ أبريل',
    heroAr: 'أغلبه من شهادة السنة، والكاش باك ٣٢٠ بس — الأرقام مفصولة.',
    heroLabelAr: 'عائد مارس المستحق',
    heroValue: '١٬٨٤٠ ج.م',
    heroCaptionAr: 'يتصرف في الجاري ١ أبريل ٩ صباحًا',
    islandAr: 'عائد مارس يتصرف ١ أبريل',
    primaryActionAr: 'إعادة استثمار ١٬٨٤٠',
    rows: <SukoonLegacyRowV28>[
      SukoonLegacyRowV28(
        'شهادة سنة',
        '١٬٢٠٠ ج.م',
        'أصلها ٦٠٬٠٠٠، تستحق يناير ٢٠٢٧',
      ),
      SukoonLegacyRowV28(
        'كاش باك مشتريات',
        '٣٢٠ ج.م',
        '٢٪ من مشتريات مارس ١٦٬٠٠٠',
      ),
      SukoonLegacyRowV28('إحالة أحمد', '٣٠٠ ج.م', 'فعّل حسابه ١٢ مارس'),
      SukoonLegacyRowV28('عائد فبراير', '١٬٧٩٥ ج.م', 'اتصرف ١ مارس فعلًا'),
    ],
    scoreBefore: 8,
    scoreAfter: 2,
    mainFixAr: 'بطاقات عائد متساوية بقت سطورًا بمصدر كل مبلغ وموعد صرفه',
  ),
  SukoonLegacySubScreenDataV28(
    id: 'wallet-transactions',
    group: SukoonLegacyGroupV28.wallet,
    legacySourceAr: 'محفظة v14–v20',
    titleAr: '٣٨ حركة في مارس، أكبرها إيجار ٩٬٠٠٠ الخميس',
    heroAr: 'الداخل ٥٢٬٤٠٠ والخارج ٤١٬٩٠٠ — الفرق ١٠٬٥٠٠ لصالحك.',
    heroLabelAr: 'حركات مارس',
    heroValue: '٣٨ حركة',
    heroCaptionAr: 'من ١ لحد ٢٥ مارس، مرتبة باليوم والساعة',
    islandAr: 'الإيجار ٩٬٠٠٠ يتحول الخميس ٩ صباحًا',
    primaryActionAr: 'تصدير كشف مارس',
    rows: <SukoonLegacyRowV28>[
      SukoonLegacyRowV28('راتب مارس', '+٤٥٬٠٠٠ ج.م', 'الثلاثاء ٩:٠٥ صباحًا'),
      SukoonLegacyRowV28('إيجار الشقة', '−٩٬٠٠٠ ج.م', 'مجدول الخميس ٩ صباحًا'),
      SukoonLegacyRowV28('فاتورة كهرباء', '−٨٤٠ ج.م', 'اتدفعت ٢٠ مارس ٨ مساءً'),
      SukoonLegacyRowV28(
        'تحويل لسارة',
        '−١٬٢٠٠ ج.م',
        '١٨ مارس، وصل في ١٠ دقائق',
      ),
      SukoonLegacyRowV28('مشتريات سوق', '−٢٬٣٦٠ ج.م', '٦ عمليات، آخرها السبت'),
    ],
    scoreBefore: 7,
    scoreAfter: 1,
    mainFixAr: 'كروت حركات متطابقة بقت دفترًا بمبالغ جدولية وأوقاتها',
  ),
  SukoonLegacySubScreenDataV28(
    id: 'wallet-asset',
    group: SukoonLegacyGroupV28.wallet,
    legacySourceAr: 'محفظة v15–v17',
    titleAr: '٤٨٬٢٥٠ جنيه متاحة، و٦٠٬٠٠٠ مقفولة ليناير',
    heroAr: 'المتاح هو الجاري ٣١٬٢٥٠ والتوفير ١٧٬٠٠٠ بس — الشهادة مش سيولة.',
    heroLabelAr: 'المتاح للصرف النهارده',
    heroValue: '٤٨٬٢٥٠ ج.م',
    heroCaptionAr: 'منها ٩٬٠٠٠ إيجار الخميس، فيتبقى ٣٩٬٢٥٠',
    islandAr: 'المتاح ٤٨٬٢٥٠ — الإيجار الخميس',
    primaryActionAr: 'نقل ٥٬٠٠٠ للتوفير',
    rows: <SukoonLegacyRowV28>[
      SukoonLegacyRowV28('حساب جاري', '٣١٬٢٥٠ ج.م', 'ينتهي بـ٤٢١، من غير عائد'),
      SukoonLegacyRowV28('حساب توفير', '١٧٬٠٠٠ ج.م', 'عائد شهري ٢١٠ تقريبًا'),
      SukoonLegacyRowV28('شهادة سنة', '٦٠٬٠٠٠ ج.م', 'مقفولة لحد يناير ٢٠٢٧'),
      SukoonLegacyRowV28('حد البطاقة', '٢٠٬٠٠٠ ج.م', 'المستخدم منه ٦٬٤٠٠'),
    ],
    scoreBefore: 9,
    scoreAfter: 2,
    mainFixAr: 'أصول كبلاطات زجاجية متساوية بقت سيولة مفصولة عن المقفول',
  ),
  // --- Agent ------------------------------------------------------
  SukoonLegacySubScreenDataV28(
    id: 'agent-thread',
    group: SukoonLegacyGroupV28.agent,
    legacySourceAr: 'وكيل v14–v16',
    titleAr: '٣ قرارات مستنية ردك، أولها الإيجار الخميس',
    heroAr: 'الوكيل جهّز الـ٣: التحويل والرد والموعد — التأكيد عليك انت.',
    heroLabelAr: 'قرارات مستنية تأكيدك',
    heroValue: '٣ قرارات',
    heroCaptionAr: 'أقرب موعد: تحويل الإيجار الخميس ٩ صباحًا',
    islandAr: '٣ قرارات من الوكيل مستنية ردك',
    primaryActionAr: 'مراجعة القرارات الـ٣',
    rows: <SukoonLegacyRowV28>[
      SukoonLegacyRowV28('تحويل الإيجار', '٩٬٠٠٠ ج.م', 'مجهز للخميس ٩ صباحًا'),
      SukoonLegacyRowV28('رد على سارة', 'مسودة جاهزة', 'عن موعد السبت ٧ مساءً'),
      SukoonLegacyRowV28(
        'اجتماع العميل',
        'الأحد ١١ صباحًا',
        'تعارض واحد مع طبيب الأسنان',
      ),
      SukoonLegacyRowV28(
        'آخر رسالة منك',
        '٩:١٢ صباحًا',
        '«أجّل العروض لبعد ٧»',
      ),
    ],
    scoreBefore: 8,
    scoreAfter: 2,
    mainFixAr: 'فقاعات زجاجية متشابهة بقت قرارات مرقمة بمواعيدها',
  ),
  SukoonLegacySubScreenDataV28(
    id: 'agent-model',
    group: SukoonLegacyGroupV28.agent,
    legacySourceAr: 'وكيل v16–v18',
    titleAr: 'نافذة سياق ١٢٨ ألف رمز، ورد عربي من غير ترجمة وسيطة',
    heroAr: 'النموذج الحالي يقرأ ٣٠ يوم محادثات قبل ما يرد عليك.',
    heroLabelAr: 'نافذة السياق',
    heroValue: '١٢٨ ألف رمز',
    heroCaptionAr: 'تكفي ٣٠ يوم محادثات بمتوسطك الحالي',
    islandAr: 'النموذج جاهز — سياق ١٢٨ ألف رمز',
    primaryActionAr: 'تجربة النموذج بسؤال',
    rows: <SukoonLegacyRowV28>[
      SukoonLegacyRowV28('سرعة الرد', '٤٢ رمز/ثانية', 'قياس آخر ٢٠ ردًا عندك'),
      SukoonLegacyRowV28('استهلاك اليوم', '١٨٬٤٠٠ رمز', 'من حد يومي ١٠٠ ألف'),
      SukoonLegacyRowV28('الذاكرة', '٣٠ يوم', 'تقدر تمسحها من الإعدادات'),
      SukoonLegacyRowV28('اللغات', 'عربي وإنجليزي', 'الرد بلغة سؤالك دايمًا'),
    ],
    scoreBefore: 7,
    scoreAfter: 2,
    mainFixAr: 'شرائح مواصفات متساوية بقت سطورًا بأرقام استخدامك الفعلي',
  ),
  SukoonLegacySubScreenDataV28(
    id: 'agent-history',
    group: SukoonLegacyGroupV28.agent,
    legacySourceAr: 'وكيل v14–v18',
    titleAr: '٢٤ محادثة في أسبوع، ٥ منها عن الإيجار والتحويلات',
    heroAr: 'أطول محادثة كانت تخطيط السفر: ٦٢ رسالة يوم الجمعة.',
    heroLabelAr: 'محادثات آخر ٧ أيام',
    heroValue: '٢٤ محادثة',
    heroCaptionAr: 'من السبت اللي فات لحد النهارده ٩ صباحًا',
    islandAr: 'محادثة السفر ٦٢ رسالة — أكملها؟',
    primaryActionAr: 'بحث في ٢٤ محادثة',
    rows: <SukoonLegacyRowV28>[
      SukoonLegacyRowV28(
        'تخطيط سفر الرياض',
        '٦٢ رسالة',
        'الجمعة، آخرها ١٠:٤٠ مساءً',
      ),
      SukoonLegacyRowV28(
        'الإيجار والتحويلات',
        '٥ محادثات',
        'آخرها النهارده ٩:١٢ صباحًا',
      ),
      SukoonLegacyRowV28(
        'قائمة سوق الأسبوع',
        '١٤ رسالة',
        'الأربعاء، اتحولت لطلب فعلي',
      ),
      SukoonLegacyRowV28('محادثات مؤرشفة', '١١ محادثة', 'أقدم من ٣٠ يوم'),
    ],
    scoreBefore: 8,
    scoreAfter: 2,
    mainFixAr: 'كروت محادثات متطابقة بقت سجلًا بعدد الرسائل وآخر وقت',
  ),
  SukoonLegacySubScreenDataV28(
    id: 'agent-settings',
    group: SukoonLegacyGroupV28.agent,
    legacySourceAr: 'وكيل v13–v16',
    titleAr: 'ذاكرة ٣٠ يوم، وإشعارات بعد ٧ مساءً بس',
    heroAr: 'الوكيل ما يبعتش عروض الصبح — ده قرارك من ١٢ مارس.',
    heroLabelAr: 'مدة ذاكرة الوكيل',
    heroValue: '٣٠ يوم',
    heroCaptionAr: 'بعدها المحادثات بتتأرشف تلقائيًا',
    islandAr: 'إشعارات الوكيل بعد ٧ مساءً بس',
    primaryActionAr: 'حفظ إعدادات الوكيل',
    rows: <SukoonLegacyRowV28>[
      SukoonLegacyRowV28(
        'ساعات الإشعارات',
        '٧–١١ مساءً',
        'العاجل يوصل في أي وقت',
      ),
      SukoonLegacyRowV28('الرد الصوتي', 'مقفل', 'النص بس، من ٥ مارس'),
      SukoonLegacyRowV28(
        'مشاركة البيانات',
        '٠ بايت',
        'المعالجة كلها على جهازك',
      ),
      SukoonLegacyRowV28('مسح الذاكرة', '٢٤ محادثة', 'يتمسح فورًا من غير رجعة'),
    ],
    scoreBefore: 6,
    scoreAfter: 1,
    mainFixAr: 'قائمة إعدادات داخل كرت داخل كرت بقت دفتر حقائق بخط شعري',
  ),
  // --- Kits -------------------------------------------------------
  SukoonLegacySubScreenDataV28(
    id: 'kit-music',
    group: SukoonLegacyGroupV28.kits,
    legacySourceAr: 'موسيقى v15–v22',
    titleAr: '«بيانو الغروب» عند ١:٤٢ من ٣:٥٨، وبعدها مطر على الشباك',
    heroAr: 'قائمة مساء الخميس: ٦ أغاني، ٢٦ دقيقة، من غير تخطي واحد.',
    heroLabelAr: 'موضع التشغيل الحالي',
    heroValue: '١:٤٢',
    heroCaptionAr: 'بيانو الغروب — سارة الحلبي، باقي ٢:١٦',
    islandAr: 'بيانو الغروب ١:٤٢ — باقي ٢:١٦',
    primaryActionAr: 'إكمال القائمة الـ٦',
    rows: <SukoonLegacyRowV28>[
      SukoonLegacyRowV28('بيانو الغروب', '٣:٥٨', 'سارة الحلبي — اتسمعت ١٤ مرة'),
      SukoonLegacyRowV28('مطر على الشباك', '٣:٣٦', 'ليان عمر — اللي جاية'),
      SukoonLegacyRowV28('قهوة الصباح', '٥:١٢', 'فرقة النيل — جاز خفيف'),
      SukoonLegacyRowV28('آخر قطار', '٤:٢٤', 'سارة الحلبي — ليلي'),
      SukoonLegacyRowV28('باقي القائمة', 'أغنيتان', '٩ دقائق لحد آخر القائمة'),
    ],
    scoreBefore: 11,
    scoreAfter: 2,
    mainFixAr: '٦ مربعات تدرج بنفس الأيقونة بقت سطور أغاني بأسماء ومدد',
  ),
  SukoonLegacySubScreenDataV28(
    id: 'kit-health',
    group: SukoonLegacyGroupV28.kits,
    legacySourceAr: 'صحة v15–v17',
    titleAr: '٨٬٤٢٠ خطوة قبل المغرب، وباقي ١٬٥٨٠ لهدفك',
    heroAr: 'نوم امبارح ٦:٥٢ — أقل من هدفك ٧:٣٠ بـ٣٨ دقيقة.',
    heroLabelAr: 'خطوات النهارده',
    heroValue: '٨٬٤٢٠ خطوة',
    heroCaptionAr: 'هدفك ١٠٬٠٠٠، ومشوار ١٥ دقيقة يكفي الباقي',
    islandAr: 'باقي ١٬٥٨٠ خطوة لهدف النهارده',
    primaryActionAr: 'بدء مشوار ١٥ دقيقة',
    rows: <SukoonLegacyRowV28>[
      SukoonLegacyRowV28('نبض الراحة', '٦٨/دقيقة', 'متوسط ٧ أيام ٦٩'),
      SukoonLegacyRowV28('نوم امبارح', '٦:٥٢ ساعة', 'هدفك ٧:٣٠، نمت ١٢:١٠'),
      SukoonLegacyRowV28('الماء', '٥ من ٨ أكواب', 'آخر كوب ٤:٣٠ عصرًا'),
      SukoonLegacyRowV28('الوزن', '٧٤٫٥ كجم', 'آخر قياس الأحد الصبح'),
    ],
    scoreBefore: 8,
    scoreAfter: 2,
    mainFixAr: 'حلقات وبطاقات مقاييس متساوية بقت رقمًا بطلًا ودفتر قياسات',
  ),
  SukoonLegacySubScreenDataV28(
    id: 'kit-travel',
    group: SukoonLegacyGroupV28.kits,
    legacySourceAr: 'سفر v16–v17',
    titleAr: 'القاهرة للرياض الخميس ٩:٣٠، مقعد ١٤A وبوابة ٧',
    heroAr: 'الوصول ١٢:٤٥ ظهرًا بتوقيت الرياض، والحقيبة ٢٣ كجم مشمولة.',
    heroLabelAr: 'إقلاع الخميس',
    heroValue: '٩:٣٠ صباحًا',
    heroCaptionAr: 'من مطار القاهرة، صالة ٣ — كن هناك ٧:٣٠',
    islandAr: 'رحلة الرياض الخميس ٩:٣٠ — بوابة ٧',
    primaryActionAr: 'إنهاء تسجيل الوصول',
    rows: <SukoonLegacyRowV28>[
      SukoonLegacyRowV28('المقعد', '١٤A', 'شباك، جناح الطيارة'),
      SukoonLegacyRowV28('البوابة', '٧', 'صالة ٣، تفتح ٨:٤٥'),
      SukoonLegacyRowV28('الحقيبة', '٢٣ كجم', 'مشمولة في التذكرة'),
      SukoonLegacyRowV28('الوصول', '١٢:٤٥ ظهرًا', 'بتوقيت الرياض، فرق ساعة'),
      SukoonLegacyRowV28(
        'فندق الليلة الأولى',
        'حي العليا',
        'تسجيل دخول من ٢ ظهرًا',
      ),
    ],
    scoreBefore: 7,
    scoreAfter: 2,
    mainFixAr: 'بطاقة رحلة زجاجية وبلاطات متساوية بقت موعد إقلاع ودفترًا',
  ),
  SukoonLegacySubScreenDataV28(
    id: 'kit-food',
    group: SukoonLegacyGroupV28.kits,
    legacySourceAr: 'طعام v16–v17',
    titleAr: 'طلبك يوصل ٧:٢٥ مساءً، والمندوب أحمد على بعد ١٢ دقيقة',
    heroAr: '٣ أصناف بـ٢٨٥ جنيه شامل التوصيل — الدفع عند الاستلام.',
    heroLabelAr: 'موعد الوصول',
    heroValue: '٧:٢٥ مساءً',
    heroCaptionAr: 'اتطلب ٦:٥٠، والمطبخ خلّص ٧:١٠',
    islandAr: 'الطلب يوصل ٧:٢٥ — أحمد في الطريق',
    primaryActionAr: 'تتبع أحمد على الخريطة',
    rows: <SukoonLegacyRowV28>[
      SukoonLegacyRowV28(
        'طاجن بامية باللحمة',
        '١٦٠ ج.م',
        'حار متوسط، زي ما طلبت',
      ),
      SukoonLegacyRowV28('أرز بالشعيرية', '٤٥ ج.م', 'حجم كبير يكفي اتنين'),
      SukoonLegacyRowV28('سلطة بلدي', '٣٥ ج.م', 'من غير بصل'),
      SukoonLegacyRowV28('التوصيل', '٤٥ ج.م', 'المندوب أحمد، ١٢ دقيقة'),
      SukoonLegacyRowV28(
        'الإجمالي عند الاستلام',
        '٢٨٥ ج.م',
        'كاش أو بطاقة عند الباب',
      ),
    ],
    scoreBefore: 8,
    scoreAfter: 2,
    mainFixAr: 'صور أطباق وبطاقات متساوية بقت موعد وصول وسطور أصناف بأسعارها',
  ),
];

/// Lookup and totals over [sukoonLegacySubScreensV28].
abstract final class SukoonLegacySubScreensV28 {
  static List<SukoonLegacySubScreenDataV28> get all =>
      sukoonLegacySubScreensV28;

  static SukoonLegacySubScreenDataV28? byId(String id) {
    for (final SukoonLegacySubScreenDataV28 s in sukoonLegacySubScreensV28) {
      if (s.id == id) return s;
    }
    return null;
  }

  static List<SukoonLegacySubScreenDataV28> byGroup(
    SukoonLegacyGroupV28 group,
  ) => <SukoonLegacySubScreenDataV28>[
    for (final SukoonLegacySubScreenDataV28 s in sukoonLegacySubScreensV28)
      if (s.group == group) s,
  ];

  /// Folio numeral for the index/header, e.g. `03` for the third screen.
  static String folioOf(SukoonLegacySubScreenDataV28 screen) =>
      '${sukoonLegacySubScreensV28.indexOf(screen) + 1}'.padLeft(2, '0');

  static int get totalBefore => sukoonLegacySubScreensV28.fold<int>(
    0,
    (int sum, SukoonLegacySubScreenDataV28 s) => sum + s.scoreBefore,
  );

  static int get totalAfter => sukoonLegacySubScreensV28.fold<int>(
    0,
    (int sum, SukoonLegacySubScreenDataV28 s) => sum + s.scoreAfter,
  );

  /// Ship gate for the whole set: every screen after ≤ 5.
  static bool get allPassShipGate => sukoonLegacySubScreensV28.every(
    (SukoonLegacySubScreenDataV28 s) => s.scoreAfter <= 5,
  );
}

// ---------------------------------------------------------------------------
// Widgets — shared by the sub-screens, the index, and the dark archive.
// Solid surfaces; the island pill is the only functional-glass element.
// ---------------------------------------------------------------------------

/// The black island pill: one specific line, seed mark, solid near-black
/// ground. This is functional glass territory (island), so it is the
/// one element allowed to sit over content; everything else is solid.
/// Set at 92% measure, start-aligned — never a centred banner.
/// v40: widened from 72% and allowed two lines so long Arabic
/// island lines wrap instead of clipping to an ellipsis; short
/// lines render exactly as before (same minHeight, petal, seed).
class SukoonIslandPillV28 extends StatelessWidget {
  const SukoonIslandPillV28({
    super.key,
    required this.textAr,
    this.palette = SukoonV28Palette.light,
  });

  final String textAr;
  final SukoonV28Palette palette;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: 0.92,
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 10),
        decoration: BoxDecoration(
          color: palette.island,
          borderRadius: _petal(24),
        ),
        child: Row(
          children: <Widget>[
            SukoonSeedMarkV26(size: 8, color: palette.seed),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                textAr,
                maxLines: 2,
                softWrap: true,
                overflow: TextOverflow.ellipsis,
                style: SukoonTypeScaleV26.caption(palette.onIsland)
                    .copyWith(height: 1.8, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Asymmetric editorial header on the v28 palette: seed + eyebrow +
/// hairline rule + oversized folio at the far edge, headline
/// start-aligned, lede at 82% measure with body line-height 1.8.
/// (v26's header, re-grounded on the calibrated palette so the dark
/// archive's contrast numbers describe what is actually painted.)
class SukoonEditorialHeaderV28 extends StatelessWidget {
  const SukoonEditorialHeaderV28({
    super.key,
    required this.eyebrow,
    required this.title,
    this.lede,
    this.numeral,
    this.palette = SukoonV28Palette.light,
  });

  final String eyebrow;
  final String title;
  final String? lede;
  final String? numeral;
  final SukoonV28Palette palette;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            SukoonSeedMarkV26(size: 8, color: palette.seed),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                eyebrow,
                style: SukoonTypeScaleV26.eyebrow(palette.accent),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: Container(height: 1, color: palette.hairline)),
            if (numeral != null) ...<Widget>[
              const SizedBox(width: 12),
              Text(
                numeral!,
                style: SukoonTypeScaleV26.display(palette.accent)
                    .copyWith(fontSize: 34, height: 1),
              ),
            ],
          ],
        ),
        const SizedBox(height: 12),
        Text(title, style: SukoonTypeScaleV26.headline(palette.ink)),
        if (lede != null) ...<Widget>[
          const SizedBox(height: 8),
          FractionallySizedBox(
            widthFactor: 0.82,
            alignment: AlignmentDirectional.centerStart,
            child: Text(lede!, style: SukoonTypeScaleV26.body(palette.muted)),
          ),
        ],
      ],
    );
  }
}

/// The one hero tile: solid surface tone, hairline, petal corner, seed
/// micro-mark beside the label, figure at display size. A screen gets
/// exactly one of these — that is the point.
class SukoonHeroTileV28 extends StatelessWidget {
  const SukoonHeroTileV28({
    super.key,
    required this.label,
    required this.value,
    this.caption,
    this.palette = SukoonV28Palette.light,
    this.onTap,
  });

  final String label;

  /// The specific figure, e.g. «٢٬٥٠٠ ج.م».
  final String value;
  final String? caption;
  final SukoonV28Palette palette;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Widget tile = Container(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 16, 16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: _petal(30),
        border: Border.all(color: palette.hairline),
        // No shadow, no gradient: depth is tone + hairline.
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              SukoonSeedMarkV26(size: 7, color: palette.seed),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  label,
                  style: SukoonTypeScaleV26.eyebrow(palette.accent),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(value, style: SukoonTypeScaleV26.display(palette.ink)),
          if (caption != null) ...<Widget>[
            const SizedBox(height: 4),
            Text(caption!, style: SukoonTypeScaleV26.body(palette.muted)),
          ],
        ],
      ),
    );
    if (onTap == null) return tile;
    return Semantics(
      button: true,
      label: '$label $value',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: tile,
      ),
    );
  }
}

/// A ledger row on the v28 palette: folio index in sage, label + note
/// (note at line-height 1.8), tabular value at the far edge, hairline
/// underneath. With [onTap] the whole row is one ≥ 48px tap target.
class SukoonLedgerRowV28 extends StatelessWidget {
  const SukoonLedgerRowV28({
    super.key,
    required this.index,
    required this.label,
    required this.value,
    this.note,
    this.palette = SukoonV28Palette.light,
    this.showHairline = true,
    this.onTap,
  });

  final String index;
  final String label;
  final String value;
  final String? note;
  final SukoonV28Palette palette;
  final bool showHairline;
  final VoidCallback? onTap;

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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 32,
            child: Text(
              index,
              style: SukoonTypeScaleV26.caption(palette.accent)
                  .copyWith(height: 1.8, fontWeight: FontWeight.w800),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  style: SukoonTypeScaleV26.title(palette.ink)
                      .copyWith(fontSize: 16),
                ),
                if (note != null)
                  Text(
                    note!,
                    style: SukoonTypeScaleV26.caption(palette.muted)
                        .copyWith(height: 1.8),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: SukoonTypeScaleV26.ledgerValue(palette.ink)
                  .copyWith(fontSize: 16),
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return row;
    return Semantics(
      button: true,
      label: '$label $value',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: row,
      ),
    );
  }
}

/// The one primary action: sage fill, petal corner, set at 78% measure
/// start-aligned so the screen's asymmetry survives to the last block.
/// Height 56 — comfortably over the 44px tap gate.
class SukoonPrimaryActionV28 extends StatelessWidget {
  const SukoonPrimaryActionV28({
    super.key,
    required this.labelAr,
    this.palette = SukoonV28Palette.light,
    this.onTap,
  });

  final String labelAr;
  final SukoonV28Palette palette;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: 0.78,
      alignment: AlignmentDirectional.centerStart,
      child: Semantics(
        button: true,
        enabled: onTap != null,
        label: labelAr,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 12),
            decoration: BoxDecoration(
              color: palette.buttonBackground,
              borderRadius: _petal(20),
            ),
            child: Row(
              children: <Widget>[
                SukoonSeedMarkV26(size: 8, color: palette.seed),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    labelAr,
                    style: SukoonTypeScaleV26.title(palette.buttonForeground)
                        .copyWith(fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One recomposed legacy sub-screen, light or dark.
///
/// Composition (same discipline every time, content never the same):
/// island pill with the screen's one live fact, editorial header with
/// folio, one hero tile carrying the specific figure, ledger rows,
/// the primary action off-centre, and the before/after audit line.
/// The background is painted solid so the dark variant is a real dark
/// screen, not dark text hoping the host painted something.
class SukoonLegacySubScreenV28 extends StatelessWidget {
  const SukoonLegacySubScreenV28({
    super.key,
    required this.data,
    this.dark = false,
    this.onPrimaryAction,
  });

  final SukoonLegacySubScreenDataV28 data;
  final bool dark;
  final VoidCallback? onPrimaryAction;

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette palette = SukoonV28Palette.of(dark);
    return ColoredBox(
      color: palette.background,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
          children: <Widget>[
            SukoonIslandPillV28(textAr: data.islandAr, palette: palette),
            const SizedBox(height: 24),
            SukoonEditorialHeaderV28(
              eyebrow: data.eyebrowAr,
              title: data.titleAr,
              lede: data.heroAr,
              numeral: SukoonLegacySubScreensV28.folioOf(data),
              palette: palette,
            ),
            const SizedBox(height: 24),
            SukoonHeroTileV28(
              label: data.heroLabelAr,
              value: data.heroValue,
              caption: data.heroCaptionAr,
              palette: palette,
            ),
            const SizedBox(height: 28),
            Row(
              children: <Widget>[
                Text('الدفتر', style: SukoonTypeScaleV26.title(palette.ink)),
                const SizedBox(width: 12),
                Expanded(child: Container(height: 1, color: palette.hairline)),
                const SizedBox(width: 12),
                Text(
                  '${data.rows.length} سطور',
                  style: SukoonTypeScaleV26.caption(palette.muted)
                      .copyWith(height: 1.8),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (int i = 0; i < data.rows.length; i++)
              SukoonLedgerRowV28(
                index: '${i + 1}'.padLeft(2, '0'),
                label: data.rows[i].label,
                value: data.rows[i].value,
                note: data.rows[i].note,
                palette: palette,
              ),
            const SizedBox(height: 20),
            SukoonPrimaryActionV28(
              labelAr: data.primaryActionAr,
              palette: palette,
              onTap: onPrimaryAction,
            ),
            const SizedBox(height: 28),
            SukoonLedgerRowV28(
              index: '00',
              label: 'درجة السلوب قبل / بعد',
              value: '${data.scoreBefore} ← ${data.scoreAfter} /30',
              note: data.mainFixAr,
              palette: palette,
              showHairline: false,
            ),
          ],
        ),
      ),
    );
  }
}

/// Index of the twelve recomposed sub-screens, grouped wallet / agent /
/// kits. Hero is the set's total audit movement; every row carries its
/// screen's hero figure and before/after score, so the index itself
/// says facts instead of naming categories.
class SukoonLegacySubIndexV28 extends StatelessWidget {
  const SukoonLegacySubIndexV28({super.key, this.dark = false, this.onOpen});

  final bool dark;

  /// Called with the tapped screen's data. Null = read-only index.
  final ValueChanged<SukoonLegacySubScreenDataV28>? onOpen;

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
                  '١٢ شاشة فرعية اتعاد تكوينها — الدرجة '
                  '${SukoonLegacySubScreensV28.totalBefore} ← '
                  '${SukoonLegacySubScreensV28.totalAfter}',
              palette: palette,
            ),
            const SizedBox(height: 24),
            SukoonEditorialHeaderV28(
              eyebrow: 'سكون · الإصدار ٢٨ · شاشات فرعية قديمة',
              title: 'المحفظة والوكيل والكيتس، من غير قالب الكروت المتساوية',
              lede:
                  'كل شاشة بطلها رقم محدد وسطورها دفتر — '
                  'اضغط أي سطر تشوفها بعد إعادة التكوين.',
              numeral: '12',
              palette: palette,
            ),
            const SizedBox(height: 24),
            SukoonHeroTileV28(
              label: 'مجموع درجات السلوب قبل / بعد',
              value:
                  '${SukoonLegacySubScreensV28.totalBefore} ← '
                  '${SukoonLegacySubScreensV28.totalAfter}',
              caption:
                  'من ${sukoonLegacySubScreensV28.length * 30} — '
                  'وكل شاشة بعد الإصلاح ٥ أو أقل من ٣٠',
              palette: palette,
            ),
            for (final SukoonLegacyGroupV28 group
                in SukoonLegacyGroupV28.values) ...<Widget>[
              const SizedBox(height: 28),
              Row(
                children: <Widget>[
                  Text(
                    group.labelAr,
                    style: SukoonTypeScaleV26.title(palette.ink),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(height: 1, color: palette.hairline),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      group.noteAr,
                      textAlign: TextAlign.end,
                      style: SukoonTypeScaleV26.caption(palette.muted)
                          .copyWith(height: 1.8),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              for (final SukoonLegacySubScreenDataV28 screen
                  in SukoonLegacySubScreensV28.byGroup(group))
                SukoonLedgerRowV28(
                  index: SukoonLegacySubScreensV28.folioOf(screen),
                  label: screen.titleAr,
                  value: '${screen.scoreBefore} ← ${screen.scoreAfter} /30',
                  note: '${screen.legacySourceAr} · ${screen.heroValue}',
                  palette: palette,
                  onTap: onOpen == null ? null : () => onOpen!(screen),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
