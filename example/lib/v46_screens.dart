import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v46 demo — controls generation 7. The day curve is
// no longer just drawn, you edit it point by point; a range is
// compared against three periods at once, not two; the room
// map does not only pick a room, it sets each room's light and
// warmth in place; and undo lives in the island, always one
// tap away, with redo beside it. Solid calm surfaces,
// functional glass only for the island/dock, one sage accent,
// gold seed micro, no glow, no gradient, no emoji icons.
// Headers vary per screen on purpose (island + split numeral /
// score numeral / sage episode band / dark place hall /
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

/// The day's temperature curve, hour by hour, ready to edit.
/// Sample data: a Cairo winter day — cool dawn, mild noon,
/// cool night again. The editor hands back a fresh list.
List<SukoonDayPointV46> _dayCurve() => <SukoonDayPointV46>[
  SukoonDayPointV46(hour: 0, temp: 16.0),
  SukoonDayPointV46(hour: 3, temp: 14.5),
  SukoonDayPointV46(hour: 6, temp: 15.0),
  SukoonDayPointV46(hour: 9, temp: 19.5),
  SukoonDayPointV46(hour: 12, temp: 24.0),
  SukoonDayPointV46(hour: 15, temp: 25.5),
  SukoonDayPointV46(hour: 18, temp: 21.0),
  SukoonDayPointV46(hour: 21, temp: 17.5),
];

/// Temperature of the point nearest [hour] — read off the
/// edited curve itself, never invented beside it.
double _tempAt(List<SukoonDayPointV46> points, int hour) {
  var best = points.first;
  for (final p in points) {
    if ((p.hour - hour).abs() < (best.hour - hour).abs()) best = p;
  }
  return best.temp;
}

double _curveMax(List<SukoonDayPointV46> points) =>
    points.map((p) => p.temp).reduce((a, b) => a > b ? a : b);

double _curveMin(List<SukoonDayPointV46> points) =>
    points.map((p) => p.temp).reduce((a, b) => a < b ? a : b);

/// Rooms of the flat, each with its own light. Sample data:
/// light and warmth run ٠–١, as in the v45 map.
List<SukoonRoomLightV46> _homeRooms() => <SukoonRoomLightV46>[
  SukoonRoomLightV46(id: 'living', name: 'الصالة', light: 0.78, warmth: 0.52),
  SukoonRoomLightV46(id: 'kitchen', name: 'المطبخ', light: 0.92, warmth: 0.38),
  SukoonRoomLightV46(id: 'bedroom', name: 'غرفة النوم', light: 0.26, warmth: 0.84),
  SukoonRoomLightV46(id: 'office', name: 'المكتب', light: 0.86, warmth: 0.3),
  SukoonRoomLightV46(id: 'kids', name: 'غرفة الأولاد', light: 0.54, warmth: 0.66),
];

SukoonRoomLightV46 _roomById(List<SukoonRoomLightV46> rooms, String id) {
  for (final room in rooms) {
    if (room.id == id) return room;
  }
  return rooms.first;
}

/// Applies a direct light/warmth edit from the map in place.
void _applyRoomEdit(
  List<SukoonRoomLightV46> rooms,
  String id,
  double light,
  double warmth,
) {
  final i = rooms.indexWhere((r) => r.id == id);
  if (i < 0) return;
  rooms[i] = SukoonRoomLightV46(
    id: rooms[i].id,
    name: rooms[i].name,
    light: light,
    warmth: warmth,
  );
}

/// How many sample values fall inside [values] — counted from
/// the declared sample list itself, never invented.
int _insideCount(List<double> sample, RangeValues values) =>
    sample.where((v) => v >= values.start && v <= values.end).length;

// Undo island bookkeeping. The island undoes the newest live
// action and redoes the oldest undone one, so undone entries
// always sit as one tail; adding a fresh action clears that
// tail, exactly like every real undo stack.

SukoonUndoEntryV46 _withUndone(SukoonUndoEntryV46 e, bool undone) =>
    SukoonUndoEntryV46(
      id: e.id,
      title: e.title,
      detail: e.detail,
      undone: undone,
    );

/// Marks the newest live entry undone; returns it, or null.
SukoonUndoEntryV46? _undoLast(List<SukoonUndoEntryV46> entries) {
  for (var i = entries.length - 1; i >= 0; i--) {
    if (!entries[i].undone) {
      entries[i] = _withUndone(entries[i], true);
      return entries[i];
    }
  }
  return null;
}

/// Marks the oldest undone entry live again; returns it, or null.
SukoonUndoEntryV46? _redoLast(List<SukoonUndoEntryV46> entries) {
  for (var i = 0; i < entries.length; i++) {
    if (entries[i].undone) {
      entries[i] = _withUndone(entries[i], false);
      return entries[i];
    }
  }
  return null;
}

/// Appends a fresh action, clearing any redo tail first.
void _pushEntry(List<SukoonUndoEntryV46> entries, SukoonUndoEntryV46 entry) {
  entries.removeWhere((e) => e.undone);
  entries.add(entry);
}

int _liveCount(List<SukoonUndoEntryV46> entries) =>
    entries.where((e) => !e.undone).length;

/// One deletable row: title, detail, and a real ٤٨-tall delete
/// button. Deleting lands in the undo island, so it is safe.
Widget _deleteRow({
  required String title,
  required String detail,
  required VoidCallback onDelete,
  bool dark = false,
}) {
  final palette = SukoonV28Palette.of(dark);
  return Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: _petal(20),
        border: Border.all(color: palette.hairline),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: SukoonTypeScaleV26.title(palette.ink)),
                const SizedBox(height: 2),
                Text(detail, style: SukoonTypeScaleV26.caption(palette.muted)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline_rounded),
            iconSize: 22,
            color: palette.muted,
            tooltip: 'حذف',
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          ),
        ],
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// Hub — seed island header, split headline with the 46 numeral,
// day-curve editor hero (drag the day itself), direct room
// light map, nav cards to the gen7 screens and back to v45.
// ---------------------------------------------------------------------------

