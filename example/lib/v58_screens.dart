import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v58 demo — controls generation 19. Nine-room
// live island (nine transitions in one black island, rows
// ٥+٤), eight-file export bundle that describes itself with
// Arabic README, CHANGELOG, CONTRIBUTING, SECURITY and
// CODE_OF_CONDUCT beside CSV + Markdown + manifest, schedule
// merge that learns per room AND slot AND weekday AND season
// (each quadruple's confidence and history separate, explained
// in Arabic), eleven-stage compact undo swipe preview whose
// always-visible counter names the current stage above eleven
// mini seed-dots. Remaining textual hubs recomposed with
// controls: mail, garden, theatre (dark). Solid calm surfaces,
// functional glass only island/sheet, one sage accent, gold
// seed micro, no glow/gradient/emoji icons. Arabic RTL, body
// line-height 1.8 via the type scale. Sample data declared in
// place; counts derived.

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

String _ar(num v) => v.round().toString().replaceAllMapped(
  RegExp(r'\d'),
  (m) => '٠١٢٣٤٥٦٧٨٩'[int.parse(m[0]!)],
);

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

Widget _card(Widget child, {bool dark = false}) {
  final palette = SukoonV28Palette.of(dark);
  return Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: palette.surface,
      borderRadius: _petal(30),
      border: Border.all(color: palette.hairline),
    ),
    child: child,
  );
}

Widget _section(String text, {bool dark = false}) {
  final palette = SukoonV28Palette.of(dark);
  return Padding(
    padding: const EdgeInsets.only(top: 32, bottom: 14),
    child: Row(
      children: <Widget>[
        SukoonSeedMarkV26(size: 8, color: palette.seed),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: SukoonTypeScaleV26.eyebrow(palette.muted)),
        ),
      ],
    ),
  );
}

Widget _valueHead(
  String title,
  String value,
  String caption, {
  bool dark = false,
}) {
  final palette = SukoonV28Palette.of(dark);
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Text(title, style: SukoonTypeScaleV26.title(palette.ink)),
          ),
          const SizedBox(width: 12),
          Text(value, style: SukoonTypeScaleV26.display(palette.accent)),
        ],
      ),
      const SizedBox(height: 4),
      Text(caption, style: SukoonTypeScaleV26.body(palette.muted)),
    ],
  );
}

Widget _note(String text, {bool dark = false}) {
  final palette = SukoonV28Palette.of(dark);
  return Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Text(text, style: SukoonTypeScaleV26.caption(palette.muted)),
  );
}

Widget _navRow(
  BuildContext context,
  String index,
  String label,
  String value,
  String note,
  Widget screen, {
  bool dark = false,
}) {
  return InkWell(
    onTap: () => _push(context, label, screen, dark: dark),
    child: SukoonSpecimenRow(
      index: index,
      label: label,
      value: value,
      note: note,
    ),
  );
}

// --- shared sample data (declared, derived counts) ---

