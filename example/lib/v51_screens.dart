import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v51 demo — controls generation 12. Each v50
// editor grows one more dimension: the live island now
// carries TWO rooms at once (both transitions stacked in
// one black island, saying whether they move together);
// the four-period compare exports a BUNDLE — CSV and
// Markdown files together in one host call; copying a
// room schedule becomes a MERGE — the union of slots,
// never deleting or disabling what the target had, diff
// preview first; and the undo island previews FOUR
// stages (one to four steps) as the drag deepens.
// Recomposed here from the remaining textual kits of
// v32: commerce, social, media (dark). Solid calm
// surfaces, functional glass only for island/sheet, one
// sage accent, gold seed micro, no glow, no gradient,
// no emoji icons. Headers vary per screen on purpose
// (dual-room headline + 51 / orders numeral / friends
// count / night-media eyebrow / audit count) — the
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

/// The living room's day as scenes. Sample data: Cairo winter.
SukoonRoomSceneV51 _livingRoom() => const SukoonRoomSceneV51(
  id: 'living',
  name: 'الصالة',
  points: <SukoonScenePointV49>[
    SukoonScenePointV49(label: 'نوم', hour: 0, temp: 16.0),
    SukoonScenePointV49(label: 'صباح', hour: 6, temp: 17.5),
    SukoonScenePointV49(label: 'عمل', hour: 9, temp: 19.5),
    SukoonScenePointV49(label: 'عصر', hour: 15, temp: 25.5),
    SukoonScenePointV49(label: 'سهرة', hour: 18, temp: 21.0),
    SukoonScenePointV49(label: 'نوم', hour: 22, temp: 17.0),
  ],
);

/// The bedroom's own day — its curve never moves the
/// living room's. Sample data.
SukoonRoomSceneV51 _bedroomRoom() => const SukoonRoomSceneV51(
  id: 'bedroom',
  name: 'غرفة النوم',
  points: <SukoonScenePointV49>[
    SukoonScenePointV49(label: 'نوم', hour: 0, temp: 17.0),
    SukoonScenePointV49(label: 'استيقاظ', hour: 7, temp: 18.0),
    SukoonScenePointV49(label: 'قراءة', hour: 13, temp: 20.5),
    SukoonScenePointV49(label: 'قيلولة', hour: 15, temp: 22.0),
    SukoonScenePointV49(label: 'سهرة', hour: 20, temp: 20.0),
    SukoonScenePointV49(label: 'نوم', hour: 23, temp: 16.5),
  ],
);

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

/// Rooms of the flat, each with its own schedule — merging
/// one into another unions their slots and never deletes
/// or disables what the target already had. Sample data:
/// light/warmth run ٠–١, slots are the moments that
/// room's climate applies.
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

/// Honest bundle receipt: both filenames and the total
/// size read off the exported bundle itself — saving or
/// sharing the two files is the host app's job, said out
/// loud. The library writes no files.
void _bundleReceipt(BuildContext context, SukoonExportBundleV51 bundle) {
  _snack(
    context,
    'اتجهزت حزمة ${bundle.joinedNames} — '
    '${_ar(bundle.files.length)} ملف، ${_ar(bundle.totalChars)} حرف، '
    'والمضيف يقدر يحفظهم أو يشاركهم',
  );
}

// Undo four-stage bookkeeping. The island previews one
// step, then two, three, then four («أربع خطوات») as the
// drag deepens; undo marks the newest live entries
// undone and redo brings back the oldest undone ones, so
// any list beside it stays one source of truth. Adding a
// fresh action clears the undone tail, like every real
// stack.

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
/// where a deep drag can take it back with the three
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

// ---------------------------------------------------------------------------
// Hub — dual-room headline with the 51 on the end side,
// live dual-room island hero (both rooms transitioning
// together in one island), four-stage undo island demo
// with a live add-action button, nav cards to the
// recomposed v32 kits, gen12, v50.
// ---------------------------------------------------------------------------

class V51HubScreen extends StatefulWidget {
  const V51HubScreen({super.key, required this.onOpenV50});
  final VoidCallback onOpenV50;
  @override
  State<V51HubScreen> createState() => _V51HubScreenState();
}

class _V51HubScreenState extends State<V51HubScreen> {
  // Sample data: two rooms, each with its own day scenes,
  // edited live in the hero island.
  SukoonRoomSceneV51 _living = _livingRoom();
  SukoonRoomSceneV51 _bedroom = _bedroomRoom();
  bool _islandLive = true;

  // Sample data: actions already taken today; the drag
  // previews one, two, three, then four undo steps.
  final List<SukoonUndoEntryV49> _entries = <SukoonUndoEntryV49>[
    SukoonUndoEntryV49(label: 'تشغيل نور الصالة على ٧٨٪', undone: false),
    SukoonUndoEntryV49(label: 'دمج جدول الصالة في المكتب', undone: false),
    SukoonUndoEntryV49(label: 'تصدير حزمة مقارنة المصروف', undone: false),
    SukoonUndoEntryV49(label: 'متابعة الغرفتين في جزيرة واحدة', undone: false),
    SukoonUndoEntryV49(label: 'تأكيد مشهد «عصر» الساعة ٣ عصرًا', undone: false),
  ];

  void _roomChanged(String id, List<SukoonScenePointV49> points) {
    setState(() {
      if (id == _living.id) {
        _living = _living.copyWith(points: points);
      } else {
        _bedroom = _bedroom.copyWith(points: points);
      }
    });
  }

