import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v41 demo — controls generation 2. Range windows, a
// three-way switch, a temperature dial, a hold-to-confirm button
// and a seed island that expands in place, composed with the v40
// tactile controls. Solid calm surfaces, functional glass only
// for the island/dock, one sage accent, gold seed micro, no glow,
// no gradient, no emoji icons. Headers vary per screen on purpose
// (split / balance numeral / square cover / minimal / dark room) —
// no repeated eyebrow stamp. Arabic RTL, realistic copy, sample
// data declared in place beside each control it feeds.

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

String _pct(double v) => '${_ar(v * 100)}٪';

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
// Hub — seed island that expands on tap, temperature dial hero,
// a price-window range, a three-way scene switch, then nav rows.
// ---------------------------------------------------------------------------

class V41HubScreen extends StatefulWidget {
  const V41HubScreen({super.key, this.extraTiles = const <Widget>[]});
  final List<Widget> extraTiles;
  @override
  State<V41HubScreen> createState() => _V41HubScreenState();
}

class _V41HubScreenState extends State<V41HubScreen> {
  bool _islandOpen = false;
  double _temp = 24.5;
  // Sample data: apartment search budget window, thousand EGP.
  SukoonRangeV41 _budget = const SukoonRangeV41(1800, 3200);
  int _scene = 1;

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
            ? 'التكييف على ${_arDec(_temp)}° والمشهد «${const <String>['صباح', 'نهار', 'ليل'][_scene]}» — اضغط للقفل'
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
                  'تحكم بمدى\nمش بنقطة',
                  style: SukoonTypeScaleV26.headline(palette.ink),
                ),
                const SizedBox(height: 10),
                Text(
                  'الجيل التاني: نافذة منزلقة وزر يتحمّل الضغط وجزيرة بذرة تتفتح مكانها.',
                  style: SukoonTypeScaleV26.body(palette.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '41',
            style: SukoonTypeScaleV26.display(palette.accent)
                .copyWith(fontSize: 76, height: 1),
          ),
        ],
      ),
      const SizedBox(height: 28),
      // Temperature dial hero: the control IS the hero.
      _card(
        Column(
          children: <Widget>[
            _valueHead(
              'حرارة الصالة',
              '${_arDec(_temp)}°',
              'لفّ القرص — البذرة تقف عند كل نص درجة',
            ),
            const SizedBox(height: 12),
            Center(
              child: SukoonTemperatureDialV41(
                value: _temp,
                onChanged: (v) => setState(() => _temp = v),
                min: 16,
                max: 30,
                label: 'التكييف',
              ),
            ),
          ],
        ),
      ),
      _section('نافذة ومشهد'),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SukoonRangeSliderV41(
              value: _budget,
              onChanged: (r) => setState(() => _budget = r),
              min: 500,
              max: 6000,
              divisions: 55,
              label: 'ميزانية الشقة (ألف ج.م)',
              format: (r) => '${_money(r.start)} – ${_money(r.end)}',
            ),
            const SizedBox(height: 28),
            SukoonTripleSwitchV41(
              options: const <String>['صباح', 'نهار', 'ليل'],
              index: _scene,
              onChanged: (i) => setState(() => _scene = i),
              label: 'مشهد الإضاءة',
            ),
          ],
        ),
      ),
      _section('شاشات الجيل التاني'),
      row(
        '01',
        'محفظة بالتحكم',
        'اضغط مطولًا',
        'حد تحويل ومبلغ وتأكيد بالضغط الطويل',
        const V41WalletControlsScreen(),
      ),
      row(
        '02',
        'موسيقى بالتحكم',
        'يُشغَّل الآن',
        'تكرار ثلاثي ونافذة مؤقّت نوم وجزيرة مفتوحة',
        const V41MusicControlsScreen(),
      ),
      row(
        '03',
        'إعدادات الجيل التاني',
        'حرارة ومظهر',
        'قرص حرارة ونافذة سطوع وإعادة ضبط بالضغط',
        const V41SettingsControlsScreen(),
      ),
      row(
        '04',
        'كل عناصر الجيل التاني',
        'فاتح وداكن',
        'الخمسة كلهم في غرفة فاتحة وغرفة داكنة',
        const V41Gen2Screen(),
        last: widget.extraTiles.isEmpty,
      ),
      ...widget.extraTiles,
    ]);
  }
}

