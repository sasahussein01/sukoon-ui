import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v37 demo — social-travel/language/kitchen kits +
// templates (kit map 21/21), morning voice island plan, group
// karaoke roles, collective-consent pricing, emoji recompose.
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
      numeral: '37',
      palette: dark ? SukoonV28Palette.darkPalette : SukoonV28Palette.light,
    ),
    const SizedBox(height: 24),
  ],
);

class V37SocialTravelScreen extends StatelessWidget {
  const V37SocialTravelScreen({super.key});
  @override
  Widget build(BuildContext context) => _page(<Widget>[
    _head(
      'v37 — سفر جماعي بتسوية مجموعها صفر',
      'سكون · الإصدار ٣٧ · سفر جماعي',
      'كل مصروف متقسم وباقي القروش معلن',
      'بيانات تجريبية معلنة. الدفتر بيحسب التسوية بس — مش بينقل فلوس ومش بيشارك موقع حد.',
    ),
    SizedBox(
      height: 1700,
      child: SukoonSocialTravelKitV37(onEventAr: (m) => _snack(context, m)),
    ),
  ]);
}

class V37LanguageScreen extends StatelessWidget {
  const V37LanguageScreen({super.key});
  @override
  Widget build(BuildContext context) => _page(<Widget>[
    _head(
      'v37 — تعلم لغة بصناديق واحتفاظ بالألف',
      'سكون · الإصدار ٣٧ · تعلم لغة',
      'بطاقاتك في صناديق ومراجعتك بموعدها',
      'الاحتفاظ والإتقان محسوبين من إجاباتك المسجلة — وده مش مستوى معتمد من أي جهة.',
    ),
    SizedBox(
      height: 1700,
      child: SukoonLanguageLearningKitV37(
        onEventAr: (m) => _snack(context, m),
      ),
    ),
  ]);
}

class V37KitchenScreen extends StatelessWidget {
  const V37KitchenScreen({super.key});
  @override
  Widget build(BuildContext context) => _page(<Widget>[
    _head(
      'v37 — مطبخ بالجرام وناقص معلن',
      'سكون · الإصدار ٣٧ · مطبخ',
      'وصفاتك ومخزونك وتسوقك في دفتر واحد',
      'الطبخ بيخصم من المخزون أو يرفض بالاسم لو ناقص — والدفتر مش بيحكم على سلامة الأكل.',
    ),
    SizedBox(
      height: 1700,
      child: SukoonKitchenKitV37(dark: true, onEventAr: (m) => _snack(context, m)),
    ),
  ], dark: true);
}

class V37TemplatesScreen extends StatelessWidget {
  const V37TemplatesScreen({super.key});
  @override
  Widget build(BuildContext context) => _page(<Widget>[
    _head(
      'v37 — ثلاثة قوالب جديدة وخريطة ٢١ من ٢١',
      'سكون · الإصدار ٣٧ · قوالب',
      'سفر جماعي ولغة ومطبخ كمشاريع كاملة',
      'كل قالب ٢٢ ملفًا مثبّت على v37.0.0 بأيقونات حقيقية وحسابات دقيقة.',
    ),
    SukoonTemplatesCardV37(
      projects: SukoonTemplatesV37.generateAll(),
      onTemplateTap: (t) =>
          _snack(context, 'قالب ${t.labelAr} جاهز كمشروع كامل'),
    ),
  ]);
}

