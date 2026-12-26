import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v45 demo — controls generation 6. A day-curve dial
// (the whole day's temperature drawn as one calm curve under the
// climate rings), a range compared against the previous period's
// real values, a multi-room map you pick by looking at each
// room's light, and an undo history sheet where any single past
// action can be undone on its own. Solid calm surfaces,
// functional glass only for the island/dock, one sage accent,
// gold seed micro, no glow, no gradient, no emoji icons.
// Headers vary per screen on purpose (island + split numeral /
// cinema ticket stub / big reading numeral / dark museum hall /
// baseline numeral) — no repeated eyebrow stamp, and the
// controls are the content, never a text ledger. Arabic RTL,
// realistic copy, sample data declared in place beside each
// control it feeds.

void _push(
  BuildContext context,
  String title,
  Widget screen, {
  bool dark = false,
}) {
  final palette = SukoonV28Palette.of(dark);
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => Scaffold(
        extendBody: true,
        backgroundColor: palette.background,
        appBar: AppBar(
          title: Text(title),
          backgroundColor: palette.background,
          foregroundColor: palette.ink,
          elevation: 0,
        ),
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

/// Small honest note under a control: where its numbers came from.
Widget _demoNote(String text, {bool dark = false}) {
  final palette = SukoonV28Palette.of(dark);
  return Padding(
    padding: const EdgeInsets.only(top: 14),
    child: Text(text, style: SukoonTypeScaleV26.caption(palette.muted)),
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

/// The day's temperature curve, hour by hour. Sample data: a
/// Cairo winter day — cool dawn, mild noon, cool night again.
List<SukoonDayPointV45> _dayCurve() => <SukoonDayPointV45>[
  SukoonDayPointV45(hour: 0, temp: 16.0),
  SukoonDayPointV45(hour: 3, temp: 14.5),
  SukoonDayPointV45(hour: 6, temp: 15.0),
  SukoonDayPointV45(hour: 9, temp: 19.5),
  SukoonDayPointV45(hour: 12, temp: 24.0),
  SukoonDayPointV45(hour: 15, temp: 25.5),
  SukoonDayPointV45(hour: 18, temp: 21.0),
  SukoonDayPointV45(hour: 21, temp: 17.5),
];

/// Rooms of the flat, each with its own light. Sample data:
/// light and warmth are permille (٠–١٠٠٠), as in the v44 scenes.
List<SukoonRoomV45> _homeRooms() => <SukoonRoomV45>[
  SukoonRoomV45(id: 'living', name: 'الصالة', light: 0.78, warmth: 0.52),
  SukoonRoomV45(id: 'kitchen', name: 'المطبخ', light: 0.92, warmth: 0.38),
  SukoonRoomV45(id: 'bedroom', name: 'غرفة النوم', light: 0.26, warmth: 0.84),
  SukoonRoomV45(id: 'office', name: 'المكتب', light: 0.86, warmth: 0.3),
  SukoonRoomV45(id: 'kids', name: 'غرفة الأولاد', light: 0.54, warmth: 0.66),
];

String _roomName(List<SukoonRoomV45> rooms, String id) {
  for (final room in rooms) {
    if (room.id == id) return room.name;
  }
  return rooms.first.name;
}

/// How many sample values fall inside [values] — counted from
/// the declared sample list itself, never invented.
int _insideCount(List<double> sample, RangeValues values) =>
    sample.where((v) => v >= values.start && v <= values.end).length;

/// Opens the gen6 undo history as a sheet. [entries] is read
/// fresh on every rebuild so a selective undo inside the sheet
/// is visible immediately, and the parent page behind it too.
void _openUndoSheet(
  BuildContext context, {
  required List<SukoonUndoEntryV45> Function() entries,
  required ValueChanged<SukoonUndoEntryV45> onUndoEntry,
  bool dark = false,
}) {
  final palette = SukoonV28Palette.of(dark);
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: palette.surface,
    isScrollControlled: true,
    shape: RoundedRectangleBorder(borderRadius: _petal(30)),
    builder: (sheetContext) => StatefulBuilder(
      builder: (sheetContext, setSheetState) {
        final list = entries();
        final remaining = list.where((e) => !e.undone).length;
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                _valueHead(
                  'سجل الرجوع',
                  _ar(remaining),
                  'حاجة لسه ممكن ترجع عنها لوحدها — من غير ما تفك اللي بعدها',
                  dark: dark,
                ),
                const SizedBox(height: 16),
                SukoonUndoHistorySheetV45(
                  entries: list,
                  onUndoEntry: (id) {
                    onUndoEntry(list.firstWhere((e) => e.id == id));
                    setSheetState(() {});
                  },
                  dark: dark,
                ),
                _demoNote(
                  'اللي اترجع عنه بيضل باين في السجل، بس خلاص مش شغال.',
                  dark: dark,
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

/// Marks one entry undone in place, keeping the rest untouched.
void _markUndone(
  List<SukoonUndoEntryV45> entries,
  SukoonUndoEntryV45 entry,
) {
  final i = entries.indexWhere((e) => e.id == entry.id);
  if (i < 0 || entries[i].undone) return;
  entries[i] = SukoonUndoEntryV45(
    id: entries[i].id,
    title: entries[i].title,
    detail: entries[i].detail,
    undone: true,
  );
}

// ---------------------------------------------------------------------------
// Hub — seed island header, split headline with the 45 numeral,
// day-curve dial hero, multi-room map, nav cards to the gen6
// screens and back to the v44 hub.
// ---------------------------------------------------------------------------

class V45HubScreen extends StatefulWidget {
  const V45HubScreen({super.key, required this.onOpenV44});
  final VoidCallback onOpenV44;
  @override
  State<V45HubScreen> createState() => _V45HubScreenState();
}

class _V45HubScreenState extends State<V45HubScreen> {
  bool _islandOpen = false;
  // Sample data: living-room climate right now, AQI included.
  double _temp = 23.5;
  double _humidity = 44;
  double _air = 41;
  String _roomId = 'living';
  bool _nightAuto = true;

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    final rooms = _homeRooms();
    final roomName = _roomName(rooms, _roomId);
    return _page(<Widget>[
      // The island is the header: tap it and the seed opens.
      SukoonSeedIslandV41(
        expanded: _islandOpen,
        title: 'يوم البيت في منحنى واحد',
        subtitle: _islandOpen
            ? 'الحرارة ${_arDec(_temp)}° والرطوبة ${_ar(_humidity)}٪ والهوا ${_airWord(_air)}'
                  ' — وانت واقف في «$roomName»'
            : 'اضغط عشان تشوف مناخ البيت وغرفه',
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
                  'النهاردة كله\nعلى قرص واحد',
                  style: SukoonTypeScaleV26.headline(palette.ink),
                ),
                const SizedBox(height: 10),
                Text(
                  'الجيل السادس: قرص بمنحنى اليوم، ومدى بيقارن باللي فات، وخريطة غرف، وسجل رجوع انتقائي.',
                  style: SukoonTypeScaleV26.body(palette.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '45',
            style: SukoonTypeScaleV26.display(palette.accent)
                .copyWith(fontSize: 76, height: 1),
          ),
        ],
      ),
      const SizedBox(height: 28),
      // Day-curve dial hero: the control IS the hero.
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'مناخ الصالة ومنحنى اليوم',
              '${_arDec(_temp)}°',
              'رطوبة ${_ar(_humidity)}٪ وهوا ${_airWord(_air)} (${_ar(_air)}) — والمنحنى حرارة اليوم ساعة بساعة',
            ),
            const SizedBox(height: 12),
            SukoonDayCurveDialV45(
              temp: _temp,
              humidity: _humidity,
              air: _air,
              onTemp: (v) => setState(() => _temp = v),
              onHumidity: (v) => setState(() => _humidity = v),
              onAir: (v) => setState(() => _air = v),
              dayCurve: _dayCurve(),
            ),
            _demoNote('منحنى اليوم بيانات تجريبية ليوم شتا في القاهرة.'),
          ],
        ),
      ),
      _section('غرف البيت — اختارها بنورها'),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SukoonMultiRoomMapV45(
              rooms: rooms,
              selectedId: _roomId,
              onSelected: (id) => setState(() => _roomId = id),
            ),
            const SizedBox(height: 14),
            Text(
              'انت في «$roomName» — كل غرفة منوّرة على قد نورها الحقيقي، والدافية باينة من لونها.',
              style: SukoonTypeScaleV26.caption(palette.muted),
            ),
            const SizedBox(height: 20),
            SukoonSeedToggleV40(
              value: _nightAuto,
              onChanged: (v) => setState(() => _nightAuto = v),
              label: 'تهدئة الليل التلقائية',
              note: 'النور بيهدى لوحده لما منحنى اليوم ينزل بعد ٩ بالليل',
            ),
          ],
        ),
      ),
      _section('شاشات الجيل السادس'),
      _navCard(
        context,
        icon: Icons.movie_rounded,
        label: 'سينما الليلة',
        note: 'مواعيد رباعية وأسعار مقاعد الأسبوع ده قدام اللي فات',
        onTap: () => _push(context, 'سينما الليلة', const V45CinemaScreen()),
      ),
      _navCard(
        context,
        icon: Icons.menu_book_rounded,
        label: 'رف الكتب',
        note: 'دقائق قراءة الشهر ده قدام اللي فات وتقدمك في الكتاب',
        onTap: () => _push(context, 'رف الكتب', const V45BooksScreen()),
      ),
      _navCard(
        context,
        icon: Icons.museum_rounded,
        label: 'المتحف بالليل',
        note: 'قاعات على خريطة وأسعار تذاكر الموسم ده قدام اللي فات',
        onTap: () => _push(
          context,
          'المتحف بالليل',
          const V45MuseumsDarkScreen(),
          dark: true,
        ),
      ),
      _navCard(
        context,
        icon: Icons.dashboard_customize_rounded,
        label: 'كل عناصر الجيل السادس',
        note: 'الأربعة كلهم حيين، وسجل الرجوع بيفتح في ورقة',
        onTap: () =>
            _push(context, 'كل عناصر الجيل السادس', const V45Gen6Screen()),
      ),
      _navCard(
        context,
        icon: Icons.dark_mode_rounded,
        label: 'الجيل السادس ليلًا',
        note: 'نفس العناصر الأربعة على سطح داكن هادي',
        onTap: () => _push(
          context,
          'الجيل السادس ليلًا',
          const V45Gen6Screen(dark: true),
          dark: true,
        ),
      ),
      _navCard(
        context,
        icon: Icons.history_rounded,
        label: 'مركز v44 — الجيل الخامس',
        note: 'قرص مجدول ومدى على توزيع وغرفة مشاهد ومكدّس رجوع',
        onTap: widget.onOpenV44,
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Cinema — ticket-stub header (dark solid band, perforated edge),
// showtime quad switch, seat class segmented, seat-price range
// compared this week against last week, and a confirm that
// lands in the undo history as its own entry. Sample data
// declared beside each control.
// ---------------------------------------------------------------------------

class V45CinemaScreen extends StatefulWidget {
  const V45CinemaScreen({super.key});
  @override
  State<V45CinemaScreen> createState() => _V45CinemaScreenState();
}

class _V45CinemaScreenState extends State<V45CinemaScreen> {
  // Sample data: tonight's four showtimes and seat classes.
  int _showtime = 2;
  int _seatClass = 1;
  int _seats = 2;
  // Sample data: seat prices in EGP, this week vs last week.
  RangeValues _priceRange = const RangeValues(120, 280);
  int _entrySeq = 1;
  final List<SukoonUndoEntryV45> _entries = <SukoonUndoEntryV45>[
    SukoonUndoEntryV45(
      id: 'cinema-1',
      title: 'تنبيه قبل العرض بساعة',
      detail: 'عرض ٩:٣٠ · النهاردة',
      undone: false,
    ),
  ];

  static const List<String> _showtimes = <String>[
    '٤:٠٠',
    '٦:٣٠',
    '٩:٣٠',
    '١٢:٠٠',
  ];
  static const List<String> _classes = <String>['عادية', 'مميزة', 'كنبة'];
  static const List<int> _classBase = <int>[120, 190, 320];

  // Sample data: what seats actually sold for, EGP per seat.
  static const List<double> _thisWeek = <double>[
    95, 110, 120, 135, 150, 165, 180, 190, 205, 220,
    240, 260, 285, 310, 340, 380, 420,
  ];
  static const List<double> _lastWeek = <double>[
    85, 95, 105, 115, 130, 145, 155, 170, 185, 200,
    215, 235, 255, 280, 305, 340,
  ];

  int get _remaining => _entries.where((e) => !e.undone).length;

  @override
  Widget build(BuildContext context) {
    const darkPalette = SukoonV28Palette.darkPalette;
    final inRangeNow = _insideCount(_thisWeek, _priceRange);
    final inRangeBefore = _insideCount(_lastWeek, _priceRange);
    final total = _classBase[_seatClass] * _seats;
    return _page(<Widget>[
      // Ticket-stub header: dark solid band, film title, then a
      // perforated edge of hairline dots before the details.
      Container(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
        decoration: BoxDecoration(
          color: darkPalette.background,
          borderRadius: _petal(30),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                SukoonSeedMarkV26(size: 9, color: darkPalette.seed),
                const SizedBox(width: 8),
                Text(
                  'سينما وسط البلد · قاعة ٣',
                  style: SukoonTypeScaleV26.caption(darkPalette.muted),
                ),
                const Spacer(),
                Text(
                  'النهاردة',
                  style: SukoonTypeScaleV26.caption(darkPalette.accent),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'ليلة على الكورنيش',
              style: SukoonTypeScaleV26.display(darkPalette.ink)
                  .copyWith(fontSize: 42, height: 1.1),
            ),
            const SizedBox(height: 6),
            Text(
              'دراما هادية على ضفة النيل — ساعتين إلا ربع، من غير فواصل صاخبة.',
              style: SukoonTypeScaleV26.body(darkPalette.muted),
            ),
            const SizedBox(height: 18),
            Row(
              children: List<Widget>.generate(
                24,
                (_) => Expanded(
                  child: Container(
                    height: 2,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    color: darkPalette.hairline,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'عرض ${_showtimes[_showtime]} · ${_classes[_seatClass]} · '
              '${_ar(_seats)} مقاعد · حوالي ${_money(total)} ج.م',
              style: SukoonTypeScaleV26.title(darkPalette.ink),
            ),
          ],
        ),
      ),
      const SizedBox(height: 28),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'ميعاد العرض',
              _showtimes[_showtime],
              'أربعة عروض النهاردة — المتأخر أهدى عادة',
            ),
            const SizedBox(height: 12),
            SukoonQuadSwitchV42(
              index: _showtime,
              labels: _showtimes,
              onChanged: (i) => setState(() => _showtime = i),
            ),
            const SizedBox(height: 28),
            _valueHead(
              'نوع المقعد',
              _classes[_seatClass],
              'سعر الأساس بيبدأ من ${_money(_classBase[_seatClass])} ج.م للمقعد',
            ),
            const SizedBox(height: 12),
            SukoonSegmentedV40(
              options: _classes,
              selected: _seatClass,
              onChanged: (i) => setState(() => _seatClass = i),
            ),
            const SizedBox(height: 20),
            SukoonStepperV40(
              value: _seats,
              onChanged: (v) => setState(() => _seats = v),
              min: 1,
              max: 8,
              label: 'عدد المقاعد',
            ),
          ],
        ),
      ),
      _section('سعر المقعد — الأسبوع ده قدام اللي فات'),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'مدى السعر',
              '${_money(_priceRange.start)}–${_money(_priceRange.end)}',
              'جنيه للمقعد — الصف اللي فوق الأسبوع ده، واللي تحت اللي فات',
            ),
            const SizedBox(height: 12),
            SukoonRangeCompareV45(
              min: 80,
              max: 450,
              values: _priceRange,
              onChanged: (v) => setState(() => _priceRange = v),
              current: _thisWeek,
              previous: _lastWeek,
              currentLabel: 'الأسبوع ده',
              previousLabel: 'الأسبوع اللي فات',
              format: (v) => '${_money(v)} ج.م',
            ),
            _demoNote(
              'في المدى ده ${_ar(inRangeNow)} سعر من أسعار الأسبوع ده '
              'و${_ar(inRangeBefore)} من اللي فات (بيانات تجريبية).',
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),
      SukoonTactileButtonV40(
        label: 'تأكيد ${_ar(_seats)} مقاعد — عرض ${_showtimes[_showtime]}',
        icon: Icons.confirmation_number_rounded,
        onPressed: () {
          _entrySeq++;
          setState(() {
            _entries.add(
              SukoonUndoEntryV45(
                id: 'cinema-$_entrySeq',
                title:
                    'حجز ${_ar(_seats)} مقاعد ${_classes[_seatClass]} — عرض ${_showtimes[_showtime]}',
                detail: 'حوالي ${_money(total)} ج.م · دلوقتي',
                undone: false,
              ),
            );
          });
          _snack(context, 'اتأكد الحجز — وبيترجع عنه من سجل الرجوع');
        },
      ),
      const SizedBox(height: 12),
      SukoonTactileButtonV40(
        label: 'سجل الرجوع — ${_ar(_remaining)} لسه شغال',
        icon: Icons.history_rounded,
        primary: false,
        onPressed: () => _openUndoSheet(
          context,
          entries: () => _entries,
          onUndoEntry: (entry) => setState(() => _markUndone(_entries, entry)),
        ),
      ),
      _demoNote(
        'كل تأكيد بيتحط في السجل كحاجة لوحدها، تقدر ترجع عنه من غير ما تفك غيره.',
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Books — big reading-minutes numeral header, genre segmented,
// daily reading minutes compared this month against last month,
// and a progress dial tied to a page stepper so both stay live.
// Sample data declared beside each control.
// ---------------------------------------------------------------------------

class V45BooksScreen extends StatefulWidget {
  const V45BooksScreen({super.key});
  @override
  State<V45BooksScreen> createState() => _V45BooksScreenState();
}

class _V45BooksScreenState extends State<V45BooksScreen> {
  // Sample data: the book on the nightstand and where you are in it.
  int _genre = 1;
  double _pagesRead = 186;
  static const int _totalPages = 420;
  // Sample data: minutes read per day, this month vs last month.
  RangeValues _minuteRange = const RangeValues(20, 55);
  bool _nightReminder = true;

  static const List<String> _genres = <String>[
    'رواية',
    'تاريخ',
    'شعر',
    'علوم',
  ];
  static const List<String> _genreBooks = <String>[
    '«عمارة يعقوبيان» — علاء الأسواني',
    '«وصف مصر» — مختارات من الحملة الفرنسية',
    '«ديوان صلاح جاهين» — الرباعيات',
    '«تاريخ موجز للزمن» — ستيفن هوكينج',
  ];

  // Sample data: one figure per day, minutes of reading.
  static const List<double> _thisMonth = <double>[
    15, 25, 30, 45, 20, 60, 35, 40, 25, 50,
    30, 22, 48, 38, 55, 28, 42, 33, 65, 26,
  ];
  static const List<double> _lastMonth = <double>[
    10, 18, 22, 30, 15, 40, 25, 28, 20, 35,
    22, 16, 32, 26, 38, 20, 30, 24, 45, 18,
  ];

  double get _progress => _pagesRead / _totalPages * 100;

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    final inRangeNow = _insideCount(_thisMonth, _minuteRange);
    final inRangeBefore = _insideCount(_lastMonth, _minuteRange);
    return _page(<Widget>[
      // Big numeral header: today's minutes own the top, the
      // book title sits under the numeral's baseline.
      Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          Text(
            '٤٢',
            style: SukoonTypeScaleV26.display(palette.accent)
                .copyWith(fontSize: 92, height: 0.95),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'دقيقة قراءة النهاردة',
                    style: SukoonTypeScaleV26.headline(palette.ink),
                  ),
                  Text(
                    _genreBooks[_genre],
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
              'رف الليلة',
              _genres[_genre],
              'اختار النوع — والكتاب اللي على الكومودينو بيتبدل معاه',
            ),
            const SizedBox(height: 12),
            SukoonSegmentedV40(
              options: _genres,
              selected: _genre,
              onChanged: (i) => setState(() => _genre = i),
            ),
            const SizedBox(height: 28),
            _valueHead(
              'تقدمك في الكتاب',
              '${_ar(_progress)}٪',
              'صفحة ${_ar(_pagesRead)} من ${_ar(_totalPages)} — لف القرص أو زوّد بالعداد',
            ),
            const SizedBox(height: 8),
            Center(
              child: SukoonDialV40(
                value: _progress,
                min: 0,
                max: 100,
                label: 'نسبة القراءة',
                unit: '٪',
                onChanged: (v) =>
                    setState(() => _pagesRead = v / 100 * _totalPages),
              ),
            ),
            const SizedBox(height: 12),
            SukoonStepperV40(
              value: _pagesRead.round(),
              onChanged: (v) => setState(() => _pagesRead = v.toDouble()),
              min: 0,
              max: _totalPages,
              label: 'الصفحة اللي وصلتلها',
            ),
          ],
        ),
      ),
      _section('دقائق القراءة — الشهر ده قدام اللي فات'),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'مدى اليوم الهادي',
              '${_ar(_minuteRange.start)}–${_ar(_minuteRange.end)}',
              'دقيقة في اليوم — اللي فوق أيام الشهر ده، واللي تحت اللي فات',
            ),
            const SizedBox(height: 12),
            SukoonRangeCompareV45(
              min: 0,
              max: 90,
              values: _minuteRange,
              onChanged: (v) => setState(() => _minuteRange = v),
              current: _thisMonth,
              previous: _lastMonth,
              currentLabel: 'الشهر ده',
              previousLabel: 'الشهر اللي فات',
              format: (v) => '${_ar(v)} دقيقة',
            ),
            _demoNote(
              'في المدى ده ${_ar(inRangeNow)} يوم من الشهر ده '
              'و${_ar(inRangeBefore)} يوم من اللي فات (بيانات تجريبية).',
            ),
            const SizedBox(height: 20),
            SukoonSeedToggleV40(
              value: _nightReminder,
              onChanged: (v) => setState(() => _nightReminder = v),
              label: 'تذكير قراءة الليل',
              note: 'نبّهني ١٠ بالليل لو اليوم عدى من غير صفحة',
            ),
          ],
        ),
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Museums — dark room. Hall name owns the header, museum halls
// as rooms on the multi-room map (each lit as it really is),
// ticket price compared this season against last, visit time
// segmented, and a confirm that lands in the undo history.
// Sample data declared beside each control.
// ---------------------------------------------------------------------------

class V45MuseumsDarkScreen extends StatefulWidget {
  const V45MuseumsDarkScreen({super.key});
  @override
  State<V45MuseumsDarkScreen> createState() => _V45MuseumsDarkScreenState();
}

class _V45MuseumsDarkScreenState extends State<V45MuseumsDarkScreen> {
  // Sample data: the halls, each with its real gallery light.
  // Light and warmth are permille (٠–١٠٠٠), as in the v44 scenes.
  String _hallId = 'antiquities';
  int _visitTime = 1;
  int _tickets = 2;
  bool _audioGuide = true;
  // Sample data: ticket prices in EGP, this season vs last.
  RangeValues _priceRange = const RangeValues(120, 320);
  int _entrySeq = 1;
  final List<SukoonUndoEntryV45> _entries = <SukoonUndoEntryV45>[
    SukoonUndoEntryV45(
      id: 'museum-1',
      title: 'حفظ قاعة الآثار في خطتك',
      detail: 'زيارة السبت · من ساعة',
      undone: false,
    ),
  ];

  static List<SukoonRoomV45> get _halls => <SukoonRoomV45>[
    SukoonRoomV45(id: 'antiquities', name: 'قاعة الآثار', light: 0.42, warmth: 0.78),
    SukoonRoomV45(id: 'paintings', name: 'قاعة اللوحات', light: 0.76, warmth: 0.46),
    SukoonRoomV45(id: 'sculpture', name: 'قاعة النحت', light: 0.9, warmth: 0.34),
    SukoonRoomV45(id: 'kids', name: 'قاعة الأطفال', light: 0.84, warmth: 0.62),
    SukoonRoomV45(id: 'exhibitions', name: 'المعارض المؤقتة', light: 0.56, warmth: 0.7),
  ];

  static const List<String> _hallNotes = <String>[
    'نور خافت ودافئ حوالين القطع القديمة — العين بترتاح والدهب بيبان',
    'إضاءة متوازنة على اللوحات، لا ظل ولا لمعة على القماش',
    'نور نهاري قوي من السقف عشان ملامح الحجر تبان',
    'ألوان دافية ونور واضح — معمولة للعب والاكتشاف',
    'إضاءة بتتغير مع كل معرض، واللي شغال دلوقتي دافئ وهادي',
  ];

  static const List<String> _visitTimes = <String>[
    '٩ صباحًا',
    '١ ظهرًا',
    '٦ مساءً',
  ];

  // Sample data: what tickets actually cost, EGP per visitor.
  static const List<double> _thisSeason = <double>[
    80, 100, 120, 150, 180, 210, 240, 270, 300, 340,
    380, 430, 480, 540,
  ];
  static const List<double> _lastSeason = <double>[
    60, 80, 95, 115, 140, 165, 190, 215, 240, 275,
    310, 350, 400, 450,
  ];

  int get _remaining => _entries.where((e) => !e.undone).length;

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.darkPalette;
    final halls = _halls;
    final hallIndex = halls.indexWhere((h) => h.id == _hallId);
    final hall = halls[hallIndex < 0 ? 0 : hallIndex];
    final inRangeNow = _insideCount(_thisSeason, _priceRange);
    final inRangeBefore = _insideCount(_lastSeason, _priceRange);
    return _page(dark: true, <Widget>[
      // Hall header: seed line, then the chosen hall owns the top.
      Row(
        children: <Widget>[
          SukoonSeedMarkV26(size: 9, color: palette.seed),
          const SizedBox(width: 8),
          Text(
            'متحف المدينة · زيارة ليلية',
            style: SukoonTypeScaleV26.caption(palette.muted),
          ),
          const Spacer(),
          Text(
            'السبت',
            style: SukoonTypeScaleV26.caption(palette.accent),
          ),
        ],
      ),
      const SizedBox(height: 16),
      Text(
        hall.name,
        style: SukoonTypeScaleV26.display(palette.ink)
            .copyWith(fontSize: 48, height: 1.05),
      ),
      const SizedBox(height: 8),
      Text(
        _hallNotes[hallIndex < 0 ? 0 : hallIndex],
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      const SizedBox(height: 28),
      _card(
        dark: true,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'قاعات المتحف',
              hall.name,
              'كل قاعة منوّرة على خريطة واحدة بنورها الحقيقي — اختار بالعين',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonMultiRoomMapV45(
              rooms: halls,
              selectedId: _hallId,
              onSelected: (id) => setState(() => _hallId = id),
              dark: true,
            ),
            const SizedBox(height: 28),
            _valueHead(
              'ميعاد الزيارة',
              _visitTimes[_visitTime],
              'الزيارة الليلية أهدى، والقاعات فاضية على مهلها',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonTripleSwitchV41(
              options: _visitTimes,
              index: _visitTime,
              onChanged: (i) => setState(() => _visitTime = i),
              dark: true,
            ),
            const SizedBox(height: 20),
            SukoonStepperV40(
              value: _tickets,
              onChanged: (v) => setState(() => _tickets = v),
              min: 1,
              max: 10,
              label: 'عدد التذاكر',
              dark: true,
            ),
          ],
        ),
      ),
      _section('سعر التذكرة — الموسم ده قدام اللي فات', dark: true),
      _card(
        dark: true,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'مدى السعر',
              '${_money(_priceRange.start)}–${_money(_priceRange.end)}',
              'جنيه للزائر — اللي فوق أسعار الموسم ده، واللي تحت اللي فات',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonRangeCompareV45(
              min: 50,
              max: 600,
              values: _priceRange,
              onChanged: (v) => setState(() => _priceRange = v),
              current: _thisSeason,
              previous: _lastSeason,
              currentLabel: 'الموسم ده',
              previousLabel: 'الموسم اللي فات',
              format: (v) => '${_money(v)} ج.م',
              dark: true,
            ),
            _demoNote(
              'في المدى ده ${_ar(inRangeNow)} سعر من الموسم ده '
              'و${_ar(inRangeBefore)} من اللي فات (بيانات تجريبية).',
              dark: true,
            ),
            const SizedBox(height: 20),
            SukoonSeedToggleV40(
              value: _audioGuide,
              onChanged: (v) => setState(() => _audioGuide = v),
              label: 'الدليل الصوتي',
              note: 'شرح هادي لكل قاعة بالعربي، على سماعتك انت بس',
              dark: true,
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),
      SukoonTactileButtonV40(
        label:
            'تأكيد ${_ar(_tickets)} تذاكر — ${hall.name} ${_visitTimes[_visitTime]}',
        icon: Icons.confirmation_number_rounded,
        dark: true,
        onPressed: () {
          _entrySeq++;
          setState(() {
            _entries.add(
              SukoonUndoEntryV45(
                id: 'museum-$_entrySeq',
                title:
                    'حجز ${_ar(_tickets)} تذاكر — ${hall.name} ${_visitTimes[_visitTime]}',
                detail:
                    '${_money(_priceRange.start)}–${_money(_priceRange.end)} ج.م للتذكرة · دلوقتي',
                undone: false,
              ),
            );
          });
          _snack(context, 'اتأكد الحجز — وبيترجع عنه من سجل الرجوع');
        },
      ),
      const SizedBox(height: 12),
      SukoonTactileButtonV40(
        label: 'سجل الرجوع — ${_ar(_remaining)} لسه شغال',
        icon: Icons.history_rounded,
        primary: false,
        dark: true,
        onPressed: () => _openUndoSheet(
          context,
          entries: () => _entries,
          onUndoEntry: (entry) => setState(() => _markUndone(_entries, entry)),
          dark: true,
        ),
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Gen 6 room — all four new controls live on one page, light or
// dark by [dark]: day-curve dial, range compared with the
// previous period, multi-room map, and the undo history opened
// as a sheet where selective undo updates the entries and the
// remaining count on the page behind it.
// ---------------------------------------------------------------------------

class V45Gen6Screen extends StatefulWidget {
  const V45Gen6Screen({super.key, this.dark = false});
  final bool dark;
  @override
  State<V45Gen6Screen> createState() => _V45Gen6ScreenState();
}

class _V45Gen6ScreenState extends State<V45Gen6Screen> {
  // Sample data: living-room climate + the day behind it.
  double _temp = 22.5;
  double _humidity = 47;
  double _air = 36;
  String _roomId = 'bedroom';
  // Sample data: weekly grocery spend in EGP, this month's
  // weeks against last month's.
  RangeValues _spendRange = const RangeValues(700, 1400);
  int _entrySeq = 4;
  final List<SukoonUndoEntryV45> _entries = <SukoonUndoEntryV45>[
    SukoonUndoEntryV45(
      id: 'gen6-1',
      title: 'تشغيل نور الصالة على ٧٨٪',
      detail: 'الصالة · من ساعتين',
      undone: false,
    ),
    SukoonUndoEntryV45(
      id: 'gen6-2',
      title: 'تنقية هوا غرفة النوم',
      detail: 'غرفة النوم · من ساعة',
      undone: true,
    ),
    SukoonUndoEntryV45(
      id: 'gen6-3',
      title: 'تأكيد مدى مصروف الأسبوع',
      detail: '٧٠٠–١٬٤٠٠ ج.م · من نص ساعة',
      undone: false,
    ),
    SukoonUndoEntryV45(
      id: 'gen6-4',
      title: 'تهدئة نور المطبخ',
      detail: 'المطبخ · من ١٠ دقائق',
      undone: false,
    ),
  ];

  // Sample data: one figure per week, EGP of groceries.
  static const List<double> _thisMonth = <double>[
    520, 640, 720, 810, 880, 950, 1040, 1120, 1210, 1330,
    1470, 1620, 1800,
  ];
  static const List<double> _lastMonth = <double>[
    460, 560, 630, 700, 760, 830, 900, 980, 1060, 1150,
    1270, 1400, 1560,
  ];

  int get _remaining => _entries.where((e) => !e.undone).length;

  @override
  Widget build(BuildContext context) {
    final dark = widget.dark;
    final palette = SukoonV28Palette.of(dark);
    final rooms = _homeRooms();
    final roomName = _roomName(rooms, _roomId);
    final inRangeNow = _insideCount(_thisMonth, _spendRange);
    final inRangeBefore = _insideCount(_lastMonth, _spendRange);
    return _page(dark: dark, <Widget>[
      // Baseline header: title on the start side, numeral at the
      // end sitting on the same baseline.
      Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    dark ? 'الجيل السادس ليلًا' : 'الجيل السادس كله',
                    style: SukoonTypeScaleV26.headline(palette.ink),
                  ),
                  Text(
                    'أربعة عناصر حية، وسجل رجوع بيفتح في ورقة',
                    style: SukoonTypeScaleV26.caption(palette.muted),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '45',
            style: SukoonTypeScaleV26.display(palette.ink)
                .copyWith(fontSize: 92, height: 0.95),
          ),
        ],
      ),
      const SizedBox(height: 28),
      _card(
        dark: dark,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'قرص منحنى اليوم',
              '${_arDec(_temp)}°',
              'حرارة ورطوبة ${_ar(_humidity)}٪ وهوا ${_airWord(_air)} (${_ar(_air)}) ومنحنى اليوم تحتها',
              dark: dark,
            ),
            const SizedBox(height: 12),
            SukoonDayCurveDialV45(
              temp: _temp,
              humidity: _humidity,
              air: _air,
              onTemp: (v) => setState(() => _temp = v),
              onHumidity: (v) => setState(() => _humidity = v),
              onAir: (v) => setState(() => _air = v),
              dayCurve: _dayCurve(),
              dark: dark,
            ),
            const SizedBox(height: 28),
            _valueHead(
              'خريطة الغرف',
              roomName,
              'كل غرفة بنورها ودفاها — اختار بالعين قبل ما تدخل',
              dark: dark,
            ),
            const SizedBox(height: 12),
            SukoonMultiRoomMapV45(
              rooms: rooms,
              selectedId: _roomId,
              onSelected: (id) => setState(() => _roomId = id),
              dark: dark,
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      _card(
        dark: dark,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'مدى بيقارن باللي فات',
              '${_money(_spendRange.start)}–${_money(_spendRange.end)}',
              'مصروف بقالة الأسبوع بالجنيه — اللي فوق الشهر ده، واللي تحت اللي فات',
              dark: dark,
            ),
            const SizedBox(height: 12),
            SukoonRangeCompareV45(
              min: 300,
              max: 2000,
              values: _spendRange,
              onChanged: (v) => setState(() => _spendRange = v),
              current: _thisMonth,
              previous: _lastMonth,
              currentLabel: 'الشهر ده',
              previousLabel: 'الشهر اللي فات',
              format: (v) => '${_money(v)} ج.م',
              dark: dark,
            ),
            _demoNote(
              'في المدى ده ${_ar(inRangeNow)} أسبوع من الشهر ده '
              'و${_ar(inRangeBefore)} من اللي فات (بيانات تجريبية).',
              dark: dark,
            ),
            const SizedBox(height: 24),
            _valueHead(
              'سجل الرجوع الانتقائي',
              _ar(_remaining),
              'حاجة لسه شغالة من ${_ar(_entries.length)} في السجل — افتح الورقة وارجع عن أي واحدة لوحدها',
              dark: dark,
            ),
            const SizedBox(height: 16),
            SukoonTactileButtonV40(
              label: 'فتح سجل الرجوع — ${_ar(_remaining)} لسه شغال',
              icon: Icons.history_rounded,
              dark: dark,
              onPressed: () => _openUndoSheet(
                context,
                entries: () => _entries,
                onUndoEntry: (entry) =>
                    setState(() => _markUndone(_entries, entry)),
                dark: dark,
              ),
            ),
            const SizedBox(height: 12),
            SukoonTactileButtonV40(
              label: 'إضافة تأكيد للسجل',
              icon: Icons.add_rounded,
              primary: false,
              dark: dark,
              onPressed: () {
                _entrySeq++;
                setState(() {
                  _entries.add(
                    SukoonUndoEntryV45(
                      id: 'gen6-$_entrySeq',
                      title:
                          'تأكيد مصروف ${_money(_spendRange.start)}–${_money(_spendRange.end)} ج.م',
                      detail: 'وانت في «$roomName» · دلوقتي',
                      undone: false,
                    ),
                  );
                });
                _snack(context, 'اتسجل التأكيد — والرجوع عنه لوحده مفتوح');
              },
            ),
            _demoNote(
              'الرجوع الانتقائي بيحدّث السجل والعدد اللي فوق في نفس اللحظة.',
              dark: dark,
            ),
          ],
        ),
      ),
    ]);
  }
}
