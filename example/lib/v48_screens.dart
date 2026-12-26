import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v48 demo — controls generation 9. The v47 editors
// each grow one dimension: scenes now ramp in over a chosen
// transition (٠/١٥/٣٠/٦٠ دقيقة) with the current temperature
// interpolated exactly; the four-period range opens a compare
// sheet whose shares sum to exactly ١٠٠٪ and applies only on
// confirm; each room carries its own toggleable schedule
// chips; and the undo island previews the next undo/redo
// while you drag, committing only past the threshold.
// Recomposed here from the remaining textual kits: the v36
// trio — mental health, habits, journal (dark). Solid calm
// surfaces, functional glass only for island/sheet, one sage
// accent, gold seed micro, no glow, no gradient, no emoji
// icons. Headers vary per screen on purpose (transition
// headline + 48 / sleep numeral / streak baseline / journal
// night date / audit count) — the controls are the content,
// never a text ledger. Arabic RTL, realistic copy, sample
// data declared in place beside each control it feeds,
// counts derived from those lists.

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

/// The day as scenes with gentle ramps between them. Sample
/// data: a Cairo winter day — sleep, morning, work, evening.
List<SukoonScenePointV48> _dayScenes() => <SukoonScenePointV48>[
  SukoonScenePointV48(hour: 0, temp: 16.0, label: 'نوم'),
  SukoonScenePointV48(hour: 6, temp: 17.5, label: 'صباح'),
  SukoonScenePointV48(hour: 9, temp: 19.5, label: 'عمل'),
  SukoonScenePointV48(hour: 15, temp: 25.5, label: 'عمل'),
  SukoonScenePointV48(hour: 18, temp: 21.0, label: 'سهرة'),
  SukoonScenePointV48(hour: 22, temp: 17.0, label: 'نوم'),
];

/// The point nearest [hour] — read off the edited curve itself.
SukoonScenePointV48 _pointAt(List<SukoonScenePointV48> points, int hour) {
  var best = points.first;
  for (final p in points) {
    if ((p.hour - hour).abs() < (best.hour - hour).abs()) best = p;
  }
  return best;
}

/// Rooms of the flat, each with its own climate schedule.
/// Sample data: light/warmth/sound run ٠–١, temp ١٦–٣٠,
/// slots are the moments that room's climate applies.
List<SukoonRoomClimateV48> _homeRooms() => <SukoonRoomClimateV48>[
  SukoonRoomClimateV48(
    id: 'living',
    name: 'الصالة',
    light: 0.78,
    warmth: 0.52,
    sound: 0.34,
    temp: 23.0,
    schedules: <SukoonScheduleSlotV48>[
      SukoonScheduleSlotV48(id: 'living-7', hour: 7, enabled: true),
      SukoonScheduleSlotV48(id: 'living-18', hour: 18, enabled: true),
      SukoonScheduleSlotV48(id: 'living-22', hour: 22),
    ],
  ),
  SukoonRoomClimateV48(
    id: 'kitchen',
    name: 'المطبخ',
    light: 0.92,
    warmth: 0.38,
    sound: 0.48,
    temp: 24.5,
    schedules: <SukoonScheduleSlotV48>[
      SukoonScheduleSlotV48(
        id: 'kitchen-6',
        hour: 6,
        minute: 30,
        enabled: true,
      ),
      SukoonScheduleSlotV48(id: 'kitchen-19', hour: 19, enabled: true),
    ],
  ),
  SukoonRoomClimateV48(
    id: 'bedroom',
    name: 'غرفة النوم',
    light: 0.26,
    warmth: 0.84,
    sound: 0.08,
    temp: 20.0,
    schedules: <SukoonScheduleSlotV48>[
      SukoonScheduleSlotV48(id: 'bed-21', hour: 21, minute: 30, enabled: true),
      SukoonScheduleSlotV48(id: 'bed-23', hour: 23, enabled: true),
      SukoonScheduleSlotV48(id: 'bed-6', hour: 6),
    ],
  ),
  SukoonRoomClimateV48(
    id: 'office',
    name: 'المكتب',
    light: 0.86,
    warmth: 0.3,
    sound: 0.18,
    temp: 22.0,
    schedules: <SukoonScheduleSlotV48>[
      SukoonScheduleSlotV48(id: 'office-9', hour: 9, enabled: true),
      SukoonScheduleSlotV48(id: 'office-14', hour: 14),
      SukoonScheduleSlotV48(id: 'office-17', hour: 17, minute: 30),
    ],
  ),
];

SukoonRoomClimateV48 _roomById(List<SukoonRoomClimateV48> rooms, String id) {
  for (final room in rooms) {
    if (room.id == id) return room;
  }
  return rooms.first;
}

/// Applies a direct climate/schedule edit from the map in place.
void _applyRoomEdit(
  List<SukoonRoomClimateV48> rooms,
  String id,
  SukoonRoomClimateV48 room,
) {
  final i = rooms.indexWhere((r) => r.id == id);
  if (i >= 0) rooms[i] = room;
}

int _enabledSlots(List<SukoonRoomClimateV48> rooms) =>
    rooms.fold(0, (sum, r) => sum + r.enabledSchedules);

int _totalSlots(List<SukoonRoomClimateV48> rooms) =>
    rooms.fold(0, (sum, r) => sum + r.schedules.length);

/// How many sample values fall inside [values] — counted
/// from the declared sample list itself, never invented.
int _insideCount(List<double> sample, RangeValues values) =>
    sample.where((v) => v >= values.start && v <= values.end).length;

// Undo swipe-preview bookkeeping. The island previews the
// next step while dragged and reports the entry it commits
// on release; undo marks that entry undone and redo brings
// it back, so any list beside it stays one source of truth.
// Adding a fresh action clears the undone tail, like every
// real undo stack.

SukoonUndoEntryV48? _undoById(List<SukoonUndoEntryV48> entries, String id) {
  final i = entries.indexWhere((e) => e.id == id);
  if (i < 0 || entries[i].undone) return null;
  entries[i] = entries[i].copyWith(undone: true);
  return entries[i];
}

