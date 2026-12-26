// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v36 (part C, staged) — legacy lockscreen + wallet,
/// recomposed as editorial ledgers.
///
/// Why these four screens, measured not guessed. On the v35 ledger
/// (`tool/slop_kit_scores.py`, latest measured run v35 vs v34,
/// 290 files, 166 unmapped) the worst *unmapped* file in the whole
/// set is the old lockscreen, and the worst *finance* files are the
/// old wallets:
///
///   55.776  34-lockscreen.png        unmapped  (worst of 166)
///   45.822  101-signature-wallet.png finance   (worst of 16)
///   23.088  41-wallet-dark.png       finance
///   13.040  133-wallet-v2.png        finance
///
/// Severity is `slop_report.severity` from the history ledger
/// (higher = worse; ship gate ≤ 5). The lockscreen's findings were
/// 5 accent hue buckets, mean saturation 0.46, gradient variance
/// 0.66, 39% saturated pixels on dark (glow field) and 11%
/// whitespace. The signature wallet: 5 hue buckets, saturation
/// 0.46, gradient variance 1.00, 20% saturated pixels. That is the
/// pre-identity era talking — saturated gradient fields, not the
/// calm solid ledger the library ships now.
///
/// Recomposition, same discipline as v28: one hero figure with a
/// specific number in it, ledger rows instead of card stacks, one
/// primary action set off-centre, solid surfaces, one sage accent,
/// the gold seed as a micro-accent shape only, no glow, no blobs,
/// no gradient headline, no emoji as icons, Arabic RTL first,
/// body line-height 1.8, no letter-spacing on Arabic. Glass is
/// functional only — the black island pill; a lockscreen does not
/// get decorative glass just because it is a lockscreen.
///
/// How the averages actually move (see NOTES.md + the Python
/// projection beside this file): the unmapped bucket is
/// 166 files summing 1161.948, mean 7.000. Re-rendering
/// `34-lockscreen.png` *under the same basename* at a realistic
/// recomposed severity of ~1.0 (recent recompositions measure
/// 0.876–1.433) drops that mean to 6.670 (−0.330). Adding a new
/// screenshot while keeping the old one only reaches 6.964 —
/// the old file is the problem, so it must be replaced or retired
/// from the measured set, never merely joined. Finance is
/// 16 files summing 140.459, mean 8.779; replacing the three old
/// wallets at ~1.0 each drops it to 3.844 (−4.934). One lockscreen
/// does not fix unmapped on its own: replacing the top 7 unmapped
/// files at ~1.0 is what brings that mean under the 5.0 gate
/// (4.991); top 12 → 3.976, top 20 → 2.878. This file is step one
/// of that queue, not a claim that the bucket is clean.
///
/// Merge note for the coordinator: drop this file at
/// `lib/src/sukoon/v36/sukoon_legacy_v36.dart`. The relative
/// imports below assume exactly that home. Re-render the four
/// legacy basenames from [SukoonLegacyLedgerScreenV36] (light for
/// 133, dark for 34/41/101) so the next measured run replaces
/// their scores instead of adding neighbours.
library;

import 'package:flutter/widgets.dart';

import '../v26/sukoon_anti_slop_v26.dart';
import '../v28/sukoon_legacy_subscreens_v28.dart';

/// Version stamp for v36 legacy recompositions.
const String sukoonLegacyV36Version = '36.0.0';

/// Solid identity colours. Sage is the one accent; gold is the
/// seed micro-mark and never carries text or a competing fill.
/// There is deliberately no glow colour, gradient stop, or blur
/// token in this file.
abstract final class SukoonLegacyV36Colors {
  /// Calm solid page ground (light).
  static const Color background = Color(0xFFF3EFE3);

  /// Calm solid page ground (dark) — matte, not a glow field.
  static const Color backgroundDark = Color(0xFF0E1712);

  /// The one sage accent (light ground).
  static const Color sage = Color(0xFF33513D);

  /// Sage lifted to a tint so accent text clears 4.5:1 on dark.
  static const Color sageOnDark = Color(0xFF9DB8A4);

  /// Gold seed. Shape only, ≤ 8px, never text.
  static const Color goldSeed = Color(0xFFC9A86A);
}

/// The two legacy families recomposed here.
enum SukoonLegacyFamilyV36 { lockscreen, wallet }