/// Nine rooms, every ramp live at ٨:٣٠ (minute ٥١٠):
/// starts ٤٨٠/٤٩٥/٤٧٠/٥٠٠/٤٨٥/٤٩٠/٤٧٥/٥٠٥, lengths
/// ٦٠/٤٥/٨٠/٥٠/٧٠/٥٥/٦٥/٤٠.
List<SukoonRoomSceneV56> _rooms(
  String a,
  String b,
  String c,
  String d,
  String e,
  String f,
  String g,
  String h,
  String i,
) => <SukoonRoomSceneV56>[
  SukoonRoomSceneV56(
    name: a,
    fromScene: 'صباح',
    toScene: 'عمل',
    fromTemp: 20,
    toTemp: 23,
    startMinute: 480,
    durationMinutes: 60,
  ),
  SukoonRoomSceneV56(
    name: b,
    fromScene: 'هدوء',
    toScene: 'قراءة',
    fromTemp: 21,
    toTemp: 22.5,
    startMinute: 495,
    durationMinutes: 45,
  ),
  SukoonRoomSceneV56(
    name: c,
    fromScene: 'نوم',
    toScene: 'صحيان',
    fromTemp: 19,
    toTemp: 22,
    startMinute: 470,
    durationMinutes: 80,
  ),
  SukoonRoomSceneV56(
    name: d,
    fromScene: 'طبخ',
    toScene: 'عشاء',
    fromTemp: 24,
    toTemp: 21.5,
    startMinute: 500,
    durationMinutes: 50,
  ),
  SukoonRoomSceneV56(
    name: e,
    fromScene: 'لعب',
    toScene: 'مذاكرة',
    fromTemp: 20.5,
    toTemp: 22,
    startMinute: 485,
    durationMinutes: 70,
  ),
  SukoonRoomSceneV56(
    name: f,
    fromScene: 'سكون',
    toScene: 'ضيوف',
    fromTemp: 20,
    toTemp: 21.5,
    startMinute: 490,
    durationMinutes: 55,
  ),
  SukoonRoomSceneV56(
    name: g,
    fromScene: 'راحة',
    toScene: 'تركيز',
    fromTemp: 20.5,
    toTemp: 22,
    startMinute: 475,
    durationMinutes: 65,
  ),
  SukoonRoomSceneV56(
    name: h,
    fromScene: 'ليل',
    toScene: 'فجر',
    fromTemp: 19.5,
    toTemp: 21,
    startMinute: 505,
    durationMinutes: 40,
  ),
  SukoonRoomSceneV56(
    name: i,
    fromScene: 'سكون',
    toScene: 'حركة',
    fromTemp: 20,
    toTemp: 22.5,
    startMinute: 488,
    durationMinutes: 58,
  ),
];

const List<SukoonScheduleSlotV56> _sourceSlots = <SukoonScheduleSlotV56>[
  SukoonScheduleSlotV56(label: 'صباحًا', minute: 420, enabled: true, temp: 22),
  SukoonScheduleSlotV56(label: 'شغل', minute: 540, enabled: true, temp: 20.5),
  SukoonScheduleSlotV56(label: 'مساءً', minute: 1140, enabled: false, temp: 21),
  SukoonScheduleSlotV56(label: 'نوم', minute: 1380, enabled: true, temp: 19),
];
const List<SukoonScheduleSlotV56> _targetSlots = <SukoonScheduleSlotV56>[
  SukoonScheduleSlotV56(label: 'صباحًا', minute: 420, enabled: false, temp: 23),
  SukoonScheduleSlotV56(label: 'شغل', minute: 540, enabled: true, temp: 22),
  SukoonScheduleSlotV56(label: 'مساءً', minute: 1140, enabled: true, temp: 21),
];

List<SukoonPeriodDataV49> _periods() => <SukoonPeriodDataV49>[
  SukoonPeriodDataV49(
    label: 'الأسبوع ده',
    values: const [12, 18, 24, 31, 42, 55, 61],
  ),
  SukoonPeriodDataV49(
    label: 'الأسبوع اللي فات',
    values: const [9, 15, 21, 28, 36, 44],
  ),
  SukoonPeriodDataV49(label: 'من أسبوعين', values: const [7, 13, 19, 25, 33]),
  SukoonPeriodDataV49(label: 'من ثلاثة', values: const [5, 11, 17, 22, 29, 38]),
];

