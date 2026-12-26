import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v56 demo — controls generation 17. Seven-room
// live island (seven transitions in one black island, two
// rows ٤+٣, long names abbreviated on the row), export
// bundle that describes itself with an Arabic README,
// CHANGELOG and CONTRIBUTING beside CSV + Markdown +
// manifest, schedule merge that learns per room AND slot
// (each room+slot confidence and history separate,
// explained in Arabic), nine-stage compact undo swipe
// preview with a step counter and abbreviated labels.
// Remaining textual hubs recomposed with controls: notes,
// study, adhkar (dark) — none recomposed in v50–v55.
// Solid calm surfaces, functional glass only island/sheet,
// one sage accent, gold seed micro, no glow/gradient/emoji
// icons. Arabic RTL, body line-height 1.8 via the type
// scale. Sample data declared in place; counts derived.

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

/// Seven rooms, every ramp live at ٨:٣٠ (minute ٥١٠):
/// starts ٤٨٠/٤٩٥/٤٧٠/٥٠٠/٤٨٥/٤٩٠/٤٧٥, lengths
/// ٦٠/٤٥/٨٠/٥٠/٧٠/٥٥/٦٥.
List<SukoonRoomSceneV56> _rooms(
  String a,
  String b,
  String c,
  String d,
  String e,
  String f,
  String g,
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

Widget _sevenCard(
  BuildContext context, {
  required String title,
  required String caption,
  required List<SukoonRoomSceneV56> rooms,
  bool dark = false,
}) {
  final state = sukoonSevenRoomTransitionV56(rooms: rooms, nowMinute: 510);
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
        SukoonSevenRoomLiveIslandV56(
          rooms: rooms,
          nowMinute: 510,
          dark: dark,
          onRoomTap: (i) => _snack(
            context,
            '${rooms[i].name}: ${_arDec(state.states[i].currentTemp)}° دلوقتي',
          ),
        ),
        _note('الغرف السبع ومشاهدها بيانات تجريبية معلنة.', dark: dark),
      ],
    ),
  );
}