extension SukoonLegacyFamilyV36X on SukoonLegacyFamilyV36 {
  String get labelAr => switch (this) {
    SukoonLegacyFamilyV36.lockscreen => 'شاشة القفل',
    SukoonLegacyFamilyV36.wallet => 'المحفظة',
  };
}

/// One ledger row: a fact, its value, and the specific note (a
/// time, a name, a threshold) that makes it true for this screen.
@immutable
class SukoonLegacyRowV36 {
  const SukoonLegacyRowV36(this.label, this.value, this.note);

  final String label;
  final String value;
  final String note;
}

/// A legacy lockscreen/wallet screen recomposed to the anti-slop
/// rules, carrying its measured legacy severity so the before/
/// after story is data, not prose.
@immutable
class SukoonLegacyScreenDataV36 {
  const SukoonLegacyScreenDataV36({
    required this.id,
    required this.family,
    required this.legacyFile,
    required this.bucket,
    required this.legacySeverity,
    required this.dark,
    required this.titleAr,
    required this.ledeAr,
    required this.heroLabelAr,
    required this.heroValue,
    required this.heroCaptionAr,
    required this.islandAr,
    required this.primaryActionAr,
    required this.rows,
    required this.mainFixAr,
  });

  /// Stable id, e.g. `lockscreen-legacy`.
  final String id;
  final SukoonLegacyFamilyV36 family;

  /// The screenshot basename this recomposition replaces, e.g.
  /// `34-lockscreen.png`. Same basename on re-render — that is
  /// what moves the bucket mean (see library doc).
  final String legacyFile;

  /// `slop_kit_scores.py` bucket of [legacyFile] on v35:
  /// `unmapped` for the lockscreen (no lock keyword in the kit
  /// table), `finance` for the wallets (wallet token).
  final String bucket;

  /// Measured v35 severity of [legacyFile] (higher = worse,
  /// ship gate ≤ 5). Not the /30 audit total — do not mix them.
  final double legacySeverity;

  /// Render dark (34/41/101 were dark screens; 133 stays dark
  /// too — its finding was saturation 0.40 on dark).
  final bool dark;

  /// Headline with a fact in it, never a greeting.
  final String titleAr;

  /// One specific lede sentence: a number, a name, or a time.
  final String ledeAr;
  final String heroLabelAr;

  /// The one hero figure. Always carries a digit.
  final String heroValue;
  final String heroCaptionAr;

  /// The single line the black island pill carries.
  final String islandAr;

  /// The one primary action, labelled with its object/amount.
  final String primaryActionAr;

  /// Ledger rows (facts), 4–5 per screen. Never equal cards.
  final List<SukoonLegacyRowV36> rows;

  /// The single biggest fix, in Arabic, for the audit line.
  final String mainFixAr;

  String get eyebrowAr => '${family.labelAr} · إعادة تكوين $legacyFile';

  /// Every visible string, for copy audits (emoji / vague copy).
  List<String> get copyLines => <String>[
    eyebrowAr,
    titleAr,
    ledeAr,
    heroLabelAr,
    heroValue,
    heroCaptionAr,
    islandAr,
    primaryActionAr,
    mainFixAr,
    for (final SukoonLegacyRowV36 r in rows) ...<String>[
      r.label,
      r.value,
      r.note,
    ],
  ];