SukoonUndoEntryV48? _redoById(List<SukoonUndoEntryV48> entries, String id) {
  final i = entries.indexWhere((e) => e.id == id);
  if (i < 0 || !entries[i].undone) return null;
  entries[i] = entries[i].copyWith(undone: false);
  return entries[i];
}

void _pushEntry(List<SukoonUndoEntryV48> entries, SukoonUndoEntryV48 entry) {
  entries.removeWhere((e) => e.undone);
  entries.add(entry);
}

int _liveCount(List<SukoonUndoEntryV48> entries) =>
    entries.where((e) => !e.undone).length;

/// One action row beside the island: live rows read solid,
/// undone rows stay visible, quiet and struck through.
Widget _actionRow(SukoonUndoEntryV48 entry, {bool dark = false}) {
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
/// delete button. Deleting lands in the undo island, where
/// the next swipe previews it before committing.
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
// Hub — transition headline with the 48 on the end side,
// scene-transition curve hero (ramp band + interpolated
// readout), undo swipe-preview demo with a live add-action
// button, nav cards to the recomposed v36 trio, gen9, v47.
// ---------------------------------------------------------------------------

class V48HubScreen extends StatefulWidget {
  const V48HubScreen({super.key, this.onOpenV47, this.extraTiles = const []});
  final VoidCallback? onOpenV47;
  final List<Widget> extraTiles;
  @override
  State<V48HubScreen> createState() => _V48HubScreenState();
}

class _V48HubScreenState extends State<V48HubScreen> {
  // Sample data: today's scenes, edited live in the hero.
  List<SukoonScenePointV48> _points = _dayScenes();
  int _transition = 30;
  bool _rampAuto = true;

  // Sample data: actions already taken today; drag the
  // island and it previews the next undo before committing.
  int _entrySeq = 3;
  final List<SukoonUndoEntryV48> _entries = <SukoonUndoEntryV48>[
    SukoonUndoEntryV48(id: 'hub-1', title: 'تشغيل نور الصالة على ٧٨٪'),
    SukoonUndoEntryV48(id: 'hub-2', title: 'جدولة تهدئة غرفة النوم ٩:٣٠ مساءً'),
    SukoonUndoEntryV48(id: 'hub-3', title: 'تأكيد انتقال «سهرة» خلال ٣٠ دقيقة'),
  ];

  void _addAction() {
    _entrySeq++;
    final now = _pointAt(_points, 14);
    setState(() {
      _pushEntry(
        _entries,
        SukoonUndoEntryV48(
          id: 'hub-$_entrySeq',
          title: 'تثبيت مشهد «${now.label}» — انتقال ${_ar(_transition)} دقيقة',
        ),
      );
    });
    _snack(
      context,
      'اتسجل الإجراء — اسحب في الجزيرة وشوف المعاينة قبل ما تسيب',
    );
  }

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    final now = _pointAt(_points, 14);
    final liveTemp = SukoonSceneTransitionCurveV48.interpolatedTempAt(
      _points,
      14.5,
    );
    return _page(<Widget>[
      Row(
        children: <Widget>[
          SukoonSeedMarkV26(size: 9, color: palette.seed),
          const SizedBox(width: 8),
          Text(
            'الجيل التاسع — انتقالات ومعاينة',
            style: SukoonTypeScaleV26.caption(palette.muted),
          ),
          const Spacer(),
          Text(
            '${_ar(SukoonControlAuditV48.controlNames.length)} عناصر جديدة',
            style: SukoonTypeScaleV26.caption(palette.accent),
          ),
        ],
      ),
      const SizedBox(height: 18),
      // Headline leads, the 48 closes the line this time.
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'البيت بيتنقل\nبهدوء، وانت شايف',
                  style: SukoonTypeScaleV26.headline(palette.ink),
                ),
                const SizedBox(height: 10),
                Text(
                  'مشاهد بتوصل على مهلها، ومدى بيقارن أربع فترات بورقة حصص دقيقة، وجدول مناخ لكل غرفة، وجزيرة تراجع بتعاين السحبة قبل ما تأكدها.',
                  style: SukoonTypeScaleV26.body(palette.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Text(
            '48',
            style: SukoonTypeScaleV26.display(palette.accent)
                .copyWith(fontSize: 76, height: 1),
          ),
        ],
      ),
      const SizedBox(height: 28),
      // Scene-transition curve hero: the control IS the hero.
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'منحنى المشاهد بانتقالاته',
              '${_arDec(liveTemp)}°',
              'دلوقتي ٢:٣٠ ظهرًا في مشهد «${now.label}» — الحرارة دي '
                  'مستوفاة بين النقطتين، والشريط المظلل هو وقت الوصول '
                  'للمشهد اللي جاي',
            ),
            const SizedBox(height: 12),
            SukoonSceneTransitionCurveV48(
              points: _points,
              currentHour: 14.5,
              transitionMinutes: _transition,
              onTransitionChanged: (m) => setState(() => _transition = m),
              onChanged: (pts) => setState(() => _points = pts),
            ),
            _demoNote(
              'مشاهد اليوم وحرارته بيانات تجريبية ليوم شتا في القاهرة — '
              'جرّب انتقال ٦٠ دقيقة وشوف الشريط بيوسع.',
            ),
            const SizedBox(height: 20),
            SukoonSeedToggleV40(
              value: _rampAuto,
              onChanged: (v) => setState(() => _rampAuto = v),
              label: 'الوصول التدريجي للمشاهد',
              note: 'النور والحرارة بيتحركوا على مهلهم قبل كل مشهد',
            ),
          ],
        ),
      ),
      _section('جزيرة التراجع — عاين قبل ما تأكد'),
      _valueHead(
        'إجراءات النهاردة',
        _ar(_liveCount(_entries)),
        'إجراء لسه شغال من ${_ar(_entries.length)} — اسحب في الجزيرة '
            'وهتقولك هتتراجع عن إيه قبل ما تسيب صباعك',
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
      SukoonUndoSwipePreviewV48(
        entries: _entries,
        onUndo: (id) => setState(() => _undoById(_entries, id)),
        onRedo: (id) => setState(() => _redoById(_entries, id)),
      ),
      _demoNote(
        'سحبة قصيرة بتلغي نفسها، وسحبة عدّت الحد بتأكد — والمعاينة '
        'بتسمّي الإجراء قبل ما يحصل أي حاجة.',
      ),
      _section('ثلاثي v36 — اتركّب من جديد بالعناصر'),
      _navCard(
        context,
        icon: Icons.spa_rounded,
        label: 'صحة نفسية هادية',
        note: 'يوم بمشاهد تهدئة ومدى هدوء أربع أسابيع بورقة مقارنة',
        onTap: () => _push(context, 'صحة نفسية هادية', const V48MentalScreen()),
      ),
      _navCard(
        context,
        icon: Icons.repeat_rounded,
        label: 'عادات بتثبت',
        note: 'جدول مناخ لكل ركن عادة ودقائق أربع أسابيع قدام بعض',
        onTap: () => _push(context, 'عادات بتثبت', const V48HabitsScreen()),
      ),
      _navCard(
        context,
        icon: Icons.menu_book_rounded,
        label: 'يوميات الليل',
        note: 'مشاهد كتابة مسائية وحذف بيتعاين قبل ما يتأكد، على داكن',
        onTap: () => _push(
          context,
          'يوميات الليل',
          const V48JournalDarkScreen(),
          dark: true,
        ),
      ),
      _navCard(
        context,
        icon: Icons.dashboard_customize_rounded,
        label: 'كل عناصر الجيل التاسع',
        note: 'الأربعة كلهم حيين، فاتح وداكن، والمعاينة متزامنة مع الإجراءات',
        onTap: () =>
            _push(context, 'كل عناصر الجيل التاسع', const V48Gen9Screen()),
      ),
      if (widget.onOpenV47 != null)
        _navCard(
          context,
          icon: Icons.history_rounded,
          label: 'مركز v47 — الجيل الثامن',
          note: 'منحنى مشاهد اليوم ومدى أربع فترات وخريطة مناخ وسجل رجوع',
          onTap: widget.onOpenV47!,
        ),
      ...widget.extraTiles,
    ]);
  }
}