class V46HubScreen extends StatefulWidget {
  const V46HubScreen({super.key, this.onOpenV45, this.extraTiles = const []});
  final VoidCallback? onOpenV45;
  final List<Widget> extraTiles;
  @override
  State<V46HubScreen> createState() => _V46HubScreenState();
}

class _V46HubScreenState extends State<V46HubScreen> {
  bool _islandOpen = false;
  // Sample data: today's curve, edited live in the hero.
  List<SukoonDayPointV46> _points = _dayCurve();
  final List<SukoonRoomLightV46> _rooms = _homeRooms();
  String _roomId = 'living';
  bool _nightAuto = true;

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    final room = _roomById(_rooms, _roomId);
    return _page(<Widget>[
      // The island is the header: tap it and the seed opens.
      SukoonSeedIslandV41(
        expanded: _islandOpen,
        title: 'يوم البيت بقى بيتعدّل بإيدك',
        subtitle: _islandOpen
            ? 'أعلى حرارة ${_arDec(_curveMax(_points))}° وأقلها '
                  '${_arDec(_curveMin(_points))}° — وانت واقف في «${room.name}» '
                  'ونورها ${_ar(room.light * 100)}٪'
            : 'اضغط عشان تشوف منحنى اليوم وغرف البيت',
        value: '${_arDec(_tempAt(_points, 14))}°',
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
                  'اسحب اليوم\nعلى مزاجك',
                  style: SukoonTypeScaleV26.headline(palette.ink),
                ),
                const SizedBox(height: 10),
                Text(
                  'الجيل السابع: محرّر منحنى اليوم، ومدى بيقارن ثلاث فترات، وخريطة غرف بتظبط النور في مكانها، ورجوع ساكن في الجزيرة.',
                  style: SukoonTypeScaleV26.body(palette.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '46',
            style: SukoonTypeScaleV26.display(palette.accent)
                .copyWith(fontSize: 76, height: 1),
          ),
        ],
      ),
      const SizedBox(height: 28),
      // Day-curve editor hero: the control IS the hero.
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'منحنى حرارة اليوم',
              '${_arDec(_tempAt(_points, 14))}°',
              'دلوقتي ٢ ظهرًا — اسحب أي نقطة وغيّر حرارة ساعتها، من '
                  '${_arDec(_curveMin(_points))}° لأعلى ${_arDec(_curveMax(_points))}°',
            ),
            const SizedBox(height: 12),
            SukoonDayCurveEditorV46(
              points: _points,
              currentHour: 14,
              onChanged: (pts) => setState(() => _points = pts),
            ),
            _demoNote('منحنى اليوم بيانات تجريبية ليوم شتا في القاهرة.'),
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
      _section('غرف البيت — ظبط نورها من الخريطة'),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'خريطة النور',
              '${_ar(room.light * 100)}٪',
              '«${room.name}» — نور ${_ar(room.light * 100)}٪ ودفء '
                  '${_ar(room.warmth * 100)}٪، عدّلهم من الخريطة نفسها',
            ),
            const SizedBox(height: 12),
            SukoonRoomLightMapV46(
              rooms: _rooms,
              selectedId: _roomId,
              onSelect: (id) => setState(() => _roomId = id),
              onRoomChanged: (id, light, warmth) => setState(() {
                _roomId = id;
                _applyRoomEdit(_rooms, id, light, warmth);
              }),
            ),
            _demoNote('نور الغرف ودفاها بيانات تجريبية.'),
          ],
        ),
      ),
      _section('شاشات الجيل السابع'),
      _navCard(
        context,
        icon: Icons.sports_esports_rounded,
        label: 'جلسات اللعب',
        note: 'نقاط ثلاث أسابيع قدام بعض وحذف جلسة بيرجع من الجزيرة',
        onTap: () => _push(context, 'جلسات اللعب', const V46GamesScreen()),
      ),
      _navCard(
        context,
        icon: Icons.podcasts_rounded,
        label: 'بودكاست الليلة',
        note: 'دقائق استماع ثلاث أسابيع ونور غرفة التسجيل تحت إيدك',
        onTap: () => _push(context, 'بودكاست الليلة', const V46PodcastScreen()),
      ),
      _navCard(
        context,
        icon: Icons.place_rounded,
        label: 'أماكن اللقاء بالليل',
        note: 'خريطة أماكن بنورها ومسافات ثلاث أسابيع على سطح داكن',
        onTap: () => _push(
          context,
          'أماكن اللقاء بالليل',
          const V46SocialMapsDarkScreen(),
          dark: true,
        ),
      ),
      _navCard(
        context,
        icon: Icons.dashboard_customize_rounded,
        label: 'كل عناصر الجيل السابع',
        note: 'الأربعة كلهم حيين، فاتح وداكن، والرجوع متزامن مع الإجراءات',
        onTap: () =>
            _push(context, 'كل عناصر الجيل السابع', const V46Gen7Screen()),
      ),
      if (widget.onOpenV45 != null)
        _navCard(
          context,
          icon: Icons.history_rounded,
          label: 'مركز v45 — الجيل السادس',
          note: 'قرص منحنى اليوم ومدى فترتين وخريطة غرف وسجل رجوع',
          onTap: widget.onOpenV45!,
        ),
      ...widget.extraTiles,
    ]);
  }
}

// ---------------------------------------------------------------------------
// Games — score numeral header, quad difficulty + triple mode
// from earlier generations, session points compared across
// three weeks at once, and a sessions list whose deletions
// live in the undo island. Sample data declared in place.
// ---------------------------------------------------------------------------

class V46GamesScreen extends StatefulWidget {
  const V46GamesScreen({super.key});
  @override
  State<V46GamesScreen> createState() => _V46GamesScreenState();
}

class _V46GamesScreenState extends State<V46GamesScreen> {
  // Sample data: how tonight's session is set up.
  int _difficulty = 1;
  int _mode = 0;
  bool _breakReminder = true;
  // Sample data: points per session, three weeks side by side.
  RangeValues _pointRange = const RangeValues(400, 900);

