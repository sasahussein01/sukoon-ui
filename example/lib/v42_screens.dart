import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v42 demo — controls generation 3. A range slider whose
// two thumbs share one unified bubble, a dual temperature/humidity
// dial, a four-way switch, a two-stage long press and a seed
// confirm that flies to the island, composed with the v40/v41
// tactile controls. Solid calm surfaces, functional glass only
// for the island/dock, one sage accent, gold seed micro, no glow,
// no gradient, no emoji icons. Headers vary per screen on purpose
// (island + split numeral / date line / solid route cover / dark
// room / big numeral) — no repeated eyebrow stamp. Arabic RTL,
// realistic copy, sample data declared in place beside each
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

// ---------------------------------------------------------------------------
// Hub — seed island header, split headline with the 42 numeral,
// dual-dial hero, four-way scene switch, seed confirm, nav rows.
// ---------------------------------------------------------------------------

class V42HubScreen extends StatefulWidget {
  const V42HubScreen({super.key, this.extraTiles = const <Widget>[]});
  final List<Widget> extraTiles;
  @override
  State<V42HubScreen> createState() => _V42HubScreenState();
}

class _V42HubScreenState extends State<V42HubScreen> {
  bool _islandOpen = false;
  // Sample data: living-room climate right now.
  double _temp = 24.5;
  double _humidity = 46;
  int _scene = 1;

  static const List<String> _scenes = <String>['صباح', 'نهار', 'مساء', 'نوم'];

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
    return _page(<Widget>[
      // The island is the header: tap it and the seed opens.
      SukoonSeedIslandV41(
        expanded: _islandOpen,
        title: 'البيت هادي',
        subtitle: _islandOpen
            ? 'الحرارة ${_arDec(_temp)}° والرطوبة ${_ar(_humidity)}٪ والمشهد «${_scenes[_scene]}» — اضغط للقفل'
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
                  'قرصان في\nقرص واحد',
                  style: SukoonTypeScaleV26.headline(palette.ink),
                ),
                const SizedBox(height: 10),
                Text(
                  'الجيل التالت: فقاعة مدى موحّدة ومفتاح رباعي وضغطة على مرحلتين وبذرة تطير للجزيرة.',
                  style: SukoonTypeScaleV26.body(palette.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '42',
            style: SukoonTypeScaleV26.display(palette.accent)
                .copyWith(fontSize: 76, height: 1),
          ),
        ],
      ),
      const SizedBox(height: 28),
      // Dual dial hero: the control IS the hero.
      _card(
        Column(
          children: <Widget>[
            _valueHead(
              'مناخ الصالة',
              '${_arDec(_temp)}°',
              'الحلقة الخارجية للحرارة والداخلية للرطوبة ${_ar(_humidity)}٪',
            ),
            const SizedBox(height: 12),
            Center(
              child: SukoonDualDialV42(
                temperature: _temp,
                humidity: _humidity,
                onTemperatureChanged: (v) => setState(() => _temp = v),
                onHumidityChanged: (v) => setState(() => _humidity = v),
              ),
            ),
          ],
        ),
      ),
      _section('مشهد اليوم'),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SukoonQuadSwitchV42(
              index: _scene,
              labels: _scenes,
              onChanged: (i) => setState(() => _scene = i),
            ),
            const SizedBox(height: 14),
            Text(
              'مشهد «${_scenes[_scene]}» بيظبط الإضاءة والحرارة ${_arDec(_temp)}° والرطوبة ${_ar(_humidity)}٪ مع بعض.',
              style: SukoonTypeScaleV26.caption(palette.muted),
            ),
            const SizedBox(height: 20),
            SukoonSeedConfirmV42(
              label: 'حفظ مشهد البيت',
              islandMessage:
                  'اتحفظ مشهد «${_scenes[_scene]}» — ${_arDec(_temp)}° ورطوبة ${_ar(_humidity)}٪',
              onConfirmed: () {},
            ),
          ],
        ),
      ),
      _section('شاشات الجيل التالت'),
      row(
        '01',
        'صحة بالتحكم',
        'نوم وخطوات',
        'قرص مزدوج لغرفة النوم ونطاق نبض وبذرة للحفظ',
        const V42HealthScreen(),
      ),
      row(
        '02',
        'سفر بالتحكم',
        'حجز على مرحلتين',
        'ميزانية بفقاعة موحّدة ووسيلة نقل رباعية',
        const V42TravelScreen(),
      ),
      row(
        '03',
        'أكل ليلي',
        'غرفة داكنة',
        'حرارة الأكل رباعية وسعرات بمدى وبذرة للطلب',
        const V42FoodScreen(),
      ),
      row(
        '04',
        'كل عناصر الجيل التالت',
        'فاتح وداكن',
        'الخمسة كلهم في غرفة فاتحة وغرفة داكنة',
        const V42Gen3Screen(),
        last: widget.extraTiles.isEmpty,
      ),
      ...widget.extraTiles,
    ]);
  }
}