// ---------------------------------------------------------------------------
// Mental health (v36 recomposed) — sleep numeral header, a
// calm day as scenes that ramp gently into each other,
// daily-calm compared across four weeks with a compare
// sheet (exact shares, confirm-only), and check-ins living
// in the undo swipe-preview island. Sample data in place.
// ---------------------------------------------------------------------------

class V48MentalScreen extends StatefulWidget {
  const V48MentalScreen({super.key});
  @override
  State<V48MentalScreen> createState() => _V48MentalScreenState();
}

class _V48MentalScreenState extends State<V48MentalScreen> {
  // Sample data: room temperature across a calm day, each
  // stretch named by what the mind needs then.
  List<SukoonScenePointV48> _points = <SukoonScenePointV48>[
    SukoonScenePointV48(hour: 0, temp: 19.0, label: 'نوم'),
    SukoonScenePointV48(hour: 6, temp: 20.0, label: 'استيقاظ'),
    SukoonScenePointV48(hour: 9, temp: 22.0, label: 'تركيز'),
    SukoonScenePointV48(hour: 13, temp: 23.5, label: 'راحة'),
    SukoonScenePointV48(hour: 17, temp: 22.5, label: 'مشي'),
    SukoonScenePointV48(hour: 21, temp: 20.5, label: 'تهدئة'),
  ];
  int _transition = 30;
  bool _windDown = true;

  // Sample data: calm-score range that counts as a good day.
  RangeValues _calmRange = const RangeValues(55, 85);

  // Sample data: one figure per day, self-rated calm ٠–١٠٠.
  static const List<double> _thisWeek = <double>[
    42,
    58,
    64,
    71,
    66,
    78,
    83,
    74,
    69,
    80,
    88,
    76,
    72,
    84,
  ];
  static const List<double> _lastWeek = <double>[
    38,
    52,
    59,
    65,
    61,
    71,
    76,
    68,
    63,
    73,
    80,
    69,
    66,
    77,
  ];
  static const List<double> _twoWeeksAgo = <double>[
    34,
    47,
    54,
    60,
    56,
    66,
    70,
    62,
    58,
    67,
    74,
    63,
    60,
    71,
  ];
  static const List<double> _threeWeeksAgo = <double>[
    30,
    42,
    49,
    55,
    51,
    60,
    64,
    56,
    52,
    61,
    68,
    57,
    54,
    65,
  ];

  // Sample data: today's check-ins; each is an island action.
  int _entrySeq = 3;
  final List<SukoonUndoEntryV48> _entries = <SukoonUndoEntryV48>[
    SukoonUndoEntryV48(id: 'mind-1', title: 'تنفس هادي ٥ دقائق بعد الفطار'),
    SukoonUndoEntryV48(id: 'mind-2', title: 'مشي خفيف حوالين البيت ٢٠ دقيقة'),
    SukoonUndoEntryV48(id: 'mind-3', title: 'قفل إشعارات الشغل بعد ٦ مساءً'),
  ];
  static const List<String> _checkIns = <String>[
    'جلسة تأمل قبل النوم ١٠ دقائق',
    'كوباية شاي في البلكونة من غير موبايل',
    'مكالمة قصيرة مع صديق قديم',
    'تمدد خفيف بعد الشغل',
  ];