Widget _nineCard(
  BuildContext context, {
  required String title,
  required String caption,
  required List<SukoonRoomSceneV56> rooms,
  bool dark = false,
}) {
  final state = sukoonNineRoomTransitionV58(rooms: rooms, nowMinute: 510);
  final warmest = state.states
      .map((s) => s.currentTemp)
      .reduce((a, b) => a > b ? a : b);
  return _card(
    dark: dark,
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _valueHead(
          title,
          '${_arDec(warmest)}°',
          '$caption — ${state.summary}، وأقرب غرفة تخلص: '
              '${state.finishingSoonest?.room.name ?? 'لا واحدة'}',
          dark: dark,
        ),
        const SizedBox(height: 12),
        SukoonNineRoomLiveIslandV58(
          rooms: rooms,
          nowMinute: 510,
          dark: dark,
          onRoomTap: (i) => _snack(
            context,
            '${rooms[i].name}: ${_arDec(state.states[i].currentTemp)}° دلوقتي',
          ),
        ),
        _note('الغرف التسع ومشاهدها بيانات تجريبية معلنة.', dark: dark),
      ],
    ),
  );
}

/// Merge that learns per room AND slot AND weekday: the host
/// owns one learner, seeded with declared past manual
/// choices — this room leans use-source on Saturday morning,
/// keep-target on Sunday morning and Saturday evening, while
/// «النوم» leans keep-target on Saturday morning — to show
/// histories never cross rooms, slots or days; every manual
/// choice in the sheet teaches that triple further, and the
/// card re-reads Saturday morning's confidence and Arabic
/// explanation after each applied merge.
class _MergeLearnHost extends StatefulWidget {
  const _MergeLearnHost({
    required this.title,
    required this.roomName,
    this.dark = false,
  });
  final String title;
  final String roomName;
  final bool dark;
  @override
  State<_MergeLearnHost> createState() => _MergeLearnHostState();
}

class _MergeLearnHostState extends State<_MergeLearnHost> {
  // Saturday = ٦, Sunday = ٧ (DateTime weekday numbering).
  late final SukoonMergeLearnerV58 _learner = SukoonMergeLearnerV58()
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 6,
      season: SukoonSeasonV58.summer,
      resolution: SukoonConflictResolutionV56.useSource,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 6,
      season: SukoonSeasonV58.summer,
      resolution: SukoonConflictResolutionV56.useSource,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 6,
      season: SukoonSeasonV58.summer,
      resolution: SukoonConflictResolutionV56.useSource,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 7,
      season: SukoonSeasonV58.winter,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 7,
      season: SukoonSeasonV58.winter,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 7,
      season: SukoonSeasonV58.winter,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'مساءً',
      minute: 1140,
      weekday: 6,
      season: SukoonSeasonV58.summer,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'مساءً',
      minute: 1140,
      weekday: 6,
      season: SukoonSeasonV58.summer,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: 'النوم',
      label: 'صباحًا',
      minute: 420,
      weekday: 6,
      season: SukoonSeasonV58.summer,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: 'النوم',
      label: 'صباحًا',
      minute: 420,
      weekday: 6,
      season: SukoonSeasonV58.summer,
      resolution: SukoonConflictResolutionV56.keepTarget,
    );
  int _applied = 0;

  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(widget.dark);
    return _card(
      dark: widget.dark,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _valueHead(
            widget.title,
            '${_ar(_learner.confidencePermilleForRoomSlotDaySeason(widget.roomName, 'صباحًا', 420, 6, SukoonSeasonV58.summer))}‰',
            'ثقة دمج «${widget.roomName}» صباح السبت في الصيف وحدها '
                'من اختياراتك فيها — اتطبّق ${_ar(_applied)} مرة '
                'من الشاشة دي، وصباح الأحد في الشتاء ثقته '
                '${_ar(_learner.confidencePermilleForRoomSlotDaySeason(widget.roomName, 'صباحًا', 420, 7, SukoonSeasonV58.winter))}‰ '
                'في الاتجاه التاني، ومساء السبت '
                '${_ar(_learner.confidencePermilleForRoomSlotDaySeason(widget.roomName, 'مساءً', 1140, 6, SukoonSeasonV58.summer))}‰، '
                'و«النوم» صباح السبت '
                '${_ar(_learner.confidencePermilleForRoomSlotDaySeason('النوم', 'صباحًا', 420, 6, SukoonSeasonV58.summer))}‰',
            dark: widget.dark,
          ),
          const SizedBox(height: 8),
          Text(
            _learner.explanationArForRoomSlotDaySeason(
              widget.roomName,
              'صباحًا',
              420,
              6,
              SukoonSeasonV58.summer,
            ),
            style: SukoonTypeScaleV26.body(palette.ink),
          ),
          const SizedBox(height: 12),
          SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonV58(
            target: _targetSlots,
            source: _sourceSlots,
            learner: _learner,
            roomName: widget.roomName,
            weekday: 6,
            season: SukoonSeasonV58.summer,
            dark: widget.dark,
            onApply: (_) {
              setState(() => _applied++);
              _snack(
                context,
                'اتطبّق الدمج — والاختيار اليدوي علّم الغرفة وخانتها ويومها وموسمها',
              );
            },
          ),
          _note(
            'الاختيارات المزروعة في المتعلّم بيانات تجريبية معلنة، '
            'وكل غرفة وخانة ويوم وموسم تتعلّم من اختياراتها وحدها.',
            dark: widget.dark,
          ),
        ],
      ),
    );
  }
}

