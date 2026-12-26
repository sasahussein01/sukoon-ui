import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v57 demo — controls generation 18. Eight-room
// live island (eight transitions in one black island,
// balanced rows ٤+٤), seven-file export bundle that
// describes itself with Arabic README, CHANGELOG,
// CONTRIBUTING and SECURITY (FNV-1a integrity, not a
// signature) beside CSV + Markdown + manifest, schedule
// merge that learns per room AND slot AND weekday (each
// triple's confidence and history separate, explained in
// Arabic), ten-stage compact undo swipe preview whose
// always-visible counter names the current stage.
// Remaining textual hubs recomposed with controls: digital
// wallet, transport, recipes (dark) — none recomposed in
// v50–v56. Solid calm surfaces, functional glass only
// island/sheet, one sage accent, gold seed micro, no
// glow/gradient/emoji icons. Arabic RTL, body line-height
// 1.8 via the type scale. Sample data declared in place;
// counts derived.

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

/// Eight rooms, every ramp live at ٨:٣٠ (minute ٥١٠):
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

Widget _eightCard(
  BuildContext context, {
  required String title,
  required String caption,
  required List<SukoonRoomSceneV56> rooms,
  bool dark = false,
}) {
  final state = sukoonEightRoomTransitionV57(rooms: rooms, nowMinute: 510);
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
        SukoonEightRoomLiveIslandV57(
          rooms: rooms,
          nowMinute: 510,
          dark: dark,
          onRoomTap: (i) => _snack(
            context,
            '${rooms[i].name}: ${_arDec(state.states[i].currentTemp)}° دلوقتي',
          ),
        ),
        _note('الغرف الثماني ومشاهدها بيانات تجريبية معلنة.', dark: dark),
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
  late final SukoonMergeLearnerV57 _learner = SukoonMergeLearnerV57()
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 6,
      resolution: SukoonConflictResolutionV56.useSource,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 6,
      resolution: SukoonConflictResolutionV56.useSource,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 6,
      resolution: SukoonConflictResolutionV56.useSource,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 7,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 7,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 7,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'مساءً',
      minute: 1140,
      weekday: 6,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'مساءً',
      minute: 1140,
      weekday: 6,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: 'النوم',
      label: 'صباحًا',
      minute: 420,
      weekday: 6,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: 'النوم',
      label: 'صباحًا',
      minute: 420,
      weekday: 6,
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
            '${_ar(_learner.confidencePermilleForRoomSlotDay(widget.roomName, 'صباحًا', 420, 6))}‰',
            'ثقة دمج «${widget.roomName}» صباح السبت وحدها '
                'من اختياراتك فيها — اتطبّق ${_ar(_applied)} مرة '
                'من الشاشة دي، وصباح الأحد ثقته '
                '${_ar(_learner.confidencePermilleForRoomSlotDay(widget.roomName, 'صباحًا', 420, 7))}‰ '
                'في الاتجاه التاني، ومساء السبت '
                '${_ar(_learner.confidencePermilleForRoomSlotDay(widget.roomName, 'مساءً', 1140, 6))}‰، '
                'و«النوم» صباح السبت '
                '${_ar(_learner.confidencePermilleForRoomSlotDay('النوم', 'صباحًا', 420, 6))}‰',
            dark: widget.dark,
          ),
          const SizedBox(height: 8),
          Text(
            _learner.explanationArForRoomSlotDay(
              widget.roomName,
              'صباحًا',
              420,
              6,
            ),
            style: SukoonTypeScaleV26.body(palette.ink),
          ),
          const SizedBox(height: 12),
          SukoonRoomScheduleMergeLearnPerRoomSlotDayV57(
            target: _targetSlots,
            source: _sourceSlots,
            learner: _learner,
            roomName: widget.roomName,
            weekday: 6,
            dark: widget.dark,
            onApply: (_) {
              setState(() => _applied++);
              _snack(
                context,
                'اتطبّق الدمج — والاختيار اليدوي علّم الغرفة وخانتها ويومها',
              );
            },
          ),
          _note(
            'الاختيارات المزروعة في المتعلّم بيانات تجريبية معلنة، '
            'وكل غرفة وخانة ويوم تتعلّم من اختياراتها وحدها.',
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
          'حزمة اتصدّرت — سبع ملفات جواها README وCHANGELOG '
          'وCONTRIBUTING وSECURITY بالعربي بيشرحوا ملفاتها '
          'وتغيّرها وإزاي تساهم فيها وحدود بصمتها، وبيانها '
          'فيه حجم كل ملف وبصمته للتحقق',
          dark: dark,
        ),
        const SizedBox(height: 12),
        SukoonRangeCompareBundleSecurityV57(
          title: title,
          periods: _periods(),
          min: 0,
          max: 70,
          unit: unit,
          dark: dark,
          onExport: (SukoonExportBundleSecurityV57 bundle) {
            final issues = sukoonVerifyBundleManifestV57(bundle);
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
    return SukoonUndoSwipePreview10V57(
      entries: _entries,
      dark: widget.dark,
      onUndoSteps: (s) => _apply(undo: true, steps: s),
      onRedoSteps: (s) => _apply(undo: false, steps: s),
    );
  }
}

