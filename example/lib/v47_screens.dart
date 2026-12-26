import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v47 demo — controls generation 8. The day curve
// now carries a scene per point, so a schedule reads as
// sleep/morning/work/evening and not just degrees; a range
// compares four periods at once; the room map sets light,
// warmth, sound and temperature per room in place; and the
// undo island keeps a mini history you can swipe back
// through, one action at a time. Solid calm surfaces,
// functional glass only for the island/dock, one sage accent,
// gold seed micro, no glow, no gradient, no emoji icons.
// Headers vary per screen on purpose (island + numeral-first
// split / moisture numeral / pet name hall / dark hours
// baseline / audit count) — no repeated eyebrow stamp, and
// the controls are the content, never a text ledger. Arabic
// RTL, realistic copy, sample data declared in place beside
// each control it feeds, counts derived from those lists.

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

/// The day as scenes: each point knows what the house is
/// doing at that hour, not only how warm it is. Sample data:
/// a Cairo winter day — sleep, morning, work, evening.
List<SukoonScenePointV47> _dayScenes() => <SukoonScenePointV47>[
  SukoonScenePointV47(hour: 0, temp: 16.0, scene: 'نوم'),
  SukoonScenePointV47(hour: 3, temp: 16.5, scene: 'نوم'),
  SukoonScenePointV47(hour: 6, temp: 17.5, scene: 'صباح'),
  SukoonScenePointV47(hour: 9, temp: 19.5, scene: 'عمل'),
  SukoonScenePointV47(hour: 12, temp: 24.0, scene: 'عمل'),
  SukoonScenePointV47(hour: 15, temp: 25.5, scene: 'عمل'),
  SukoonScenePointV47(hour: 18, temp: 21.0, scene: 'سهرة'),
  SukoonScenePointV47(hour: 21, temp: 17.5, scene: 'سهرة'),
];

/// The point nearest [hour] — read off the edited curve
/// itself, never invented beside it.
SukoonScenePointV47 _pointAt(List<SukoonScenePointV47> points, int hour) {
  var best = points.first;
  for (final p in points) {
    if ((p.hour - hour).abs() < (best.hour - hour).abs()) best = p;
  }
  return best;
}

double _curveMax(List<SukoonScenePointV47> points) =>
    points.map((p) => p.temp).reduce((a, b) => a > b ? a : b);

double _curveMin(List<SukoonScenePointV47> points) =>
    points.map((p) => p.temp).reduce((a, b) => a < b ? a : b);

/// How many hours of the day sit in [scene], counted from
/// the declared points (each point stands for its stretch
/// until the next one, wrapping past midnight).
int _sceneHours(List<SukoonScenePointV47> points, String scene) {
  final sorted = <SukoonScenePointV47>[...points]
    ..sort((a, b) => a.hour.compareTo(b.hour));
  var hours = 0;
  for (var i = 0; i < sorted.length; i++) {
    final next = sorted[(i + 1) % sorted.length].hour;
    final span = (next - sorted[i].hour + 24) % 24;
    if (sorted[i].scene == scene) hours += span == 0 ? 24 : span;
  }
  return hours;
}

/// Rooms of the flat, each with its own climate. Sample
/// data: light/warmth/sound run ٠–١, temp ١٦–٣٠.
List<SukoonRoomClimateV47> _homeRooms() => <SukoonRoomClimateV47>[
  SukoonRoomClimateV47(
    id: 'living',
    name: 'الصالة',
    light: 0.78,
    warmth: 0.52,
    sound: 0.34,
    temp: 23.0,
  ),
  SukoonRoomClimateV47(
    id: 'kitchen',
    name: 'المطبخ',
    light: 0.92,
    warmth: 0.38,
    sound: 0.48,
    temp: 24.5,
  ),
  SukoonRoomClimateV47(
    id: 'bedroom',
    name: 'غرفة النوم',
    light: 0.26,
    warmth: 0.84,
    sound: 0.08,
    temp: 20.0,
  ),
  SukoonRoomClimateV47(
    id: 'office',
    name: 'المكتب',
    light: 0.86,
    warmth: 0.3,
    sound: 0.18,
    temp: 22.0,
  ),
  SukoonRoomClimateV47(
    id: 'kids',
    name: 'غرفة الأولاد',
    light: 0.54,
    warmth: 0.66,
    sound: 0.42,
    temp: 23.5,
  ),
];

SukoonRoomClimateV47 _roomById(List<SukoonRoomClimateV47> rooms, String id) {
  for (final room in rooms) {
    if (room.id == id) return room;
  }
  return rooms.first;
}

/// Applies a direct climate edit from the map in place.
void _applyRoomEdit(
  List<SukoonRoomClimateV47> rooms,
  String id,
  SukoonRoomClimateV47 room,
) {
  final i = rooms.indexWhere((r) => r.id == id);
  if (i >= 0) rooms[i] = room;
}

/// How many sample values fall inside [values] — counted
/// from the declared sample list itself, never invented.
int _insideCount(List<double> sample, RangeValues values) =>
    sample.where((v) => v >= values.start && v <= values.end).length;

// Undo island history bookkeeping. The island reports the
// entry it swiped/tapped; undo marks that entry undone and
// redo brings it back, so the mini history and any list
// beside it stay one source of truth. Adding a fresh action
// clears the undone tail, like every real undo stack.

/// Marks [id] undone; returns the entry, or null.
SukoonUndoEntryV47? _undoById(List<SukoonUndoEntryV47> entries, String id) {
  final i = entries.indexWhere((e) => e.id == id);
  if (i < 0 || entries[i].undone) return null;
  entries[i] = entries[i].copyWith(undone: true);
  return entries[i];
}

/// Marks [id] live again; returns the entry, or null.
SukoonUndoEntryV47? _redoById(List<SukoonUndoEntryV47> entries, String id) {
  final i = entries.indexWhere((e) => e.id == id);
  if (i < 0 || !entries[i].undone) return null;
  entries[i] = entries[i].copyWith(undone: false);
  return entries[i];
}