Widget _bundleCard(
  BuildContext context, {
  required String title,
  required String unit,
  required int exported,
  required VoidCallback onExported,
  bool dark = false,
}) {
  return _card(
    dark: dark,
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _valueHead(
          title,
          _ar(exported),
          'حزمة اتصدّرت — ثمانية ملفات جواها README وCHANGELOG '
          'وCONTRIBUTING وSECURITY وCODE_OF_CONDUCT بالعربي '
          'بيشرحوا ملفاتها وسلوك المشاركة وحدود البصمة، وبيانها '
          'فيه حجم كل ملف وبصمته للتحقق',
          dark: dark,
        ),
        const SizedBox(height: 12),
        SukoonRangeCompareBundleCodeOfConductV58(
          title: title,
          periods: _periods(),
          min: 0,
          max: 70,
          unit: unit,
          dark: dark,
          onExport: (SukoonExportBundleCodeOfConductV58 bundle) {
            final issues = sukoonVerifyBundleManifestV58(bundle);
            onExported();
            _snack(
              context,
              issues.isEmpty
                  ? 'حزمة سليمة: ${bundle.joinedNames}'
                  : 'مشاكل: ${issues.join('، ')}',
            );
          },
        ),
        _note(
          'أرقام الفترات بيانات تجريبية معلنة. البصمة سلامة '
          'محتوى، مش توقيع تشفيري.',
          dark: dark,
        ),
      ],
    ),
  );
}

class _BundleHost extends StatefulWidget {
  const _BundleHost({
    required this.title,
    required this.unit,
    this.dark = false,
  });
  final String title;
  final String unit;
  final bool dark;
  @override
  State<_BundleHost> createState() => _BundleHostState();
}

class _BundleHostState extends State<_BundleHost> {
  int _exported = 0;
  @override
  Widget build(BuildContext context) => _bundleCard(
    context,
    title: widget.title,
    unit: widget.unit,
    dark: widget.dark,
    exported: _exported,
    onExported: () => setState(() => _exported++),
  );
}

class _UndoDemo extends StatefulWidget {
  const _UndoDemo({
    required this.labels,
    this.dark = false,
    this.presetUndone = false,
  });
  final List<String> labels;
  final bool dark;
  final bool presetUndone;
  @override
  State<_UndoDemo> createState() => _UndoDemoState();
}

class _UndoDemoState extends State<_UndoDemo> {
  late List<SukoonUndoEntryV49> _entries = <SukoonUndoEntryV49>[
    for (int i = 0; i < widget.labels.length; i++)
      SukoonUndoEntryV49(
        label: widget.labels[i],
        undone: widget.presetUndone && i == widget.labels.length - 1,
      ),
  ];