  static const List<String> _difficulties = <String>[
    'هادئ',
    'متوسط',
    'صعب',
    'أسطوري',
  ];
  static const List<String> _modes = <String>['فردي', 'ثنائي', 'فريق'];

  // Sample data: one figure per session, points scored.
  static const List<double> _thisWeek = <double>[
    320, 450, 510, 620, 700, 780, 860, 940, 1050, 1180,
  ];
  static const List<double> _lastWeek = <double>[
    280, 390, 470, 560, 640, 720, 800, 880, 960, 1040,
  ];
  static const List<double> _weekBefore = <double>[
    240, 340, 420, 500, 580, 650, 730, 810, 900,
  ];

  // Sample data: recent sessions; deleting one is an island action.
  final List<({String id, String title, String detail})> _sessions =
      <({String id, String title, String detail})>[
        (id: 's1', title: 'جلسة الخميس — متوسط', detail: '٨٦٠ نقطة · ٤٥ دقيقة'),
        (id: 's2', title: 'جلسة الأربعاء — صعب', detail: '٧٠٠ نقطة · ٣٨ دقيقة'),
        (id: 's3', title: 'جلسة الاثنين — هادئ', detail: '٥١٠ نقاط · ٢٥ دقيقة'),
      ];
  final List<SukoonUndoEntryV46> _entries = <SukoonUndoEntryV46>[];
  int _entrySeq = 0;

  void _deleteSession(({String id, String title, String detail}) session) {
    _entrySeq++;
    setState(() {
      _sessions.removeWhere((s) => s.id == session.id);
      _pushEntry(
        _entries,
        SukoonUndoEntryV46(
          id: 'game-$_entrySeq:${session.id}',
          title: 'حذف ${session.title}',
          detail: session.detail,
          undone: false,
        ),
      );
    });
    _snack(context, 'اتحذفت الجلسة — والرجوع في الجزيرة تحت');
  }

  // The island reports the tap; the newest live action is the
  // one that undoes, and its session comes back with it.
  void _undo([Object? _]) {
    setState(() {
      final entry = _undoLast(_entries);
      if (entry == null) return;
      final sessionId = entry.id.split(':').last;
      if (!_sessions.any((s) => s.id == sessionId)) {
        _sessions.add((
          id: sessionId,
          title: entry.title.replaceFirst('حذف ', ''),
          detail: entry.detail,
        ));
      }
    });
  }