/// Merge that learns per room AND slot: the host owns one
/// learner, seeded with declared past manual choices —
/// this room leans use-source in the morning slot and
/// keep-target in the evening slot, while «النوم» leans
/// keep-target in the morning — to show histories never
/// cross rooms or slots; every manual choice in the sheet
/// teaches that room+slot further, and the card re-reads
/// the morning slot's confidence and Arabic explanation
/// after each applied merge.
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
  late final SukoonMergeLearnerPerRoomSlotV56 _learner =
      SukoonMergeLearnerPerRoomSlotV56()
        ..recordManualChoice(
          roomName: widget.roomName,
          label: 'صباحًا',
          minute: 420,
          resolution: SukoonConflictResolutionV56.useSource,
        )
        ..recordManualChoice(
          roomName: widget.roomName,
          label: 'صباحًا',
          minute: 420,
          resolution: SukoonConflictResolutionV56.useSource,
        )
        ..recordManualChoice(
          roomName: widget.roomName,
          label: 'صباحًا',
          minute: 420,
          resolution: SukoonConflictResolutionV56.useSource,
        )
        ..recordManualChoice(
          roomName: widget.roomName,
          label: 'مساءً',
          minute: 1140,
          resolution: SukoonConflictResolutionV56.keepTarget,
        )
        ..recordManualChoice(
          roomName: widget.roomName,
          label: 'مساءً',
          minute: 1140,
          resolution: SukoonConflictResolutionV56.keepTarget,
        )
        ..recordManualChoice(
          roomName: widget.roomName,
          label: 'مساءً',
          minute: 1140,
          resolution: SukoonConflictResolutionV56.keepTarget,
        )
        ..recordManualChoice(
          roomName: 'النوم',
          label: 'صباحًا',
          minute: 420,
          resolution: SukoonConflictResolutionV56.keepTarget,
        )
        ..recordManualChoice(
          roomName: 'النوم',
          label: 'صباحًا',
          minute: 420,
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
            '${_ar(_learner.confidencePermilleForRoomSlot(widget.roomName, 'صباحًا', 420))}‰',
            'ثقة دمج «${widget.roomName}» في خانة الصباح وحدها '
                'من اختياراتك فيها — اتطبّق ${_ar(_applied)} مرة '
                'من الشاشة دي، وخانة المساء في نفس الغرفة ثقتها '
                '${_ar(_learner.confidencePermilleForRoomSlot(widget.roomName, 'مساءً', 1140))}‰ '
                'في الاتجاه التاني، و«النوم» صباحًا '
                '${_ar(_learner.confidencePermilleForRoomSlot('النوم', 'صباحًا', 420))}‰',
            dark: widget.dark,
          ),
          const SizedBox(height: 8),
          Text(
            _learner.explanationArForRoomSlot(widget.roomName, 'صباحًا', 420),
            style: SukoonTypeScaleV26.body(palette.ink),
          ),
          const SizedBox(height: 12),
          SukoonRoomScheduleMergeLearnPerRoomSlotV56(
            target: _targetSlots,
            source: _sourceSlots,
            learner: _learner,
            roomName: widget.roomName,
            dark: widget.dark,
            onApply: (_) {
              setState(() => _applied++);
              _snack(
                context,
                'اتطبّق الدمج — والاختيار اليدوي علّم الغرفة وخانتها',
              );
            },
          ),
          _note(
            'الاختيارات المزروعة في المتعلّم بيانات تجريبية معلنة، '
            'وكل غرفة وخانة تتعلّم من اختياراتها وحدها.',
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
          'حزمة اتصدّرت — جواها README وCHANGELOG وCONTRIBUTING '
          'بالعربي بيشرحوا ملفاتها وتغيّرها وإزاي تساهم فيها، '
          'وبيانها فيه حجم كل ملف وبصمته للتحقق',
          dark: dark,
        ),
        const SizedBox(height: 12),
        SukoonRangeCompareBundleContributingV56(
          title: title,
          periods: _periods(),
          min: 0,
          max: 70,
          unit: unit,
          dark: dark,
          onExport: (SukoonExportBundleContributingV56 bundle) {
            final issues = sukoonVerifyBundleManifestV56(bundle);
            onExported();
            _snack(
              context,
              issues.isEmpty
                  ? 'حزمة سليمة: ${bundle.joinedNames}'
                  : 'مشاكل: ${issues.join('، ')}',
            );
          },
        ),
        _note('أرقام الفترات بيانات تجريبية معلنة.', dark: dark),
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
    return SukoonUndoSwipePreview9V56(
      entries: _entries,
      dark: widget.dark,
      onUndoSteps: (s) => _apply(undo: true, steps: s),
      onRedoSteps: (s) => _apply(undo: false, steps: s),
    );
  }
}

// --- hub ---