  void _apply({required bool undo, required int steps}) {
    setState(() {
      int left = steps;
      final next = List<SukoonUndoEntryV49>.of(_entries);
      for (int i = next.length - 1; i >= 0 && left > 0; i--) {
        if (next[i].undone != undo) {
          next[i] = next[i].copyWith(undone: undo);
          left--;
        }
      }
      _entries = next;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SukoonUndoSwipePreview11V58(
      entries: _entries,
      dark: widget.dark,
      onUndoSteps: (s) => _apply(undo: true, steps: s),
      onRedoSteps: (s) => _apply(undo: false, steps: s),
    );
  }
}

// --- hub ---

class V58HubScreen extends StatelessWidget {
  const V58HubScreen({super.key, required this.onOpenV57});
  final VoidCallback onOpenV57;
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(false);
    return _page([
      Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'الجيل التاسع عشر — تسع غرف في جزيرة',
                  style: SukoonTypeScaleV26.display(palette.ink),
                ),
                const SizedBox(height: 8),
                Text(
                  'حزمة ثمانية ملفات تشرح نفسها وسلوكها، دمج يتعلّم '
                  'لكل غرفة وخانة ويوم وموسم، وتراجع إحدى عشرة مرحلة '
                  'بعدّاد ونقاط مصغّرة.',
                  style: SukoonTypeScaleV26.body(palette.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text('٥٨', style: SukoonTypeScaleV26.display(palette.accent)),
        ],
      ),
      _section('جزيرة التسع غرف — صفين ٥+٤'),
      _nineCard(
        context,
        title: 'البيت كله بيتحرك',
        caption: 'تسع انتقالات في جزيرة سوداء واحدة',
        rooms: _rooms(
          'المعيشة',
          'المكتب',
          'النوم',
          'المطبخ',
          'الأطفال',
          'الضيوف',
          'المخزن',
          'الشرفة',
          'المدخل',
        ),
      ),
      _section('دمج يتعلّم لكل غرفة وخانة ويوم وموسم'),
      const _MergeLearnHost(
        title: 'كل غرفة وخانة ويوم وموسم تتعلّم لوحدها',
        roomName: 'المعيشة',
      ),
      _section('تراجع إحدى عشرة مرحلة بعدّاد ونقاط'),
      _card(
        const _UndoDemo(
          labels: [
            'تفعيل مشهد الصباح',
            'تأجيل التذكير',
            'حفظ البحث',
            'إضافة للسلة',
            'تثبيت المصروف',
            'إرسال الرد',
            'أرشفة الرسالة',
            'تصدير الحزمة',
            'دمج الجدول',
            'حفظ الجدول',
            'تعديل الإعدادات',
            'إغلاق اليوم',
          ],
        ),
      ),
      _section('مراكز معاد تركيبها بالكنترولز'),
      _navRow(
        context,
        '٠١',
        'البريد',
        '٩ مجلدات',
        'جزيرة وحزمة سلوك وتراجع',
        const V58MailScreen(),
      ),
      _navRow(
        context,
        '٠٢',
        'الحديقة',
        'لكل يوم',
        'دمج ري بثقة لكل غرفة وخانة ويوم وموسم',
        const V58GardenScreen(),
      ),
      _navRow(
        context,
        '٠٣',
        'المسرح — ليلًا',
        'CODE_OF_CONDUCT',
        'حزمة تشرح سلوكها بالليل',
        const V58TheatreDarkScreen(),
        dark: true,
      ),
      _navRow(
        context,
        '٠٤',
        'كل عناصر الجيل التاسع عشر',
        '٤ عناصر',
        'فاتح وداكن وسحب إحدى عشرة مرحلة',
        const V58Gen19Screen(),
      ),
      InkWell(
        onTap: onOpenV57,
        child: const SukoonSpecimenRow(
          index: '٥٧',
          label: 'مركز v57 — الجيل الثامن عشر',
          value: '٨ غرف',
          note: 'الأرشيف كله من هناك',
        ),
      ),
      _note(
        'بيانات الشاشة تجريبية معلنة، والأعداد مشتقة منها. '
        'التصدير من شاشات البريد والمسرح',
      ),
    ]);
  }
}