  void _addAction() {
    final next = _nextPoint(_living.points, 14.5);
    setState(() {
      _pushEntry(
        _entries,
        SukoonUndoEntryV49(
          label: 'متابعة مشهد «${next.label}» في الجزيرة المزدوجة',
          undone: false,
        ),
      );
    });
    _snack(context, 'اتسجل الإجراء — اسحب أعمق في الجزيرة وارجع أربع خطوات');
  }

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    final dual = sukoonDualRoomTransitionV51(
      first: _living,
      second: _bedroom,
      nowHour: 14.5,
      transitionMinutes: 60,
    );
    return _page(<Widget>[
      Row(
        children: <Widget>[
          SukoonSeedMarkV26(size: 9, color: palette.seed),
          const SizedBox(width: 8),
          Text(
            'الجيل الثاني عشر — غرفتين في جزيرة',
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
      // Headline leads, the 51 closes the line.
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'غرفتين\nفي جزيرة واحدة',
                  style: SukoonTypeScaleV26.headline(palette.ink),
                ),
                const SizedBox(height: 10),
                Text(
                  'جزيرة حية شايلة انتقالين مع بعض، ومقارنة بتتصدّر حزمة ملفين، ودمج جداول ما بيحذفش حاجة، وتراجع بأربع مراحل في سحبة واحدة.',
                  style: SukoonTypeScaleV26.body(palette.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Text(
            '51',
            style: SukoonTypeScaleV26.display(palette.accent)
                .copyWith(fontSize: 76, height: 1),
          ),
        ],
      ),
      const SizedBox(height: 28),
      // Live dual-room hero: the control IS the hero.
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'الصالة وغرفة النوم معًا',
              '${_arDec(dual.soonest.next.temp)}°',
              'دلوقتي ٢:٣٠ ظهرًا — أقرب تغيير في ${dual.soonestRoom.name} '
                  'بعد ${_ar(dual.soonestMinutes)} دقيقة، والجزيرة '
                  'شايلة الغرفتين وبتقول بيتحركوا مع بعض ولا لأ',
            ),
            const SizedBox(height: 12),
            SukoonDualRoomLiveIslandV51(
              firstRoom: _living,
              secondRoom: _bedroom,
              currentHour: 14.5,
              onRoomChanged: _roomChanged,
              transitionMinutes: 60,
              dark: false,
            ),
            _demoNote(
              'مشاهد الغرفتين وحرارتهما بيانات تجريبية ليوم شتا في '
              'القاهرة — عدّل حرارة المشهد اللي جاي في غرفة، '
              'والتانية ما تتأثرش.',
            ),
            const SizedBox(height: 20),
            SukoonSeedToggleV40(
              value: _islandLive,
              onChanged: (v) => setState(() => _islandLive = v),
              label: 'الجزيرة المزدوجة شغالة',
              note: 'بتفضل باينة وشايلة انتقال الغرفتين طول اليوم',
            ),
          ],
        ),
      ),
      _section('جزيرة التراجع — أربع مراحل'),
      _valueHead(
        'إجراءات النهاردة',
        _ar(_liveCount(_entries)),
        'إجراء لسه شغال من ${_ar(_entries.length)} — كل ما تسحب '
            'أعمق، المعاينة بتكبر: خطوة، خطوتين، ثلاث، أربع خطوات',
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
      SukoonUndoSwipePreview4V51(
        entries: _entries,
        onUndoSteps: (n) => setState(() => _undoSteps(_entries, n)),
        onRedoSteps: (n) => setState(() => _redoSteps(_entries, n)),
        dark: false,
      ),
      _demoNote(
        'المعاينة بتسمّي اللي هيتراجع عنه في كل مرحلة قبل ما '
        'تسيب صباعك — والإفلات بيأكد المرحلة اللي وصلتها.',
      ),
      _section('ثلاثي v32 النصي — اتركّب من جديد بالعناصر'),
      _navCard(
        context,
        icon: Icons.shopping_bag_rounded,
        label: 'تجارة',
        note: 'محل ومخزن في جزيرة، ومبيعات حزمة ملفين، وطلبات بأربع مراحل',
        onTap: () => _push(context, 'تجارة', const V51CommerceScreen()),
      ),
      _navCard(
        context,
        icon: Icons.groups_rounded,
        label: 'تواصل',
        note: 'مجلس وسطح معًا، وتفاعل أربع أسابيع، وجداول لقاءات بتندمج',
        onTap: () => _push(context, 'تواصل', const V51SocialScreen()),
      ),
      _navCard(
        context,
        icon: Icons.movie_rounded,
        label: 'وسائط الليل',
        note: 'قائمة مشاهدة بترجع، وجداول عرض على سطح داكن هادي',
        onTap: () => _push(
          context,
          'وسائط الليل',
          const V51MediaDarkScreen(),
          dark: true,
        ),
      ),
      _navCard(
        context,
        icon: Icons.dashboard_customize_rounded,
        label: 'كل عناصر الجيل الثاني عشر',
        note: 'الأربعة كلهم حيين، فاتح وداكن، والتراجع أربع مراحل',
        onTap: () =>
            _push(context, 'كل عناصر الجيل الثاني عشر', const V51Gen12Screen()),
      ),
      _navCard(
        context,
        icon: Icons.history_rounded,
        label: 'مركز v50 — الجيل الحادي عشر',
        note: 'جزيرة حية لغرفة واحدة وملف واحد ونسخ بفرق وثلاث مراحل',
        onTap: widget.onOpenV50,
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Commerce (v32 textual kit recomposed) — orders numeral
// header derived from the declared order list, shop and
// stockroom in one live island, sales across four weeks
// exported as a two-file bundle, department schedules
// merged as a union, and order actions in the four-stage
// undo island.
// ---------------------------------------------------------------------------

/// The shop floor's day as scenes. Sample data.
SukoonRoomSceneV51 _shopRoom() => const SukoonRoomSceneV51(
  id: 'shop',
  name: 'المحل',
  points: <SukoonScenePointV49>[
    SukoonScenePointV49(label: 'إغلاق', hour: 0, temp: 17.0),
    SukoonScenePointV49(label: 'فتح', hour: 9, temp: 20.0),
    SukoonScenePointV49(label: 'ذروة', hour: 13, temp: 23.0),
    SukoonScenePointV49(label: 'عروض', hour: 15, temp: 24.5),
    SukoonScenePointV49(label: 'سهرة', hour: 20, temp: 21.5),
    SukoonScenePointV49(label: 'إغلاق', hour: 23, temp: 18.0),
  ],
);

/// The stockroom's day, on its own curve. Sample data.
SukoonRoomSceneV51 _stockRoom() => const SukoonRoomSceneV51(
  id: 'stock',
  name: 'المخزن',
  points: <SukoonScenePointV49>[
    SukoonScenePointV49(label: 'هدوء', hour: 0, temp: 16.0),
    SukoonScenePointV49(label: 'استلام', hour: 8, temp: 18.5),
    SukoonScenePointV49(label: 'فرز', hour: 12, temp: 20.0),
    SukoonScenePointV49(label: 'تجهيز', hour: 15, temp: 21.0),
    SukoonScenePointV49(label: 'شحن', hour: 18, temp: 19.5),
    SukoonScenePointV49(label: 'هدوء', hour: 22, temp: 16.5),
  ],
);

/// Shop departments with their schedules. Sample data.
List<SukoonRoomScheduleV49> _shopRooms() => <SukoonRoomScheduleV49>[
  SukoonRoomScheduleV49(
    id: 'shop',
    name: 'المحل',
    light: 0.9,
    warmth: 0.45,
    schedule: <SukoonScheduleSlotV49>[
      SukoonScheduleSlotV49(label: 'فتح', hour: 9, minute: 0, enabled: true),
      SukoonScheduleSlotV49(label: 'عروض', hour: 15, minute: 0, enabled: true),
      SukoonScheduleSlotV49(
        label: 'إغلاق',
        hour: 23,
        minute: 0,
        enabled: false,
      ),
    ],
  ),
  SukoonRoomScheduleV49(
    id: 'stock',
    name: 'المخزن',
    light: 0.65,
    warmth: 0.3,
    schedule: <SukoonScheduleSlotV49>[
      SukoonScheduleSlotV49(label: 'استلام', hour: 8, minute: 0, enabled: true),
      SukoonScheduleSlotV49(label: 'شحن', hour: 18, minute: 0, enabled: true),
    ],
  ),
  SukoonRoomScheduleV49(
    id: 'office',
    name: 'المكتب',
    light: 0.8,
    warmth: 0.55,
    schedule: <SukoonScheduleSlotV49>[
      SukoonScheduleSlotV49(
        label: 'حسابات',
        hour: 10,
        minute: 0,
        enabled: true,
      ),
      SukoonScheduleSlotV49(
        label: 'مراجعة',
        hour: 16,
        minute: 0,
        enabled: false,
      ),
      SukoonScheduleSlotV49(label: 'إغلاق', hour: 23, minute: 0, enabled: true),
    ],
  ),
];

class V51CommerceScreen extends StatefulWidget {
  const V51CommerceScreen({super.key});
  @override
  State<V51CommerceScreen> createState() => _V51CommerceScreenState();
}

class _V51CommerceScreenState extends State<V51CommerceScreen> {
  // Sample data: today's open orders, declared here; the
  // header numeral is this list's length. Cancelling one
  // lands in the undo island below.
  final List<String> _orders = <String>[
    'طلب قماش — ١٢ متر',
    'طلب إكسسوار — ٤٠ قطعة',
    'طلب تغليف — ٢٠٠ علبة',
    'طلب شحن — محافظتين',
    'طلب عرض — واجهة المحل',
  ];

  SukoonRoomSceneV51 _shop = _shopRoom();
  SukoonRoomSceneV51 _stock = _stockRoom();
  List<SukoonRoomScheduleV49> _rooms = _shopRooms();
  bool _openLate = true;
  int _bundlesExported = 0;

  // Sample data: sales per day, EGP, four weeks.
  static const List<double> _thisWeek = <double>[
    1800,
    2400,
    3100,
    3900,
    4700,
    5600,
    6600,
    7800,
  ];
  static const List<double> _lastWeek = <double>[
    1600,
    2150,
    2800,
    3500,
    4250,
    5100,
    6000,
    7100,
  ];
  static const List<double> _twoWeeksAgo = <double>[
    1400,
    1900,
    2500,
    3150,
    3850,
    4600,
    5450,
    6450,
  ];
  static const List<double> _threeWeeksAgo = <double>[
    1200,
    1650,
    2200,
    2800,
    3450,
    4150,
    4950,
    5900,
  ];

  List<SukoonPeriodDataV49> get _periods => <SukoonPeriodDataV49>[
    SukoonPeriodDataV49(label: 'الأسبوع ده', values: _thisWeek),
    SukoonPeriodDataV49(label: 'الأسبوع الماضي', values: _lastWeek),
    SukoonPeriodDataV49(label: 'من أسبوعين', values: _twoWeeksAgo),
    SukoonPeriodDataV49(label: 'من ثلاث أسابيع', values: _threeWeeksAgo),
  ];

  // Sample data: order actions already taken today.
  final List<SukoonUndoEntryV49> _entries = <SukoonUndoEntryV49>[
    SukoonUndoEntryV49(label: 'تأكيد طلب القماش', undone: false),
    SukoonUndoEntryV49(label: 'دمج جدول المخزن في المحل', undone: false),
    SukoonUndoEntryV49(label: 'تصدير حزمة مبيعات الأسبوع', undone: false),
  ];

  void _roomChanged(String id, List<SukoonScenePointV49> points) {
    setState(() {
      if (id == _shop.id) {
        _shop = _shop.copyWith(points: points);
      } else {
        _stock = _stock.copyWith(points: points);
      }
    });
  }

  void _dropOrder(String order) {
    setState(() {
      _orders.remove(order);
      _pushEntry(
        _entries,
        SukoonUndoEntryV49(label: 'إلغاء $order', undone: false),
      );
    });
    _snack(context, 'اتلغى الطلب — التراجع في الجزيرة تحت');
  }

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    final dual = sukoonDualRoomTransitionV51(
      first: _shop,
      second: _stock,
      nowHour: 14.5,
      transitionMinutes: 60,
    );
    return _page(<Widget>[
      // Orders numeral first this time.
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            _ar(_orders.length),
            style: SukoonTypeScaleV26.display(palette.accent)
                .copyWith(fontSize: 76, height: 1),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'طلبات النهاردة\nعلى الطاولة',
                  style: SukoonTypeScaleV26.headline(palette.ink),
                ),
                const SizedBox(height: 10),
                Text(
                  'المحل والمخزن في جزيرة واحدة، والمبيعات بتتصدّر '
                  'حزمة ملفين، وجداول الأقسام بتندمج من غير ما '
                  'حاجة تضيع. الطلبات بيانات تجريبية.',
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
              'المحل والمخزن معًا',
              '${_arDec(dual.soonest.next.temp)}°',
              'أقرب تغيير في ${dual.soonestRoom.name} بعد '
                  '${_ar(dual.soonestMinutes)} دقيقة — والجزيرة '
                  'بتقول الاتنين بيتحركوا مع بعض ولا لأ',
            ),
            const SizedBox(height: 12),
            SukoonDualRoomLiveIslandV51(
              firstRoom: _shop,
              secondRoom: _stock,
              currentHour: 14.5,
              onRoomChanged: _roomChanged,
              transitionMinutes: 60,
              dark: false,
            ),
            _demoNote(
              'مشاهد المحل والمخزن بيانات تجريبية — كل واحد له '
              'منحناه، وتعديل واحد ما يحرّكش التاني.',
            ),
            const SizedBox(height: 20),
            SukoonSeedToggleV40(
              value: _openLate,
              onChanged: (v) => setState(() => _openLate = v),
              label: 'المحل فاتح لوقت متأخر',
              note: 'السهرة شغالة والمخزن بيجهّز شحن بكرة',
            ),
          ],
        ),
      ),
      _section('المبيعات — أربع أسابيع وحزمة ملفين'),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'مبيعات اليوم بالجنيه',
              _ar(_bundlesExported),
              'حزمة اتصدّرت لحد دلوقتي — قارن الأربع أسابيع '
                  'وصدّرها CSV للمحاسبة وMarkdown للقراءة مع بعض',
            ),
            const SizedBox(height: 12),
            SukoonRangeCompareBundleV51(
              periods: _periods,
              min: 1000,
              max: 8500,
              unit: 'ج.م',
              onExportBundle: (bundle) {
                setState(() => _bundlesExported++);
                _bundleReceipt(context, bundle);
              },
              dark: false,
            ),
            _demoNote(
              'أرقام الأسابيع بيانات تجريبية معلنة — والحزمة '
              'بتطلع من نفس الأرقام اللي شايفها.',
            ),
          ],
        ),
      ),
      _section('أقسام المحل — دمج ما بيحذفش'),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'جداول المحل والمخزن والمكتب',
              '${_ar(_enabledSlots(_rooms))}/${_ar(_totalSlots(_rooms))}',
              'ادمج جدول قسم في قسم تاني — الاتحاد بيضيف '
                  'الجديد ويفعّل المشترك، ومفيش موعد بيتحذف',
            ),
            const SizedBox(height: 12),
            SukoonRoomScheduleMergeV51(
              rooms: _rooms,
              onChanged: (rooms) => setState(() => _rooms = rooms),
              dark: false,
            ),
            _demoNote('الأقسام وجداولها بيانات تجريبية.'),
          ],
        ),
      ),
      _section('طلبات النهاردة — التراجع أربع مراحل'),
      _valueHead(
        'طلبات مفتوحة',
        _ar(_orders.length),
        'الغي أي طلب وهتلاقي طريقه لجزيرة التراجع — سحبة '
            'عميقة بترجع آخر أربع حاجات مرة واحدة',
      ),
      const SizedBox(height: 16),
      if (_orders.isEmpty)
        Text(
          'مفيش طلبات مفتوحة — اليوم خلص بدري.',
          style: SukoonTypeScaleV26.body(palette.muted),
        )
      else
        for (final order in _orders)
          _deleteRow(
            title: order,
            detail: 'طلب تجريبي معلن في العرض ده',
            onDelete: () => _dropOrder(order),
          ),
      const SizedBox(height: 6),
      for (final entry in _entries) _actionRow(entry),
      const SizedBox(height: 6),
      SukoonUndoSwipePreview4V51(
        entries: _entries,
        onUndoSteps: (n) => setState(() => _undoSteps(_entries, n)),
        onRedoSteps: (n) => setState(() => _redoSteps(_entries, n)),
        dark: false,
      ),
      _demoNote(
        'إلغاء طلب مش نهاية العالم — المعاينة بتسمّي اللي '
        'هيرجع في كل مرحلة قبل التأكيد.',
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Social (v32 textual kit recomposed) — friends count
// header derived from the declared friends list, majlis
// and rooftop in one live island, interaction minutes
// across four weeks exported as a bundle, meetup-room
// schedules merged as a union, and invitations in the
// four-stage undo island.
// ---------------------------------------------------------------------------

/// The majlis day as scenes. Sample data.
SukoonRoomSceneV51 _majlisRoom() => const SukoonRoomSceneV51(
  id: 'majlis',
  name: 'المجلس',
  points: <SukoonScenePointV49>[
    SukoonScenePointV49(label: 'هدوء', hour: 0, temp: 16.5),
    SukoonScenePointV49(label: 'قهوة', hour: 10, temp: 19.0),
    SukoonScenePointV49(label: 'شغل', hour: 13, temp: 21.0),
    SukoonScenePointV49(label: 'لمة', hour: 15, temp: 23.5),
    SukoonScenePointV49(label: 'سهرة', hour: 20, temp: 20.5),
    SukoonScenePointV49(label: 'هدوء', hour: 23, temp: 17.0),
  ],
);

/// The rooftop day, on its own curve. Sample data.
SukoonRoomSceneV51 _roofRoom() => const SukoonRoomSceneV51(
  id: 'roof',
  name: 'السطح',
  points: <SukoonScenePointV49>[
    SukoonScenePointV49(label: 'هدوء', hour: 0, temp: 15.0),
    SukoonScenePointV49(label: 'شمس', hour: 9, temp: 21.0),
    SukoonScenePointV49(label: 'ظل', hour: 13, temp: 25.0),
    SukoonScenePointV49(label: 'عصر', hour: 15, temp: 24.0),
    SukoonScenePointV49(label: 'غروب', hour: 18, temp: 20.0),
    SukoonScenePointV49(label: 'نجوم', hour: 22, temp: 16.0),
  ],
);

/// Meetup corners with their schedules. Sample data.
List<SukoonRoomScheduleV49> _socialRooms() => <SukoonRoomScheduleV49>[
  SukoonRoomScheduleV49(
    id: 'majlis',
    name: 'المجلس',
    light: 0.72,
    warmth: 0.68,
    schedule: <SukoonScheduleSlotV49>[
      SukoonScheduleSlotV49(label: 'قهوة', hour: 10, minute: 0, enabled: true),
      SukoonScheduleSlotV49(label: 'لمة', hour: 15, minute: 0, enabled: true),
      SukoonScheduleSlotV49(label: 'سهرة', hour: 20, minute: 0, enabled: false),
    ],
  ),
  SukoonRoomScheduleV49(
    id: 'roof',
    name: 'السطح',
    light: 0.95,
    warmth: 0.4,
    schedule: <SukoonScheduleSlotV49>[
      SukoonScheduleSlotV49(label: 'عصر', hour: 15, minute: 0, enabled: true),
      SukoonScheduleSlotV49(label: 'غروب', hour: 18, minute: 0, enabled: true),
    ],
  ),
  SukoonRoomScheduleV49(
    id: 'library',
    name: 'المكتبة',
    light: 0.58,
    warmth: 0.75,
    schedule: <SukoonScheduleSlotV49>[
      SukoonScheduleSlotV49(label: 'قراءة', hour: 11, minute: 0, enabled: true),
      SukoonScheduleSlotV49(label: 'سهرة', hour: 20, minute: 0, enabled: true),
      SukoonScheduleSlotV49(label: 'نقاش', hour: 19, minute: 0, enabled: false),
    ],
  ),
];

class V51SocialScreen extends StatefulWidget {
  const V51SocialScreen({super.key});
  @override
  State<V51SocialScreen> createState() => _V51SocialScreenState();
}

class _V51SocialScreenState extends State<V51SocialScreen> {
  // Sample data: who is in the group. The header count
  // is this list's length, nothing else.
  static const List<String> _friends = <String>[
    'أحمد',
    'سارة',
    'كريم',
    'منى',
    'يوسف',
  ];

  // Sample data: open invitations, declared here;
  // cancelling one lands in the undo island below.
  final List<String> _invites = <String>[
    'دعوة لمة العصر — المجلس',
    'دعوة غروب — السطح',
    'دعوة نقاش كتاب — المكتبة',
    'دعوة سهرة الجمعة — المجلس',
  ];

  SukoonRoomSceneV51 _majlis = _majlisRoom();
  SukoonRoomSceneV51 _roof = _roofRoom();
  List<SukoonRoomScheduleV49> _rooms = _socialRooms();
  bool _quietHours = false;
  int _bundlesExported = 0;

  // Sample data: interaction minutes per day, four weeks.
  static const List<double> _thisWeek = <double>[
    25,
    38,
    52,
    70,
    92,
    118,
    150,
    190,
  ];
  static const List<double> _lastWeek = <double>[
    22,
    33,
    46,
    62,
    82,
    105,
    134,
    170,
  ];
  static const List<double> _twoWeeksAgo = <double>[
    19,
    29,
    40,
    54,
    72,
    92,
    118,
    150,
  ];
  static const List<double> _threeWeeksAgo = <double>[
    16,
    24,
    34,
    46,
    62,
    80,
    102,
    130,
  ];

  List<SukoonPeriodDataV49> get _periods => <SukoonPeriodDataV49>[
    SukoonPeriodDataV49(label: 'الأسبوع ده', values: _thisWeek),
    SukoonPeriodDataV49(label: 'الأسبوع الماضي', values: _lastWeek),
    SukoonPeriodDataV49(label: 'من أسبوعين', values: _twoWeeksAgo),
    SukoonPeriodDataV49(label: 'من ثلاث أسابيع', values: _threeWeeksAgo),
  ];

  // Sample data: group actions already taken.
  final List<SukoonUndoEntryV49> _entries = <SukoonUndoEntryV49>[
    SukoonUndoEntryV49(label: 'تثبيت لمة العصر في المجلس', undone: false),
    SukoonUndoEntryV49(label: 'دمج جدول السطح في المجلس', undone: false),
    SukoonUndoEntryV49(label: 'تصدير حزمة تفاعل الأسبوع', undone: false),
  ];

  void _roomChanged(String id, List<SukoonScenePointV49> points) {
    setState(() {
      if (id == _majlis.id) {
        _majlis = _majlis.copyWith(points: points);
      } else {
        _roof = _roof.copyWith(points: points);
      }
    });
  }

  void _dropInvite(String invite) {
    setState(() {
      _invites.remove(invite);
      _pushEntry(
        _entries,
        SukoonUndoEntryV49(label: 'إلغاء $invite', undone: false),
      );
    });
    _snack(context, 'اتلغت الدعوة — التراجع في الجزيرة تحت');
  }

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    final dual = sukoonDualRoomTransitionV51(
      first: _majlis,
      second: _roof,
      nowHour: 14.5,
      transitionMinutes: 60,
    );
    return _page(<Widget>[
      // Friends numeral on the end side this time.
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'لمة بتكبر\nيوم بعد يوم',
                  style: SukoonTypeScaleV26.headline(palette.ink),
                ),
                const SizedBox(height: 10),
                Text(
                  '${_friends.join('، ')} — المجلس والسطح في جزيرة '
                  'واحدة، والتفاعل بيتصدّر حزمة ملفين، وجداول '
                  'اللقاءات بتندمج. الأسماء بيانات تجريبية.',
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
                _ar(_friends.length),
                style: SukoonTypeScaleV26.display(palette.accent)
                    .copyWith(fontSize: 76, height: 1),
              ),
              Text(
                'أصحاب في اللمة',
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
              'المجلس والسطح معًا',
              '${_arDec(dual.soonest.next.temp)}°',
              'أقرب تغيير في ${dual.soonestRoom.name} بعد '
                  '${_ar(dual.soonestMinutes)} دقيقة — لمة جوه '
                  'وعصر بره بيتحركوا في نفس الجزيرة',
            ),
            const SizedBox(height: 12),
            SukoonDualRoomLiveIslandV51(
              firstRoom: _majlis,
              secondRoom: _roof,
              currentHour: 14.5,
              onRoomChanged: _roomChanged,
              transitionMinutes: 60,
              dark: false,
            ),
            _demoNote(
              'مشاهد المجلس والسطح بيانات تجريبية — حرارة السطح '
              'حقيقية الشمس، وحرارة المجلس حرارة اللمة.',
            ),
            const SizedBox(height: 20),
            SukoonSeedToggleV40(
              value: _quietHours,
              onChanged: (v) => setState(() => _quietHours = v),
              label: 'ساعات هدوء للجروب',
              note: 'مفيش إشعارات لمة بعد نص الليل',
            ),
          ],
        ),
      ),
      _section('التفاعل — أربع أسابيع وحزمة ملفين'),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'دقائق تفاعل اليوم',
              _ar(_bundlesExported),
              'حزمة اتصدّرت لحد دلوقتي — قارن الأربع أسابيع '
                  'وصدّرها ملفين يتبعتوا للجروب مرة واحدة',
            ),
            const SizedBox(height: 12),
            SukoonRangeCompareBundleV51(
              periods: _periods,
              min: 0,
              max: 210,
              unit: 'دقيقة',
              onExportBundle: (bundle) {
                setState(() => _bundlesExported++);
                _bundleReceipt(context, bundle);
              },
              dark: false,
            ),
            _demoNote('دقائق الأسابيع بيانات تجريبية معلنة.'),
          ],
        ),
      ),
      _section('أركان اللقاء — دمج ما بيحذفش'),
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'جداول المجلس والسطح والمكتبة',
              '${_ar(_enabledSlots(_rooms))}/${_ar(_totalSlots(_rooms))}',
              'ادمج جدول ركن في ركن تاني — المواعيد بتتحد '
                  'ومفيش لقاء بيضيع في الدمج',
            ),
            const SizedBox(height: 12),
            SukoonRoomScheduleMergeV51(
              rooms: _rooms,
              onChanged: (rooms) => setState(() => _rooms = rooms),
              dark: false,
            ),
            _demoNote('الأركان وجداولها بيانات تجريبية.'),
          ],
        ),
      ),
      _section('الدعوات — التراجع أربع مراحل'),
      _valueHead(
        'دعوات مفتوحة',
        _ar(_invites.length),
        'الغي أي دعوة وهتلاقي طريقها لجزيرة التراجع — '
            'سحبة عميقة بترجع آخر أربع حاجات مرة واحدة',
      ),
      const SizedBox(height: 16),
      if (_invites.isEmpty)
        Text(
          'مفيش دعوات مفتوحة — اللمة الجاية لسه ما اتحددتش.',
          style: SukoonTypeScaleV26.body(palette.muted),
        )
      else
        for (final invite in _invites)
          _deleteRow(
            title: invite,
            detail: 'دعوة تجريبية معلنة في العرض ده',
            onDelete: () => _dropInvite(invite),
          ),
      const SizedBox(height: 6),
      for (final entry in _entries) _actionRow(entry),
      const SizedBox(height: 6),
      SukoonUndoSwipePreview4V51(
        entries: _entries,
        onUndoSteps: (n) => setState(() => _undoSteps(_entries, n)),
        onRedoSteps: (n) => setState(() => _redoSteps(_entries, n)),
        dark: false,
      ),
      _demoNote(
        'كل مرحلة سحب بتسمّي دعواتها قبل التأكيد — '
        'مفيش لمة بتتلغي بالغلط.',
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Media (dark, v32 textual kit recomposed) — night
// header, watchlist as deletable rows feeding the
// four-stage undo island, living room and screening
// room in one island on a dark surface, viewing
// schedules merged as a union, and watch hours across
// four weeks exported as a bundle. All on a dark page.
// ---------------------------------------------------------------------------

/// The living room's viewing day as scenes. Sample data.
SukoonRoomSceneV51 _watchLivingRoom() => const SukoonRoomSceneV51(
  id: 'living',
  name: 'الصالة',
  points: <SukoonScenePointV49>[
    SukoonScenePointV49(label: 'هدوء', hour: 0, temp: 17.0),
    SukoonScenePointV49(label: 'أخبار', hour: 8, temp: 19.0),
    SukoonScenePointV49(label: 'مباراة', hour: 13, temp: 21.5),
    SukoonScenePointV49(label: 'فيلم', hour: 15, temp: 22.5),
    SukoonScenePointV49(label: 'سهرة', hour: 21, temp: 20.0),
    SukoonScenePointV49(label: 'هدوء', hour: 23, temp: 17.5),
  ],
);

/// The screening room's day, on its own curve. Sample data.
SukoonRoomSceneV51 _screenRoom() => const SukoonRoomSceneV51(
  id: 'screen',
  name: 'غرفة العرض',
  points: <SukoonScenePointV49>[
    SukoonScenePointV49(label: 'هدوء', hour: 0, temp: 16.0),
    SukoonScenePointV49(label: 'وثائقي', hour: 11, temp: 18.5),
    SukoonScenePointV49(label: 'مسلسل', hour: 14, temp: 20.0),
    SukoonScenePointV49(label: 'فيلم', hour: 15, temp: 21.0),
    SukoonScenePointV49(label: 'سهرة', hour: 22, temp: 18.0),
  ],
);

/// Viewing corners with their schedules. Sample data.
List<SukoonRoomScheduleV49> _mediaRooms() => <SukoonRoomScheduleV49>[
  SukoonRoomScheduleV49(
    id: 'living',
    name: 'الصالة',
    light: 0.62,
    warmth: 0.6,
    schedule: <SukoonScheduleSlotV49>[
      SukoonScheduleSlotV49(label: 'أخبار', hour: 8, minute: 0, enabled: true),
      SukoonScheduleSlotV49(label: 'فيلم', hour: 15, minute: 0, enabled: true),
      SukoonScheduleSlotV49(label: 'سهرة', hour: 21, minute: 0, enabled: false),
    ],
  ),
  SukoonRoomScheduleV49(
    id: 'screen',
    name: 'غرفة العرض',
    light: 0.18,
    warmth: 0.5,
    schedule: <SukoonScheduleSlotV49>[
      SukoonScheduleSlotV49(
        label: 'وثائقي',
        hour: 11,
        minute: 0,
        enabled: true,
      ),
      SukoonScheduleSlotV49(label: 'فيلم', hour: 15, minute: 0, enabled: false),
    ],
  ),
  SukoonRoomScheduleV49(
    id: 'corner',
    name: 'ركن القراءة',
    light: 0.45,
    warmth: 0.8,
    schedule: <SukoonScheduleSlotV49>[
      SukoonScheduleSlotV49(
        label: 'بودكاست',
        hour: 9,
        minute: 0,
        enabled: true,
      ),
      SukoonScheduleSlotV49(label: 'سهرة', hour: 21, minute: 0, enabled: true),
      SukoonScheduleSlotV49(
        label: 'وثائقي',
        hour: 11,
        minute: 0,
        enabled: false,
      ),
    ],
  ),
];

class V51MediaDarkScreen extends StatefulWidget {
  const V51MediaDarkScreen({super.key});
  @override
  State<V51MediaDarkScreen> createState() => _V51MediaDarkScreenState();
}

class _V51MediaDarkScreenState extends State<V51MediaDarkScreen> {
  // Sample data: tonight's watchlist, declared here;
  // removing one lands in the undo island below.
  final List<String> _watchlist = <String>[
    'فيلم الليلة — ساعتين',
    'حلقة المسلسل — ٤٥ دقيقة',
    'وثائقي النيل — ساعة',
    'بودكاست الصبح — ٣٠ دقيقة',
  ];

  SukoonRoomSceneV51 _living = _watchLivingRoom();
  SukoonRoomSceneV51 _screen = _screenRoom();
  List<SukoonRoomScheduleV49> _rooms = _mediaRooms();
  bool _nightQuiet = true;
  int _bundlesExported = 0;

  // Sample data: watch minutes per day, four weeks.
  static const List<double> _thisWeek = <double>[
    40,
    65,
    90,
    120,
    155,
    195,
    240,
    290,
  ];
  static const List<double> _lastWeek = <double>[
    36,
    58,
    80,
    108,
    140,
    176,
    216,
    262,
  ];
  static const List<double> _twoWeeksAgo = <double>[
    32,
    52,
    72,
    96,
    125,
    158,
    194,
    236,
  ];
  static const List<double> _threeWeeksAgo = <double>[
    28,
    45,
    63,
    85,
    110,
    140,
    172,
    210,
  ];

  List<SukoonPeriodDataV49> get _periods => <SukoonPeriodDataV49>[
    SukoonPeriodDataV49(label: 'الأسبوع ده', values: _thisWeek),
    SukoonPeriodDataV49(label: 'الأسبوع الماضي', values: _lastWeek),
    SukoonPeriodDataV49(label: 'من أسبوعين', values: _twoWeeksAgo),
    SukoonPeriodDataV49(label: 'من ثلاث أسابيع', values: _threeWeeksAgo),
  ];

  // Sample data: viewing actions already taken tonight.
  final List<SukoonUndoEntryV49> _entries = <SukoonUndoEntryV49>[
    SukoonUndoEntryV49(label: 'تثبيت فيلم ٣ عصرًا في الصالة', undone: false),
    SukoonUndoEntryV49(label: 'دمج جدول الصالة في غرفة العرض', undone: false),
    SukoonUndoEntryV49(label: 'تصدير حزمة ساعات المشاهدة', undone: false),
  ];

  void _roomChanged(String id, List<SukoonScenePointV49> points) {
    setState(() {
      if (id == _living.id) {
        _living = _living.copyWith(points: points);
      } else {
        _screen = _screen.copyWith(points: points);
      }
    });
  }

  void _dropTitle(String title) {
    setState(() {
      _watchlist.remove(title);
      _pushEntry(
        _entries,
        SukoonUndoEntryV49(label: 'شيل من القايمة: $title', undone: false),
      );
    });
    _snack(context, 'اتشال من القايمة — التراجع في الجزيرة تحت');
  }

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.darkPalette;
    final dual = sukoonDualRoomTransitionV51(
      first: _living,
      second: _screen,
      nowHour: 14.5,
      transitionMinutes: 60,
    );
    return _page(dark: true, <Widget>[
      // Night header: quiet eyebrow, headline, watchlist
      // count derived from the declared list.
      Row(
        children: <Widget>[
          SukoonSeedMarkV26(size: 9, color: palette.seed),
          const SizedBox(width: 8),
          Text(
            'الوسائط بالليل',
            style: SukoonTypeScaleV26.caption(palette.muted),
          ),
          const Spacer(),
          Text(
            '${_ar(_watchlist.length)} عناوين لليلة',
            style: SukoonTypeScaleV26.caption(palette.accent),
          ),
        ],
      ),
      const SizedBox(height: 18),
      Text(
        'سهرة هادية\nعلى شاشة واحدة',
        style: SukoonTypeScaleV26.headline(palette.ink),
      ),
      const SizedBox(height: 10),
      Text(
        'قائمة مشاهدة بتشيل وترجع بأربع مراحل، وغرفتين عرض '
        'في جزيرة واحدة، وساعات مشاهدة بتتصدّر حزمة ملفين — '
        'كل ده على سطح داكن ما يزعجش العين.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      const SizedBox(height: 28),
      _card(
        dark: true,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'قائمة مشاهدة الليلة',
              _ar(_watchlist.length),
              'شيل أي عنوان وهيلاقي طريقه لجزيرة التراجع تحت — '
                  'سحبة عميقة بترجع آخر أربع حاجات مرة واحدة',
              dark: true,
            ),
            const SizedBox(height: 16),
            if (_watchlist.isEmpty)
              Text(
                'القايمة فاضية — السهرة اتلغت ولا إيه؟',
                style: SukoonTypeScaleV26.body(palette.muted),
              )
            else
              for (final title in _watchlist)
                _deleteRow(
                  title: title,
                  detail: 'عنوان تجريبي معلن في العرض ده',
                  onDelete: () => _dropTitle(title),
                  dark: true,
                ),
            const SizedBox(height: 8),
            SukoonSeedToggleV40(
              value: _nightQuiet,
              onChanged: (v) => setState(() => _nightQuiet = v),
              label: 'هدوء الليل في العرض',
              note: 'نور خافت وصوت واطي بعد الفيلم',
              dark: true,
            ),
          ],
        ),
      ),
      _section('غرفتا العرض — جزيرة واحدة ليلًا', dark: true),
      _card(
        dark: true,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'الصالة وغرفة العرض معًا',
              '${_arDec(dual.soonest.next.temp)}°',
              'أقرب تغيير في ${dual.soonestRoom.name} بعد '
                  '${_ar(dual.soonestMinutes)} دقيقة — فيلمين '
                  'بيبدأوا مع بعض في جزيرة واحدة',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonDualRoomLiveIslandV51(
              firstRoom: _living,
              secondRoom: _screen,
              currentHour: 14.5,
              onRoomChanged: _roomChanged,
              transitionMinutes: 60,
              dark: true,
            ),
            _demoNote('مشاهد الغرفتين وحرارتهما بيانات تجريبية.', dark: true),
          ],
        ),
      ),
      _section('أركان المشاهدة — دمج ما بيحذفش', dark: true),
      _card(
        dark: true,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'جداول الصالة والعرض والركن',
              '${_ar(_enabledSlots(_rooms))}/${_ar(_totalSlots(_rooms))}',
              'ادمج جدول ركن في ركن تاني — المواعيد بتتحد '
                  'ومفيش عرض بيضيع',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonRoomScheduleMergeV51(
              rooms: _rooms,
              onChanged: (rooms) => setState(() => _rooms = rooms),
              dark: true,
            ),
            _demoNote('الأركان وجداولها بيانات تجريبية.', dark: true),
          ],
        ),
      ),
      _section('ساعات المشاهدة — أربع أسابيع وحزمة', dark: true),
      _card(
        dark: true,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _valueHead(
              'دقائق مشاهدة اليوم',
              _ar(_bundlesExported),
              'حزمة اتصدّرت لحد دلوقتي — قارن الأربع أسابيع '
                  'وصدّرها ملفين مع بعض',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonRangeCompareBundleV51(
              periods: _periods,
              min: 0,
              max: 320,
              unit: 'دقيقة',
              onExportBundle: (bundle) {
                setState(() => _bundlesExported++);
                _bundleReceipt(context, bundle);
              },
              dark: true,
            ),
            _demoNote('أرقام الأسابيع بيانات تجريبية معلنة.', dark: true),
          ],
        ),
      ),
      _section('إجراءات المشاهدة — التراجع أربع مراحل', dark: true),
      _valueHead(
        'إجراءات شغالة',
        _ar(_liveCount(_entries)),
        'من ${_ar(_entries.length)} — اسحب أعمق وارجع '
            'أربع خطوات لو شلت حاجة بالغلط',
        dark: true,
      ),
      const SizedBox(height: 16),
      for (final entry in _entries) _actionRow(entry, dark: true),
      const SizedBox(height: 6),
      SukoonUndoSwipePreview4V51(
        entries: _entries,
        onUndoSteps: (n) => setState(() => _undoSteps(_entries, n)),
        onRedoSteps: (n) => setState(() => _redoSteps(_entries, n)),
        dark: true,
      ),
      _demoNote(
        'التراجع بيرجّع العنوان أو الإجراء زي ما كان — '
        'والمعاينة بتسمّيه في كل مرحلة قبل التأكيد.',
        dark: true,
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Gen12 — all four controls live, light then dark, each
// section with its own state. The four-stage undo island
// sits near the end of the light section, synced with the
// action rows beside it; the dark section repeats all
// four on a dark surface.
// ---------------------------------------------------------------------------

class V51Gen12Screen extends StatefulWidget {
  const V51Gen12Screen({super.key, this.presetUndone = false});

  /// Starts with the newest action already undone, so the
  /// island's mini history shows its struck entry at once
  /// and a deep drag previews undoing the four before it.
  final bool presetUndone;
  @override
  State<V51Gen12Screen> createState() => _V51Gen12ScreenState();
}

class _V51Gen12ScreenState extends State<V51Gen12Screen> {
  // Sample data: two rooms, each with its own scenes.
  SukoonRoomSceneV51 _living = _livingRoom();
  SukoonRoomSceneV51 _bedroom = _bedroomRoom();
  List<SukoonRoomScheduleV49> _rooms = _homeRooms();
  int _bundlesExported = 0;

  // Dark section keeps its own state, so the two never fight.
  SukoonRoomSceneV51 _darkLiving = _livingRoom();
  SukoonRoomSceneV51 _darkBedroom = _bedroomRoom();
  List<SukoonRoomScheduleV49> _darkRooms = _homeRooms();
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
  // the drag preview reads the same next steps. Six entries
  // so all four stages have something to name even with the
  // newest preset undone.
  late final List<SukoonUndoEntryV49> _entries = <SukoonUndoEntryV49>[
    SukoonUndoEntryV49(label: 'نور الصالة ٧٨٪', undone: false),
    SukoonUndoEntryV49(label: 'دمج الجدول', undone: false),
    SukoonUndoEntryV49(label: 'حزمة المصروف', undone: false),
    SukoonUndoEntryV49(label: 'متابعة الغرفتين', undone: false),
    SukoonUndoEntryV49(label: 'مشهد «عصر»', undone: false),
    SukoonUndoEntryV49(label: 'تهدئة النوم', undone: widget.presetUndone),
  ];
  final List<SukoonUndoEntryV49> _darkEntries = <SukoonUndoEntryV49>[
    SukoonUndoEntryV49(label: 'تعتيم غرفة النوم لليل', undone: false),
    SukoonUndoEntryV49(label: 'متابعة الغرفتين في الجزيرة', undone: false),
    SukoonUndoEntryV49(label: 'دمج جدول غرفة النوم في الصالة', undone: false),
    SukoonUndoEntryV49(label: 'تصدير حزمة مصروف الشهر', undone: false),
    SukoonUndoEntryV49(label: 'مشهد «نوم» ١٠ مساءً', undone: false),
  ];

  void _roomChanged(String id, List<SukoonScenePointV49> points) {
    setState(() {
      if (id == _living.id) {
        _living = _living.copyWith(points: points);
      } else {
        _bedroom = _bedroom.copyWith(points: points);
      }
    });
  }

  void _darkRoomChanged(String id, List<SukoonScenePointV49> points) {
    setState(() {
      if (id == _darkLiving.id) {
        _darkLiving = _darkLiving.copyWith(points: points);
      } else {
        _darkBedroom = _darkBedroom.copyWith(points: points);
      }
    });
  }

  void _addAction() {
    final next = _nextPoint(_living.points, 14.5);
    setState(() {
      _pushEntry(
        _entries,
        SukoonUndoEntryV49(
          label: 'إجراء جديد — اللي جاي «${next.label}» في الجزيرة المزدوجة',
          undone: false,
        ),
      );
    });
    _snack(context, 'اتسجل الإجراء — اسحب أعمق في الجزيرة وارجع أربع خطوات');
  }

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    const darkPalette = SukoonV28Palette.darkPalette;
    final dual = sukoonDualRoomTransitionV51(
      first: _living,
      second: _bedroom,
      nowHour: 14.5,
      transitionMinutes: 60,
    );
    final darkDual = sukoonDualRoomTransitionV51(
      first: _darkLiving,
      second: _darkBedroom,
      nowHour: 14.5,
      transitionMinutes: 60,
    );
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
                    'الجيل الثاني عشر كله',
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
            '51',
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
              'غرفتين في جزيرة واحدة',
              '${_arDec(dual.soonest.next.temp)}°',
              'دلوقتي ٢:٣٠ ظهرًا — أقرب تغيير في ${dual.soonestRoom.name} '
                  'بعد ${_ar(dual.soonestMinutes)} دقيقة، والجزيرة '
                  'شايلة الانتقالين وبتقول بيتحركوا مع بعض ولا لأ',
            ),
            const SizedBox(height: 12),
            SukoonDualRoomLiveIslandV51(
              firstRoom: _living,
              secondRoom: _bedroom,
              currentHour: 14.5,
              onRoomChanged: _roomChanged,
              transitionMinutes: 60,
              dark: false,
            ),
            const SizedBox(height: 28),
            _valueHead(
              'جداول الغرف ودمجها',
              '${_ar(_enabledSlots(_rooms))}/${_ar(_totalSlots(_rooms))}',
              'ادمج جدول غرفة في غرفة تانية — الاتحاد بيضيف '
                  'الجديد ويفعّل المشترك، ومفيش موعد بيتحذف أو يتعطل',
            ),
            const SizedBox(height: 12),
            SukoonRoomScheduleMergeV51(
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
              'مدى أربع فترات بمقارنة وحزمة',
              _ar(_bundlesExported),
              'حزمة اتصدّرت لحد دلوقتي — مصروف بقالة الأسبوع '
                  'بالجنيه، قارن الأربع شهور وصدّرها ملفين مع بعض',
            ),
            const SizedBox(height: 12),
            SukoonRangeCompareBundleV51(
              periods: _periods,
              min: 300,
              max: 2000,
              unit: 'ج.م',
              onExportBundle: (bundle) {
                setState(() => _bundlesExported++);
                _bundleReceipt(context, bundle);
              },
              dark: false,
            ),
            _demoNote(
              'الحزمة بتطلع من نفس أرقام الشاشة (بيانات تجريبية) — '
              'والمضيف هو اللي بيحفظ الملفين أو يشاركهم.',
            ),
          ],
        ),
      ),
      _section('جزيرة التراجع — أربع مراحل'),
      _valueHead(
        'إجراءاتك',
        _ar(_liveCount(_entries)),
        'إجراء لسه شغال من ${_ar(_entries.length)} — زوّد واحد '
            'واسحب في الجزيرة، وكل عمق مرحلة لحد أربع خطوات',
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
      SukoonUndoSwipePreview4V51(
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
      _section('الجيل الثاني عشر ليلًا'),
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
              'الجزيرة المزدوجة ليلًا',
              '${_arDec(darkDual.soonest.next.temp)}°',
              'أقرب تغيير في ${darkDual.soonestRoom.name} بعد '
                  '${_ar(darkDual.soonestMinutes)} دقيقة والجزيرة '
                  'شايلة الغرفتين على سطح داكن',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonDualRoomLiveIslandV51(
              firstRoom: _darkLiving,
              secondRoom: _darkBedroom,
              currentHour: 14.5,
              onRoomChanged: _darkRoomChanged,
              transitionMinutes: 60,
              dark: true,
            ),
            const SizedBox(height: 28),
            _valueHead(
              'دمج الجداول ليلًا',
              '${_ar(_enabledSlots(_darkRooms))}/${_ar(_totalSlots(_darkRooms))}',
              'نفس الغرف — والدمج اتحاد ما بيحذفش، على سطح داكن',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonRoomScheduleMergeV51(
              rooms: _darkRooms,
              onChanged: (rooms) => setState(() => _darkRooms = rooms),
              dark: true,
            ),
            const SizedBox(height: 28),
            _valueHead(
              'مقارنة وحزمة أربع فترات ليلًا',
              _ar(_darkBundlesExported),
              'حزمة اتصدّرت من القسم الداكن — مصروف بقالة '
                  'الأسبوع بالجنيه، نفس الأربع شهور',
              dark: true,
            ),
            const SizedBox(height: 12),
            SukoonRangeCompareBundleV51(
              periods: _periods,
              min: 300,
              max: 2000,
              unit: 'ج.م',
              onExportBundle: (bundle) {
                setState(() => _darkBundlesExported++);
                _bundleReceipt(context, bundle);
              },
              dark: true,
            ),
            const SizedBox(height: 24),
            _valueHead(
              'جزيرة الأربع مراحل ليلًا',
              _ar(_liveCount(_darkEntries)),
              'إجراء لسه شغال من ${_ar(_darkEntries.length)} — '
                  'اسحب أعمق وارجع أربع خطوات مرة واحدة',
              dark: true,
            ),
            const SizedBox(height: 16),
            SukoonUndoSwipePreview4V51(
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