// ---------------------------------------------------------------------------
// Health — date-line header, sleep-room dual dial, steps stepper,
// heart-rate zone range, seed toggles, seed confirm to save.
// ---------------------------------------------------------------------------

class V42HealthScreen extends StatefulWidget {
  const V42HealthScreen({super.key});
  @override
  State<V42HealthScreen> createState() => _V42HealthScreenState();
}

class _V42HealthScreenState extends State<V42HealthScreen> {
  // Sample data: last night + today's targets.
  double _roomTemp = 21.5;
  double _roomHumidity = 52;
  int _stepsThousands = 9;
  SukoonRangeV42 _heartZone = const SukoonRangeV42(110, 145);
  bool _sleepReminder = true;
  bool _waterReminder = false;
  int _wakeMood = 2;

  static const List<String> _moods = <String>['تعبان', 'عادي', 'نشيط', 'ممتاز'];

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    return _page(<Widget>[
      // Date-line header: the day leads, no numeral stamp.
      Text(
        'السبت ٢٦ ديسمبر',
        style: SukoonTypeScaleV26.caption(palette.accent),
      ),
      const SizedBox(height: 6),
      Text(
        'نومك امبارح\nكان هادي',
        style: SukoonTypeScaleV26.headline(palette.ink),
      ),
      const SizedBox(height: 10),
      Text(
        '٧ ساعات و٢٠ دقيقة، والغرفة فضلت قريبة من الضبط اللي اخترته.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      const SizedBox(height: 28),
      _card(
        Column(
          children: <Widget>[
            _valueHead(
              'غرفة النوم الليلة',
              '${_arDec(_roomTemp)}°',
              'حرارة ورطوبة ${_ar(_roomHumidity)}٪ — قرص واحد للاتنين',
            ),
            const SizedBox(height: 12),
            Center(
              child: SukoonDualDialV42(
                temperature: _roomTemp,
                humidity: _roomHumidity,
                onTemperatureChanged: (v) => setState(() => _roomTemp = v),
                onHumidityChanged: (v) => setState(() => _roomHumidity = v),
              ),
            ),
          ],
        ),
      ),
      _section('هدف اليوم'),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SukoonStepperV40(
              value: _stepsThousands,
              onChanged: (v) => setState(() => _stepsThousands = v),
              min: 4,
              max: 20,
              label: 'هدف الخطوات (ألف خطوة)',
            ),
            const SizedBox(height: 14),
            Text(
              'مشيت ٦٬٤٢٠ لحد دلوقتي — باقي ${_money(_stepsThousands * 1000 - 6420)} خطوة على الهدف.',
              style: SukoonTypeScaleV26.caption(palette.muted),
            ),
            const SizedBox(height: 28),
            _valueHead(
              'نطاق نبض التمرين',
              '${_ar(_heartZone.start)}–${_ar(_heartZone.end)}',
              'نبضة في الدقيقة — الفقاعة بتجمع الطرفين وانت بتسحب',
            ),
            const SizedBox(height: 8),
            SukoonRangeSliderV42(
              values: _heartZone,
              min: 60,
              max: 190,
              divisions: 26,
              onChanged: (r) => setState(() => _heartZone = r),
              format: (v) => '${_ar(v)} نبضة',
            ),
          ],
        ),
      ),
      _section('إحساسك وتنبيهاتك'),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SukoonQuadSwitchV42(
              index: _wakeMood,
              labels: _moods,
              onChanged: (i) => setState(() => _wakeMood = i),
            ),
            const SizedBox(height: 24),
            SukoonSeedToggleV40(
              value: _sleepReminder,
              onChanged: (v) => setState(() => _sleepReminder = v),
              label: 'تنبيه النوم',
              note: 'قبل ميعاد نومك بنص ساعة',
            ),
            const SizedBox(height: 24),
            SukoonSeedToggleV40(
              value: _waterReminder,
              onChanged: (v) => setState(() => _waterReminder = v),
              label: 'تنبيه المياه',
              note: 'كل ساعتين لحد ٨ أكواب',
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),
      SukoonSeedConfirmV42(
        label: 'حفظ خطة اليوم',
        islandMessage:
            'اتحفظت الخطة: ${_ar(_stepsThousands)} آلاف خطوة ونبض ${_ar(_heartZone.start)}–${_ar(_heartZone.end)}',
        onConfirmed: () {},
      ),
      const SizedBox(height: 14),
      SukoonTactileButtonV40(
        label: 'عرض تقرير الأسبوع',
        primary: false,
        icon: Icons.bar_chart_rounded,
        onPressed: () =>
            _snack(context, 'متوسط النوم الأسبوع ده ٧ ساعات و٥ دقائق'),
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Travel — solid route cover, budget range with unified bubble,
// four-way transport, travelers/nights steppers, two-stage booking.
// ---------------------------------------------------------------------------

class V42TravelScreen extends StatefulWidget {
  const V42TravelScreen({super.key});
  @override
  State<V42TravelScreen> createState() => _V42TravelScreenState();
}

class _V42TravelScreenState extends State<V42TravelScreen> {
  // Sample data: Cairo → Luxor trip, budget in thousand EGP.
  SukoonRangeV42 _budget = const SukoonRangeV42(18, 32);
  int _transport = 0;
  int _travelers = 2;
  int _nights = 4;
  int _stage = 0;

  static const List<String> _transports = <String>[
    'طيران',
    'قطار',
    'سيارة',
    'عبّارة',
  ];
  static const List<String> _transportNotes = <String>[
    'ساعة و١٠ دقائق من القاهرة',
    'قطار النوم، ١٠ ساعات',
    '٦٧٠ كم على الطريق الصحراوي',
    'من أسوان، رحلة نيلية هادية',
  ];

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    final perPerson = (_budget.start + _budget.end) / 2 / _travelers;
    return _page(<Widget>[
      // Solid route cover: sage ground, one gold seed, type does the art.
      Container(
        decoration: BoxDecoration(
          color: palette.accent,
          borderRadius: _petal(36),
        ),
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const SukoonSeedMarkV26(size: 14, color: Color(0xFFC9A86A)),
                const Spacer(),
                Text(
                  '١٢ – ١٦ يناير',
                  style: SukoonTypeScaleV26.caption(
                    palette.onIsland.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),
            Text(
              'القاهرة\nإلى الأقصر',
              style: SukoonTypeScaleV26.display(palette.onIsland)
                  .copyWith(fontSize: 40, height: 1.15),
            ),
            const SizedBox(height: 10),
            Text(
              '${_transports[_transport]} · ${_transportNotes[_transport]}',
              style: SukoonTypeScaleV26.caption(
                palette.onIsland.withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
      ),
      _section('الميزانية والوسيلة'),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'ميزانية الرحلة',
              '${_ar(_budget.start)}–${_ar(_budget.end)} ألف',
              'اسحب الطرفين — فقاعة واحدة بتقول المدى كله',
            ),
            const SizedBox(height: 8),
            SukoonRangeSliderV42(
              values: _budget,
              min: 5,
              max: 60,
              divisions: 55,
              onChanged: (r) => setState(() => _budget = r),
              format: (v) => '${_ar(v)} ألف',
            ),
            const SizedBox(height: 14),
            Text(
              'يعني حوالي ${_arDec(perPerson)} ألف للفرد على ${_ar(_travelers)} مسافرين و${_ar(_nights)} ليالي.',
              style: SukoonTypeScaleV26.caption(palette.muted),
            ),
            const SizedBox(height: 28),
            SukoonQuadSwitchV42(
              index: _transport,
              labels: _transports,
              onChanged: (i) => setState(() => _transport = i),
            ),
          ],
        ),
      ),
      _section('المسافرون والليالي'),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SukoonStepperV40(
              value: _travelers,
              onChanged: (v) => setState(() => _travelers = v),
              min: 1,
              max: 8,
              label: 'عدد المسافرين',
            ),
            const SizedBox(height: 24),
            SukoonStepperV40(
              value: _nights,
              onChanged: (v) => setState(() => _nights = v),
              min: 1,
              max: 21,
              label: 'عدد الليالي في الأقصر',
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),
      // Booking earns two deliberate stages, not one accidental tap.
      SukoonTwoStageLongPressV42(
        label: 'اضغط مطولًا لحجز الرحلة',
        stage1Label: 'كمّل الضغط لتثبيت السعر',
        stage2Label: 'اتحجزت — رحلة سعيدة',
        onStage1: () {
          setState(() => _stage = 1);
          _snack(
            context,
            'اتثبّت سعر ${_transports[_transport]} لمدة ١٠ دقائق',
          );
        },
        onStage2: () {
          setState(() => _stage = 2);
          _snack(
            context,
            'اتحجزت رحلة الأقصر لـ${_ar(_travelers)} مسافرين، ${_ar(_nights)} ليالي',
          );
        },
      ),
      const SizedBox(height: 14),
      Text(
        switch (_stage) {
          1 => 'السعر متثبّت — كمّل الضغطة عشان الحجز يتم.',
          2 => 'الحجز تم واتأكد في الجزيرة فوق.',
          _ => 'المرحلة الأولى تثبّت السعر، والتانية تحجز فعلًا.',
        },
        style: SukoonTypeScaleV26.caption(palette.muted),
        textAlign: TextAlign.center,
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Food — dark room. Four-way spice, calorie range, quantity
// steppers on dish rows, seed confirm to place the order.
// ---------------------------------------------------------------------------

class V42FoodScreen extends StatefulWidget {
  const V42FoodScreen({super.key});
  @override
  State<V42FoodScreen> createState() => _V42FoodScreenState();
}

class _V42FoodScreenState extends State<V42FoodScreen> {
  // Sample data: tonight's order from a Cairo kitchen.
  int _spice = 1;
  SukoonRangeV42 _calories = const SukoonRangeV42(600, 900);
  final List<int> _qty = <int>[1, 0, 2];

  static const List<String> _spices = <String>['هادي', 'متوسط', 'حار', 'نار'];
  static const List<String> _dishes = <String>[
    'ملوخية بالأرانب',
    'فتة لحمة',
    'أرز معمّر',
  ];
  static const List<int> _prices = <int>[320, 280, 140];
  static const List<int> _dishCalories = <int>[640, 820, 450];

  int get _total => List<int>.generate(
    3,
    (i) => _qty[i] * _prices[i],
  ).fold(0, (a, b) => a + b);
  int get _totalCalories => List<int>.generate(
    3,
    (i) => _qty[i] * _dishCalories[i],
  ).fold(0, (a, b) => a + b);

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.darkPalette;
    final within =
        _totalCalories >= _calories.start && _totalCalories <= _calories.end;
    return _page(dark: true, <Widget>[
      // Dark-room header: one quiet line, then the headline.
      Row(
        children: <Widget>[
          SukoonSeedMarkV26(size: 9, color: palette.seed),
          const SizedBox(width: 8),
          Text(
            'مطبخ الليل · يوصل في ٣٥ دقيقة',
            style: SukoonTypeScaleV26.caption(palette.muted),
          ),
        ],
      ),
      const SizedBox(height: 14),
      Text(
        'عشا الليلة\nعلى ذوقك',
        style: SukoonTypeScaleV26.headline(palette.ink),
      ),
      const SizedBox(height: 28),
      _card(
        dark: true,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'حرارة الأكل',
              _spices[_spice],
              'أربعة مستويات، والبذرة تقف عند اختيارك',
              dark: true,
            ),
            const SizedBox(height: 16),
            SukoonQuadSwitchV42(
              index: _spice,
              labels: _spices,
              onChanged: (i) => setState(() => _spice = i),
              dark: true,
            ),
            const SizedBox(height: 28),
            _valueHead(
              'سعرات الوجبة',
              '${_ar(_calories.start)}–${_ar(_calories.end)}',
              'طلبك دلوقتي ${_money(_totalCalories)} سعرة',
              dark: true,
            ),
            const SizedBox(height: 8),
            SukoonRangeSliderV42(
              values: _calories,
              min: 200,
              max: 1600,
              divisions: 28,
              onChanged: (r) => setState(() => _calories = r),
              format: (v) => '${_ar(v)} سعرة',
              dark: true,
            ),
            const SizedBox(height: 12),
            Text(
              within
                  ? 'طلبك داخل نطاق السعرات اللي اخترته.'
                  : 'طلبك برّه النطاق — قلّل كمية أو وسّع المدى.',
              style: SukoonTypeScaleV26.caption(
                within ? palette.accent : palette.muted,
              ),
            ),
          ],
        ),
      ),
      _section('الأطباق والكميات', dark: true),
      _card(
        dark: true,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (var i = 0; i < _dishes.length; i++) ...<Widget>[
              if (i > 0) const SizedBox(height: 24),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          _dishes[i],
                          style: SukoonTypeScaleV26.title(palette.ink),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${_money(_prices[i])} ج.م · ${_money(_dishCalories[i])} سعرة',
                          style: SukoonTypeScaleV26.caption(palette.muted),
                        ),
                      ],
                    ),
                  ),
                  SukoonSeedMarkV26(
                    size: 9,
                    color: _qty[i] > 0 ? palette.seed : palette.hairline,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SukoonStepperV40(
                value: _qty[i],
                onChanged: (v) => setState(() => _qty[i] = v),
                min: 0,
                max: 6,
                label: 'كمية ${_dishes[i]}',
                dark: true,
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 24),
      SukoonSeedConfirmV42(
        label: 'تأكيد الطلب · ${_money(_total)} ج.م',
        islandMessage:
            'طلبك في الطريق — ${_money(_total)} ج.م وحرارة «${_spices[_spice]}»',
        onConfirmed: () {},
        dark: true,
      ),
      const SizedBox(height: 14),
      SukoonTactileButtonV40(
        label: 'إضافة حلو بعد العشا',
        primary: false,
        dark: true,
        icon: Icons.cake_rounded,
        onPressed: () => _snack(context, 'أم علي وأرز باللبن في قائمة الحلو'),
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Gen 3 room — all five new controls, light first (range and
// two-stage up top so mid-gesture states are visible), then the
// same five on a solid dark room. Counters stay live.
// ---------------------------------------------------------------------------

class V42Gen3Screen extends StatefulWidget {
  const V42Gen3Screen({super.key});
  @override
  State<V42Gen3Screen> createState() => _V42Gen3ScreenState();
}

class _V42Gen3ScreenState extends State<V42Gen3Screen> {
  // Light room state. Sample data: rent window, thousand EGP.
  SukoonRangeV42 _rent = const SukoonRangeV42(8, 15);
  int _stage = 0;
  double _temp = 24;
  double _humidity = 45;
  int _pace = 1;
  int _confirmed = 0;
  // Dark room state, independent so both rooms stay live.
  SukoonRangeV42 _darkHours = const SukoonRangeV42(21, 23);
  int _darkStage = 0;
  double _darkTemp = 21.5;
  double _darkHumidity = 50;
  int _darkScene = 2;
  int _darkConfirmed = 0;

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    const darkPalette = SukoonV28Palette.darkPalette;
    return _page(<Widget>[
      // Big numeral owns the top; title sits under its baseline.
      Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          Text(
            '42',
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
                    'الجيل التالت كله',
                    style: SukoonTypeScaleV26.headline(palette.ink),
                  ),
                  Text(
                    'خمسة عناصر، فاتح وداكن، كلها حية',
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
              'مدى بفقاعة موحّدة',
              '${_ar(_rent.start)}–${_ar(_rent.end)} ألف',
              'إيجار شهري — اسحب أي طرف والفقاعة تجمعهم',
            ),
            const SizedBox(height: 8),
            SukoonRangeSliderV42(
              values: _rent,
              min: 3,
              max: 30,
              divisions: 27,
              onChanged: (r) => setState(() => _rent = r),
              format: (v) => '${_ar(v)} ألف',
            ),
            const SizedBox(height: 28),
            SukoonTwoStageLongPressV42(
              label: 'اضغط مطولًا على مرحلتين',
              stage1Label: 'المرحلة الأولى تمت — كمّل',
              stage2Label: 'المرحلتين تموا',
              onStage1: () => setState(() => _stage = 1),
              onStage2: () {
                setState(() => _stage = 2);
                _snack(context, 'اكتملت المرحلتين');
              },
            ),
            const SizedBox(height: 12),
            Text(
              switch (_stage) {
                1 => 'وصلت للمرحلة الأولى — سيب ويلغي، كمّل ويتم.',
                2 => 'تمت المرحلتين في ضغطة واحدة.',
                _ => 'ضغطة واحدة، محطتين: تثبيت ثم تنفيذ.',
              },
              style: SukoonTypeScaleV26.caption(palette.muted),
              textAlign: TextAlign.center,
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
              'قرص مزدوج',
              '${_arDec(_temp)}°',
              'حرارة ورطوبة ${_ar(_humidity)}٪ في قرص واحد',
            ),
            const SizedBox(height: 12),
            Center(
              child: SukoonDualDialV42(
                temperature: _temp,
                humidity: _humidity,
                onTemperatureChanged: (v) => setState(() => _temp = v),
                onHumidityChanged: (v) => setState(() => _humidity = v),
              ),
            ),
            const SizedBox(height: 28),
            SukoonQuadSwitchV42(
              index: _pace,
              labels: const <String>['هادي', 'متوسط', 'سريع', 'أقصى'],
              onChanged: (i) => setState(() => _pace = i),
            ),
            const SizedBox(height: 28),
            SukoonSeedConfirmV42(
              label: 'تأكيد بالبذرة',
              islandMessage:
                  'وصل التأكيد للجزيرة — مرة رقم ${_ar(_confirmed + 1)}',
              onConfirmed: () => setState(() => _confirmed++),
            ),
            const SizedBox(height: 12),
            Text(
              'تأكيدات وصلت للجزيرة: ${_ar(_confirmed)}',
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
              'نفس الخمسة، ليلًا',
              style: SukoonTypeScaleV26.title(darkPalette.ink),
            ),
            const SizedBox(height: 6),
            Text(
              'السطح صلب والبذرة الذهبية هي اللمعة الوحيدة.',
              style: SukoonTypeScaleV26.caption(darkPalette.muted),
            ),
            const SizedBox(height: 20),
            _valueHead(
              'ساعات الهدوء',
              '${_ar(_darkHours.start)}–${_ar(_darkHours.end)}',
              'فقاعة موحّدة فوق الطرفين',
              dark: true,
            ),
            const SizedBox(height: 8),
            SukoonRangeSliderV42(
              values: _darkHours,
              min: 0,
              max: 24,
              divisions: 24,
              onChanged: (r) => setState(() => _darkHours = r),
              format: _ar,
              dark: true,
            ),
            const SizedBox(height: 28),
            SukoonTwoStageLongPressV42(
              label: 'اضغط مطولًا لإطفاء الكل',
              stage1Label: 'كمّل عشان يطفي فعلًا',
              stage2Label: 'انطفى كل شيء',
              onStage1: () => setState(() => _darkStage = 1),
              onStage2: () {
                setState(() => _darkStage = 2);
                _snack(context, 'انطفى كل شيء الليلة');
              },
              dark: true,
            ),
            const SizedBox(height: 12),
            Text(
              switch (_darkStage) {
                1 => 'المرحلة الأولى: اتقفلت الشاشات، باقي الأنوار.',
                2 => 'كله مطفي — نوم هادي.',
                _ => 'مرحلتين قبل ما البيت يضلم كله.',
              },
              style: SukoonTypeScaleV26.caption(darkPalette.muted),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            _valueHead(
              'مناخ الليل',
              '${_arDec(_darkTemp)}°',
              'رطوبة ${_ar(_darkHumidity)}٪ لنوم أعمق',
              dark: true,
            ),
            const SizedBox(height: 12),
            Center(
              child: SukoonDualDialV42(
                temperature: _darkTemp,
                humidity: _darkHumidity,
                onTemperatureChanged: (v) => setState(() => _darkTemp = v),
                onHumidityChanged: (v) => setState(() => _darkHumidity = v),
                dark: true,
              ),
            ),
            const SizedBox(height: 28),
            SukoonQuadSwitchV42(
              index: _darkScene,
              labels: const <String>['قراءة', 'فيلم', 'موسيقى', 'نوم'],
              onChanged: (i) => setState(() => _darkScene = i),
              dark: true,
            ),
            const SizedBox(height: 28),
            SukoonSeedConfirmV42(
              label: 'تأكيد وضع النوم',
              islandMessage: 'وضع النوم اتأكد في الجزيرة',
              onConfirmed: () => setState(() => _darkConfirmed++),
              dark: true,
            ),
            const SizedBox(height: 12),
            Text(
              'تأكيدات ليلية: ${_ar(_darkConfirmed)}',
              style: SukoonTypeScaleV26.caption(darkPalette.muted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    ]);
  }
}