// ---------------------------------------------------------------------------
// Wallet — recomposed around controls, not a text ledger: balance
// numeral hero, transfer-limit window, amount stepper, account-type
// triple, press-card accounts, hold-to-confirm transfer.
// ---------------------------------------------------------------------------

class V41WalletControlsScreen extends StatefulWidget {
  const V41WalletControlsScreen({super.key});
  @override
  State<V41WalletControlsScreen> createState() =>
      _V41WalletControlsScreenState();
}

class _V41WalletControlsScreenState extends State<V41WalletControlsScreen> {
  // Sample data: balances and limits in EGP, declared here.
  static const double _balance = 48250;
  SukoonRangeV41 _limit = const SukoonRangeV41(1000, 20000);
  int _amountThousands = 5;
  int _accountType = 0;
  int _fromAccount = 0;

  static const List<String> _types = <String>['جاري', 'توفير', 'أعمال'];
  static const List<String> _accounts = <String>[
    'الحساب الرئيسي',
    'حساب السفر',
  ];
  static const List<double> _accountBalances = <double>[48250, 12740];

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    final amount = _amountThousands * 1000;
    final withinLimit = amount >= _limit.start && amount <= _limit.end;
    return _page(<Widget>[
      const SukoonIslandPillV28(textAr: 'v41 · محفظة'),
      const SizedBox(height: 28),
      // Balance numeral owns the top; no eyebrow stamp.
      Text('الرصيد المتاح', style: SukoonTypeScaleV26.caption(palette.muted)),
      const SizedBox(height: 6),
      Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: <Widget>[
          Flexible(
            child: Text(
              _money(_balance),
              style: SukoonTypeScaleV26.display(palette.ink)
                  .copyWith(fontSize: 64, height: 1),
            ),
          ),
          const SizedBox(width: 10),
          Text('ج.م', style: SukoonTypeScaleV26.title(palette.accent)),
        ],
      ),
      const SizedBox(height: 8),
      Text(
        'حساب ${_types[_accountType]} · آخر حركة: مرتب ١٥ ديسمبر',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      const SizedBox(height: 28),
      // Account press cards: the source of the transfer, tappable.
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (var i = 0; i < _accounts.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(width: 12),
            Expanded(
              child: SukoonPressCardV40(
                onTap: () => setState(() => _fromAccount = i),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Icon(
                          i == 0
                              ? Icons.account_balance_wallet_rounded
                              : Icons.flight_rounded,
                          color: palette.accent,
                          size: 22,
                        ),
                        const Spacer(),
                        if (_fromAccount == i)
                          SukoonSeedMarkV26(size: 9, color: palette.seed),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _accounts[i],
                      style: SukoonTypeScaleV26.title(palette.ink),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_money(_accountBalances[i])} ج.م',
                      style: SukoonTypeScaleV26.caption(palette.muted),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _fromAccount == i ? 'التحويل منه' : 'اضغط للاختيار',
                      style: SukoonTypeScaleV26.caption(palette.accent),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
      _section('تحويل جديد'),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SukoonTripleSwitchV41(
              options: _types,
              index: _accountType,
              onChanged: (i) => setState(() => _accountType = i),
              label: 'نوع الحساب المستقبِل',
            ),
            const SizedBox(height: 28),
            SukoonStepperV40(
              value: _amountThousands,
              onChanged: (v) => setState(() => _amountThousands = v),
              min: 1,
              max: 50,
              label: 'مبلغ التحويل (ألف ج.م)',
            ),
            const SizedBox(height: 28),
            SukoonRangeSliderV41(
              value: _limit,
              onChanged: (r) => setState(() => _limit = r),
              min: 0,
              max: 50000,
              divisions: 50,
              label: 'حد التحويل اليومي المسموح',
              format: (r) => '${_money(r.start)} – ${_money(r.end)} ج.م',
            ),
            const SizedBox(height: 16),
            Text(
              withinLimit
                  ? 'المبلغ ${_money(amount)} ج.م داخل الحد المسموح.'
                  : 'المبلغ ${_money(amount)} ج.م برّه الحد — وسّع النافذة أو قلّل المبلغ.',
              style: SukoonTypeScaleV26.caption(
                withinLimit ? palette.accent : palette.muted,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),
      // Hold-to-confirm: money moves only on a deliberate press.
      SukoonLongPressButtonV41(
        label: 'اضغط مطولًا لتأكيد التحويل',
        hint: 'سيب قبل ما تكمّل ويلغي نفسه',
        icon: Icons.lock_rounded,
        duration: const Duration(milliseconds: 1400),
        onCompleted: () => _snack(
          context,
          withinLimit
              ? 'اتحوّل ${_money(amount)} ج.م من ${_accounts[_fromAccount]} لحساب ${_types[_accountType]}'
              : 'ما اتحوّلش — المبلغ برّه الحد المسموح',
        ),
      ),
      const SizedBox(height: 14),
      Row(
        children: <Widget>[
          Expanded(
            child: SukoonTactileButtonV40(
              label: 'طلب أموال',
              primary: false,
              icon: Icons.call_received_rounded,
              onPressed: () =>
                  _snack(context, 'رابط طلب الأموال جاهز للمشاركة'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SukoonTactileButtonV40(
              label: 'دفع فاتورة',
              primary: false,
              icon: Icons.receipt_long_rounded,
              onPressed: () =>
                  _snack(context, 'فواتير ديسمبر: كهرباء ومياه ونت'),
            ),
          ),
        ],
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Music — square solid cover, seed progress + volume, tactile
// transport, three-way repeat, sleep-timer window, open island.
// ---------------------------------------------------------------------------

class V41MusicControlsScreen extends StatefulWidget {
  const V41MusicControlsScreen({super.key});
  @override
  State<V41MusicControlsScreen> createState() => _V41MusicControlsScreenState();
}

class _V41MusicControlsScreenState extends State<V41MusicControlsScreen> {
  bool _playing = true;
  bool _islandOpen = true;
  double _progress = 0.38; // of ٤:١٢, sample track length
  double _volume = 0.62;
  int _repeat = 1;
  // Sample data: sleep timer fade window, minutes from now.
  SukoonRangeV41 _sleepWindow = const SukoonRangeV41(20, 45);

  static const List<String> _repeatModes = <String>['إيقاف', 'الكل', 'الأغنية'];

  String _time(double v) {
    final total = (v * 252).round();
    final m = total ~/ 60;
    final s = total % 60;
    return '${_ar(m)}:${_ar(s).padLeft(2, '٠')}';
  }

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    return _page(<Widget>[
      // Now-playing island, expanded; tap collapses it.
      SukoonSeedIslandV41(
        expanded: _islandOpen,
        title: 'ليل القاهرة',
        subtitle: _islandOpen
            ? 'فرقة النيل الهادئة · ${_time(_progress)} من ٤:١٢ · تكرار: ${_repeatModes[_repeat]}'
            : 'اضغط لعرض ما يُشغَّل الآن',
        value: _playing ? 'يُشغَّل' : 'متوقف',
        icon: Icons.music_note_rounded,
        onTap: () => setState(() => _islandOpen = !_islandOpen),
      ),
      const SizedBox(height: 24),
      // Square art: solid sage, one gold seed, title set in type.
      AspectRatio(
        aspectRatio: 1,
        child: Container(
          decoration: BoxDecoration(
            color: palette.accent,
            borderRadius: _petal(36),
          ),
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const SukoonSeedMarkV26(size: 16, color: Color(0xFFC9A86A)),
              const Spacer(),
              Text(
                'ليل القاهرة',
                style: SukoonTypeScaleV26.display(palette.onIsland)
                    .copyWith(fontSize: 40),
              ),
              const SizedBox(height: 6),
              Text(
                'ألبوم «سكون» · ٢٠٢٦',
                style: SukoonTypeScaleV26.caption(
                  palette.onIsland.withValues(alpha: 0.75),
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 24),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'ليل القاهرة',
                  style: SukoonTypeScaleV26.headline(palette.ink),
                ),
                const SizedBox(height: 2),
                Text(
                  'فرقة النيل الهادئة',
                  style: SukoonTypeScaleV26.body(palette.muted),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              '٤:١٢',
              style: SukoonTypeScaleV26.ledgerValue(palette.muted),
            ),
          ),
        ],
      ),
      const SizedBox(height: 20),
      SukoonSeedSliderV40(
        value: _progress,
        onChanged: (v) => setState(() => _progress = v),
        label: 'التقدم',
        format: _time,
      ),
      const SizedBox(height: 20),
      Row(
        children: <Widget>[
          Expanded(
            child: SukoonTactileButtonV40(
              label: '',
              primary: false,
              icon: Icons.skip_previous_rounded,
              onPressed: () => setState(() => _progress = 0),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: SukoonTactileButtonV40(
              label: _playing ? 'إيقاف' : 'تشغيل',
              icon: _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
              onPressed: () => setState(() => _playing = !_playing),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SukoonTactileButtonV40(
              label: '',
              primary: false,
              icon: Icons.skip_next_rounded,
              onPressed: () =>
                  _snack(context, 'الأغنية الجاية: صباح على النيل'),
            ),
          ),
        ],
      ),
      _section('الصوت والتكرار'),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SukoonSeedSliderV40(
              value: _volume,
              onChanged: (v) => setState(() => _volume = v),
              label: 'مستوى الصوت',
              format: _pct,
            ),
            const SizedBox(height: 28),
            SukoonTripleSwitchV41(
              options: _repeatModes,
              index: _repeat,
              onChanged: (i) => setState(() => _repeat = i),
              label: 'وضع التكرار',
            ),
          ],
        ),
      ),
      _section('مؤقّت النوم'),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SukoonRangeSliderV41(
              value: _sleepWindow,
              onChanged: (r) => setState(() => _sleepWindow = r),
              min: 0,
              max: 90,
              divisions: 18,
              label: 'نافذة خفوت الصوت (دقيقة)',
              format: (r) => 'بعد ${_ar(r.start)} – ${_ar(r.end)} دقيقة',
            ),
            const SizedBox(height: 14),
            Text(
              'الصوت هيخفت تدريجيًا بين الدقيقة ${_ar(_sleepWindow.start)} و${_ar(_sleepWindow.end)} وبعدين يقف.',
              style: SukoonTypeScaleV26.caption(palette.muted),
            ),
          ],
        ),
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Settings — minimal header, temperature dial, three-way theme,
// seed toggles, brightness window, hold-to-reset at the bottom.
// ---------------------------------------------------------------------------

class V41SettingsControlsScreen extends StatefulWidget {
  const V41SettingsControlsScreen({super.key});
  @override
  State<V41SettingsControlsScreen> createState() =>
      _V41SettingsControlsScreenState();
}

class _V41SettingsControlsScreenState extends State<V41SettingsControlsScreen> {
  double _temp = 23;
  int _theme = 2;
  bool _notifications = true;
  bool _haptics = true;
  // Sample data: auto-brightness allowed window, percent.
  SukoonRangeV41 _brightness = const SukoonRangeV41(25, 80);

  static const List<String> _themes = <String>['فاتح', 'داكن', 'تلقائي'];

  void _reset() {
    setState(() {
      _temp = 23;
      _theme = 2;
      _notifications = true;
      _haptics = true;
      _brightness = const SukoonRangeV41(25, 80);
    });
    _snack(context, 'رجعت كل الإعدادات لضبط المصنع');
  }

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    return _page(<Widget>[
      // Minimal header: title and one hairline. Nothing else.
      Text(
        'إعدادات الجيل التاني',
        style: SukoonTypeScaleV26.headline(palette.ink),
      ),
      const SizedBox(height: 8),
      Text(
        'حرارة ومظهر وسطوع — وكل تغيير بيبان في الجزيرة فوق.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      const SizedBox(height: 20),
      Divider(height: 1, color: palette.hairline),
      const SizedBox(height: 28),
      _card(
        Column(
          children: <Widget>[
            _valueHead(
              'حرارة الغرفة الافتراضية',
              '${_arDec(_temp)}°',
              'تتطبق لما ترجع البيت',
            ),
            const SizedBox(height: 12),
            Center(
              child: SukoonTemperatureDialV41(
                value: _temp,
                onChanged: (v) => setState(() => _temp = v),
                min: 16,
                max: 30,
                label: 'الحرارة',
              ),
            ),
          ],
        ),
      ),
      _section('المظهر والسطوع'),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SukoonTripleSwitchV41(
              options: _themes,
              index: _theme,
              onChanged: (i) => setState(() => _theme = i),
              label: 'المظهر',
            ),
            const SizedBox(height: 28),
            SukoonRangeSliderV41(
              value: _brightness,
              onChanged: (r) => setState(() => _brightness = r),
              min: 0,
              max: 100,
              divisions: 20,
              label: 'نافذة السطوع التلقائي',
              format: (r) => '${_ar(r.start)}٪ – ${_ar(r.end)}٪',
            ),
            const SizedBox(height: 14),
            Text(
              'السطوع التلقائي مش هيخرج برّه ${_ar(_brightness.start)}٪ و${_ar(_brightness.end)}٪ مهما اتغيرت الإضاءة.',
              style: SukoonTypeScaleV26.caption(palette.muted),
            ),
          ],
        ),
      ),
      _section('التنبيهات واللمس'),
      _card(
        Column(
          children: <Widget>[
            SukoonSeedToggleV40(
              value: _notifications,
              onChanged: (v) => setState(() => _notifications = v),
              label: 'الإشعارات',
              note: 'تنبيهات هادية في الجزيرة بس',
            ),
            const SizedBox(height: 24),
            SukoonSeedToggleV40(
              value: _haptics,
              onChanged: (v) => setState(() => _haptics = v),
              label: 'الاهتزاز اللمسي',
              note: 'نبضة خفيفة مع كل ضغطة زر',
            ),
          ],
        ),
      ),
      const SizedBox(height: 32),
      // Destructive-ish action earns the hold, not a dialog.
      SukoonLongPressButtonV41(
        label: 'اضغط مطولًا لإعادة الضبط',
        hint: 'هيرجع الحرارة والمظهر والسطوع لأصلهم',
        icon: Icons.restart_alt_rounded,
        primary: false,
        duration: const Duration(milliseconds: 1600),
        onCompleted: _reset,
      ),
      const SizedBox(height: 14),
      SukoonTactileButtonV40(
        label: 'حفظ الإعدادات',
        icon: Icons.check_rounded,
        onPressed: () => _snack(
          context,
          'اتحفظت: ${_arDec(_temp)}° · مظهر ${_themes[_theme]} · سطوع ${_ar(_brightness.start)}٪–${_ar(_brightness.end)}٪',
        ),
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Gen 2 room — all five new controls, light first, then the same
// five on a solid dark room. Long-press carries a live counter.
// ---------------------------------------------------------------------------

class V41Gen2Screen extends StatefulWidget {
  const V41Gen2Screen({super.key});
  @override
  State<V41Gen2Screen> createState() => _V41Gen2ScreenState();
}

class _V41Gen2ScreenState extends State<V41Gen2Screen> {
  // Light room state. Sample data: rent window, thousand EGP.
  bool _islandOpen = false;
  double _temp = 24;
  SukoonRangeV41 _rent = const SukoonRangeV41(8, 15);
  int _pace = 1;
  int _holds = 0;
  // Dark room state, independent so both rooms stay live.
  bool _darkIslandOpen = true;
  double _darkTemp = 21.5;
  SukoonRangeV41 _darkHours = const SukoonRangeV41(21, 23);
  int _darkScene = 2;
  int _darkHolds = 0;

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
            '41',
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
                    'الجيل التاني كله',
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
      SukoonSeedIslandV41(
        expanded: _islandOpen,
        title: 'جزيرة البذرة',
        subtitle: _islandOpen
            ? 'مفتوحة: الحرارة ${_arDec(_temp)}° والإيجار ${_ar(_rent.start)}–${_ar(_rent.end)} ألف'
            : 'اضغط عشان تتفتح مكانها',
        value: '${_arDec(_temp)}°',
        icon: Icons.thermostat_rounded,
        onTap: () => setState(() => _islandOpen = !_islandOpen),
      ),
      const SizedBox(height: 20),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead('قرص الحرارة', '${_arDec(_temp)}°', 'من ١٦ لـ٣٠ درجة'),
            const SizedBox(height: 8),
            Center(
              child: SukoonTemperatureDialV41(
                value: _temp,
                onChanged: (v) => setState(() => _temp = v),
                min: 16,
                max: 30,
                label: 'الحرارة',
              ),
            ),
            const SizedBox(height: 28),
            SukoonRangeSliderV41(
              value: _rent,
              onChanged: (r) => setState(() => _rent = r),
              min: 3,
              max: 30,
              divisions: 27,
              label: 'إيجار شهري (ألف ج.م)',
              format: (r) => '${_ar(r.start)} – ${_ar(r.end)} ألف',
            ),
            const SizedBox(height: 28),
            SukoonTripleSwitchV41(
              options: const <String>['هادي', 'متوسط', 'سريع'],
              index: _pace,
              onChanged: (i) => setState(() => _pace = i),
              label: 'إيقاع الحركة',
            ),
            const SizedBox(height: 28),
            SukoonLongPressButtonV41(
              label: 'اضغط مطولًا للتجربة',
              hint: 'كمّل الضغطة والعدّاد يزيد',
              icon: Icons.touch_app_rounded,
              duration: const Duration(milliseconds: 1000),
              onCompleted: () {
                setState(() => _holds++);
                _snack(context, 'اكتملت الضغطة رقم ${_ar(_holds)}');
              },
            ),
            const SizedBox(height: 14),
            Text(
              'ضغطات مكتملة: ${_ar(_holds)}',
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
            SukoonSeedIslandV41(
              expanded: _darkIslandOpen,
              title: 'وضع النوم',
              subtitle: _darkIslandOpen
                  ? 'من ${_ar(_darkHours.start)} لـ${_ar(_darkHours.end)} · الحرارة ${_arDec(_darkTemp)}°'
                  : 'اضغط عشان تتفتح مكانها',
              value: '${_arDec(_darkTemp)}°',
              icon: Icons.nightlight_round,
              dark: true,
              onTap: () => setState(() => _darkIslandOpen = !_darkIslandOpen),
            ),
            const SizedBox(height: 20),
            _valueHead(
              'حرارة الليل',
              '${_arDec(_darkTemp)}°',
              'أبرد شوية لنوم أعمق',
              dark: true,
            ),
            const SizedBox(height: 8),
            Center(
              child: SukoonTemperatureDialV41(
                value: _darkTemp,
                onChanged: (v) => setState(() => _darkTemp = v),
                min: 16,
                max: 30,
                label: 'حرارة الليل',
                dark: true,
              ),
            ),
            const SizedBox(height: 28),
            SukoonRangeSliderV41(
              value: _darkHours,
              onChanged: (r) => setState(() => _darkHours = r),
              min: 0,
              max: 24,
              divisions: 24,
              label: 'ساعات الهدوء',
              format: (r) => '${_ar(r.start)} – ${_ar(r.end)}',
              dark: true,
            ),
            const SizedBox(height: 28),
            SukoonTripleSwitchV41(
              options: const <String>['قراءة', 'فيلم', 'نوم'],
              index: _darkScene,
              onChanged: (i) => setState(() => _darkScene = i),
              label: 'مشهد الليل',
              dark: true,
            ),
            const SizedBox(height: 28),
            SukoonLongPressButtonV41(
              label: 'اضغط مطولًا لإطفاء الكل',
              hint: 'سيب قبل ما تكمّل ويلغي نفسه',
              icon: Icons.power_settings_new_rounded,
              dark: true,
              duration: const Duration(milliseconds: 1200),
              onCompleted: () {
                setState(() => _darkHolds++);
                _snack(
                  context,
                  'انطفى كل شيء — مرة رقم ${_ar(_darkHolds)} الليلة',
                );
              },
            ),
            const SizedBox(height: 14),
            Text(
              'إطفاءات مكتملة: ${_ar(_darkHolds)}',
              style: SukoonTypeScaleV26.caption(darkPalette.muted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    ]);
  }
}