/// Appends a fresh action, clearing any redo tail first.
void _pushEntry(List<SukoonUndoEntryV47> entries, SukoonUndoEntryV47 entry) {
  entries.removeWhere((e) => e.undone);
  entries.add(entry);
}

int _liveCount(List<SukoonUndoEntryV47> entries) =>
    entries.where((e) => !e.undone).length;

/// One action row beside the island: live rows read solid,
/// undone rows stay visible, quiet and struck through.
Widget _actionRow(SukoonUndoEntryV47 entry, {bool dark = false}) {
  final palette = SukoonV28Palette.of(dark);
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
            child: Text(
              entry.title,
              style:
                  SukoonTypeScaleV26.title(
                    entry.undone ? palette.muted : palette.ink,
                  ).copyWith(
                    decoration: entry.undone
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
            ),
          ),
          if (entry.undone) ...<Widget>[
            const SizedBox(width: 8),
            Text('اترجع عنه', style: SukoonTypeScaleV26.caption(palette.muted)),
          ],
        ],
      ),
    ),
  );
}

/// One deletable row: title, detail, and a real ٤٨-tall
/// delete button. Deleting lands in the undo island.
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
// Hub — seed island header, numeral-first split (the 47 owns
// the start side this time), day-scene curve hero, undo
// island history demo with a live add-action button, nav
// cards to the gen8 screens and back to v46.
// ---------------------------------------------------------------------------

class V47HubScreen extends StatefulWidget {
  const V47HubScreen({super.key, this.onOpenV46, this.extraTiles = const []});
  final VoidCallback? onOpenV46;
  final List<Widget> extraTiles;
  @override
  State<V47HubScreen> createState() => _V47HubScreenState();
}

class _V47HubScreenState extends State<V47HubScreen> {
  bool _islandOpen = false;
  // Sample data: today's scenes, edited live in the hero.
  List<SukoonScenePointV47> _points = _dayScenes();
  bool _sceneAuto = true;

  // Sample data: actions already taken today; the island
  // below is their mini history, swipe to step back.
  int _entrySeq = 3;
  final List<SukoonUndoEntryV47> _entries = <SukoonUndoEntryV47>[
    SukoonUndoEntryV47(id: 'hub-1', title: 'تشغيل نور الصالة على ٧٨٪'),
    SukoonUndoEntryV47(id: 'hub-2', title: 'تأكيد مشهد «عمل» لحد ٦ مساءً'),
    SukoonUndoEntryV47(id: 'hub-3', title: 'تهدئة صوت غرفة النوم'),
  ];

  void _addAction() {
    _entrySeq++;
    final now = _pointAt(_points, 14);
    setState(() {
      _pushEntry(
        _entries,
        SukoonUndoEntryV47(
          id: 'hub-$_entrySeq',
          title: 'تثبيت مشهد «${now.scene}» على ${_arDec(now.temp)}° — دلوقتي',
        ),
      );
    });
    _snack(context, 'اتسجل الإجراء — واسحب في الجزيرة عشان ترجع عنه');
  }

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    final now = _pointAt(_points, 14);
    return _page(<Widget>[
      // The island is the header: tap it and the seed opens.
      SukoonSeedIslandV41(
        expanded: _islandOpen,
        title: 'اليوم بقى مشاهد',
        subtitle: _islandOpen
            ? 'دلوقتي مشهد «${now.scene}» على ${_arDec(now.temp)}° — '
                  'النوم ${_ar(_sceneHours(_points, 'نوم'))} ساعات '
                  'والسهرة ${_ar(_sceneHours(_points, 'سهرة'))} ساعات'
            : 'اضغط عشان تشوف مشاهد اليوم وسجل الرجوع',
        value: '${_arDec(now.temp)}°',
        icon: Icons.home_rounded,
        onTap: () => setState(() => _islandOpen = !_islandOpen),
      ),
      const SizedBox(height: 28),
      // Numeral-first split: the 47 leads, words follow it.
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            '47',
            style: SukoonTypeScaleV26.display(palette.accent)
                .copyWith(fontSize: 76, height: 1),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'كل ساعة\nلها مشهدها',
                  style: SukoonTypeScaleV26.headline(palette.ink),
                ),
                const SizedBox(height: 10),
                Text(
                  'الجيل الثامن: منحنى يوم بمشاهد، ومدى بيقارن أربع فترات، وخريطة مناخ لكل غرفة، وجزيرة رجوع بتسحب فيها على السجل.',
                  style: SukoonTypeScaleV26.body(palette.muted),
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 28),
      // Day-scene curve hero: the control IS the hero.
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'منحنى مشاهد اليوم',
              '${_arDec(now.temp)}°',
              'دلوقتي ٢ ظهرًا في مشهد «${now.scene}» — اسحب أي نقطة '
                  'وغيّر حرارتها ومشهدها، من ${_arDec(_curveMin(_points))}° '
                  'لأعلى ${_arDec(_curveMax(_points))}°',
            ),
            const SizedBox(height: 12),
            SukoonDaySceneCurveV47(
              points: _points,
              currentHour: 14,
              onChanged: (pts) => setState(() => _points = pts),
            ),
            _demoNote(
              'مشاهد اليوم وحرارته بيانات تجريبية ليوم شتا في القاهرة.',
            ),
            const SizedBox(height: 20),
            SukoonSeedToggleV40(
              value: _sceneAuto,
              onChanged: (v) => setState(() => _sceneAuto = v),
              label: 'تبديل المشاهد تلقائيًا',
              note: 'البيت بينتقل من مشهد للتاني على المنحنى لوحده',
            ),
          ],
        ),
      ),
      _section('جزيرة الرجوع — اسحب على السجل'),
      _valueHead(
        'إجراءات النهاردة',
        _ar(_liveCount(_entries)),
        'إجراء لسه شغال من ${_ar(_entries.length)} — زوّد واحد '
            'وارجع عنه من الجزيرة',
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
      SukoonUndoIslandHistoryV47(
        entries: _entries,
        onUndo: (id) => setState(() => _undoById(_entries, id)),
        onRedo: (id) => setState(() => _redoById(_entries, id)),
      ),
      _demoNote(
        'السجل الصغير جوه الجزيرة بيوريك اللي اترجع عنه مشطوب — '
        'اسحب خطوة خطوة أو اضغط، والقايمة فوق بتتحدث في نفس اللحظة.',
      ),
      _section('شاشات الجيل الثامن'),
      _navCard(
        context,
        icon: Icons.local_florist_rounded,
        label: 'حدائق البلكونة',
        note: 'جدول ري بمشاهد اليوم ورطوبة تربة أربع أسابيع قدام بعض',
        onTap: () => _push(context, 'حدائق البلكونة', const V47GardensScreen()),
      ),
      _navCard(
        context,
        icon: Icons.pets_rounded,
        label: 'حيوانات أليفة',
        note: 'مناخ غرف القطط على الخريطة وسجل أكل بيرجع من الجزيرة',
        onTap: () => _push(context, 'حيوانات أليفة', const V47PetsScreen()),
      ),
      _navCard(
        context,
        icon: Icons.volunteer_activism_rounded,
        label: 'تطوع بالليل',
        note: 'ساعات أربع شهور ومشاهد وردية على سطح داكن',
        onTap: () => _push(
          context,
          'تطوع بالليل',
          const V47VolunteerDarkScreen(),
          dark: true,
        ),
      ),
      _navCard(
        context,
        icon: Icons.dashboard_customize_rounded,
        label: 'كل عناصر الجيل الثامن',
        note: 'الأربعة كلهم حيين، فاتح وداكن، والرجوع متزامن مع الإجراءات',
        onTap: () =>
            _push(context, 'كل عناصر الجيل الثامن', const V47Gen8Screen()),
      ),
      if (widget.onOpenV46 != null)
        _navCard(
          context,
          icon: Icons.history_rounded,
          label: 'مركز v46 — الجيل السابع',
          note: 'محرّر منحنى اليوم ومدى ثلاث فترات وخريطة نور وجزيرة رجوع',
          onTap: widget.onOpenV46!,
        ),
      ...widget.extraTiles,
    ]);
  }
}