  /// This screen as layout numbers + copy for
  /// `SukoonSlopAudit.check`: solid ground (zero gradients, zero
  /// shadows, zero decorative glass — the island pill is the one
  /// functional-glass surface), one accent (sage; gold seed is
  /// the exempt micro-accent), varied 4px-grid spacing, one hero
  /// tile with no equal siblings, two radii, full type scale,
  /// nothing centred, flat nesting, line-height 1.8, tap
  /// targets ≥ 48, no Arabic letter-spacing.
  SukoonSlopAuditInput get auditInput => SukoonSlopAuditInput(
    copyLines: copyLines,
    spacings: const <double>[20, 24, 12, 28, 8, 20],
    cardHeights: const <double>[152],
    radii: const <double>[30, 20],
    typeSizes: SukoonTypeScaleV26.sizes,
    centeredBlocks: 0,
    totalBlocks: 6,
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

  /// Severity this screen is expected to measure after the
  /// recomposition, if rendered as specified. Anchored on recent
  /// measured recompositions (228-wallet-send-recomposed 0.876,
  /// 252-finance-kit 0.910, 162-lock-wallpaper 1.433), rounded
  /// up to 1.0 — a projection, re-measured on the next run,
  /// never recorded as a measurement.
  double get projectedSeverity => 1.0;

  /// How much severity this one replacement removes from its
  /// bucket sum at [projectedSeverity].
  double get projectedSumDrop => legacySeverity - projectedSeverity;
}

/// The four recomposed legacy screens, worst first. Order is the
/// index order (folio 01–04).
const List<SukoonLegacyScreenDataV36>
sukoonLegacyScreensV36 = <SukoonLegacyScreenDataV36>[
  // --- Lockscreen: worst unmapped file of 166 -----------------
  SukoonLegacyScreenDataV36(
    id: 'lockscreen-legacy',
    family: SukoonLegacyFamilyV36.lockscreen,
    legacyFile: '34-lockscreen.png',
    bucket: 'unmapped',
    legacySeverity: 55.776,
    dark: true,
    titleAr: 'الخميس ٢٦ ديسمبر، وأول موعد ٩:٣٠ مع العميل',
    ledeAr: '٣ إشعارات بس من امبارح ١١ مساءً — الباقي مستني لبعد ٧.',
    heroLabelAr: 'الوقت دلوقتي',
    heroValue: '٦:٤٠ صباحًا',
    heroCaptionAr: 'المنبه الجاي ٧:١٥، والبطارية ٨٢٪ لحد بكره',
    islandAr: 'اجتماع العميل ٩:٣٠ — بوابة ٧، مقعد ١٤A',
    primaryActionAr: 'فتح بالبصمة',
    rows: <SukoonLegacyRowV36>[
      SukoonLegacyRowV36(
        'سارة محمود',
        'رسالتان',
        'آخرها ٦:١٢ عن موعد السبت ٧ مساءً',
      ),
      SukoonLegacyRowV36(
        'تحويل الإيجار',
        '٩٬٠٠٠ ج.م',
        'مجدول الخميس ٩ صباحًا، قابل للإلغاء لحد ٨:٣٠',
      ),
      SukoonLegacyRowV36(
        'الطقس في القاهرة',
        '١٨ درجة',
        'صافي لحد الظهر، رياح ١٢ كم/ساعة',
      ),
      SukoonLegacyRowV36(
        'وضع التركيز',
        'لحد ٧ مساءً',
        'العاجل بس هو اللي يعدي',
      ),
    ],
    mainFixAr: 'خلفية متوهجة مشبعة و٥ ألوان بقت أرضية صلبة داكنة ووقتًا بطلًا ودفتر إشعارات',
  ),
  // --- Wallet: worst finance file of 16 -----------------------
  SukoonLegacyScreenDataV36(
    id: 'wallet-signature-legacy',
    family: SukoonLegacyFamilyV36.wallet,
    legacyFile: '101-signature-wallet.png',
    bucket: 'finance',
    legacySeverity: 45.822,
    dark: true,
    titleAr: '٤٨٬٢٥٠ جنيه متاحة، و٩٬٠٠٠ منها إيجار الخميس',
    ledeAr: 'الجاري ٣١٬٢٥٠ والتوفير ١٧٬٠٠٠ — الشهادة ٦٠٬٠٠٠ مقفولة ليناير.',
    heroLabelAr: 'المتاح للصرف النهارده',
    heroValue: '٤٨٬٢٥٠ ج.م',
    heroCaptionAr: 'بعد إيجار الخميس يتبقى ٣٩٬٢٥٠ لحد آخر الشهر',
    islandAr: 'الإيجار ٩٬٠٠٠ يتحول الخميس ٩ صباحًا',
    primaryActionAr: 'تحويل ٢٬٥٠٠ لسارة',
    rows: <SukoonLegacyRowV36>[
      SukoonLegacyRowV36('حساب جاري', '٣١٬٢٥٠ ج.م', 'ينتهي بـ٤٢١، من غير عائد'),
      SukoonLegacyRowV36('حساب توفير', '١٧٬٠٠٠ ج.م', 'عائد شهري ٢١٠ تقريبًا'),
      SukoonLegacyRowV36(
        'شهادة سنة',
        '٦٠٬٠٠٠ ج.م',
        'مقفولة لحد يناير ٢٠٢٧، عائدها ١٬٢٠٠ شهريًا',
      ),
      SukoonLegacyRowV36(
        'عائد مارس المستحق',
        '١٬٨٤٠ ج.م',
        'يتصرف ١ أبريل ٩ صباحًا',
      ),
      SukoonLegacyRowV36('حد البطاقة', '٢٠٬٠٠٠ ج.م', 'المستخدم منه ٦٬٤٠٠'),
    ],
    mainFixAr:
        'حقل تدرج مشبع بـ٥ ألوان بقى رصيدًا بطلًا على أرضية صلبة وسطور حسابات',
  ),
  SukoonLegacyScreenDataV36(
    id: 'wallet-dark-legacy',
    family: SukoonLegacyFamilyV36.wallet,
    legacyFile: '41-wallet-dark.png',
    bucket: 'finance',
    legacySeverity: 23.088,
    dark: true,
    titleAr: '٣٨ حركة في مارس، أكبرها إيجار ٩٬٠٠٠ الخميس',
    ledeAr: 'الداخل ٥٢٬٤٠٠ والخارج ٤١٬٩٠٠ — الفرق ١٠٬٥٠٠ لصالحك.',
    heroLabelAr: 'حركات مارس',
    heroValue: '٣٨ حركة',
    heroCaptionAr: 'من ١ لحد ٢٥ مارس، مرتبة باليوم والساعة',
    islandAr: 'راتب مارس ٤٥٬٠٠٠ وصل الثلاثاء ٩:٠٥',
    primaryActionAr: 'تصدير كشف مارس',
    rows: <SukoonLegacyRowV36>[
      SukoonLegacyRowV36('راتب مارس', '+٤٥٬٠٠٠ ج.م', 'الثلاثاء ٩:٠٥ صباحًا'),
      SukoonLegacyRowV36('إيجار الشقة', '−٩٬٠٠٠ ج.م', 'مجدول الخميس ٩ صباحًا'),
      SukoonLegacyRowV36('فاتورة كهرباء', '−٨٤٠ ج.م', 'اتدفعت ٢٠ مارس ٨ مساءً'),
      SukoonLegacyRowV36(
        'تحويل لسارة محمود',
        '−١٬٢٠٠ ج.م',
        '١٨ مارس، وصل في ١٠ دقائق',
      ),
      SukoonLegacyRowV36('مشتريات سوق', '−٢٬٣٦٠ ج.م', '٦ عمليات، آخرها السبت'),
    ],
    mainFixAr: 'تدرج داكن بـ٤ ألوان بقى دفتر حركات بمبالغ جدولية وأوقاتها',
  ),
  SukoonLegacyScreenDataV36(
    id: 'wallet-v2-legacy',
    family: SukoonLegacyFamilyV36.wallet,
    legacyFile: '133-wallet-v2.png',
    bucket: 'finance',
    legacySeverity: 13.040,
    dark: true,
    titleAr: 'حد اليوم المتبقي ٧٬٥٠٠ من ١٠٬٠٠٠',
    ledeAr: 'حوّلت ٢٬٥٠٠ لسارة النهارده ٦:٤٠ مساءً، والرسوم كانت ٥ بس.',
    heroLabelAr: 'المتبقي من حد التحويل اليومي',
    heroValue: '٧٬٥٠٠ ج.م',
    heroCaptionAr: 'الحد بيتجدد بكره ١٢ منتصف الليل',
    islandAr: 'تحويل سارة ٢٬٥٠٠ وصل ٦:٥٠ مساءً',
    primaryActionAr: 'تحويل جديد لحد ٧٬٥٠٠',
    rows: <SukoonLegacyRowV36>[
      SukoonLegacyRowV36(
        'سارة محمود',
        '٢٬٥٠٠ ج.م',
        'النهارده ٦:٤٠ مساءً، رسوم ٥',
      ),
      SukoonLegacyRowV36(
        'أحمد سامي',
        '١٬٠٠٠ ج.م',
        'امبارح ٨ مساءً، من غير رسوم',
      ),
      SukoonLegacyRowV36('شحن رصيد', '٢٠٠ ج.م', 'السبت ١٠ صباحًا، لرقمك انت'),
      SukoonLegacyRowV36(
        'حد الشهر المتبقي',
        '٦٢٬٠٠٠ ج.م',
        'من حد شهري ١٠٠٬٠٠٠',
      ),
    ],
    mainFixAr: 'تشبع لوني عالٍ على الداكن بقى حدًا يوميًا بطلًا وسطور تحويلات',
  ),
];

/// Bucket arithmetic for the v35 measured run, so the projection
/// is checkable in code. Constants are the v35 ledger values
/// (`slop_kit_scores.py --json`); the Python twin beside this
/// file recomputes them from the history instead of trusting
/// these literals.
abstract final class SukoonLegacySlopProjectionV36 {
  /// Unmapped bucket on v35: 166 files, mean 7.000.
  static const int unmappedFiles = 166;
  static const double unmappedSum = 1161.948;

