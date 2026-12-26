// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v27 (part C) — every legacy hub, rebuilt anti-slop.
///
/// The v11–v26 hub screens each collapsed into the same template:
/// eyebrow with letter-spacing, then a stack of equal dark pills /
/// equal cards, one spacing value, vague copy. In v26 they were
/// audited (docs/ANTI_SLOP.md) but only the flagship home/wallet
/// were rebuilt; v18–v25 hubs were not even reachable from the demo.
///
/// v27 rebuilds **all** of them as data: [SukoonArchiveHubData] per
/// version with a specific hero line (a number or a name in it),
/// ledger rows instead of card stacks, one wide asymmetric tile,
/// solid surfaces, one sage accent, gold seed only, Arabic body
/// line-height 1.8 and no letter-spacing on Arabic. The demo's v27
/// hub navigates to each rebuilt hub, so every hub reachable in the
/// demo is the anti-slop version. Legacy widget classes stay in the
/// example catalog for reference, with their letter-spacing and
/// line-height fixed in place.
///
/// Each entry carries its 15-item audit score before (visual audit
/// of the v26 screenshot set + code) and after (this rebuild,
/// verified by screenshot + `tool/slop_checker.py`). Scores are
/// recorded in docs/ANTI_SLOP.md (v27 section).
library;

import 'package:flutter/widgets.dart';

import '../v26/sukoon_anti_slop_v26.dart';

/// Version stamp for v27 archive hubs.
const String sukoonArchiveHubV27Version = '27.0.0';

/// One ledger row of a rebuilt hub.
@immutable
class SukoonArchiveRow {
  const SukoonArchiveRow(this.label, this.value, this.note);
  final String label;
  final String value;
  final String note;
}

/// A legacy hub rebuilt to the anti-slop rules.
@immutable
class SukoonArchiveHubData {
  const SukoonArchiveHubData({
    required this.version,
    required this.titleAr,
    required this.heroAr,
    required this.heroValue,
    required this.heroCaptionAr,
    required this.rows,
    required this.scoreBefore,
    required this.scoreAfter,
    required this.mainFixAr,
  });

  /// e.g. 14 for v14.
  final int version;
  final String titleAr;

  /// Specific lede: a number, a name, or a time — never hype.
  final String heroAr;
  final String heroValue;
  final String heroCaptionAr;
  final List<SukoonArchiveRow> rows;

  /// 15-item audit totals (/30). Ship gate: after ≤ 5.
  final int scoreBefore;
  final int scoreAfter;

  /// The single biggest fix, in Arabic, for the audit table.
  final String mainFixAr;

  String get eyebrowAr => 'أرشيف سكون · الإصدار $version';
}