// ---------------------------------------------------------------------------
// Gardens — moisture numeral header, watering day as scenes
// (dawn watering / morning shade / noon sun / evening
// watering), soil moisture compared across four weeks at
// once, and watering tasks whose removal lives in the undo
// island history. Sample data declared in place.
// ---------------------------------------------------------------------------

class V47GardensScreen extends StatefulWidget {
  const V47GardensScreen({super.key});
  @override
  State<V47GardensScreen> createState() => _V47GardensScreenState();
}

class _V47GardensScreenState extends State<V47GardensScreen> {
  // Sample data: soil temperature across the balcony day,
  // each stretch named by what the plants need then.
  List<SukoonScenePointV47> _points = <SukoonScenePointV47>[
    SukoonScenePointV47(hour: 0, temp: 16.0, scene: 'راحة'),
    SukoonScenePointV47(hour: 5, temp: 16.5, scene: 'ري فجر'),
    SukoonScenePointV47(hour: 8, temp: 18.0, scene: 'ظل صباح'),
    SukoonScenePointV47(hour: 12, temp: 27.0, scene: 'شمس ظهر'),
    SukoonScenePointV47(hour: 15, temp: 29.0, scene: 'شمس ظهر'),
    SukoonScenePointV47(hour: 18, temp: 22.0, scene: 'ري مسا'),
    SukoonScenePointV47(hour: 21, temp: 17.0, scene: 'راحة'),
  ];
  static const List<String> _gardenScenes = <String>[
    'راحة',
    'ري فجر',
    'ظل صباح',
    'شمس ظهر',
    'ري مسا',
  ];

  // Sample data: soil moisture range the gardener aims for.
  RangeValues _moistureRange = const RangeValues(40, 65);
  bool _dripAuto = true;

  // Sample data: one figure per day, soil moisture percent.
  static const List<double> _thisWeek = <double>[
    38,
    44,
    52,
    47,
    58,
    63,
    55,
    49,
    60,
    68,
    57,
    46,
    54,
    62,
  ];
  static const List<double> _lastWeek = <double>[
    34,
    40,
    48,
    43,
    54,
    59,
    51,
    45,
    56,
    64,
    53,
    42,
    50,
    58,
  ];
  static const List<double> _twoWeeksAgo = <double>[
    30,
    36,
    44,
    39,
    50,
    55,
    47,
    41,
    52,
    60,
    49,
    38,
    46,
    54,
  ];
  static const List<double> _threeWeeksAgo = <double>[
    26,
    32,
    40,
    35,
    46,
    51,
    43,
    37,
    48,
    56,
    45,
    34,
    42,
    50,
  ];

  // Sample data: watering tasks; removing one is an island action.
  final List<({String id, String title, String detail})> _tasks =
      <({String id, String title, String detail})>[
        (
          id: 'g1',
          title: 'ري الريحان والفل',
          detail: 'ري فجر · ٦ الصبح · لتر ونص',
        ),
        (id: 'g2', title: 'تسميد الطماطم', detail: 'ظل صباح · مرة كل أسبوعين'),
        (id: 'g3', title: 'رش النعناع بالميا', detail: 'ري مسا · ٦ ونص المغرب'),
      ];
  final List<SukoonUndoEntryV47> _entries = <SukoonUndoEntryV47>[];
  int _entrySeq = 0;