// --- hub ---

class V57HubScreen extends StatelessWidget {
  const V57HubScreen({super.key, required this.onOpenV56});
  final VoidCallback onOpenV56;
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
                  'الجيل الثامن عشر — ثماني غرف في جزيرة',
                  style: SukoonTypeScaleV26.display(palette.ink),
                ),
                const SizedBox(height: 8),
                Text(
                  'حزمة سبع ملفات تشرح نفسها وأمانها، دمج يتعلّم '
                  'لكل غرفة وخانة ويوم، وتراجع عشر مراحل بالسحب '
                  'بعدّاد يسمّي المرحلة.',
                  style: SukoonTypeScaleV26.body(palette.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text('٥٧', style: SukoonTypeScaleV26.display(palette.accent)),
        ],
      ),
      _section('جزيرة الثماني غرف — صفين ٤+٤'),
      _eightCard(
        context,
        title: 'البيت كله بيتحرك',
        caption: 'ثماني انتقالات في جزيرة سوداء واحدة',
        rooms: _rooms(
          'المعيشة',
          'المكتب',
          'النوم',
          'المطبخ',
          'الأطفال',
          'الضيوف',
          'المخزن',
          'الشرفة',
        ),
      ),
      _section('دمج يتعلّم لكل غرفة وخانة ويوم'),
      const _MergeLearnHost(
        title: 'كل غرفة وخانة ويوم تتعلّم لوحدها',
        roomName: 'المعيشة',
      ),
      _section('تراجع عشر مراحل بعدّاد يسمّي المرحلة'),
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
          ],
        ),
      ),
      _section('مراكز معاد تركيبها بالكنترولز'),
      _navRow(
        context,
        '٠١',
        'المحفظة الرقمية',
        '٨ حسابات',
        'جزيرة وحزمة أمان وتراجع',
        const V57WalletScreen(),
      ),
      _navRow(
        context,
        '٠٢',
        'المواصلات',
        'لكل يوم',
        'دمج مواعيد بثقة لكل غرفة وخانة ويوم',
        const V57TransportScreen(),
      ),
      _navRow(
        context,
        '٠٣',
        'الوصفات — ليلًا',
        'SECURITY',
        'حزمة تشرح أمانها بالليل',
        const V57RecipesDarkScreen(),
        dark: true,
      ),
      _navRow(
        context,
        '٠٤',
        'كل عناصر الجيل الثامن عشر',
        '٤ عناصر',
        'فاتح وداكن وسحب عشر مراحل',
        const V57Gen18Screen(),
      ),
      InkWell(
        onTap: onOpenV56,
        child: const SukoonSpecimenRow(
          index: '٥٦',
          label: 'مركز v56 — الجيل السابع عشر',
          value: '٧ غرف',
          note: 'الأرشيف كله من هناك',
        ),
      ),
      _note(
        'بيانات الشاشة تجريبية معلنة، والأعداد مشتقة منها. '
        'التصدير من شاشات المحفظة والوصفات',
      ),
    ]);
  }
}

