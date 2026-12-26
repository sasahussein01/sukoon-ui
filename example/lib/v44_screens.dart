import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v44 demo — controls generation 5. A scheduled dial
// (triple climate ring with a day schedule under it), a range
// drawn over the real distribution of values, a four-scene room
// you pick by looking at the light, and a seed undo stack that
// keeps a whole history of actions reversible. Solid calm
// surfaces, functional glass only for the island/dock, one sage
// accent, gold seed micro, no glow, no gradient, no emoji icons.
// Headers vary per screen on purpose (island + split numeral /
// newspaper masthead / scoreboard / dark price ledger / big
// numeral) — no repeated eyebrow stamp, and the controls are
// the content, never a text ledger. Arabic RTL, realistic copy,
// sample data declared in place beside each control it feeds.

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

/// Clock figure from a schedule slot: ٦:٣٠
String _clock(SukoonScheduleSlotV44 s) =>
    '${_ar(s.hour)}:${_ar(s.minute).padLeft(2, '٠')}';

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

/// Tappable solid nav card: icon disc, label, note, chevron.
/// Navigation reads as a control, not a ledger row.
Widget _navCard(
  BuildContext context, {
  required IconData icon,
  required String label,
  required String note,
  required VoidCallback onTap,
  bool dark = false,
}) {
  final palette = SukoonV28Palette.of(dark);
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Material(
      color: palette.surface,
      borderRadius: _petal(24),
      child: InkWell(
        borderRadius: _petal(24).resolve(TextDirection.rtl),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            borderRadius: _petal(24),
            border: Border.all(color: palette.hairline),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: palette.accent,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 22, color: palette.onIsland),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(label, style: SukoonTypeScaleV26.title(palette.ink)),
                    const SizedBox(height: 2),
                    Text(
                      note,
                      style: SukoonTypeScaleV26.caption(palette.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 16,
                color: palette.muted,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// The four home light scenes. Sample data: brightness is a
/// 0–1 fraction, warmth is permille (٠ بارد – ١٠٠٠ دافئ جدًا).
List<SukoonRoomSceneV44> _homeScenes() => <SukoonRoomSceneV44>[
  SukoonRoomSceneV44(
    id: 'morning',
    label: 'صباح',
    brightness: 900,
    warmth: 420,
  ),
  SukoonRoomSceneV44(id: 'day', label: 'نهار', brightness: 750, warmth: 300),
  SukoonRoomSceneV44(
    id: 'evening',
    label: 'مساء',
    brightness: 450,
    warmth: 720,
  ),
  SukoonRoomSceneV44(id: 'sleep', label: 'نوم', brightness: 80, warmth: 880),
];

/// A day of climate slots for the scheduled dial. Sample data:
/// the house wakes, rests at noon, warms up, then sleeps cool.
List<SukoonScheduleSlotV44> _daySchedule() => <SukoonScheduleSlotV44>[
  SukoonScheduleSlotV44(
    hour: 6,
    minute: 30,
    scene: 'صباح',
    label: 'صحيان على نور هادي',
    enabled: true,
  ),
  SukoonScheduleSlotV44(
    hour: 13,
    minute: 0,
    scene: 'نهار',
    label: 'قيلولة — تبريد أخف',
    enabled: true,
  ),
  SukoonScheduleSlotV44(
    hour: 19,
    minute: 0,
    scene: 'مساء',
    label: 'رجوع البيت، دفا أكتر',
    enabled: true,
  ),
  SukoonScheduleSlotV44(
    hour: 23,
    minute: 0,
    scene: 'نوم',
    label: 'نوم بارد وهادي',
    enabled: false,
  ),
];

/// Shared undo-stack bookkeeping: undo pops the last action onto
/// the redo pile, redo puts it back, a fresh action clears redo.
mixin _UndoStackState<T extends StatefulWidget> on State<T> {
  List<SukoonUndoActionV44> actions = <SukoonUndoActionV44>[];
  final List<SukoonUndoActionV44> _redoPile = <SukoonUndoActionV44>[];

  bool get canRedo => _redoPile.isNotEmpty;

  void undoLast() {
    if (actions.isEmpty) return;
    setState(() => _redoPile.add(actions.removeLast()));
  }

  void redoLast() {
    if (_redoPile.isEmpty) return;
    setState(() => actions.add(_redoPile.removeLast()));
  }

  void pushAction(SukoonUndoActionV44 action) {
    setState(() {
      actions.add(action);
      _redoPile.clear();
    });
  }
}

// ---------------------------------------------------------------------------
// Hub — seed island header, split headline with the 44 numeral,
// scheduled-dial hero, quad room-scene preview, seed undo stack
// over real house actions, nav cards to the gen5 screens and
// back to the v43 hub.
// ---------------------------------------------------------------------------

class V44HubScreen extends StatefulWidget {
  const V44HubScreen({super.key, required this.onOpenV43});
  final VoidCallback onOpenV43;
  @override
  State<V44HubScreen> createState() => _V44HubScreenState();
}

class _V44HubScreenState extends State<V44HubScreen>
    with _UndoStackState<V44HubScreen> {
  bool _islandOpen = false;
  // Sample data: living-room climate right now, AQI included.
  double _temp = 24.5;
  double _humidity = 46;
  double _air = 38;
  List<SukoonScheduleSlotV44> _schedule = _daySchedule();
  int _scene = 1;
  int _actionSeq = 2;

  @override
  void initState() {
    super.initState();
    // Sample data: things already done in the house today.
    actions = <SukoonUndoActionV44>[
      SukoonUndoActionV44(
        id: 'hub-1',
        label: 'تشغيل مشهد «نهار»',
        detail: 'الصالة · من ساعة',
      ),
      SukoonUndoActionV44(
        id: 'hub-2',
        label: 'تنقية الهوا',
        detail: 'غرفة النوم · من ٢٠ دقيقة',
      ),
    ];
  }

  SukoonScheduleSlotV44? get _nextSlot {
    for (final slot in _schedule) {
      if (slot.enabled) return slot;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    final scenes = _homeScenes();
    final next = _nextSlot;
    return _page(<Widget>[
      // The island is the header: tap it and the seed opens.
      SukoonSeedIslandV41(
        expanded: _islandOpen,
        title: 'البيت ماشي على جدول',
        subtitle: _islandOpen
            ? 'الحرارة ${_arDec(_temp)}° والرطوبة ${_ar(_humidity)}٪ والهوا ${_airWord(_air)}'
                  '${next == null ? '' : ' — الجاي «${next.scene}» الساعة ${_clock(next)}'}'
            : 'اضغط عشان تشوف حالة البيت وجدوله',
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
                  'البيت بيفتكر\nيومه لوحده',
                  style: SukoonTypeScaleV26.headline(palette.ink),
                ),
                const SizedBox(height: 10),
                Text(
                  'الجيل الخامس: قرص مجدول ومدى على توزيع حقيقي وغرفة أربعة مشاهد ومكدّس رجوع بالبذرة.',
                  style: SukoonTypeScaleV26.body(palette.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '44',
            style: SukoonTypeScaleV26.display(palette.accent)
                .copyWith(fontSize: 76, height: 1),
          ),
        ],
      ),
      const SizedBox(height: 28),
      // Scheduled dial hero: the control IS the hero.
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'مناخ الصالة وجدوله',
              '${_arDec(_temp)}°',
              'رطوبة ${_ar(_humidity)}٪ وهوا ${_airWord(_air)} (${_ar(_air)})'
                  '${next == null ? ' — مفيش مواعيد مفعّلة' : ' — الجاي «${next.scene}» ${_clock(next)}'}',
            ),
            const SizedBox(height: 12),
            SukoonScheduledDialV44(
              temperature: _temp,
              humidity: _humidity,
              airQuality: _air,
              schedule: _schedule,
              onDialChanged: (v) => setState(() { final t = v.$1; final h = v.$2; final a = v.$3;
                _temp = t;
                _humidity = h;
                _air = a;
              }),
              onScheduleChanged: (slots) => setState(() => _schedule = slots),
            ),
          ],
        ),
      ),
      _section('نور الصالة — شوف المشهد قبل ما تختاره'),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SukoonQuadSceneRoomV44(
              scenes: scenes,
              selected: _scene,
              onChanged: (i) => setState(() => _scene = i),
            ),
            const SizedBox(height: 14),
            Text(
              'مشهد «${scenes[_scene].label}» — إضاءة '
              '${_ar(scenes[_scene].brightness ~/ 10)}٪ ودفا '
              '${_ar(scenes[_scene].warmth / 10)}٪. طبّقه وهيتسجل في مكدّس الرجوع.',
              style: SukoonTypeScaleV26.caption(palette.muted),
            ),
            const SizedBox(height: 16),
            SukoonTactileButtonV40(
              label: 'تطبيق مشهد «${scenes[_scene].label}»',
              icon: Icons.lightbulb_rounded,
              onPressed: () {
                _actionSeq++;
                pushAction(
                  SukoonUndoActionV44(
                    id: 'hub-$_actionSeq',
                    label: 'تشغيل مشهد «${scenes[_scene].label}»',
                    detail: 'الصالة · دلوقتي',
                  ),
                );
                _snack(context, 'اتطبق مشهد «${scenes[_scene].label}»');
              },
            ),
          ],
        ),
      ),
      _section('اللي اتعمل النهاردة — ويرجع'),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SukoonSeedUndoStackV44(
              actions: actions,
              onUndo: (_) => undoLast(),
              onRedo: redoLast,
              canRedo: canRedo,
            ),
            const SizedBox(height: 12),
            Text(
              actions.isEmpty
                  ? 'المكدّس فاضي — كل اللي اتعمل اترجع عنه، والإعادة لسه مفتوحة.'
                  : 'آخر حاجة: «${actions.last.label}». الرجوع بيفكها، والإعادة بترجعها.',
              style: SukoonTypeScaleV26.caption(palette.muted),
            ),
          ],
        ),
      ),
      _section('شاشات الجيل الخامس'),
      _navCard(
        context,
        icon: Icons.newspaper_rounded,
        label: 'جريدة هادية',
        note: 'أقسام رباعية ووقت قراءة على توزيعه وحفظ بيرجع',
        onTap: () => _push(context, 'جريدة هادية', const V44NewsScreen()),
      ),
      _navCard(
        context,
        icon: Icons.sports_soccer_rounded,
        label: 'ليلة الماتش',
        note: 'أسعار تذاكر على توزيعها وأجواء مدرج وحجز بيرجع',
        onTap: () => _push(context, 'ليلة الماتش', const V44SportsScreen()),
      ),
      _navCard(
        context,
        icon: Icons.apartment_rounded,
        label: 'شقة بالليل',
        note: 'غرفة داكنة: سعر في ورقة ونور شقة ومناخ معاينة',
        onTap: () =>
            _push(context, 'شقة بالليل', const V44RealEstateScreen()),
      ),
      _navCard(
        context,
        icon: Icons.dashboard_customize_rounded,
        label: 'كل عناصر الجيل الخامس',
        note: 'الأربعة كلهم في غرفة فاتحة وغرفة داكنة',
        onTap: () =>
            _push(context, 'كل عناصر الجيل الخامس', const V44Gen5Screen()),
      ),
      _navCard(
        context,
        icon: Icons.history_rounded,
        label: 'مركز v43 — الجيل الرابع',
        note: 'قرص ثلاثي ومدى في ورقة ومعاينة مشاهد وبذرة بترجع',
        onTap: widget.onOpenV43,
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// News — newspaper masthead header, quad section room (pick the
// section by its light), reading-time range over the real
// distribution of article lengths, and a seed undo stack over
// saved/read articles. Sample data declared beside each control.
// ---------------------------------------------------------------------------

class V44NewsScreen extends StatefulWidget {
  const V44NewsScreen({super.key});
  @override
  State<V44NewsScreen> createState() => _V44NewsScreenState();
}

class _V44NewsScreenState extends State<V44NewsScreen>
    with _UndoStackState<V44NewsScreen> {
  // Sample data: today's sections as light recipes — brightness
  // is prominence on the front page, warmth is the tone.
  int _sectionIndex = 2;
  // Sample data: article lengths in minutes, 2–45, most land 6–18.
  double _readLow = 6;
  double _readHigh = 18;
  bool _morningBrief = true;
  int _actionSeq = 2;

  static const List<int> _lengthDistribution = <int>[
    2, 4, 7, 11, 16, 22, 28, 31, 29, 24, 19, 15, 11, 8, 6, 4, 3, 2,
  ];

  static List<SukoonRoomSceneV44> get _sections => <SukoonRoomSceneV44>[
    SukoonRoomSceneV44(
      id: 'politics',
      label: 'سياسة',
      brightness: 950,
      warmth: 350,
    ),
    SukoonRoomSceneV44(
      id: 'economy',
      label: 'اقتصاد',
      brightness: 800,
      warmth: 480,
    ),
    SukoonRoomSceneV44(
      id: 'culture',
      label: 'ثقافة',
      brightness: 600,
      warmth: 760,
    ),
    SukoonRoomSceneV44(
      id: 'sport',
      label: 'رياضة',
      brightness: 850,
      warmth: 560,
    ),
  ];

  static const List<String> _sectionNotes = <String>[
    'عناوين اليوم أول بأول، من غير صخب التعليقات',
    'أسعار وعملة وبورصة — الأرقام قبل الكلام',
    'سينما وكتب ومسرح على مهل، قراءة طويلة هادية',
    'ماتشات ونتائج وتحليل بعد الصافرة',
  ];

  static const List<String> _headlines = <String>[
    'النيل يستقبل مراكب الشتا من جديد',
    'الدهب يهدى بعد أسبوع صاخب في السوق',
    'مسرحية جديدة تعيد «الليلة الكبيرة» للخشبة',
    'الديربي ينتهي بتعادل يرضي الطرفين بالعافية',
  ];

  @override
  void initState() {
    super.initState();
    // Sample data: reading actions already taken this morning.
    actions = <SukoonUndoActionV44>[
      SukoonUndoActionV44(
        id: 'news-1',
        label: 'حفظ «النيل يستقبل مراكب الشتا»',
        detail: 'قائمة القراءة · من ساعة',
      ),
      SukoonUndoActionV44(
        id: 'news-2',
        label: 'كتم قسم السياسة لليوم',
        detail: 'لحد بكرة الصبح',
      ),
    ];
  }

  int get _matchingArticles {
    // Rough share of the sample distribution inside the range.
    final span = _lengthDistribution.length;
    final from = ((_readLow - 2) / 43 * span).floor().clamp(0, span);
    final to = ((_readHigh - 2) / 43 * span).ceil().clamp(0, span);
    var sum = 0;
    for (var i = from; i < to; i++) {
      sum += _lengthDistribution[i];
    }
    return sum;
  }

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    final sections = _sections;
    return _page(<Widget>[
      // Masthead header: date line, paper name, double hairline.
      Row(
        children: <Widget>[
          Text(
            'السبت ٢٦ ديسمبر',
            style: SukoonTypeScaleV26.caption(palette.muted),
          ),
          const Spacer(),
          Text(
            'العدد ٤٤',
            style: SukoonTypeScaleV26.caption(palette.accent),
          ),
        ],
      ),
      const SizedBox(height: 10),
      Text(
        'جريدة السكون',
        style: SukoonTypeScaleV26.display(palette.ink)
            .copyWith(fontSize: 48, height: 1.05),
      ),
      const SizedBox(height: 12),
      Container(height: 2, color: palette.ink),
      const SizedBox(height: 3),
      Container(height: 1, color: palette.hairline),
      const SizedBox(height: 16),
      Text(
        _headlines[_sectionIndex],
        style: SukoonTypeScaleV26.headline(palette.ink),
      ),
      const SizedBox(height: 8),
      Text(
        'قسم «${sections[_sectionIndex].label}» — ${_sectionNotes[_sectionIndex]}.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      const SizedBox(height: 28),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'قسم النهاردة',
              sections[_sectionIndex].label,
              'اختار القسم بنوره — الساطع للعاجل والدافئ للقراءة على مهل',
            ),
            const SizedBox(height: 12),
            SukoonQuadSceneRoomV44(
              scenes: sections,
              selected: _sectionIndex,
              onChanged: (i) => setState(() => _sectionIndex = i),
            ),
            const SizedBox(height: 28),
            _valueHead(
              'وقت القراءة',
              '${_ar(_readLow)}–${_ar(_readHigh)}',
              'دقيقة للمقال — الأعمدة هي توزيع مقالات النهاردة فعلًا',
            ),
            const SizedBox(height: 12),
            SukoonRangeDistributionV44(
              min: 2,
              max: 45,
              low: _readLow,
              high: _readHigh,
              distribution: _lengthDistribution,
              unit: 'دقيقة',
              onChanged: (v) => setState(() { final low = v.$1; final high = v.$2;
                _readLow = low;
                _readHigh = high;
              }),
            ),
            const SizedBox(height: 14),
            Text(
              'حوالي ${_ar(_matchingArticles)} مقال في المدى ده من مقالات النهاردة (بيانات تجريبية).',
              style: SukoonTypeScaleV26.caption(palette.muted),
            ),
          ],
        ),
      ),
      _section('قائمة قراءتك — وترجع'),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SukoonSeedUndoStackV44(
              actions: actions,
              onUndo: (_) => undoLast(),
              onRedo: redoLast,
              canRedo: canRedo,
            ),
            const SizedBox(height: 16),
            SukoonTactileButtonV40(
              label: 'حفظ مقال «${sections[_sectionIndex].label}» الرئيسي',
              icon: Icons.bookmark_rounded,
              onPressed: () {
                _actionSeq++;
                pushAction(
                  SukoonUndoActionV44(
                    id: 'news-$_actionSeq',
                    label: 'حفظ «${_headlines[_sectionIndex]}»',
                    detail: 'قسم ${sections[_sectionIndex].label} · دلوقتي',
                  ),
                );
                _snack(context, 'اتحفظ المقال — والرجوع مفتوح في المكدّس');
              },
            ),
            const SizedBox(height: 24),
            SukoonSeedToggleV40(
              value: _morningBrief,
              onChanged: (v) => setState(() => _morningBrief = v),
              label: 'موجز الصبح',
              note: 'أهم خمسة عناوين الساعة ٧، من غير إشعارات بعدها',
            ),
          ],
        ),
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Sports — scoreboard header, ticket-price range over the real
// distribution of seat prices, quad match-day scenes, and a seed
// undo stack over seat holds. Sample data declared in place.
// ---------------------------------------------------------------------------