  void _removeTask(({String id, String title, String detail}) task) {
    _entrySeq++;
    setState(() {
      _tasks.removeWhere((t) => t.id == task.id);
      _pushEntry(
        _entries,
        SukoonUndoEntryV47(
          id: 'garden-$_entrySeq:${task.id}',
          title: 'حذف مهمة «${task.title}»',
        ),
      );
    });
    _snack(context, 'اتحذفت المهمة — والرجوع في الجزيرة تحت');
  }

  void _undo(String id) {
    setState(() {
      final entry = _undoById(_entries, id);
      if (entry == null) return;
      final taskId = entry.id.split(':').last;
      if (!_tasks.any((t) => t.id == taskId)) {
        _tasks.add((
          id: taskId,
          title: entry.title
              .replaceFirst('حذف مهمة «', '')
              .replaceFirst('»', ''),
          detail: 'رجعت من سجل الجزيرة',
        ));
      }
    });
  }

  void _redo(String id) {
    setState(() {
      final entry = _redoById(_entries, id);
      if (entry == null) return;
      _tasks.removeWhere((t) => t.id == entry.id.split(':').last);
    });
  }

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    final now = _pointAt(_points, 14);
    final inNow = _insideCount(_thisWeek, _moistureRange);
    final inLast = _insideCount(_lastWeek, _moistureRange);
    final inTwo = _insideCount(_twoWeeksAgo, _moistureRange);
    final inThree = _insideCount(_threeWeeksAgo, _moistureRange);
    return _page(<Widget>[
      // Moisture numeral header: today's soil owns the top.
      Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          Text(
            '${_ar(_thisWeek.last)}٪',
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
                    'رطوبة التربة النهاردة',
                    style: SukoonTypeScaleV26.headline(palette.ink),
                  ),
                  Text(
                    'البلكونة الشرقية — دلوقتي مشهد «${now.scene}» '
                    'وحرارة التربة ${_arDec(now.temp)}°',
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
              'جدول ري اليوم بمشاهده',
              now.scene,
              'اسحب النقاط وبدّل المشاهد — الري الفجر والمسا، '
                  'والشمس للظهر بس',
            ),
            const SizedBox(height: 12),
            SukoonDaySceneCurveV47(
              points: _points,
              currentHour: 14,
              scenes: _gardenScenes,
              onChanged: (pts) => setState(() => _points = pts),
            ),
            _demoNote(
              'مشهد «ري فجر» واخد ${_ar(_sceneHours(_points, 'ري فجر'))} '
              'ساعات و«شمس ظهر» ${_ar(_sceneHours(_points, 'شمس ظهر'))} '
              'ساعات من اليوم (بيانات تجريبية).',
            ),
            const SizedBox(height: 20),
            SukoonSeedToggleV40(
              value: _dripAuto,
              onChanged: (v) => setState(() => _dripAuto = v),
              label: 'الري بالتنقيط التلقائي',
              note: 'بيشتغل في مشهدي الري بس، وبيقف لو الرطوبة عدّت ٦٥٪',
            ),
          ],
        ),
      ),
      _section('رطوبة التربة — أربع أسابيع قدام بعض'),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'مدى الرطوبة المريح',
              '${_ar(_moistureRange.start)}–${_ar(_moistureRange.end)}٪',
              'نسبة رطوبة التربة في اليوم — أربع صفوف، الأحدث فوق',
            ),
            const SizedBox(height: 12),
            SukoonRangeCompare4V47(
              values: _moistureRange,
              periods: <SukoonPeriodDataV47>[
                SukoonPeriodDataV47(label: 'الأسبوع ده', samples: _thisWeek),
                SukoonPeriodDataV47(
                  label: 'الأسبوع الماضي',
                  samples: _lastWeek,
                ),
                SukoonPeriodDataV47(label: 'من أسبوعين', samples: _twoWeeksAgo),
                SukoonPeriodDataV47(
                  label: 'من ثلاث أسابيع',
                  samples: _threeWeeksAgo,
                ),
              ],
              onChanged: (v) => setState(() => _moistureRange = v),
              min: 10,
              max: 90,
              unitLabel: '٪',
            ),
            _demoNote(
              'في المدى ده ${_ar(inNow)} يوم من الأسبوع ده، '
              'و${_ar(inLast)} من الماضي، و${_ar(inTwo)} من أسبوعين، '
              'و${_ar(inThree)} من ثلاث أسابيع (بيانات تجريبية).',
            ),
          ],
        ),
      ),
      _section('مهام الري والتسميد'),
      if (_tasks.isEmpty)
        _card(
          Text(
            'مفيش مهام باينة — ارجع عن الحذف من الجزيرة تحت وهترجع.',
            style: SukoonTypeScaleV26.body(palette.muted),
          ),
        )
      else
        for (final task in _tasks)
          _deleteRow(
            title: task.title,
            detail: task.detail,
            onDelete: () => _removeTask(task),
          ),
      const SizedBox(height: 16),
      SukoonUndoIslandHistoryV47(
        entries: _entries,
        onUndo: _undo,
        onRedo: _redo,
      ),
      _demoNote('حذف مهمة ري مش نهائي — اسحب في سجل الجزيرة وارجع عنها.'),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Pets — pet-name hall header, each pet room's climate set
// directly on the map (light, warmth, sound, temperature),
// and a feeding log whose entries live in the undo island
// history. Sample data declared in place.
// ---------------------------------------------------------------------------

class V47PetsScreen extends StatefulWidget {
  const V47PetsScreen({super.key});
  @override
  State<V47PetsScreen> createState() => _V47PetsScreenState();
}

