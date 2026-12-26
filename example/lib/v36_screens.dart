import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v36 demo — mental-health/habits/journal kits +
// templates (kit map 18/18), morning voice-delay learning,
// multi-singer karaoke, consented pricing, legacy recompose.
// Solid surfaces, glass only island pill, one sage accent,
// gold seed micro, Arabic line-height 1.8. Sample declared.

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

void _snack(BuildContext context, String m) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m)));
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
    SukoonIslandPillV28(
      textAr: pill,
      palette: dark ? SukoonV28Palette.darkPalette : SukoonV28Palette.light,
    ),
    const SizedBox(height: 24),
    SukoonEditorialHeaderV28(
      eyebrow: eyebrow,
      title: title,
      lede: lede,
      numeral: '36',
      palette: dark ? SukoonV28Palette.darkPalette : SukoonV28Palette.light,
    ),
    const SizedBox(height: 24),
  ],
);

class V36MentalScreen extends StatelessWidget {
  const V36MentalScreen({super.key});
  @override
  Widget build(BuildContext context) => _page(<Widget>[
    _head(
      'v36 — صحة نفسية بدفتر، مش رعاية طبية',
      'سكون · الإصدار ٣٦ · صحة نفسية',
      'مزاجك بالألف وتنفسك بالدورة الكاملة',
      'بيانات تجريبية معلنة. ده دفتر متابعة ذاتية، مش تشخيص ولا علاج، ومفيش مختص بيتنبه من هنا.',
    ),
    SizedBox(
      height: 1700,
      child: SukoonMentalHealthKitV36(onEventAr: (m) => _snack(context, m)),
    ),
  ]);
}

class V36HabitsScreen extends StatelessWidget {
  const V36HabitsScreen({super.key});
  @override
  Widget build(BuildContext context) => _page(<Widget>[
    _head(
      'v36 — عادات بسلاسل وإنجاز بالألف',
      'سكون · الإصدار ٣٦ · عادات',
      'كل عادة بسلسلتها وهدفها الأسبوعي',
      'الإنجاز محسوب من الأيام المسجلة على المتوقعة، والتذكير الجاي مشتق من دقيقة معلنة — الجدولة على التطبيق.',
    ),
    SizedBox(
      height: 1700,
      child: SukoonHabitsKitV36(onEventAr: (m) => _snack(context, m)),
    ),
  ]);
}

class V36JournalScreen extends StatelessWidget {
  const V36JournalScreen({super.key});
  @override
  Widget build(BuildContext context) => _page(<Widget>[
    _head(
      'v36 — يوميات كلماتها محسوبة من نصها',
      'سكون · الإصدار ٣٦ · يوميات',
      'كل مدخل بكلماته ووسومه وحصصها',
      'عدد الكلمات مشتق من النص نفسه، وحصص الوسوم مجموعها ١٠٠٠٠ بالضبط.',
    ),
    SizedBox(
      height: 1700,
      child: SukoonJournalKitV36(
        dark: true,
        onEventAr: (m) => _snack(context, m),
      ),
    ),
  ], dark: true);
}

class V36TemplatesScreen extends StatelessWidget {
  const V36TemplatesScreen({super.key});
  @override
  Widget build(BuildContext context) => _page(<Widget>[
    _head(
      'v36 — ثلاثة قوالب جديدة وخريطة ١٨ من ١٨',
      'سكون · الإصدار ٣٦ · قوالب',
      'صحة نفسية وعادات ويوميات كمشاريع كاملة',
      'كل قالب ٢٢ ملفًا مثبّت على v36.0.0 بأيقونات حقيقية وحسابات دقيقة.',
    ),
    SukoonTemplatesCardV36(
      projects: SukoonTemplatesV36.generateAll(),
      onTemplateTap: (t) =>
          _snack(context, 'قالب ${t.labelAr} جاهز كمشروع كامل'),
    ),
  ]);
}

