import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v40 demo — tactile controls generation. Every control
// is big, physical and honest: press depth, seed thumb, dial
// detents. Solid surfaces, functional glass only for the island
// pill and the music dock, one sage accent, gold seed micro,
// no glow, no gradient, no emoji icons. Headers vary per screen
// on purpose (split / big numeral / minimal / dial hero) — the
// repeated eyebrow+folio stamp is retired. Arabic RTL, realistic
// copy, sample data declared in place.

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
String _ar(num v) => v
    .round()
    .toString()
    .replaceAllMapped(RegExp(r'\d'), (m) => '٠١٢٣٤٥٦٧٨٩'[int.parse(m[0]!)]);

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

// ---------------------------------------------------------------------------
// Hub — flagship controls home. Split header (title | giant 40),
// dial hero with live value, tactile pair, toggle, slider, ledger nav.
// ---------------------------------------------------------------------------

class V40HubScreen extends StatefulWidget {
  const V40HubScreen({super.key, this.extraTiles = const <Widget>[]});
  final List<Widget> extraTiles;
  @override
  State<V40HubScreen> createState() => _V40HubScreenState();
}

class _V40HubScreenState extends State<V40HubScreen> {
  double _brightness = 72;
  double _volume = 0.45;
  bool _autoNight = true;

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
      const SukoonIslandPillV28(textAr: 'v40 · لمس حي'),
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
                  'أزرار تحسّها\nقبل ما تشوفها',
                  style: SukoonTypeScaleV26.headline(palette.ink),
                ),
                const SizedBox(height: 10),
                Text(
                  'جيل تحكم لمسي كامل: قرص وبذرة ومنزلق — كل ضغطة ليها عمق ورد فعل.',
                  style: SukoonTypeScaleV26.body(palette.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '40',
            style: SukoonTypeScaleV26.display(
              palette.accent,
            ).copyWith(fontSize: 76, height: 1),
          ),
        ],
      ),
      const SizedBox(height: 28),
      // Dial hero: the control IS the hero, value live beside it.
      _card(
        Column(
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'سطوع الشاشة',
                        style: SukoonTypeScaleV26.title(palette.ink),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'لفّ القرص — القيمة بتتحرك مع إصبعك',
                        style: SukoonTypeScaleV26.caption(palette.muted),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${_ar(_brightness)}٪',
                  style: SukoonTypeScaleV26.display(palette.ink),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Center(
              child: SukoonDialV40(
                value: _brightness,
                onChanged: (v) => setState(() => _brightness = v),
                label: 'السطوع',
                unit: '٪',
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      Row(
        children: <Widget>[
          Expanded(
            child: SukoonTactileButtonV40(
              label: 'تطبيق',
              icon: Icons.check_rounded,
              onPressed: () => _snack(
                context,
                'اتطبق: سطوع ${_ar(_brightness)}٪ وصوت ${_pct(_volume)}',
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SukoonTactileButtonV40(
              label: 'إعادة',
              primary: false,
              icon: Icons.refresh_rounded,
              onPressed: () => setState(() {
                _brightness = 72;
                _volume = 0.45;
                _autoNight = true;
              }),
            ),
          ),
        ],
      ),
      _section('تحكم سريع'),
      _card(
        Column(
          children: <Widget>[
            SukoonSeedToggleV40(
              value: _autoNight,
              onChanged: (v) => setState(() => _autoNight = v),
              label: 'الوضع الليلي التلقائي',
              note: 'يبدأ مع المغرب وينتهي مع الفجر',
            ),
            const SizedBox(height: 24),
            SukoonSeedSliderV40(
              value: _volume,
              onChanged: (v) => setState(() => _volume = v),
              label: 'مستوى الصوت',
              format: _pct,
            ),
          ],
        ),
      ),
      _section('شاشات التحكم'),
      row(
        '01',
        'الأزرار اللمسية',
        'ضغط وعمق',
        'أساسي وثانوي وتحميل ومعطّل وداكن',
        const V40ButtonsScreen(),
      ),
      row(
        '02',
        'المنزلقات والقرص',
        'بذرة تنزلق',
        'تقسيمات ومقاطع وعدّاد وقرص صغير',
        const V40SlidersScreen(),
      ),
      row(
        '03',
        'تحكم داكن',
        'ليل هادي',
        'نفس اللمس على سطح داكن فاخر',
        const V40DarkControlsScreen(),
      ),
      row(
        '04',
        'تحكم الموسيقى',
        'يُشغَّل الآن',
        'غلاف مربع ورصيف زجاجي وظيفي',
        const V40MusicControlsScreen(),
      ),
      row(
        '05',
        'إعدادات باللمس',
        'دفتر حي',
        'مفاتيح ومقاطع وعدّادات في دفتر واحد',
        const V40SettingsControlsScreen(),
        last: widget.extraTiles.isEmpty,
      ),
      ...widget.extraTiles,
    ]);
  }
}

// ---------------------------------------------------------------------------
// Buttons — big-numeral header, every variant and state, press cards,
// then a dark room inside the light page.
// ---------------------------------------------------------------------------

class V40ButtonsScreen extends StatefulWidget {
  const V40ButtonsScreen({super.key});
  @override
  State<V40ButtonsScreen> createState() => _V40ButtonsScreenState();
}

class _V40ButtonsScreenState extends State<V40ButtonsScreen> {
  int _presses = 0;

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    const darkPalette = SukoonV28Palette.darkPalette;
    void pressed(String what) {
      setState(() => _presses++);
      _snack(context, '$what — ضغطة رقم ${_ar(_presses)}');
    }

    return _page(<Widget>[
      // Big numeral owns the top; title sits under its baseline.
      Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          Text(
            '40',
            style: SukoonTypeScaleV26.display(
              palette.ink,
            ).copyWith(fontSize: 92, height: 0.95),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'الزر اللمسي',
                    style: SukoonTypeScaleV26.headline(palette.ink),
                  ),
                  Text(
                    'ينضغط بعمق ويرجع ببطء — زي زر حقيقي',
                    style: SukoonTypeScaleV26.caption(palette.muted),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 28),
      SukoonTactileButtonV40(
        label: 'إتمام الشراء · ١٬٢٥٠ ج.م',
        icon: Icons.lock_rounded,
        onPressed: () => pressed('إتمام الشراء'),
      ),
      const SizedBox(height: 14),
      Row(
        children: <Widget>[
          Expanded(
            child: SukoonTactileButtonV40(
              label: 'حفظ لاحقًا',
              primary: false,
              icon: Icons.bookmark_rounded,
              onPressed: () => pressed('حفظ لاحقًا'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SukoonTactileButtonV40(
              label: 'مشاركة',
              primary: false,
              icon: Icons.share_rounded,
              onPressed: () => pressed('مشاركة'),
            ),
          ),
        ],
      ),
      _section('الحالات'),
      FractionallySizedBox(
        widthFactor: 0.72,
        alignment: AlignmentDirectional.centerStart,
        child: SukoonTactileButtonV40(
          label: 'جارٍ تأكيد الطلب',
          loading: true,
          onPressed: () {},
        ),
      ),
      const SizedBox(height: 14),
      Row(
        children: <Widget>[
          Expanded(
            flex: 3,
            child: SukoonTactileButtonV40(
              label: 'غير متاح حاليًا',
              onPressed: null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: SukoonTactileButtonV40(
              label: 'معطّل',
              primary: false,
              onPressed: null,
            ),
          ),
        ],
      ),
      _section('بطاقات تنضغط'),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: SukoonPressCardV40(
              onTap: () => pressed('بطاقة التوصيل'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const SukoonSeedMarkV26(size: 10),
                  const SizedBox(height: 12),
                  Text(
                    'توصيل اليوم',
                    style: SukoonTypeScaleV26.title(palette.ink),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'قبل ٩ مساءً · ٤٥ ج.م',
                    style: SukoonTypeScaleV26.caption(palette.muted),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SukoonPressCardV40(
              onTap: () => pressed('بطاقة الاستلام'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(Icons.storefront_rounded, color: palette.accent),
                  const SizedBox(height: 12),
                  Text(
                    'استلام من الفرع',
                    style: SukoonTypeScaleV26.title(palette.ink),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'مدينة نصر · مجانًا',
                    style: SukoonTypeScaleV26.caption(palette.muted),
                  ),
                ],
              ),
            ),
          ),
        ],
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
              'نفس اللمس، ليلًا',
              style: SukoonTypeScaleV26.title(darkPalette.ink),
            ),
            const SizedBox(height: 6),
            Text(
              'السطح صلب والبذرة الذهبية هي اللمعة الوحيدة.',
              style: SukoonTypeScaleV26.caption(darkPalette.muted),
            ),
            const SizedBox(height: 20),
            SukoonTactileButtonV40(
              label: 'تأكيد الحجز',
              dark: true,
              icon: Icons.check_rounded,
              onPressed: () => pressed('تأكيد الحجز'),
            ),
            const SizedBox(height: 12),
            SukoonTactileButtonV40(
              label: 'إلغاء',
              primary: false,
              dark: true,
              onPressed: () => pressed('إلغاء'),
            ),
            const SizedBox(height: 12),
            SukoonTactileButtonV40(
              label: 'جارٍ الحجز',
              dark: true,
              loading: true,
              onPressed: () {},
            ),
          ],
        ),
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Sliders — minimal header, one hairline, then controls at full size:
// continuous, divided, segmented, stepper, small dial.
// ---------------------------------------------------------------------------

class V40SlidersScreen extends StatefulWidget {
  const V40SlidersScreen({super.key});
  @override
  State<V40SlidersScreen> createState() => _V40SlidersScreenState();
}

class _V40SlidersScreenState extends State<V40SlidersScreen> {
  double _brightness = 0.68;
  double _fontStep = 2;
  double _warmth = 0.35;
  int _speed = 1;
  int _guests = 4;
  double _timer = 25;

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    return _page(<Widget>[
      // Minimal header: title and one hairline. Nothing else.
      Text('انزلق بالبذرة', style: SukoonTypeScaleV26.headline(palette.ink)),
      const SizedBox(height: 8),
      Text(
        'المقبض بذرة ذهبية تكبر تحت إصبعك والقيمة فوقها دايمًا.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      const SizedBox(height: 20),
      Divider(height: 1, color: palette.hairline),
      const SizedBox(height: 28),
      _card(
        Column(
          children: <Widget>[
            SukoonSeedSliderV40(
              value: _brightness,
              onChanged: (v) => setState(() => _brightness = v),
              label: 'سطوع الشاشة',
              format: _pct,
            ),
            const SizedBox(height: 28),
            SukoonSeedSliderV40(
              value: _fontStep,
              onChanged: (v) => setState(() => _fontStep = v),
              min: 0,
              max: 4,
              divisions: 4,
              label: 'حجم الخط',
              format: (v) => const <String>[
                'صغير',
                'متوسط',
                'كبير',
                'أكبر',
                'الأكبر',
              ][v.round().clamp(0, 4)],
            ),
            const SizedBox(height: 28),
            SukoonSeedSliderV40(
              value: _warmth,
              onChanged: (v) => setState(() => _warmth = v),
              label: 'دفء الإضاءة',
              format: (v) => v < 0.34
                  ? 'باردة'
                  : v < 0.67
                  ? 'طبيعية'
                  : 'دافئة',
            ),
          ],
        ),
      ),
      _section('مقاطع وعدّاد'),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'سرعة التشغيل',
              style: SukoonTypeScaleV26.title(palette.ink),
            ),
            const SizedBox(height: 14),
            SukoonSegmentedV40(
              options: const <String>['٠٫٥x', '١x', '١٫٥x', '٢x'],
              selected: _speed,
              onChanged: (i) => setState(() => _speed = i),
            ),
            const SizedBox(height: 28),
            SukoonStepperV40(
              value: _guests,
              onChanged: (v) => setState(() => _guests = v),
              min: 1,
              max: 12,
              label: 'عدد الضيوف',
            ),
          ],
        ),
      ),
      _section('قرص صغير'),
      _card(
        Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'مؤقّت التركيز',
                    style: SukoonTypeScaleV26.title(palette.ink),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'لفّ القرص لضبط الجلسة، والبذرة تقف عند كل خمس دقائق.',
                    style: SukoonTypeScaleV26.body(palette.muted),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${_ar(_timer)} دقيقة',
                    style: SukoonTypeScaleV26.ledgerValue(palette.accent),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            SukoonDialV40(
              value: _timer,
              onChanged: (v) => setState(() => _timer = v),
              min: 5,
              max: 90,
              label: 'التركيز',
              unit: 'د',
            ),
          ],
        ),
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Dark controls — luxury night room. Dial hero first, no eyebrow stamp.
// ---------------------------------------------------------------------------

class V40DarkControlsScreen extends StatefulWidget {
  const V40DarkControlsScreen({super.key});
  @override
  State<V40DarkControlsScreen> createState() => _V40DarkControlsScreenState();
}

class _V40DarkControlsScreenState extends State<V40DarkControlsScreen> {
  double _lamp = 40;
  double _volume = 0.3;
  bool _sleep = true;
  bool _dnd = false;
  int _scene = 1;
  int _wakeHour = 7;

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.darkPalette;
    return _page(
      <Widget>[
        const SukoonIslandPillV28(
          textAr: 'ليلة هادية',
          palette: SukoonV28Palette.darkPalette,
        ),
        const SizedBox(height: 28),
        Text(
          'غرفة النوم',
          style: SukoonTypeScaleV26.display(palette.ink),
        ),
        const SizedBox(height: 8),
        Text(
          'إضاءة وصوت وموعد صحيان — كلها بلمسة واحدة ومن غير توهج.',
          style: SukoonTypeScaleV26.body(palette.muted),
        ),
        const SizedBox(height: 28),
        _card(
          dark: true,
          Column(
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'إضاءة المصباح',
                          style: SukoonTypeScaleV26.title(palette.ink),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'قرص واحد يكفي قبل النوم',
                          style: SukoonTypeScaleV26.caption(palette.muted),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${_ar(_lamp)}٪',
                    style: SukoonTypeScaleV26.display(palette.ink),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Center(
                child: SukoonDialV40(
                  value: _lamp,
                  onChanged: (v) => setState(() => _lamp = v),
                  label: 'المصباح',
                  unit: '٪',
                  dark: true,
                ),
              ),
            ],
          ),
        ),
        _section('المشهد', dark: true),
        SukoonSegmentedV40(
          options: const <String>['قراءة', 'نوم', 'فيلم'],
          selected: _scene,
          onChanged: (i) => setState(() => _scene = i),
          dark: true,
        ),
        const SizedBox(height: 20),
        _card(
          dark: true,
          Column(
            children: <Widget>[
              SukoonSeedToggleV40(
                value: _sleep,
                onChanged: (v) => setState(() => _sleep = v),
                label: 'وضع النوم',
                note: 'يخفت كل شيء بعد ١١ مساءً',
                dark: true,
              ),
              const SizedBox(height: 24),
              SukoonSeedToggleV40(
                value: _dnd,
                onChanged: (v) => setState(() => _dnd = v),
                label: 'عدم الإزعاج',
                note: 'المكالمات العائلية بس تعدي',
                dark: true,
              ),
              const SizedBox(height: 24),
              SukoonSeedSliderV40(
                value: _volume,
                onChanged: (v) => setState(() => _volume = v),
                label: 'صوت المطر',
                format: _pct,
                dark: true,
              ),
              const SizedBox(height: 24),
              SukoonStepperV40(
                value: _wakeHour,
                onChanged: (v) => setState(() => _wakeHour = v),
                min: 4,
                max: 11,
                label: 'ساعة الصحيان',
                dark: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: <Widget>[
            Expanded(
              child: SukoonTactileButtonV40(
                label: 'ليلة سعيدة',
                dark: true,
                icon: Icons.nightlight_round,
                onPressed: () => _snack(
                  context,
                  'اتضبطت الغرفة — صحيان ${_ar(_wakeHour)} صباحًا',
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SukoonTactileButtonV40(
                label: 'إطفاء الكل',
                primary: false,
                dark: true,
                onPressed: () => setState(() {
                  _lamp = 0;
                  _volume = 0;
                }),
              ),
            ),
          ],
        ),
      ],
      dark: true,
    );
  }
}

// ---------------------------------------------------------------------------
// Music — square solid-sage art with the gold seed, tactile transport,
// progress + volume sliders, shuffle toggle, functional-glass dock.
// ---------------------------------------------------------------------------

class V40MusicControlsScreen extends StatefulWidget {
  const V40MusicControlsScreen({super.key});
  @override
  State<V40MusicControlsScreen> createState() => _V40MusicControlsScreenState();
}

class _V40MusicControlsScreenState extends State<V40MusicControlsScreen> {
  bool _playing = true;
  bool _shuffle = false;
  double _progress = 0.38; // of ٤:١٢
  double _volume = 0.62;

  String _time(double v) {
    final total = (v * 252).round();
    final m = total ~/ 60;
    final s = (total % 60).toString().padLeft(2, '0');
    return '${_ar(m)}:${_ar(int.parse(s)).padLeft(2, '٠')}';
  }

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    return _page(<Widget>[
      const SukoonIslandPillV28(textAr: 'يُشغَّل الآن'),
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
                style: SukoonTypeScaleV26.display(
                  palette.onIsland,
                ).copyWith(fontSize: 40),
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
              icon: _playing
                  ? Icons.pause_rounded
                  : Icons.play_arrow_rounded,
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
      const SizedBox(height: 24),
      _card(
        Column(
          children: <Widget>[
            SukoonSeedSliderV40(
              value: _volume,
              onChanged: (v) => setState(() => _volume = v),
              label: 'مستوى الصوت',
              format: _pct,
            ),
            const SizedBox(height: 24),
            SukoonSeedToggleV40(
              value: _shuffle,
              onChanged: (v) => setState(() => _shuffle = v),
              label: 'تشغيل عشوائي',
              note: 'يخلط ترتيب الألبوم كله',
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),
      // Functional-glass dock: the one glass surface, carrying state.
      Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
        decoration: BoxDecoration(
          color: palette.island,
          borderRadius: _petal(28),
        ),
        child: Row(
          children: <Widget>[
            SukoonSeedMarkV26(size: 9, color: palette.seed),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _playing
                    ? 'يُشغَّل على هذا الجهاز · ${_time(_progress)} من ٤:١٢'
                    : 'متوقف مؤقتًا · ${_time(_progress)} من ٤:١٢',
                style: SukoonTypeScaleV26.caption(palette.onIsland),
              ),
            ),
            Icon(
              _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
              color: palette.onIsland,
              size: 20,
            ),
          ],
        ),
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Settings — recomposed as a living ledger: toggles, segmented,
// stepper and sliders between hairlines, facts as ledger rows.
// ---------------------------------------------------------------------------

class V40SettingsControlsScreen extends StatefulWidget {
  const V40SettingsControlsScreen({super.key});
  @override
  State<V40SettingsControlsScreen> createState() =>
      _V40SettingsControlsScreenState();
}

class _V40SettingsControlsScreenState extends State<V40SettingsControlsScreen> {
  bool _notifications = true;
  bool _haptics = true;
  bool _autoUpdate = false;
  int _appearance = 2;
  int _devices = 3;
  double _fontStep = 1;
  double _vibration = 0.55;

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    return _page(<Widget>[
      // Editorial header — used once, here, where a ledger belongs.
      const SukoonEditorialHeaderV28(
        eyebrow: 'سكون · الإصدار 40 · إعدادات',
        title: 'إعدادات تنلمس',
        lede: 'كل مفتاح ومنزلق هنا حي — غيّر وشوف القيمة في نفس السطر.',
        numeral: '40',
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
            const SizedBox(height: 24),
            SukoonSeedSliderV40(
              value: _vibration,
              onChanged: (v) => setState(() => _vibration = v),
              label: 'قوة الاهتزاز',
              format: _pct,
            ),
          ],
        ),
      ),
      _section('المظهر والقراءة'),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text('المظهر', style: SukoonTypeScaleV26.title(palette.ink)),
            const SizedBox(height: 14),
            SukoonSegmentedV40(
              options: const <String>['فاتح', 'داكن', 'تلقائي'],
              selected: _appearance,
              onChanged: (i) => setState(() => _appearance = i),
            ),
            const SizedBox(height: 28),
            SukoonSeedSliderV40(
              value: _fontStep,
              onChanged: (v) => setState(() => _fontStep = v),
              min: 0,
              max: 4,
              divisions: 4,
              label: 'حجم الخط',
              format: (v) => const <String>[
                'صغير',
                'متوسط',
                'كبير',
                'أكبر',
                'الأكبر',
              ][v.round().clamp(0, 4)],
            ),
          ],
        ),
      ),
      _section('الحساب والأجهزة'),
      _card(
        Column(
          children: <Widget>[
            SukoonStepperV40(
              value: _devices,
              onChanged: (v) => setState(() => _devices = v),
              min: 1,
              max: 8,
              label: 'أجهزة موثوقة',
            ),
            const SizedBox(height: 24),
            SukoonSeedToggleV40(
              value: _autoUpdate,
              onChanged: (v) => setState(() => _autoUpdate = v),
              label: 'تحديث تلقائي',
              note: 'على الواي فاي بس، وبالليل',
            ),
          ],
        ),
      ),
      _section('عن هذا الإصدار'),
      const SukoonLedgerRowV28(
        index: '01',
        label: 'إصدار المكتبة',
        value: 'v40.0.0',
        note: 'جيل التحكم اللمسي',
      ),
      const SukoonLedgerRowV28(
        index: '02',
        label: 'عناصر التحكم',
        value: '٧',
        note: 'زر ومفتاح ومنزلق ومقاطع وعدّاد وقرص وبطاقة',
      ),
      SukoonLedgerRowV28(
        index: '03',
        label: 'حالة الإعدادات',
        value: _notifications ? 'تنبيهات شغالة' : 'تنبيهات ساكتة',
        note: 'تتحدث مع كل تغيير فوق',
        showHairline: false,
      ),
      const SizedBox(height: 24),
      SukoonTactileButtonV40(
        label: 'حفظ الإعدادات',
        icon: Icons.check_rounded,
        onPressed: () => _snack(context, 'اتحفظت الإعدادات على هذا الجهاز'),
      ),
    ]);
  }
}
