// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v29 (part A) — the remaining legacy sub-screens,
/// recomposed anti-slop.
///
/// v27 rebuilt every legacy *hub* as an editorial ledger; v28 then
/// recomposed twelve sub-screens under those hubs (wallet, agent,
/// kits). What was still carrying its era's composition in
/// demo-reachable screens was the everyday plumbing: settings
/// (general / notifications / privacy / appearance), profile
/// (overview / edit / activity), search (home / results / filters)
/// and the store (home / product / cart / checkout) — switch rows
/// stacked in cards inside cards, equal avatar tiles, pill clouds,
/// identical product squares, a centred cart total over a full-width
/// button. Only their letter-spacing and line-height had been fixed.
///
/// This file closes that gap for those fourteen screens. Each one is
/// data first ([SukoonRemainingSubScreenDataV29]): one hero figure
/// with a specific number in it, ledger rows instead of card stacks,
/// a single primary action set off-centre, and its 15-item audit
/// score before (visual audit of the legacy pattern) and after (this
/// recomposition). Every "after" score is at or under the ≤ 5 ship
/// gate, and [SukoonRemainingSubScreenDataV29.auditInput] lets
/// `SukoonSlopAudit.check` re-verify the recomposed layout in code.
///
/// Nothing here re-invents v28: the palette, island pill, editorial
/// header, hero tile, ledger row and primary action are v28's
/// exported widgets, reused as-is. This file adds only the data, the
/// grouping, and the two composed screens (one sub-screen, one index)
/// built from those parts.
///
/// Identity, unchanged: calm solid surfaces; glass is functional only
/// (the black island pill here — dock/sheets/media belong to the
/// host); one sage accent with the gold seed as a micro-accent shape,
/// never a competing colour; no glow, no blobs, no gradient
/// headlines, no emoji as icons, no cards in cards; Arabic RTL first,
/// body line-height 1.8, and no letter-spacing on Arabic anywhere.
library;

import 'package:flutter/widgets.dart';

import '../v26/sukoon_anti_slop_v26.dart';
import '../v28/sukoon_legacy_subscreens_v28.dart';

/// Version stamp for v29 remaining sub-screens.
const String sukoonRemainingSubScreensV29Version = '29.0.0';

// ---------------------------------------------------------------------------
// Data model — v28's row type, reused; new grouping for the four families
// v28 did not cover.
// ---------------------------------------------------------------------------

/// One ledger row of a recomposed v29 sub-screen. This is v28's row
/// type under a v29 name: a fact, its value, and the specific note
/// (a time, a name, a threshold) that makes it true for this screen.
typedef SukoonRemainingRowV29 = SukoonLegacyRowV28;

/// The four legacy families recomposed in v29 part A.
enum SukoonRemainingGroupV29 { settings, profile, search, store }

extension SukoonRemainingGroupV29X on SukoonRemainingGroupV29 {
  String get labelAr => switch (this) {
    SukoonRemainingGroupV29.settings => 'الإعدادات',
    SukoonRemainingGroupV29.profile => 'الملف الشخصي',
    SukoonRemainingGroupV29.search => 'البحث',
    SukoonRemainingGroupV29.store => 'المتجر',
  };

  String get noteAr => switch (this) {
    SukoonRemainingGroupV29.settings => 'عام وإشعارات وخصوصية ومظهر',
    SukoonRemainingGroupV29.profile => 'نظرة عامة وتعديل ونشاط',
    SukoonRemainingGroupV29.search => 'رئيسية ونتائج وفلاتر',
    SukoonRemainingGroupV29.store => 'رئيسية ومنتج وسلة ودفع',
  };
}