class V56HubScreen extends StatelessWidget {
  const V56HubScreen({super.key, required this.onOpenV55});
  final VoidCallback onOpenV55;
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
                  'الجيل السابع عشر — سبع غرف في جزيرة',
                  style: SukoonTypeScaleV26.display(palette.ink),
                ),
                const SizedBox(height: 8),
                Text(
                  'حزمة تشرح نفسها وتغيّرها وإزاي تساهم فيها، '
                  'دمج يتعلّم لكل غرفة وخانة، وتراجع تسع مراحل '
                  'بالسحب بعدّاد.',
                  style: SukoonTypeScaleV26.body(palette.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text('٥٦', style: SukoonTypeScaleV26.display(palette.accent)),
        ],
      ),
      _section('جزيرة السبع غرف — صفين ٤+٣'),
      _sevenCard(
        context,
        title: 'البيت كله بيتحرك',
        caption: 'سبع انتقالات في جزيرة سوداء واحدة',
        rooms: _rooms(
          'المعيشة',
          'المكتب',
          'النوم',
          'المطبخ',
          'الأطفال',
          'الاستقبال',
          'المخزن',
        ),
      ),
      _section('دمج يتعلّم لكل غرفة وخانة'),
      const _MergeLearnHost(
        title: 'كل غرفة وخانة تتعلّم لوحدها',
        roomName: 'المعيشة',
      ),
      _section('تراجع تسع مراحل بعدّاد'),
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
          ],
        ),
      ),
      _section('مراكز معاد تركيبها بالكنترولز'),
      _navRow(
        context,
        '٠١',
        'ملاحظات',
        '٧ دفاتر',
        'جزيرة وحزمة وتراجع',
        const V56NotesScreen(),
      ),
      _navRow(
        context,
        '٠٢',
        'دراسة',
        'لكل خانة',
        'دمج جداول بثقة لكل غرفة وخانة',
        const V56StudyScreen(),
      ),
      _navRow(
        context,
        '٠٣',
        'أذكار — ليلًا',
        'CONTRIBUTING',
        'حزمة تشرح المساهمة فيها بالليل',
        const V56AdhkarDarkScreen(),
        dark: true,
      ),
      _navRow(
        context,
        '٠٤',
        'كل عناصر الجيل السابع عشر',
        '٤ عناصر',
        'فاتح وداكن وسحب تسع مراحل',
        const V56Gen17Screen(),
      ),
      InkWell(
        onTap: onOpenV55,
        child: const SukoonSpecimenRow(
          index: '٥٥',
          label: 'مركز v55 — الجيل السادس عشر',
          value: '٦ غرف',
          note: 'الأرشيف كله من هناك',
        ),
      ),
      _note(
        'بيانات الشاشة تجريبية معلنة، والأعداد مشتقة منها. '
        'التصدير من شاشات الملاحظات والأذكار',
      ),
    ]);
  }
}

