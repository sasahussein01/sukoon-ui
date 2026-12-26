import 'package:sukoon_ui/sukoon_ui.dart';

import 'v42_screens.dart';

// Sukoon UI v43 demo — controls generation 4. A triple dial
// (temperature / humidity / air quality in one ring stack), a
// range that opens as a sheet instead of living inline, a
// four-scene preview you pick from by looking, and a seed confirm
// that keeps an undo window open, composed with the v40/v41/v42
// tactile controls. Solid calm surfaces, functional glass only
// for the island/dock, one sage accent, gold seed micro, no glow,
// no gradient, no emoji icons. Headers vary per screen on purpose
// (island + split numeral / week strip / dark balance ledger /
// story row / big numeral) — no repeated eyebrow stamp. Arabic
// RTL, realistic copy, sample data declared in place beside each
// control it feeds.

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

/// Arabic-Indic digits for live values, so figures match the copy.
String _ar(num v) => v.round().toString().replaceAllMapped(
  RegExp(r'\d'),
  (m) => '٠١٢٣٤٥٦٧٨٩'[int.parse(m[0]!)],
);

/// One-decimal Arabic-Indic figure (temperatures): ٢٤٫٥
String _arDec(double v) => v
    .toStringAsFixed(1)
    .replaceAll('.', '٫')
    .replaceAllMapped(RegExp(r'\d'), (m) => '٠١٢٣٤٥٦٧٨٩'[int.parse(m[0]!)]);

/// Grouped Arabic-Indic money figure: ٤٨٬٢٥٠
String _money(num v) {
  final digits = v.round().abs().toString();
  final buf = StringBuffer(v < 0 ? '-' : '');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buf.write('٬');
    buf.write('٠١٢٣٤٥٦٧٨٩'[int.parse(digits[i])]);
  }
  return buf.toString();
}

/// Air-quality word for an AQI figure, so the dial reads in words.
String _airWord(double aqi) => switch (aqi) {
  < 50 => 'نقي',
  < 100 => 'مقبول',
  < 150 => 'مترّب شوية',
  _ => 'محتاج تنقية',
};

BorderRadiusDirectional _petal(double r) => BorderRadiusDirectional.only(
  topStart: Radius.circular(r),
  topEnd: Radius.circular(r),
  bottomStart: Radius.circular(r),
  bottomEnd: Radius.circular(r * 0.3),
);

Widget _page(List<Widget> children, {bool dark = false}) {
  final palette = SukoonV28Palette.of(dark);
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

/// Solid surface card — depth is tone + hairline, never shadow/glow.
Widget _card(Widget child, {bool dark = false, EdgeInsets? padding}) {
  final palette = SukoonV28Palette.of(dark);
  return Container(
    padding: padding ?? const EdgeInsets.fromLTRB(20, 20, 20, 20),
    decoration: BoxDecoration(
      color: palette.surface,
      borderRadius: _petal(30),
      border: Border.all(color: palette.hairline),
    ),
    child: child,
  );
}

/// Section label: gold seed + quiet eyebrow. Used sparingly.
Widget _section(String text, {bool dark = false}) {
  final palette = SukoonV28Palette.of(dark);
  return Padding(
    padding: const EdgeInsets.only(top: 32, bottom: 14),
    child: Row(
      children: <Widget>[
        SukoonSeedMarkV26(size: 8, color: palette.seed),
        const SizedBox(width: 8),
        Text(text, style: SukoonTypeScaleV26.eyebrow(palette.muted)),
      ],
    ),
  );
}

/// Title + live value on one baseline, caption underneath.
Widget _valueHead(
  String title,
  String value,
  String caption, {
  bool dark = false,
}) {
  final palette = SukoonV28Palette.of(dark);
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(title, style: SukoonTypeScaleV26.title(palette.ink)),
            const SizedBox(height: 4),
            Text(caption, style: SukoonTypeScaleV26.caption(palette.muted)),
          ],
        ),
      ),
      const SizedBox(width: 12),
      Text(value, style: SukoonTypeScaleV26.display(palette.ink)),
    ],
  );
}