class V57WalletScreen extends StatelessWidget {
  const V57WalletScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(false);
    return _page([
      Text(
        'محفظة هادية، حسابات واضحة',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      const SizedBox(height: 8),
      Text(
        'ثماني حسابات بتتجهز، وملخص يتصدّر بحزمة سبع ملفات '
        'تشرح نفسها وأمانها وحدود بصمتها.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      _section('حسابات بتتجهز'),
      _eightCard(
        context,
        title: 'ثماني حسابات قريبة',
        caption: 'حالتها بتتغير دلوقتي',
        rooms: _rooms(
          'الجاري',
          'التوفير',
          'البطاقة',
          'الكاش',
          'الاستثمار',
          'الفواتير',
          'الادخار',
          'الطوارئ',
        ),
      ),
      _section('مقارنة مصروفات الأسابيع'),
      const _BundleHost(title: 'مصروفات لكل أسبوع', unit: 'جنيه'),
      _section('خطوات المحفظة — تراجع عشر مراحل'),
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
          ],
        ),
      ),
    ]);
  }
}

class V57TransportScreen extends StatelessWidget {
  const V57TransportScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(false);
    return _page([
      Text(
        'مواصلات على مهلك، كل يوم',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      const SizedBox(height: 8),
      Text(
        'مواعيد تندمج بثقة لكل غرفة وخانة ويوم، وكل اختيار '
        'يدوي درس لليوم ده بس — السبت مش الأحد.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      _section('وسائل بتتجهز'),
      _eightCard(
        context,
        title: 'ثماني وسائل',
        caption: 'انتقالاتها شغالة دلوقتي',
        rooms: _rooms(
          'المترو',
          'الأتوبيس',
          'الترام',
          'القطار',
          'الميكروباص',
          'التاكسي',
          'العجلة',
          'المشي',
        ),
      ),
      _section('دمج مواعيد المحطة'),
      const _MergeLearnHost(
        title: 'جدولان يندمجوا — وكل يوم يتعلّم',
        roomName: 'محطة البيت',
      ),
      _section('مقارنة رحلات الأسابيع'),
      const _BundleHost(title: 'رحلات لكل أسبوع', unit: 'رحلة'),
    ]);
  }
}

class V57RecipesDarkScreen extends StatelessWidget {
  const V57RecipesDarkScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(true);
    return _page(dark: true, [
      Text(
        'وصفات الليلة، بهدوء',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      const SizedBox(height: 8),
      Text(
        'ثماني مجموعات بتتبدل وحزم تشرح أمانها وتراجع — '
        'من غير زحمة.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      _section('مجموعاتك الثماني', dark: true),
      _eightCard(
        context,
        title: 'الوصفات بتهدى',
        caption: 'انتقالات الليل شغالة',
        rooms: _rooms(
          'الشوربة',
          'السلطة',
          'الفرن',
          'الحلو',
          'العصير',
          'الخبز',
          'القهوة',
          'الشاي',
        ),
        dark: true,
      ),
      _section('تصدير مقارنة الوصفات', dark: true),
      const _BundleHost(title: 'وصفات لكل أسبوع', unit: 'وصفة', dark: true),
      _section('إجراءات الوصفات — تراجع عشر مراحل', dark: true),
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
          ],
        ),
      ),
    ]);
  }
}

class V57Gen18Screen extends StatelessWidget {
  const V57Gen18Screen({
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
        'عناصر الجيل الثامن عشر',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      _section('جزيرة الثماني غرف — صفين ٤+٤', dark: dark),
      _eightCard(
        context,
        title: 'ثماني انتقالات معًا',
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
        ),
        dark: dark,
      ),
      _section('حزمة بـREADME وCHANGELOG وCONTRIBUTING وSECURITY', dark: dark),
      _BundleHost(title: 'مقارنة الفترات', unit: 'قيمة', dark: dark),
      _section('دمج يتعلّم لكل غرفة وخانة ويوم', dark: dark),
      _MergeLearnHost(
        title: 'ثقة كل غرفة وخانة ويوم وشرحها',
        roomName: 'المعيشة',
        dark: dark,
      ),
      _section(
        'تراجع عشر مراحل بعدّاد يسمّي المرحلة — اسحب الجزيرة',
        dark: dark,
      ),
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
          ],
        ),
      ),
      _section(
        dark ? 'الجيل الثامن عشر — فاتح' : 'الجيل الثامن عشر — داكن',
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
            _eightCard(
              context,
              title: dark ? 'ثماني غرف بالنهار' : 'ثماني غرف بالليل',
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
