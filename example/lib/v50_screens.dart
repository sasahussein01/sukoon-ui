import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v50 demo — controls generation 11. Each v49
// editor grows one more dimension: the scene curve's
// island is LIVE (it breathes with the current scene and
// counts down to the next); the four-period compare
// exports a real file object (name + content + mime) the
// host can save or share; copying a room schedule first
// shows the DIFF — what will change — before it lands;
// and the undo island previews THREE stages (one, two,
// three steps) as the drag deepens. Recomposed here from
// the remaining textual kits of v37: social travel,
// language, kitchen (dark). Solid calm surfaces,
// functional glass only for island/sheet, one sage
// accent, gold seed micro, no glow, no gradient, no
// emoji icons. Headers vary per screen on purpose
// (live-island headline + 50 / travellers count / words
// numeral / night-kitchen eyebrow / audit count) — the
// controls are the content, never a text ledger. Arabic
// RTL, realistic copy, sample data declared in place
// beside each control it feeds, counts derived from
// those lists, simulated data labelled as simulated.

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

/// The day as scenes; the live island rides the curve and
/// counts down to the next scene. Sample data: Cairo winter.
List<SukoonScenePointV49> _dayScenes() => <SukoonScenePointV49>[
  SukoonScenePointV49(label: 'نوم', hour: 0, temp: 16.0),
  SukoonScenePointV49(label: 'صباح', hour: 6, temp: 17.5),
  SukoonScenePointV49(label: 'عمل', hour: 9, temp: 19.5),
  SukoonScenePointV49(label: 'عصر', hour: 15, temp: 25.5),
  SukoonScenePointV49(label: 'سهرة', hour: 18, temp: 21.0),
  SukoonScenePointV49(label: 'نوم', hour: 22, temp: 17.0),
];

/// The point nearest [hour] — read off the edited curve itself.
SukoonScenePointV49 _pointAt(List<SukoonScenePointV49> points, int hour) {
  var best = points.first;
  for (final p in points) {
    if ((p.hour - hour).abs() < (best.hour - hour).abs()) best = p;
  }
  return best;
}

/// The first scene strictly after [hour], wrapping to the
/// day's first scene — what the island preview announces.
SukoonScenePointV49 _nextPoint(List<SukoonScenePointV49> points, double hour) {
  final sorted = <SukoonScenePointV49>[...points]
    ..sort((a, b) => a.hour.compareTo(b.hour));
  for (final p in sorted) {
    if (p.hour > hour) return p;
  }
  return sorted.first;
}

/// Rooms of the flat, each with its own schedule — copying
/// one onto another first shows the diff of what changes.
/// Sample data: light/warmth run ٠–١, slots are the
/// moments that room's climate applies.
List<SukoonRoomScheduleV49> _homeRooms() => <SukoonRoomScheduleV49>[
  SukoonRoomScheduleV49(
    id: 'living',
    name: 'الصالة',
    light: 0.78,
    warmth: 0.52,
    schedule: <SukoonScheduleSlotV49>[
      SukoonScheduleSlotV49(label: 'صباح', hour: 7, minute: 0, enabled: true),
      SukoonScheduleSlotV49(label: 'سهرة', hour: 18, minute: 0, enabled: true),
      SukoonScheduleSlotV49(
        label: 'تهدئة',
        hour: 22,
        minute: 0,
        enabled: false,
      ),
    ],
  ),
  SukoonRoomScheduleV49(
    id: 'kitchen',
    name: 'المطبخ',
    light: 0.92,
    warmth: 0.38,
    schedule: <SukoonScheduleSlotV49>[
      SukoonScheduleSlotV49(label: 'فطار', hour: 6, minute: 30, enabled: true),
      SukoonScheduleSlotV49(label: 'عشا', hour: 19, minute: 0, enabled: true),
    ],
  ),
  SukoonRoomScheduleV49(
    id: 'bedroom',
    name: 'غرفة النوم',
    light: 0.26,
    warmth: 0.84,
    schedule: <SukoonScheduleSlotV49>[
      SukoonScheduleSlotV49(
        label: 'تهدئة',
        hour: 21,
        minute: 30,
        enabled: true,
      ),
      SukoonScheduleSlotV49(label: 'نوم', hour: 23, minute: 0, enabled: true),
      SukoonScheduleSlotV49(
        label: 'استيقاظ',
        hour: 6,
        minute: 0,
        enabled: false,
      ),
    ],
  ),
  SukoonRoomScheduleV49(
    id: 'office',
    name: 'المكتب',
    light: 0.86,
    warmth: 0.3,
    schedule: <SukoonScheduleSlotV49>[
      SukoonScheduleSlotV49(label: 'شغل', hour: 9, minute: 0, enabled: true),
      SukoonScheduleSlotV49(label: 'راحة', hour: 14, minute: 0, enabled: false),
      SukoonScheduleSlotV49(
        label: 'إغلاق',
        hour: 17,
        minute: 30,
        enabled: false,
      ),
    ],
  ),
];

int _enabledSlots(List<SukoonRoomScheduleV49> rooms) =>
    rooms.fold(0, (sum, r) => sum + r.schedule.where((s) => s.enabled).length);

int _totalSlots(List<SukoonRoomScheduleV49> rooms) =>
    rooms.fold(0, (sum, r) => sum + r.schedule.length);

/// Honest file receipt: name and line count read off the
/// exported file object itself — saving/sharing it is the
/// host app's job, said out loud.
void _fileReceipt(BuildContext context, SukoonExportFileV50 file) {
  final lines = file.content.trim().isEmpty
      ? 0
      : file.content.trim().split('\n').length;
  _snack(
    context,
    'اتجهز ملف ${file.filename} — ${_ar(lines)} سطر، '
    'والمضيف يقدر يحفظه أو يشاركه',
  );
}

// Undo three-stage bookkeeping. The island previews one
// step, then two, then three («ثلاث خطوات») as the drag
// deepens; undo marks the newest live entries undone and
// redo brings back the oldest undone ones, so any list
// beside it stays one source of truth. Adding a fresh
// action clears the undone tail, like every real stack.

int _undoSteps(List<SukoonUndoEntryV49> entries, int steps) {
  var done = 0;
  for (var i = entries.length - 1; i >= 0 && done < steps; i--) {
    if (!entries[i].undone) {
      entries[i] = SukoonUndoEntryV49(label: entries[i].label, undone: true);
      done++;
    }
  }
  return done;
}

int _redoSteps(List<SukoonUndoEntryV49> entries, int steps) {
  var done = 0;
  for (var i = 0; i < entries.length && done < steps; i++) {
    if (entries[i].undone) {
      entries[i] = SukoonUndoEntryV49(label: entries[i].label, undone: false);
      done++;
    }
  }
  return done;
}