class _V47PetsScreenState extends State<V47PetsScreen> {
  // Sample data: the cats' rooms and how each one feels.
  final List<SukoonRoomClimateV47> _rooms = <SukoonRoomClimateV47>[
    SukoonRoomClimateV47(
      id: 'cat-corner',
      name: 'ركن القطط',
      light: 0.58,
      warmth: 0.78,
      sound: 0.14,
      temp: 24.0,
    ),
    SukoonRoomClimateV47(
      id: 'balcony',
      name: 'البلكونة',
      light: 0.9,
      warmth: 0.44,
      sound: 0.38,
      temp: 21.5,
    ),
    SukoonRoomClimateV47(
      id: 'sleep-nook',
      name: 'مخبأ النوم',
      light: 0.18,
      warmth: 0.9,
      sound: 0.05,
      temp: 23.0,
    ),
    SukoonRoomClimateV47(
      id: 'play-room',
      name: 'غرفة اللعب',
      light: 0.72,
      warmth: 0.56,
      sound: 0.46,
      temp: 22.5,
    ),
  ];
  String _roomId = 'cat-corner';
  bool _quietNight = true;

  // Sample data: today's feeding log; each meal is an
  // island action you can step back through.
  int _entrySeq = 3;
  final List<SukoonUndoEntryV47> _entries = <SukoonUndoEntryV47>[
    SukoonUndoEntryV47(id: 'feed-1', title: 'فطار «مشمش» — ٦٠ جرام دراي فود'),
    SukoonUndoEntryV47(id: 'feed-2', title: 'ميا جديدة في ركن القطط'),
    SukoonUndoEntryV47(id: 'feed-3', title: 'وجبة خفيفة «لولو» — تونة'),
  ];

  static const List<String> _meals = <String>[
    'عشا «مشمش» — ٥٠ جرام ويت فود',
    'مكافأة «لولو» بعد اللعب',
    'تغيير رمل الليتر بوكس',
    'تمشيط «مشمش» عشر دقائق',
  ];