class V44SportsScreen extends StatefulWidget {
  const V44SportsScreen({super.key});
  @override
  State<V44SportsScreen> createState() => _V44SportsScreenState();
}

class _V44SportsScreenState extends State<V44SportsScreen>
    with _UndoStackState<V44SportsScreen> {
  // Sample data: ticket prices in EGP, 100–1500, bulk 250–700.
  double _priceLow = 250;
  double _priceHigh = 700;
  int _scene = 1;
  int _seats = 2;
  bool _gateAlert = true;
  int _actionSeq = 2;

  static const List<int> _priceDistribution = <int>[
    3, 6, 12, 20, 30, 38, 42, 40, 34, 27, 20, 14, 10, 7, 5, 3, 2, 1,
  ];

  // Match-day moods as light recipes: brightness is floodlight,
  // warmth is crowd heat.
  static List<SukoonRoomSceneV44> get _matchScenes => <SukoonRoomSceneV44>[
    SukoonRoomSceneV44(
      id: 'arrival',
      label: 'الوصول',
      brightness: 700,
      warmth: 500,
    ),
    SukoonRoomSceneV44(
      id: 'stands',
      label: 'المدرج',
      brightness: 1000,
      warmth: 640,
    ),
    SukoonRoomSceneV44(
      id: 'break',
      label: 'الاستراحة',
      brightness: 550,
      warmth: 460,
    ),
    SukoonRoomSceneV44(
      id: 'celebrate',
      label: 'الاحتفال',
      brightness: 900,
      warmth: 820,
    ),
  ];

  static const List<String> _sceneNotes = <String>[
    'بوابات هادية ودخول من غير زحمة قبل الصافرة بساعة',
    'كشافات كاملة والمدرج صاحي — قلب الماتش',
    'نور أهدى ووقت للشاي ومراجعة الشوط الأول',
    'دفا واحتفال لو النتيجة فضلت كده',
  ];

  @override
  void initState() {
    super.initState();
    // Sample data: holds already placed for tonight.
    actions = <SukoonUndoActionV44>[
      SukoonUndoActionV44(
        id: 'sport-1',
        label: 'حجز مقعدين — درجة تانية',
        detail: 'صف ١٤ · محجوز لحد ٦ مساءً',
      ),
      SukoonUndoActionV44(
        id: 'sport-2',
        label: 'تنبيه فتح البوابات',
        detail: 'قبل الماتش بساعة',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    final scenes = _matchScenes;
    final total = ((_priceLow + _priceHigh) / 2 * _seats).round();
    return _page(<Widget>[
      // Scoreboard header: the score owns the top, solid and calm.
      _card(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
        Row(
          children: <Widget>[
            Expanded(
              child: Column(
                children: <Widget>[
                  Text(
                    'الأهلي',
                    style: SukoonTypeScaleV26.title(palette.ink),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '٢',
                    style: SukoonTypeScaleV26.display(palette.accent)
                        .copyWith(fontSize: 56, height: 1),
                  ),
                ],
              ),
            ),
            Column(
              children: <Widget>[
                SukoonSeedMarkV26(size: 9, color: palette.seed),
                const SizedBox(height: 8),
                Text(
                  'الدقيقة ٧٨',
                  style: SukoonTypeScaleV26.caption(palette.muted),
                ),
                Text(
                  'استاد القاهرة',
                  style: SukoonTypeScaleV26.caption(palette.muted),
                ),
              ],
            ),
            Expanded(
              child: Column(
                children: <Widget>[
                  Text(
                    'الزمالك',
                    style: SukoonTypeScaleV26.title(palette.ink),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '١',
                    style: SukoonTypeScaleV26.display(palette.ink)
                        .copyWith(fontSize: 56, height: 1),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),
      Text(
        'تذكرة على\nقد جيبك',
        style: SukoonTypeScaleV26.headline(palette.ink),
      ),
      const SizedBox(height: 10),
      Text(
        'الأعمدة هي أسعار مقاعد الليلة فعلًا — حرّك المدى وشوف انت واقف فين من الزحمة.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      const SizedBox(height: 28),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'سعر التذكرة',
              '${_money(_priceLow)}–${_money(_priceHigh)}',
              'جنيه للمقعد — أغلب المقاعد بين ٢٥٠ و٧٠٠ (بيانات تجريبية)',
            ),
            const SizedBox(height: 12),
            SukoonRangeDistributionV44(
              min: 100,
              max: 1500,
              low: _priceLow,
              high: _priceHigh,
              distribution: _priceDistribution,
              unit: 'ج.م',
              onChanged: (v) => setState(() { final low = v.$1; final high = v.$2;
                _priceLow = low;
                _priceHigh = high;
              }),
            ),
            const SizedBox(height: 20),
            SukoonStepperV40(
              value: _seats,
              onChanged: (v) => setState(() => _seats = v),
              min: 1,
              max: 8,
              label: 'عدد المقاعد',
            ),
            const SizedBox(height: 14),
            Text(
              'يعني حوالي ${_money(total)} ج.م لـ${_ar(_seats)} مقاعد في نص المدى.',
              style: SukoonTypeScaleV26.caption(palette.muted),
            ),
          ],
        ),
      ),
      _section('أجواء الليلة — اختارها بنورها'),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SukoonQuadSceneRoomV44(
              scenes: scenes,
              selected: _scene,
              onChanged: (i) => setState(() => _scene = i),
            ),
            const SizedBox(height: 14),
            Text(
              '«${scenes[_scene].label}» — ${_sceneNotes[_scene]}.',
              style: SukoonTypeScaleV26.caption(palette.muted),
            ),
            const SizedBox(height: 20),
            SukoonSeedToggleV40(
              value: _gateAlert,
              onChanged: (v) => setState(() => _gateAlert = v),
              label: 'تنبيه البوابات',
              note: 'نبّهني لما بوابة الدرجة التانية تفتح',
            ),
          ],
        ),
      ),
      _section('حجوزاتك — وترجع'),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SukoonSeedUndoStackV44(
              actions: actions,
              onUndo: (_) => undoLast(),
              onRedo: redoLast,
              canRedo: canRedo,
            ),
            const SizedBox(height: 16),
            SukoonTactileButtonV40(
              label: 'حجز ${_ar(_seats)} مقاعد في المدى ده',
              icon: Icons.confirmation_number_rounded,
              onPressed: () {
                _actionSeq++;
                pushAction(
                  SukoonUndoActionV44(
                    id: 'sport-$_actionSeq',
                    label: 'حجز ${_ar(_seats)} مقاعد — أجواء «${scenes[_scene].label}»',
                    detail:
                        '${_money(_priceLow)}–${_money(_priceHigh)} ج.م للمقعد · دلوقتي',
                  ),
                );
                _snack(context, 'اتحجزت المقاعد — والرجوع مفتوح في المكدّس');
              },
            ),
          ],
        ),
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Real estate — dark room. Price figure header, price range over
// the distribution opened as a sheet, apartment-lighting room
// scenes, a scheduled dial for viewing-day climate, and a seed
// undo stack over saved units. Sample data declared in place.
// ---------------------------------------------------------------------------

class V44RealEstateScreen extends StatefulWidget {
  const V44RealEstateScreen({super.key});
  @override
  State<V44RealEstateScreen> createState() => _V44RealEstateScreenState();
}

class _V44RealEstateScreenState extends State<V44RealEstateScreen>
    with _UndoStackState<V44RealEstateScreen> {
  // Sample data: apartment prices in millions EGP, 2–18.
  double _priceLow = 4.5;
  double _priceHigh = 9.5;
  int _scene = 1;
  // Sample data: viewing-day climate for the unit.
  double _temp = 23;
  double _humidity = 44;
  double _air = 52;
  List<SukoonScheduleSlotV44> _schedule = <SukoonScheduleSlotV44>[
    SukoonScheduleSlotV44(
      hour: 11,
      minute: 0,
      scene: 'معاينة',
      label: 'فتح الشبابيك قبل الوصول',
      enabled: true,
    ),
    SukoonScheduleSlotV44(
      hour: 17,
      minute: 30,
      scene: 'مغرب',
      label: 'نور دافئ لمعاينة المغرب',
      enabled: true,
    ),
    SukoonScheduleSlotV44(
      hour: 21,
      minute: 0,
      scene: 'قفل',
      label: 'إطفاء وتأمين بعد المعاينة',
      enabled: false,
    ),
  ];
  int _actionSeq = 2;

  static const List<int> _priceDistribution = <int>[
    2, 5, 9, 15, 23, 30, 34, 32, 27, 21, 16, 12, 9, 6, 4, 3, 2, 1,
  ];

  // Apartment lighting at four hours of the day.
  static List<SukoonRoomSceneV44> get _flatScenes => <SukoonRoomSceneV44>[
    SukoonRoomSceneV44(
      id: 'flat-day',
      label: 'نهار',
      brightness: 950,
      warmth: 320,
    ),
    SukoonRoomSceneV44(
      id: 'flat-sunset',
      label: 'مغرب',
      brightness: 600,
      warmth: 780,
    ),
    SukoonRoomSceneV44(
      id: 'flat-evening',
      label: 'سهرة',
      brightness: 400,
      warmth: 700,
    ),
    SukoonRoomSceneV44(
      id: 'flat-sleep',
      label: 'نوم',
      brightness: 60,
      warmth: 900,
    ),
  ];

  @override
  void initState() {
    super.initState();
    // Sample data: units already saved tonight.
    actions = <SukoonUndoActionV44>[
      SukoonUndoActionV44(
        id: 'flat-1',
        label: 'حفظ شقة المعادي — ١٤٥م',
        detail: '٦٫٨ مليون · من ساعة',
      ),
      SukoonUndoActionV44(
        id: 'flat-2',
        label: 'طلب معاينة السبت',
        detail: 'شقة مدينة نصر · ١١ صباحًا',
      ),
    ];
  }

  /// The price range lives in a sheet: the dark page stays calm
  /// and the distribution only takes room while choosing.
  void _openPriceSheet(BuildContext context) {
    const palette = SukoonV28Palette.darkPalette;
    var low = _priceLow;
    var high = _priceHigh;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: palette.surface,
      shape: RoundedRectangleBorder(borderRadius: _petal(30)),
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                _valueHead(
                  'مدى السعر',
                  '${_arDec(low)}–${_arDec(high)}',
                  'مليون جنيه — الأعمدة توزيع أسعار المنطقة (بيانات تجريبية)',
                  dark: true,
                ),
                const SizedBox(height: 12),
                SukoonRangeDistributionV44(
                  min: 2,
                  max: 18,
                  low: low,
                  high: high,
                  distribution: _priceDistribution,
                  unit: 'مليون ج.م',
                  onChanged: (v) { final l = v.$1; final h = v.$2;
                    setSheetState(() {
                      low = l;
                      high = h;
                    });
                    setState(() {
                      _priceLow = l;
                      _priceHigh = h;
                    });
                  },
                  dark: true,
                ),
                const SizedBox(height: 16),
                SukoonTactileButtonV40(
                  label: 'عرض الشقق في المدى ده',
                  icon: Icons.search_rounded,
                  dark: true,
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    _snack(
                      context,
                      'شقق بين ${_arDec(_priceLow)} و${_arDec(_priceHigh)} مليون',
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.darkPalette;
    final scenes = _flatScenes;
    return _page(dark: true, <Widget>[
      // Price ledger header: unit line, then the figure owns it.
      Row(
        children: <Widget>[
          SukoonSeedMarkV26(size: 9, color: palette.seed),
          const SizedBox(width: 8),
          Text(
            'شقة المعادي · ١٤٥ متر',
            style: SukoonTypeScaleV26.caption(palette.muted),
          ),
          const Spacer(),
          Text(
            'معاينة السبت',
            style: SukoonTypeScaleV26.caption(palette.accent),
          ),
        ],
      ),
      const SizedBox(height: 16),
      Text(
        '٦٫٨ مليون ج.م',
        style: SukoonTypeScaleV26.display(palette.ink)
            .copyWith(fontSize: 52, height: 1.05),
      ),
      const SizedBox(height: 8),
      Text(
        'تلات غرف وريسبشن واسع، واجهة بحرية ونور المغرب فيها حكاية.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      const SizedBox(height: 28),
      _card(
        dark: true,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'بحثك بالسعر',
              '${_arDec(_priceLow)}–${_arDec(_priceHigh)}',
              'مليون جنيه — افتح الورقة وشوف التوزيع وانت بتختار',
              dark: true,
            ),
            const SizedBox(height: 16),
            SukoonTactileButtonV40(
              label: 'فتح ورقة مدى السعر',
              icon: Icons.tune_rounded,
              dark: true,
              onPressed: () => _openPriceSheet(context),
            ),
            const SizedBox(height: 28),
            _valueHead(
              'نور الشقة على مدار اليوم',
              scenes[_scene].label,
              'شوف إضاءة كل وقت قبل ما تروح المعاينة',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonQuadSceneRoomV44(
              scenes: scenes,
              selected: _scene,
              onChanged: (i) => setState(() => _scene = i),
              dark: true,
            ),
          ],
        ),
      ),
      _section('مناخ يوم المعاينة', dark: true),
      _card(
        dark: true,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'الشقة تستقبلك جاهزة',
              '${_arDec(_temp)}°',
              'رطوبة ${_ar(_humidity)}٪ وهوا ${_airWord(_air)} (${_ar(_air)}) — والجدول بيجهزها قبل وصولك',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonScheduledDialV44(
              temperature: _temp,
              humidity: _humidity,
              airQuality: _air,
              schedule: _schedule,
              onDialChanged: (v) => setState(() { final t = v.$1; final h = v.$2; final a = v.$3;
                _temp = t;
                _humidity = h;
                _air = a;
              }),
              onScheduleChanged: (slots) => setState(() => _schedule = slots),
              dark: true,
            ),
          ],
        ),
      ),
      _section('المحفوظة — وترجع', dark: true),
      _card(
        dark: true,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SukoonSeedUndoStackV44(
              actions: actions,
              onUndo: (_) => undoLast(),
              onRedo: redoLast,
              canRedo: canRedo,
              dark: true,
            ),
            const SizedBox(height: 16),
            SukoonTactileButtonV40(
              label: 'حفظ شقة المعادي في قائمتك',
              icon: Icons.bookmark_rounded,
              dark: true,
              onPressed: () {
                _actionSeq++;
                pushAction(
                  SukoonUndoActionV44(
                    id: 'flat-$_actionSeq',
                    label: 'حفظ شقة المعادي — نور «${scenes[_scene].label}»',
                    detail:
                        '٦٫٨ مليون · مدى ${_arDec(_priceLow)}–${_arDec(_priceHigh)} · دلوقتي',
                  ),
                );
                _snack(context, 'اتحفظت الشقة — والرجوع مفتوح في المكدّس');
              },
            ),
          ],
        ),
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Gen 5 room — all four new controls, light first (scheduled dial
// and quad room up top so their states are visible), then the
// same four on a solid dark room. Counters stay live.
// ---------------------------------------------------------------------------

class V44Gen5Screen extends StatefulWidget {
  const V44Gen5Screen({super.key});
  @override
  State<V44Gen5Screen> createState() => _V44Gen5ScreenState();
}

class _V44Gen5ScreenState extends State<V44Gen5Screen> {
  // Light room state. Sample data: living room + rent window.
  double _temp = 24;
  double _humidity = 45;
  double _air = 42;
  List<SukoonScheduleSlotV44> _schedule = _daySchedule();
  int _scene = 1;
  double _rentLow = 8;
  double _rentHigh = 15;
  final List<SukoonUndoActionV44> _actions = <SukoonUndoActionV44>[
    SukoonUndoActionV44(
      id: 'gen5-1',
      label: 'تأكيد مدى الإيجار',
      detail: '٨–١٥ ألف · دلوقتي',
    ),
  ];
  final List<SukoonUndoActionV44> _redoPile = <SukoonUndoActionV44>[];
  int _actionSeq = 1;
  // Dark room state, independent so both rooms stay live.
  double _darkTemp = 21.5;
  double _darkHumidity = 50;
  double _darkAir = 30;
  List<SukoonScheduleSlotV44> _darkSchedule = _daySchedule();
  int _darkScene = 3;
  double _quietLow = 21;
  double _quietHigh = 23;
  final List<SukoonUndoActionV44> _darkActions = <SukoonUndoActionV44>[
    SukoonUndoActionV44(
      id: 'gen5-dark-1',
      label: 'تأكيد وضع النوم',
      detail: 'هدوء من ٩ بالليل',
    ),
  ];
  final List<SukoonUndoActionV44> _darkRedoPile = <SukoonUndoActionV44>[];

  // Sample data: rent listings in thousands EGP, 3–30.
  static const List<int> _rentDistribution = <int>[
    2, 4, 8, 14, 22, 29, 33, 31, 26, 20, 15, 11, 8, 5, 4, 2, 1, 1,
  ];
  // Sample data: quiet-hour starts people actually pick, 0–24.
  static const List<int> _quietDistribution = <int>[
    1, 1, 2, 2, 3, 4, 6, 9, 14, 20, 26, 30, 28, 22, 15, 9, 5, 3,
  ];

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
            '44',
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
                    'الجيل الخامس كله',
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
              'قرص مجدول',
              '${_arDec(_temp)}°',
              'حرارة ورطوبة ${_ar(_humidity)}٪ وهوا ${_airWord(_air)} (${_ar(_air)}) وجدول اليوم تحتها',
            ),
            const SizedBox(height: 12),
            SukoonScheduledDialV44(
              temperature: _temp,
              humidity: _humidity,
              airQuality: _air,
              schedule: _schedule,
              onDialChanged: (v) => setState(() { final t = v.$1; final h = v.$2; final a = v.$3;
                _temp = t;
                _humidity = h;
                _air = a;
              }),
              onScheduleChanged: (slots) => setState(() => _schedule = slots),
            ),
            const SizedBox(height: 28),
            _valueHead(
              'غرفة أربعة مشاهد',
              scenes[_scene].label,
              'اختار بالعين — نور كل مشهد ودفاه باينين قبل ما يشتغل',
            ),
            const SizedBox(height: 12),
            SukoonQuadSceneRoomV44(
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
              'مدى على توزيع حقيقي',
              '${_ar(_rentLow)}–${_ar(_rentHigh)} ألف',
              'إيجار شهري — الأعمدة إعلانات المنطقة (بيانات تجريبية)',
            ),
            const SizedBox(height: 12),
            SukoonRangeDistributionV44(
              min: 3,
              max: 30,
              low: _rentLow,
              high: _rentHigh,
              distribution: _rentDistribution,
              unit: 'ألف ج.م',
              onChanged: (v) => setState(() { final low = v.$1; final high = v.$2;
                _rentLow = low;
                _rentHigh = high;
              }),
            ),
            const SizedBox(height: 28),
            SukoonSeedUndoStackV44(
              actions: _actions,
              onUndo: (_) {
                if (_actions.isEmpty) return;
                setState(() => _redoPile.add(_actions.removeLast()));
              },
              onRedo: () {
                if (_redoPile.isEmpty) return;
                setState(() => _actions.add(_redoPile.removeLast()));
              },
              canRedo: _redoPile.isNotEmpty,
            ),
            const SizedBox(height: 16),
            SukoonTactileButtonV40(
              label: 'إضافة تأكيد للمكدّس',
              icon: Icons.add_rounded,
              onPressed: () {
                _actionSeq++;
                setState(() {
                  _actions.add(
                    SukoonUndoActionV44(
                      id: 'gen5-$_actionSeq',
                      label: 'تأكيد إيجار ${_ar(_rentLow)}–${_ar(_rentHigh)} ألف',
                      detail: 'مشهد «${scenes[_scene].label}» · دلوقتي',
                    ),
                  );
                  _redoPile.clear();
                });
              },
            ),
            const SizedBox(height: 12),
            Text(
              'في المكدّس: ${_ar(_actions.length)} · جاهز للإعادة: ${_ar(_redoPile.length)}',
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
              'مناخ الليل وجدوله',
              '${_arDec(_darkTemp)}°',
              'رطوبة ${_ar(_darkHumidity)}٪ وهوا ${_airWord(_darkAir)} (${_ar(_darkAir)})',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonScheduledDialV44(
              temperature: _darkTemp,
              humidity: _darkHumidity,
              airQuality: _darkAir,
              schedule: _darkSchedule,
              onDialChanged: (v) => setState(() { final t = v.$1; final h = v.$2; final a = v.$3;
                _darkTemp = t;
                _darkHumidity = h;
                _darkAir = a;
              }),
              onScheduleChanged: (slots) =>
                  setState(() => _darkSchedule = slots),
              dark: true,
            ),
            const SizedBox(height: 28),
            _valueHead(
              'مشاهد الليل',
              scenes[_darkScene].label,
              'الغرفة على سطح داكن، والاختيار بالعين برضه',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonQuadSceneRoomV44(
              scenes: scenes,
              selected: _darkScene,
              onChanged: (i) => setState(() => _darkScene = i),
              dark: true,
            ),
            const SizedBox(height: 28),
            _valueHead(
              'ساعات الهدوء',
              '${_ar(_quietLow)}–${_ar(_quietHigh)}',
              'الأعمدة مواعيد هدوء الناس فعلًا (بيانات تجريبية)',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonRangeDistributionV44(
              min: 0,
              max: 24,
              low: _quietLow,
              high: _quietHigh,
              distribution: _quietDistribution,
              unit: 'ساعة',
              onChanged: (v) => setState(() { final low = v.$1; final high = v.$2;
                _quietLow = low;
                _quietHigh = high;
              }),
              dark: true,
            ),
            const SizedBox(height: 28),
            SukoonSeedUndoStackV44(
              actions: _darkActions,
              onUndo: (_) {
                if (_darkActions.isEmpty) return;
                setState(
                  () => _darkRedoPile.add(_darkActions.removeLast()),
                );
              },
              onRedo: () {
                if (_darkRedoPile.isEmpty) return;
                setState(() => _darkActions.add(_darkRedoPile.removeLast()));
              },
              canRedo: _darkRedoPile.isNotEmpty,
              dark: true,
            ),
            const SizedBox(height: 12),
            Text(
              'في مكدّس الليل: ${_ar(_darkActions.length)} · جاهز للإعادة: ${_ar(_darkRedoPile.length)}',
              style: SukoonTypeScaleV26.caption(darkPalette.muted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    ]);
  }
}