/// All legacy hubs v11–v26, rebuilt. Order: newest first in demo.
const List<SukoonArchiveHubData> sukoonArchiveHubsV27 = <SukoonArchiveHubData>[
  SukoonArchiveHubData(
    version: 26,
    titleAr: 'تصميم بلا سلوب، وذكاء يتعلم من الرفض',
    heroAr:
        'تدقيق ١٥ بندًا، زجاج وظيفي للجزيرة والدوك بس، وأسطح صلبة في الباقي.',
    heroValue: '0/30',
    heroCaptionAr: 'درجة السلوب بعد الإصلاح — كانت 13/30 في رئيسية v14',
    rows: <SukoonArchiveRow>[
      SukoonArchiveRow(
        'تدقيق ضد السلوب',
        'قبل / بعد',
        'دفتر وهرمية بدل كروت متساوية',
      ),
      SukoonArchiveRow(
        '«مش ده السبب»',
        'تعلم من الرفض',
        'أوزان عوامل وخط ماذا لو ٨ص–١١م',
      ),
      SukoonArchiveRow('دين نوم', '٣٫٥ ساعة', 'الموعد يتقدم ١٥ دقيقة كل ليلة'),
      SukoonArchiveRow(
        'مشروع من وصفة',
        'Flutter كامل',
        'فحص ما قبل نشر بدرجة وملاحظات',
      ),
    ],
    scoreBefore: 3,
    scoreAfter: 1,
    mainFixAr: 'أصلًا مبني ضد السلوب؛ اتوصل بباقي الأرشيف',
  ),
  SukoonArchiveHubData(
    version: 25,
    titleAr: 'قرارات مفسّرة وليل متصل',
    heroAr: 'ليه الإشعار وصل دلوقتي؟ عوامل مرئية، وتصحيحك بيعلّم القرار الجاي.',
    heroValue: '٧ عوامل',
    heroCaptionAr: 'كل عامل بوزنه — مفيش صندوق أسود',
    rows: <SukoonArchiveRow>[
      SukoonArchiveRow(
        'شرح قرار التوصيل',
        'عوامل وأوزان',
        'تصحيحاتك بتتعلّم بشفافية',
      ),
      SukoonArchiveRow(
        'مساء لصباح',
        'نشاط نوم حي',
        'طابور صباح من بقايا المساء',
      ),
      SukoonArchiveRow('ردود من السياق', 'قوالب محلية', 'مفيش شبكة أصلًا'),
      SukoonArchiveRow('محرر محاذاة', 'LRC / JSON', 'توقيت كل سطر كلمات'),
      SukoonArchiveRow('حزمة مشروع', 'ZIP حقيقي', 'أيقونات وباتشات مانيفست'),
    ],
    scoreBefore: 9,
    scoreAfter: 2,
    mainFixAr: 'كومة حبوب داكنة متطابقة بقت سطور دفتر',
  ),
  SukoonArchiveHubData(
    version: 24,
    titleAr: 'توقع توصيل ومساء هادئ',
    heroAr: 'العروض بتتفتح ٧–٩ مساءً، فإشعار ٩ الصبح بيروح للملخص مش للجزيرة.',
    heroValue: '٧ مساءً',
    heroCaptionAr: 'أفضل نافذة توصيل من عادات فتح ١٤ يوم',
    rows: <SukoonArchiveRow>[
      SukoonArchiveRow(
        'توقع التوصيل',
        'الآن / تأجيل / ملخص',
        'العاجل لا يُؤجَّل أبدًا',
      ),
      SukoonArchiveRow('ملخص مسائي', 'إنجاز وبكرة', 'سطور محددة مش تحفيز عام'),
      SukoonArchiveRow('ملخص صباح', 'بعد فتح القفل', 'ردود جزيرة بتتعلم'),
      SukoonArchiveRow(
        'أنشطة حية',
        'توصيل / تمرين / طبخ',
        'رابط مشاركة بينتهي',
      ),
      SukoonArchiveRow(
        'استوديو حزمة',
        'PNG كل المقاسات',
        'فحص دمج مانيفست بالعربي',
      ),
    ],
    scoreBefore: 4,
    scoreAfter: 2,
    mainFixAr: 'تباعد حروف الترويسة اتشال، والسطر بقى ١٫٨',
  ),
  SukoonArchiveHubData(
    version: 23,
    titleAr: 'إشعارات بتتعلم وصباح هادئ',
    heroAr: 'القناة اللي بتتجاهلها ٤ مرات بتتقترح للملخص — بشرح وتراجع.',
    heroValue: '٤ تجاهلات',
    heroCaptionAr: 'عتبة اقتراح قاعدة قناة، مع ثقة معلنة',
    rows: <SukoonArchiveRow>[
      SukoonArchiveRow('تعلم القنوات', 'قواعد مقترحة', 'تطبيق وتراجع بضغطة'),
      SukoonArchiveRow('ملخص صباحي', 'بطاقة وجزيرة', 'محول صوت وجدولة تمدد'),
      SukoonArchiveRow('كاراوكي', 'كلمات متزامنة', 'قوائم بتتعلم التخطي'),
      SukoonArchiveRow(
        'أنشطة حية',
        'رياضة / طيران / ملاحة',
        'أولوية سياقية مفسّرة',
      ),
      SukoonArchiveRow('استوديو نظام', 'حزمة كاملة', 'مانيفست وامتدادات'),
    ],
    scoreBefore: 8,
    scoreAfter: 2,
    mainFixAr: 'بطاقات متساوية بقت دفتر بأرقام العتبات',
  ),
  SukoonArchiveHubData(
    version: 22,
    titleAr: 'إشعارات ذكية وتطبيق موسيقى',
    heroAr: '٦ مربعات تدرج بنفس أيقونة النغمة كانت أبرز سلوب — اتشالت.',
    heroValue: '٦ أغاني',
    heroCaptionAr: 'كل أغنية بسطرها: اسم، فنان، مدة — مش مربع ملوّن',
    rows: <SukoonArchiveRow>[
      SukoonArchiveRow('مركز ذكي', 'تجميع وهدوء', 'ساعات هدوء وقنوات'),
      SukoonArchiveRow(
        'تطبيق موسيقى',
        'قائمة ودفتر',
        'من غير مربعات تدرج متطابقة',
      ),
      SukoonArchiveRow('جزيرة حية', 'تشغيل ونبض', 'زجاج وظيفي فوق المحتوى بس'),
    ],
    scoreBefore: 11,
    scoreAfter: 3,
    mainFixAr: 'مربعات التدرج المتطابقة اتبدلت بسطور أغاني',
  ),
  SukoonArchiveHubData(
    version: 21,
    titleAr: 'وسائط وإشعارات نظام',
    heroAr:
        'أغنية شغالة، رسالة من سارة، وقنوات بأهمية معلنة — ٣ حقائق، مش ٣ كروت.',
    heroValue: '١:٤٢',
    heroCaptionAr: 'موضع «بيانو الغروب» من ٣:٥٨',
    rows: <SukoonArchiveRow>[
      SukoonArchiveRow('بطاقة وسائط', 'تشغيل وطابور', 'كلمات ومخرج صوت'),
      SukoonArchiveRow(
        'إشعار غني',
        'رد / تمت القراءة',
        'بهوية سكون، من غير توهج',
      ),
      SukoonArchiveRow(
        'قنوات وشارات',
        'أهمية وصوت واهتزاز',
        'معرض قنوات كدفتر',
      ),
    ],
    scoreBefore: 7,
    scoreAfter: 2,
    mainFixAr: 'ترويسة بتباعد حروف وسطر ١٫٤ اتصلحت',
  ),
  SukoonArchiveHubData(
    version: 20,
    titleAr: 'أسبوعك على الجزيرة',
    heroAr: 'ملخص أسبوعي واحد في الجزيرة بدل ٧ إشعارات متفرقة.',
    heroValue: '٧ أيام',
    heroCaptionAr: 'ملخص واحد، موعده ثابت، يقبل التأجيل',
    rows: <SukoonArchiveRow>[
      SukoonArchiveRow('ملخص أسبوعي', 'جزيرة واحدة', 'أرقام الأسبوع بسطور'),
      SukoonArchiveRow('حزمة صور', 'ثيم من صورتك', 'ألوان مستخرجة مش مخترعة'),
      SukoonArchiveRow('قفل وموسيقى', 'خلفية حية', 'زجاج فوق صورة حقيقية'),
      SukoonArchiveRow('إشعارات غنية', 'قنوات وشارات', 'أهمية معلنة لكل قناة'),
    ],
    scoreBefore: 8,
    scoreAfter: 2,
    mainFixAr: 'حبوب معلومات مكدسة بقت دفتر أسبوع',
  ),
  SukoonArchiveHubData(
    version: 19,
    titleAr: 'جزيرة بتتعلم منك',
    heroAr: 'كل فتح وتجاهل بيعدّل أولوية الجزيرة — والقرار مفسّر.',
    heroValue: '١٤ يوم',
    heroCaptionAr: 'نافذة التعلم قبل أول اقتراح قاعدة',
    rows: <SukoonArchiveRow>[
      SukoonArchiveRow('تعلم جزيرة', 'أولويات متكيفة', 'شرح عربي لكل تغيير'),
      SukoonArchiveRow('صور موسعة', 'ثيمات من صور', 'تباين مفحوص قبل التطبيق'),
      SukoonArchiveRow(
        'وصفات وكود',
        'توليد من وصفة',
        'كود يتراجع قبل ما يتلصق',
      ),
    ],
    scoreBefore: 8,
    scoreAfter: 2,
    mainFixAr: 'صفوف متطابقة بقت سطور بعتبات التعلم',
  ),
  SukoonArchiveHubData(
    version: 18,
    titleAr: 'جزيرة متعددة وصور ذكية',
    heroAr: 'نشاطان حيان في جزيرة واحدة من غير ما يزاحموا بعض.',
    heroValue: '٢ نشاط',
    heroCaptionAr: 'أولوية معلنة: الأقرب انتهاءً يتصدر',
    rows: <SukoonArchiveRow>[
      SukoonArchiveRow('جزيرة متعددة', 'أولوية سياقية', 'تمدد وانكماش محسوب'),
      SukoonArchiveRow('خلفية ذكية', 'من صورتك', 'زجاج فوق محتوى حقيقي'),
      SukoonArchiveRow('ودجت', 'أحجام مختلفة', 'مش شبكة مربعات متساوية'),
    ],
    scoreBefore: 7,
    scoreAfter: 2,
    mainFixAr: 'شبكة متساوية بقت امتدادات مختلفة',
  ),
  SukoonArchiveHubData(
    version: 17,
    titleAr: 'هدوء أكبر، كيتس أعمق',
    heroAr: 'بنك ومحفظة وصحة ونوم — كل كيت بسطره وموعدده، مش بلاطة.',
    heroValue: '٦ كيتس',
    heroCaptionAr: 'من بنك v2 لتعلّم v2، بهوية واحدة',
    rows: <SukoonArchiveRow>[
      SukoonArchiveRow('بنك ومحفظة', 'أرصدة وحركات', 'دفتر حركات بأوقاتها'),
      SukoonArchiveRow('صحة ونوم', 'نبض ومواعيد', 'أرقام من غير مقاييس وهمية'),
      SukoonArchiveRow('استوديو ثيمات', 'بريستات هادئة', 'مميز واحد لكل بريست'),
      SukoonArchiveRow('معرض وصفات', 'وصفة لكود', 'معاينة قبل التوليد'),
    ],
    scoreBefore: 8,
    scoreAfter: 2,
    mainFixAr: 'بلاطات كيتس متساوية بقت سطور محددة',
  ),
  SukoonArchiveHubData(
    version: 16,
    titleAr: 'هوية وجزيرة تمرير',
    heroAr: 'البتلة والبذرة الذهبية: علامة واحدة تتكرر، مش زخرفة في كل زر.',
    heroValue: '١ بذرة',
    heroCaptionAr: 'الذهبي micro-accent بس، والمميز sage',
    rows: <SukoonArchiveRow>[
      SukoonArchiveRow('هوية', 'بتلة وبذرة', 'زاوية ضيقة تتبع اتجاه القراءة'),
      SukoonArchiveRow('سفر وطعام', 'حجز وتوصيل', 'زجاج فوق خرائط وصور بس'),
      SukoonArchiveRow(
        'كاميرا وخرائط',
        'واجهات حية',
        'أسطح صلبة حوالين المحتوى',
      ),
      SukoonArchiveRow('استوديو جزيرة', 'إصدار ٥', 'حالات تمدد مصممة'),
    ],
    scoreBefore: 7,
    scoreAfter: 2,
    mainFixAr: 'بذرة مكررة كزخرفة اتقللت لعلامة واحدة',
  ),
  SukoonArchiveHubData(
    version: 15,
    titleAr: 'زجاج أعمق، انكسار محسوب',
    heroAr: 'الزجاج فوق صورة وخريطة وموسيقى — وعلى كروت المحتوى لأ.',
    heroValue: '٣ أسطح',
    heroCaptionAr: 'جزيرة ودوك وشيت: دي أماكن الزجاج الوظيفي',
    rows: <SukoonArchiveRow>[
      SukoonArchiveRow('معرض جزيرة', 'حالات حية', 'مكالمة وتشغيل ومؤقت'),
      SukoonArchiveRow(
        'عناصر زجاجية',
        'أزرار ومنزلقات',
        'توقيع سكون مش نسخة آيفون',
      ),
      SukoonArchiveRow('كيتس زجاجية', '٦ تطبيقات', 'موسيقى وصحة وبنك واجتماعي'),
    ],
    scoreBefore: 9,
    scoreAfter: 3,
    mainFixAr: 'زجاج زخرفي على كل كرت بقى وظيفي بس',
  ),
  SukoonArchiveHubData(
    version: 14,
    titleAr: 'جزيرة زجاجية، هوية سكون',
    heroAr: 'رئيسية v14 كانت أسوأ درجة سلوب: ١٣ من ٣٠. دي إعادة بنائها.',
    heroValue: '13 ← 2',
    heroCaptionAr: '٤ بلاطات متساوية وبطاقتا إحصاء بقوا بطل ودفتر',
    rows: <SukoonArchiveRow>[
      SukoonArchiveRow(
        'رئيسية زجاجية',
        'بطل واحد',
        'رقم اليوم أكبر بمرتين من اللي بعده',
      ),
      SukoonArchiveRow('محفظة زجاجية', 'سطور دفتر', 'حركات بأوقات ومبالغ'),
      SukoonArchiveRow('وكيل زجاجي', 'فقاعات صلبة', 'زجاج للجزيرة بس'),
      SukoonArchiveRow('إعدادات', 'قائمة حقائق', 'خط شعري بدل كرت في كرت'),
    ],
    scoreBefore: 13,
    scoreAfter: 2,
    mainFixAr: 'أسوأ شاشة اتعاد تكوينها: بطل ودفتر',
  ),
  SukoonArchiveHubData(
    version: 13,
    titleAr: 'هوية موقعة، من غير توهج',
    heroAr: 'التوهج اترفض واتشال نهائيًا — الهدوء المطفي هو الهوية.',
    heroValue: '٠ توهج',
    heroCaptionAr: 'عمق من الدرجة والخط الشعري، مش من الظلال الملونة',
    rows: <SukoonArchiveRow>[
      SukoonArchiveRow('عناصر موقعة', 'زر ومنزلق ومفتاح', 'حركة توقيع واحدة'),
      SukoonArchiveRow('رئيسية ومحفظة', 'أرقام محددة', 'من غير عناوين متدرجة'),
      SukoonArchiveRow(
        'وكيل وإعدادات',
        'نص صريح',
        'حالات كاملة: تحميل وفراغ وخطأ',
      ),
      SukoonArchiveRow('لوتي', 'معرض حركات', 'حركة تشرح حالة، مش زخرفة'),
    ],
    scoreBefore: 10,
    scoreAfter: 2,
    mainFixAr: 'بقايا توهج وعناوين عامة اتشالت',
  ),
  SukoonArchiveHubData(
    version: 12,
    titleAr: 'خطوط ومكتبات',
    heroAr: 'عربي بسطر ١٫٨ ومن غير تباعد حروف — قاعدة من v12 ولسه ثابتة.',
    heroValue: '١٫٨',
    heroCaptionAr: 'ارتفاع سطر الجسم العربي الأدنى في كل سكون',
    rows: <SukoonArchiveRow>[
      SukoonArchiveRow(
        'استوديو خطوط',
        'اقتران مقصود',
        'عرض وجسم، مش خط واحد لكل حاجة',
      ),
      SukoonArchiveRow(
        'مكتبات',
        'تكاملات معلنة',
        'محولات تحتاج إعدادك، بصراحة',
      ),
      SukoonArchiveRow('خرائط ومستندات', 'محتوى حقيقي', 'زجاج فوق خريطة بس'),
      SukoonArchiveRow('تقويم ورمز', 'إدخال دقيق', 'أهداف لمس ٤٤ على الأقل'),
    ],
    scoreBefore: 7,
    scoreAfter: 2,
    mainFixAr: 'تباعد حروف الترويسة اتشال من المصدر',
  ),
  SukoonArchiveHubData(
    version: 11,
    titleAr: 'فخامة هادئة، محتوى حقيقي',
    heroAr: 'أيقونات علامات حقيقية و٤٤ شعار مرخص — مش رسم يدوي مقلد.',
    heroValue: '٤٤ شعار',
    heroCaptionAr: 'من مجموعات مفتوحة الترخيص، بملفات نسبة',
    rows: <SukoonArchiveRow>[
      SukoonArchiveRow('استوديو برو', 'أدوات تصميم', 'أسطح صلبة وخط شعري'),
      SukoonArchiveRow('إيموجي', 'Fluent ثلاثي', 'محتوى، مش أيقونات واجهة'),
      SukoonArchiveRow('لوحة ألوان', 'مميز واحد', 'sage والذهبي بذرة بس'),
      SukoonArchiveRow(
        'تعاون ومزامنة',
        'حالات حقيقية',
        'تحميل وفراغ وخطأ مصممة',
      ),
    ],
    scoreBefore: 8,
    scoreAfter: 2,
    mainFixAr: 'ثلاثيات متطابقة بقت دفتر بصفوف متفاوتة',
  ),
];