  void _redo([Object? _]) {
    setState(() {
      final entry = _redoLast(_entries);
      if (entry == null) return;
      _sessions.removeWhere((s) => s.id == entry.id.split(':').last);
    });
  }

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    final inNow = _insideCount(_thisWeek, _pointRange);
    final inLast = _insideCount(_lastWeek, _pointRange);
    final inBefore = _insideCount(_weekBefore, _pointRange);
    return _page(<Widget>[
      // Score numeral header: tonight's best owns the top.
      Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          Text(
            '٨٦٠',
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
                    'نقطة في آخر جلسة',
                    style: SukoonTypeScaleV26.headline(palette.ink),
                  ),
                  Text(
                    'الخميس بالليل — ${_difficulties[_difficulty]}، ${_modes[_mode]}',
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
              'مستوى الصعوبة',
              _difficulties[_difficulty],
              'أربعة مستويات — الأسطوري بيفتح بعد ما تخلص الصعب مرتين',
            ),
            const SizedBox(height: 12),
            SukoonQuadSwitchV42(
              index: _difficulty,
              labels: _difficulties,
              onChanged: (i) => setState(() => _difficulty = i),
            ),
            const SizedBox(height: 28),
            _valueHead(
              'طريقة اللعب',
              _modes[_mode],
              'الفريق بيقسم النقاط على اللي لعبوا، والفردي كله ليك',
            ),
            const SizedBox(height: 12),
            SukoonTripleSwitchV41(
              options: _modes,
              index: _mode,
              onChanged: (i) => setState(() => _mode = i),
            ),
            const SizedBox(height: 20),
            SukoonSeedToggleV40(
              value: _breakReminder,
              onChanged: (v) => setState(() => _breakReminder = v),
              label: 'تنبيه الاستراحة',
              note: 'فكّرني آخد نفس بعد كل ٤٥ دقيقة لعب متواصل',
            ),
          ],
        ),
      ),
      _section('نقاط الجلسات — ثلاث أسابيع قدام بعض'),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'مدى النقاط',
              '${_ar(_pointRange.start)}–${_ar(_pointRange.end)}',
              'نقطة في الجلسة — ثلاث صفوف: الأسبوع ده والماضي واللي قبله',
            ),
            const SizedBox(height: 12),
            SukoonRangeCompare3V46(
              values: _pointRange,
              periods: <SukoonPeriodDataV46>[
                SukoonPeriodDataV46(label: 'الأسبوع ده', samples: _thisWeek),
                SukoonPeriodDataV46(label: 'الأسبوع الماضي', samples: _lastWeek),
                SukoonPeriodDataV46(label: 'اللي قبله', samples: _weekBefore),
              ],
              onChanged: (v) => setState(() => _pointRange = v),
              min: 200,
              max: 1300,
              formatValue: (v) => '${_ar(v)} نقطة',
            ),
            _demoNote(
              'في المدى ده ${_ar(inNow)} جلسة من الأسبوع ده، '
              'و${_ar(inLast)} من الماضي، و${_ar(inBefore)} من اللي قبله '
              '(بيانات تجريبية).',
            ),
          ],
        ),
      ),
      _section('جلساتك الأخيرة'),
      if (_sessions.isEmpty)
        _card(
          Text(
            'مفيش جلسات باينة — ارجع عن الحذف من الجزيرة تحت وهترجع.',
            style: SukoonTypeScaleV26.body(palette.muted),
          ),
        )
      else
        for (final session in _sessions)
          _deleteRow(
            title: session.title,
            detail: session.detail,
            onDelete: () => _deleteSession(session),
          ),
      const SizedBox(height: 16),
      SukoonUndoIslandV46(
        entries: _entries,
        onUndo: _undo,
        onRedo: _redo,
      ),
      _demoNote(
        'حذف أي جلسة بيتحط في الجزيرة — ارجع عنه أو أعد الحذف من نفس المكان.',
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Podcast — sage episode band header, listening minutes
// compared across three weeks, the recording rooms' light set
// directly on the map, the studio day curve edited in place,
// and episode deletions living in the undo island. Sample
// data declared beside each control.
// ---------------------------------------------------------------------------

class V46PodcastScreen extends StatefulWidget {
  const V46PodcastScreen({super.key});
  @override
  State<V46PodcastScreen> createState() => _V46PodcastScreenState();
}

class _V46PodcastScreenState extends State<V46PodcastScreen> {
  // Sample data: minutes listened per day, three weeks.
  RangeValues _minuteRange = const RangeValues(25, 70);
  // Sample data: the studio rooms and their recording light.
  final List<SukoonRoomLightV46> _rooms = <SukoonRoomLightV46>[
    SukoonRoomLightV46(id: 'studio', name: 'غرفة التسجيل', light: 0.64, warmth: 0.72),
    SukoonRoomLightV46(id: 'edit', name: 'غرفة المونتاج', light: 0.88, warmth: 0.36),
    SukoonRoomLightV46(id: 'guest', name: 'ركن الضيوف', light: 0.46, warmth: 0.8),
    SukoonRoomLightV46(id: 'quiet', name: 'غرفة الهدوء', light: 0.22, warmth: 0.88),
  ];
  String _roomId = 'studio';
  // Sample data: studio temperature across the recording day.
  List<SukoonDayPointV46> _points = <SukoonDayPointV46>[
    SukoonDayPointV46(hour: 0, temp: 19.0),
    SukoonDayPointV46(hour: 3, temp: 18.5),
    SukoonDayPointV46(hour: 6, temp: 19.5),
    SukoonDayPointV46(hour: 9, temp: 21.0),
    SukoonDayPointV46(hour: 12, temp: 22.5),
    SukoonDayPointV46(hour: 15, temp: 23.0),
    SukoonDayPointV46(hour: 18, temp: 22.0),
    SukoonDayPointV46(hour: 21, temp: 20.5),
  ];
  bool _autoDownload = true;

  // Sample data: one figure per day, minutes of listening.
  static const List<double> _thisWeek = <double>[
    20, 35, 45, 30, 60, 80, 55, 40, 70, 50, 38, 65, 48, 90,
  ];
  static const List<double> _lastWeek = <double>[
    15, 28, 38, 25, 50, 65, 45, 34, 58, 42, 30, 52, 40, 72,
  ];
  static const List<double> _weekBefore = <double>[
    12, 22, 30, 20, 42, 55, 38, 28, 48, 36, 26, 44, 34, 60,
  ];

  // Sample data: downloaded episodes; deleting is an island action.
  final List<({String id, String title, String detail})> _episodes =
      <({String id, String title, String detail})>[
        (id: 'e1', title: 'الحلقة ٤٢ — حكايات الكورنيش', detail: '٥٢ دقيقة · ٤٨ ميجا'),
        (id: 'e2', title: 'الحلقة ٤١ — سوق الجمعة', detail: '٤٤ دقيقة · ٤١ ميجا'),
        (id: 'e3', title: 'الحلقة ٤٠ — قطار الصعيد', detail: '٦١ دقيقة · ٥٦ ميجا'),
      ];
  final List<SukoonUndoEntryV46> _entries = <SukoonUndoEntryV46>[];
  int _entrySeq = 0;

  void _deleteEpisode(({String id, String title, String detail}) episode) {
    _entrySeq++;
    setState(() {
      _episodes.removeWhere((e) => e.id == episode.id);
      _pushEntry(
        _entries,
        SukoonUndoEntryV46(
          id: 'pod-$_entrySeq:${episode.id}',
          title: 'حذف ${episode.title}',
          detail: episode.detail,
          undone: false,
        ),
      );
    });
    _snack(context, 'اتحذفت الحلقة — والرجوع في الجزيرة تحت');
  }

  void _undo([Object? _]) {
    setState(() {
      final entry = _undoLast(_entries);
      if (entry == null) return;
      final episodeId = entry.id.split(':').last;
      if (!_episodes.any((e) => e.id == episodeId)) {
        _episodes.add((
          id: episodeId,
          title: entry.title.replaceFirst('حذف ', ''),
          detail: entry.detail,
        ));
      }
    });
  }

  void _redo([Object? _]) {
    setState(() {
      final entry = _redoLast(_entries);
      if (entry == null) return;
      _episodes.removeWhere((e) => e.id == entry.id.split(':').last);
    });
  }

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    final room = _roomById(_rooms, _roomId);
    final inNow = _insideCount(_thisWeek, _minuteRange);
    final inLast = _insideCount(_lastWeek, _minuteRange);
    final inBefore = _insideCount(_weekBefore, _minuteRange);
    return _page(<Widget>[
      // Sage episode band: solid accent, tonight's episode on it.
      Container(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
        decoration: BoxDecoration(
          color: palette.accent,
          borderRadius: _petal(30),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                SukoonSeedMarkV26(size: 9, color: palette.seed),
                const SizedBox(width: 8),
                Text(
                  'بودكاست «ليالي القاهرة»',
                  style: SukoonTypeScaleV26.caption(palette.onIsland),
                ),
                const Spacer(),
                Text(
                  'النهاردة ٩ بالليل',
                  style: SukoonTypeScaleV26.caption(palette.onIsland),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'الحلقة ٤٣ — مقاهي وسط البلد',
              style: SukoonTypeScaleV26.display(palette.onIsland)
                  .copyWith(fontSize: 36, height: 1.15),
            ),
            const SizedBox(height: 6),
            Text(
              'جولة هادية بين مقاهي قديمة وحكايات اللي قعدوا فيها — ٥٨ دقيقة.',
              style: SukoonTypeScaleV26.body(palette.onIsland),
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
              'مدى الاستماع اليومي',
              '${_ar(_minuteRange.start)}–${_ar(_minuteRange.end)}',
              'دقيقة في اليوم — ثلاث أسابيع قدام بعض، الأحدث فوق',
            ),
            const SizedBox(height: 12),
            SukoonRangeCompare3V46(
              values: _minuteRange,
              periods: <SukoonPeriodDataV46>[
                SukoonPeriodDataV46(label: 'الأسبوع ده', samples: _thisWeek),
                SukoonPeriodDataV46(label: 'الأسبوع الماضي', samples: _lastWeek),
                SukoonPeriodDataV46(label: 'اللي قبله', samples: _weekBefore),
              ],
              onChanged: (v) => setState(() => _minuteRange = v),
              min: 0,
              max: 110,
              formatValue: (v) => '${_ar(v)} دقيقة',
            ),
            _demoNote(
              'في المدى ده ${_ar(inNow)} يوم من الأسبوع ده، '
              'و${_ar(inLast)} من الماضي، و${_ar(inBefore)} من اللي قبله '
              '(بيانات تجريبية).',
            ),
            const SizedBox(height: 20),
            SukoonSeedToggleV40(
              value: _autoDownload,
              onChanged: (v) => setState(() => _autoDownload = v),
              label: 'تنزيل الحلقة الجديدة تلقائيًا',
              note: 'على الواي فاي بس، عشان الباقة ما تتاكلش',
            ),
          ],
        ),
      ),
      _section('إضاءة الاستوديو — من الخريطة على طول'),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'غرف الاستوديو',
              '${_ar(room.light * 100)}٪',
              '«${room.name}» — نور ${_ar(room.light * 100)}٪ ودفء '
                  '${_ar(room.warmth * 100)}٪، ظبطهم قبل التسجيل من هنا',
            ),
            const SizedBox(height: 12),
            SukoonRoomLightMapV46(
              rooms: _rooms,
              selectedId: _roomId,
              onSelect: (id) => setState(() => _roomId = id),
              onRoomChanged: (id, light, warmth) => setState(() {
                _roomId = id;
                _applyRoomEdit(_rooms, id, light, warmth);
              }),
            ),
            const SizedBox(height: 28),
            _valueHead(
              'حرارة غرفة التسجيل على مدار اليوم',
              '${_arDec(_tempAt(_points, 14))}°',
              'دلوقتي ٢ ظهرًا — اسحب النقاط وخلي الحرارة ثابتة وقت التسجيل',
            ),
            const SizedBox(height: 12),
            SukoonDayCurveEditorV46(
              points: _points,
              currentHour: 14,
              onChanged: (pts) => setState(() => _points = pts),
            ),
            _demoNote('نور الغرف وحرارة اليوم بيانات تجريبية.'),
          ],
        ),
      ),
      _section('حلقات منزّلة على الجهاز'),
      if (_episodes.isEmpty)
        _card(
          Text(
            'مفيش حلقات منزّلة باينة — ارجع عن الحذف من الجزيرة تحت.',
            style: SukoonTypeScaleV26.body(palette.muted),
          ),
        )
      else
        for (final episode in _episodes)
          _deleteRow(
            title: episode.title,
            detail: episode.detail,
            onDelete: () => _deleteEpisode(episode),
          ),
      const SizedBox(height: 16),
      SukoonUndoIslandV46(
        entries: _entries,
        onUndo: _undo,
        onRedo: _redo,
      ),
      _demoNote('حذف حلقة مش نهائي — الجزيرة بترجعها أو تعيد حذفها.'),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Social maps — dark room. The chosen meeting place owns the