class V56NotesScreen extends StatelessWidget {
  const V56NotesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(false);
    return _page([
      Text(
        'ملاحظات تتكتب، ما تتوهش',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      const SizedBox(height: 8),
      Text(
        'سبع دفاتر بتتجهز، وملخص يتصدّر بحزمة تشرح نفسها '
        'وتغيّرها وإزاي تساهم فيها.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      _section('دفاتر بتتجهز'),
      _sevenCard(
        context,
        title: 'سبع دفاتر قريبة',
        caption: 'حالتها بتتغير دلوقتي',
        rooms: _rooms(
          'اليوميات',
          'الشغل',
          'الأفكار',
          'القراءة',
          'السفر',
          'الوصفات',
          'الأحلام',
        ),
      ),
      _section('مقارنة ملاحظات الأسابيع'),
      const _BundleHost(title: 'ملاحظات لكل أسبوع', unit: 'ملاحظة'),
      _section('خطوات الملاحظات — تراجع تسع مراحل'),
      _card(
        const _UndoDemo(
          labels: [
            'تثبيت ملاحظة',
            'أرشفة دفتر',
            'حذف مسودة',
            'إعادة تسمية',
            'مشاركة ملاحظة',
            'جدولة تذكير',
            'تمييز كمهمة',
            'تصدير الملخص',
            'دمج الدفاتر',
            'حفظ النسخة',
          ],
        ),
      ),
    ]);
  }
}

class V56StudyScreen extends StatelessWidget {
  const V56StudyScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(false);
    return _page([
      Text(
        'دراسة على مهلك، كل يوم',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      const SizedBox(height: 8),
      Text(
        'جداول مذاكرة تندمج بثقة لكل غرفة وخانة، وكل اختيار '
        'يدوي درس للخانة دي بس.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      _section('مواد بتتجهز'),
      _sevenCard(
        context,
        title: 'سبع مواد',
        caption: 'انتقالاتها شغالة دلوقتي',
        rooms: _rooms(
          'الرياضيات',
          'العربي',
          'الإنجليزي',
          'الفيزياء',
          'الكيمياء',
          'التاريخ',
          'الجغرافيا',
        ),
      ),
      _section('دمج جداول المذاكرة'),
      const _MergeLearnHost(
        title: 'جدولان يندمجوا — وكل خانة تتعلّم',
        roomName: 'غرفة المذاكرة',
      ),
      _section('مقارنة أسابيع الدراسة'),
      const _BundleHost(title: 'دروس لكل أسبوع', unit: 'درس'),
    ]);
  }
}

class V56AdhkarDarkScreen extends StatelessWidget {
  const V56AdhkarDarkScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(true);
    return _page(dark: true, [
      Text(
        'أذكار الليلة، بهدوء',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      const SizedBox(height: 8),
      Text(
        'سبع مجموعات بتتبدل وحزم تشرح المساهمة فيها وتراجع — '
        'من غير زحمة.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      _section('مجموعاتك السبعة', dark: true),
      _sevenCard(
        context,
        title: 'الأذكار بتهدى',
        caption: 'انتقالات الليل شغالة',
        rooms: _rooms(
          'الصباح',
          'المساء',
          'النوم',
          'الصلاة',
          'السفر',
          'الاستغفار',
          'الحمد',
        ),
        dark: true,
      ),
      _section('تصدير مقارنة الأذكار', dark: true),
      const _BundleHost(title: 'أذكار لكل أسبوع', unit: 'ذكر', dark: true),
      _section('إجراءات الأذكار — تراجع تسع مراحل', dark: true),
      _card(
        dark: true,
        const _UndoDemo(
          dark: true,
          labels: [
            'تثبيت مجموعة',
            'إعادة تسمية',
            'دمج مجموعتين',
            'حذف نسخة',
            'مشاركة ذكر',
            'جدولة تذكير',
            'تصدير الحزمة',
            'أرشفة مجموعة',
            'ترتيب الأذكار',
            'حفظ النسخة',
          ],
        ),
      ),
    ]);
  }
}

class V56Gen17Screen extends StatelessWidget {
  const V56Gen17Screen({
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
        'عناصر الجيل السابع عشر',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      _section('جزيرة السبع غرف — صفين ٤+٣', dark: dark),
      _sevenCard(
        context,
        title: 'سبع انتقالات معًا',
        caption: 'جزيرة واحدة سوداء',
        rooms: _rooms(
          'المعيشة',
          'المكتب',
          'النوم',
          'المطبخ',
          'الأطفال',
          'الاستقبال',
          'المخزن',
        ),
        dark: dark,
      ),
      _section('حزمة بـREADME وCHANGELOG وCONTRIBUTING', dark: dark),
      _BundleHost(title: 'مقارنة الفترات', unit: 'قيمة', dark: dark),
      _section('دمج يتعلّم لكل غرفة وخانة', dark: dark),
      _MergeLearnHost(
        title: 'ثقة كل غرفة وخانة وشرحها',
        roomName: 'المعيشة',
        dark: dark,
      ),
      _section('تراجع تسع مراحل بعدّاد — اسحب الجزيرة', dark: dark),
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
          ],
        ),
      ),
      _section(
        dark ? 'الجيل السابع عشر — فاتح' : 'الجيل السابع عشر — داكن',
        dark: dark,
      ),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: SukoonV28Palette.of(otherDark).background,
          borderRadius: _petal(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _sevenCard(
              context,
              title: dark ? 'سبع غرف بالنهار' : 'سبع غرف بالليل',
              caption: 'نفس الجزيرة، أرضية تانية',
              rooms: _rooms(
                'المعيشة',
                'المكتب',
                'النوم',
                'المطبخ',
                'الأطفال',
                'الاستقبال',
                'المخزن',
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