  void _addMeal() {
    _entrySeq++;
    final meal = _meals[(_entrySeq - 4) % _meals.length];
    setState(() {
      _pushEntry(
        _entries,
        SukoonUndoEntryV47(id: 'feed-$_entrySeq', title: meal),
      );
    });
    _snack(context, 'اتسجلت في سجل الأكل — والرجوع في الجزيرة تحت');
  }

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    final room = _roomById(_rooms, _roomId);
    return _page(<Widget>[
      // Pet-name hall: the cats own the header, seed line above.
      Row(
        children: <Widget>[
          SukoonSeedMarkV26(size: 9, color: palette.seed),
          const SizedBox(width: 8),
          Text(
            'حيوانات أليفة في البيت',
            style: SukoonTypeScaleV26.caption(palette.muted),
          ),
          const Spacer(),
          Text(
            '${_ar(_rooms.length)} غرف',
            style: SukoonTypeScaleV26.caption(palette.accent),
          ),
        ],
      ),
      const SizedBox(height: 16),
      Text(
        'مشمش ولولو',
        style: SukoonTypeScaleV26.display(palette.ink)
            .copyWith(fontSize: 48, height: 1.05),
      ),
      const SizedBox(height: 8),
      Text(
        'قطتين بلدي بيحبوا الشمس الصبح والهدوء بالليل — '
        'دلوقتي في «${room.name}» على ${_arDec(room.temp)}°.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      const SizedBox(height: 28),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'مناخ غرف القطط',
              '${_arDec(room.temp)}°',
              '«${room.name}» — نور ${_ar(room.light * 100)}٪، '
                  'دفء ${_ar(room.warmth * 100)}٪، '
                  'صوت ${_ar(room.sound * 100)}٪، عدّلهم من الخريطة',
            ),
            const SizedBox(height: 12),
            SukoonRoomClimateMapV47(
              rooms: _rooms,
              selectedId: _roomId,
              onSelect: (id) => setState(() => _roomId = id),
              onRoomChanged: (id, edited) => setState(() {
                _roomId = id;
                _applyRoomEdit(_rooms, id, edited);
              }),
            ),
            _demoNote(
              'مناخ الغرف بيانات تجريبية — الصوت الأقل يعني هدوء أكتر.',
            ),
            const SizedBox(height: 20),
            SukoonSeedToggleV40(
              value: _quietNight,
              onChanged: (v) => setState(() => _quietNight = v),
              label: 'هدوء الليل في مخبأ النوم',
              note: 'النور والصوت بيهدوا لوحدهم بعد ١٠ بالليل',
            ),
          ],
        ),
      ),
      _section('سجل الأكل والرعاية النهاردة'),
      _valueHead(
        'وجبات وإجراءات',
        _ar(_liveCount(_entries)),
        'لسه محسوبة من ${_ar(_entries.length)} — غلطت في تسجيلة؟ '
            'ارجع عنها من الجزيرة',
      ),
      const SizedBox(height: 16),
      for (final entry in _entries) _actionRow(entry),
      const SizedBox(height: 6),
      SukoonTactileButtonV40(
        label: 'تسجيل وجبة أو رعاية',
        icon: Icons.pets_rounded,
        onPressed: _addMeal,
      ),
      const SizedBox(height: 16),
      SukoonUndoIslandHistoryV47(
        entries: _entries,
        onUndo: (id) => setState(() => _undoById(_entries, id)),
        onRedo: (id) => setState(() => _redoById(_entries, id)),
      ),
      _demoNote(
        'السجل الصغير في الجزيرة بيوريك الوجبات اللي اترجع عنها مشطوبة.',
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Volunteer — dark room. Hours baseline header, volunteer
// hours compared across four months at once, the shift day
// as scenes (rest / prep / shift / wrap-up), and shift
// tasks living in the undo island history. Sample data
// declared in place.
// ---------------------------------------------------------------------------

class V47VolunteerDarkScreen extends StatefulWidget {
  const V47VolunteerDarkScreen({super.key});
  @override
  State<V47VolunteerDarkScreen> createState() => _V47VolunteerDarkScreenState();
}

class _V47VolunteerDarkScreenState extends State<V47VolunteerDarkScreen> {
  // Sample data: volunteer hours range aimed for each week.
  RangeValues _hoursRange = const RangeValues(4, 10);

  // Sample data: one figure per week, volunteer hours.
  static const List<double> _thisMonth = <double>[3, 5, 6, 8, 7, 9, 10, 12];
  static const List<double> _lastMonth = <double>[2, 4, 5, 7, 6, 8, 9, 10];
  static const List<double> _twoMonthsAgo = <double>[2, 3, 5, 6, 5, 7, 8, 9];
  static const List<double> _threeMonthsAgo = <double>[1, 3, 4, 5, 4, 6, 7, 8];

  // Sample data: the shift day as scenes, hall temperature
  // following along.
  List<SukoonScenePointV47> _points = <SukoonScenePointV47>[
    SukoonScenePointV47(hour: 0, temp: 17.0, scene: 'راحة'),
    SukoonScenePointV47(hour: 7, temp: 18.5, scene: 'تحضير'),
    SukoonScenePointV47(hour: 10, temp: 21.0, scene: 'وردية'),
    SukoonScenePointV47(hour: 14, temp: 23.0, scene: 'وردية'),
    SukoonScenePointV47(hour: 18, temp: 21.5, scene: 'وردية'),
    SukoonScenePointV47(hour: 20, temp: 19.5, scene: 'ختام'),
    SukoonScenePointV47(hour: 22, temp: 18.0, scene: 'راحة'),
  ];
  static const List<String> _shiftScenes = <String>[
    'راحة',
    'تحضير',
    'وردية',
    'ختام',
  ];

  // Sample data: tonight's shift tasks; removing one is an
  // island action.
  final List<({String id, String title, String detail})> _tasks =
      <({String id, String title, String detail})>[
        (
          id: 't1',
          title: 'استقبال الأسر عند الباب',
          detail: 'وردية ٦–٨ مساءً · القاعة الكبيرة',
        ),
        (
          id: 't2',
          title: 'فرز التبرعات الغذائية',
          detail: 'وردية ٨–٩ مساءً · المخزن',
        ),
        (id: 't3', title: 'تسليم الكشوف للمشرف', detail: 'ختام · ٩ ونص بالليل'),
      ];
  final List<SukoonUndoEntryV47> _entries = <SukoonUndoEntryV47>[];
  int _entrySeq = 0;

  void _removeTask(({String id, String title, String detail}) task) {
    _entrySeq++;
    setState(() {
      _tasks.removeWhere((t) => t.id == task.id);
      _pushEntry(
        _entries,
        SukoonUndoEntryV47(
          id: 'vol-$_entrySeq:${task.id}',
          title: 'حذف مهمة «${task.title}»',
        ),
      );
    });
    _snack(context, 'اتحذفت المهمة — والرجوع في الجزيرة تحت');
  }

  void _undo(String id) {
    setState(() {
      final entry = _undoById(_entries, id);
      if (entry == null) return;
      final taskId = entry.id.split(':').last;
      if (!_tasks.any((t) => t.id == taskId)) {
        _tasks.add((
          id: taskId,
          title: entry.title
              .replaceFirst('حذف مهمة «', '')
              .replaceFirst('»', ''),
          detail: 'رجعت من سجل الجزيرة',
        ));
      }
    });
  }

  void _redo(String id) {
    setState(() {
      final entry = _redoById(_entries, id);
      if (entry == null) return;
      _tasks.removeWhere((t) => t.id == entry.id.split(':').last);
    });
  }

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.darkPalette;
    final now = _pointAt(_points, 19);
    final monthTotal = _thisMonth.reduce((a, b) => a + b);
    final inNow = _insideCount(_thisMonth, _hoursRange);
    final inLast = _insideCount(_lastMonth, _hoursRange);
    final inTwo = _insideCount(_twoMonthsAgo, _hoursRange);
    final inThree = _insideCount(_threeMonthsAgo, _hoursRange);
    return _page(dark: true, <Widget>[
      // Hours baseline header: words start, the total sits
      // on the same baseline at the end.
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
                    'تطوع بالليل',
                    style: SukoonTypeScaleV26.headline(palette.ink),
                  ),
                  Text(
                    'ساعة تطوع الشهر ده — دلوقتي مشهد «${now.scene}» '
                    'في قاعة الجمعية',
                    style: SukoonTypeScaleV26.caption(palette.muted),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            _ar(monthTotal),
            style: SukoonTypeScaleV26.display(palette.accent)
                .copyWith(fontSize: 92, height: 0.95),
          ),
        ],
      ),
      const SizedBox(height: 28),
      _card(
        dark: true,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'ساعات التطوع في الأسبوع',
              '${_ar(_hoursRange.start)}–${_ar(_hoursRange.end)}',
              'ساعة في الأسبوع — أربع شهور قدام بعض، الأحدث فوق',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonRangeCompare4V47(
              values: _hoursRange,
              periods: <SukoonPeriodDataV47>[
                SukoonPeriodDataV47(label: 'الشهر ده', samples: _thisMonth),
                SukoonPeriodDataV47(label: 'الشهر الماضي', samples: _lastMonth),
                SukoonPeriodDataV47(label: 'من شهرين', samples: _twoMonthsAgo),
                SukoonPeriodDataV47(
                  label: 'من ثلاث شهور',
                  samples: _threeMonthsAgo,
                ),
              ],
              onChanged: (v) => setState(() => _hoursRange = v),
              min: 0,
              max: 14,
              unitLabel: 'ساعة',
              dark: true,
            ),
            _demoNote(
              'في المدى ده ${_ar(inNow)} أسبوع من الشهر ده، '
              'و${_ar(inLast)} من الماضي، و${_ar(inTwo)} من شهرين، '
              'و${_ar(inThree)} من ثلاث شهور (بيانات تجريبية).',
              dark: true,
            ),
          ],
        ),
      ),
      _section('يوم الوردية بمشاهده', dark: true),
      _card(
        dark: true,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'مشاهد يوم الوردية',
              now.scene,
              'دلوقتي ٧ مساءً وحرارة القاعة ${_arDec(now.temp)}° — '
                  'اسحب النقاط وبدّل المشاهد',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonDaySceneCurveV47(
              points: _points,
              currentHour: 19,
              scenes: _shiftScenes,
              onChanged: (pts) => setState(() => _points = pts),
              dark: true,
            ),
            _demoNote(
              'مشهد «وردية» واخد ${_ar(_sceneHours(_points, 'وردية'))} '
              'ساعات من اليوم (بيانات تجريبية).',
              dark: true,
            ),
          ],
        ),
      ),
      _section('مهام وردية الليلة', dark: true),
      if (_tasks.isEmpty)
        _card(
          dark: true,
          Text(
            'مفيش مهام باينة — ارجع عن الحذف من الجزيرة تحت وهترجع.',
            style: SukoonTypeScaleV26.body(palette.muted),
          ),
        )
      else
        for (final task in _tasks)
          _deleteRow(
            title: task.title,
            detail: task.detail,
            onDelete: () => _removeTask(task),
            dark: true,
          ),
      const SizedBox(height: 16),
      SukoonUndoIslandHistoryV47(
        entries: _entries,
        onUndo: _undo,
        onRedo: _redo,
        dark: true,
      ),
      _demoNote(
        'حذف مهمة وردية مش نهائي — اسحب في سجل الجزيرة وارجع عنها.',
        dark: true,
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Gen 8 room — all four new controls live on one page, light
// first then the same four on a dark section: day-scene
// curve, range compared across four periods, room climate
// map, and the undo island history kept in sync with a
// visible actions list — add an action and the island
// reflects it at once, undo/redo flip the row struck.
// ---------------------------------------------------------------------------

class V47Gen8Screen extends StatefulWidget {
  const V47Gen8Screen({super.key, this.presetUndone = false});

  /// Starts with the newest action already undone, so the
  /// island's mini history shows its struck entry at once.
  final bool presetUndone;
  @override
  State<V47Gen8Screen> createState() => _V47Gen8ScreenState();
}

class _V47Gen8ScreenState extends State<V47Gen8Screen> {
  // Sample data: today's scenes, edited live.
  List<SukoonScenePointV47> _points = _dayScenes();
  final List<SukoonRoomClimateV47> _rooms = _homeRooms();
  String _roomId = 'bedroom';
  // Sample data: weekly grocery spend range in EGP.
  RangeValues _spendRange = const RangeValues(700, 1400);

  // Dark section keeps its own state, so the two never fight.
  List<SukoonScenePointV47> _darkPoints = _dayScenes();
  final List<SukoonRoomClimateV47> _darkRooms = _homeRooms();
  String _darkRoomId = 'living';
  RangeValues _darkSpendRange = const RangeValues(700, 1400);

  // Sample data: one figure per week, EGP of groceries.
  static const List<double> _thisMonth = <double>[
    520,
    640,
    720,
    810,
    880,
    950,
    1040,
    1120,
    1210,
    1330,
    1470,
    1620,
    1800,
  ];
  static const List<double> _lastMonth = <double>[
    460,
    560,
    630,
    700,
    760,
    830,
    900,
    980,
    1060,
    1150,
    1270,
    1400,
    1560,
  ];
  static const List<double> _twoMonthsAgo = <double>[
    410,
    500,
    575,
    640,
    700,
    765,
    830,
    900,
    980,
    1060,
    1160,
    1280,
    1420,
  ];
  static const List<double> _threeMonthsAgo = <double>[
    370,
    450,
    520,
    580,
    635,
    695,
    755,
    820,
    895,
    970,
    1060,
    1170,
    1300,
  ];

  List<SukoonPeriodDataV47> get _periods => <SukoonPeriodDataV47>[
    SukoonPeriodDataV47(label: 'الشهر ده', samples: _thisMonth),
    SukoonPeriodDataV47(label: 'الشهر الماضي', samples: _lastMonth),
    SukoonPeriodDataV47(label: 'من شهرين', samples: _twoMonthsAgo),
    SukoonPeriodDataV47(label: 'من ثلاث شهور', samples: _threeMonthsAgo),
  ];

  // The actions list and the island share one entries list —
  // that is the whole sync demo: one source, two views.
  int _entrySeq = 3;
  late final List<SukoonUndoEntryV47> _entries = <SukoonUndoEntryV47>[
    SukoonUndoEntryV47(id: 'gen8-1', title: 'تشغيل نور الصالة على ٧٨٪'),
    SukoonUndoEntryV47(
      id: 'gen8-2',
      title: 'تأكيد مدى مصروف الأسبوع ٧٠٠–١٤٠٠ ج.م',
    ),
    SukoonUndoEntryV47(
      id: 'gen8-3',
      title: 'تهدئة صوت المطبخ',
      undone: widget.presetUndone,
    ),
  ];
  final List<SukoonUndoEntryV47> _darkEntries = <SukoonUndoEntryV47>[
    SukoonUndoEntryV47(id: 'gen8-dark-1', title: 'تعتيم غرفة النوم لليل'),
    SukoonUndoEntryV47(id: 'gen8-dark-2', title: 'تثبيت مشهد «سهرة» على ٢١°'),
  ];

  void _addAction() {
    _entrySeq++;
    final room = _roomById(_rooms, _roomId);
    final now = _pointAt(_points, 14);
    setState(() {
      _pushEntry(
        _entries,
        SukoonUndoEntryV47(
          id: 'gen8-$_entrySeq',
          title:
              'إجراء جديد في «${room.name}» — مشهد «${now.scene}» '
              'على ${_arDec(now.temp)}°',
        ),
      );
    });
    _snack(context, 'اتسجل الإجراء — والجزيرة شافته في نفس اللحظة');
  }

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    const darkPalette = SukoonV28Palette.darkPalette;
    final now = _pointAt(_points, 14);
    final darkNow = _pointAt(_darkPoints, 14);
    final room = _roomById(_rooms, _roomId);
    final darkRoom = _roomById(_darkRooms, _darkRoomId);
    final inNow = _insideCount(_thisMonth, _spendRange);
    final inLast = _insideCount(_lastMonth, _spendRange);
    final inTwo = _insideCount(_twoMonthsAgo, _spendRange);
    final inThree = _insideCount(_threeMonthsAgo, _spendRange);
    return _page(<Widget>[
      // Audit-count header: the generation's size, counted
      // from the audit itself, beside the title.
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
                    'الجيل الثامن كله',
                    style: SukoonTypeScaleV26.headline(palette.ink),
                  ),
                  Text(
                    '${_ar(SukoonControlAuditV47.controlNames.length)} '
                    'عناصر جديدة حية، فاتح وبعده داكن',
                    style: SukoonTypeScaleV26.caption(palette.muted),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '47',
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
              'منحنى مشاهد اليوم',
              '${_arDec(now.temp)}°',
              'دلوقتي ٢ ظهرًا في مشهد «${now.scene}» — اسحب أي نقطة '
                  'وغيّر حرارتها ومشهدها',
            ),
            const SizedBox(height: 12),
            SukoonDaySceneCurveV47(
              points: _points,
              currentHour: 14,
              onChanged: (pts) => setState(() => _points = pts),
            ),
            const SizedBox(height: 28),
            _valueHead(
              'خريطة مناخ الغرف',
              '${_arDec(room.temp)}°',
              '«${room.name}» — نور ${_ar(room.light * 100)}٪، '
                  'دفء ${_ar(room.warmth * 100)}٪، '
                  'صوت ${_ar(room.sound * 100)}٪، عدّلهم من الخريطة',
            ),
            const SizedBox(height: 12),
            SukoonRoomClimateMapV47(
              rooms: _rooms,
              selectedId: _roomId,
              onSelect: (id) => setState(() => _roomId = id),
              onRoomChanged: (id, edited) => setState(() {
                _roomId = id;
                _applyRoomEdit(_rooms, id, edited);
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
              'مدى بيقارن أربع فترات',
              '${_ar(_spendRange.start)}–${_ar(_spendRange.end)}',
              'مصروف بقالة الأسبوع بالجنيه — أربع شهور قدام بعض',
            ),
            const SizedBox(height: 12),
            SukoonRangeCompare4V47(
              values: _spendRange,
              periods: _periods,
              onChanged: (v) => setState(() => _spendRange = v),
              min: 300,
              max: 2000,
              unitLabel: 'ج.م',
            ),
            _demoNote(
              'في المدى ده ${_ar(inNow)} أسبوع من الشهر ده، '
              'و${_ar(inLast)} من الماضي، و${_ar(inTwo)} من شهرين، '
              'و${_ar(inThree)} من ثلاث شهور (بيانات تجريبية).',
            ),
          ],
        ),
      ),
      _section('جزيرة الرجوع — اسحب على السجل'),
      _valueHead(
        'إجراءاتك',
        _ar(_liveCount(_entries)),
        'إجراء لسه شغال من ${_ar(_entries.length)} — زوّد واحد '
            'وشوف الجزيرة، واسحب عشان ترجع خطوة خطوة',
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
      SukoonUndoIslandHistoryV47(
        entries: _entries,
        onUndo: (id) => setState(() => _undoById(_entries, id)),
        onRedo: (id) => setState(() => _redoById(_entries, id)),
      ),
      _demoNote(
        'القايمة والجزيرة بيقروا من نفس الإجراءات — اللي اترجع عنه '
        'بيبان مشطوب في الاتنين في نفس اللحظة.',
      ),
      // Dark section: the same four controls on a dark
      // surface, with their own state so nothing fights.
      _section('الجيل الثامن ليلًا'),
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
              'منحنى المشاهد ليلًا',
              '${_arDec(darkNow.temp)}°',
              'مشهد «${darkNow.scene}» على سطح داكن — اسحب النقاط زي ما هي',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonDaySceneCurveV47(
              points: _darkPoints,
              currentHour: 14,
              onChanged: (pts) => setState(() => _darkPoints = pts),
              dark: true,
            ),
            const SizedBox(height: 28),
            _valueHead(
              'خريطة المناخ ليلًا',
              '${_arDec(darkRoom.temp)}°',
              '«${darkRoom.name}» — نور ${_ar(darkRoom.light * 100)}٪، '
                  'دفء ${_ar(darkRoom.warmth * 100)}٪، '
                  'صوت ${_ar(darkRoom.sound * 100)}٪',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonRoomClimateMapV47(
              rooms: _darkRooms,
              selectedId: _darkRoomId,
              onSelect: (id) => setState(() => _darkRoomId = id),
              onRoomChanged: (id, edited) => setState(() {
                _darkRoomId = id;
                _applyRoomEdit(_darkRooms, id, edited);
              }),
              dark: true,
            ),
            const SizedBox(height: 28),
            _valueHead(
              'مدى أربع فترات ليلًا',
              '${_ar(_darkSpendRange.start)}–${_ar(_darkSpendRange.end)}',
              'مصروف بقالة الأسبوع بالجنيه — نفس الأربع شهور، سطح داكن',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonRangeCompare4V47(
              values: _darkSpendRange,
              periods: _periods,
              onChanged: (v) => setState(() => _darkSpendRange = v),
              min: 300,
              max: 2000,
              unitLabel: 'ج.م',
              dark: true,
            ),
            const SizedBox(height: 24),
            _valueHead(
              'جزيرة الرجوع ليلًا',
              _ar(_liveCount(_darkEntries)),
              'إجراء لسه شغال من ${_ar(_darkEntries.length)} — '
                  'اسحب في السجل وارجع عنهم واحد واحد',
              dark: true,
            ),
            const SizedBox(height: 16),
            SukoonUndoIslandHistoryV47(
              entries: _darkEntries,
              onUndo: (id) => setState(() => _undoById(_darkEntries, id)),
              onRedo: (id) => setState(() => _redoById(_darkEntries, id)),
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