/// A remaining legacy sub-screen recomposed to the anti-slop rules.
/// Same shape as v28's data class, so hosts can render both sets with
/// one mental model; the group type is the only difference.
@immutable
class SukoonRemainingSubScreenDataV29 {
  const SukoonRemainingSubScreenDataV29({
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

  /// Stable id, e.g. `store-cart`. Used for lookup and tests.
  final String id;
  final SukoonRemainingGroupV29 group;

  /// Where the legacy screen lived, e.g. «متجر v12–v17».
  final String legacySourceAr;

  /// Headline with a fact in it, never a greeting.
  final String titleAr;

  /// One specific lede sentence: a number, a name, or a time.
  final String heroAr;

  /// Label over the hero figure, e.g. «إجمالي السلة شامل الشحن».
  final String heroLabelAr;

  /// The one hero figure. Always carries a digit; set at display
  /// size, at least twice the next text level on the screen.
  final String heroValue;
  final String heroCaptionAr;

  /// The single line the black island pill carries on this screen:
  /// one live fact, not a status word.
  final String islandAr;

  /// The one primary action, labelled with its amount/object.
  final String primaryActionAr;

  /// Ledger rows (facts), 4–5 per screen. Never equal cards.
  final List<SukoonRemainingRowV29> rows;

  /// 15-item audit totals (/30). Ship gate: [scoreAfter] ≤ 5.
  /// [scoreBefore] is the visual audit of the legacy pattern;
  /// [scoreAfter] is this recomposition.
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
    for (final SukoonRemainingRowV29 r in rows) ...<String>[
      r.label,
      r.value,
      r.note,
    ],
  ];

  /// This screen described as layout numbers + copy, so
  /// `SukoonSlopAudit.check` can re-verify the recomposition: varied
  /// 4px-grid spacing, one hero tile (no equal siblings), two radii,
  /// the full type scale, nothing centred, zero decorative glass —
  /// the island pill is the one functional-glass surface — one
  /// accent, flat nesting, body line-height 1.8, tap targets ≥ 48.
  /// Identical geometry to v28, because the composition is v28's.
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

/// The fourteen recomposed remaining sub-screens: settings ×4,
/// profile ×3, search ×3, store ×4. Order is the index order
/// (folio 01–14).
const List<SukoonRemainingSubScreenDataV29>
sukoonRemainingSubScreensV29 = <SukoonRemainingSubScreenDataV29>[
  // --- Settings ---------------------------------------------------
  SukoonRemainingSubScreenDataV29(
    id: 'settings-general',
    group: SukoonRemainingGroupV29.settings,
    legacySourceAr: 'إعدادات v11–v16',
    titleAr: 'اللغة عربي والعملة جنيه، وآخر حفظ ٩:١٢ صباحًا',
    heroAr: '١٢ إعدادًا نشطًا من ١٤ — الاتنين المقفلين: الصوت والاهتزاز.',
    heroLabelAr: 'إعدادات نشطة عندك',
    heroValue: '١٢ من ١٤',
    heroCaptionAr: 'آخر تغيير: المنطقة الزمنية، النهارده ٩:١٢ صباحًا',
    islandAr: 'آخر حفظ للإعدادات ٩:١٢ صباحًا',
    primaryActionAr: 'حفظ الإعدادات الـ١٢',
    rows: <SukoonRemainingRowV29>[
      SukoonRemainingRowV29(
        'اللغة',
        'العربية (مصر)',
        'الأرقام عربية مشرقية ٠١٢٣',
      ),
      SukoonRemainingRowV29('العملة', 'جنيه مصري', 'الأسعار بتتقرب لأقرب جنيه'),
      SukoonRemainingRowV29(
        'المنطقة الزمنية',
        'القاهرة UTC+2',
        'التوقيت الصيفي بيتبدل لوحده في أبريل',
      ),
      SukoonRemainingRowV29(
        'نسخ احتياطي',
        'الأحد ١١ مساءً',
        'آخر نسخة ٤٢ ميجا، على جهازك بس',
      ),
      SukoonRemainingRowV29(
        'حجم الخط',
        '١٠٠٪',
        'جسم النص ١٥، وارتفاع السطر ١٫٨',
      ),
    ],
    scoreBefore: 8,
    scoreAfter: 2,
    mainFixAr: 'مفاتيح داخل كرت داخل كرت بقت دفترًا بقيم كل إعداد وموعد حفظه',
  ),
  SukoonRemainingSubScreenDataV29(
    id: 'settings-notifications',
    group: SukoonRemainingGroupV29.settings,
    legacySourceAr: 'إعدادات v12–v17',
    titleAr: '٣ تنبيهات النهارده، والصمت من ١١ مساءً لـ٧ صباحًا',
    heroAr: 'العاجل بس بيعدي الصمت — آخره تحويل الإيجار الخميس ٩ صباحًا.',
    heroLabelAr: 'تنبيهات وصلتك النهارده',
    heroValue: '٣ تنبيهات',
    heroCaptionAr: 'من ٩ صباحًا، وآخرها وصول طلبك ٧:٢٥ مساءً',
    islandAr: 'الصمت يبدأ ١١ مساءً — العاجل بس يعدي',
    primaryActionAr: 'حفظ مواعيد الصمت',
    rows: <SukoonRemainingRowV29>[
      SukoonRemainingRowV29(
        'ساعات الصمت',
        '١١ مساءً–٧ صباحًا',
        'كل يوم، حتى الجمعة',
      ),
      SukoonRemainingRowV29(
        'تنبيهات المحفظة',
        'فوق ٥٠٠ ج.م',
        'تحويلات فوق ٥٠٠ جنيه بس',
      ),
      SukoonRemainingRowV29(
        'عروض المتجر',
        'السبت ٧ مساءً',
        'السبت ٧ مساءً، مش الصبح',
      ),
      SukoonRemainingRowV29(
        'صوت التنبيه',
        '١ نغمة',
        'من غير اهتزاز، من ٥ مارس',
      ),
      SukoonRemainingRowV29(
        'تنبيهات امبارح',
        '٧ تنبيهات',
        '٥ منها اتأجلت لبعد الصمت',
      ),
    ],
    scoreBefore: 7,
    scoreAfter: 2,
    mainFixAr: 'صفوف مفاتيح متطابقة بقت مواعيد صمت وعدد ما وصلك فعلًا',
  ),
  SukoonRemainingSubScreenDataV29(
    id: 'settings-privacy',
    group: SukoonRemainingGroupV29.settings,
    legacySourceAr: 'إعدادات v13–v18',
    titleAr: '٠ بيانات اتباعت، والقفل بالبصمة شغال من يناير',
    heroAr: 'آخر دخول من جهازك ده النهارده ٨:٤٠ صباحًا — مفيش جهاز غريب.',
    heroLabelAr: 'بيانات اتشاركت بره جهازك',
    heroValue: '٠ بايت',
    heroCaptionAr: 'النسخ الاحتياطي ٤٢ ميجا محلي، مش على سيرفر',
    islandAr: 'القفل بالبصمة شغال — آخر دخول ٨:٤٠',
    primaryActionAr: 'مراجعة أجهزة الدخول الـ٣',
    rows: <SukoonRemainingRowV29>[
      SukoonRemainingRowV29(
        'القفل بالبصمة',
        'بعد ٥ دقائق',
        'بعد ٥ دقائق خمول، من يناير',
      ),
      SukoonRemainingRowV29(
        'أجهزة مسجلة',
        '٣ أجهزة',
        'موبايلك وتابلت البيت ولابتوب',
      ),
      SukoonRemainingRowV29(
        'آخر دخول غريب',
        '٠ مرة',
        'من ساعة ما فعّلت البصمة في يناير',
      ),
      SukoonRemainingRowV29(
        'موقعك',
        '١ مرة بس',
        'اتطلب مرة واحدة: توصيل الخميس',
      ),
      SukoonRemainingRowV29(
        'حذف الحساب',
        '٣٠ يوم مهلة',
        'تقدر ترجع فيهم قبل الحذف النهائي',
      ),
    ],
    scoreBefore: 8,
    scoreAfter: 2,
    mainFixAr: 'دروع وأيقونات قفل متكررة بقت سجل دخول بأوقاته وأجهزته',
  ),
  SukoonRemainingSubScreenDataV29(
    id: 'settings-appearance',
    group: SukoonRemainingGroupV29.settings,
    legacySourceAr: 'إعدادات v14–v19',
    titleAr: 'الوضع الداكن يبدأ ٧ مساءً، والخط ١٥ بارتفاع ١٫٨',
    heroAr: 'الأرضية الداكنة صلبة والتباين مقاس: الحبر ١٣٫٩:١ عليها.',
    heroLabelAr: 'بداية الوضع الداكن',
    heroValue: '٧ مساءً',
    heroCaptionAr: 'ويرجع فاتح ٧ صباحًا، أو مع غروب الشمس لو اخترت',
    islandAr: 'الداكن يبدأ ٧ مساءً النهارده',
    primaryActionAr: 'حفظ المظهر الحالي',
    rows: <SukoonRemainingRowV29>[
      SukoonRemainingRowV29(
        'الأرضية الفاتحة',
        '١ لون رملي صلب',
        'من غير تدرج ولا توهج',
      ),
      SukoonRemainingRowV29(
        'الأرضية الداكنة',
        'تباين ١٣٫٩:١',
        'الحبر عليها ١٣٫٩:١',
      ),
      SukoonRemainingRowV29(
        'اللون المميز',
        '١ أخضر مريمي',
        'والبذرة الذهبية شكل بس',
      ),
      SukoonRemainingRowV29(
        'حجم خط الجسم',
        '١٥',
        'ارتفاع السطر ١٫٨ للعربي دايمًا',
      ),
      SukoonRemainingRowV29(
        'تقليل الحركة',
        '٢٤٠ مللي ثانية',
        'الأنيميشن ٢٤٠ مللي ثانية بس',
      ),
    ],
    scoreBefore: 9,
    scoreAfter: 2,
    mainFixAr: 'معاينات ثيمات متساوية ومتدرجة بقت موعد تبديل وتباينًا مقاسًا',
  ),
  // --- Profile ----------------------------------------------------
  SukoonRemainingSubScreenDataV29(
    id: 'profile-overview',
    group: SukoonRemainingGroupV29.profile,
    legacySourceAr: 'ملف شخصي v11–v17',
    titleAr: 'حسابك من مارس ٢٠٢٤، و٣ أجهزة مسجلة عليه',
    heroAr: 'آخر نشاط النهارده ٩:١٢ صباحًا: حفظت الإعدادات وطلبت عشا.',
    heroLabelAr: 'أجهزة مسجلة على حسابك',
    heroValue: '٣ أجهزة',
    heroCaptionAr: 'موبايلك ده آخرهم نشاطًا، ٩:١٢ صباحًا',
    islandAr: 'آخر نشاط لحسابك ٩:١٢ صباحًا',
    primaryActionAr: 'تعديل بيانات الحساب',
    rows: <SukoonRemainingRowV29>[
      SukoonRemainingRowV29('عضو من', 'مارس ٢٠٢٤', 'أول طلب كان ١٤ مارس'),
      SukoonRemainingRowV29(
        'طلبات السنة دي',
        '٢٣ طلبًا',
        'آخرها عشا الخميس ٢٨٥ جنيه',
      ),
      SukoonRemainingRowV29(
        'عنوان التوصيل',
        'المعادي — ١٩ مرة',
        'اتسلّم عليه ١٩ مرة',
      ),
      SukoonRemainingRowV29(
        'نقاطك',
        '١٬٢٤٠ نقطة',
        'تساوي ٦٢ جنيه خصم لحد يونيو',
      ),
      SukoonRemainingRowV29(
        'اكتمال الملف',
        '٨ من ١٠ حقول',
        'ناقص تاريخ الميلاد وصورة',
      ),
    ],
    scoreBefore: 9,
    scoreAfter: 2,
    mainFixAr: 'صورة دائرية وبلاطات إحصاء متساوية بقت سجل حساب بتواريخه',
  ),
  SukoonRemainingSubScreenDataV29(
    id: 'profile-edit',
    group: SukoonRemainingGroupV29.profile,
    legacySourceAr: 'ملف شخصي v12–v16',
    titleAr: '٨ من ١٠ حقول كاملة، ناقص تاريخ الميلاد والصورة',
    heroAr: 'اسمك وعنوانك متأكدين من ١٩ توصيلة ناجحة للمعادي.',
    heroLabelAr: 'اكتمال ملفك',
    heroValue: '٨٠٪',
    heroCaptionAr: 'حقلين بس يوصلوك لـ١٠٠٪: الميلاد والصورة',
    islandAr: 'ملفك ٨٠٪ — ناقص حقلين',
    primaryActionAr: 'حفظ التعديلات الـ٨',
    rows: <SukoonRemainingRowV29>[
      SukoonRemainingRowV29(
        'الاسم',
        'متأكد من ٢٠٢٤',
        'زي ما ظهر في ٢٣ طلبًا السنة دي',
      ),
      SukoonRemainingRowV29(
        'رقم الموبايل',
        'متأكد من فبراير',
        'آخر رمز تحقق كان في فبراير',
      ),
      SukoonRemainingRowV29(
        'عنوان المعادي',
        '١٩ توصيلة',
        '١٩ توصيلة وصلت عليه من غير تعديل',
      ),
      SukoonRemainingRowV29(
        'تاريخ الميلاد',
        'فاضي — خصم ١٠٪',
        'بيفتح خصم عيد ميلاد ١٠٪',
      ),
      SukoonRemainingRowV29(
        'الصورة',
        'فاضية',
        'الحرف الأول بيظهر مكانها دلوقتي',
      ),
    ],
    scoreBefore: 7,
    scoreAfter: 1,
    mainFixAr: 'حقول داخل كروت متداخلة بقت نسبة اكتمال وسطورًا بحالة كل حقل',
  ),
  SukoonRemainingSubScreenDataV29(
    id: 'profile-activity',
    group: SukoonRemainingGroupV29.profile,
    legacySourceAr: 'ملف شخصي v14–v18',
    titleAr: '١٤ نشاطًا الأسبوع ده، آخرها حفظ الإعدادات ٩:١٢',
    heroAr: 'أكتر يوم كان الخميس: طلب عشا وتحويل إيجار و٣ تنبيهات.',
    heroLabelAr: 'أنشطة آخر ٧ أيام',
    heroValue: '١٤ نشاطًا',
    heroCaptionAr: 'من السبت اللي فات لحد النهارده ٩:١٢ صباحًا',
    islandAr: 'آخر نشاط ٩:١٢ صباحًا — حفظ الإعدادات',
    primaryActionAr: 'تصدير سجل الأسبوع',
    rows: <SukoonRemainingRowV29>[
      SukoonRemainingRowV29(
        'حفظ الإعدادات',
        '٩:١٢ صباحًا',
        'المنطقة الزمنية اتغيرت',
      ),
      SukoonRemainingRowV29(
        'طلب عشا الخميس',
        '٢٨٥ ج.م',
        'وصل ٧:٢٥ مساءً مع أحمد',
      ),
      SukoonRemainingRowV29(
        'تحويل الإيجار',
        '٩٬٠٠٠ ج.م',
        'مجدول الخميس ٩ صباحًا',
      ),
      SukoonRemainingRowV29(
        'دخول بالبصمة',
        '٨:٤٠ صباحًا',
        'من موبايلك ده، الجهاز الأول',
      ),
      SukoonRemainingRowV29('أنشطة مؤرشفة', '٦٢ نشاطًا', 'أقدم من ٣٠ يوم'),
    ],
    scoreBefore: 8,
    scoreAfter: 2,
    mainFixAr: 'خط زمني بنقط ملونة متساوية بقى سجلًا بأوقات وأماكن كل نشاط',
  ),
  // --- Search -----------------------------------------------------
  SukoonRemainingSubScreenDataV29(
    id: 'search-home',
    group: SukoonRemainingGroupV29.search,
    legacySourceAr: 'بحث v12–v19',
    titleAr: 'آخر بحث «سماعات» امبارح، و٥ عمليات بحث محفوظة',
    heroAr: 'أكتر بحث كررته الشهر ده «طاجن بامية»: ٤ مرات، آخرها الخميس.',
    heroLabelAr: 'عمليات بحث محفوظة عندك',
    heroValue: '٥ عمليات',
    heroCaptionAr: 'أقدمها من ١٢ مارس، وتقدر تمسحها كلها مرة واحدة',
    islandAr: 'آخر بحث: سماعات، امبارح ٨ مساءً',
    primaryActionAr: 'بحث جديد في المتجر',
    rows: <SukoonRemainingRowV29>[
      SukoonRemainingRowV29(
        'سماعات',
        '٢٤ نتيجة',
        'امبارح ٨ مساءً، أرخصها ١٬٤٥٠',
      ),
      SukoonRemainingRowV29(
        'طاجن بامية',
        '٤ مرات',
        'آخرها الخميس قبل طلب العشا',
      ),
      SukoonRemainingRowV29(
        'حذاء جري',
        '١٨ نتيجة',
        'الأحد، مقاس ٤٣ كان متوفرًا',
      ),
      SukoonRemainingRowV29(
        'قهوة مختصة',
        '٩ نتائج',
        '١٢ مارس، اشتريت واحدة بـ٣٤٠',
      ),
      SukoonRemainingRowV29('مسح السجل', '٥ عمليات', 'يتمسح فورًا من غير رجعة'),
    ],
    scoreBefore: 8,
    scoreAfter: 2,
    mainFixAr: 'سحابة شرائح بحث متساوية بقت سجلًا بعدد نتائج كل بحث ووقته',
  ),
  SukoonRemainingSubScreenDataV29(
    id: 'search-results',
    group: SukoonRemainingGroupV29.search,
    legacySourceAr: 'بحث v13–v20',
    titleAr: '٢٤ نتيجة لسماعات، أرخصها ١٬٤٥٠ وباقي منها ٧',
    heroAr: 'مرتبة بالسعر من الأقل — أول ٣ تحت ٢٬٠٠٠ وبتوصيل الخميس.',
    heroLabelAr: 'نتائج «سماعات»',
    heroValue: '٢٤ نتيجة',
    heroCaptionAr: 'من ١٬٤٥٠ لـ٦٬٩٠٠، و٩ منها بتوصيل مجاني',
    islandAr: '٢٤ نتيجة — أرخص سماعات ١٬٤٥٠',
    primaryActionAr: 'فتح أرخص نتيجة ١٬٤٥٠',
    rows: <SukoonRemainingRowV29>[
      SukoonRemainingRowV29(
        'سماعات سكون برو',
        '١٬٤٥٠ ج.م',
        'باقي ٧، توصيل الخميس مجانًا',
      ),
      SukoonRemainingRowV29(
        'سماعات نيل إير',
        '١٬٧٩٠ ج.م',
        'بطارية ٣٠ ساعة، تقييم ٤٫٦',
      ),
      SukoonRemainingRowV29(
        'سماعات رمال ماكس',
        '١٬٩٩٥ ج.م',
        'عزل ضوضاء، باقي قطعتين',
      ),
      SukoonRemainingRowV29(
        'باقي النتائج',
        '٢١ نتيجة',
        'من ٢٬١٠٠ لـ٦٬٩٠٠، أغلبها سلكية',
      ),
    ],
    scoreBefore: 10,
    scoreAfter: 2,
    mainFixAr: 'شبكة منتجات متطابقة بقت نتائج مرتبة بسعر كل واحدة ومخزونها',
  ),
  SukoonRemainingSubScreenDataV29(
    id: 'search-filters',
    group: SukoonRemainingGroupV29.search,
    legacySourceAr: 'بحث v14–v19',
    titleAr: '٣ فلاتر نشطة قصّت النتائج من ٢٤ لـ٦',
    heroAr: 'السعر لحد ٢٬٠٠٠ هو أقوى فلتر: شال ١٤ نتيجة لوحده.',
    heroLabelAr: 'نتائج بعد الفلاتر',
    heroValue: '٦ نتائج',
    heroCaptionAr: 'من ٢٤ قبل الفلاتر، وكلها بتوصيل قبل الجمعة',
    islandAr: '٣ فلاتر نشطة — ٦ نتائج باقية',
    primaryActionAr: 'عرض النتائج الـ٦',
    rows: <SukoonRemainingRowV29>[
      SukoonRemainingRowV29('السعر', 'لحد ٢٬٠٠٠ ج.م', 'شال ١٤ نتيجة من ٢٤'),
      SukoonRemainingRowV29(
        'التوصيل',
        'قبل الجمعة',
        'شال ٣ نتائج توصيلها السبت',
      ),
      SukoonRemainingRowV29(
        'التقييم',
        '٤٫٥ فأعلى',
        'شال نتيجة واحدة بتقييم ٤٫١',
      ),
      SukoonRemainingRowV29(
        'فلاتر مقفلة',
        '٥ فلاتر',
        'اللون والعلامة والمقاس منهم',
      ),
      SukoonRemainingRowV29('مسح الفلاتر', '٣ نشطة', 'يرجع العدد لـ٢٤ نتيجة'),
    ],
    scoreBefore: 7,
    scoreAfter: 1,
    mainFixAr: 'شرائح فلاتر ملونة متساوية بقت أثر كل فلتر بعدد ما شاله',
  ),
  // --- Store ------------------------------------------------------
  SukoonRemainingSubScreenDataV29(
    id: 'store-home',
    group: SukoonRemainingGroupV29.store,
    legacySourceAr: 'متجر v12–v20',
    titleAr: 'سماعات سكون برو ١٬٤٥٠ النهارده، وباقي ٧ قطع',
    heroAr: 'سعرها كان ١٬٩٠٠ لحد امبارح — الخصم ٤٥٠ وينتهي الجمعة ١٢ ظهرًا.',
    heroLabelAr: 'عرض النهارده',
    heroValue: '١٬٤٥٠ ج.م',
    heroCaptionAr: 'بدل ١٬٩٠٠، والخصم ينتهي الجمعة ١٢ ظهرًا',
    islandAr: 'باقي ٧ سماعات بسعر ١٬٤٥٠',
    primaryActionAr: 'شراء السماعات بـ١٬٤٥٠',
    rows: <SukoonRemainingRowV29>[
      SukoonRemainingRowV29(
        'سماعات سكون برو',
        '١٬٤٥٠ ج.م',
        'باقي ٧، توصيل الخميس مجانًا',
      ),
      SukoonRemainingRowV29(
        'حذاء جري نيل',
        '٢٬٣٠٠ ج.م',
        'مقاس ٤٣ متوفر، ٤٤ خلص',
      ),
      SukoonRemainingRowV29(
        'قهوة مختصة ٢٥٠جم',
        '٣٤٠ ج.م',
        'تحميص ١٠ مارس، باقي ١٢ كيسًا',
      ),
      SukoonRemainingRowV29(
        'طلبك الأخير',
        '٢٨٥ ج.م',
        'عشا الخميس، وصل ٧:٢٥ مساءً',
      ),
      SukoonRemainingRowV29(
        'نقاطك',
        '١٬٢٤٠ نقطة',
        'تساوي ٦٢ جنيه خصم لحد يونيو',
      ),
    ],
    scoreBefore: 11,
    scoreAfter: 2,
    mainFixAr:
        'بانر متدرج وشبكة منتجات متطابقة بقوا عرضًا بسعره ومخزونه ودفترًا',
  ),
  SukoonRemainingSubScreenDataV29(
    id: 'store-product',
    group: SukoonRemainingGroupV29.store,
    legacySourceAr: 'متجر v13–v20',
    titleAr: 'سماعات سكون برو ١٬٤٥٠، بطارية ٣٦ ساعة وباقي ٧',
    heroAr: 'تقييمها ٤٫٨ من ٣١٢ مشتريًا، و٢٩ منهم من المعادي زيك.',
    heroLabelAr: 'سعر السماعات النهارده',
    heroValue: '١٬٤٥٠ ج.م',
    heroCaptionAr: 'بدل ١٬٩٠٠ لحد الجمعة ١٢ ظهرًا، قسط ١٢١ شهريًا',
    islandAr: 'باقي ٧ قطع — التوصيل الخميس',
    primaryActionAr: 'إضافة للسلة بـ١٬٤٥٠',
    rows: <SukoonRemainingRowV29>[
      SukoonRemainingRowV29('البطارية', '٣٦ ساعة', 'شحن ١٠ دقائق يكفي ٥ ساعات'),
      SukoonRemainingRowV29('التقييم', '٤٫٨ من ٥', 'من ٣١٢ مشتريًا موثقًا'),
      SukoonRemainingRowV29(
        'التوصيل للمعادي',
        'الخميس مجانًا',
        'لو طلبت قبل ٦ مساءً النهارده',
      ),
      SukoonRemainingRowV29('الضمان', 'سنتان', 'يشمل البطارية، مش الكسر'),
      SukoonRemainingRowV29(
        'إرجاع مجاني',
        '١٤ يوم',
        'من يوم الاستلام، من غير أسئلة',
      ),
    ],
    scoreBefore: 10,
    scoreAfter: 2,
    mainFixAr: 'معرض صور وشرائح مواصفات متساوية بقوا سعرًا بطلًا ودفتر مواصفات',
  ),
  SukoonRemainingSubScreenDataV29(
    id: 'store-cart',
    group: SukoonRemainingGroupV29.store,
    legacySourceAr: 'متجر v12–v18',
    titleAr: '٣ منتجات في سلتك بـ٢٬٨٤٥ شامل الشحن ٦٠',
    heroAr: 'خصم نقاطك ٦٢ جنيه جاهز يتخصم عند الدفع لو اخترته.',
    heroLabelAr: 'إجمالي السلة شامل الشحن',
    heroValue: '٢٬٨٤٥ ج.م',
    heroCaptionAr: 'منتجات ٢٬٧٨٥ وشحن ٦٠، والتوصيل الخميس',
    islandAr: 'سلتك ٢٬٨٤٥ — التوصيل الخميس',
    primaryActionAr: 'إتمام شراء ٢٬٨٤٥',
    rows: <SukoonRemainingRowV29>[
      SukoonRemainingRowV29(
        'سماعات سكون برو',
        '١٬٤٥٠ ج.م',
        'قطعة واحدة، باقي منها ٧',
      ),
      SukoonRemainingRowV29(
        'قهوة مختصة ٢٥٠جم',
        '٦٨٠ ج.م',
        'كيسان بـ٣٤٠ الواحد',
      ),
      SukoonRemainingRowV29(
        'جراب سماعات جلد',
        '٦٥٥ ج.م',
        'بني، آخر قطعة بمقاسها',
      ),
      SukoonRemainingRowV29('الشحن للمعادي', '٦٠ ج.م', 'مجاني فوق ٣٬٠٠٠'),
      SukoonRemainingRowV29(
        'خصم النقاط الجاهز',
        '−٦٢ ج.م',
        'من ١٬٢٤٠ نقطة، اختياري عند الدفع',
      ),
    ],
    scoreBefore: 9,
    scoreAfter: 2,
    mainFixAr: 'كروت منتجات وإجمالي متمركز بقوا دفتر سلة بمجموعه وشحنه مفصولين',
  ),
  SukoonRemainingSubScreenDataV29(
    id: 'store-checkout',
    group: SukoonRemainingGroupV29.store,
    legacySourceAr: 'متجر v13–v18',
    titleAr: 'ادفع ٢٬٧٨٣ بعد خصم النقاط، ويوصلك الخميس',
    heroAr: 'بطاقتك المنتهية بـ٤٢١ جاهزة، ورصيدك بعد الدفع ٤٢٬٩٦٧.',
    heroLabelAr: 'المبلغ المستحق عند التأكيد',
    heroValue: '٢٬٧٨٣ ج.م',
    heroCaptionAr: 'سلة ٢٬٨٤٥ ناقص خصم نقاط ٦٢، شامل الشحن',
    islandAr: 'الدفع ٢٬٧٨٣ — التوصيل الخميس',
    primaryActionAr: 'تأكيد دفع ٢٬٧٨٣',
    rows: <SukoonRemainingRowV29>[
      SukoonRemainingRowV29(
        'عنوان التوصيل',
        'حي المعادي',
        'اتسلّم عليه ١٩ مرة قبل كده',
      ),
      SukoonRemainingRowV29(
        'موعد التوصيل',
        'الخميس ٢–٥ عصرًا',
        'المندوب بيتصل قبلها بـ٣٠ دقيقة',
      ),
      SukoonRemainingRowV29(
        'بطاقة الدفع',
        'تنتهي بـ٤٢١',
        'رصيدك بعد الدفع ٤٢٬٩٦٧',
      ),
      SukoonRemainingRowV29('خصم النقاط', '−٦٢ ج.م', '١٬٢٤٠ نقطة اتخصمت كلها'),
      SukoonRemainingRowV29(
        'إلغاء مجاني',
        'لحد الأربعاء ٦ مساءً',
        'قبل ما الطلب يخرج من المخزن',
      ),
    ],
    scoreBefore: 9,
    scoreAfter: 2,
    mainFixAr:
        'خطوات دفع مرقمة متمركزة بقت مبلغًا مستحقًا وسطور تأكيد بمواعيدها',
  ),
];

/// Lookup and totals over [sukoonRemainingSubScreensV29].
abstract final class SukoonRemainingSubScreensV29 {
  static List<SukoonRemainingSubScreenDataV29> get all =>
      sukoonRemainingSubScreensV29;

  static SukoonRemainingSubScreenDataV29? byId(String id) {
    for (final SukoonRemainingSubScreenDataV29 s
        in sukoonRemainingSubScreensV29) {
      if (s.id == id) return s;
    }
    return null;
  }

  static List<SukoonRemainingSubScreenDataV29> byGroup(
    SukoonRemainingGroupV29 group,
  ) => <SukoonRemainingSubScreenDataV29>[
    for (final SukoonRemainingSubScreenDataV29 s
        in sukoonRemainingSubScreensV29)
      if (s.group == group) s,
  ];

  /// Folio numeral for the index/header, e.g. `03` for the third screen.
  static String folioOf(SukoonRemainingSubScreenDataV29 screen) =>
      '${sukoonRemainingSubScreensV29.indexOf(screen) + 1}'.padLeft(2, '0');

  static int get totalBefore => sukoonRemainingSubScreensV29.fold<int>(
    0,
    (int sum, SukoonRemainingSubScreenDataV29 s) => sum + s.scoreBefore,
  );

  static int get totalAfter => sukoonRemainingSubScreensV29.fold<int>(
    0,
    (int sum, SukoonRemainingSubScreenDataV29 s) => sum + s.scoreAfter,
  );

  /// Ship gate for the whole set: every screen after ≤ 5.
  static bool get allPassShipGate => sukoonRemainingSubScreensV29.every(
    (SukoonRemainingSubScreenDataV29 s) => s.scoreAfter <= 5,
  );
}

// ---------------------------------------------------------------------------
// Widgets — composed entirely from v28's exported parts on v28's palette.
// Solid surfaces; the island pill is the only functional-glass element.
// ---------------------------------------------------------------------------

/// One recomposed remaining sub-screen, light or dark.
///
/// Same composition discipline as v28 (the parts are v28's widgets):
/// island pill with the screen's one live fact, editorial header with
/// folio, one hero tile carrying the specific figure, ledger rows,
/// the primary action off-centre, and the before/after audit line.
/// The background is painted solid so the dark variant is a real dark
/// screen, not dark text hoping the host painted something.
class SukoonRemainingSubScreenV29 extends StatelessWidget {
  const SukoonRemainingSubScreenV29({
    super.key,
    required this.data,
    this.dark = false,
    this.onPrimaryAction,
  });

  final SukoonRemainingSubScreenDataV29 data;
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
              numeral: SukoonRemainingSubScreensV29.folioOf(data),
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

/// Index of the fourteen recomposed remaining sub-screens, grouped
/// settings / profile / search / store. Hero is the set's total audit
/// movement; every row carries its screen's hero figure and
/// before/after score, so the index itself says facts instead of
/// naming categories. Pass [group] to show one family only (the demo
/// hub's per-family rows do exactly that); null shows all fourteen.
class SukoonRemainingSubIndexV29 extends StatelessWidget {
  const SukoonRemainingSubIndexV29({
    super.key,
    this.dark = false,
    this.group,
    this.onOpen,
  });

  final bool dark;

  /// One family only, or null for the full fourteen.
  final SukoonRemainingGroupV29? group;

  /// Called with the tapped screen's data. Null = read-only index.
  final ValueChanged<SukoonRemainingSubScreenDataV29>? onOpen;

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette palette = SukoonV28Palette.of(dark);
    final List<SukoonRemainingGroupV29> groups = group == null
        ? SukoonRemainingGroupV29.values
        : <SukoonRemainingGroupV29>[group!];
    final int shown = groups.fold<int>(
      0,
      (int sum, SukoonRemainingGroupV29 g) =>
          sum + SukoonRemainingSubScreensV29.byGroup(g).length,
    );
    return ColoredBox(
      color: palette.background,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
          children: <Widget>[
            SukoonIslandPillV28(
              textAr:
                  '١٤ شاشة باقية اتعاد تكوينها — الدرجة '
                  '${SukoonRemainingSubScreensV29.totalBefore} ← '
                  '${SukoonRemainingSubScreensV29.totalAfter}',
              palette: palette,
            ),
            const SizedBox(height: 24),
            SukoonEditorialHeaderV28(
              eyebrow: 'سكون · الإصدار ٢٩ · الشاشات الباقية',
              title: group == null
                  ? 'الإعدادات والملف والبحث والمتجر، من غير قالب الكروت'
                  : '${group!.labelAr}، من غير قالب الكروت المتساوية',
              lede:
                  'كل شاشة بطلها رقم محدد وسطورها دفتر — '
                  'اضغط أي سطر تشوفها بعد إعادة التكوين.',
              numeral: '$shown',
              palette: palette,
            ),
            const SizedBox(height: 24),
            SukoonHeroTileV28(
              label: 'مجموع درجات السلوب قبل / بعد',
              value:
                  '${SukoonRemainingSubScreensV29.totalBefore} ← '
                  '${SukoonRemainingSubScreensV29.totalAfter}',
              caption:
                  'من ${sukoonRemainingSubScreensV29.length * 30} — '
                  'وكل شاشة بعد الإصلاح ٥ أو أقل من ٣٠',
              palette: palette,
            ),
            for (final SukoonRemainingGroupV29 g in groups) ...<Widget>[
              const SizedBox(height: 28),
              Row(
                children: <Widget>[
                  Text(g.labelAr, style: SukoonTypeScaleV26.title(palette.ink)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(height: 1, color: palette.hairline),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      g.noteAr,
                      textAlign: TextAlign.end,
                      style: SukoonTypeScaleV26.caption(palette.muted)
                          .copyWith(height: 1.8),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              for (final SukoonRemainingSubScreenDataV29 screen
                  in SukoonRemainingSubScreensV29.byGroup(g))
                SukoonLedgerRowV28(
                  index: SukoonRemainingSubScreensV29.folioOf(screen),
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
