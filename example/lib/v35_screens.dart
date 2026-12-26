import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v35 demo — local-AI/privacy/offline kits + templates
// (kit map 15/15), morning voice+island plan, karaoke auto-
// alignment + DAW word markers, dynamic seat pricing + adjacent
// waitlist, per-kit slop scores. Solid surfaces, glass only in
// island pills, one sage accent, gold seed micro only, Arabic
// line-height 1.8, no letter-spacing on Arabic. Sample declared.

void _push(BuildContext context, String title, Widget screen) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => Scaffold(
        extendBody: true,
        appBar: AppBar(title: Text(title)),
        body: screen,
      ),
    ),
  );
}

void _snack(BuildContext context, String messageAr) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(messageAr)));
}

Widget _page(List<Widget> children, {bool dark = false}) {
  final palette = dark ? SukoonV28Palette.darkPalette : SukoonV28Palette.light;
  return ColoredBox(
    color: palette.background,
    child: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
        children: children,
      ),
    ),
  );
}

Widget _head(
  String pill,
  String eyebrow,
  String title,
  String lede, {
  bool dark = false,
}) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: <Widget>[
    SukoonIslandPillV28(textAr: pill),
    const SizedBox(height: 24),
    SukoonEditorialHeaderV28(
      eyebrow: eyebrow,
      title: title,
      lede: lede,
      numeral: '35',
      palette: dark ? SukoonV28Palette.darkPalette : SukoonV28Palette.light,
    ),
    const SizedBox(height: 24),
  ],
);

class V35LocalAiScreen extends StatelessWidget {
  const V35LocalAiScreen({super.key});
  @override
  Widget build(BuildContext context) => _page(<Widget>[
    _head(
      'v35 — ذكاء على الجهاز، والسرعة موسومة بمصدرها',
      'سكون · الإصدار ٣٥ · ذكاء محلي',
      'نماذج على جهازك وأرقام ما بتتخترعش',
      'بيانات تجريبية معلنة: حجم النموذج بالميجا الصحيحة، '
          'والتقدم بالألف، والسرعة مقاسة أو مقدّرة أو غير '
          'معروفة — الوسم ماشي مع الرقم دايمًا.',
    ),
    SizedBox(
      height: 1600,
      child: SukoonLocalAiKitV35(onEventAr: (m) => _snack(context, m)),
    ),
  ]);
}

class V35PrivacyScreen extends StatelessWidget {
  const V35PrivacyScreen({super.key});
  @override
  Widget build(BuildContext context) => _page(<Widget>[
    _head(
      'v35 — خصوصية بدفتر: أذونات وبيانات وطلبات',
      'سكون · الإصدار ٣٥ · خصوصية',
      'كل بايت محسوب وكل طلب له حالة معلنة',
      'جرد بيانات بالبايت الصحيح وحصص مجموعها ١٠٠٠٠ '
          'بالضبط، وطلبات تصدير وحذف ما بتقفزش فوق '
          'حالاتها — والمرفوض بيتقال باسمه.',
      dark: true,
    ),
    SizedBox(
      height: 1600,
      child: SukoonPrivacyKitV35(
        dark: true,
        onEventAr: (m) => _snack(context, m),
      ),
    ),
  ], dark: true);
}

class V35OfflineScreen extends StatelessWidget {
  const V35OfflineScreen({super.key});
  @override
  Widget build(BuildContext context) => _page(<Widget>[
    _head(
      'v35 — أوفلاين بطابور مزامنة وميزانية تخزين',
      'سكون · الإصدار ٣٥ · دون اتصال',
      'اللي مستني المزامنة معدود بالعنصر والبايت',
      'تعارضات باختيارات صريحة، وميزانية حصصها ١٠٠٠٠ '
          'بالضبط، وإعادة محاولة بجدول معلن — النقل نفسه '
          'على التطبيق المضيف.',
    ),
    SizedBox(
      height: 1600,
      child: SukoonOfflineKitV35(onEventAr: (m) => _snack(context, m)),
    ),
  ]);
}