// header, places sit on the light map lit as they really are
// at night and their light is set in place, walking distances
// compare across three weeks, and removing a saved place
// lives in the undo island. Sample data declared in place.
// ---------------------------------------------------------------------------

class V46SocialMapsDarkScreen extends StatefulWidget {
  const V46SocialMapsDarkScreen({super.key});
  @override
  State<V46SocialMapsDarkScreen> createState() =>
      _V46SocialMapsDarkScreenState();
}

class _V46SocialMapsDarkScreenState extends State<V46SocialMapsDarkScreen> {
  // Sample data: meeting places, each lit as it is at night.
  final List<SukoonRoomLightV46> _places = <SukoonRoomLightV46>[
    SukoonRoomLightV46(id: 'corniche', name: 'كورنيش النيل', light: 0.58, warmth: 0.7),
    SukoonRoomLightV46(id: 'cafe', name: 'مقهى الحديقة', light: 0.74, warmth: 0.82),
    SukoonRoomLightV46(id: 'library', name: 'ساحة المكتبة', light: 0.86, warmth: 0.4),
    SukoonRoomLightV46(id: 'roof', name: 'سطح العمارة', light: 0.34, warmth: 0.64),
    SukoonRoomLightV46(id: 'market', name: 'سوق الحي', light: 0.92, warmth: 0.56),
  ];
  String _placeId = 'corniche';
  int _transport = 0;
  // Sample data: kilometres walked per outing, three weeks.
  RangeValues _distanceRange = const RangeValues(2, 6);

  static const List<String> _placeNotes = <String>[
    'نور هادي على المية وقعدة طويلة — أحلى وقت بعد المغرب',
    'إضاءة دافية وطاولات بره، صوت الشارع بعيد على مهله',
    'نور واضح وبارد شوية، مناسب للقراءة والشغل الخفيف',
    'ضلمة هادية ونجوم باينة — بس خد جاكيت، الهوا فوق ساقع',
    'نور قوي وحركة كتير، حلو للتمشية السريعة مش للقعدة',
  ];
  static const List<String> _transports = <String>['مشي', 'عجلة', 'مترو'];