void _pushEntry(List<SukoonUndoEntryV49> entries, SukoonUndoEntryV49 entry) {
  entries.removeWhere((e) => e.undone);
  entries.add(entry);
}

int _liveCount(List<SukoonUndoEntryV49> entries) =>
    entries.where((e) => !e.undone).length;

/// One action row beside the island: live rows read solid,
/// undone rows stay visible, quiet and struck through.
Widget _actionRow(SukoonUndoEntryV49 entry, {bool dark = false}) {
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
              entry.label,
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
/// a deep drag can take it back with the two steps before it.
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
// Hub — live-island headline with the 50 on the end side,
// live scene curve hero (the island rides the curve and
// counts down to the next scene), three-stage undo island
// demo with a live add-action button, nav cards to the
// recomposed v37 kits, gen11, v49.
// ---------------------------------------------------------------------------

class V50HubScreen extends StatefulWidget {
  const V50HubScreen({super.key, required this.onOpenV49});
  final VoidCallback onOpenV49;
  @override
  State<V50HubScreen> createState() => _V50HubScreenState();
}

class _V50HubScreenState extends State<V50HubScreen> {
  // Sample data: today's scenes, edited live in the hero.
  List<SukoonScenePointV49> _points = _dayScenes();
  bool _islandLive = true;

  // Sample data: actions already taken today; the drag
  // previews one, two, then three undo steps in stages.
  final List<SukoonUndoEntryV49> _entries = <SukoonUndoEntryV49>[
    SukoonUndoEntryV49(label: 'تشغيل نور الصالة على ٧٨٪', undone: false),
    SukoonUndoEntryV49(label: 'نسخ جدول الصالة إلى المكتب', undone: false),
    SukoonUndoEntryV49(label: 'تصدير مقارنة المصروف كملف', undone: false),
    SukoonUndoEntryV49(
      label: 'تأكيد مشهد «سهرة» الساعة ٦ مساءً',
      undone: false,
    ),
  ];

  void _addAction() {
    final next = _nextPoint(_points, 14.5);
    setState(() {
      _pushEntry(
        _entries,
        SukoonUndoEntryV49(
          label: 'متابعة مشهد «${next.label}» في الجزيرة الحية',
          undone: false,
        ),
      );
    });
    _snack(context, 'اتسجل الإجراء — اسحب أعمق في الجزيرة وارجع ثلاث خطوات');
  }

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    final now = _pointAt(_points, 12);
    final next = _nextPoint(_points, 14.5);
    return _page(<Widget>[
      Row(
        children: <Widget>[
          SukoonSeedMarkV26(size: 9, color: palette.seed),
          const SizedBox(width: 8),
          Text(
            'الجيل الحادي عشر — جزيرة عايشة',
            style: SukoonTypeScaleV26.caption(palette.muted),
          ),
          const Spacer(),
          Text(
            '٤ عناصر جديدة',
            style: SukoonTypeScaleV26.caption(palette.accent),
          ),
        ],
      ),
      const SizedBox(height: 18),
      // Headline leads, the 50 closes the line.
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'الجزيرة عايشة\nمع المشهد',
                  style: SukoonTypeScaleV26.headline(palette.ink),
                ),
                const SizedBox(height: 10),
                Text(
                  'جزيرة حية بتعدّ للي جاي، ومقارنة بتتصدّر كملف حقيقي، ونسخ جدول بيوريك الفرق قبل ما يتنفذ، وتراجع بثلاث مراحل في سحبة واحدة.',
                  style: SukoonTypeScaleV26.body(palette.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Text(
            '50',
            style: SukoonTypeScaleV26.display(palette.accent)
                .copyWith(fontSize: 76, height: 1),
          ),
        ],
      ),
      const SizedBox(height: 28),
      // Live curve hero: the control IS the hero.
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'منحنى المشاهد والجزيرة الحية',
              '${_arDec(next.temp)}°',
              'دلوقتي ٢:٣٠ ظهرًا في مشهد «${now.label}» — الجزيرة '
                  'عايشة معاه وبتعدّ لمشهد «${next.label}» الساعة '
                  '${_ar(next.hour)}',
            ),
            const SizedBox(height: 12),
            SukoonLiveSceneIslandCurveV50(
              points: _points,
              currentHour: 14.5,
              onChanged: (pts) => setState(() => _points = pts),
              transitionMinutes: 30,
              dark: false,
            ),
            _demoNote(
              'مشاهد اليوم وحرارته بيانات تجريبية ليوم شتا في القاهرة — '
              'اسحب نقطة وشوف الجزيرة الحية بتتحدث معاك.',
            ),
            const SizedBox(height: 20),
            SukoonSeedToggleV40(
              value: _islandLive,
              onChanged: (v) => setState(() => _islandLive = v),
              label: 'الجزيرة الحية شغالة',
              note: 'بتفضل باينة وبتعدّ للمشهد اللي جاي طول اليوم',
            ),
          ],
        ),
      ),
      _section('جزيرة التراجع — ثلاث مراحل'),
      _valueHead(
        'إجراءات النهاردة',
        _ar(_liveCount(_entries)),
        'إجراء لسه شغال من ${_ar(_entries.length)} — كل ما تسحب '
            'أعمق، المعاينة بتكبر: خطوة، خطوتين، ثلاث خطوات',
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
      SukoonUndoSwipePreview3V50(
        entries: _entries,
        onUndoSteps: (n) => setState(() => _undoSteps(_entries, n)),
        onRedoSteps: (n) => setState(() => _redoSteps(_entries, n)),
        dark: false,
      ),
      _demoNote(
        'المعاينة بتسمّي اللي هيتراجع عنه في كل مرحلة قبل ما '
        'تسيب صباعك — والإفلات بيأكد المرحلة اللي وصلتها.',
      ),
      _section('ثلاثي v37 النصي — اتركّب من جديد بالعناصر'),
      _navCard(
        context,
        icon: Icons.groups_rounded,
        label: 'سفر جماعي',
        note: 'يوم رحلة حي ومصروف بيتصدّر كملف وتسوية بثلاث مراحل',
        onTap: () => _push(context, 'سفر جماعي', const V50SocialTravelScreen()),
      ),
      _navCard(
        context,
        icon: Icons.translate_rounded,
        label: 'تعلم لغة',
        note: 'دقائق مذاكرة أربع أسابيع وجداول جلسات بفرق قبل النسخ',
        onTap: () => _push(context, 'تعلم لغة', const V50LanguageScreen()),
      ),
      _navCard(
        context,
        icon: Icons.soup_kitchen_rounded,
        label: 'مطبخ الليل',
        note: 'مكونات بتتشال وترجع، وجداول مطبخ على سطح داكن هادي',
        onTap: () => _push(
          context,
          'مطبخ الليل',
          const V50KitchenDarkScreen(),
          dark: true,
        ),
      ),
      _navCard(
        context,
        icon: Icons.dashboard_customize_rounded,
        label: 'كل عناصر الجيل الحادي عشر',
        note: 'الأربعة كلهم حيين، فاتح وداكن، والتراجع ثلاث مراحل',
        onTap: () =>
            _push(context, 'كل عناصر الجيل الحادي عشر', const V50Gen11Screen()),
      ),
      _navCard(
        context,
        icon: Icons.history_rounded,
        label: 'مركز v49 — الجيل العاشر',
        note: 'معاينة المشهد اللي جاي وتصدير الجدول ونسخ الجداول وخطوتين',
        onTap: widget.onOpenV49,
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Social travel (v37 textual kit recomposed) — travellers
// count header derived from the declared friends list,
// the trip day as a live-island curve, shared spend across
// four trips exported as a file, hotel-room schedules
// copied with a diff preview, and settlement actions in
// the three-stage undo island.
// ---------------------------------------------------------------------------

/// The trip day as scenes. Sample data: a winter day trip
/// out of Cairo, temperatures in degrees.
List<SukoonScenePointV49> _tripScenes() => <SukoonScenePointV49>[
  SukoonScenePointV49(label: 'نوم', hour: 0, temp: 15.0),
  SukoonScenePointV49(label: 'فطار', hour: 7, temp: 17.0),
  SukoonScenePointV49(label: 'طريق', hour: 9, temp: 19.0),
  SukoonScenePointV49(label: 'جولة', hour: 13, temp: 24.5),
  SukoonScenePointV49(label: 'غروب', hour: 17, temp: 21.5),
  SukoonScenePointV49(label: 'سهرة', hour: 20, temp: 16.5),
];

/// Hotel rooms with their own schedules. Sample data.
List<SukoonRoomScheduleV49> _hotelRooms() => <SukoonRoomScheduleV49>[
  SukoonRoomScheduleV49(
    id: 'room-a',
    name: 'غرفة أحمد',
    light: 0.7,
    warmth: 0.45,
    schedule: <SukoonScheduleSlotV49>[
      SukoonScheduleSlotV49(label: 'صحيان', hour: 7, minute: 0, enabled: true),
      SukoonScheduleSlotV49(label: 'رجوع', hour: 18, minute: 30, enabled: true),
      SukoonScheduleSlotV49(label: 'نوم', hour: 23, minute: 0, enabled: false),
    ],
  ),
  SukoonRoomScheduleV49(
    id: 'room-b',
    name: 'غرفة سارة',
    light: 0.55,
    warmth: 0.6,
    schedule: <SukoonScheduleSlotV49>[
      SukoonScheduleSlotV49(label: 'صحيان', hour: 6, minute: 30, enabled: true),
      SukoonScheduleSlotV49(label: 'نوم', hour: 22, minute: 30, enabled: true),
    ],
  ),
  SukoonRoomScheduleV49(
    id: 'room-c',
    name: 'غرفة كريم',
    light: 0.85,
    warmth: 0.3,
    schedule: <SukoonScheduleSlotV49>[
      SukoonScheduleSlotV49(label: 'صحيان', hour: 8, minute: 0, enabled: false),
      SukoonScheduleSlotV49(label: 'رجوع', hour: 19, minute: 0, enabled: true),
      SukoonScheduleSlotV49(label: 'سهرة', hour: 21, minute: 0, enabled: true),
    ],
  ),
];

class V50SocialTravelScreen extends StatefulWidget {
  const V50SocialTravelScreen({super.key});
  @override
  State<V50SocialTravelScreen> createState() => _V50SocialTravelScreenState();
}

class _V50SocialTravelScreenState extends State<V50SocialTravelScreen> {
  // Sample data: who is actually on this trip. The header
  // count is this list's length, nothing else.
  static const List<String> _friends = <String>['أحمد', 'سارة', 'كريم', 'منى'];

  List<SukoonScenePointV49> _points = _tripScenes();
  List<SukoonRoomScheduleV49> _rooms = _hotelRooms();
  bool _splitEven = true;
  int _filesExported = 0;

  // Sample data: shared spend per day, EGP, four trips.
  static const List<double> _thisTrip = <double>[
    420,
    560,
    640,
    780,
    910,
    1050,
    1240,
    1480,
  ];
  static const List<double> _lastTrip = <double>[
    380,
    500,
    590,
    710,
    830,
    960,
    1120,
    1330,
  ];
  static const List<double> _twoTripsAgo = <double>[
    330,
    440,
    520,
    630,
    740,
    860,
    1010,
    1200,
  ];
  static const List<double> _threeTripsAgo = <double>[
    290,
    390,
    470,
    560,
    660,
    770,
    900,
    1070,
  ];

  List<SukoonPeriodDataV49> get _periods => <SukoonPeriodDataV49>[
    SukoonPeriodDataV49(label: 'الرحلة دي', values: _thisTrip),
    SukoonPeriodDataV49(label: 'الرحلة اللي فاتت', values: _lastTrip),
    SukoonPeriodDataV49(label: 'من رحلتين', values: _twoTripsAgo),
    SukoonPeriodDataV49(label: 'من ثلاث رحلات', values: _threeTripsAgo),
  ];

  // Sample data: settlement actions already taken.
  final List<SukoonUndoEntryV49> _entries = <SukoonUndoEntryV49>[
    SukoonUndoEntryV49(label: 'تقسيم عشا أول يوم على الأربعة', undone: false),
    SukoonUndoEntryV49(label: 'حجز عربية الرجوع', undone: false),
    SukoonUndoEntryV49(label: 'تأكيد صحيان ٧ الصبح للجولة', undone: false),
  ];

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    final now = _pointAt(_points, 14);
    final next = _nextPoint(_points, 14.5);
    return _page(<Widget>[
      // Travellers-count header: numeral first this time.
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            _ar(_friends.length),
            style: SukoonTypeScaleV26.display(palette.accent)
                .copyWith(fontSize: 76, height: 1),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'أصحاب على\nطريق واحد',
                  style: SukoonTypeScaleV26.headline(palette.ink),
                ),
                const SizedBox(height: 10),
                Text(
                  '${_friends.join('، ')} — يوم الرحلة حي في الجزيرة، '
                  'والمصروف المشترك بيتصدّر كملف، والتسوية بترجع '
                  'بثلاث مراحل. الأسماء بيانات تجريبية.',
                  style: SukoonTypeScaleV26.body(palette.muted),
                ),
              ],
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
              'يوم الرحلة والجزيرة الحية',
              '${_arDec(next.temp)}°',
              'إحنا في «${now.label}» — اللي جاي «${next.label}» '
                  'الساعة ${_ar(next.hour)}، والجزيرة بتعدّ له '
                  'وإحنا في الطريق',
            ),
            const SizedBox(height: 12),
            SukoonLiveSceneIslandCurveV50(
              points: _points,
              currentHour: 14.5,
              onChanged: (pts) => setState(() => _points = pts),
              transitionMinutes: 15,
              dark: false,
            ),
            _demoNote(
              'مشاهد الرحلة وحرارتها بيانات تجريبية — عدّل نقطة '
              'وهتلاقي الجزيرة الحية اتحدثت في نفس اللحظة.',
            ),
            const SizedBox(height: 20),
            SukoonSeedToggleV40(
              value: _splitEven,
              onChanged: (v) => setState(() => _splitEven = v),
              label: 'التقسيم بالتساوي',
              note: 'كل مصروف مشترك بيتقسم على الأربعة زي بعض',
            ),
          ],
        ),
      ),
      _section('المصروف المشترك — أربع رحلات وملف'),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'مصروف اليوم المشترك بالجنيه',
              _ar(_filesExported),
              'ملف اتصدّر لحد دلوقتي — قارن الأربع رحلات وصدّر '
                  'النتيجة كملف جاهز يتبعت للجروب',
            ),
            const SizedBox(height: 12),
            SukoonRangeCompareFileV50(
              periods: _periods,
              min: 200,
              max: 1600,
              unit: 'ج.م',
              onExportFile: (file) {
                setState(() => _filesExported++);
                _fileReceipt(context, file);
              },
              dark: false,
            ),
            _demoNote(
              'أرقام الرحلات بيانات تجريبية معلنة — والملف بيطلع '
              'من نفس الأرقام اللي شايفها.',
            ),
          ],
        ),
      ),
      _section('غرف الفندق — نسخ بفرق باين'),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'جداول غرف الفندق',
              '${_ar(_enabledSlots(_rooms))}/${_ar(_totalSlots(_rooms))}',
              'انسخ جدول غرفة لغرفة تانية — وقبل ما يتنفذ، '
                  'هتشوف الفرق: إيه هيتضاف وإيه هيتشال',
            ),
            const SizedBox(height: 12),
            SukoonRoomScheduleCopyDiffV50(
              rooms: _rooms,
              onChanged: (rooms) => setState(() => _rooms = rooms),
              dark: false,
            ),
            _demoNote('الغرف وجداولها بيانات تجريبية لفندق في الطريق.'),
          ],
        ),
      ),
      _section('التسوية — التراجع ثلاث مراحل'),
      _valueHead(
        'إجراءات تسوية شغالة',
        _ar(_liveCount(_entries)),
        'من ${_ar(_entries.length)} — اسحب أعمق في الجزيرة '
            'والغي آخر ثلاث إجراءات مرة واحدة',
      ),
      const SizedBox(height: 16),
      for (final entry in _entries) _actionRow(entry),
      const SizedBox(height: 6),
      SukoonUndoSwipePreview3V50(
        entries: _entries,
        onUndoSteps: (n) => setState(() => _undoSteps(_entries, n)),
        onRedoSteps: (n) => setState(() => _redoSteps(_entries, n)),
        dark: false,
      ),
      _demoNote(
        'كل مرحلة سحب بتسمّي إجراءاتها قبل التأكيد — '
        'مفيش تسوية بتتلغي بالغلط.',
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Language (v37 textual kit recomposed) — words numeral
// header derived from the declared word list, study
// minutes across four weeks exported as a file, study-room
// schedules copied with a diff, the study day on the live
// island curve, and saved words in the three-stage island.
// ---------------------------------------------------------------------------

/// The study day as scenes. Sample data.
List<SukoonScenePointV49> _studyScenes() => <SukoonScenePointV49>[
  SukoonScenePointV49(label: 'نوم', hour: 0, temp: 16.0),
  SukoonScenePointV49(label: 'كلمات', hour: 7, temp: 18.0),
  SukoonScenePointV49(label: 'استماع', hour: 10, temp: 20.0),
  SukoonScenePointV49(label: 'محادثة', hour: 15, temp: 23.5),
  SukoonScenePointV49(label: 'مراجعة', hour: 19, temp: 21.5),
  SukoonScenePointV49(label: 'نوم', hour: 22, temp: 15.5),
];

/// Study corners with session schedules. Sample data.
List<SukoonRoomScheduleV49> _studyRooms() => <SukoonRoomScheduleV49>[
  SukoonRoomScheduleV49(
    id: 'desk',
    name: 'المكتب',
    light: 0.88,
    warmth: 0.35,
    schedule: <SukoonScheduleSlotV49>[
      SukoonScheduleSlotV49(label: 'كلمات', hour: 7, minute: 0, enabled: true),
      SukoonScheduleSlotV49(
        label: 'محادثة',
        hour: 15,
        minute: 0,
        enabled: true,
      ),
      SukoonScheduleSlotV49(
        label: 'مراجعة',
        hour: 19,
        minute: 0,
        enabled: false,
      ),
    ],
  ),
  SukoonRoomScheduleV49(
    id: 'corner',
    name: 'ركن القراءة',
    light: 0.6,
    warmth: 0.7,
    schedule: <SukoonScheduleSlotV49>[
      SukoonScheduleSlotV49(label: 'قراءة', hour: 8, minute: 0, enabled: true),
      SukoonScheduleSlotV49(
        label: 'مراجعة',
        hour: 20,
        minute: 0,
        enabled: true,
      ),
    ],
  ),
  SukoonRoomScheduleV49(
    id: 'living',
    name: 'الصالة',
    light: 0.75,
    warmth: 0.5,
    schedule: <SukoonScheduleSlotV49>[
      SukoonScheduleSlotV49(
        label: 'استماع',
        hour: 10,
        minute: 0,
        enabled: true,
      ),
      SukoonScheduleSlotV49(label: 'فيلم', hour: 21, minute: 0, enabled: false),
    ],
  ),
];

class V50LanguageScreen extends StatefulWidget {
  const V50LanguageScreen({super.key});
  @override
  State<V50LanguageScreen> createState() => _V50LanguageScreenState();
}

class _V50LanguageScreenState extends State<V50LanguageScreen> {
  // Sample data: words saved this week, declared here;
  // the header numeral is this list's length. Deleting
  // one lands in the undo island below.
  final List<String> _words = <String>[
    'هدوء — calm',
    'رحلة — journey',
    'مذاكرة — study',
    'صديق — friend',
    'غروب — sunset',
  ];

  List<SukoonScenePointV49> _points = _studyScenes();
  List<SukoonRoomScheduleV49> _rooms = _studyRooms();
  bool _dailyReminder = true;
  int _filesExported = 0;

  // Sample data: study minutes per day, four weeks.
  static const List<double> _thisWeek = <double>[
    15,
    22,
    28,
    35,
    44,
    52,
    63,
    78,
  ];
  static const List<double> _lastWeek = <double>[
    12,
    18,
    24,
    30,
    38,
    46,
    55,
    68,
  ];
  static const List<double> _twoWeeksAgo = <double>[
    10,
    15,
    20,
    26,
    33,
    40,
    48,
    59,
  ];
  static const List<double> _threeWeeksAgo = <double>[
    8,
    12,
    16,
    21,
    27,
    34,
    41,
    50,
  ];

  List<SukoonPeriodDataV49> get _periods => <SukoonPeriodDataV49>[
    SukoonPeriodDataV49(label: 'الأسبوع ده', values: _thisWeek),
    SukoonPeriodDataV49(label: 'الأسبوع الماضي', values: _lastWeek),
    SukoonPeriodDataV49(label: 'من أسبوعين', values: _twoWeeksAgo),
    SukoonPeriodDataV49(label: 'من ثلاث أسابيع', values: _threeWeeksAgo),
  ];

  // Sample data: learning actions already taken.
  final List<SukoonUndoEntryV49> _entries = <SukoonUndoEntryV49>[
    SukoonUndoEntryV49(label: 'إنهاء جلسة محادثة ١٥ دقيقة', undone: false),
    SukoonUndoEntryV49(label: 'نسخ جدول المكتب لركن القراءة', undone: false),
  ];

  void _dropWord(String word) {
    setState(() {
      _words.remove(word);
      _pushEntry(
        _entries,
        SukoonUndoEntryV49(label: 'حذف كلمة: $word', undone: false),
      );
    });
    _snack(context, 'اتشالت الكلمة — التراجع في الجزيرة تحت');
  }

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    final now = _pointAt(_points, 12);
    final next = _nextPoint(_points, 14.5);
    return _page(<Widget>[
      // Words numeral on the end side this time.
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'لغة بتتبني\nكلمة كلمة',
                  style: SukoonTypeScaleV26.headline(palette.ink),
                ),
                const SizedBox(height: 10),
                Text(
                  'جلسات اليوم حية في الجزيرة، ودقائق المذاكرة '
                  'بتتقارن أربع أسابيع وتتصدّر كملف، وجداول '
                  'الجلسات بتتنسخ بفرق باين قبل التنفيذ.',
                  style: SukoonTypeScaleV26.body(palette.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                _ar(_words.length),
                style: SukoonTypeScaleV26.display(palette.accent)
                    .copyWith(fontSize: 76, height: 1),
              ),
              Text(
                'كلمات الأسبوع',
                style: SukoonTypeScaleV26.caption(palette.muted),
              ),
            ],
          ),
        ],
      ),
      const SizedBox(height: 28),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'يوم المذاكرة والجزيرة الحية',
              '${_arDec(next.temp)}°',
              'إحنا في جلسة «${now.label}» — اللي جاي '
                  '«${next.label}» والجزيرة بتعدّ لها الساعة '
                  '${_ar(next.hour)}',
            ),
            const SizedBox(height: 12),
            SukoonLiveSceneIslandCurveV50(
              points: _points,
              currentHour: 14.5,
              onChanged: (pts) => setState(() => _points = pts),
              transitionMinutes: 30,
              dark: false,
            ),
            _demoNote(
              'جلسات اليوم وحرارتها بيانات تجريبية — الحرارة هنا '
              'حرارة الغرفة، مش صعوبة الدرس.',
            ),
            const SizedBox(height: 20),
            SukoonSeedToggleV40(
              value: _dailyReminder,
              onChanged: (v) => setState(() => _dailyReminder = v),
              label: 'تذكير الجلسة اليومية',
              note: 'الجزيرة الحية بتفكرك قبل كل جلسة بشوية',
            ),
          ],
        ),
      ),
      _section('دقائق المذاكرة — أربع أسابيع وملف'),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'دقائق مذاكرة اليوم',
              _ar(_filesExported),
              'ملف اتصدّر لحد دلوقتي — قارن الأربع أسابيع '
                  'وصدّر تقدمك كملف تحتفظ بيه',
            ),
            const SizedBox(height: 12),
            SukoonRangeCompareFileV50(
              periods: _periods,
              min: 0,
              max: 90,
              unit: 'دقيقة',
              onExportFile: (file) {
                setState(() => _filesExported++);
                _fileReceipt(context, file);
              },
              dark: false,
            ),
            _demoNote('دقائق الأسابيع بيانات تجريبية معلنة.'),
          ],
        ),
      ),
      _section('أركان المذاكرة — نسخ بفرق باين'),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'جداول جلسات الأركان',
              '${_ar(_enabledSlots(_rooms))}/${_ar(_totalSlots(_rooms))}',
              'انسخ جدول ركن لركن تاني — والفرق بيبان قبل '
                  'ما أي جلسة تتغير',
            ),
            const SizedBox(height: 12),
            SukoonRoomScheduleCopyDiffV50(
              rooms: _rooms,
              onChanged: (rooms) => setState(() => _rooms = rooms),
              dark: false,
            ),
            _demoNote('الأركان وجداولها بيانات تجريبية.'),
          ],
        ),
      ),
      _section('كلمات الأسبوع — التراجع ثلاث مراحل'),
      _valueHead(
        'كلمات محفوظة',
        _ar(_words.length),
        'احذف أي كلمة وهتلاقي طريقها لجزيرة التراجع — '
            'سحبة عميقة بترجع آخر ثلاث حاجات مرة واحدة',
      ),
      const SizedBox(height: 16),
      if (_words.isEmpty)
        Text(
          'مفيش كلمات محفوظة — ابدأ من جلسة الكلمات.',
          style: SukoonTypeScaleV26.body(palette.muted),
        )
      else
        for (final word in _words)
          _deleteRow(
            title: word,
            detail: 'كلمة تجريبية معلنة في العرض ده',
            onDelete: () => _dropWord(word),
          ),
      const SizedBox(height: 6),
      for (final entry in _entries) _actionRow(entry),
      const SizedBox(height: 6),
      SukoonUndoSwipePreview3V50(
        entries: _entries,
        onUndoSteps: (n) => setState(() => _undoSteps(_entries, n)),
        onRedoSteps: (n) => setState(() => _redoSteps(_entries, n)),
        dark: false,
      ),
      _demoNote(
        'حذف كلمة مش نهاية العالم — المعاينة بتسمّي اللي '
        'هيرجع في كل مرحلة قبل التأكيد.',
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Kitchen (dark, v37 textual kit recomposed) — night
// header, ingredients as deletable rows feeding the
// three-stage undo island, kitchen schedules copied with
// a diff on a dark surface, ingredient spend across four
// weeks exported as a file, and the cooking day riding
// the live island curve. All on a dark page.
// ---------------------------------------------------------------------------

/// The cooking day as scenes. Sample data: kitchen warmth
/// through the day, degrees.
List<SukoonScenePointV49> _kitchenScenes() => <SukoonScenePointV49>[
  SukoonScenePointV49(label: 'هدوء', hour: 0, temp: 17.0),
  SukoonScenePointV49(label: 'فطار', hour: 7, temp: 20.0),
  SukoonScenePointV49(label: 'تحضير', hour: 11, temp: 23.0),
  SukoonScenePointV49(label: 'غدا', hour: 14, temp: 26.5),
  SukoonScenePointV49(label: 'عشا', hour: 19, temp: 24.0),
  SukoonScenePointV49(label: 'تهدئة', hour: 22, temp: 19.0),
];

/// Kitchen corners with their schedules. Sample data.
List<SukoonRoomScheduleV49> _kitchenRooms() => <SukoonRoomScheduleV49>[
  SukoonRoomScheduleV49(
    id: 'kitchen',
    name: 'المطبخ',
    light: 0.92,
    warmth: 0.55,
    schedule: <SukoonScheduleSlotV49>[
      SukoonScheduleSlotV49(label: 'فطار', hour: 7, minute: 0, enabled: true),
      SukoonScheduleSlotV49(label: 'غدا', hour: 14, minute: 0, enabled: true),
      SukoonScheduleSlotV49(label: 'عشا', hour: 19, minute: 30, enabled: true),
    ],
  ),
  SukoonRoomScheduleV49(
    id: 'pantry',
    name: 'المخزن',
    light: 0.4,
    warmth: 0.25,
    schedule: <SukoonScheduleSlotV49>[
      SukoonScheduleSlotV49(label: 'جرد', hour: 10, minute: 0, enabled: false),
      SukoonScheduleSlotV49(label: 'طلبات', hour: 17, minute: 0, enabled: true),
    ],
  ),
  SukoonRoomScheduleV49(
    id: 'dining',
    name: 'السفرة',
    light: 0.68,
    warmth: 0.72,
    schedule: <SukoonScheduleSlotV49>[
      SukoonScheduleSlotV49(label: 'غدا', hour: 14, minute: 30, enabled: true),
      SukoonScheduleSlotV49(label: 'شاي', hour: 17, minute: 30, enabled: true),
      SukoonScheduleSlotV49(label: 'عشا', hour: 20, minute: 0, enabled: false),
    ],
  ),
];

class V50KitchenDarkScreen extends StatefulWidget {
  const V50KitchenDarkScreen({super.key});
  @override
  State<V50KitchenDarkScreen> createState() => _V50KitchenDarkScreenState();
}

class _V50KitchenDarkScreenState extends State<V50KitchenDarkScreen> {
  // Sample data: tonight's ingredients, declared here;
  // removing one lands in the undo island below.
  final List<String> _ingredients = <String>[
    'طماطم — ٥٠٠ جرام',
    'رز — ٤٠٠ جرام',
    'فراخ — كيلو',
    'ليمون — ٣ حبات',
  ];

  List<SukoonScenePointV49> _points = _kitchenScenes();
  List<SukoonRoomScheduleV49> _rooms = _kitchenRooms();
  bool _nightQuiet = true;
  int _filesExported = 0;

  // Sample data: ingredient spend per week, EGP.
  static const List<double> _thisWeek = <double>[
    310,
    420,
    510,
    630,
    760,
    900,
    1060,
    1250,
  ];
  static const List<double> _lastWeek = <double>[
    280,
    380,
    470,
    580,
    700,
    830,
    980,
    1150,
  ];
  static const List<double> _twoWeeksAgo = <double>[
    250,
    340,
    420,
    520,
    630,
    750,
    890,
    1040,
  ];
  static const List<double> _threeWeeksAgo = <double>[
    220,
    300,
    380,
    470,
    570,
    680,
    810,
    950,
  ];

  List<SukoonPeriodDataV49> get _periods => <SukoonPeriodDataV49>[
    SukoonPeriodDataV49(label: 'الأسبوع ده', values: _thisWeek),
    SukoonPeriodDataV49(label: 'الأسبوع الماضي', values: _lastWeek),
    SukoonPeriodDataV49(label: 'من أسبوعين', values: _twoWeeksAgo),
    SukoonPeriodDataV49(label: 'من ثلاث أسابيع', values: _threeWeeksAgo),
  ];

  // Sample data: kitchen actions already taken tonight.
  final List<SukoonUndoEntryV49> _entries = <SukoonUndoEntryV49>[
    SukoonUndoEntryV49(label: 'تثبيت عشا ٧:٣٠ مساءً', undone: false),
    SukoonUndoEntryV49(label: 'نسخ جدول المطبخ للسفرة', undone: false),
  ];

  void _dropIngredient(String item) {
    setState(() {
      _ingredients.remove(item);
      _pushEntry(
        _entries,
        SukoonUndoEntryV49(label: 'شيل من القايمة: $item', undone: false),
      );
    });
    _snack(context, 'اتشال من القايمة — التراجع في الجزيرة تحت');
  }

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.darkPalette;
    final now = _pointAt(_points, 14);
    final next = _nextPoint(_points, 14.5);
    return _page(dark: true, <Widget>[
      // Night header: quiet eyebrow, headline, ingredient
      // count derived from the declared list.
      Row(
        children: <Widget>[
          SukoonSeedMarkV26(size: 9, color: palette.seed),
          const SizedBox(width: 8),
          Text(
            'المطبخ بالليل',
            style: SukoonTypeScaleV26.caption(palette.muted),
          ),
          const Spacer(),
          Text(
            '${_ar(_ingredients.length)} مكونات لعشا النهاردة',
            style: SukoonTypeScaleV26.caption(palette.accent),
          ),
        ],
      ),
      const SizedBox(height: 18),
      Text(
        'عشا هادي\nعلى نار هادية',
        style: SukoonTypeScaleV26.headline(palette.ink),
      ),
      const SizedBox(height: 10),
      Text(
        'مكونات بتتشال وترجع بثلاث مراحل، وجداول مطبخ بتتنسخ '
        'بفرق باين، ومصروف المكونات بيتصدّر كملف — كل ده على '
        'سطح داكن ما يزعجش العين.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      const SizedBox(height: 28),
      _card(
        dark: true,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'مكونات عشا النهاردة',
              _ar(_ingredients.length),
              'شيل أي مكون وهيلاقي طريقه لجزيرة التراجع تحت — '
                  'سحبة عميقة بترجع آخر ثلاث حاجات مرة واحدة',
              dark: true,
            ),
            const SizedBox(height: 16),
            if (_ingredients.isEmpty)
              Text(
                'القايمة فاضية — العشا اتلغى ولا إيه؟',
                style: SukoonTypeScaleV26.body(palette.muted),
              )
            else
              for (final item in _ingredients)
                _deleteRow(
                  title: item,
                  detail: 'مكون تجريبي معلن في العرض ده',
                  onDelete: () => _dropIngredient(item),
                  dark: true,
                ),
            const SizedBox(height: 8),
            SukoonSeedToggleV40(
              value: _nightQuiet,
              onChanged: (v) => setState(() => _nightQuiet = v),
              label: 'هدوء الليل في المطبخ',
              note: 'نور خافت وصوت واطي بعد العشا',
              dark: true,
            ),
          ],
        ),
      ),
      _section('يوم الطبخ — جزيرة حية ليلًا', dark: true),
      _card(
        dark: true,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'حرارة المطبخ والجزيرة الحية',
              '${_arDec(next.temp)}°',
              'إحنا في «${now.label}» — اللي جاي «${next.label}» '
                  'الساعة ${_ar(next.hour)}، والجزيرة بتعدّ له '
                  'على السطح الداكن',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonLiveSceneIslandCurveV50(
              points: _points,
              currentHour: 14.5,
              onChanged: (pts) => setState(() => _points = pts),
              transitionMinutes: 45,
              dark: true,
            ),
            _demoNote('مشاهد الطبخ وحرارتها بيانات تجريبية.', dark: true),
          ],
        ),
      ),
      _section('أركان المطبخ — نسخ بفرق باين', dark: true),
      _card(
        dark: true,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'جداول المطبخ والمخزن والسفرة',
              '${_ar(_enabledSlots(_rooms))}/${_ar(_totalSlots(_rooms))}',
              'انسخ جدول ركن لركن تاني — الفرق بيبان قبل '
                  'ما أي موعد يتغير',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonRoomScheduleCopyDiffV50(
              rooms: _rooms,
              onChanged: (rooms) => setState(() => _rooms = rooms),
              dark: true,
            ),
            _demoNote('الأركان وجداولها بيانات تجريبية.', dark: true),
          ],
        ),
      ),
      _section('مصروف المكونات — أربع أسابيع وملف', dark: true),
      _card(
        dark: true,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'مصروف مكونات الأسبوع بالجنيه',
              _ar(_filesExported),
              'ملف اتصدّر لحد دلوقتي — قارن الأربع أسابيع '
                  'وصدّرها كملف لميزانية البيت',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonRangeCompareFileV50(
              periods: _periods,
              min: 200,
              max: 1400,
              unit: 'ج.م',
              onExportFile: (file) {
                setState(() => _filesExported++);
                _fileReceipt(context, file);
              },
              dark: true,
            ),
            _demoNote('أرقام الأسابيع بيانات تجريبية معلنة.', dark: true),
          ],
        ),
      ),
      _section('إجراءات المطبخ — التراجع ثلاث مراحل', dark: true),
      _valueHead(
        'إجراءات شغالة',
        _ar(_liveCount(_entries)),
        'من ${_ar(_entries.length)} — اسحب أعمق وارجع '
            'ثلاث خطوات لو شلت حاجة بالغلط',
        dark: true,
      ),
      const SizedBox(height: 16),
      for (final entry in _entries) _actionRow(entry, dark: true),
      const SizedBox(height: 6),
      SukoonUndoSwipePreview3V50(
        entries: _entries,
        onUndoSteps: (n) => setState(() => _undoSteps(_entries, n)),
        onRedoSteps: (n) => setState(() => _redoSteps(_entries, n)),
        dark: true,
      ),
      _demoNote(
        'التراجع بيرجّع المكون أو الإجراء زي ما كان — '
        'والمعاينة بتسمّيه في كل مرحلة قبل التأكيد.',
        dark: true,
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Gen11 — all four controls live, light then dark, each
// section with its own state. The three-stage undo island
// sits near the end of the light section, synced with the
// action rows beside it; the dark section repeats all
// four on a dark surface.
// ---------------------------------------------------------------------------

class V50Gen11Screen extends StatefulWidget {
  const V50Gen11Screen({super.key, this.presetUndone = false});

  /// Starts with the newest action already undone, so the
  /// island's mini history shows its struck entry at once
  /// and a deep drag previews undoing the three before it.
  final bool presetUndone;
  @override
  State<V50Gen11Screen> createState() => _V50Gen11ScreenState();
}

class _V50Gen11ScreenState extends State<V50Gen11Screen> {
  // Sample data: today's scenes, edited live.
  List<SukoonScenePointV49> _points = _dayScenes();
  List<SukoonRoomScheduleV49> _rooms = _homeRooms();
  int _filesExported = 0;

  // Dark section keeps its own state, so the two never fight.
  List<SukoonScenePointV49> _darkPoints = _dayScenes();
  List<SukoonRoomScheduleV49> _darkRooms = _homeRooms();
  int _darkFilesExported = 0;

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

  List<SukoonPeriodDataV49> get _periods => <SukoonPeriodDataV49>[
    SukoonPeriodDataV49(label: 'الشهر ده', values: _thisMonth),
    SukoonPeriodDataV49(label: 'الشهر الماضي', values: _lastMonth),
    SukoonPeriodDataV49(label: 'من شهرين', values: _twoMonthsAgo),
    SukoonPeriodDataV49(label: 'من ثلاث شهور', values: _threeMonthsAgo),
  ];

  // The actions list and the island share one entries list —
  // that is the whole sync demo: one source, two views, and
  // the drag preview reads the same next steps. Five live
  // actions so all three stages have something to name.
  late final List<SukoonUndoEntryV49> _entries = <SukoonUndoEntryV49>[
    SukoonUndoEntryV49(label: 'نور الصالة ٧٨٪', undone: false),
    SukoonUndoEntryV49(label: 'نسخ جدول الصالة', undone: false),
    SukoonUndoEntryV49(label: 'تصدير ملف المصروف', undone: false),
    SukoonUndoEntryV49(label: 'مشهد «سهرة» ٦ مساءً', undone: false),
    SukoonUndoEntryV49(
      label: 'تهدئة النوم ٩:٣٠ مساءً',
      undone: widget.presetUndone,
    ),
  ];
  final List<SukoonUndoEntryV49> _darkEntries = <SukoonUndoEntryV49>[
    SukoonUndoEntryV49(label: 'تعتيم غرفة النوم لليل', undone: false),
    SukoonUndoEntryV49(label: 'متابعة مشهد «نوم» في الجزيرة', undone: false),
    SukoonUndoEntryV49(label: 'نسخ جدول غرفة النوم إلى الصالة', undone: false),
    SukoonUndoEntryV49(label: 'تصدير مصروف الشهر كملف', undone: false),
  ];

  void _addAction() {
    final next = _nextPoint(_points, 14.5);
    setState(() {
      _pushEntry(
        _entries,
        SukoonUndoEntryV49(
          label: 'إجراء جديد — اللي جاي «${next.label}» في الجزيرة الحية',
          undone: false,
        ),
      );
    });
    _snack(context, 'اتسجل الإجراء — اسحب أعمق في الجزيرة وارجع ثلاث خطوات');
  }

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    const darkPalette = SukoonV28Palette.darkPalette;
    final now = _pointAt(_points, 12);
    final next = _nextPoint(_points, 14.5);
    final darkNext = _nextPoint(_darkPoints, 14.5);
    return _page(<Widget>[
      // Count header: the generation's size beside the title.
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
                    'الجيل الحادي عشر كله',
                    style: SukoonTypeScaleV26.headline(palette.ink),
                  ),
                  Text(
                    '٤ عناصر جديدة حية، فاتح وبعده داكن',
                    style: SukoonTypeScaleV26.caption(palette.muted),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '50',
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
              'منحنى المشاهد والجزيرة الحية',
              '${_arDec(next.temp)}°',
              'دلوقتي ٢:٣٠ ظهرًا في «${now.label}» — الجزيرة عايشة '
                  'مع المشهد وبتعدّ للي جاي «${next.label}» الساعة '
                  '${_ar(next.hour)}',
            ),
            const SizedBox(height: 12),
            SukoonLiveSceneIslandCurveV50(
              points: _points,
              currentHour: 14.5,
              onChanged: (pts) => setState(() => _points = pts),
              transitionMinutes: 30,
              dark: false,
            ),
            const SizedBox(height: 28),
            _valueHead(
              'جداول الغرف ونسخها بفرق',
              '${_ar(_enabledSlots(_rooms))}/${_ar(_totalSlots(_rooms))}',
              'انسخ جدول غرفة لغرفة تانية — الفرق بيبان قبل '
                  'التنفيذ: إيه هيتضاف وإيه هيتشال وإيه هيتغير',
            ),
            const SizedBox(height: 12),
            SukoonRoomScheduleCopyDiffV50(
              rooms: _rooms,
              onChanged: (rooms) => setState(() => _rooms = rooms),
              dark: false,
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
              'مدى أربع فترات بمقارنة وملف',
              _ar(_filesExported),
              'ملف اتصدّر لحد دلوقتي — مصروف بقالة الأسبوع '
                  'بالجنيه، قارن الأربع شهور وصدّرها كملف حقيقي',
            ),
            const SizedBox(height: 12),
            SukoonRangeCompareFileV50(
              periods: _periods,
              min: 300,
              max: 2000,
              unit: 'ج.م',
              onExportFile: (file) {
                setState(() => _filesExported++);
                _fileReceipt(context, file);
              },
              dark: false,
            ),
            _demoNote(
              'الملف بيطلع من نفس أرقام الشاشة (بيانات تجريبية) — '
              'والمضيف هو اللي بيحفظه أو يشاركه.',
            ),
          ],
        ),
      ),
      _section('جزيرة التراجع — ثلاث مراحل'),
      _valueHead(
        'إجراءاتك',
        _ar(_liveCount(_entries)),
        'إجراء لسه شغال من ${_ar(_entries.length)} — زوّد واحد '
            'واسحب في الجزيرة، وكل عمق مرحلة: خطوة وخطوتين وثلاثة',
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
      SukoonUndoSwipePreview3V50(
        entries: _entries,
        onUndoSteps: (n) => setState(() => _undoSteps(_entries, n)),
        onRedoSteps: (n) => setState(() => _redoSteps(_entries, n)),
        dark: false,
      ),
      _demoNote(
        'القايمة والجزيرة بيقروا من نفس الإجراءات — المعاينة '
        'بتوريك المرحلة اللي وصلتها قبل ما تأكد.',
      ),
      // Dark section: the same four controls on a dark
      // surface, with their own state so nothing fights.
      _section('الجيل الحادي عشر ليلًا'),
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
              'الجزيرة الحية ليلًا',
              '${_arDec(darkNext.temp)}°',
              'اللي جاي «${darkNext.label}» الساعة ${_ar(darkNext.hour)} '
                  'والجزيرة بتعدّ له على سطح داكن',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonLiveSceneIslandCurveV50(
              points: _darkPoints,
              currentHour: 14.5,
              onChanged: (pts) => setState(() => _darkPoints = pts),
              transitionMinutes: 60,
              dark: true,
            ),
            const SizedBox(height: 28),
            _valueHead(
              'نسخ الجداول بفرق ليلًا',
              '${_ar(_enabledSlots(_darkRooms))}/${_ar(_totalSlots(_darkRooms))}',
              'نفس الغرف — والفرق بيبان قبل أي نسخ، على سطح داكن',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonRoomScheduleCopyDiffV50(
              rooms: _darkRooms,
              onChanged: (rooms) => setState(() => _darkRooms = rooms),
              dark: true,
            ),
            const SizedBox(height: 28),
            _valueHead(
              'مقارنة وملف أربع فترات ليلًا',
              _ar(_darkFilesExported),
              'ملف اتصدّر من القسم الداكن — مصروف بقالة الأسبوع '
                  'بالجنيه، نفس الأربع شهور',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonRangeCompareFileV50(
              periods: _periods,
              min: 300,
              max: 2000,
              unit: 'ج.م',
              onExportFile: (file) {
                setState(() => _darkFilesExported++);
                _fileReceipt(context, file);
              },
              dark: true,
            ),
            const SizedBox(height: 24),
            _valueHead(
              'جزيرة الثلاث مراحل ليلًا',
              _ar(_liveCount(_darkEntries)),
              'إجراء لسه شغال من ${_ar(_darkEntries.length)} — '
                  'اسحب أعمق وارجع ثلاث خطوات مرة واحدة',
              dark: true,
            ),
            const SizedBox(height: 16),
            SukoonUndoSwipePreview3V50(
              entries: _darkEntries,
              onUndoSteps: (n) => setState(() => _undoSteps(_darkEntries, n)),
              onRedoSteps: (n) => setState(() => _redoSteps(_darkEntries, n)),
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