class V35TemplatesScreen extends StatelessWidget {
  const V35TemplatesScreen({super.key});
  @override
  Widget build(BuildContext context) => _page(<Widget>[
    _head(
      'v35 — ثلاثة قوالب جديدة وخريطة ١٥ من ١٥',
      'سكون · الإصدار ٣٥ · قوالب',
      'ذكاء محلي وخصوصية وأوفلاين كمشاريع كاملة',
      'كل قالب ٢٢ ملفًا مثبّت على v35.0.0 بأيقونات '
          'حقيقية وحسابات دقيقة، والخريطة بتتحقق ضد '
          'كتالوجات v30 لحد v35.',
    ),
    SukoonTemplatesCardV35(
      projects: SukoonTemplatesV35.generateAll(),
      onTemplateTap: (t) =>
          _snack(context, 'قالب ${t.labelAr} جاهز كمشروع كامل'),
    ),
    const SizedBox(height: 24),
    const SizedBox(height: 1700, child: SukoonKitMapCardV35()),
  ]);
}

class V35MorningScreen extends StatelessWidget {
  const V35MorningScreen({super.key});
  @override
  Widget build(BuildContext context) => _page(<Widget>[
    _head(
      'v35 — محاكاة الأسبوع بقت خطة صوت وجزيرة',
      'سكون · الإصدار ٣٥ · صبح يتعلم',
      'خطة واحدة: صوت هادي وحبة جزيرة بمواعيد',
      'الصوت ما بيتكلمش في الهدوء أبدًا — يتأجل أو '
          'يتلغي بإعلان عربي، والخطة توقع ما بتتطبقش '
          'غير بيدك، والعاجل بيعدّي الكل دايمًا.',
    ),
    SukoonMorningVoiceIslandCardV35(
      plan: SukoonMorningVoiceIslandPlanV35.demo(),
      onApply: () => _snack(context, 'اتطبقت خطة الصبح'),
      onKeepUnapplied: () => _snack(context, 'فضلت الخطة توقعًا بس'),
    ),
  ]);
}

class V35KaraokeScreen extends StatelessWidget {
  const V35KaraokeScreen({super.key});
  @override
  Widget build(BuildContext context) => _page(<Widget>[
    _head(
      'v35 — محاذاة كلمات تلقائية من نبضات المضيف',
      'سكون · الإصدار ٣٥ · دويتو',
      'كل كلمة موسومة: مقاسة أو تقدير معلن',
      'المضيف يدي نبضات التسجيل والمكتبة تحاذي '
          'الكلمات بثقة بالألف، والشاذ مرفوض بسببه، '
          'وتصدير DAW بعلامة لكل كلمة من غير صوت مخترع.',
    ),
    SukoonAutoAlignedKaraokeCardV35(
      result: SukoonAutoAlignedKaraokeV35.demo(),
      onExportDaw: () => _snack(context, 'مشروع DAW بعلامات الكلمات جاهز'),
    ),
  ]);
}

class V35PricingScreen extends StatelessWidget {
  const V35PricingScreen({super.key});
  @override
  Widget build(BuildContext context) => _page(<Widget>[
    _head(
      'v35 — تسعير ديناميكي ما يعدّيش سقفه أبدًا',
      'سكون · الإصدار ٣٥ · جمهور ومقاعد',
      'حدود معلنة وانتظار لمقاعد متجاورة فعلًا',
      'السعر بيتحرك جوه حد أدنى وأقصى منشورين بالقرش، '
          'وكل حركة متسجلة بشرحها، والعرض بيحجز بلوك '
          'متجاور حقيقي بسعر مقفول وقت العرض.',
    ),
    SukoonDynamicSeatPricingCardV35(
      pricing: SukoonDynamicSeatPricingV35.demo(),
      waitlist: SukoonAdjacentSeatWaitlistV35.demo(),
      onJoinWaitlist: () => _snack(context, 'انضميت لانتظار المقاعد المتجاورة'),
    ),
  ]);
}