  // Sample data: one figure per outing, kilometres.
  static const List<double> _thisWeek = <double>[
    1.2, 2.4, 3.1, 4.0, 4.8, 5.6, 6.9, 8.2,
  ];
  static const List<double> _lastWeek = <double>[
    1.0, 2.0, 2.8, 3.6, 4.4, 5.2, 6.4, 7.6,
  ];
  static const List<double> _weekBefore = <double>[
    0.8, 1.8, 2.5, 3.2, 4.0, 4.8, 5.9, 7.0,
  ];

  // Sample data: saved places; removing one is an island action.
  final List<({String id, String title, String detail})> _saved =
      <({String id, String title, String detail})>[
        (id: 'p1', title: 'كورنيش النيل — عند الكوبري', detail: '٢٫٤ كم مشي · اتحفظ من أسبوع'),
        (id: 'p2', title: 'مقهى الحديقة', detail: '١٫١ كم مشي · اتحفظ من شهر'),
        (id: 'p3', title: 'ساحة المكتبة', detail: '٣٫١ كم مشي · اتحفظ من شهرين'),
      ];
  final List<SukoonUndoEntryV46> _entries = <SukoonUndoEntryV46>[];
  int _entrySeq = 0;

  void _removeSaved(({String id, String title, String detail}) place) {
    _entrySeq++;
    setState(() {
      _saved.removeWhere((p) => p.id == place.id);
      _pushEntry(
        _entries,
        SukoonUndoEntryV46(
          id: 'map-$_entrySeq:${place.id}',
          title: 'حذف ${place.title} من المحفوظة',
          detail: place.detail,
          undone: false,
        ),
      );
    });
    _snack(context, 'اتشال المكان من المحفوظة — والرجوع في الجزيرة');
  }

  void _undo([Object? _]) {
    setState(() {
      final entry = _undoLast(_entries);
      if (entry == null) return;
      final placeId = entry.id.split(':').last;
      if (!_saved.any((p) => p.id == placeId)) {
        _saved.add((
          id: placeId,
          title: entry.title
              .replaceFirst('حذف ', '')
              .replaceFirst(' من المحفوظة', ''),
          detail: entry.detail,
        ));
      }
    });
  }