/// The four home scenes the hub and gen4 room preview. Sample
/// data: each scene is a real climate + brightness recipe.
List<SukoonSceneV43> _homeScenes() => <SukoonSceneV43>[
  SukoonSceneV43(name: 'صباح', temperature: 23.5, humidity: 48, brightness: 85),
  SukoonSceneV43(name: 'نهار', temperature: 24.5, humidity: 46, brightness: 70),
  SukoonSceneV43(name: 'مساء', temperature: 23, humidity: 50, brightness: 40),
  SukoonSceneV43(name: 'نوم', temperature: 21.5, humidity: 52, brightness: 8),
];

// ---------------------------------------------------------------------------
// Hub — seed island header, split headline with the 43 numeral,
// triple-dial hero, quad scene preview, seed undo to apply the
// scene, ledger rows to the gen4 screens and back to the v42 hub.
// ---------------------------------------------------------------------------

class V43HubScreen extends StatefulWidget {
  const V43HubScreen({super.key, this.extraTiles = const <Widget>[]});
  final List<Widget> extraTiles;
  @override
  State<V43HubScreen> createState() => _V43HubScreenState();
}

class _V43HubScreenState extends State<V43HubScreen> {
  bool _islandOpen = false;
  // Sample data: living-room climate right now, AQI included.
  double _temp = 24.5;
  double _humidity = 46;
  double _air = 38;
  int _scene = 1;
  bool _applied = false;

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    final scenes = _homeScenes();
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
      // The island is the header: tap it and the seed opens.
      SukoonSeedIslandV41(
        expanded: _islandOpen,
        title: 'البيت هادي',
        subtitle: _islandOpen
            ? 'الحرارة ${_arDec(_temp)}° والرطوبة ${_ar(_humidity)}٪ والهوا ${_airWord(_air)} — اضغط للقفل'
            : 'اضغط عشان تشوف حالة البيت',
        value: '${_arDec(_temp)}°',
        icon: Icons.home_rounded,
        onTap: () => setState(() => _islandOpen = !_islandOpen),
      ),
      const SizedBox(height: 28),
      // Split header: words on the start side, the numeral owns the end.
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'تلاتة في\nقرص واحد',
                  style: SukoonTypeScaleV26.headline(palette.ink),
                ),
                const SizedBox(height: 10),
                Text(
                  'الجيل الرابع: قرص ثلاثي ومدى بيفتح في ورقة ومعاينة أربعة مشاهد وبذرة بترجع.',
                  style: SukoonTypeScaleV26.body(palette.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '43',
            style: SukoonTypeScaleV26.display(palette.accent)
                .copyWith(fontSize: 76, height: 1),
          ),
        ],
      ),
      const SizedBox(height: 28),
      // Triple dial hero: the control IS the hero.
      _card(
        Column(
          children: <Widget>[
            _valueHead(
              'مناخ الصالة',
              '${_arDec(_temp)}°',
              'حرارة ورطوبة ${_ar(_humidity)}٪ وهوا ${_airWord(_air)} (${_ar(_air)})',
            ),
            const SizedBox(height: 12),
            Center(
              child: SukoonTripleDialV43(
                temperature: _temp,
                humidity: _humidity,
                airQuality: _air,
                onChanged: (t, h, a) => setState(() {
                  _temp = t;
                  _humidity = h;
                  _air = a;
                }),
              ),
            ),
          ],
        ),
      ),
      _section('مشهد اليوم — شوفه قبل ما تختاره'),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SukoonQuadScenePreviewV43(
              scenes: scenes,
              selected: _scene,
              onChanged: (i) => setState(() {
                _scene = i;
                _applied = false;
              }),
            ),
            const SizedBox(height: 14),
            Text(
              _applied
                  ? 'مشهد «${scenes[_scene].name}» شغال دلوقتي في الصالة.'
                  : 'مشهد «${scenes[_scene].name}» جاهز — طبّقه والبذرة هتديك فرصة ترجع.',
              style: SukoonTypeScaleV26.caption(palette.muted),
            ),
            const SizedBox(height: 20),
            SukoonSeedUndoV43(
              label: 'تطبيق مشهد «${scenes[_scene].name}»',
              confirmMessage: 'اتطبق مشهد «${scenes[_scene].name}» على الصالة',
              undoLabel: 'رجوع للمشهد اللي قبله',
              onConfirm: () => setState(() => _applied = true),
              onUndo: () => setState(() => _applied = false),
            ),
          ],
        ),
      ),
      _section('شاشات الجيل الرابع'),
      row(
        '01',
        'تعليم بالتحكم',
        'مذاكرة هادية',
        'ساعات مذاكرة في ورقة ومادة رباعية وجلسات',
        const V43EducationScreen(),
      ),
      row(
        '02',
        'فلوس ليلية',
        'غرفة داكنة',
        'ميزانية في ورقة وحساب رباعي وتحويل بيرجع',
        const V43FinanceScreen(),
      ),
      row(
        '03',
        'مجتمع هادي',
        'منشور بيرجع',
        'معاينة خلاصة رباعية ومدى وصول وبذرة للنشر',
        const V43SocialScreen(),
      ),
      row(
        '04',
        'كل عناصر الجيل الرابع',
        'فاتح وداكن',
        'الأربعة كلهم في غرفة فاتحة وغرفة داكنة',
        const V43Gen4Screen(),
      ),
      row(
        '05',
        'مركز v42 — الجيل التالت',
        'v42',
        'قرص مزدوج ومدى بفقاعة ومفتاح رباعي وبذرة للجزيرة',
        const V42HubScreen(),
        last: widget.extraTiles.isEmpty,
      ),
      ...widget.extraTiles,
    ]);
  }
}

