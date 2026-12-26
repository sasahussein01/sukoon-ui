import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v39 demo — cinema/books/museums kits + templates
// (kit map 27/27), morning channel timing, audience-vote live
// karaoke, fairness-learned pricing threshold, signature-
// home-dark legacy recompose. Solid surfaces, glass only
// island pill, one sage accent, gold seed micro, Arabic
// line-height 1.8. Sample data declared.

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
      numeral: '39',
      palette: dark ? SukoonV28Palette.darkPalette : SukoonV28Palette.light,
    ),
    const SizedBox(height: 24),
  ],
);

class V39CinemaScreen extends StatelessWidget {
  const V39CinemaScreen({super.key});
  @override
  Widget build(BuildContext context) => _page(<Widget>[
    _head(
      'v39 — سينما بتقييم مصدره معلن',
      'سكون · الإصدار ٣٩ · كيتس',
      'سينما بدفتر هادي',
      'إشغال ٧٢٧ بالألف وحجوزات بالقرش الكامل — التقييم مصدره مكتوب ومش ضمان، والدفتر مش بيحجز ومش بيدفع.',
    ),
    SizedBox(
      height: 1700,
      child: SukoonCinemaKitV39(onEventAr: (m) => _snack(context, m)),
    ),
  ]);
}

class V39BooksScreen extends StatelessWidget {
  const V39BooksScreen({super.key});
  @override
  Widget build(BuildContext context) => _page(<Widget>[
    _head(
      'v39 — كتب بتقدم وإعارة بموعد',
      'سكون · الإصدار ٣٩ · كيتس',
      'رفك، صفحة صفحة',
      'اتقرا ٦٥١ بالألف من الرف، والإعارة بموعد استحقاق محسوب بالأيام — مش إشعار مكتبة.',
    ),
    SizedBox(
      height: 1700,
      child: SukoonBooksKitV39(onEventAr: (m) => _snack(context, m)),
    ),
  ]);
}

class V39MuseumsScreen extends StatelessWidget {
  const V39MuseumsScreen({super.key});
  @override
  Widget build(BuildContext context) => _page(<Widget>[
    _head(
      'v39 — متاحف بزيارات وتذاكر بموعد',
      'سكون · الإصدار ٣٩ · كيتس',
      'متاحف من غير زحمة',
      'اتزار ٥٠٠ بالألف من المعروضات، والتذاكر بموعد دخول وبالقرش — مش ضمان دخول.',
      dark: true,
    ),
    SizedBox(
      height: 1700,
      child: SukoonMuseumsKitV39(
        dark: true,
        onEventAr: (m) => _snack(context, m),
      ),
    ),
  ], dark: true);
}

class V39TemplatesScreen extends StatelessWidget {
  const V39TemplatesScreen({super.key});
  @override
  Widget build(BuildContext context) => _page(<Widget>[
    _head(
      'v39 — ثلاثة قوالب جديدة وخريطة ٢٧ من ٢٧',
      'سكون · الإصدار ٣٩ · قوالب',
      'سينما وكتب ومتاحف كمشاريع كاملة',
      'كل قالب ٢٢ ملفًا مثبّت على v39.0.0 بأيقونات حقيقية وحسابات دقيقة.',
    ),
    SukoonTemplatesCardV39(
      projects: SukoonTemplatesV39.generateAll(),
      onTemplateTap: (t) =>
          _snack(context, 'قالب ${t.labelAr} جاهز كمشروع كامل'),
    ),
    const SizedBox(height: 28),
    const SukoonKitMapCardV39(),
  ]);
}

class V39SmartScreen extends StatelessWidget {
  const V39SmartScreen({super.key});
  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    final lines = SukoonSmartSampleV39.summaryLinesAr();
    return _page(<Widget>[
      _head(
        'v39 — توقيت لكل قناة وتصويت جمهور وعتبة تتعلم',
        'سكون · الإصدار ٣٩ · ذكاء',
        'كل قناة في وقتها',
        'إزاحة كل قناة بتتعلم من رد فعلك، والجمهور بيصوّت بصمت، والعتبة بتتعلم من عدالة اللي فات — والهدوء ما بيتكسرش والعاجل بيعدي الكل.',
      ),
      const SukoonHeroTileV28(
        label: 'خريطة الكيتس',
        value: '27/27',
        caption: 'سينما وكتب ومتاحف كملوا الخريطة — عينة تجريبية',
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

class V39SignatureScreen extends StatelessWidget {
  const V39SignatureScreen({super.key});
  @override
  Widget build(BuildContext context) => _page(<Widget>[
    _head(
      'v39 — بيت التوقيع الداكن القديم اتعاد تكوينه',
      'سكون · الإصدار ٣٩ · قديم معاد',
      'البيت دفتر، مش توهج',
      'أسوأ شاشة قديمة باقية بقت سطحًا صلبًا وسطور دفتر وبذرة ذهبية صغيرة.',
      dark: true,
    ),
    SizedBox(
      height: 1500,
      child: SukoonLegacySignatureHomeDarkV39(
        onEventAr: (m) => _snack(context, m),
      ),
    ),
  ], dark: true);
}

class V39HubScreen extends StatelessWidget {
  const V39HubScreen({super.key, this.extraTiles = const <Widget>[]});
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
        'v39 — جيل كيتس سادس وخريطة ٢٧ من ٢٧',
        'سكون · الإصدار ٣٩ · ضد السلوب',
        'سينما وكتب ومتاحف بدفتر هادي',
        'كل رقم من حالته، وأسوأ بيت توقيع داكن قديم اتعاد تكوينه دفترًا صلبًا.',
      ),
      SukoonHeroTileV28(
        label: 'تغطية قوالب الكيتس',
        value: SukoonKitMapV39.coverageLabel,
        caption: 'ثلاثة كيتس جداد بقوالبهم — اضغط تفتح',
        onTap: () => _push(context, 'قوالب v39', const V39TemplatesScreen()),
      ),
      const SizedBox(height: 28),
      row(
        '01',
        'سينما',
        '٧٢٧ بالألف إشغال',
        'تقييم مصدره معلن وحجوزات بالقرش',
        const V39CinemaScreen(),
      ),
      row(
        '02',
        'كتب',
        '٦٥١ بالألف مقروء',
        'تقدم بالألف وإعارة بموعد استحقاق',
        const V39BooksScreen(),
      ),
      row(
        '03',
        'متاحف داكنة',
        '٥٠٠ بالألف اتزار',
        'معروضات وتذاكر دخول بموعد',
        const V39MuseumsScreen(),
      ),
      row(
        '04',
        'ذكاء v39',
        'توقيت وتصويت وعتبة',
        'قنوات صبح وكاراوكي جمهور وتسعير يتعلم',
        const V39SmartScreen(),
      ),
      row(
        '05',
        'بيت توقيع معاد',
        '46.1 ← دفتر',
        'سطح صلب وسطور بدل توهج',
        const V39SignatureScreen(),
        last: extraTiles.isEmpty,
      ),
      ...extraTiles,
    ]);
  }
}