/// Looks up a rebuilt hub by version (null when unknown).
SukoonArchiveHubData? sukoonArchiveHubV27(int version) {
  for (final SukoonArchiveHubData hub in sukoonArchiveHubsV27) {
    if (hub.version == version) return hub;
  }
  return null;
}

/// The rebuilt hub screen: editorial header, one wide tile, ledger
/// rows, and the audit score line. Solid surface throughout; the
/// only glass on screen is the host island/dock.
class SukoonArchiveHubScreenV27 extends StatelessWidget {
  const SukoonArchiveHubScreenV27({super.key, required this.data});
  final SukoonArchiveHubData data;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
        children: <Widget>[
          SukoonEditorialHeader(
            eyebrow: data.eyebrowAr,
            title: data.titleAr,
            lede: data.heroAr,
            numeral: '${data.version}',
          ),
          const SizedBox(height: 24),
          SukoonAsymmetricTile(
            span: SukoonTileSpan.wide,
            label: 'الرقم اللي يهم',
            value: data.heroValue,
            caption: data.heroCaptionAr,
          ),
          const SizedBox(height: 28),
          for (int i = 0; i < data.rows.length; i++)
            SukoonSpecimenRow(
              index: '${i + 1}'.padLeft(2, '0'),
              label: data.rows[i].label,
              value: data.rows[i].value,
              note: data.rows[i].note,
              showHairline: i != data.rows.length - 1,
            ),
          const SizedBox(height: 20),
          SukoonSpecimenRow(
            index: '00',
            label: 'درجة السلوب قبل / بعد',
            value: '${data.scoreBefore} ← ${data.scoreAfter} /30',
            note: data.mainFixAr,
            showHairline: false,
          ),
        ],
      ),
    );
  }
}