  void _addCheckIn() {
    _entrySeq++;
    final item = _checkIns[(_entrySeq - 4) % _checkIns.length];
    setState(() {
      _pushEntry(
        _entries,
        SukoonUndoEntryV48(id: 'mind-$_entrySeq', title: item),
      );
    });
    _snack(context, 'اتسجلت — واسحب في الجزيرة عشان تعاين التراجع عنها');
  }

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    final now = _pointAt(_points, 14);
    final liveTemp = SukoonSceneTransitionCurveV48.interpolatedTempAt(
      _points,
      14.5,
    );
    final inNow = _insideCount(_thisWeek, _calmRange);
    final inLast = _insideCount(_lastWeek, _calmRange);
    final inTwo = _insideCount(_twoWeeksAgo, _calmRange);
    final inThree = _insideCount(_threeWeeksAgo, _calmRange);
    return _page(<Widget>[
      // Sleep numeral header: last night owns the top.
      Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          Text(
            '٧٫٥',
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
                    'ساعات نوم امبارح',
                    style: SukoonTypeScaleV26.headline(palette.ink),
                  ),
                  Text(
                    'نوم متصل من ١١:٣٠ — ودلوقتي مشهد «${now.label}» '
                    'على ${_arDec(liveTemp)}°',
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
              'يوم هادي بمشاهده',
              '${_ar(_transition)} د',
              'كل مشهد بييجي على مهله — اختار وقت الانتقال واسحب '
                  'النقاط، ومفيش قفزات مفاجئة في النور أو الحرارة',
            ),
            const SizedBox(height: 12),
            SukoonSceneTransitionCurveV48(
              points: _points,
              currentHour: 14.5,
              transitionMinutes: _transition,
              onTransitionChanged: (m) => setState(() => _transition = m),
              onChanged: (pts) => setState(() => _points = pts),
            ),
            _demoNote(
              'مشاهد اليوم وحرارته بيانات تجريبية — الانتقال الأطول '
              'بيبان شريط أوسع قبل كل مشهد.',
            ),
            const SizedBox(height: 20),
            SukoonSeedToggleV40(
              value: _windDown,
              onChanged: (v) => setState(() => _windDown = v),
              label: 'تهدئة تلقائية قبل النوم',
              note: 'النور بيهدى تدريجيًا من مشهد «تهدئة» لحد النوم',
            ),
          ],
        ),
      ),
      _section('هدوء اليوم — أربع أسابيع وورقة مقارنة'),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'مدى اليوم الهادي',
              '${_ar(_calmRange.start)}–${_ar(_calmRange.end)}',
              'نقطة هدوء في اليوم — افتح «قارن الفترات» وشوف حصة كل '
                  'أسبوع بالظبط، والتأكيد بس هو اللي بيطبّق',
            ),
            const SizedBox(height: 12),
            SukoonRangeCompareSheetV48(
              values: _calmRange,
              periods: <SukoonPeriodDataV48>[
                SukoonPeriodDataV48(label: 'الأسبوع ده', samples: _thisWeek),
                SukoonPeriodDataV48(
                  label: 'الأسبوع الماضي',
                  samples: _lastWeek,
                ),
                SukoonPeriodDataV48(label: 'من أسبوعين', samples: _twoWeeksAgo),
                SukoonPeriodDataV48(
                  label: 'من ثلاث أسابيع',
                  samples: _threeWeeksAgo,
                ),
              ],
              onChanged: (v) => setState(() => _calmRange = v),
              min: 0,
              max: 100,
              unitLabel: 'نقطة',
            ),
            _demoNote(
              'في المدى ده ${_ar(inNow)} يوم من الأسبوع ده، '
              'و${_ar(inLast)} من الماضي، و${_ar(inTwo)} من أسبوعين، '
              'و${_ar(inThree)} من ثلاث أسابيع (بيانات تجريبية).',
            ),
          ],
        ),
      ),
      _section('تسجيلات النهاردة'),
      _valueHead(
        'حاجات صغيرة عملتها',
        _ar(_liveCount(_entries)),
        'لسه محسوبة من ${_ar(_entries.length)} — سجلت حاجة بالغلط؟ '
            'عاين التراجع في الجزيرة قبل ما تأكده',
      ),
      const SizedBox(height: 16),
      for (final entry in _entries) _actionRow(entry),
      const SizedBox(height: 6),
      SukoonTactileButtonV40(
        label: 'تسجيل لحظة هدوء',
        icon: Icons.spa_rounded,
        onPressed: _addCheckIn,
      ),
      const SizedBox(height: 16),
      SukoonUndoSwipePreviewV48(
        entries: _entries,
        onUndo: (id) => setState(() => _undoById(_entries, id)),
        onRedo: (id) => setState(() => _redoById(_entries, id)),
      ),
      _demoNote(
        'الجزيرة بتسمّي التسجيلة اللي هتتراجع عنها وانت لسه ساحب — '
        'سيب بدري وكل حاجة تفضل زي ما هي.',
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Habits (v36 recomposed) — streak baseline header, each
// habit corner's climate on its own schedule chips, habit
// minutes compared across four weeks with the compare
// sheet, and check-ins in the undo swipe-preview island.
// Sample data declared in place.
// ---------------------------------------------------------------------------

class V48HabitsScreen extends StatefulWidget {
  const V48HabitsScreen({super.key});
  @override
  State<V48HabitsScreen> createState() => _V48HabitsScreenState();
}

class _V48HabitsScreenState extends State<V48HabitsScreen> {
  // Sample data: the corners where habits live, each with
  // the moments its climate should be ready.
  final List<SukoonRoomClimateV48> _rooms = <SukoonRoomClimateV48>[
    SukoonRoomClimateV48(
      id: 'reading',
      name: 'ركن القراءة',
      light: 0.72,
      warmth: 0.68,
      sound: 0.1,
      temp: 22.5,
      schedules: <SukoonScheduleSlotV48>[
        SukoonScheduleSlotV48(id: 'read-6', hour: 6, minute: 30, enabled: true),
        SukoonScheduleSlotV48(id: 'read-21', hour: 21, enabled: true),
      ],
    ),
    SukoonRoomClimateV48(
      id: 'desk',
      name: 'المكتب',
      light: 0.88,
      warmth: 0.34,
      sound: 0.16,
      temp: 22.0,
      schedules: <SukoonScheduleSlotV48>[
        SukoonScheduleSlotV48(id: 'desk-9', hour: 9, enabled: true),
        SukoonScheduleSlotV48(id: 'desk-15', hour: 15),
      ],
    ),
    SukoonRoomClimateV48(
      id: 'kitchen',
      name: 'المطبخ',
      light: 0.94,
      warmth: 0.4,
      sound: 0.44,
      temp: 24.0,
      schedules: <SukoonScheduleSlotV48>[
        SukoonScheduleSlotV48(id: 'cook-7', hour: 7, enabled: true),
        SukoonScheduleSlotV48(
          id: 'cook-19',
          hour: 19,
          minute: 30,
          enabled: true,
        ),
      ],
    ),
    SukoonRoomClimateV48(
      id: 'bedroom',
      name: 'غرفة النوم',
      light: 0.24,
      warmth: 0.86,
      sound: 0.06,
      temp: 20.0,
      schedules: <SukoonScheduleSlotV48>[
        SukoonScheduleSlotV48(
          id: 'bed-22',
          hour: 22,
          minute: 30,
          enabled: true,
        ),
        SukoonScheduleSlotV48(id: 'bed-6', hour: 6),
      ],
    ),
  ];
  String _roomId = 'reading';
  bool _gentleRemind = true;

  // Sample data: habit minutes per day that count as done.
  RangeValues _minutesRange = const RangeValues(20, 60);
  static const List<double> _thisWeek = <double>[
    12,
    24,
    31,
    28,
    42,
    55,
    48,
    36,
    44,
    62,
    58,
    40,
    52,
    66,
  ];
  static const List<double> _lastWeek = <double>[
    8,
    18,
    26,
    22,
    35,
    47,
    41,
    30,
    37,
    54,
    49,
    33,
    44,
    57,
  ];
  static const List<double> _twoWeeksAgo = <double>[
    5,
    14,
    21,
    17,
    29,
    39,
    34,
    24,
    31,
    45,
    40,
    27,
    36,
    48,
  ];
  static const List<double> _threeWeeksAgo = <double>[
    0,
    10,
    16,
    12,
    23,
    32,
    27,
    18,
    25,
    37,
    33,
    20,
    29,
    40,
  ];

  // Sample data: today's habit check-ins as island actions.
  int _entrySeq = 3;
  final List<SukoonUndoEntryV48> _entries = <SukoonUndoEntryV48>[
    SukoonUndoEntryV48(id: 'habit-1', title: 'قراءة ٢٠ دقيقة في الركن الصبح'),
    SukoonUndoEntryV48(id: 'habit-2', title: 'فطار بيتي من غير موبايل'),
    SukoonUndoEntryV48(id: 'habit-3', title: 'ترتيب المكتب قبل الشغل'),
  ];
  static const List<String> _habits = <String>[
    'مشي ١٥ دقيقة بعد العشا',
    'كتابة ثلاث سطور في اليوميات',
    'نوم قبل ١١ ونص',
    'تمرين تمدد ١٠ دقائق',
  ];

  void _addHabit() {
    _entrySeq++;
    final item = _habits[(_entrySeq - 4) % _habits.length];
    setState(() {
      _pushEntry(
        _entries,
        SukoonUndoEntryV48(id: 'habit-$_entrySeq', title: item),
      );
    });
    _snack(context, 'اتسجلت العادة — والمعاينة في الجزيرة لو غلطت');
  }

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    final room = _roomById(_rooms, _roomId);
    final inNow = _insideCount(_thisWeek, _minutesRange);
    final inLast = _insideCount(_lastWeek, _minutesRange);
    final inTwo = _insideCount(_twoWeeksAgo, _minutesRange);
    final inThree = _insideCount(_threeWeeksAgo, _minutesRange);
    return _page(<Widget>[
      // Streak baseline header: words start, streak ends.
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
                    'عادات بتثبت',
                    style: SukoonTypeScaleV26.headline(palette.ink),
                  ),
                  Text(
                    'يوم ورا يوم من غير انقطاع — و${_ar(_enabledSlots(_rooms))} '
                    'جداول مناخ مفعّلة من ${_ar(_totalSlots(_rooms))} '
                    'بتجهّز الأركان لوحدها',
                    style: SukoonTypeScaleV26.caption(palette.muted),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '٢١',
            style: SukoonTypeScaleV26.display(palette.accent)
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
              'مناخ أركان العادات وجداولها',
              '${_arDec(room.temp)}°',
              '«${room.name}» — نور ${_ar(room.light * 100)}٪، '
                  'دفء ${_ar(room.warmth * 100)}٪، '
                  'صوت ${_ar(room.sound * 100)}٪، وجداوله المفعّلة '
                  '${_ar(room.enabledSchedules)} من ${_ar(room.schedules.length)}',
            ),
            const SizedBox(height: 12),
            SukoonRoomClimateScheduleV48(
              rooms: _rooms,
              selectedId: _roomId,
              onSelect: (id) => setState(() => _roomId = id),
              onRoomChanged: (id, edited) => setState(() {
                _roomId = id;
                _applyRoomEdit(_rooms, id, edited);
              }),
            ),
            _demoNote(
              'مناخ الأركان وجداولها بيانات تجريبية — شريحة كل غرفة '
              'بتتفتح وتتقفل لوحدها، من غير ما تلمس غيرها.',
            ),
            const SizedBox(height: 20),
            SukoonSeedToggleV40(
              value: _gentleRemind,
              onChanged: (v) => setState(() => _gentleRemind = v),
              label: 'تذكير هادي قبل الجدول',
              note: 'النور بيزيد على مهله قبل معاد العادة بخمس دقائق',
            ),
          ],
        ),
      ),
      _section('دقائق العادات — أربع أسابيع وورقة مقارنة'),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'مدى اليوم المنجز',
              '${_ar(_minutesRange.start)}–${_ar(_minutesRange.end)}',
              'دقيقة عادات في اليوم — جرّب مدى تاني في ورقة المقارنة '
                  'والغي، ومفيش حاجة هتتغير برّه',
            ),
            const SizedBox(height: 12),
            SukoonRangeCompareSheetV48(
              values: _minutesRange,
              periods: <SukoonPeriodDataV48>[
                SukoonPeriodDataV48(label: 'الأسبوع ده', samples: _thisWeek),
                SukoonPeriodDataV48(
                  label: 'الأسبوع الماضي',
                  samples: _lastWeek,
                ),
                SukoonPeriodDataV48(label: 'من أسبوعين', samples: _twoWeeksAgo),
                SukoonPeriodDataV48(
                  label: 'من ثلاث أسابيع',
                  samples: _threeWeeksAgo,
                ),
              ],
              onChanged: (v) => setState(() => _minutesRange = v),
              min: 0,
              max: 90,
              unitLabel: 'دقيقة',
            ),
            _demoNote(
              'في المدى ده ${_ar(inNow)} يوم من الأسبوع ده، '
              'و${_ar(inLast)} من الماضي، و${_ar(inTwo)} من أسبوعين، '
              'و${_ar(inThree)} من ثلاث أسابيع (بيانات تجريبية).',
            ),
          ],
        ),
      ),
      _section('عادات النهاردة'),
      _valueHead(
        'اللي اتعمل فعلًا',
        _ar(_liveCount(_entries)),
        'عادة محسوبة من ${_ar(_entries.length)} — علّمت على واحدة '
            'بالغلط؟ عاين التراجع قبل ما تأكده',
      ),
      const SizedBox(height: 16),
      for (final entry in _entries) _actionRow(entry),
      const SizedBox(height: 6),
      SukoonTactileButtonV40(
        label: 'تسجيل عادة',
        icon: Icons.repeat_rounded,
        onPressed: _addHabit,
      ),
      const SizedBox(height: 16),
      SukoonUndoSwipePreviewV48(
        entries: _entries,
        onUndo: (id) => setState(() => _undoById(_entries, id)),
        onRedo: (id) => setState(() => _redoById(_entries, id)),
      ),
      _demoNote(
        'السلسلة ما بتتكسرش بسحبة غلط — المعاينة بتوريك العادة '
        'اللي هتتشال، وانت تقرر تسيب ولا ترجع.',
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Journal (v36 recomposed) — dark room. Night-date header,
// evening writing scenes ramping into sleep, writing
// minutes compared across four weeks with the compare
// sheet, and tonight's entries whose deletion is previewed
// in the undo island before it commits. Sample data in place.
// ---------------------------------------------------------------------------

class V48JournalDarkScreen extends StatefulWidget {
  const V48JournalDarkScreen({super.key});
  @override
  State<V48JournalDarkScreen> createState() => _V48JournalDarkScreenState();
}

class _V48JournalDarkScreenState extends State<V48JournalDarkScreen> {
  // Sample data: the writing corner across the evening.
  List<SukoonScenePointV48> _points = <SukoonScenePointV48>[
    SukoonScenePointV48(hour: 0, temp: 19.5, label: 'نوم'),
    SukoonScenePointV48(hour: 7, temp: 20.5, label: 'صباح'),
    SukoonScenePointV48(hour: 12, temp: 23.0, label: 'شغل'),
    SukoonScenePointV48(hour: 17, temp: 22.0, label: 'عشا'),
    SukoonScenePointV48(hour: 21, temp: 21.0, label: 'كتابة'),
  ];
  int _transition = 15;

  // Sample data: writing minutes per night that feel right.
  RangeValues _writeRange = const RangeValues(10, 35);
  static const List<double> _thisWeek = <double>[
    6,
    14,
    18,
    12,
    24,
    31,
    27,
    19,
    22,
    36,
    29,
    17,
    25,
    33,
  ];
  static const List<double> _lastWeek = <double>[
    4,
    11,
    15,
    9,
    20,
    26,
    22,
    15,
    18,
    30,
    24,
    13,
    20,
    27,
  ];
  static const List<double> _twoWeeksAgo = <double>[
    2,
    8,
    12,
    6,
    16,
    21,
    17,
    11,
    14,
    24,
    19,
    9,
    15,
    21,
  ];
  static const List<double> _threeWeeksAgo = <double>[
    0,
    5,
    9,
    3,
    12,
    16,
    13,
    7,
    10,
    18,
    14,
    5,
    11,
    15,
  ];

  // Sample data: tonight's entries; removing one is an
  // island action you preview before committing.
  final List<({String id, String title, String detail})> _notes =
      <({String id, String title, String detail})>[
        (
          id: 'n1',
          title: 'اللي اتعلمته من شغل النهاردة',
          detail: '٩:١٥ مساءً · ١٨ دقيقة كتابة',
        ),
        (
          id: 'n2',
          title: 'ثلاث حاجات حلوة حصلت',
          detail: '٩:٤٠ مساءً · ٩ دقائق',
        ),
        (
          id: 'n3',
          title: 'فكرة لبكرة: مشي قبل الشغل',
          detail: '١٠:٠٥ مساءً · ٥ دقائق',
        ),
      ];
  final List<SukoonUndoEntryV48> _entries = <SukoonUndoEntryV48>[];
  int _entrySeq = 0;

  void _removeNote(({String id, String title, String detail}) note) {
    _entrySeq++;
    setState(() {
      _notes.removeWhere((n) => n.id == note.id);
      _pushEntry(
        _entries,
        SukoonUndoEntryV48(
          id: 'journal-$_entrySeq:${note.id}',
          title: 'حذف «${note.title}»',
        ),
      );
    });
    _snack(context, 'اتحذفت — اسحب في الجزيرة وعاين رجوعها قبل ما تأكد');
  }

  void _undo(String id) {
    setState(() {
      final entry = _undoById(_entries, id);
      if (entry == null) return;
      final noteId = entry.id.split(':').last;
      if (!_notes.any((n) => n.id == noteId)) {
        _notes.add((
          id: noteId,
          title: entry.title.replaceFirst('حذف «', '').replaceFirst('»', ''),
          detail: 'رجعت من معاينة الجزيرة',
        ));
      }
    });
  }

  void _redo(String id) {
    setState(() {
      final entry = _redoById(_entries, id);
      if (entry == null) return;
      _notes.removeWhere((n) => n.id == entry.id.split(':').last);
    });
  }

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.darkPalette;
    final now = _pointAt(_points, 21);
    final liveTemp = SukoonSceneTransitionCurveV48.interpolatedTempAt(
      _points,
      21.5,
    );
    final inNow = _insideCount(_thisWeek, _writeRange);
    final inLast = _insideCount(_lastWeek, _writeRange);
    final inTwo = _insideCount(_twoWeeksAgo, _writeRange);
    final inThree = _insideCount(_threeWeeksAgo, _writeRange);
    return _page(dark: true, <Widget>[
      // Night-date header: the date leads, entries count ends.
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
                    'ليلة الخميس',
                    style: SukoonTypeScaleV26.headline(palette.ink),
                  ),
                  Text(
                    'يوميات الليل — دلوقتي ٩:٣٠ ومشهد «${now.label}» '
                    'على ${_arDec(liveTemp)}° في ركن الكتابة',
                    style: SukoonTypeScaleV26.caption(palette.muted),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            _ar(_notes.length),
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
              'مساء الكتابة بمشاهده',
              '${_ar(_transition)} د',
              'من العشا للكتابة على مهله — الانتقال القصير بيخلي '
                  'الركن يهدى معاك وانت بتكتب',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonSceneTransitionCurveV48(
              points: _points,
              currentHour: 21.5,
              transitionMinutes: _transition,
              onTransitionChanged: (m) => setState(() => _transition = m),
              onChanged: (pts) => setState(() => _points = pts),
              dark: true,
            ),
            _demoNote(
              'مشاهد المساء وحرارته بيانات تجريبية على سطح داكن.',
              dark: true,
            ),
          ],
        ),
      ),
      _section('دقائق الكتابة — أربع أسابيع وورقة مقارنة', dark: true),
      _card(
        dark: true,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'مدى ليلة الكتابة',
              '${_ar(_writeRange.start)}–${_ar(_writeRange.end)}',
              'دقيقة كتابة في الليلة — ورقة المقارنة بتحسب حصة كل '
                  'أسبوع لحد آخر كسر من المية',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonRangeCompareSheetV48(
              values: _writeRange,
              periods: <SukoonPeriodDataV48>[
                SukoonPeriodDataV48(label: 'الأسبوع ده', samples: _thisWeek),
                SukoonPeriodDataV48(
                  label: 'الأسبوع الماضي',
                  samples: _lastWeek,
                ),
                SukoonPeriodDataV48(label: 'من أسبوعين', samples: _twoWeeksAgo),
                SukoonPeriodDataV48(
                  label: 'من ثلاث أسابيع',
                  samples: _threeWeeksAgo,
                ),
              ],
              onChanged: (v) => setState(() => _writeRange = v),
              min: 0,
              max: 45,
              unitLabel: 'دقيقة',
              dark: true,
            ),
            _demoNote(
              'في المدى ده ${_ar(inNow)} ليلة من الأسبوع ده، '
              'و${_ar(inLast)} من الماضي، و${_ar(inTwo)} من أسبوعين، '
              'و${_ar(inThree)} من ثلاث أسابيع (بيانات تجريبية).',
              dark: true,
            ),
          ],
        ),
      ),
      _section('مدخلات الليلة', dark: true),
      if (_notes.isEmpty)
        _card(
          dark: true,
          Text(
            'مفيش مدخلات باينة — عاين التراجع في الجزيرة تحت وهترجع.',
            style: SukoonTypeScaleV26.body(palette.muted),
          ),
        )
      else
        for (final note in _notes)
          _deleteRow(
            title: note.title,
            detail: note.detail,
            onDelete: () => _removeNote(note),
            dark: true,
          ),
      const SizedBox(height: 16),
      SukoonUndoSwipePreviewV48(
        entries: _entries,
        onUndo: _undo,
        onRedo: _redo,
        dark: true,
      ),
      _demoNote(
        'حذف مدخلة مش نهائي — السحبة بتعاين اسمها قبل ما ترجع، '
        'وسيبة بدري بتلغي كل حاجة.',
        dark: true,
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Gen 9 room — all four new controls live on one page, light
// first then the same four on a dark section: scene
// transition curve, range compare sheet, room climate
// schedule, and the undo swipe-preview island kept in sync
// with a visible actions list — add an action, drag the
// island, and the preview names it before you commit.
// ---------------------------------------------------------------------------

class V48Gen9Screen extends StatefulWidget {
  const V48Gen9Screen({super.key, this.presetUndone = false});

  /// Starts with the newest action already undone, so the
  /// island's mini history shows its struck entry at once
  /// and a drag previews undoing the one before it.
  final bool presetUndone;
  @override
  State<V48Gen9Screen> createState() => _V48Gen9ScreenState();
}

class _V48Gen9ScreenState extends State<V48Gen9Screen> {
  // Sample data: today's scenes, edited live.
  List<SukoonScenePointV48> _points = _dayScenes();
  int _transition = 30;
  final List<SukoonRoomClimateV48> _rooms = _homeRooms();
  String _roomId = 'bedroom';
  // Sample data: weekly grocery spend range in EGP.
  RangeValues _spendRange = const RangeValues(700, 1400);

  // Dark section keeps its own state, so the two never fight.
  List<SukoonScenePointV48> _darkPoints = _dayScenes();
  int _darkTransition = 60;
  final List<SukoonRoomClimateV48> _darkRooms = _homeRooms();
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

  List<SukoonPeriodDataV48> get _periods => <SukoonPeriodDataV48>[
    SukoonPeriodDataV48(label: 'الشهر ده', samples: _thisMonth),
    SukoonPeriodDataV48(label: 'الشهر الماضي', samples: _lastMonth),
    SukoonPeriodDataV48(label: 'من شهرين', samples: _twoMonthsAgo),
    SukoonPeriodDataV48(label: 'من ثلاث شهور', samples: _threeMonthsAgo),
  ];

  // The actions list and the island share one entries list —
  // that is the whole sync demo: one source, two views, and
  // the drag preview reads the same next step.
  int _entrySeq = 3;
  late final List<SukoonUndoEntryV48> _entries = <SukoonUndoEntryV48>[
    SukoonUndoEntryV48(id: 'gen9-1', title: 'تشغيل نور الصالة على ٧٨٪'),
    SukoonUndoEntryV48(id: 'gen9-2', title: 'تثبيت المصروف'),
    SukoonUndoEntryV48(
      id: 'gen9-3',
      title: 'جدولة تهدئة غرفة النوم ٩:٣٠ مساءً',
      undone: widget.presetUndone,
    ),
  ];
  final List<SukoonUndoEntryV48> _darkEntries = <SukoonUndoEntryV48>[
    SukoonUndoEntryV48(id: 'gen9-dark-1', title: 'تعتيم غرفة النوم لليل'),
    SukoonUndoEntryV48(id: 'gen9-dark-2', title: 'انتقال «سهرة» خلال ٦٠ دقيقة'),
  ];

  void _addAction() {
    _entrySeq++;
    final room = _roomById(_rooms, _roomId);
    final now = _pointAt(_points, 14);
    setState(() {
      _pushEntry(
        _entries,
        SukoonUndoEntryV48(
          id: 'gen9-$_entrySeq',
          title:
              'إجراء جديد في «${room.name}» — مشهد «${now.label}» '
              'وانتقال ${_ar(_transition)} دقيقة',
        ),
      );
    });
    _snack(context, 'اتسجل الإجراء — اسحب في الجزيرة وعاينه قبل التأكيد');
  }

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    const darkPalette = SukoonV28Palette.darkPalette;
    final now = _pointAt(_points, 14);
    final darkNow = _pointAt(_darkPoints, 14);
    final liveTemp = SukoonSceneTransitionCurveV48.interpolatedTempAt(
      _points,
      14.5,
    );
    final darkLiveTemp = SukoonSceneTransitionCurveV48.interpolatedTempAt(
      _darkPoints,
      14.5,
    );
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
                    'الجيل التاسع كله',
                    style: SukoonTypeScaleV26.headline(palette.ink),
                  ),
                  Text(
                    '${_ar(SukoonControlAuditV48.controlNames.length)} '
                    'عناصر جديدة حية، فاتح وبعده داكن',
                    style: SukoonTypeScaleV26.caption(palette.muted),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '48',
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
              'منحنى المشاهد بانتقالاته',
              '${_arDec(liveTemp)}°',
              'دلوقتي ٢:٣٠ ظهرًا في مشهد «${now.label}» — اسحب النقاط '
                  'وبدّل وقت الانتقال وشوف الشريط',
            ),
            const SizedBox(height: 12),
            SukoonSceneTransitionCurveV48(
              points: _points,
              currentHour: 14.5,
              transitionMinutes: _transition,
              onTransitionChanged: (m) => setState(() => _transition = m),
              onChanged: (pts) => setState(() => _points = pts),
            ),
            const SizedBox(height: 28),
            _valueHead(
              'خريطة مناخ الغرف وجداولها',
              '${_arDec(room.temp)}°',
              '«${room.name}» — نور ${_ar(room.light * 100)}٪، '
                  'دفء ${_ar(room.warmth * 100)}٪، '
                  'صوت ${_ar(room.sound * 100)}٪، وجداول مفعّلة '
                  '${_ar(_enabledSlots(_rooms))} من ${_ar(_totalSlots(_rooms))}',
            ),
            const SizedBox(height: 12),
            SukoonRoomClimateScheduleV48(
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
              'مدى أربع فترات بورقة مقارنة',
              '${_ar(_spendRange.start)}–${_ar(_spendRange.end)}',
              'مصروف بقالة الأسبوع بالجنيه — افتح الورقة وجرّب مدى، '
                  'والحصص دايمًا مجموعها ١٠٠٪ بالظبط',
            ),
            const SizedBox(height: 12),
            SukoonRangeCompareSheetV48(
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
      _section('جزيرة التراجع — عاين السحبة قبل التأكيد'),
      _valueHead(
        'إجراءاتك',
        _ar(_liveCount(_entries)),
        'إجراء لسه شغال من ${_ar(_entries.length)} — زوّد واحد '
            'واسحب في الجزيرة، هتسمّيه قبل ما تسيب',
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
      SukoonUndoSwipePreviewV48(
        entries: _entries,
        onUndo: (id) => setState(() => _undoById(_entries, id)),
        onRedo: (id) => setState(() => _redoById(_entries, id)),
      ),
      _demoNote(
        'القايمة والجزيرة بيقروا من نفس الإجراءات — المعاينة '
        'بتوريك الخطوة الجاية، والتأكيد بس بعد ما تعدّي الحد.',
      ),
      // Dark section: the same four controls on a dark
      // surface, with their own state so nothing fights.
      _section('الجيل التاسع ليلًا'),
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
              'منحنى الانتقالات ليلًا',
              '${_arDec(darkLiveTemp)}°',
              'مشهد «${darkNow.label}» وانتقال ${_ar(_darkTransition)} '
                  'دقيقة على سطح داكن — اسحب النقاط زي ما هي',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonSceneTransitionCurveV48(
              points: _darkPoints,
              currentHour: 14.5,
              transitionMinutes: _darkTransition,
              onTransitionChanged: (m) => setState(() => _darkTransition = m),
              onChanged: (pts) => setState(() => _darkPoints = pts),
              dark: true,
            ),
            const SizedBox(height: 28),
            _valueHead(
              'خريطة الجداول ليلًا',
              '${_arDec(darkRoom.temp)}°',
              '«${darkRoom.name}» — نور ${_ar(darkRoom.light * 100)}٪، '
                  'دفء ${_ar(darkRoom.warmth * 100)}٪، '
                  'صوت ${_ar(darkRoom.sound * 100)}٪، وجداول مفعّلة '
                  '${_ar(_enabledSlots(_darkRooms))} من '
                  '${_ar(_totalSlots(_darkRooms))}',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonRoomClimateScheduleV48(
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
              'ورقة مقارنة أربع فترات ليلًا',
              '${_ar(_darkSpendRange.start)}–${_ar(_darkSpendRange.end)}',
              'مصروف بقالة الأسبوع بالجنيه — نفس الأربع شهور، سطح داكن',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonRangeCompareSheetV48(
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
              'جزيرة المعاينة ليلًا',
              _ar(_liveCount(_darkEntries)),
              'إجراء لسه شغال من ${_ar(_darkEntries.length)} — '
                  'اسحب وعاين قبل ما تأكد، واحد واحد',
              dark: true,
            ),
            const SizedBox(height: 16),
            SukoonUndoSwipePreviewV48(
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