  /// Finance bucket on v35: 16 files, mean 8.779.
  static const int financeFiles = 16;
  static const double financeSum = 140.459;

  static double get unmappedMean => unmappedSum / unmappedFiles;
  static double get financeMean => financeSum / financeFiles;

  /// Mean of [bucket] after replacing every staged screen in it
  /// (same basenames, same file count) at [targetSeverity] each.
  /// This is the only honest way the mean drops: adding new
  /// files while keeping the legacy ones barely moves it, and
  /// reclassifying a file only moves the problem to another
  /// bucket without lowering any total.
  static double projectedMean(String bucket, {double targetSeverity = 1.0}) {
    final List<SukoonLegacyScreenDataV36> staged = sukoonLegacyScreensV36
        .where((SukoonLegacyScreenDataV36 s) => s.bucket == bucket)
        .toList();
    final double sum = bucket == 'unmapped' ? unmappedSum : financeSum;
    final int files = bucket == 'unmapped' ? unmappedFiles : financeFiles;
    final double drop = staged.fold<double>(
      0,
      (double a, SukoonLegacyScreenDataV36 s) =>
          a + (s.legacySeverity - targetSeverity),
    );
    return (sum - drop) / files;
  }

  /// Unmapped mean after only the lockscreen replacement:
  /// 7.000 → 6.670 at target 1.0 (−0.330). Necessary, nowhere
  /// near sufficient — the top-7 queue in NOTES.md is the path
  /// under the 5.0 gate.
  static double get unmappedMeanAfterLockscreen => projectedMean('unmapped');