  void _redo([Object? _]) {
    setState(() {
      final entry = _redoLast(_entries);
      if (entry == null) return;
      _saved.removeWhere((p) => p.id == entry.id.split(':').last);
    });
  }

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.darkPalette;
    final place = _roomById(_places, _placeId);
    final placeIndex = _places.indexWhere((p) => p.id == _placeId);
    final inNow = _insideCount(_thisWeek, _distanceRange);
    final inLast = _insideCount(_lastWeek, _distanceRange);
    final inBefore = _insideCount(_weekBefore, _distanceRange);
    return _page(dark: true, <Widget>[
      // Place header: seed line, then the chosen place owns the top.
      Row(
        children: <Widget>[
          SukoonSeedMarkV26(size: 9, color: palette.seed),
          const SizedBox(width: 8),
          Text(
            'أماكن لقاء قريبة منك',
            style: SukoonTypeScaleV26.caption(palette.muted),
          ),
          const Spacer(),
          Text(
            'الليلة',
            style: SukoonTypeScaleV26.caption(palette.accent),
          ),
        ],
      ),
      const SizedBox(height: 16),
      Text(
        place.name,
        style: SukoonTypeScaleV26.display(palette.ink)
            .copyWith(fontSize: 48, height: 1.05),
      ),
      const SizedBox(height: 8),
      Text(
        _placeNotes[placeIndex < 0 ? 0 : placeIndex],
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      const SizedBox(height: 28),
      _card(
        dark: true,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'أماكن اللقاء بنورها',
              '${_ar(place.light * 100)}٪',
              '«${place.name}» — نور ${_ar(place.light * 100)}٪ ودفء '
                  '${_ar(place.warmth * 100)}٪، اختار بالعين وظبط النور',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonRoomLightMapV46(
              rooms: _places,
              selectedId: _placeId,
              onSelect: (id) => setState(() => _placeId = id),
              onRoomChanged: (id, light, warmth) => setState(() {
                _placeId = id;
                _applyRoomEdit(_places, id, light, warmth);
              }),
              dark: true,
            ),
            const SizedBox(height: 28),
            _valueHead(
              'هتوصل إزاي؟',
              _transports[_transport],
              'المشي بيحسب في مسافات الأسبوع اللي تحت',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonTripleSwitchV41(
              options: _transports,
              index: _transport,
              onChanged: (i) => setState(() => _transport = i),
              dark: true,
            ),
          ],
        ),
      ),
      _section('مسافات المشي — ثلاث أسابيع قدام بعض', dark: true),
      _card(
        dark: true,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'مدى المشوار',
              '${_arDec(_distanceRange.start)}–${_arDec(_distanceRange.end)}',
              'كيلومتر في الخروجة الواحدة — الأحدث فوق واللي قبله تحت',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonRangeCompare3V46(
              values: _distanceRange,
              periods: <SukoonPeriodDataV46>[
                SukoonPeriodDataV46(label: 'الأسبوع ده', samples: _thisWeek),
                SukoonPeriodDataV46(label: 'الأسبوع الماضي', samples: _lastWeek),
                SukoonPeriodDataV46(label: 'اللي قبله', samples: _weekBefore),
              ],
              onChanged: (v) => setState(() => _distanceRange = v),
              min: 0,
              max: 10,
              dark: true,
              formatValue: (v) => '${_arDec(v)} كم',
            ),
            _demoNote(
              'في المدى ده ${_ar(inNow)} خروجة من الأسبوع ده، '
              'و${_ar(inLast)} من الماضي، و${_ar(inBefore)} من اللي قبله '
              '(بيانات تجريبية).',
              dark: true,
            ),
          ],
        ),
      ),
      _section('أماكن محفوظة', dark: true),
      if (_saved.isEmpty)
        _card(
          dark: true,
          Text(
            'مفيش أماكن محفوظة باينة — ارجع عن الحذف من الجزيرة تحت.',
            style: SukoonTypeScaleV26.body(palette.muted),
          ),
        )
      else
        for (final saved in _saved)
          _deleteRow(
            title: saved.title,
            detail: saved.detail,
            onDelete: () => _removeSaved(saved),
            dark: true,
          ),
      const SizedBox(height: 16),
      SukoonUndoIslandV46(
        entries: _entries,
        onUndo: _undo,
        onRedo: _redo,
        dark: true,
      ),
      _demoNote(
        'شيل مكان من المحفوظة مش نهائي — الجزيرة بترجعه أو تعيد شيله.',
        dark: true,
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Gen 7 room — all four new controls live on one page, light
// first then the same four on a dark section: day-curve
// editor, range compared across three periods, direct room
// light map, and the undo island kept in sync with a visible
// actions list — add an action and the island reflects it at
// once, undo/redo flip the row in the same moment.
// ---------------------------------------------------------------------------

class V46Gen7Screen extends StatefulWidget {
  const V46Gen7Screen({super.key});
  @override
  State<V46Gen7Screen> createState() => _V46Gen7ScreenState();
}

class _V46Gen7ScreenState extends State<V46Gen7Screen> {
  // Sample data: today's curve, edited live.
  List<SukoonDayPointV46> _points = _dayCurve();
  final List<SukoonRoomLightV46> _rooms = _homeRooms();
  String _roomId = 'bedroom';
  // Sample data: weekly grocery spend in EGP, three months.
  RangeValues _spendRange = const RangeValues(700, 1400);

  // Dark section keeps its own state, so the two never fight.
  List<SukoonDayPointV46> _darkPoints = _dayCurve();
  final List<SukoonRoomLightV46> _darkRooms = _homeRooms();
  String _darkRoomId = 'living';
  RangeValues _darkSpendRange = const RangeValues(700, 1400);

  // Sample data: one figure per week, EGP of groceries.
  static const List<double> _thisMonth = <double>[
    520, 640, 720, 810, 880, 950, 1040, 1120, 1210, 1330,
    1470, 1620, 1800,
  ];
  static const List<double> _lastMonth = <double>[
    460, 560, 630, 700, 760, 830, 900, 980, 1060, 1150,
    1270, 1400, 1560,
  ];
  static const List<double> _monthBefore = <double>[
    410, 500, 575, 640, 700, 765, 830, 900, 980, 1060,
    1160, 1280, 1420,
  ];

  List<SukoonPeriodDataV46> get _periods => <SukoonPeriodDataV46>[
    SukoonPeriodDataV46(label: 'الشهر ده', samples: _thisMonth),
    SukoonPeriodDataV46(label: 'الشهر الماضي', samples: _lastMonth),
    SukoonPeriodDataV46(label: 'اللي قبله', samples: _monthBefore),
  ];

  // The actions list and the island share one entries list —
  // that is the whole sync demo: one source, two views.
  int _entrySeq = 3;
  final List<SukoonUndoEntryV46> _entries = <SukoonUndoEntryV46>[
    SukoonUndoEntryV46(
      id: 'gen7-1',
      title: 'تشغيل نور الصالة على ٧٨٪',
      detail: 'الصالة · من ساعتين',
      undone: false,
    ),
    SukoonUndoEntryV46(
      id: 'gen7-2',
      title: 'تأكيد مدى مصروف الأسبوع',
      detail: '٧٠٠–١٬٤٠٠ ج.م · من ساعة',
      undone: false,
    ),
    SukoonUndoEntryV46(
      id: 'gen7-3',
      title: 'تهدئة نور المطبخ',
      detail: 'المطبخ · من ١٠ دقائق',
      undone: false,
    ),
  ];
  final List<SukoonUndoEntryV46> _darkEntries = <SukoonUndoEntryV46>[
    SukoonUndoEntryV46(
      id: 'gen7-dark-1',
      title: 'تعتيم غرفة النوم لليل',
      detail: 'غرفة النوم · من نص ساعة',
      undone: false,
    ),
  ];

  void _undo([Object? _]) => setState(() => _undoLast(_entries));
  void _redo([Object? _]) => setState(() => _redoLast(_entries));
  void _darkUndo([Object? _]) => setState(() => _undoLast(_darkEntries));
  void _darkRedo([Object? _]) => setState(() => _redoLast(_darkEntries));

  void _addAction() {
    _entrySeq++;
    final room = _roomById(_rooms, _roomId);
    setState(() {
      _pushEntry(
        _entries,
        SukoonUndoEntryV46(
          id: 'gen7-$_entrySeq',
          title: 'إجراء جديد في «${room.name}»',
          detail:
              'نور ${_ar(room.light * 100)}٪ · حرارة ٢ ظهرًا '
              '${_arDec(_tempAt(_points, 14))}° · دلوقتي',
          undone: false,
        ),
      );
    });
    _snack(context, 'اتسجل الإجراء — والجزيرة شافته في نفس اللحظة');
  }

  /// One action row in the sync list: live rows read solid,
  /// undone rows stay visible but quiet, marked as undone.
  Widget _actionRow(SukoonUndoEntryV46 entry) {
    const palette = SukoonV28Palette.light;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: _petal(20),
          border: Border.all(color: palette.hairline),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: entry.undone ? palette.hairline : palette.accent,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    entry.title,
                    style: SukoonTypeScaleV26.title(
                      entry.undone ? palette.muted : palette.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    entry.undone ? '${entry.detail} · اترجع عنه' : entry.detail,
                    style: SukoonTypeScaleV26.caption(palette.muted),
                  ),
                ],
              ),
            ),
            if (entry.undone)
              Icon(
                Icons.undo_rounded,
                size: 18,
                color: palette.muted,
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    const darkPalette = SukoonV28Palette.darkPalette;
    final room = _roomById(_rooms, _roomId);
    final darkRoom = _roomById(_darkRooms, _darkRoomId);
    final inNow = _insideCount(_thisMonth, _spendRange);
    final inLast = _insideCount(_lastMonth, _spendRange);
    final inBefore = _insideCount(_monthBefore, _spendRange);
    return _page(<Widget>[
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
                    'الجيل السابع كله',
                    style: SukoonTypeScaleV26.headline(palette.ink),
                  ),
                  Text(
                    'أربعة عناصر حية، فاتح وبعده داكن',
                    style: SukoonTypeScaleV26.caption(palette.muted),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '46',
            style: SukoonTypeScaleV26.display(palette.ink)
                .copyWith(fontSize: 92, height: 0.95),
          ),
        ],
      ),
      const SizedBox(height: 28),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'محرّر منحنى اليوم',
              '${_arDec(_tempAt(_points, 14))}°',
              'حرارة ٢ ظهرًا — اسحب أي نقطة، من ${_arDec(_curveMin(_points))}° '
                  'لأعلى ${_arDec(_curveMax(_points))}° على مدار اليوم',
            ),
            const SizedBox(height: 12),
            SukoonDayCurveEditorV46(
              points: _points,
              currentHour: 14,
              onChanged: (pts) => setState(() => _points = pts),
            ),
            const SizedBox(height: 28),
            _valueHead(
              'خريطة نور الغرف',
              '${_ar(room.light * 100)}٪',
              '«${room.name}» — نور ${_ar(room.light * 100)}٪ ودفء '
                  '${_ar(room.warmth * 100)}٪، عدّلهم من الخريطة نفسها',
            ),
            const SizedBox(height: 12),
            SukoonRoomLightMapV46(
              rooms: _rooms,
              selectedId: _roomId,
              onSelect: (id) => setState(() => _roomId = id),
              onRoomChanged: (id, light, warmth) => setState(() {
                _roomId = id;
                _applyRoomEdit(_rooms, id, light, warmth);
              }),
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
              'مدى بيقارن ثلاث فترات',
              '${_ar(_spendRange.start)}–${_ar(_spendRange.end)}',
              'مصروف بقالة الأسبوع بالجنيه — الشهر ده والماضي واللي قبله',
            ),
            const SizedBox(height: 12),
            SukoonRangeCompare3V46(
              values: _spendRange,
              periods: _periods,
              onChanged: (v) => setState(() => _spendRange = v),
              min: 300,
              max: 2000,
              formatValue: (v) => '${_ar(v)} ج.م',
            ),
            _demoNote(
              'في المدى ده ${_ar(inNow)} أسبوع من الشهر ده، '
              'و${_ar(inLast)} من الماضي، و${_ar(inBefore)} من اللي قبله '
              '(بيانات تجريبية).',
            ),
          ],
        ),
      ),
      _section('جزيرة الرجوع — متزامنة مع الإجراءات'),
      _valueHead(
        'إجراءاتك',
        _ar(_liveCount(_entries)),
        'إجراء لسه شغال من ${_ar(_entries.length)} — زوّد واحد وشوف الجزيرة',
      ),
      const SizedBox(height: 16),
      for (final entry in _entries) _actionRow(entry),
      const SizedBox(height: 6),
      SukoonTactileButtonV40(
        label: 'إجراء جديد',
        icon: Icons.add_rounded,
        onPressed: _addAction,
      ),
      const SizedBox(height: 16),
      SukoonUndoIslandV46(
        entries: _entries,
        onUndo: _undo,
        onRedo: _redo,
      ),
      _demoNote(
        'القايمة والجزيرة بيقروا من نفس الإجراءات — الرجوع والإعادة '
        'بيبانوا في الاتنين في نفس اللحظة.',
      ),
      // Dark section: the same four controls on a dark surface,
      // with their own state so nothing fights the light half.
      _section('الجيل السابع ليلًا'),
      Container(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
        decoration: BoxDecoration(
          color: darkPalette.background,
          borderRadius: _petal(30),
          border: Border.all(color: darkPalette.hairline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'محرّر منحنى اليوم ليلًا',
              '${_arDec(_tempAt(_darkPoints, 14))}°',
              'حرارة ٢ ظهرًا على سطح داكن — اسحب النقاط زي ما هي',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonDayCurveEditorV46(
              points: _darkPoints,
              currentHour: 14,
              onChanged: (pts) => setState(() => _darkPoints = pts),
              dark: true,
            ),
            const SizedBox(height: 28),
            _valueHead(
              'خريطة نور الغرف ليلًا',
              '${_ar(darkRoom.light * 100)}٪',
              '«${darkRoom.name}» — نور ${_ar(darkRoom.light * 100)}٪ ودفء '
                  '${_ar(darkRoom.warmth * 100)}٪',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonRoomLightMapV46(
              rooms: _darkRooms,
              selectedId: _darkRoomId,
              onSelect: (id) => setState(() => _darkRoomId = id),
              onRoomChanged: (id, light, warmth) => setState(() {
                _darkRoomId = id;
                _applyRoomEdit(_darkRooms, id, light, warmth);
              }),
              dark: true,
            ),
            const SizedBox(height: 28),
            _valueHead(
              'مدى ثلاث فترات ليلًا',
              '${_ar(_darkSpendRange.start)}–${_ar(_darkSpendRange.end)}',
              'مصروف بقالة الأسبوع بالجنيه — نفس الثلاث شهور، سطح داكن',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonRangeCompare3V46(
              values: _darkSpendRange,
              periods: _periods,
              onChanged: (v) => setState(() => _darkSpendRange = v),
              min: 300,
              max: 2000,
              dark: true,
              formatValue: (v) => '${_ar(v)} ج.م',
            ),
            const SizedBox(height: 24),
            _valueHead(
              'جزيرة الرجوع ليلًا',
              _ar(_liveCount(_darkEntries)),
              'إجراء لسه شغال — ارجع عنه وأعده من الجزيرة',
              dark: true,
            ),
            const SizedBox(height: 16),
            SukoonUndoIslandV46(
              entries: _darkEntries,
              onUndo: _darkUndo,
              onRedo: _darkRedo,
              dark: true,
            ),
            _demoNote(
              'أرقام القسم الداكن نفس البيانات التجريبية اللي فوق.',
              dark: true,
            ),
          ],
        ),
      ),
    ]);
  }
}