class V35SlopScreen extends StatelessWidget {
  const V35SlopScreen({super.key});
  @override
  Widget build(BuildContext context) => _page(<Widget>[
    _head(
      'v35 — درجات سلوب لكل كيت، والتدهور بيتنبه',
      'سكون · الإصدار ٣٥ · ضد السلوب',
      'كل كيت له درجته واتجاهه، وغير المصنّف محسوب',
      'متوسط وأسوأ ملف لكل كيت مقابل القياس اللي قبله، '
          'وتنبيه لو المتوسط قفز أو ملف عدّى بوابة '
          'الشحن — والتقديرات بره الحساب دايمًا.',
    ),
    SukoonSlopKitScoresCardV35(report: SukoonSlopKitScoresV35.demo()),
  ]);
}

/// v35 hub leading the demo.
class V35HubScreen extends StatelessWidget {
  const V35HubScreen({super.key, this.extraTiles = const <Widget>[]});
  final List<Widget> extraTiles;

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    Widget row(
      String i,
      String label,
      String value,
      String note,
      Widget screen, {
      bool last = false,
    }) => SukoonLedgerRowV28(
      index: i,
      label: label,
      value: value,
      note: note,
      showHairline: !last,
      onTap: () => _push(context, label, screen),
    );
    return ColoredBox(
      color: palette.background,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
          children: <Widget>[
            const SukoonIslandPillV28(
              textAr: 'v35 — جيل كيتس جديد وخريطة ١٥ من ١٥',
            ),
            const SizedBox(height: 24),
            const SukoonEditorialHeaderV28(
              eyebrow: 'سكون · الإصدار ٣٥ · ضد السلوب',
              title: 'ذكاء محلي وخصوصية وأوفلاين بدفتر هادي',
              lede:
                  'كل رقم من حالته: سرعة موسومة بمصدرها، '
                  'حصص مجموعها ١٠٠٠٠، وسعر ما يعدّيش سقفه.',
              numeral: '35',
            ),
            const SizedBox(height: 24),
            SukoonHeroTileV28(
              label: 'تغطية قوالب الكيتس',
              value: SukoonKitMapV35.coverageLabel,
              caption: 'ثلاثة كيتس جداد بقوالبهم — اضغط تفتح',
              onTap: () =>
                  _push(context, 'قوالب v35', const V35TemplatesScreen()),
            ),
            const SizedBox(height: 28),
            row(
              '01',
              'ذكاء محلي على الجهاز',
              'سرعة موسومة',
              'مقاسة أو مقدّرة أو غير معروفة بصراحة',
              const V35LocalAiScreen(),
            ),
            row(
              '02',
              'خصوصية بدفتر كامل',
              'بالبيت الصحيح',
              'أذونات وجرد وطلبات تصدير وحذف',
              const V35PrivacyScreen(),
            ),
            row(
              '03',
              'أوفلاين ومزامنة',
              'طابور معدود',
              'تعارضات وميزانية وإعادة محاولة معلنة',
              const V35OfflineScreen(),
            ),
            row(
              '04',
              'قوالب v35 وخريطة ١٥ من ١٥',
              'ثلاثة مشاريع',
              '٢٢ ملفًا لكل قالب وأيقونات حقيقية',
              const V35TemplatesScreen(),
            ),
            row(
              '05',
              'خطة صبح: صوت وجزيرة',
              'توقع معلن',
              'ما بتتطبقش غير بيدك والعاجل بيعدّي الكل',
              const V35MorningScreen(),
            ),
            row(
              '06',
              'محاذاة كاراوكي تلقائية',
              'كلمة كلمة',
              'مقاسة أو تقدير موسوم وDAW بعلامات',
              const V35KaraokeScreen(),
            ),
            row(
              '07',
              'تسعير ديناميكي بحدود',
              'بالقرش',
              'سقف ما يتعداش وانتظار متجاور',
              const V35PricingScreen(),
            ),
            row(
              '08',
              'درجات سلوب لكل كيت',
              'اتجاهات',
              'تنبيه تدهور وغير المصنّف محسوب',
              const V35SlopScreen(),
              last: extraTiles.isEmpty,
            ),
            if (extraTiles.isNotEmpty) ...<Widget>[
              const SizedBox(height: 28),
              Row(
                children: <Widget>[
                  Text(
                    'باقي الإصدارات',
                    style: SukoonTypeScaleV26.title(palette.ink),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(height: 1, color: palette.hairline),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...extraTiles,
            ],
          ],
        ),
      ),
    );
  }
}