// ---------------------------------------------------------------------------
// Education — week-strip header, quad subject switch, study-hours
// range that opens as a sheet, session/break steppers, seed
// toggles, tactile save. The sheet keeps the page calm: the range
// only takes room while you are actually choosing it.
// ---------------------------------------------------------------------------

class V43EducationScreen extends StatefulWidget {
  const V43EducationScreen({super.key});
  @override
  State<V43EducationScreen> createState() => _V43EducationScreenState();
}

class _V43EducationScreenState extends State<V43EducationScreen> {
  // Sample data: a student's week, today is Saturday.
  int _subject = 0;
  SukoonRangeV42 _studyHours = const SukoonRangeV42(2, 4);
  int _sessions = 4;
  int _breakMinutes = 10;
  bool _reminder = true;
  bool _focusMode = false;

  static const List<String> _subjects = <String>[
    'رياضيات',
    'فيزياء',
    'عربي',
    'إنجليزي',
  ];
  static const List<String> _subjectNotes = <String>[
    'تفاضل وتكامل — درس النهايات',
    'كهرباء — قانون أوم والدوائر',
    'نحو — كان وأخواتها',
    'قراءة — قطعة عن النيل',
  ];
  static const List<String> _days = <String>[
    'سبت',
    'حد',
    'اتنين',
    'تلات',
    'أربع',
    'خميس',
    'جمعة',
  ];
  // Minutes already studied each day this week (today first).
  static const List<int> _studied = <int>[95, 0, 0, 0, 0, 0, 0];

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    final targetMinutes = ((_studyHours.start + _studyHours.end) / 2 * 60)
        .round();
    return _page(<Widget>[
      // Week-strip header: the week itself is the art, today is sage.
      Row(
        children: <Widget>[
          for (var i = 0; i < _days.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: i == 0 ? palette.accent : palette.surface,
                  borderRadius: _petal(16),
                  border: Border.all(
                    color: i == 0 ? palette.accent : palette.hairline,
                  ),
                ),
                child: Column(
                  children: <Widget>[
                    Text(
                      _days[i],
                      style: SukoonTypeScaleV26.caption(
                        i == 0 ? palette.onIsland : palette.muted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    SukoonSeedMarkV26(
                      size: 7,
                      color: _studied[i] > 0
                          ? palette.seed
                          : (i == 0
                                ? palette.onIsland.withValues(alpha: 0.35)
                                : palette.hairline),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
      const SizedBox(height: 24),
      Text(
        'مذاكرة السبت\nمن غير دوشة',
        style: SukoonTypeScaleV26.headline(palette.ink),
      ),
      const SizedBox(height: 10),
      Text(
        'ذاكرت ساعة و٣٥ دقيقة لحد دلوقتي. اختار المادة والمدى، والباقي علينا.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      const SizedBox(height: 28),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'مادة النهاردة',
              _subjects[_subject],
              _subjectNotes[_subject],
            ),
            const SizedBox(height: 16),
            SukoonQuadSwitchV42(
              index: _subject,
              labels: _subjects,
              onChanged: (i) => setState(() => _subject = i),
            ),
            const SizedBox(height: 28),
            _valueHead(
              'ساعات المذاكرة',
              '${_ar(_studyHours.start)}–${_ar(_studyHours.end)}',
              'اضغط عشان تفتح الورقة وتظبط المدى على مهلك',
            ),
            const SizedBox(height: 12),
            SukoonRangeSheetV43(
              value: _studyHours,
              min: 1,
              max: 8,
              divisions: 14,
              label: 'ساعات مذاكرة ${_subjects[_subject]}',
              unit: 'ساعة',
              onChanged: (r) => setState(() => _studyHours = r),
            ),
            const SizedBox(height: 14),
            Text(
              'يعني هدف حوالي ${_ar(targetMinutes ~/ 60)} ساعات و${_ar(targetMinutes % 60)} دقيقة، '
              'على ${_ar(_sessions)} جلسات وبينهم راحة ${_ar(_breakMinutes)} دقائق.',
              style: SukoonTypeScaleV26.caption(palette.muted),
            ),
          ],
        ),
      ),
      _section('إيقاع الجلسات'),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SukoonStepperV40(
              value: _sessions,
              onChanged: (v) => setState(() => _sessions = v),
              min: 1,
              max: 8,
              label: 'عدد جلسات التركيز',
            ),
            const SizedBox(height: 24),
            SukoonStepperV40(
              value: _breakMinutes,
              onChanged: (v) => setState(() => _breakMinutes = v),
              min: 5,
              max: 30,
              label: 'راحة بين الجلسات (دقيقة)',
            ),
            const SizedBox(height: 28),
            SukoonSeedToggleV40(
              value: _reminder,
              onChanged: (v) => setState(() => _reminder = v),
              label: 'تنبيه بداية الجلسة',
              note: 'قبل كل جلسة بخمس دقائق',
            ),
            const SizedBox(height: 24),
            SukoonSeedToggleV40(
              value: _focusMode,
              onChanged: (v) => setState(() => _focusMode = v),
              label: 'وضع التركيز',
              note: 'يسكّت كل حاجة إلا الجزيرة',
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),
      SukoonTactileButtonV40(
        label: 'حفظ خطة ${_subjects[_subject]}',
        icon: Icons.check_rounded,
        onPressed: () => _snack(
          context,
          'اتحفظت خطة ${_subjects[_subject]}: ${_ar(_studyHours.start)}–${_ar(_studyHours.end)} ساعات على ${_ar(_sessions)} جلسات',
        ),
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Finance — dark room. Balance ledger header, quad account switch,
// monthly budget range in a sheet, transfer stepper, and a seed
// undo transfer: money moves, but the way back stays open.
// ---------------------------------------------------------------------------

class V43FinanceScreen extends StatefulWidget {
  const V43FinanceScreen({super.key});
  @override
  State<V43FinanceScreen> createState() => _V43FinanceScreenState();
}

class _V43FinanceScreenState extends State<V43FinanceScreen> {
  // Sample data: four accounts, balances in EGP.
  int _account = 0;
  SukoonRangeV42 _budget = const SukoonRangeV42(8, 14);
  int _transferThousands = 5;
  bool _transferred = false;
  bool _roundUp = true;

  static const List<String> _accounts = <String>[
    'جارٍ',
    'توفير',
    'استثمار',
    'بطاقة',
  ];
  static const List<int> _balances = <int>[48250, 96400, 150000, 7300];
  static const List<String> _accountNotes = <String>[
    'حساب المرتب · آخر حركة: كهرباء ٦٤٠ ج.م',
    'هدف السفر · وصلت ٦٤٪ من الهدف',
    'صناديق هادية · عائد الشهر ١٫٢٪',
    'تتقفل يوم ٢٨ · الحد ٢٠٬٠٠٠ ج.م',
  ];

  int get _shownBalance =>
      _balances[_account] - (_transferred ? _transferThousands * 1000 : 0);

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.darkPalette;
    return _page(dark: true, <Widget>[
      // Balance ledger header: account line, then the figure owns it.
      Row(
        children: <Widget>[
          SukoonSeedMarkV26(size: 9, color: palette.seed),
          const SizedBox(width: 8),
          Text(
            'حساب ${_accounts[_account]} · ديسمبر',
            style: SukoonTypeScaleV26.caption(palette.muted),
          ),
          const Spacer(),
          Text(
            _transferred ? 'بعد التحويل' : 'الرصيد الحالي',
            style: SukoonTypeScaleV26.caption(palette.accent),
          ),
        ],
      ),
      const SizedBox(height: 16),
      Text(
        '${_money(_shownBalance)} ج.م',
        style: SukoonTypeScaleV26.display(palette.ink)
            .copyWith(fontSize: 52, height: 1.05),
      ),
      const SizedBox(height: 8),
      Text(
        _accountNotes[_account],
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      const SizedBox(height: 28),
      _card(
        dark: true,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SukoonQuadSwitchV42(
              index: _account,
              labels: _accounts,
              onChanged: (i) => setState(() {
                _account = i;
                _transferred = false;
              }),
              dark: true,
            ),
            const SizedBox(height: 28),
            _valueHead(
              'ميزانية الشهر',
              '${_ar(_budget.start)}–${_ar(_budget.end)} ألف',
              'اضغط عشان تفتح الورقة — المدى بيتحرك وانت شايف أثره',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonRangeSheetV43(
              value: _budget,
              min: 3,
              max: 30,
              divisions: 27,
              label: 'ميزانية شهر ديسمبر',
              unit: 'ألف ج.م',
              onChanged: (r) => setState(() => _budget = r),
              dark: true,
            ),
            const SizedBox(height: 14),
            Text(
              'صرفت ٩٬٤٢٠ ج.م لحد دلوقتي — '
              '${_budget.end * 1000 >= 9420 ? 'لسه جوه المدى اللي اخترته.' : 'عدّيت سقف المدى، وسّعه أو هدّي الصرف.'}',
              style: SukoonTypeScaleV26.caption(palette.muted),
            ),
          ],
        ),
      ),
      _section('تحويل للتوفير', dark: true),
      _card(
        dark: true,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SukoonStepperV40(
              value: _transferThousands,
              onChanged: (v) => setState(() => _transferThousands = v),
              min: 1,
              max: 40,
              label: 'مبلغ التحويل (ألف ج.م)',
              dark: true,
            ),
            const SizedBox(height: 24),
            SukoonSeedToggleV40(
              value: _roundUp,
              onChanged: (v) => setState(() => _roundUp = v),
              label: 'تقريب الفكة للتوفير',
              note: 'كل عملية تتقرب لأقرب ١٠ ج.م',
              dark: true,
            ),
            const SizedBox(height: 24),
            Text(
              _transferred
                  ? 'اتحوّل ${_money(_transferThousands * 1000)} ج.م من ${_accounts[_account]} للتوفير.'
                  : 'التحويل بيتم فورًا، والبذرة بتسيب باب الرجوع مفتوح.',
              style: SukoonTypeScaleV26.caption(palette.muted),
            ),
            const SizedBox(height: 16),
            SukoonSeedUndoV43(
              label: 'تحويل ${_money(_transferThousands * 1000)} ج.م للتوفير',
              confirmMessage:
                  'اتحوّل ${_money(_transferThousands * 1000)} ج.م لحساب التوفير',
              undoLabel: 'رجوع عن التحويل',
              onConfirm: () => setState(() => _transferred = true),
              onUndo: () => setState(() => _transferred = false),
              dark: true,
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      SukoonTactileButtonV40(
        label: 'عرض كشف الحساب',
        primary: false,
        dark: true,
        icon: Icons.receipt_long_rounded,
        onPressed: () =>
            _snack(context, 'آخر ٥ حركات: كهرباء ومياه ونت وبقالة ومواصلات'),
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Social — story-row header, quad feed-scene preview (pick the
// mood by looking at it), audience range in a sheet, and a seed
// undo post: publish now, change your mind in the window.
// ---------------------------------------------------------------------------

class V43SocialScreen extends StatefulWidget {
  const V43SocialScreen({super.key});
  @override
  State<V43SocialScreen> createState() => _V43SocialScreenState();
}

class _V43SocialScreenState extends State<V43SocialScreen> {
  // Sample data: feed moods as scenes, audience in hundreds.
  int _mood = 2;
  SukoonRangeV42 _audience = const SukoonRangeV42(2, 6);
  bool _posted = false;
  bool _quietHours = true;

  // Feed moods reuse the scene recipe: warmth, humidity of chatter,
  // brightness of the feed. Names are what the reader feels.
  static List<SukoonSceneV43> get _moods => <SukoonSceneV43>[
    SukoonSceneV43(
      name: 'أخبار',
      temperature: 26,
      humidity: 70,
      brightness: 90,
    ),
    SukoonSceneV43(
      name: 'أصدقاء',
      temperature: 24,
      humidity: 55,
      brightness: 75,
    ),
    SukoonSceneV43(
      name: 'هادي',
      temperature: 22.5,
      humidity: 40,
      brightness: 45,
    ),
    SukoonSceneV43(name: 'ليل', temperature: 21, humidity: 30, brightness: 15),
  ];
  static const List<String> _moodNotes = <String>[
    'عناوين اليوم أول بأول، من غير تعليقات صاخبة',
    'منشورات ناسك القريبين بس، بالترتيب الزمني',
    'صور وكلام خفيف — مفيش أخبار ولا جدال',
    'قراءة بطيئة وإضاءة واطية قبل النوم',
  ];
  static const List<String> _people = <String>[
    'سلمى',
    'عمر',
    'نور',
    'كريم',
    'ريم',
  ];

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    final moods = _moods;
    return _page(<Widget>[
      // Story-row header: solid initial discs, one gold seed ring.
      Row(
        children: <Widget>[
          for (var i = 0; i < _people.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(width: 14),
            Column(
              children: <Widget>[
                Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == 0 ? palette.accent : palette.surface,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: i == 0 ? palette.seed : palette.hairline,
                      width: i == 0 ? 2 : 1,
                    ),
                  ),
                  child: Text(
                    _people[i].characters.first,
                    style: SukoonTypeScaleV26.title(
                      i == 0 ? palette.onIsland : palette.ink,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _people[i],
                  style: SukoonTypeScaleV26.caption(palette.muted),
                ),
              ],
            ),
          ],
        ],
      ),
      const SizedBox(height: 24),
      Text(
        'خلاصة على\nمزاجك النهاردة',
        style: SukoonTypeScaleV26.headline(palette.ink),
      ),
      const SizedBox(height: 10),
      Text(
        'أربعة مزاجات للخلاصة — شوف شكل كل واحد قبل ما تختاره.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      const SizedBox(height: 28),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SukoonQuadScenePreviewV43(
              scenes: moods,
              selected: _mood,
              onChanged: (i) => setState(() => _mood = i),
            ),
            const SizedBox(height: 14),
            Text(
              '«${moods[_mood].name}» — ${_moodNotes[_mood]}.',
              style: SukoonTypeScaleV26.caption(palette.muted),
            ),
            const SizedBox(height: 24),
            SukoonSeedToggleV40(
              value: _quietHours,
              onChanged: (v) => setState(() => _quietHours = v),
              label: 'هدوء بعد ١٠ بالليل',
              note: 'الخلاصة تهدى لوحدها على مزاج «ليل»',
            ),
          ],
        ),
      ),
      _section('منشورك الجاي'),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              '«قعدة على النيل وقت المغرب، والهوا أخيرًا بقى لطيف.»',
              style: SukoonTypeScaleV26.title(palette.ink),
            ),
            const SizedBox(height: 6),
            Text(
              'مسودة محفوظة من ساعة · صورة واحدة مرفقة',
              style: SukoonTypeScaleV26.caption(palette.muted),
            ),
            const SizedBox(height: 24),
            _valueHead(
              'مين يشوفه؟',
              '${_ar(_audience.start)}–${_ar(_audience.end)} مئة',
              'مدى الوصول — اضغط عشان تفتح الورقة وتظبطه',
            ),
            const SizedBox(height: 12),
            SukoonRangeSheetV43(
              value: _audience,
              min: 1,
              max: 20,
              divisions: 19,
              label: 'مدى وصول المنشور',
              unit: 'مئة شخص',
              onChanged: (r) => setState(() => _audience = r),
            ),
            const SizedBox(height: 20),
            Text(
              _posted
                  ? 'المنشور طالع على مزاج «${moods[_mood].name}» دلوقتي.'
                  : 'النشر فوري، والبذرة بتديك نافذة ترجع فيها لو غيّرت رأيك.',
              style: SukoonTypeScaleV26.caption(palette.muted),
            ),
            const SizedBox(height: 16),
            SukoonSeedUndoV43(
              label: 'نشر على مزاج «${moods[_mood].name}»',
              confirmMessage:
                  'اتنشر منشورك — الوصول ${_ar(_audience.start)}–${_ar(_audience.end)} مئة',
              undoLabel: 'رجوع عن النشر',
              onConfirm: () => setState(() => _posted = true),
              onUndo: () => setState(() => _posted = false),
            ),
          ],
        ),
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Gen 4 room — all four new controls, light first (triple dial and
// quad preview up top so their states are visible), then the same
// four on a solid dark room. Counters stay live.
// ---------------------------------------------------------------------------

class V43Gen4Screen extends StatefulWidget {
  const V43Gen4Screen({super.key});
  @override
  State<V43Gen4Screen> createState() => _V43Gen4ScreenState();
}

class _V43Gen4ScreenState extends State<V43Gen4Screen> {
  // Light room state. Sample data: living room + rent window.
  double _temp = 24;
  double _humidity = 45;
  double _air = 42;
  int _scene = 1;
  SukoonRangeV42 _rent = const SukoonRangeV42(8, 15);
  int _confirmed = 0;
  int _undone = 0;
  // Dark room state, independent so both rooms stay live.
  double _darkTemp = 21.5;
  double _darkHumidity = 50;
  double _darkAir = 30;
  int _darkScene = 3;
  SukoonRangeV42 _darkHours = const SukoonRangeV42(21, 23);
  int _darkConfirmed = 0;
  int _darkUndone = 0;

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    const darkPalette = SukoonV28Palette.darkPalette;
    final scenes = _homeScenes();
    return _page(<Widget>[
      // Big numeral owns the top; title sits under its baseline.
      Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          Text(
            '43',
            style: SukoonTypeScaleV26.display(palette.ink)
                .copyWith(fontSize: 92, height: 0.95),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'الجيل الرابع كله',
                    style: SukoonTypeScaleV26.headline(palette.ink),
                  ),
                  Text(
                    'أربعة عناصر، فاتح وداكن، كلها حية',
                    style: SukoonTypeScaleV26.caption(palette.muted),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 28),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'قرص ثلاثي',
              '${_arDec(_temp)}°',
              'حرارة ورطوبة ${_ar(_humidity)}٪ وهوا ${_airWord(_air)} (${_ar(_air)})',
            ),
            const SizedBox(height: 12),
            Center(
              child: SukoonTripleDialV43(
                temperature: _temp,
                humidity: _humidity,
                airQuality: _air,
                onChanged: (t, h, a) => setState(() {
                  _temp = t;
                  _humidity = h;
                  _air = a;
                }),
              ),
            ),
            const SizedBox(height: 28),
            _valueHead(
              'معاينة أربعة مشاهد',
              scenes[_scene].name,
              'اختار بالعين — كل مشهد باين شكله قبل ما يشتغل',
            ),
            const SizedBox(height: 12),
            SukoonQuadScenePreviewV43(
              scenes: scenes,
              selected: _scene,
              onChanged: (i) => setState(() => _scene = i),
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'مدى بيفتح في ورقة',
              '${_ar(_rent.start)}–${_ar(_rent.end)} ألف',
              'إيجار شهري — الصفحة هادية والاختيار في الورقة',
            ),
            const SizedBox(height: 12),
            SukoonRangeSheetV43(
              value: _rent,
              min: 3,
              max: 30,
              divisions: 27,
              label: 'إيجار شهري',
              unit: 'ألف ج.م',
              onChanged: (r) => setState(() => _rent = r),
            ),
            const SizedBox(height: 28),
            SukoonSeedUndoV43(
              label: 'تأكيد بالبذرة — وبيرجع',
              confirmMessage:
                  'اتأكد الإيجار ${_ar(_rent.start)}–${_ar(_rent.end)} ألف',
              undoLabel: 'رجوع عن التأكيد',
              onConfirm: () => setState(() => _confirmed++),
              onUndo: () => setState(() => _undone++),
            ),
            const SizedBox(height: 12),
            Text(
              'تأكيدات: ${_ar(_confirmed)} · رجوعات: ${_ar(_undone)}',
              style: SukoonTypeScaleV26.caption(palette.muted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
      _section('الغرفة الداكنة'),
      Container(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
        decoration: BoxDecoration(
          color: darkPalette.background,
          borderRadius: _petal(30),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'نفس الأربعة، ليلًا',
              style: SukoonTypeScaleV26.title(darkPalette.ink),
            ),
            const SizedBox(height: 6),
            Text(
              'السطح صلب والبذرة الذهبية هي اللمعة الوحيدة.',
              style: SukoonTypeScaleV26.caption(darkPalette.muted),
            ),
            const SizedBox(height: 20),
            _valueHead(
              'مناخ الليل',
              '${_arDec(_darkTemp)}°',
              'رطوبة ${_ar(_darkHumidity)}٪ وهوا ${_airWord(_darkAir)} (${_ar(_darkAir)})',
              dark: true,
            ),
            const SizedBox(height: 12),
            Center(
              child: SukoonTripleDialV43(
                temperature: _darkTemp,
                humidity: _darkHumidity,
                airQuality: _darkAir,
                onChanged: (t, h, a) => setState(() {
                  _darkTemp = t;
                  _darkHumidity = h;
                  _darkAir = a;
                }),
                dark: true,
              ),
            ),
            const SizedBox(height: 28),
            _valueHead(
              'مشاهد الليل',
              scenes[_darkScene].name,
              'المعاينة على سطح داكن، والاختيار بالعين برضه',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonQuadScenePreviewV43(
              scenes: scenes,
              selected: _darkScene,
              onChanged: (i) => setState(() => _darkScene = i),
              dark: true,
            ),
            const SizedBox(height: 28),
            _valueHead(
              'ساعات الهدوء',
              '${_ar(_darkHours.start)}–${_ar(_darkHours.end)}',
              'ورقة المدى على الداكن — اضغط وافتحها',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonRangeSheetV43(
              value: _darkHours,
              min: 0,
              max: 24,
              divisions: 24,
              label: 'ساعات الهدوء',
              unit: 'ساعة',
              onChanged: (r) => setState(() => _darkHours = r),
              dark: true,
            ),
            const SizedBox(height: 28),
            SukoonSeedUndoV43(
              label: 'تأكيد وضع النوم — وبيرجع',
              confirmMessage: 'وضع النوم اتأكد، والرجوع لسه مفتوح',
              undoLabel: 'رجوع عن وضع النوم',
              onConfirm: () => setState(() => _darkConfirmed++),
              onUndo: () => setState(() => _darkUndone++),
              dark: true,
            ),
            const SizedBox(height: 12),
            Text(
              'تأكيدات ليلية: ${_ar(_darkConfirmed)} · رجوعات: ${_ar(_darkUndone)}',
              style: SukoonTypeScaleV26.caption(darkPalette.muted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    ]);
  }
}
