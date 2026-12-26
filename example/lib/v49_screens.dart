import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v49 demo — controls generation 10. Each v48
// editor grows one more dimension: the scene curve now
// previews the NEXT scene in the island before it lands;
// the four-period range compare exports its sheet as
// CSV / Markdown / plain text; a room's whole schedule can
// be copied onto another room in one move; and the undo
// island takes two steps at once when the drag goes far
// enough («خطوتين»). Recomposed here from the remaining
// textual kits: local AI, privacy (dark), offline. Solid
// calm surfaces, functional glass only for island/sheet,
// one sage accent, gold seed micro, no glow, no gradient,
// no emoji icons. Headers vary per screen on purpose
// (next-scene headline + 49 / on-device model count /
// night privacy date / queued-actions numeral / audit
// count) — the controls are the content, never a text
// ledger. Arabic RTL, realistic copy, sample data declared
// in place beside each control it feeds, counts derived
// from those lists, simulated data labelled as simulated.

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

/// The day as scenes; the curve previews the next one in
/// the island. Sample data: a Cairo winter day.
List<SukoonScenePointV49> _dayScenes() => <SukoonScenePointV49>[
  SukoonScenePointV49(label: 'نوم', hour: 0, temp: 16.0),
  SukoonScenePointV49(label: 'صباح', hour: 6, temp: 17.5),
  SukoonScenePointV49(label: 'عمل', hour: 9, temp: 19.5),
  SukoonScenePointV49(label: 'عمل', hour: 15, temp: 25.5),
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

/// Rooms of the flat, each with its own schedule — and now
/// a schedule can be copied whole onto another room.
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

SukoonRoomScheduleV49 _roomById(List<SukoonRoomScheduleV49> rooms, String id) {
  for (final room in rooms) {
    if (room.id == id) return room;
  }
  return rooms.first;
}

/// Applies a direct schedule/climate edit from the map in place.
void _applyRoomEdit(
  List<SukoonRoomScheduleV49> rooms,
  String id,
  SukoonRoomScheduleV49 room,
) {
  final i = rooms.indexWhere((r) => r.id == id);
  if (i >= 0) rooms[i] = room;
}

/// Copies [sourceId]'s whole schedule onto [targetId],
/// keeping the target's own light/warmth. Returns how many
/// slots landed, counted from the copied list itself.
int _copySchedule(
  List<SukoonRoomScheduleV49> rooms,
  String sourceId,
  String targetId,
) {
  final source = _roomById(rooms, sourceId);
  final i = rooms.indexWhere((r) => r.id == targetId);
  if (i < 0 || sourceId == targetId) return 0;
  final copied = <SukoonScheduleSlotV49>[
    for (final s in source.schedule)
      SukoonScheduleSlotV49(
        label: s.label,
        hour: s.hour,
        minute: s.minute,
        enabled: s.enabled,
      ),
  ];
  final target = rooms[i];
  rooms[i] = SukoonRoomScheduleV49(
    id: target.id,
    name: target.name,
    light: target.light,
    warmth: target.warmth,
    schedule: copied,
  );
  return copied.length;
}

int _enabledSlots(List<SukoonRoomScheduleV49> rooms) =>
    rooms.fold(0, (sum, r) => sum + r.schedule.where((s) => s.enabled).length);

int _totalSlots(List<SukoonRoomScheduleV49> rooms) =>
    rooms.fold(0, (sum, r) => sum + r.schedule.length);

/// How many sample values fall inside [values] — counted
/// from the declared sample list itself, never invented.
int _insideCount(List<double> sample, RangeValues values) =>
    sample.where((v) => v >= values.start && v <= values.end).length;

/// Honest export receipt: format plus the line count read
/// off the exported content itself.
void _exportReceipt(
  BuildContext context,
  SukoonCompareExportFormatV49 format,
  String content,
) {
  final name = switch (format) {
    SukoonCompareExportFormatV49.csv => 'CSV',
    SukoonCompareExportFormatV49.markdown => 'Markdown',
    SukoonCompareExportFormatV49.text => 'نص عادي',
  };
  final lines = content.trim().isEmpty ? 0 : content.trim().split('\n').length;
  _snack(context, 'اتصدّرت المقارنة $name — ${_ar(lines)} سطر جاهز للنسخ');
}

// Undo two-step bookkeeping. The island previews one step
// on a short drag and two steps («خطوتين») past the far
// threshold; undo marks the newest live entries undone and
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
/// a far drag can take it back together with the step
/// before it.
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
// Hub — next-scene headline with the 49 on the end side,
// next-scene curve hero (island preview of what lands
// next), two-step undo island demo with a live add-action
// button, nav cards to the recomposed kits, gen10, v48.
// ---------------------------------------------------------------------------

class V49HubScreen extends StatefulWidget {
  const V49HubScreen({super.key, required this.onOpenV48});
  final VoidCallback onOpenV48;
  @override
  State<V49HubScreen> createState() => _V49HubScreenState();
}

class _V49HubScreenState extends State<V49HubScreen> {
  // Sample data: today's scenes, edited live in the hero.
  List<SukoonScenePointV49> _points = _dayScenes();
  int _transition = 30;
  bool _previewAuto = true;

  // Sample data: actions already taken today; a short drag
  // previews one undo, a far drag previews two at once.
  final List<SukoonUndoEntryV49> _entries = <SukoonUndoEntryV49>[
    SukoonUndoEntryV49(label: 'تشغيل نور الصالة على ٧٨٪', undone: false),
    SukoonUndoEntryV49(label: 'نسخ جدول الصالة إلى المكتب', undone: false),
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
          label:
              'معاينة مشهد «${next.label}» — انتقال ${_ar(_transition)} دقيقة',
          undone: false,
        ),
      );
    });
    _snack(
      context,
      'اتسجل الإجراء — اسحب بعيد في الجزيرة وارجع خطوتين مرة واحدة',
    );
  }

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    final now = _pointAt(_points, 14);
    final next = _nextPoint(_points, 14.5);
    return _page(<Widget>[
      Row(
        children: <Widget>[
          SukoonSeedMarkV26(size: 9, color: palette.seed),
          const SizedBox(width: 8),
          Text(
            'الجيل العاشر — اللي جاي باين',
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
      // Headline leads, the 49 closes the line this time.
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'المشهد اللي جاي\nبيبان قبل ما يوصل',
                  style: SukoonTypeScaleV26.headline(palette.ink),
                ),
                const SizedBox(height: 10),
                Text(
                  'الجزيرة بتعاين المشهد الجاي، والمقارنة بتتصدّر CSV أو Markdown، وجدول غرفة بيتنسخ لغرفة تانية، والتراجع بياخد خطوتين بسحبة واحدة بعيدة.',
                  style: SukoonTypeScaleV26.body(palette.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Text(
            '49',
            style: SukoonTypeScaleV26.display(palette.accent)
                .copyWith(fontSize: 76, height: 1),
          ),
        ],
      ),
      const SizedBox(height: 28),
      // Next-scene curve hero: the control IS the hero.
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'منحنى المشاهد ومعاينة اللي جاي',
              '${_arDec(next.temp)}°',
              'دلوقتي ٢:٣٠ ظهرًا في مشهد «${now.label}» — اللي جاي '
                  '«${next.label}» الساعة ${_ar(next.hour)}، والجزيرة '
                  'بتعاينه قبل ما يبدأ بانتقال ${_ar(_transition)} دقيقة',
            ),
            const SizedBox(height: 12),
            SukoonNextSceneCurveV49(
              points: _points,
              onChanged: (pts) => setState(() => _points = pts),
              transitionMinutes: _transition,
              onTransitionChanged: (m) => setState(() => _transition = m),
              currentHour: 14.5,
              dark: false,
            ),
            _demoNote(
              'مشاهد اليوم وحرارته بيانات تجريبية ليوم شتا في القاهرة — '
              'اسحب نقطة وشوف معاينة المشهد اللي جاي بتتغير.',
            ),
            const SizedBox(height: 20),
            SukoonSeedToggleV40(
              value: _previewAuto,
              onChanged: (v) => setState(() => _previewAuto = v),
              label: 'معاينة المشهد اللي جاي في الجزيرة',
              note: 'قبل كل مشهد بشوية، الجزيرة بتقولك إيه اللي جاي',
            ),
          ],
        ),
      ),
      _section('جزيرة التراجع — خطوة أو خطوتين'),
      _valueHead(
        'إجراءات النهاردة',
        _ar(_liveCount(_entries)),
        'إجراء لسه شغال من ${_ar(_entries.length)} — سحبة قصيرة '
            'بترجع خطوة، وسحبة بعيدة بترجع خطوتين مرة واحدة',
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
      SukoonUndoSwipePreview2V49(
        entries: _entries,
        onUndo: () => setState(() => _undoSteps(_entries, 1)),
        onRedo: () => setState(() => _redoSteps(_entries, 1)),
        onUndoSteps: (n) => setState(() => _undoSteps(_entries, n)),
        onRedoSteps: (n) => setState(() => _redoSteps(_entries, n)),
        dark: false,
      ),
      _demoNote(
        'المعاينة بتسمّي اللي هيتراجع عنه قبل ما تسيب صباعك — '
        'وكل ما تسحب أبعد، الخطوات بتزيد لحد خطوتين.',
      ),
      _section('ثلاثي النصوص — اتركّب من جديد بالعناصر'),
      _navCard(
        context,
        icon: Icons.psychology_rounded,
        label: 'ذكاء على الجهاز',
        note: 'توقع المشهد اللي جاي محليًا ومقارنة استخدام بتتصدّر',
        onTap: () =>
            _push(context, 'ذكاء على الجهاز', const V49LocalAiScreen()),
      ),
      _navCard(
        context,
        icon: Icons.shield_rounded,
        label: 'خصوصية الليل',
        note: 'أذونات بتتلغي وجداول بتتنسخ، على سطح داكن هادي',
        onTap: () => _push(
          context,
          'خصوصية الليل',
          const V49PrivacyDarkScreen(),
          dark: true,
        ),
      ),
      _navCard(
        context,
        icon: Icons.cloud_off_rounded,
        label: 'شغال من غير نت',
        note: 'جداول بتتنسخ بين الغرف وإجراءات مستنية في الطابور',
        onTap: () => _push(context, 'شغال من غير نت', const V49OfflineScreen()),
      ),
      _navCard(
        context,
        icon: Icons.dashboard_customize_rounded,
        label: 'كل عناصر الجيل العاشر',
        note: 'الأربعة كلهم حيين، فاتح وداكن، والتراجع خطوتين',
        onTap: () =>
            _push(context, 'كل عناصر الجيل العاشر', const V49Gen10Screen()),
      ),
      _navCard(
        context,
        icon: Icons.history_rounded,
        label: 'مركز v48 — الجيل التاسع',
        note: 'انتقالات المشاهد وورقة المقارنة وجداول الغرف ومعاينة السحبة',
        onTap: widget.onOpenV48,
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Local AI (textual kit recomposed) — on-device model
// count header derived from the declared model list, the
// next-scene curve as the model's prediction surface
// (simulated, labelled), weekly inference minutes across
// four periods with export, and accepted suggestions
// living in the two-step undo island.
// ---------------------------------------------------------------------------

class V49LocalAiScreen extends StatefulWidget {
  const V49LocalAiScreen({super.key});
  @override
  State<V49LocalAiScreen> createState() => _V49LocalAiScreenState();
}

class _V49LocalAiScreenState extends State<V49LocalAiScreen> {
  // Sample data: models actually declared as on-device.
  // The header count is this list's length, nothing else.
  static const List<String> _models = <String>[
    'توقع المشاهد',
    'تلخيص اليوميات',
    'تصنيف الإشعارات',
  ];

  // Sample data: the model's predicted day, edited live.
  List<SukoonScenePointV49> _points = _dayScenes();
  int _transition = 15;
  bool _onDeviceOnly = true;

  // Sample data: inference minutes per week, four periods.
  RangeValues _minutesRange = const RangeValues(20, 60);
  static const List<double> _thisWeek = <double>[
    12,
    18,
    24,
    31,
    38,
    47,
    58,
    74,
  ];
  static const List<double> _lastWeek = <double>[
    10,
    15,
    21,
    27,
    34,
    42,
    51,
    66,
  ];
  static const List<double> _twoWeeksAgo = <double>[
    8,
    12,
    17,
    22,
    29,
    36,
    44,
    57,
  ];
  static const List<double> _threeWeeksAgo = <double>[
    6,
    9,
    13,
    18,
    24,
    30,
    38,
    49,
  ];

  List<SukoonPeriodDataV49> get _periods => <SukoonPeriodDataV49>[
    SukoonPeriodDataV49(label: 'الأسبوع ده', values: _thisWeek),
    SukoonPeriodDataV49(label: 'الأسبوع الماضي', values: _lastWeek),
    SukoonPeriodDataV49(label: 'من أسبوعين', values: _twoWeeksAgo),
    SukoonPeriodDataV49(label: 'من ثلاث أسابيع', values: _threeWeeksAgo),
  ];

  // Sample data: suggestions the user already accepted.
  final List<SukoonUndoEntryV49> _entries = <SukoonUndoEntryV49>[
    SukoonUndoEntryV49(
      label: 'قبول اقتراح تهدئة الصالة ١٠ مساءً',
      undone: false,
    ),
    SukoonUndoEntryV49(label: 'تلخيص يوميات الأسبوع على الجهاز', undone: false),
    SukoonUndoEntryV49(label: 'كتم إشعارات العروض تلقائيًا', undone: false),
  ];

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    final now = _pointAt(_points, 14);
    final next = _nextPoint(_points, 14.5);
    final inNow = _insideCount(_thisWeek, _minutesRange);
    return _page(<Widget>[
      // Model-count header: numeral first this time.
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            _ar(_models.length),
            style: SukoonTypeScaleV26.display(palette.accent)
                .copyWith(fontSize: 76, height: 1),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'نماذج شغالة\nعلى جهازك بس',
                  style: SukoonTypeScaleV26.headline(palette.ink),
                ),
                const SizedBox(height: 10),
                Text(
                  '${_models.join('، ')} — كلها محلية، ومفيش حاجة '
                  'بتطلع برّه الجهاز. الأسماء دي بيانات تجريبية.',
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
              'توقع المشهد اللي جاي',
              '${_arDec(next.temp)}°',
              'إحنا في «${now.label}» — النموذج متوقع «${next.label}» '
                  'الساعة ${_ar(next.hour)}، والمعاينة في الجزيرة '
                  'قبلها بانتقال ${_ar(_transition)} دقيقة',
            ),
            const SizedBox(height: 12),
            SukoonNextSceneCurveV49(
              points: _points,
              onChanged: (pts) => setState(() => _points = pts),
              transitionMinutes: _transition,
              onTransitionChanged: (m) => setState(() => _transition = m),
              currentHour: 14.5,
              dark: false,
            ),
            _demoNote(
              'التوقع ده محاكاة على بيانات تجريبية — مفيش نموذج '
              'حقيقي شغال في العرض ده.',
            ),
            const SizedBox(height: 20),
            SukoonSeedToggleV40(
              value: _onDeviceOnly,
              onChanged: (v) => setState(() => _onDeviceOnly = v),
              label: 'المعالجة على الجهاز فقط',
              note: 'لو قفلتها، الاقتراحات هتستنى لما النت يرجع',
            ),
          ],
        ),
      ),
      _section('استخدام النماذج — أربع أسابيع وتصدير'),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'دقائق تشغيل النماذج أسبوعيًا',
              '${_ar(_minutesRange.start)}–${_ar(_minutesRange.end)}',
              'قارن الأربع أسابيع وصدّر النتيجة CSV أو Markdown '
                  'أو نص — التصدير بيطلع من نفس الأرقام اللي شايفها',
            ),
            const SizedBox(height: 12),
            SukoonRangeCompareExportV49(
              values: _minutesRange,
              periods: _periods,
              onChanged: (v) => setState(() => _minutesRange = v),
              min: 0,
              max: 90,
              unitLabel: 'دقيقة',
              dark: false,
              onExport: (format, content) =>
                  _exportReceipt(context, format, content),
            ),
            _demoNote(
              'في المدى ده ${_ar(inNow)} قيمة من الأسبوع ده '
              '(بيانات تجريبية، ${_ar(_thisWeek.length)} قيمة معلنة).',
            ),
          ],
        ),
      ),
      _section('اقتراحات اتقبلت — التراجع خطوتين'),
      _valueHead(
        'اقتراحات شغالة',
        _ar(_liveCount(_entries)),
        'من ${_ar(_entries.length)} — اسحب بعيد في الجزيرة '
            'والغي آخر اقتراحين مرة واحدة',
      ),
      const SizedBox(height: 16),
      for (final entry in _entries) _actionRow(entry),
      const SizedBox(height: 6),
      SukoonUndoSwipePreview2V49(
        entries: _entries,
        onUndo: () => setState(() => _undoSteps(_entries, 1)),
        onRedo: () => setState(() => _redoSteps(_entries, 1)),
        onUndoSteps: (n) => setState(() => _undoSteps(_entries, n)),
        onRedoSteps: (n) => setState(() => _redoSteps(_entries, n)),
        dark: false,
      ),
      _demoNote(
        'إلغاء اقتراح بيرجّع الحالة اللي قبله — والمعاينة '
        'بتقولك هتلغي إيه قبل ما تأكد.',
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Privacy (dark, textual kit recomposed) — night header,
// permissions as deletable rows feeding the two-step undo
// island, room schedules copied whole without sharing
// anything off-device, and shared-data minutes compared
// across four weeks with export. All on a dark page.
// ---------------------------------------------------------------------------

class V49PrivacyDarkScreen extends StatefulWidget {
  const V49PrivacyDarkScreen({super.key});
  @override
  State<V49PrivacyDarkScreen> createState() => _V49PrivacyDarkScreenState();
}

class _V49PrivacyDarkScreenState extends State<V49PrivacyDarkScreen> {
  // Sample data: permissions still granted, declared here;
  // revoking one lands in the undo island below.
  final List<String> _permissions = <String>[
    'الموقع أثناء الاستخدام',
    'الميكروفون لملاحظات صوتية',
    'الصور لاختيار خلفية',
  ];

  final List<SukoonRoomScheduleV49> _rooms = _homeRooms();
  String _roomId = 'bedroom';
  bool _localOnly = true;

  // Sample data: minutes of data shared per week.
  RangeValues _sharedRange = const RangeValues(0, 30);
  static const List<double> _thisWeek = <double>[0, 2, 4, 7, 11, 16, 22, 30];
  static const List<double> _lastWeek = <double>[1, 3, 6, 9, 14, 19, 26, 35];
  static const List<double> _twoWeeksAgo = <double>[
    2,
    5,
    8,
    12,
    17,
    23,
    31,
    40,
  ];
  static const List<double> _threeWeeksAgo = <double>[
    3,
    7,
    11,
    16,
    22,
    29,
    38,
    48,
  ];

  List<SukoonPeriodDataV49> get _periods => <SukoonPeriodDataV49>[
    SukoonPeriodDataV49(label: 'الأسبوع ده', values: _thisWeek),
    SukoonPeriodDataV49(label: 'الأسبوع الماضي', values: _lastWeek),
    SukoonPeriodDataV49(label: 'من أسبوعين', values: _twoWeeksAgo),
    SukoonPeriodDataV49(label: 'من ثلاث أسابيع', values: _threeWeeksAgo),
  ];

  // Sample data: privacy actions already taken tonight.
  final List<SukoonUndoEntryV49> _entries = <SukoonUndoEntryV49>[
    SukoonUndoEntryV49(label: 'إيقاف مشاركة الموقع بالليل', undone: false),
    SukoonUndoEntryV49(label: 'حذف سجل البحث القديم', undone: false),
  ];

  void _revoke(String permission) {
    setState(() {
      _permissions.remove(permission);
      _pushEntry(
        _entries,
        SukoonUndoEntryV49(label: 'إلغاء إذن: $permission', undone: false),
      );
    });
    _snack(context, 'اتلغى الإذن — اسحب في الجزيرة لو عايز ترجّعه');
  }

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.darkPalette;
    final room = _roomById(_rooms, _roomId);
    final inNow = _insideCount(_thisWeek, _sharedRange);
    return _page(dark: true, <Widget>[
      // Night header: quiet eyebrow, headline, shield count
      // derived from the declared permissions list.
      Row(
        children: <Widget>[
          SukoonSeedMarkV26(size: 9, color: palette.seed),
          const SizedBox(width: 8),
          Text(
            'الخصوصية بالليل',
            style: SukoonTypeScaleV26.caption(palette.muted),
          ),
          const Spacer(),
          Text(
            '${_ar(_permissions.length)} أذونات لسه شغالة',
            style: SukoonTypeScaleV26.caption(palette.accent),
          ),
        ],
      ),
      const SizedBox(height: 18),
      Text(
        'بياناتك نايمة\nفي مكانها',
        style: SukoonTypeScaleV26.headline(palette.ink),
      ),
      const SizedBox(height: 10),
      Text(
        'أذونات بتتلغي بلمسة وترجع بسحبة، وجداول غرف بتتنسخ '
        'جوه البيت من غير ما تطلع برّه، ومشاركة بتقل أسبوع ورا أسبوع.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      const SizedBox(height: 28),
      _card(
        dark: true,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'أذونات لسه مفتوحة',
              _ar(_permissions.length),
              'احذف أي إذن وهيلاقي طريقه لجزيرة التراجع تحت — '
                  'سحبة بعيدة بترجع آخر إلغاءين مرة واحدة',
              dark: true,
            ),
            const SizedBox(height: 16),
            if (_permissions.isEmpty)
              Text(
                'مفيش أذونات مفتوحة — كل حاجة مقفولة.',
                style: SukoonTypeScaleV26.body(palette.muted),
              )
            else
              for (final permission in _permissions)
                _deleteRow(
                  title: permission,
                  detail: 'إذن تجريبي معلن في العرض ده',
                  onDelete: () => _revoke(permission),
                  dark: true,
                ),
            const SizedBox(height: 8),
            SukoonSeedToggleV40(
              value: _localOnly,
              onChanged: (v) => setState(() => _localOnly = v),
              label: 'كل حاجة على الجهاز',
              note: 'الجداول والنسخ بيحصلوا محليًا، من غير سيرفر',
              dark: true,
            ),
          ],
        ),
      ),
      _section('جداول الغرف — نسخ من غير مشاركة', dark: true),
      _card(
        dark: true,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'انسخ جدول غرفة لغرفة',
              '${_ar(_enabledSlots(_rooms))}/${_ar(_totalSlots(_rooms))}',
              '«${room.name}» مختارة دلوقتي — انسخ جدولها لأي غرفة '
                  'تانية، والنسخ بيحصل على الجهاز بس',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonRoomScheduleCopyV49(
              rooms: _rooms,
              selectedId: _roomId,
              onSelect: (id) => setState(() => _roomId = id),
              onRoomChanged: (edited) => setState(() {
                _roomId = edited.id;
                _applyRoomEdit(_rooms, edited.id, edited);
              }),
              onCopySchedule: (sourceId, targetId) {
                late int copied;
                setState(
                  () => copied = _copySchedule(_rooms, sourceId, targetId),
                );
                if (copied > 0) {
                  _snack(
                    context,
                    'اتنسخ جدول «${_roomById(_rooms, sourceId).name}» '
                    'إلى «${_roomById(_rooms, targetId).name}» — '
                    '${_ar(copied)} مواعيد',
                  );
                }
              },
              dark: true,
            ),
            _demoNote(
              'الغرف وجداولها بيانات تجريبية لشقة في القاهرة.',
              dark: true,
            ),
          ],
        ),
      ),
      _section('المشاركة بتقل — أربع أسابيع وتصدير', dark: true),
      _card(
        dark: true,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'دقائق مشاركة البيانات أسبوعيًا',
              '${_ar(_sharedRange.start)}–${_ar(_sharedRange.end)}',
              'قارن الأربع أسابيع وصدّر التقرير لنفسك — '
                  'التصدير من نفس الأرقام اللي شايفها',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonRangeCompareExportV49(
              values: _sharedRange,
              periods: _periods,
              onChanged: (v) => setState(() => _sharedRange = v),
              min: 0,
              max: 60,
              unitLabel: 'دقيقة',
              dark: true,
              onExport: (format, content) =>
                  _exportReceipt(context, format, content),
            ),
            _demoNote(
              'في المدى ده ${_ar(inNow)} قيمة من الأسبوع ده '
              '(بيانات تجريبية).',
              dark: true,
            ),
          ],
        ),
      ),
      _section('إجراءات الخصوصية — التراجع خطوتين', dark: true),
      _valueHead(
        'إجراءات شغالة',
        _ar(_liveCount(_entries)),
        'من ${_ar(_entries.length)} — اسحب بعيد وارجع '
            'خطوتين لو لغيت حاجة بالغلط',
        dark: true,
      ),
      const SizedBox(height: 16),
      for (final entry in _entries) _actionRow(entry, dark: true),
      const SizedBox(height: 6),
      SukoonUndoSwipePreview2V49(
        entries: _entries,
        onUndo: () => setState(() => _undoSteps(_entries, 1)),
        onRedo: () => setState(() => _redoSteps(_entries, 1)),
        onUndoSteps: (n) => setState(() => _undoSteps(_entries, n)),
        onRedoSteps: (n) => setState(() => _redoSteps(_entries, n)),
        dark: true,
      ),
      _demoNote(
        'التراجع هنا بيرجّع الإذن أو الإجراء زي ما كان — '
        'والمعاينة بتسمّيه قبل التأكيد.',
        dark: true,
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Offline (textual kit recomposed) — queued-actions
// numeral header derived from the declared queue, room
// schedules copied locally while the net is down, the
// next-scene curve still previewing from on-device data,
// and queued actions in the two-step undo island.
// ---------------------------------------------------------------------------

class V49OfflineScreen extends StatefulWidget {
  const V49OfflineScreen({super.key});
  @override
  State<V49OfflineScreen> createState() => _V49OfflineScreenState();
}

class _V49OfflineScreenState extends State<V49OfflineScreen> {
  // Sample data: actions waiting for the net, declared
  // here; the header numeral is this list's length.
  final List<String> _queue = <String>[
    'مزامنة جدول الصالة',
    'رفع ملاحظة صوتية',
    'تحديث خلفية غرفة النوم',
    'إرسال تقرير الأسبوع',
  ];

  final List<SukoonRoomScheduleV49> _rooms = _homeRooms();
  String _roomId = 'living';
  List<SukoonScenePointV49> _points = _dayScenes();
  int _transition = 30;
  bool _queueAuto = true;

  // Sample data: offline actions already taken.
  final List<SukoonUndoEntryV49> _entries = <SukoonUndoEntryV49>[
    SukoonUndoEntryV49(
      label: 'تأجيل مزامنة الصور لحد الواي فاي',
      undone: false,
    ),
    SukoonUndoEntryV49(
      label: 'نسخ جدول الصالة إلى المكتب أوفلاين',
      undone: false,
    ),
    SukoonUndoEntryV49(label: 'تثبيت مشهد «سهرة» من غير نت', undone: false),
  ];

  void _dropQueued(String item) {
    setState(() {
      _queue.remove(item);
      _pushEntry(
        _entries,
        SukoonUndoEntryV49(label: 'حذف من الطابور: $item', undone: false),
      );
    });
    _snack(context, 'اتشال من الطابور — التراجع في الجزيرة تحت');
  }

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    final room = _roomById(_rooms, _roomId);
    final next = _nextPoint(_points, 14.5);
    return _page(<Widget>[
      // Queued numeral on the end side this time.
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'النت مقطوع،\nوالبيت شغال',
                  style: SukoonTypeScaleV26.headline(palette.ink),
                ),
                const SizedBox(height: 10),
                Text(
                  'الجداول بتتنسخ والمشاهد بتتعاين من بيانات الجهاز، '
                  'والباقي مستني دوره في الطابور بهدوء.',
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
                _ar(_queue.length),
                style: SukoonTypeScaleV26.display(palette.accent)
                    .copyWith(fontSize: 76, height: 1),
              ),
              Text(
                'في الطابور',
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
              'طابور المزامنة',
              _ar(_queue.length),
              'إجراءات مستنية النت — احذف أي واحد وهيلاقي '
                  'طريقه لجزيرة التراجع',
            ),
            const SizedBox(height: 16),
            if (_queue.isEmpty)
              Text(
                'الطابور فاضي — مفيش حاجة مستنية.',
                style: SukoonTypeScaleV26.body(palette.muted),
              )
            else
              for (final item in _queue)
                _deleteRow(
                  title: item,
                  detail: 'هيتنفذ أول ما النت يرجع (بيانات تجريبية)',
                  onDelete: () => _dropQueued(item),
                ),
            const SizedBox(height: 8),
            SukoonSeedToggleV40(
              value: _queueAuto,
              onChanged: (v) => setState(() => _queueAuto = v),
              label: 'تنفيذ الطابور تلقائيًا',
              note: 'أول ما النت يرجع، من غير ما تسأل',
            ),
          ],
        ),
      ),
      _section('جداول الغرف — نسخ محلي من غير نت'),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'انسخ جدول غرفة لغرفة',
              '${_ar(_enabledSlots(_rooms))}/${_ar(_totalSlots(_rooms))}',
              '«${room.name}» مختارة — النسخ بيحصل على الجهاز '
                  'والمزامنة بتيجي بعدين',
            ),
            const SizedBox(height: 12),
            SukoonRoomScheduleCopyV49(
              rooms: _rooms,
              selectedId: _roomId,
              onSelect: (id) => setState(() => _roomId = id),
              onRoomChanged: (edited) => setState(() {
                _roomId = edited.id;
                _applyRoomEdit(_rooms, edited.id, edited);
              }),
              onCopySchedule: (sourceId, targetId) {
                late int copied;
                setState(
                  () => copied = _copySchedule(_rooms, sourceId, targetId),
                );
                if (copied > 0) {
                  _snack(
                    context,
                    'اتنسخ جدول «${_roomById(_rooms, sourceId).name}» '
                    'إلى «${_roomById(_rooms, targetId).name}» — '
                    '${_ar(copied)} مواعيد، والمزامنة في الطابور',
                  );
                }
              },
              dark: false,
            ),
            _demoNote('الغرف وجداولها بيانات تجريبية لشقة في القاهرة.'),
          ],
        ),
      ),
      _section('المشهد اللي جاي — معاينة من الجهاز'),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'معاينة المشهد اللي جاي أوفلاين',
              '${_arDec(next.temp)}°',
              'اللي جاي «${next.label}» الساعة ${_ar(next.hour)} — '
                  'المعاينة شغالة من بيانات الجهاز، انتقال '
                  '${_ar(_transition)} دقيقة',
            ),
            const SizedBox(height: 12),
            SukoonNextSceneCurveV49(
              points: _points,
              onChanged: (pts) => setState(() => _points = pts),
              transitionMinutes: _transition,
              onTransitionChanged: (m) => setState(() => _transition = m),
              currentHour: 14.5,
              dark: false,
            ),
            _demoNote(
              'مشاهد اليوم بيانات تجريبية — وكلها محفوظة محليًا '
              'في العرض ده.',
            ),
          ],
        ),
      ),
      _section('إجراءات أوفلاين — التراجع خطوتين'),
      _valueHead(
        'إجراءات شغالة',
        _ar(_liveCount(_entries)),
        'من ${_ar(_entries.length)} — سحبة بعيدة بترجع '
            'آخر إجراءين مرة واحدة',
      ),
      const SizedBox(height: 16),
      for (final entry in _entries) _actionRow(entry),
      const SizedBox(height: 6),
      SukoonUndoSwipePreview2V49(
        entries: _entries,
        onUndo: () => setState(() => _undoSteps(_entries, 1)),
        onRedo: () => setState(() => _redoSteps(_entries, 1)),
        onUndoSteps: (n) => setState(() => _undoSteps(_entries, n)),
        onRedoSteps: (n) => setState(() => _redoSteps(_entries, n)),
        dark: false,
      ),
      _demoNote(
        'التراجع بيحصل محليًا فورًا — والمزامنة بتسجّله '
        'في الطابور لما النت يرجع.',
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Gen10 — all four controls live, light then dark, each
// section with its own state. The two-step undo island
// sits near the end of the light section, synced with the
// action rows beside it; the dark section repeats all
// four on a dark surface.
// ---------------------------------------------------------------------------

class V49Gen10Screen extends StatefulWidget {
  const V49Gen10Screen({super.key, this.presetUndone = false});

  /// Starts with the newest action already undone, so the
  /// island's mini history shows its struck entry at once
  /// and a far drag previews undoing the two before it.
  final bool presetUndone;
  @override
  State<V49Gen10Screen> createState() => _V49Gen10ScreenState();
}

class _V49Gen10ScreenState extends State<V49Gen10Screen> {
  // Sample data: today's scenes, edited live.
  List<SukoonScenePointV49> _points = _dayScenes();
  int _transition = 30;
  final List<SukoonRoomScheduleV49> _rooms = _homeRooms();
  String _roomId = 'bedroom';
  // Sample data: weekly grocery spend range in EGP.
  RangeValues _spendRange = const RangeValues(700, 1400);

  // Dark section keeps its own state, so the two never fight.
  List<SukoonScenePointV49> _darkPoints = _dayScenes();
  int _darkTransition = 60;
  final List<SukoonRoomScheduleV49> _darkRooms = _homeRooms();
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

  List<SukoonPeriodDataV49> get _periods => <SukoonPeriodDataV49>[
    SukoonPeriodDataV49(label: 'الشهر ده', values: _thisMonth),
    SukoonPeriodDataV49(label: 'الشهر الماضي', values: _lastMonth),
    SukoonPeriodDataV49(label: 'من شهرين', values: _twoMonthsAgo),
    SukoonPeriodDataV49(label: 'من ثلاث شهور', values: _threeMonthsAgo),
  ];

  // The actions list and the island share one entries list —
  // that is the whole sync demo: one source, two views, and
  // the drag preview reads the same next steps.
  late final List<SukoonUndoEntryV49> _entries = <SukoonUndoEntryV49>[
    SukoonUndoEntryV49(label: 'تشغيل نور الصالة على ٧٨٪', undone: false),
    SukoonUndoEntryV49(label: 'نسخ جدول الصالة إلى المكتب', undone: false),
    SukoonUndoEntryV49(label: 'تصدير مقارنة المصروف CSV', undone: false),
    SukoonUndoEntryV49(
      label: 'جدولة تهدئة غرفة النوم ٩:٣٠ مساءً',
      undone: widget.presetUndone,
    ),
  ];
  final List<SukoonUndoEntryV49> _darkEntries = <SukoonUndoEntryV49>[
    SukoonUndoEntryV49(label: 'تعتيم غرفة النوم لليل', undone: false),
    SukoonUndoEntryV49(label: 'معاينة مشهد «نوم» قبلها بساعة', undone: false),
    SukoonUndoEntryV49(label: 'نسخ جدول غرفة النوم إلى الصالة', undone: false),
  ];

  void _addAction() {
    final room = _roomById(_rooms, _roomId);
    final next = _nextPoint(_points, 14.5);
    setState(() {
      _pushEntry(
        _entries,
        SukoonUndoEntryV49(
          label:
              'إجراء جديد في «${room.name}» — اللي جاي «${next.label}» '
              'وانتقال ${_ar(_transition)} دقيقة',
          undone: false,
        ),
      );
    });
    _snack(context, 'اتسجل الإجراء — اسحب بعيد في الجزيرة وارجع خطوتين');
  }

  void _copyReceipt(
    List<SukoonRoomScheduleV49> rooms,
    String sourceId,
    String targetId,
  ) {
    late int copied;
    setState(() => copied = _copySchedule(rooms, sourceId, targetId));
    if (copied > 0) {
      _snack(
        context,
        'اتنسخ جدول «${_roomById(rooms, sourceId).name}» إلى '
        '«${_roomById(rooms, targetId).name}» — ${_ar(copied)} مواعيد',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    const darkPalette = SukoonV28Palette.darkPalette;
    final now = _pointAt(_points, 14);
    final next = _nextPoint(_points, 14.5);
    final darkNext = _nextPoint(_darkPoints, 14.5);
    final room = _roomById(_rooms, _roomId);
    final darkRoom = _roomById(_darkRooms, _darkRoomId);
    final inNow = _insideCount(_thisMonth, _spendRange);
    final inLast = _insideCount(_lastMonth, _spendRange);
    final inTwo = _insideCount(_twoMonthsAgo, _spendRange);
    final inThree = _insideCount(_threeMonthsAgo, _spendRange);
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
                    'الجيل العاشر كله',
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
            '49',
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
              'منحنى المشاهد ومعاينة اللي جاي',
              '${_arDec(next.temp)}°',
              'دلوقتي ٢:٣٠ ظهرًا في «${now.label}» — اللي جاي '
                  '«${next.label}» الساعة ${_ar(next.hour)}، والجزيرة '
                  'بتعاينه قبل انتقال ${_ar(_transition)} دقيقة',
            ),
            const SizedBox(height: 12),
            SukoonNextSceneCurveV49(
              points: _points,
              onChanged: (pts) => setState(() => _points = pts),
              transitionMinutes: _transition,
              onTransitionChanged: (m) => setState(() => _transition = m),
              currentHour: 14.5,
              dark: false,
            ),
            const SizedBox(height: 28),
            _valueHead(
              'جداول الغرف ونسخها',
              '${_ar(_enabledSlots(_rooms))}/${_ar(_totalSlots(_rooms))}',
              '«${room.name}» مختارة — نور ${_ar(room.light * 100)}٪، '
                  'دفء ${_ar(room.warmth * 100)}٪، وجدولها بيتنسخ '
                  'كله لأي غرفة تانية بلمسة',
            ),
            const SizedBox(height: 12),
            SukoonRoomScheduleCopyV49(
              rooms: _rooms,
              selectedId: _roomId,
              onSelect: (id) => setState(() => _roomId = id),
              onRoomChanged: (edited) => setState(() {
                _roomId = edited.id;
                _applyRoomEdit(_rooms, edited.id, edited);
              }),
              onCopySchedule: (sourceId, targetId) =>
                  _copyReceipt(_rooms, sourceId, targetId),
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
              'مدى أربع فترات بمقارنة وتصدير',
              '${_ar(_spendRange.start)}–${_ar(_spendRange.end)}',
              'مصروف بقالة الأسبوع بالجنيه — قارن الأربع شهور '
                  'وصدّرها CSV أو Markdown أو نص عادي',
            ),
            const SizedBox(height: 12),
            SukoonRangeCompareExportV49(
              values: _spendRange,
              periods: _periods,
              onChanged: (v) => setState(() => _spendRange = v),
              min: 300,
              max: 2000,
              unitLabel: 'ج.م',
              dark: false,
              onExport: (format, content) =>
                  _exportReceipt(context, format, content),
            ),
            _demoNote(
              'في المدى ده ${_ar(inNow)} أسبوع من الشهر ده، '
              'و${_ar(inLast)} من الماضي، و${_ar(inTwo)} من شهرين، '
              'و${_ar(inThree)} من ثلاث شهور (بيانات تجريبية).',
            ),
          ],
        ),
      ),
      _section('جزيرة التراجع — خطوة أو خطوتين'),
      _valueHead(
        'إجراءاتك',
        _ar(_liveCount(_entries)),
        'إجراء لسه شغال من ${_ar(_entries.length)} — زوّد واحد '
            'واسحب في الجزيرة، سحبة قصيرة خطوة وبعيدة خطوتين',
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
      SukoonUndoSwipePreview2V49(
        entries: _entries,
        onUndo: () => setState(() => _undoSteps(_entries, 1)),
        onRedo: () => setState(() => _redoSteps(_entries, 1)),
        onUndoSteps: (n) => setState(() => _undoSteps(_entries, n)),
        onRedoSteps: (n) => setState(() => _redoSteps(_entries, n)),
        dark: false,
      ),
      _demoNote(
        'القايمة والجزيرة بيقروا من نفس الإجراءات — المعاينة '
        'بتوريك الخطوة أو الخطوتين قبل ما تأكد.',
      ),
      // Dark section: the same four controls on a dark
      // surface, with their own state so nothing fights.
      _section('الجيل العاشر ليلًا'),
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
              'معاينة اللي جاي ليلًا',
              '${_arDec(darkNext.temp)}°',
              'اللي جاي «${darkNext.label}» الساعة ${_ar(darkNext.hour)} '
                  'وانتقال ${_ar(_darkTransition)} دقيقة على سطح داكن',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonNextSceneCurveV49(
              points: _darkPoints,
              onChanged: (pts) => setState(() => _darkPoints = pts),
              transitionMinutes: _darkTransition,
              onTransitionChanged: (m) => setState(() => _darkTransition = m),
              currentHour: 14.5,
              dark: true,
            ),
            const SizedBox(height: 28),
            _valueHead(
              'نسخ الجداول ليلًا',
              '${_ar(_enabledSlots(_darkRooms))}/${_ar(_totalSlots(_darkRooms))}',
              '«${darkRoom.name}» مختارة — نور '
                  '${_ar(darkRoom.light * 100)}٪، دفء '
                  '${_ar(darkRoom.warmth * 100)}٪، والجدول بيتنسخ كله',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonRoomScheduleCopyV49(
              rooms: _darkRooms,
              selectedId: _darkRoomId,
              onSelect: (id) => setState(() => _darkRoomId = id),
              onRoomChanged: (edited) => setState(() {
                _darkRoomId = edited.id;
                _applyRoomEdit(_darkRooms, edited.id, edited);
              }),
              onCopySchedule: (sourceId, targetId) =>
                  _copyReceipt(_darkRooms, sourceId, targetId),
              dark: true,
            ),
            const SizedBox(height: 28),
            _valueHead(
              'مقارنة وتصدير أربع فترات ليلًا',
              '${_ar(_darkSpendRange.start)}–${_ar(_darkSpendRange.end)}',
              'مصروف بقالة الأسبوع بالجنيه — نفس الأربع شهور، سطح داكن',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonRangeCompareExportV49(
              values: _darkSpendRange,
              periods: _periods,
              onChanged: (v) => setState(() => _darkSpendRange = v),
              min: 300,
              max: 2000,
              unitLabel: 'ج.م',
              dark: true,
              onExport: (format, content) =>
                  _exportReceipt(context, format, content),
            ),
            const SizedBox(height: 24),
            _valueHead(
              'جزيرة الخطوتين ليلًا',
              _ar(_liveCount(_darkEntries)),
              'إجراء لسه شغال من ${_ar(_darkEntries.length)} — '
                  'اسحب بعيد وارجع خطوتين مرة واحدة',
              dark: true,
            ),
            const SizedBox(height: 16),
            SukoonUndoSwipePreview2V49(
              entries: _darkEntries,
              onUndo: () => setState(() => _undoSteps(_darkEntries, 1)),
              onRedo: () => setState(() => _redoSteps(_darkEntries, 1)),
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