  /// Finance mean after the three wallet replacements:
  /// 8.779 → 3.844 at target 1.0 (−4.934), under the gate.
  static double get financeMeanAfterWallets => projectedMean('finance');

  static SukoonLegacyScreenDataV36? byId(String id) {
    for (final SukoonLegacyScreenDataV36 s in sukoonLegacyScreensV36) {
      if (s.id == id) return s;
    }
    return null;
  }

  /// Ship gate for the staged set: every legacy severity is over
  /// the 5.0 gate (that is why it is staged) and every projected
  /// severity is under it.
  static bool get allStagedOverGateAndProjectedUnder =>
      sukoonLegacyScreensV36.every(
        (SukoonLegacyScreenDataV36 s) =>
            s.legacySeverity > 5.0 && s.projectedSeverity <= 5.0,
      );
}

/// One recomposed legacy screen: island pill with the screen's
/// one live fact, editorial header with folio, one hero tile,
/// ledger rows, the primary action off-centre, and the measured
/// before → projected audit line. Solid ground painted by the
/// widget itself, so the dark variant is a real dark screen —
/// matte sage-tinted dark, no glow field behind the clock.
class SukoonLegacyLedgerScreenV36 extends StatelessWidget {
  const SukoonLegacyLedgerScreenV36({
    super.key,
    required this.data,
    this.onPrimaryAction,
  });

  final SukoonLegacyScreenDataV36 data;
  final VoidCallback? onPrimaryAction;

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette palette = SukoonV28Palette.of(data.dark);
    final int folio = sukoonLegacyScreensV36.indexOf(data) + 1;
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
              lede: data.ledeAr,
              numeral: '$folio'.padLeft(2, '0'),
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
              label: 'درجة السلوب المقاسة قبل / المتوقعة بعد',
              value:
                  '${data.legacySeverity.toStringAsFixed(1)} ← '
                  '${data.projectedSeverity.toStringAsFixed(1)}',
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