class V36SmartScreen extends StatelessWidget {
  const V36SmartScreen({super.key});
  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    Widget row(String i, String label, String value, String note) =>
        SukoonLedgerRowV28(index: i, label: label, value: value, note: note);
    return _page(<Widget>[
      _head(
        'v36 — صوت يتعلم وكاراوكي جماعي وتسعير بموافقة',
        'سكون · الإصدار ٣٦ · ذكاء',
        'تأجيل الصوت بقى له نافذة شخصية',
        'رد فعلك على التأجيل بيعلّم نافذة صوت بثقة بالألف، والهدوء ما بيتكسرش أبدًا والعاجل بيعدي الكل.',
      ),
      const SukoonHeroTileV28(
        label: 'نافذة الصوت الشخصية',
        value: '٧:٤٠ ص',
        caption: 'مركز متعلم من ردود الفعل — عينة معلنة',
      ),
      const SizedBox(height: 28),
      row(
        '01',
        'تعلّم تأجيل الصوت',
        'ثقة بالألف',
        'اضمحلال ١٤ يوم ومساهمات معلنة سطر سطر',
      ),
      row(
        '02',
        'كاراوكي متعدد المغنيين',
        'مسار لكل مغني',
        'محاذاة رتيبة وإزاحة وانجراف وتصدير DAW',
      ),
      row(
        '03',
        'تسعير بموافقة الجمهور',
        'سقف معلن',
        'من غير موافقة حية السعر هو الأساس بالضبط',
      ),
      row(
        '04',
        'سجل تدقيق التسعير',
        'قابل للتصدير',
        'كل حركة ورفض متسجل بشرحه',
      ),
      const SizedBox(height: 24),
      Text(
        'المنطق نقي في المكتبة؛ الصوت والنبضات والموافقات من التطبيق المضيف.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
    ]);
  }
}

class V36LegacyScreen extends StatelessWidget {
  const V36LegacyScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      SukoonLegacyLedgerScreenV36(data: sukoonLegacyScreensV36.first);
}

class V36LegacyWalletScreen extends StatelessWidget {
  const V36LegacyWalletScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      SukoonLegacyLedgerScreenV36(data: sukoonLegacyScreensV36[1]);
}

class V36HubScreen extends StatelessWidget {
  const V36HubScreen({super.key, this.extraTiles = const <Widget>[]});
  final List<Widget> extraTiles;
  @override
  Widget build(BuildContext context) {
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
    return _page(<Widget>[
      _head(
        'v36 — جيل كيتس تالت وخريطة ١٨ من ١٨',
        'سكون · الإصدار ٣٦ · ضد السلوب',
        'صحة نفسية وعادات ويوميات بدفتر هادي',
        'كل رقم من حالته، والقديم الأسوأ اتعاد تكوينه: قفل ومحفظة من غير حقل توهج.',
      ),
      SukoonHeroTileV28(
        label: 'تغطية قوالب الكيتس',
        value: SukoonKitMapV36.coverageLabel,
        caption: 'ثلاثة كيتس جداد بقوالبهم — اضغط تفتح',
        onTap: () => _push(context, 'قوالب v36', const V36TemplatesScreen()),
      ),
      const SizedBox(height: 28),
      row(
        '01',
        'صحة نفسية',
        'مزاج بالألف',
        'تنفس ودعم وإخلاء صريح: مش رعاية طبية',
        const V36MentalScreen(),
      ),
      row(
        '02',
        'عادات',
        'سلاسل حية',
        'إنجاز بالألف وتذكير مشتق',
        const V36HabitsScreen(),
      ),
      row(
        '03',
        'يوميات داكنة',
        'كلمات محسوبة',
        'وسوم بحصص ١٠٠٠٠ بالضبط',
        const V36JournalScreen(),
      ),
      row(
        '04',
        'ذكاء v36',
        'صوت وكاراوكي وتسعير',
        'نافذة شخصية وموافقة جمهور',
        const V36SmartScreen(),
      ),
      row(
        '05',
        'قفل قديم معاد',
        '55.8 ← دفتر',
        'أسوأ ملف سلوب اتعاد تكوينه',
        const V36LegacyScreen(),
      ),
      row(
        '06',
        'محفظة قديمة معادة',
        '45.8 ← دفتر',
        'رصيد وحركات من غير تدرج',
        const V36LegacyWalletScreen(),
        last: extraTiles.isEmpty,
      ),
      ...extraTiles,
    ]);
  }
}
