import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v38 demo — games/podcast/social-maps kits +
// templates (kit map 24/24), morning channel learning, live
// karaoke role switching, adaptive collective pricing +
// fairness comparison, sunset-dark legacy recompose.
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
      numeral: '38',
      palette: dark ? SukoonV28Palette.darkPalette : SukoonV28Palette.light,
    ),
    const SizedBox(height: 24),
  ],
);

class V38GamesScreen extends StatelessWidget {
  const V38GamesScreen({super.key});
  @override
  Widget build(BuildContext context) => _page(<Widget>[
    _head(
      'v38 — ألعاب بنقاط وسلاسل محسوبة',
      'سكون · الإصدار ٣٨ · كيتس',
      'ألعاب بدفتر هادي',
      '٨ جلسات و٩٬٦٣٠ من ١١٬٦٠٠ نقطة — ٨٣٠ بالألف، وسلسلة ٦ أيام وإنجازات محسوبة من السجل.',
    ),
    SizedBox(height: 1700, child: SukoonGamesKitV38(onEventAr: (m) => _snack(context, m))),
  ]);
}

class V38PodcastScreen extends StatelessWidget {
  const V38PodcastScreen({super.key});
  @override
  Widget build(BuildContext context) => _page(<Widget>[
    _head(
      'v38 — بودكاست بمواضع وميزانية تخزين',
      'سكون · الإصدار ٣٨ · كيتس',
      'بودكاست من غير زحمة',
      'اتسمع ٦٣٨ بالألف من الحلقات، والتنزيلات ضد ميزانية بالبايت الصحيح. الصوت نفسه من محوّل المضيف.',
    ),
    SizedBox(height: 1700, child: SukoonPodcastKitV38(onEventAr: (m) => _snack(context, m))),
  ]);
}

class V38SocialMapsScreen extends StatelessWidget {
  const V38SocialMapsScreen({super.key});
  @override
  Widget build(BuildContext context) => _page(<Widget>[
    _head(
      'v38 — خرائط اجتماعية والمشاركة مقفولة',
      'سكون · الإصدار ٣٨ · كيتس',
      'أماكنك، بخصوصيتك',
      'المشاركة مقفولة افتراضيًا ونصف قطر تقريبي ٥٠٠ متر — مفيش إحداثيات دقيقة في الحالة أصلًا.',
      dark: true,
    ),
    SizedBox(height: 1700, child: SukoonSocialMapsKitV38(dark: true, onEventAr: (m) => _snack(context, m))),
  ], dark: true);
}

class V38TemplatesScreen extends StatelessWidget {
  const V38TemplatesScreen({super.key});
  @override
  Widget build(BuildContext context) => _page(<Widget>[
    _head(
      'v38 — ثلاثة قوالب جديدة وخريطة ٢٤ من ٢٤',
      'سكون · الإصدار ٣٨ · قوالب',
      'ألعاب وبودكاست وخرائط كمشاريع كاملة',
      'كل قالب ٢٢ ملفًا مثبّت على v38.0.0 بأيقونات حقيقية وحسابات دقيقة.',
    ),
    SukoonTemplatesCardV38(
      projects: SukoonTemplatesV38.generateAll(),
      onTemplateTap: (t) =>
          _snack(context, 'قالب ${t.labelAr} جاهز كمشروع كامل'),
    ),
  ]);
}

class V38SmartScreen extends StatelessWidget {
  const V38SmartScreen({super.key});
  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    final lines = SukoonSmartSampleV38.summaryLinesAr();
    return _page(<Widget>[
      _head(
        'v38 — قناة صبح تتعلم وتبديل حي وعتبة تتكيف',
        'سكون · الإصدار ٣٨ · ذكاء',
        'الجزيرة كسبت الصوت',
        'فتح الجزيرة وتجاهل الصوت علّموا القناة المفضلة بثقة معلنة، والهدوء ما بيتكسرش والعاجل بيعدي الكل.',
      ),
      const SukoonHeroTileV28(
        label: 'قناة الصبح المفضلة',
        value: 'الجزيرة بس',
        caption: 'ثقة ٨٧٪ من سجل معلن — عينة تجريبية',
      ),
      const SizedBox(height: 28),
      for (var i = 0; i < lines.length; i++)
        SukoonLedgerRowV28(
          index: (i + 1).toString().padLeft(2, '0'),
          label: lines[i],
          value: '',
          note: '',
          showHairline: i < lines.length - 1,
        ),
      const SizedBox(height: 24),
      Text(
        'المنطق نقي في المكتبة؛ الصوت والجزيرة والموافقات من التطبيق المضيف.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
    ]);
  }
}

class V38SunsetScreen extends StatelessWidget {
  const V38SunsetScreen({super.key});
  @override
  Widget build(BuildContext context) => _page(<Widget>[
    _head(
      'v38 — غروب داكن قديم اتعاد تكوينه',
      'سكون · الإصدار ٣٨ · قديم معاد',
      'الغروب رقم، مش حقل برتقالي',
      '٤٤ دقيقة بعد غروب معلن، وسطور دفتر بدل التدرجات والبلاطات المتساوية.',
      dark: true,
    ),
    SizedBox(
      height: 1500,
      child: SukoonLegacySunsetDarkV38(
        onEventAr: (m) => _snack(context, m),
      ),
    ),
  ], dark: true);
}

class V38HubScreen extends StatelessWidget {
  const V38HubScreen({super.key, this.extraTiles = const <Widget>[]});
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
        'v38 — جيل كيتس خامس وخريطة ٢٤ من ٢٤',
        'سكون · الإصدار ٣٨ · ضد السلوب',
        'ألعاب وبودكاست وخرائط بدفتر هادي',
        'كل رقم من حالته، وأسوأ غروب داكن قديم اتعاد تكوينه دفترًا صلبًا.',
      ),
      SukoonHeroTileV28(
        label: 'تغطية قوالب الكيتس',
        value: SukoonKitMapV38.coverageLabel,
        caption: 'ثلاثة كيتس جداد بقوالبهم — اضغط تفتح',
        onTap: () => _push(context, 'قوالب v38', const V38TemplatesScreen()),
      ),
      const SizedBox(height: 28),
      row(
        '01',
        'ألعاب',
        '٨٣٠ بالألف',
        'نقاط وسلاسل وإنجازات من السجل',
        const V38GamesScreen(),
      ),
      row(
        '02',
        'بودكاست',
        '٦٣٨ بالألف',
        'مواضع وطابور وميزانية تخزين بالبايت',
        const V38PodcastScreen(),
      ),
      row(
        '03',
        'خرائط اجتماعية داكنة',
        'مشاركة مقفولة',
        'نصف قطر تقريبي ومن غير إحداثيات دقيقة',
        const V38SocialMapsScreen(),
      ),
      row(
        '04',
        'ذكاء v38',
        'قناة وتبديل وعتبة',
        'جزيرة ضد صوت وكاراوكي حي وتسعير يتكيف',
        const V38SmartScreen(),
      ),
      row(
        '05',
        'غروب داكن معاد',
        '46.3 ← دفتر',
        'الغروب رقم وسطور بدل تدرجات',
        const V38SunsetScreen(),
        last: extraTiles.isEmpty,
      ),
      ...extraTiles,
    ]);
  }
}