class V58MailScreen extends StatelessWidget {
  const V58MailScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(false);
    return _page([
      Text(
        'بريد هادئ، مجلدات واضحة',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      const SizedBox(height: 8),
      Text(
        'تسع مجلدات بتتجهز، وملخص يتصدّر بحزمة ثمانية ملفات '
        'تشرح نفسها وسلوك المشاركة وحدود بصمتها.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      _section('مجلدات بتتجهز'),
      _nineCard(
        context,
        title: 'تسع مجلدات قريبة',
        caption: 'حالتها بتتغير دلوقتي',
        rooms: _rooms(
          'الوارد',
          'المهم',
          'العمل',
          'العائلة',
          'الفواتير',
          'السفر',
          'الأرشيف',
          'المسودات',
          'المحذوفات',
        ),
      ),
      _section('مقارنة رسائل الأسابيع'),
      const _BundleHost(title: 'رسائل لكل أسبوع', unit: 'رسالة'),
      _section('خطوات البريد — تراجع إحدى عشرة مرحلة'),
      _card(
        const _UndoDemo(
          labels: [
            'تثبيت مصروف',
            'أرشفة إيصال',
            'حذف مسودة',
            'إعادة تسمية',
            'مشاركة كشف',
            'جدولة فاتورة',
            'تمييز كمهم',
            'تصدير الملخص',
            'دمج الحسابات',
            'حفظ النسخة',
            'تعديل الحد',
            'إغلاق اليوم',
          ],
        ),
      ),
    ]);
  }
}

class V58GardenScreen extends StatelessWidget {
  const V58GardenScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(false);
    return _page([
      Text(
        'حديقة على مهلك، كل موسم',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      const SizedBox(height: 8),
      Text(
        'مواعيد ري تندمج بثقة لكل غرفة وخانة ويوم وموسم، وكل '
        'اختيار يدوي درس للموسم ده بس — الصيف مش الشتاء.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      _section('أحواض بتتجهز'),
      _nineCard(
        context,
        title: 'تسع أحواض',
        caption: 'انتقالاتها شغالة دلوقتي',
        rooms: _rooms(
          'الورد',
          'النعناع',
          'الطماطم',
          'الخيار',
          'الريحان',
          'الليمون',
          'الياسمين',
          'الصبار',
          'النخلة',
        ),
      ),
      _section('دمج مواعيد الري'),
      const _MergeLearnHost(
        title: 'جدولان يندمجوا — وكل موسم يتعلّم',
        roomName: 'حوض الورد',
      ),
      _section('مقارنة ري الأسابيع'),
      const _BundleHost(title: 'ري لكل أسبوع', unit: 'مرة'),
    ]);
  }
}

class V58TheatreDarkScreen extends StatelessWidget {
  const V58TheatreDarkScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(true);
    return _page(dark: true, [
      Text(
        'مسرح الليلة، بهدوء',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      const SizedBox(height: 8),
      Text(
        'تسع فرق بتتبدل وحزم تشرح سلوكها وتراجع — '
        'من غير زحمة.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      _section('فرقك التسع', dark: true),
      _nineCard(
        context,
        title: 'الفرق بتهدى',
        caption: 'انتقالات الليل شغالة',
        rooms: _rooms(
          'الدراما',
          'الكوميديا',
          'الموسيقى',
          'الرقص',
          'الأطفال',
          'العرائس',
          'الشعر',
          'الارتجال',
          'الإضاءة',
        ),
        dark: true,
      ),
      _section('تصدير مقارنة العروض', dark: true),
      const _BundleHost(title: 'عروض لكل أسبوع', unit: 'عرض', dark: true),
      _section('إجراءات المسرح — تراجع إحدى عشرة مرحلة', dark: true),
      _card(
        dark: true,
        const _UndoDemo(
          dark: true,
          labels: [
            'تثبيت وصفة',
            'إعادة تسمية',
            'دمج مجموعتين',
            'حذف نسخة',
            'مشاركة وصفة',
            'جدولة تسوق',
            'تصدير الحزمة',
            'أرشفة مجموعة',
            'ترتيب الوصفات',
            'حفظ النسخة',
            'تعديل المقادير',
            'إغلاق اليوم',
          ],
        ),
      ),
    ]);
  }
}

class V58Gen19Screen extends StatelessWidget {
  const V58Gen19Screen({
    super.key,
    this.dark = false,
    this.presetUndone = false,
  });
  final bool dark;
  final bool presetUndone;
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(dark);
    final otherDark = !dark;
    return _page(dark: dark, [
      Text(
        'عناصر الجيل التاسع عشر',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      _section('جزيرة التسع غرف — صفين ٥+٤', dark: dark),
      _nineCard(
        context,
        title: 'تسع انتقالات معًا',
        caption: 'جزيرة واحدة سوداء',
        rooms: _rooms(
          'المعيشة',
          'المكتب',
          'النوم',
          'المطبخ',
          'الأطفال',
          'الضيوف',
          'المخزن',
          'الشرفة',
          'المدخل',
        ),
        dark: dark,
      ),
      _section(
        'حزمة بـREADME وCHANGELOG وCONTRIBUTING وSECURITY وCODE_OF_CONDUCT',
        dark: dark,
      ),
      _BundleHost(title: 'مقارنة الفترات', unit: 'قيمة', dark: dark),
      _section('دمج يتعلّم لكل غرفة وخانة ويوم وموسم', dark: dark),
      _MergeLearnHost(
        title: 'ثقة كل غرفة وخانة ويوم وموسم وشرحها',
        roomName: 'المعيشة',
        dark: dark,
      ),
      _section('تراجع إحدى عشرة مرحلة بعدّاد ونقاط — اسحب الجزيرة', dark: dark),
      _card(
        dark: dark,
        _UndoDemo(
          dark: dark,
          presetUndone: presetUndone,
          labels: const [
            'إنشاء',
            'نقل',
            'حذف',
            'تسمية',
            'ضغط',
            'أرشفة',
            'تصدير',
            'حفظ',
            'دمج',
            'نسخ',
            'إعدادات',
            'إغلاق',
          ],
        ),
      ),
      _section(
        dark ? 'الجيل التاسع عشر — فاتح' : 'الجيل التاسع عشر — داكن',
        dark: dark,
      ),
      Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: SukoonV28Palette.of(otherDark).background,
          borderRadius: _petal(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _nineCard(
              context,
              title: dark ? 'تسع غرف بالنهار' : 'تسع غرف بالليل',
              caption: 'نفس الجزيرة، أرضية تانية',
              rooms: _rooms(
                'الصالة',
                'مكتب',
                'النوم',
                'مطبخ',
                'أطفال',
                'ضيوف',
                'مخزن',
                'شرفة',
                'المدخل',
              ),
              dark: otherDark,
            ),
            const SizedBox(height: 16),
            _card(
              dark: otherDark,
              _UndoDemo(
                dark: otherDark,
                labels: const [
                  'فتح',
                  'إغلاق',
                  'تثبيت',
                  'كتم',
                  'مشاركة',
                  'جدولة',
                  'تأجيل',
                  'إرسال',
                  'استلام',
                  'حفظ',
                  'إعدادات',
                  'إغلاق',
                ],
              ),
            ),
          ],
        ),
      ),
      _note('كل البيانات تجريبية معلنة، والكنترولز هي المحتوى.', dark: dark),
    ]);
  }
}
