import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v52 demo — controls generation 13. Each v51
// editor grows one more dimension: the live island now
// carries THREE rooms at once (all three transitions
// stacked in one black island, saying whether they move
// together); the four-period compare bundle gains a JSON
// manifest beside the CSV and Markdown (three files, one
// host call); merging a room schedule now surfaces its
// CONFLICTS — same label and minute, different enabled
// or temperature — in a sheet where each conflict is
// resolved explicitly, never silently overwritten; and
// the undo island previews FIVE stages (one to five
// steps) as the drag deepens. Recomposed here from the
// remaining textual kits of v32 (commerce/social/media
// went in v51): morning, duet, audience (dark). Solid
// calm surfaces, functional glass only for island/sheet,
// one sage accent, gold seed micro, no glow, no
// gradient, no emoji icons. Headers vary per screen on
// purpose (triple-room headline + 52 / sleep-debt
// numeral / song-sections count / night-venue eyebrow /
// audit count) — the controls are the content, never a
// text ledger. Arabic RTL, realistic copy, sample data
// declared in place beside each control it feeds, counts
// derived from those lists.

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

/// The flat's three rooms mid-transition at ٢:٣٠ ظهرًا
/// (minute ٨٧٠). Sample data: Cairo winter afternoon.
List<SukoonRoomSceneV52> _homeRooms() => const <SukoonRoomSceneV52>[
  SukoonRoomSceneV52(
    name: 'الصالة',
    fromScene: 'عمل',
    toScene: 'عصر',
    fromTemp: 21.0,
    toTemp: 24.0,
    startMinute: 840,
    durationMinutes: 60,
  ),
  SukoonRoomSceneV52(
    name: 'النوم',
    fromScene: 'قراءة',
    toScene: 'قيلولة',
    fromTemp: 20.5,
    toTemp: 22.0,
    startMinute: 855,
    durationMinutes: 45,
  ),
  SukoonRoomSceneV52(
    name: 'المكتب',
    fromScene: 'شغل',
    toScene: 'راحة',
    fromTemp: 22.0,
    toTemp: 20.0,
    startMinute: 845,
    durationMinutes: 50,
  ),
];

/// Honest bundle receipt: all three filenames and the
/// total size read off the exported bundle itself —
/// saving or sharing the files is the host app's job,
/// said out loud. The library writes no files.
void _bundleReceipt(BuildContext context, SukoonExportBundleJsonV52 bundle) {
  _snack(
    context,
    'اتجهزت حزمة ${bundle.joinedNames} — '
    '${_ar(bundle.files.length)} ملفات ببيان JSON، '
    '${_ar(bundle.totalChars)} حرف، والمضيف يقدر يحفظهم أو يشاركهم',
  );
}

/// Honest merge receipt: added/changed/conflict counts
/// read off the confirmed result itself.
void _mergeReceipt(
  BuildContext context,
  SukoonScheduleMergeConflictsResultV52 result,
) {
  _snack(
    context,
    'اتطبق الدمج — اتضاف ${_ar(result.addedCount)} واتغيّر '
    '${_ar(result.changedCount)} بعد حل ${_ar(result.conflictCount)} '
    'تعارض، والجدول بقى ${_ar(result.merged.length)} خانات',
  );
}

// Undo five-stage bookkeeping. The island previews one
// step, then two, three, four, then five («خمس خطوات»)
// as the drag deepens; undo marks the newest live
// entries undone and redo brings back the oldest undone
// ones, so any list beside it stays one source of
// truth. Adding a fresh action clears the undone tail,
// like every real stack.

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
/// delete button. Deleting lands in the undo island,
/// where a deep drag can take it back with the four
/// steps before it.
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

/// Triple-room island card: value head derived from the
/// live transition computation, the island itself, and
/// the sample-data note. Tapping a room names it.
Widget _tripleCard(
  BuildContext context, {
  required String title,
  required String caption,
  required List<SukoonRoomSceneV52> rooms,
  required int nowMinute,
  required String note,
  bool dark = false,
}) {
  final state = sukoonTripleRoomTransitionV52(
    rooms: rooms,
    nowMinute: nowMinute,
  );
  final warmest = state.states.isEmpty
      ? 0.0
      : state.states.map((s) => s.currentTemp).reduce((a, b) => a > b ? a : b);
  return _card(
    dark: dark,
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _valueHead(
          title,
          '${_arDec(warmest)}°',
          '$caption — ${state.summary}',
          dark: dark,
        ),
        const SizedBox(height: 12),
        SukoonTripleRoomLiveIslandV52(
          rooms: rooms,
          nowMinute: nowMinute,
          onRoomTap: (i) => _snack(
            context,
            '${rooms[i].name}: ${rooms[i].fromScene} ← ${rooms[i].toScene} '
            'دلوقتي ${_arDec(state.states[i].currentTemp)}°',
          ),
          dark: dark,
        ),
        _demoNote(note, dark: dark),
      ],
    ),
  );
}

/// Merge-with-conflicts card: conflict count derived
/// from the pure merge computation, the control itself
/// (its sheet resolves each conflict), sample note.
Widget _mergeCard({
  required String title,
  required String caption,
  required String sourceName,
  required String targetName,
  required List<SukoonScheduleSlotV52> source,
  required List<SukoonScheduleSlotV52> target,
  required ValueChanged<SukoonScheduleMergeConflictsResultV52> onMerged,
  bool dark = false,
}) {
  final preview = sukoonScheduleMergeConflictsV52(
    source: source,
    target: target,
  );
  return _card(
    dark: dark,
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _valueHead(
          title,
          _ar(preview.conflictCount),
          '$caption — تعارض محتاج اختيارك، و${_ar(preview.addedCount)} '
          'خانة جديدة هتتضاف من غير ما حاجة تتكتب فوق حاجة',
          dark: dark,
        ),
        const SizedBox(height: 12),
        SukoonRoomScheduleMergeConflictsV52(
          sourceName: sourceName,
          targetName: targetName,
          source: source,
          target: target,
          onMerged: onMerged,
          dark: dark,
        ),
        _demoNote('الجدولان وخاناتهما بيانات تجريبية معلنة.', dark: dark),
      ],
    ),
  );
}