class V37SmartScreen extends StatelessWidget {
  const V37SmartScreen({super.key});
  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    Widget row(String i, String label, String value, String note) =>
        SukoonLedgerRowV28(index: i, label: label, value: value, note: note);
    return _page(<Widget>[
      _head(
        'v37 — خطة صبح واحدة وأدوار عادلة وعدالة معلنة',
        'سكون · الإصدار ٣٧ · ذكاء',
        'الجزيرة والصوت من نفس الخطة',
        'نافذة الصوت المتعلمة بقت خطة واحدة للجزيرة والملخص الصوتي، والهدوء ما بيتكسرش أبدًا والعاجل بيعدي الكل.',
      ),
      const SukoonHeroTileV28(
        label: 'خطة الصبح',
        value: 'جزيرة + صوت',
        caption: 'نفس العناصر، مرة تتشاف ومرة تتقال — عينة معلنة',
      ),
      const SizedBox(height: 28),
      row(
        '01',
        'نافذة صوت وجزيرة حية',
        'خطة واحدة',
        'غير المطبقة بتترفض كلها والمحوّل ما يسمعش حاجة',
      ),
      row(
        '02',
        'أدوار كاراوكي جماعي',
        'أقل حمل يقود',
        'كورس للكل وهارموني وكلمات متزامنة لكل مغني',
      ),
      row(
        '03',
        'تسعير بموافقة جماعية',
        'عتبة معلنة',
        'قبل اكتمال العتبة الكل على الأساس حتى الموافقين',
      ),
      row(
        '04',
        'تقرير عدالة الجمهور',
        'من غير أسماء',
        'توزيع أسعار وانتشار وجيني بالألف',
      ),
      const SizedBox(height: 24),
      Text(
        'المنطق نقي في المكتبة؛ الصوت والجزيرة والموافقات من التطبيق المضيف.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
    ]);
  }
}

class V37EmojiScreen extends StatelessWidget {
  const V37EmojiScreen({super.key});
  @override
  Widget build(BuildContext context) => _page(<Widget>[
    _head(
      'v37 — منتقي إيموجي قديم اتعاد تكوينه',
      'سكون · الإصدار ٣٧ · قديم معاد',
      '١٨ رمز في الصفحة بدل حيطة ٨٨',
      'الرموز محتوى مش أيقونات: صفحات معلنة وبحث في السجل كله وفئات مكتوبة بعددها.',
      dark: true,
    ),
    SizedBox(
      height: 1500,
      child: SukoonLegacyEmojiPickerV37(
        onEventAr: (m) => _snack(context, m),
      ),
    ),
  ], dark: true);
}

class V37HubScreen extends StatelessWidget {
  const V37HubScreen({super.key, this.extraTiles = const <Widget>[]});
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
        'v37 — جيل كيتس رابع وخريطة ٢١ من ٢١',
        'سكون · الإصدار ٣٧ · ضد السلوب',
        'سفر جماعي ولغة ومطبخ بدفتر هادي',
        'كل رقم من حالته، وأسوأ منتقي إيموجي قديم اتعاد تكوينه صفحات هادية.',
      ),
      SukoonHeroTileV28(
        label: 'تغطية قوالب الكيتس',
        value: SukoonKitMapV37.coverageLabel,
        caption: 'ثلاثة كيتس جداد بقوالبهم — اضغط تفتح',
        onTap: () => _push(context, 'قوالب v37', const V37TemplatesScreen()),
      ),
      const SizedBox(height: 28),
      row(
        '01',
        'سفر جماعي',
        'تسوية صفر',
        'تقسيم بالقرش وباقي معلن بترتيب الأعضاء',
        const V37SocialTravelScreen(),
      ),
      row(
        '02',
        'تعلم لغة',
        'احتفاظ بالألف',
        'صناديق لايتنر ومراجعة بدري مرفوضة بالاسم',
        const V37LanguageScreen(),
      ),
      row(
        '03',
        'مطبخ داكن',
        'بالجرام',
        'ناقص معلن وطبخ يخصم أو يرفض',
        const V37KitchenScreen(),
      ),
      row(
        '04',
        'ذكاء v37',
        'خطة وأدوار وعدالة',
        'جزيرة وصوت من خطة واحدة وعتبة موافقة',
        const V37SmartScreen(),
      ),
      row(
        '05',
        'منتقي إيموجي معاد',
        '55.1 ← دفتر',
        '١٨ في الصفحة وبحث وفئات مكتوبة',
        const V37EmojiScreen(),
        last: extraTiles.isEmpty,
      ),
      ...extraTiles,
    ]);
  }
}