/// Four-period compare card exporting the three-file
/// bundle (CSV + Markdown + JSON manifest).
Widget _bundleCard({
  required String title,
  required int exported,
  required String caption,
  required String bundleTitle,
  required List<SukoonPeriodDataV49> periods,
  required double min,
  required double max,
  required String unit,
  required ValueChanged<SukoonExportBundleJsonV52> onExport,
  bool dark = false,
}) {
  return _card(
    dark: dark,
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _valueHead(
          title,
          _ar(exported),
          'حزمة اتصدّرت لحد دلوقتي — $caption، وكل حزمة ثلاث '
          'ملفات: CSV وMarkdown وبيان JSON',
          dark: dark,
        ),
        const SizedBox(height: 12),
        SukoonRangeCompareBundleJsonV52(
          title: bundleTitle,
          periods: periods,
          min: min,
          max: max,
          unit: unit,
          onExport: onExport,
          dark: dark,
        ),
        _demoNote(
          'أرقام الفترات بيانات تجريبية معلنة — والحزمة بتطلع '
          'من نفس الأرقام اللي شايفها.',
          dark: dark,
        ),
      ],
    ),
  );
}

// ---------------------------------------------------------------------------
// Hub — triple-room headline with the 52 on the end side,
// live triple-room island hero (all three rooms
// transitioning together in one island), five-stage undo
// island demo with a live add-action button, nav cards
// to the recomposed v32 kits, gen13, v51.
// ---------------------------------------------------------------------------

class V52HubScreen extends StatefulWidget {
  const V52HubScreen({super.key, required this.onOpenV51});
  final VoidCallback onOpenV51;
  @override
  State<V52HubScreen> createState() => _V52HubScreenState();
}

class _V52HubScreenState extends State<V52HubScreen> {
  // Sample data: three rooms, each mid-transition at
  // ٢:٣٠ ظهرًا, carried together in the hero island.
  final List<SukoonRoomSceneV52> _rooms = _homeRooms();
  bool _islandLive = true;

  // Sample data: actions already taken today; the drag
  // previews one, two, three, four, then five undo steps.
  final List<SukoonUndoEntryV49> _entries = <SukoonUndoEntryV49>[
    SukoonUndoEntryV49(label: 'تشغيل نور الصالة على ٧٨٪', undone: false),
    SukoonUndoEntryV49(label: 'حل تعارض «سهرة» في جدول المكتب', undone: false),
    SukoonUndoEntryV49(label: 'تصدير حزمة مصروف ببيان JSON', undone: false),
    SukoonUndoEntryV49(
      label: 'متابعة الغرف الثلاث في جزيرة واحدة',
      undone: false,
    ),
    SukoonUndoEntryV49(label: 'تأكيد مشهد «عصر» الساعة ٣ عصرًا', undone: false),
    SukoonUndoEntryV49(label: 'تهدئة غرفة النوم لقيلولة العصر', undone: false),
  ];

  void _addAction() {
    setState(() {
      _pushEntry(
        _entries,
        SukoonUndoEntryV49(
          label: 'متابعة ${_rooms.first.name} في الجزيرة الثلاثية',
          undone: false,
        ),
      );
    });
    _snack(context, 'اتسجل الإجراء — اسحب أعمق في الجزيرة وارجع خمس خطوات');
  }

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    return _page(<Widget>[
      Row(
        children: <Widget>[
          SukoonSeedMarkV26(size: 9, color: palette.seed),
          const SizedBox(width: 8),
          Text(
            'الجيل الثالث عشر — ثلاث غرف في جزيرة',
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
      // Headline leads, the 52 closes the line.
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'ثلاث غرف\nفي جزيرة واحدة',
                  style: SukoonTypeScaleV26.headline(palette.ink),
                ),
                const SizedBox(height: 10),
                Text(
                  'جزيرة حية شايلة ثلاث انتقالات مع بعض، ومقارنة '
                  'بتتصدّر ثلاث ملفات ببيان JSON، ودمج جداول '
                  'بيوريك تعارضاته قبل ما يلمس حاجة، وتراجع '
                  'بخمس مراحل في سحبة واحدة.',
                  style: SukoonTypeScaleV26.body(palette.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Text(
            '52',
            style: SukoonTypeScaleV26.display(palette.accent)
                .copyWith(fontSize: 76, height: 1),
          ),
        ],
      ),
      const SizedBox(height: 28),
      // Live triple-room hero: the control IS the hero.
      _tripleCard(
        context,
        title: 'الصالة والنوم والمكتب معًا',
        caption: 'دلوقتي ٢:٣٠ ظهرًا',
        rooms: _rooms,
        nowMinute: 870,
        note:
            'مشاهد الغرف الثلاث وحرارتها بيانات تجريبية ليوم '
            'شتا في القاهرة — اضغط أي غرفة والجزيرة تسمّيها.',
      ),
      const SizedBox(height: 16),
      _card(
        SukoonSeedToggleV40(
          value: _islandLive,
          onChanged: (v) => setState(() => _islandLive = v),
          label: 'الجزيرة الثلاثية شغالة',
          note: 'بتفضل باينة وشايلة انتقال الغرف الثلاث طول اليوم',
        ),
      ),
      _section('جزيرة التراجع — خمس مراحل'),
      _valueHead(
        'إجراءات النهاردة',
        _ar(_liveCount(_entries)),
        'إجراء لسه شغال من ${_ar(_entries.length)} — كل ما تسحب '
            'أعمق، المعاينة بتكبر: خطوة لحد خمس خطوات',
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
      SukoonUndoSwipePreview5V52(
        entries: _entries,
        onUndoSteps: (n) => setState(() => _undoSteps(_entries, n)),
        onRedoSteps: (n) => setState(() => _redoSteps(_entries, n)),
        dark: false,
      ),
      _demoNote(
        'المعاينة بتسمّي اللي هيتراجع عنه في كل مرحلة قبل ما '
        'تسيب صباعك — والإفلات بيأكد المرحلة اللي وصلتها.',
      ),
      _section('ثلاثي v32 النصي المتبقي — اتركّب من جديد بالعناصر'),
      _navCard(
        context,
        icon: Icons.wb_sunny_rounded,
        label: 'صبح ونوم',
        note: 'دين نوم بيحرّك الملخص، وثلاث غرف بتصحى في جزيرة',
        onTap: () => _push(context, 'صبح ونوم', const V52MorningScreen()),
      ),
      _navCard(
        context,
        icon: Icons.music_note_rounded,
        label: 'دويتو',
        note: 'أجزاء أغنية من الكلمات، وجداول بروفة بتتعارض وتتحل',
        onTap: () => _push(context, 'دويتو', const V52DuetScreen()),
      ),
      _navCard(
        context,
        icon: Icons.confirmation_number_rounded,
        label: 'جمهور ومقاعد — ليلًا',
        note: 'دخول أوفلاين بيرجع، وقاعة وكواليس وبهو في جزيرة',
        onTap: () => _push(
          context,
          'جمهور ومقاعد',
          const V52AudienceDarkScreen(),
          dark: true,
        ),
      ),
      _navCard(
        context,
        icon: Icons.dashboard_customize_rounded,
        label: 'كل عناصر الجيل الثالث عشر',
        note: 'الأربعة كلهم حيين، فاتح وداكن، والتراجع خمس مراحل',
        onTap: () =>
            _push(context, 'كل عناصر الجيل الثالث عشر', const V52Gen13Screen()),
      ),
      _navCard(
        context,
        icon: Icons.history_rounded,
        label: 'مركز v51 — الجيل الثاني عشر',
        note: 'غرفتين في جزيرة وحزمة ملفين ودمج بلا تعارض وأربع مراحل',
        onTap: widget.onOpenV51,
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Morning (v32 textual kit recomposed) — sleep-debt
// numeral header derived from the declared deficit list,
// bedroom/kitchen/living waking in one live island,
// sleep minutes across four weeks exported as a
// three-file bundle, workday/weekend schedules merged
// with explicit conflict choices, and morning reminders
// in the five-stage undo island.
// ---------------------------------------------------------------------------

/// Three rooms waking at ٧:٠٠ صباحًا (minute ٤٢٠).
/// Sample data.
List<SukoonRoomSceneV52> _morningRooms() => const <SukoonRoomSceneV52>[
  SukoonRoomSceneV52(
    name: 'غرفة النوم',
    fromScene: 'نوم',
    toScene: 'استيقاظ',
    fromTemp: 17.0,
    toTemp: 19.5,
    startMinute: 390,
    durationMinutes: 60,
  ),
  SukoonRoomSceneV52(
    name: 'المطبخ',
    fromScene: 'هدوء',
    toScene: 'فطار',
    fromTemp: 18.0,
    toTemp: 21.0,
    startMinute: 405,
    durationMinutes: 30,
  ),
  SukoonRoomSceneV52(
    name: 'الصالة',
    fromScene: 'هدوء',
    toScene: 'صباح',
    fromTemp: 17.5,
    toTemp: 20.5,
    startMinute: 400,
    durationMinutes: 50,
  ),
];

/// Workday schedule (source). Sample data. «استيقاظ»
/// ٧:٠٠ and «تهدئة» ٩:٣٠ مساءً conflict with the
/// weekend target below — same label and minute,
/// different temperature / enabled.
const List<SukoonScheduleSlotV52> _workdaySlots = <SukoonScheduleSlotV52>[
  SukoonScheduleSlotV52(
    label: 'استيقاظ',
    minute: 420,
    enabled: true,
    temp: 19.5,
  ),
  SukoonScheduleSlotV52(label: 'شغل', minute: 540, enabled: true, temp: 21.0),
  SukoonScheduleSlotV52(
    label: 'تهدئة',
    minute: 1290,
    enabled: true,
    temp: 18.0,
  ),
];

/// Weekend schedule (target). Sample data.
List<SukoonScheduleSlotV52> _weekendSlots() => <SukoonScheduleSlotV52>[
  SukoonScheduleSlotV52(
    label: 'استيقاظ',
    minute: 420,
    enabled: true,
    temp: 21.5,
  ),
  SukoonScheduleSlotV52(
    label: 'فطار متأخر',
    minute: 600,
    enabled: true,
    temp: 22.0,
  ),
  SukoonScheduleSlotV52(
    label: 'تهدئة',
    minute: 1290,
    enabled: false,
    temp: 18.0,
  ),
];

class V52MorningScreen extends StatefulWidget {
  const V52MorningScreen({super.key});
  @override
  State<V52MorningScreen> createState() => _V52MorningScreenState();
}

class _V52MorningScreenState extends State<V52MorningScreen> {
  // Sample data: minutes of sleep missed each night this
  // week against an ٨-hour target, declared here; the
  // header numeral is this list's sum, nothing else.
  static const List<int> _sleepDebt = <int>[45, 30, 60, 15, 75, 50, 40];

  // Sample data: morning reminders, declared here;
  // cancelling one lands in the undo island below.
  final List<String> _reminders = <String>[
    'ملخص الصبح — بعد الاستيقاظ بنص ساعة',
    'تذكير مية — قبل الفطار',
    'تذكير مشوار — ٨:٣٠ صباحًا',
    'تذكير دوا — مع الفطار',
  ];

  final List<SukoonRoomSceneV52> _rooms = _morningRooms();
  List<SukoonScheduleSlotV52> _target = _weekendSlots();
  bool _gentleWake = true;
  int _bundlesExported = 0;

  // Sample data: sleep minutes per night, four weeks.
  static const List<double> _thisWeek = <double>[
    390,
    405,
    420,
    435,
    450,
    465,
    480,
    495,
  ];
  static const List<double> _lastWeek = <double>[
    375,
    390,
    405,
    420,
    435,
    450,
    465,
    480,
  ];
  static const List<double> _twoWeeksAgo = <double>[
    360,
    375,
    390,
    405,
    420,
    435,
    450,
    465,
  ];
  static const List<double> _threeWeeksAgo = <double>[
    345,
    360,
    375,
    390,
    405,
    420,
    435,
    450,
  ];

  List<SukoonPeriodDataV49> get _periods => <SukoonPeriodDataV49>[
    SukoonPeriodDataV49(label: 'الأسبوع ده', values: _thisWeek),
    SukoonPeriodDataV49(label: 'الأسبوع الماضي', values: _lastWeek),
    SukoonPeriodDataV49(label: 'من أسبوعين', values: _twoWeeksAgo),
    SukoonPeriodDataV49(label: 'من ثلاث أسابيع', values: _threeWeeksAgo),
  ];

  // Sample data: morning actions already taken.
  final List<SukoonUndoEntryV49> _entries = <SukoonUndoEntryV49>[
    SukoonUndoEntryV49(label: 'تأخير ملخص الصبح عشان دين النوم', undone: false),
    SukoonUndoEntryV49(label: 'حل تعارض «استيقاظ» مع الويك إند', undone: false),
    SukoonUndoEntryV49(label: 'تصدير حزمة نوم الأربع أسابيع', undone: false),
  ];

  void _dropReminder(String reminder) {
    setState(() {
      _reminders.remove(reminder);
      _pushEntry(
        _entries,
        SukoonUndoEntryV49(label: 'إلغاء $reminder', undone: false),
      );
    });
    _snack(context, 'اتلغى التذكير — التراجع في الجزيرة تحت');
  }

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    final debt = _sleepDebt.fold(0, (a, b) => a + b);
    return _page(<Widget>[
      // Sleep-debt numeral first this time.
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            _ar(debt),
            style: SukoonTypeScaleV26.display(palette.accent)
                .copyWith(fontSize: 76, height: 1),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'دقيقة نوم\nناقصة الأسبوع ده',
                  style: SukoonTypeScaleV26.headline(palette.ink),
                ),
                const SizedBox(height: 10),
                Text(
                  'دين النوم بيأخر ملخص الصبح مش بيلغيه — ثلاث '
                  'غرف بتصحى في جزيرة واحدة، ونوم أربع أسابيع '
                  'بيتصدّر ثلاث ملفات، وجدول الشغل بيندمج في '
                  'الويك إند بتعارضاته باينة. الأرقام تجريبية.',
                  style: SukoonTypeScaleV26.body(palette.muted),
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 28),
      _tripleCard(
        context,
        title: 'النوم والمطبخ والصالة بيصحوا معًا',
        caption: 'دلوقتي ٧:٠٠ صباحًا',
        rooms: _rooms,
        nowMinute: 420,
        note:
            'مشاهد الغرف الثلاث بيانات تجريبية — كل غرفة '
            'بتصحى على حرارتها وفي وقتها.',
      ),
      const SizedBox(height: 16),
      _card(
        SukoonSeedToggleV40(
          value: _gentleWake,
          onChanged: (v) => setState(() => _gentleWake = v),
          label: 'صحيان هادي',
          note: 'النور والحرارة بيطلعوا بالتدريج مع المشهد',
        ),
      ),
      _section('النوم — أربع أسابيع وحزمة ثلاث ملفات'),
      _bundleCard(
        title: 'دقائق نوم الليلة',
        exported: _bundlesExported,
        caption:
            'قارن الأربع أسابيع وصدّرها CSV للتحليل '
            'وMarkdown للقراءة وبيان JSON للآلة',
        bundleTitle: 'نوم أربع أسابيع',
        periods: _periods,
        min: 300,
        max: 540,
        unit: 'دقيقة',
        onExport: (bundle) {
          setState(() => _bundlesExported++);
          _bundleReceipt(context, bundle);
        },
      ),
      _section('جدول الشغل في الويك إند — التعارض باين'),
      _mergeCard(
        title: 'دمج جدول الشغل في الويك إند',
        caption:
            '«استيقاظ» و«تهدئة» نفس الاسم والوقت '
            'بحرارة وتفعيل مختلفين',
        sourceName: 'أيام الشغل',
        targetName: 'الويك إند',
        source: _workdaySlots,
        target: _target,
        onMerged: (result) {
          setState(() => _target = result.merged);
          _mergeReceipt(context, result);
        },
      ),
      _section('تذكيرات الصبح — التراجع خمس مراحل'),
      _valueHead(
        'تذكيرات شغالة',
        _ar(_reminders.length),
        'الغي أي تذكير وهتلاقي طريقه لجزيرة التراجع — سحبة '
            'عميقة بترجع آخر خمس حاجات مرة واحدة',
      ),
      const SizedBox(height: 16),
      if (_reminders.isEmpty)
        Text(
          'مفيش تذكيرات — الصبح هادي على الآخر.',
          style: SukoonTypeScaleV26.body(palette.muted),
        )
      else
        for (final reminder in _reminders)
          _deleteRow(
            title: reminder,
            detail: 'تذكير تجريبي معلن في العرض ده',
            onDelete: () => _dropReminder(reminder),
          ),
      const SizedBox(height: 6),
      for (final entry in _entries) _actionRow(entry),
      const SizedBox(height: 6),
      SukoonUndoSwipePreview5V52(
        entries: _entries,
        onUndoSteps: (n) => setState(() => _undoSteps(_entries, n)),
        onRedoSteps: (n) => setState(() => _redoSteps(_entries, n)),
        dark: false,
      ),
      _demoNote(
        'إلغاء تذكير مش نهاية العالم — المعاينة بتسمّي اللي '
        'هيرجع في كل مرحلة قبل التأكيد.',
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Duet (v32 textual kit recomposed) — song-sections count
// header derived from the declared sections list, three
// studio rooms in one live island, recording minutes
// across four weeks exported as a three-file bundle,
// rehearsal/recording schedules merged with explicit
// conflict choices, and takes in the five-stage undo
// island.
// ---------------------------------------------------------------------------

/// Three studio rooms at ٣:٠٠ عصرًا (minute ٩٠٠).
/// Sample data.
List<SukoonRoomSceneV52> _studioRooms() => const <SukoonRoomSceneV52>[
  SukoonRoomSceneV52(
    name: 'غرفة التسجيل',
    fromScene: 'بروفة',
    toScene: 'تسجيل',
    fromTemp: 21.0,
    toTemp: 20.0,
    startMinute: 870,
    durationMinutes: 60,
  ),
  SukoonRoomSceneV52(
    name: 'غرفة المكس',
    fromScene: 'تسجيل',
    toScene: 'مكس',
    fromTemp: 20.5,
    toTemp: 19.5,
    startMinute: 885,
    durationMinutes: 45,
  ),
  SukoonRoomSceneV52(
    name: 'غرفة الاستماع',
    fromScene: 'مكس',
    toScene: 'مراجعة',
    fromTemp: 22.0,
    toTemp: 21.0,
    startMinute: 880,
    durationMinutes: 50,
  ),
];

/// Rehearsal schedule (source). Sample data. «لازمة»
/// ٤:٠٠ عصرًا and «استراحة» ٥:٣٠ conflict with the
/// recording target below.
const List<SukoonScheduleSlotV52> _rehearsalSlots = <SukoonScheduleSlotV52>[
  SukoonScheduleSlotV52(
    label: 'كوبليه',
    minute: 900,
    enabled: true,
    temp: 20.0,
  ),
  SukoonScheduleSlotV52(label: 'لازمة', minute: 960, enabled: true, temp: 19.5),
  SukoonScheduleSlotV52(
    label: 'استراحة',
    minute: 1050,
    enabled: true,
    temp: 22.0,
  ),
];

/// Recording schedule (target). Sample data.
List<SukoonScheduleSlotV52> _recordingSlots() => <SukoonScheduleSlotV52>[
  SukoonScheduleSlotV52(label: 'لازمة', minute: 960, enabled: true, temp: 21.5),
  SukoonScheduleSlotV52(label: 'جسر', minute: 1020, enabled: true, temp: 20.0),
  SukoonScheduleSlotV52(
    label: 'استراحة',
    minute: 1050,
    enabled: false,
    temp: 22.0,
  ),
];

class V52DuetScreen extends StatefulWidget {
  const V52DuetScreen({super.key});
  @override
  State<V52DuetScreen> createState() => _V52DuetScreenState();
}

class _V52DuetScreenState extends State<V52DuetScreen> {
  // Sample data: the song's sections as read from its
  // lyrics. The header count is this list's length.
  static const List<String> _sections = <String>[
    'مقدمة',
    'كوبليه',
    'لازمة',
    'جسر',
    'لازمة أخيرة',
  ];

  // Sample data: recorded takes, declared here;
  // deleting one lands in the undo island below.
  final List<String> _takes = <String>[
    'تيك الكوبليه — التالت',
    'تيك اللازمة — التاني',
    'تيك الجسر — الأول',
    'تيك اللازمة الأخيرة — الرابع',
  ];

  final List<SukoonRoomSceneV52> _rooms = _studioRooms();
  List<SukoonScheduleSlotV52> _target = _recordingSlots();
  bool _quietStudio = true;
  int _bundlesExported = 0;

  // Sample data: recording minutes per session, four weeks.
  static const List<double> _thisWeek = <double>[
    35,
    48,
    62,
    78,
    96,
    118,
    142,
    170,
  ];
  static const List<double> _lastWeek = <double>[
    32,
    44,
    57,
    72,
    89,
    110,
    133,
    160,
  ];
  static const List<double> _twoWeeksAgo = <double>[
    29,
    40,
    52,
    66,
    82,
    102,
    124,
    150,
  ];
  static const List<double> _threeWeeksAgo = <double>[
    26,
    36,
    47,
    60,
    75,
    94,
    115,
    140,
  ];

  List<SukoonPeriodDataV49> get _periods => <SukoonPeriodDataV49>[
    SukoonPeriodDataV49(label: 'الأسبوع ده', values: _thisWeek),
    SukoonPeriodDataV49(label: 'الأسبوع الماضي', values: _lastWeek),
    SukoonPeriodDataV49(label: 'من أسبوعين', values: _twoWeeksAgo),
    SukoonPeriodDataV49(label: 'من ثلاث أسابيع', values: _threeWeeksAgo),
  ];

  // Sample data: studio actions already taken.
  final List<SukoonUndoEntryV49> _entries = <SukoonUndoEntryV49>[
    SukoonUndoEntryV49(label: 'تثبيت تقسيم الكلمات لأجزاء', undone: false),
    SukoonUndoEntryV49(
      label: 'حل تعارض «لازمة» مع جدول التسجيل',
      undone: false,
    ),
    SukoonUndoEntryV49(label: 'تصدير حزمة جلسات ببيان JSON', undone: false),
  ];

  void _dropTake(String take) {
    setState(() {
      _takes.remove(take);
      _pushEntry(
        _entries,
        SukoonUndoEntryV49(label: 'حذف $take', undone: false),
      );
    });
    _snack(context, 'اتحذف التيك — التراجع في الجزيرة تحت');
  }

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    return _page(<Widget>[
      // Sections numeral on the end side this time.
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'الكلمات نفسها\nبتقسم الأغنية',
                  style: SukoonTypeScaleV26.headline(palette.ink),
                ),
                const SizedBox(height: 10),
                Text(
                  '${_sections.join('، ')} — ثلاث غرف استوديو '
                  'في جزيرة واحدة، وجلسات بتتصدّر ثلاث ملفات، '
                  'وجدول البروفة بيندمج في التسجيل بتعارضاته '
                  'باينة. الكلمات والتيكات بيانات تجريبية.',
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
                _ar(_sections.length),
                style: SukoonTypeScaleV26.display(palette.accent)
                    .copyWith(fontSize: 76, height: 1),
              ),
              Text(
                'أجزاء في الأغنية',
                style: SukoonTypeScaleV26.caption(palette.muted),
              ),
            ],
          ),
        ],
      ),
      const SizedBox(height: 28),
      _tripleCard(
        context,
        title: 'التسجيل والمكس والاستماع معًا',
        caption: 'دلوقتي ٣:٠٠ عصرًا',
        rooms: _rooms,
        nowMinute: 900,
        note:
            'مشاهد غرف الاستوديو بيانات تجريبية — الحرارة '
            'واطية عشان الأجهزة والمغنيين يفضلوا مرتاحين.',
      ),
      const SizedBox(height: 16),
      _card(
        SukoonSeedToggleV40(
          value: _quietStudio,
          onChanged: (v) => setState(() => _quietStudio = v),
          label: 'هدوء الاستوديو أثناء التسجيل',
          note: 'مفيش إشعارات ولا تغيير مشهد مفاجئ في التيك',
        ),
      ),
      _section('الجلسات — أربع أسابيع وحزمة ثلاث ملفات'),
      _bundleCard(
        title: 'دقائق تسجيل الجلسة',
        exported: _bundlesExported,
        caption:
            'قارن الأربع أسابيع وصدّرها ثلاث ملفات '
            'تتبعت للمنتج مرة واحدة',
        bundleTitle: 'جلسات تسجيل أربع أسابيع',
        periods: _periods,
        min: 0,
        max: 190,
        unit: 'دقيقة',
        onExport: (bundle) {
          setState(() => _bundlesExported++);
          _bundleReceipt(context, bundle);
        },
      ),
      _section('جدول البروفة في التسجيل — التعارض باين'),
      _mergeCard(
        title: 'دمج جدول البروفة في التسجيل',
        caption:
            '«لازمة» و«استراحة» نفس الاسم والوقت '
            'بحرارة وتفعيل مختلفين',
        sourceName: 'البروفة',
        targetName: 'التسجيل',
        source: _rehearsalSlots,
        target: _target,
        onMerged: (result) {
          setState(() => _target = result.merged);
          _mergeReceipt(context, result);
        },
      ),
      _section('التيكات — التراجع خمس مراحل'),
      _valueHead(
        'تيكات محفوظة',
        _ar(_takes.length),
        'احذف أي تيك وهتلاقي طريقه لجزيرة التراجع — سحبة '
            'عميقة بترجع آخر خمس حاجات مرة واحدة',
      ),
      const SizedBox(height: 16),
      if (_takes.isEmpty)
        Text(
          'مفيش تيكات — الأغنية لسه ما اتسجلتش.',
          style: SukoonTypeScaleV26.body(palette.muted),
        )
      else
        for (final take in _takes)
          _deleteRow(
            title: take,
            detail: 'تيك تجريبي معلن في العرض ده',
            onDelete: () => _dropTake(take),
          ),
      const SizedBox(height: 6),
      for (final entry in _entries) _actionRow(entry),
      const SizedBox(height: 6),
      SukoonUndoSwipePreview5V52(
        entries: _entries,
        onUndoSteps: (n) => setState(() => _undoSteps(_entries, n)),
        onRedoSteps: (n) => setState(() => _redoSteps(_entries, n)),
        dark: false,
      ),
      _demoNote(
        'كل مرحلة سحب بتسمّي تيكاتها قبل التأكيد — '
        'مفيش تيك بيضيع بالغلط.',
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Audience (dark, v32 textual kit recomposed) — night
// header, check-ins as deletable rows feeding the
// five-stage undo island first, hall/backstage/foyer in
// one island on a dark surface, show schedules merged
// with explicit conflict choices, and attendance across
// four shows exported as a three-file bundle. All on a
// dark page.
// ---------------------------------------------------------------------------

/// Three venue rooms at ٧:٠٠ مساءً (minute ١١٤٠).
/// Sample data.
List<SukoonRoomSceneV52> _venueRooms() => const <SukoonRoomSceneV52>[
  SukoonRoomSceneV52(
    name: 'القاعة',
    fromScene: 'استقبال',
    toScene: 'عرض',
    fromTemp: 22.0,
    toTemp: 20.5,
    startMinute: 1110,
    durationMinutes: 60,
  ),
  SukoonRoomSceneV52(
    name: 'الكواليس',
    fromScene: 'تجهيز',
    toScene: 'عرض',
    fromTemp: 21.0,
    toTemp: 20.0,
    startMinute: 1125,
    durationMinutes: 45,
  ),
  SukoonRoomSceneV52(
    name: 'البهو',
    fromScene: 'استقبال',
    toScene: 'استراحة',
    fromTemp: 23.0,
    toTemp: 21.5,
    startMinute: 1120,
    durationMinutes: 50,
  ),
];

/// First-show schedule (source). Sample data. «فتح
/// الأبواب» ٦:٣٠ مساءً and «استراحة» ٨:٣٠ conflict
/// with the second-show target below.
const List<SukoonScheduleSlotV52> _firstShowSlots = <SukoonScheduleSlotV52>[
  SukoonScheduleSlotV52(
    label: 'فتح الأبواب',
    minute: 1110,
    enabled: true,
    temp: 22.0,
  ),
  SukoonScheduleSlotV52(
    label: 'بداية العرض',
    minute: 1140,
    enabled: true,
    temp: 20.5,
  ),
  SukoonScheduleSlotV52(
    label: 'استراحة',
    minute: 1230,
    enabled: true,
    temp: 21.5,
  ),
];

/// Second-show schedule (target). Sample data.
List<SukoonScheduleSlotV52> _secondShowSlots() => <SukoonScheduleSlotV52>[
  SukoonScheduleSlotV52(
    label: 'فتح الأبواب',
    minute: 1110,
    enabled: true,
    temp: 20.0,
  ),
  SukoonScheduleSlotV52(
    label: 'تحية الجمهور',
    minute: 1320,
    enabled: true,
    temp: 21.0,
  ),
  SukoonScheduleSlotV52(
    label: 'استراحة',
    minute: 1230,
    enabled: false,
    temp: 21.5,
  ),
];

class V52AudienceDarkScreen extends StatefulWidget {
  const V52AudienceDarkScreen({super.key});
  @override
  State<V52AudienceDarkScreen> createState() => _V52AudienceDarkScreenState();
}

class _V52AudienceDarkScreenState extends State<V52AudienceDarkScreen> {
  // Sample data: tonight's checked-in seats, declared
  // here; removing one lands in the undo island below.
  final List<String> _checkIns = <String>[
    'مقعد أ-١٢ — دخل أوفلاين',
    'مقعد أ-١٣ — دخل أوفلاين',
    'مقعد ب-٤ — دخل بمزامنة',
    'مقعد ب-٥ — دخل أوفلاين',
    'مقعد ج-٩ — دخل بمزامنة',
  ];

  final List<SukoonRoomSceneV52> _rooms = _venueRooms();
  List<SukoonScheduleSlotV52> _target = _secondShowSlots();
  bool _nightQuiet = true;
  int _bundlesExported = 0;

  // Sample data: attendance per show, four shows.
  static const List<double> _thisShow = <double>[
    120,
    145,
    168,
    190,
    215,
    238,
    260,
    285,
  ];
  static const List<double> _lastShow = <double>[
    110,
    133,
    155,
    176,
    200,
    222,
    244,
    268,
  ];
  static const List<double> _twoShowsAgo = <double>[
    100,
    121,
    142,
    162,
    185,
    206,
    228,
    250,
  ];
  static const List<double> _threeShowsAgo = <double>[
    90,
    109,
    128,
    148,
    170,
    190,
    212,
    233,
  ];

  List<SukoonPeriodDataV49> get _periods => <SukoonPeriodDataV49>[
    SukoonPeriodDataV49(label: 'العرض ده', values: _thisShow),
    SukoonPeriodDataV49(label: 'العرض الماضي', values: _lastShow),
    SukoonPeriodDataV49(label: 'من عرضين', values: _twoShowsAgo),
    SukoonPeriodDataV49(label: 'من ثلاث عروض', values: _threeShowsAgo),
  ];

  // Sample data: venue actions already taken tonight.
  final List<SukoonUndoEntryV49> _entries = <SukoonUndoEntryV49>[
    SukoonUndoEntryV49(label: 'فتح أبواب القاعة ٦:٣٠ مساءً', undone: false),
    SukoonUndoEntryV49(
      label: 'حل تعارض «فتح الأبواب» بين العرضين',
      undone: false,
    ),
    SukoonUndoEntryV49(label: 'تصدير حزمة حضور ببيان JSON', undone: false),
  ];

  void _dropCheckIn(String checkIn) {
    setState(() {
      _checkIns.remove(checkIn);
      _pushEntry(
        _entries,
        SukoonUndoEntryV49(label: 'شيل من الدخول: $checkIn', undone: false),
      );
    });
    _snack(context, 'اتشال من الدخول — التراجع في الجزيرة تحت');
  }

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.darkPalette;
    return _page(dark: true, <Widget>[
      // Night header: quiet eyebrow, headline, check-in
      // count derived from the declared list.
      Row(
        children: <Widget>[
          SukoonSeedMarkV26(size: 9, color: palette.seed),
          const SizedBox(width: 8),
          Text(
            'الجمهور بالليل',
            style: SukoonTypeScaleV26.caption(palette.muted),
          ),
          const Spacer(),
          Text(
            '${_ar(_checkIns.length)} مقاعد دخلت الليلة',
            style: SukoonTypeScaleV26.caption(palette.accent),
          ),
        ],
      ),
      const SizedBox(height: 18),
      Text(
        'مقعدك مكتوب\nوالدخول أوفلاين',
        style: SukoonTypeScaleV26.headline(palette.ink),
      ),
      const SizedBox(height: 10),
      Text(
        'دخول بيشتغل من غير نت ويرجع بخمس مراحل، وثلاث '
        'غرف عرض في جزيرة واحدة، وحضور أربع عروض بيتصدّر '
        'ثلاث ملفات — كل ده على سطح داكن ما يزعجش العين.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      const SizedBox(height: 28),
      _card(
        dark: true,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'دخول الليلة',
              _ar(_checkIns.length),
              'شيل أي مقعد وهيلاقي طريقه لجزيرة التراجع تحت — '
                  'سحبة عميقة بترجع آخر خمس حاجات مرة واحدة',
              dark: true,
            ),
            const SizedBox(height: 16),
            if (_checkIns.isEmpty)
              Text(
                'مفيش دخول لسه — الأبواب لسه ما فتحتش.',
                style: SukoonTypeScaleV26.body(palette.muted),
              )
            else
              for (final checkIn in _checkIns)
                _deleteRow(
                  title: checkIn,
                  detail: 'دخول تجريبي معلن في العرض ده',
                  onDelete: () => _dropCheckIn(checkIn),
                  dark: true,
                ),
            const SizedBox(height: 8),
            SukoonSeedToggleV40(
              value: _nightQuiet,
              onChanged: (v) => setState(() => _nightQuiet = v),
              label: 'هدوء الليل في القاعة',
              note: 'نور خافت وصوت واطي بين الفصول',
              dark: true,
            ),
          ],
        ),
      ),
      _section('غرف العرض — جزيرة واحدة ليلًا', dark: true),
      _tripleCard(
        context,
        title: 'القاعة والكواليس والبهو معًا',
        caption: 'دلوقتي ٧:٠٠ مساءً',
        rooms: _rooms,
        nowMinute: 1140,
        note: 'مشاهد غرف العرض وحرارتها بيانات تجريبية.',
        dark: true,
      ),
      _section('جدول العرض الأول في الثاني — التعارض باين', dark: true),
      _mergeCard(
        title: 'دمج جدول العرض الأول في الثاني',
        caption:
            '«فتح الأبواب» و«استراحة» نفس الاسم '
            'والوقت بحرارة وتفعيل مختلفين',
        sourceName: 'العرض الأول',
        targetName: 'العرض الثاني',
        source: _firstShowSlots,
        target: _target,
        onMerged: (result) {
          setState(() => _target = result.merged);
          _mergeReceipt(context, result);
        },
        dark: true,
      ),
      _section('الحضور — أربع عروض وحزمة ثلاث ملفات', dark: true),
      _bundleCard(
        title: 'مقاعد ممتلئة في العرض',
        exported: _bundlesExported,
        caption:
            'قارن الأربع عروض وصدّرها ثلاث ملفات '
            'مع بعض',
        bundleTitle: 'حضور أربع عروض',
        periods: _periods,
        min: 0,
        max: 320,
        unit: 'مقعد',
        onExport: (bundle) {
          setState(() => _bundlesExported++);
          _bundleReceipt(context, bundle);
        },
        dark: true,
      ),
      _section('إجراءات القاعة — التراجع خمس مراحل', dark: true),
      _valueHead(
        'إجراءات شغالة',
        _ar(_liveCount(_entries)),
        'من ${_ar(_entries.length)} — اسحب أعمق وارجع '
            'خمس خطوات لو شلت مقعد بالغلط',
        dark: true,
      ),
      const SizedBox(height: 16),
      for (final entry in _entries) _actionRow(entry, dark: true),
      const SizedBox(height: 6),
      SukoonUndoSwipePreview5V52(
        entries: _entries,
        onUndoSteps: (n) => setState(() => _undoSteps(_entries, n)),
        onRedoSteps: (n) => setState(() => _redoSteps(_entries, n)),
        dark: true,
      ),
      _demoNote(
        'التراجع بيرجّع المقعد أو الإجراء زي ما كان — '
        'والمعاينة بتسمّيه في كل مرحلة قبل التأكيد.',
        dark: true,
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Gen13 — all four controls live, light then dark, each
// section with its own state. The five-stage undo island
// sits near the end of the light section, synced with
// the action rows beside it; the dark section repeats
// all four on a dark surface.
// ---------------------------------------------------------------------------

/// Living-room schedule (source). Sample data. «سهرة»
/// ٦:٠٠ مساءً and «تهدئة» ١٠:٠٠ مساءً conflict with
/// the office target below.
const List<SukoonScheduleSlotV52> _livingSlots = <SukoonScheduleSlotV52>[
  SukoonScheduleSlotV52(label: 'صباح', minute: 420, enabled: true, temp: 20.5),
  SukoonScheduleSlotV52(label: 'سهرة', minute: 1080, enabled: true, temp: 21.0),
  SukoonScheduleSlotV52(
    label: 'تهدئة',
    minute: 1320,
    enabled: true,
    temp: 18.0,
  ),
];

/// Office schedule (target). Sample data.
List<SukoonScheduleSlotV52> _officeSlots() => <SukoonScheduleSlotV52>[
  SukoonScheduleSlotV52(label: 'شغل', minute: 540, enabled: true, temp: 22.0),
  SukoonScheduleSlotV52(label: 'سهرة', minute: 1080, enabled: true, temp: 19.0),
  SukoonScheduleSlotV52(
    label: 'تهدئة',
    minute: 1320,
    enabled: false,
    temp: 18.0,
  ),
];

class V52Gen13Screen extends StatefulWidget {
  const V52Gen13Screen({super.key, this.presetUndone = false});

  /// Starts with the newest action already undone, so the
  /// island's mini history shows its struck entry at once
  /// and a deep drag previews undoing the five before it.
  final bool presetUndone;
  @override
  State<V52Gen13Screen> createState() => _V52Gen13ScreenState();
}

class _V52Gen13ScreenState extends State<V52Gen13Screen> {
  // Sample data: three rooms mid-transition at ٢:٣٠ ظهرًا.
  final List<SukoonRoomSceneV52> _rooms = _homeRooms();
  List<SukoonScheduleSlotV52> _target = _officeSlots();
  int _bundlesExported = 0;

  // Dark section keeps its own state, so the two never fight.
  final List<SukoonRoomSceneV52> _darkRooms = _homeRooms();
  List<SukoonScheduleSlotV52> _darkTarget = _officeSlots();
  int _darkBundlesExported = 0;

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
  // the drag preview reads the same next steps. Seven
  // entries so all five stages have something to name even
  // with the newest preset undone.
  late final List<SukoonUndoEntryV49> _entries = <SukoonUndoEntryV49>[
    SukoonUndoEntryV49(label: 'نور الصالة ٧٨٪', undone: false),
    SukoonUndoEntryV49(label: 'حل تعارض «سهرة»', undone: false),
    SukoonUndoEntryV49(label: 'حزمة المصروف ببيان JSON', undone: false),
    SukoonUndoEntryV49(label: 'متابعة الغرف الثلاث', undone: false),
    SukoonUndoEntryV49(label: 'مشهد «عصر»', undone: false),
    SukoonUndoEntryV49(label: 'قيلولة غرفة النوم', undone: false),
    SukoonUndoEntryV49(label: 'تهدئة النوم', undone: widget.presetUndone),
  ];
  final List<SukoonUndoEntryV49> _darkEntries = <SukoonUndoEntryV49>[
    SukoonUndoEntryV49(label: 'تعتيم غرفة النوم لليل', undone: false),
    SukoonUndoEntryV49(label: 'متابعة الغرف الثلاث في الجزيرة', undone: false),
    SukoonUndoEntryV49(label: 'حل تعارض «تهدئة» مع المكتب', undone: false),
    SukoonUndoEntryV49(label: 'تصدير حزمة مصروف ببيان JSON', undone: false),
    SukoonUndoEntryV49(label: 'مشهد «نوم» ١٠ مساءً', undone: false),
    SukoonUndoEntryV49(label: 'إغلاق المكتب لليوم', undone: false),
  ];

  void _addAction() {
    setState(() {
      _pushEntry(
        _entries,
        SukoonUndoEntryV49(
          label:
              'إجراء جديد — متابعة ${_rooms.first.name} '
              'في الجزيرة الثلاثية',
          undone: false,
        ),
      );
    });
    _snack(context, 'اتسجل الإجراء — اسحب أعمق في الجزيرة وارجع خمس خطوات');
  }

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    const darkPalette = SukoonV28Palette.darkPalette;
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
                    'الجيل الثالث عشر كله',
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
            '52',
            style: SukoonTypeScaleV26.display(palette.ink)
                .copyWith(fontSize: 92, height: 0.95),
          ),
        ],
      ),
      const SizedBox(height: 28),
      _tripleCard(
        context,
        title: 'ثلاث غرف في جزيرة واحدة',
        caption: 'دلوقتي ٢:٣٠ ظهرًا',
        rooms: _rooms,
        nowMinute: 870,
        note:
            'مشاهد الغرف الثلاث بيانات تجريبية — اضغط أي '
            'غرفة والجزيرة تسمّيها وحرارتها دلوقتي.',
      ),
      const SizedBox(height: 20),
      _mergeCard(
        title: 'دمج جدول الصالة في المكتب',
        caption:
            '«سهرة» و«تهدئة» نفس الاسم والوقت '
            'بحرارة وتفعيل مختلفين',
        sourceName: 'الصالة',
        targetName: 'المكتب',
        source: _livingSlots,
        target: _target,
        onMerged: (result) {
          setState(() => _target = result.merged);
          _mergeReceipt(context, result);
        },
      ),
      const SizedBox(height: 20),
      _bundleCard(
        title: 'مدى أربع فترات بمقارنة وحزمة',
        exported: _bundlesExported,
        caption:
            'مصروف بقالة الأسبوع بالجنيه، قارن الأربع '
            'شهور وصدّرها ثلاث ملفات مع بعض',
        bundleTitle: 'مصروف بقالة أربع شهور',
        periods: _periods,
        min: 300,
        max: 2000,
        unit: 'ج.م',
        onExport: (bundle) {
          setState(() => _bundlesExported++);
          _bundleReceipt(context, bundle);
        },
      ),
      _section('جزيرة التراجع — خمس مراحل'),
      _valueHead(
        'إجراءاتك',
        _ar(_liveCount(_entries)),
        'إجراء لسه شغال من ${_ar(_entries.length)} — زوّد واحد '
            'واسحب في الجزيرة، وكل عمق مرحلة لحد خمس خطوات',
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
      SukoonUndoSwipePreview5V52(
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
      _section('الجيل الثالث عشر ليلًا'),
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
            _tripleCard(
              context,
              title: 'الجزيرة الثلاثية ليلًا',
              caption: 'دلوقتي ٢:٣٠ ظهرًا على سطح داكن',
              rooms: _darkRooms,
              nowMinute: 870,
              note: 'نفس الغرف الثلاث والبيانات التجريبية اللي فوق.',
              dark: true,
            ),
            const SizedBox(height: 20),
            _mergeCard(
              title: 'دمج الجداول ليلًا',
              caption: 'نفس تعارضات «سهرة» و«تهدئة» على سطح داكن',
              sourceName: 'الصالة',
              targetName: 'المكتب',
              source: _livingSlots,
              target: _darkTarget,
              onMerged: (result) {
                setState(() => _darkTarget = result.merged);
                _mergeReceipt(context, result);
              },
              dark: true,
            ),
            const SizedBox(height: 20),
            _bundleCard(
              title: 'مقارنة وحزمة أربع فترات ليلًا',
              exported: _darkBundlesExported,
              caption:
                  'مصروف بقالة الأسبوع بالجنيه، نفس '
                  'الأربع شهور من القسم الداكن',
              bundleTitle: 'مصروف بقالة أربع شهور',
              periods: _periods,
              min: 300,
              max: 2000,
              unit: 'ج.م',
              onExport: (bundle) {
                setState(() => _darkBundlesExported++);
                _bundleReceipt(context, bundle);
              },
              dark: true,
            ),
            const SizedBox(height: 24),
            _valueHead(
              'جزيرة الخمس مراحل ليلًا',
              _ar(_liveCount(_darkEntries)),
              'إجراء لسه شغال من ${_ar(_darkEntries.length)} — '
                  'اسحب أعمق وارجع خمس خطوات مرة واحدة',
              dark: true,
            ),
            const SizedBox(height: 16),
            SukoonUndoSwipePreview5V52(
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
