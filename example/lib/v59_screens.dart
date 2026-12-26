import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v59 demo — controls generation 20. Ten-room
// live island (ten transitions in one black island, rows
// ٥+٥), nine-file export bundle that describes itself with
// Arabic README, CHANGELOG, CONTRIBUTING, SECURITY,
// CODE_OF_CONDUCT and SUPPORT beside CSV + Markdown +
// manifest, schedule merge that learns per room AND slot AND
// weekday AND season AND weather (each quintuple's confidence
// and history separate, explained in Arabic), twelve-stage
// compact undo swipe preview whose always-visible counter
// names the current stage above twelve mini seed-dots.
// Remaining textual hubs recomposed with controls: pharmacy,
// bookstore, night travel (dark). Solid calm surfaces,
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

/// Ten rooms, every ramp live at ٨:٣٠ (minute ٥١٠):
/// starts ٤٨٠/٤٩٥/٤٧٠/٥٠٠/٤٨٥/٤٩٠/٤٧٥/٥٠٥/٤٨٨/٤٩٢, lengths
/// ٦٠/٤٥/٨٠/٥٠/٧٠/٥٥/٦٥/٤٠/٥٨/٥٢.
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
  String j,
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
  SukoonRoomSceneV56(
    name: j,
    fromScene: 'هدوء',
    toScene: 'نشاط',
    fromTemp: 20.5,
    toTemp: 22,
    startMinute: 492,
    durationMinutes: 52,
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

Widget _tenCard(
  BuildContext context, {
  required String title,
  required String caption,
  required List<SukoonRoomSceneV56> rooms,
  bool dark = false,
}) {
  final state = sukoonTenRoomTransitionV59(rooms: rooms, nowMinute: 510);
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
        SukoonTenRoomLiveIslandV59(
          rooms: rooms,
          nowMinute: 510,
          dark: dark,
          onRoomTap: (i) => _snack(
            context,
            '${rooms[i].name}: ${_arDec(state.states[i].currentTemp)}° دلوقتي',
          ),
        ),
        _note('الغرف العشر ومشاهدها بيانات تجريبية معلنة.', dark: dark),
      ],
    ),
  );
}

/// Merge that learns per room AND slot AND weekday AND
/// season AND weather: the host owns one learner, seeded with
/// declared past manual choices — this room leans use-source
/// on a hot Saturday morning in summer but keep-target when
/// that same morning rains, keep-target on a cold Sunday
/// morning in winter and a clear Saturday evening, while
/// «النوم» leans keep-target on the hot Saturday morning —
/// to show histories never cross rooms, slots, days, seasons
/// or weather; every manual choice in the sheet teaches that
/// quintuple further, and the card re-reads the hot Saturday
/// morning's confidence and Arabic explanation after each
/// applied merge.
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
  late final SukoonMergeLearnerV59 _learner = SukoonMergeLearnerV59()
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 6,
      season: SukoonSeasonV59.summer,
      weather: SukoonWeatherV59.heat,
      resolution: SukoonConflictResolutionV56.useSource,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 6,
      season: SukoonSeasonV59.summer,
      weather: SukoonWeatherV59.heat,
      resolution: SukoonConflictResolutionV56.useSource,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 6,
      season: SukoonSeasonV59.summer,
      weather: SukoonWeatherV59.heat,
      resolution: SukoonConflictResolutionV56.useSource,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 7,
      season: SukoonSeasonV59.winter,
      weather: SukoonWeatherV59.cold,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 7,
      season: SukoonSeasonV59.winter,
      weather: SukoonWeatherV59.cold,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 7,
      season: SukoonSeasonV59.winter,
      weather: SukoonWeatherV59.cold,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'مساءً',
      minute: 1140,
      weekday: 6,
      season: SukoonSeasonV59.summer,
      weather: SukoonWeatherV59.clear,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'مساءً',
      minute: 1140,
      weekday: 6,
      season: SukoonSeasonV59.summer,
      weather: SukoonWeatherV59.clear,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: 'النوم',
      label: 'صباحًا',
      minute: 420,
      weekday: 6,
      season: SukoonSeasonV59.summer,
      weather: SukoonWeatherV59.heat,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: 'النوم',
      label: 'صباحًا',
      minute: 420,
      weekday: 6,
      season: SukoonSeasonV59.summer,
      weather: SukoonWeatherV59.heat,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 6,
      season: SukoonSeasonV59.summer,
      weather: SukoonWeatherV59.rain,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 6,
      season: SukoonSeasonV59.summer,
      weather: SukoonWeatherV59.rain,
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
            '${_ar(_learner.confidencePermilleForRoomSlotDaySeasonWeather(widget.roomName, 'صباحًا', 420, 6, SukoonSeasonV59.summer, SukoonWeatherV59.heat))}‰',
            'ثقة دمج «${widget.roomName}» صباح السبت في الصيف والحر وحدها '
                'من اختياراتك فيها — اتطبّق ${_ar(_applied)} مرة '
                'من الشاشة دي، ونفس الصباح لو مطر ثقته '
                '${_ar(_learner.confidencePermilleForRoomSlotDaySeasonWeather(widget.roomName, 'صباحًا', 420, 6, SukoonSeasonV59.summer, SukoonWeatherV59.rain))}‰ '
                'في الاتجاه التاني، وصباح الأحد في الشتاء والبرد '
                '${_ar(_learner.confidencePermilleForRoomSlotDaySeasonWeather(widget.roomName, 'صباحًا', 420, 7, SukoonSeasonV59.winter, SukoonWeatherV59.cold))}‰، '
                'ومساء السبت الصافي '
                '${_ar(_learner.confidencePermilleForRoomSlotDaySeasonWeather(widget.roomName, 'مساءً', 1140, 6, SukoonSeasonV59.summer, SukoonWeatherV59.clear))}‰، '
                'و«النوم» صباح السبت في الحر '
                '${_ar(_learner.confidencePermilleForRoomSlotDaySeasonWeather('النوم', 'صباحًا', 420, 6, SukoonSeasonV59.summer, SukoonWeatherV59.heat))}‰',
            dark: widget.dark,
          ),
          const SizedBox(height: 8),
          Text(
            _learner.explanationArForRoomSlotDaySeasonWeather(
              widget.roomName,
              'صباحًا',
              420,
              6,
              SukoonSeasonV59.summer,
              SukoonWeatherV59.heat,
            ),
            style: SukoonTypeScaleV26.body(palette.ink),
          ),
          const SizedBox(height: 12),
          SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherV59(
            target: _targetSlots,
            source: _sourceSlots,
            learner: _learner,
            roomName: widget.roomName,
            weekday: 6,
            season: SukoonSeasonV59.summer,
            weather: SukoonWeatherV59.heat,
            dark: widget.dark,
            onApply: (_) {
              setState(() => _applied++);
              _snack(
                context,
                'اتطبّق الدمج — والاختيار اليدوي علّم الغرفة وخانتها ويومها وموسمها وطقسها',
              );
            },
          ),
          _note(
            'الاختيارات المزروعة في المتعلّم بيانات تجريبية معلنة، '
            'وكل غرفة وخانة ويوم وموسم وطقس تتعلّم من اختياراتها وحدها.',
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
          'حزمة اتصدّرت — تسعة ملفات جواها README وCHANGELOG '
          'وCONTRIBUTING وSECURITY وCODE_OF_CONDUCT وSUPPORT '
          'بالعربي بيشرحوا ملفاتها وسلوك المشاركة وطريق الدعم '
          'وحدود البصمة، وبيانها فيه حجم كل ملف وبصمته للتحقق',
          dark: dark,
        ),
        const SizedBox(height: 12),
        SukoonRangeCompareBundleSupportV59(
          title: title,
          periods: _periods(),
          min: 0,
          max: 70,
          unit: unit,
          dark: dark,
          onExport: (SukoonExportBundleSupportV59 bundle) {
            final issues = sukoonVerifyBundleManifestV59(bundle);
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
    return SukoonUndoSwipePreview12V59(
      entries: _entries,
      dark: widget.dark,
      onUndoSteps: (s) => _apply(undo: true, steps: s),
      onRedoSteps: (s) => _apply(undo: false, steps: s),
    );
  }
}

// --- hub ---

class V59HubScreen extends StatelessWidget {
  const V59HubScreen({super.key, required this.onOpenV58});
  final VoidCallback onOpenV58;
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
                  'الجيل العشرون — عشر غرف في جزيرة',
                  style: SukoonTypeScaleV26.display(palette.ink),
                ),
                const SizedBox(height: 8),
                Text(
                  'حزمة تسعة ملفات تشرح نفسها وسلوكها ودعمها، دمج '
                  'يتعلّم لكل غرفة وخانة ويوم وموسم وطقس، وتراجع '
                  'اثنتي عشرة مرحلة بعدّاد ونقاط مصغّرة.',
                  style: SukoonTypeScaleV26.body(palette.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text('٥٩', style: SukoonTypeScaleV26.display(palette.accent)),
        ],
      ),
      _section('جزيرة العشر غرف — صفين ٥+٥'),
      _tenCard(
        context,
        title: 'البيت كله بيتحرك',
        caption: 'عشر انتقالات في جزيرة سوداء واحدة',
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
          'السطح',
        ),
      ),
      _section('دمج يتعلّم لكل غرفة وخانة ويوم وموسم وطقس'),
      const _MergeLearnHost(
        title: 'كل غرفة وخانة ويوم وموسم وطقس تتعلّم لوحدها',
        roomName: 'المعيشة',
      ),
      _section('تراجع اثنتي عشرة مرحلة بعدّاد ونقاط'),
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
            'مراجعة اليوم',
            'إغلاق اليوم',
          ],
        ),
      ),
      _section('مراكز معاد تركيبها بالكنترولز'),
      _navRow(
        context,
        '٠١',
        'الصيدلية',
        '١٠ أقسام',
        'جزيرة وحزمة دعم وتراجع',
        const V59PharmacyScreen(),
      ),
      _navRow(
        context,
        '٠٢',
        'مكتبة الكتب',
        'لكل طقس',
        'دمج مواعيد بثقة لكل غرفة وخانة ويوم وموسم وطقس',
        const V59BookstoreScreen(),
      ),
      _navRow(
        context,
        '٠٣',
        'السفر الليلي',
        'SUPPORT',
        'حزمة تشرح دعمها بالليل',
        const V59NightTravelDarkScreen(),
        dark: true,
      ),
      _navRow(
        context,
        '٠٤',
        'كل عناصر الجيل العشرين',
        '٤ عناصر',
        'فاتح وداكن وسحب اثنتي عشرة مرحلة',
        const V59Gen20Screen(),
      ),
      InkWell(
        onTap: onOpenV58,
        child: const SukoonSpecimenRow(
          index: '٥٨',
          label: 'مركز v58 — الجيل التاسع عشر',
          value: '٩ غرف',
          note: 'الأرشيف كله من هناك',
        ),
      ),
      _note(
        'بيانات الشاشة تجريبية معلنة، والأعداد مشتقة منها. '
        'التصدير من شاشات الصيدلية والسفر الليلي',
      ),
    ]);
  }
}

class V59PharmacyScreen extends StatelessWidget {
  const V59PharmacyScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(false);
    return _page([
      Text(
        'صيدلية هادئة، جرعات واضحة',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      const SizedBox(height: 8),
      Text(
        'عشرة أقسام بتتجهز، وملخص يتصدّر بحزمة تسعة ملفات '
        'تشرح نفسها وطريق الدعم وحدود بصمتها.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      _section('أقسام بتتجهز'),
      _tenCard(
        context,
        title: 'عشرة أقسام قريبة',
        caption: 'حالتها بتتغير دلوقتي',
        rooms: _rooms(
          'الوصفات',
          'الأدوية',
          'الفيتامينات',
          'العناية',
          'الأطفال',
          'المستلزمات',
          'القياسات',
          'التوصيل',
          'المخزون',
          'الاستشارة',
        ),
      ),
      _section('مقارنة طلبات الأسابيع'),
      const _BundleHost(title: 'طلبات لكل أسبوع', unit: 'طلب'),
      _section('خطوات الصيدلية — تراجع اثنتي عشرة مرحلة'),
      _card(
        const _UndoDemo(
          labels: [
            'تثبيت جرعة',
            'أرشفة روشتة',
            'حذف تنبيه',
            'إعادة تسمية',
            'مشاركة ملخص',
            'جدولة قياس',
            'تمييز كعاجل',
            'تصدير الحزمة',
            'دمج الطلبات',
            'حفظ النسخة',
            'تعديل الموعد',
            'مراجعة المخزون',
            'إغلاق اليوم',
          ],
        ),
      ),
    ]);
  }
}

class V59BookstoreScreen extends StatelessWidget {
  const V59BookstoreScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(false);
    return _page([
      Text(
        'مكتبة كتب على مهلك، كل طقس',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      const SizedBox(height: 8),
      Text(
        'مواعيد قراءة تندمج بثقة لكل غرفة وخانة ويوم وموسم '
        'وطقس، وكل اختيار يدوي درس للطقس ده بس — المطر مش الحر.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      _section('أرفف بتتجهز'),
      _tenCard(
        context,
        title: 'عشرة أرفف',
        caption: 'انتقالاتها شغالة دلوقتي',
        rooms: _rooms(
          'الروايات',
          'الشعر',
          'التاريخ',
          'العلوم',
          'الأطفال',
          'السير',
          'الفلسفة',
          'الطبخ',
          'السفر',
          'الترجمة',
        ),
      ),
      _section('دمج مواعيد القراءة'),
      const _MergeLearnHost(
        title: 'جدولان يندمجوا — وكل طقس يتعلّم',
        roomName: 'رف الروايات',
      ),
      _section('مقارنة قراءة الأسابيع'),
      const _BundleHost(title: 'صفحات لكل أسبوع', unit: 'صفحة'),
    ]);
  }
}

class V59NightTravelDarkScreen extends StatelessWidget {
  const V59NightTravelDarkScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(true);
    return _page(dark: true, [
      Text('سفر ليلي، بهدوء', style: SukoonTypeScaleV26.display(palette.ink)),
      const SizedBox(height: 8),
      Text(
        'عشر محطات بتتبدل وحزم تشرح دعمها وتراجع — '
        'من غير زحمة.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      _section('محطاتك العشر', dark: true),
      _tenCard(
        context,
        title: 'المحطات بتهدى',
        caption: 'انتقالات الليل شغالة',
        rooms: _rooms(
          'القاهرة',
          'الجيزة',
          'طنطا',
          'المنصورة',
          'الزقازيق',
          'بنها',
          'الإسماعيلية',
          'بورسعيد',
          'دمياط',
          'الإسكندرية',
        ),
        dark: true,
      ),
      _section('تصدير مقارنة الرحلات', dark: true),
      const _BundleHost(title: 'رحلات لكل أسبوع', unit: 'رحلة', dark: true),
      _section('إجراءات السفر — تراجع اثنتي عشرة مرحلة', dark: true),
      _card(
        dark: true,
        const _UndoDemo(
          dark: true,
          labels: [
            'حجز مقعد',
            'إعادة تسمية',
            'دمج رحلتين',
            'حذف نسخة',
            'مشاركة مسار',
            'جدولة وصول',
            'تصدير الحزمة',
            'أرشفة تذكرة',
            'ترتيب المحطات',
            'حفظ النسخة',
            'تعديل الموعد',
            'مراجعة الحقيبة',
            'إغلاق اليوم',
          ],
        ),
      ),
    ]);
  }
}

class V59Gen20Screen extends StatelessWidget {
  const V59Gen20Screen({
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
        'عناصر الجيل العشرين',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      _section('جزيرة العشر غرف — صفين ٥+٥', dark: dark),
      _tenCard(
        context,
        title: 'عشر انتقالات معًا',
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
          'السطح',
        ),
        dark: dark,
      ),
      _section(
        'حزمة بـREADME وCHANGELOG وCONTRIBUTING وSECURITY وCODE_OF_CONDUCT وSUPPORT',
        dark: dark,
      ),
      _BundleHost(title: 'مقارنة الفترات', unit: 'قيمة', dark: dark),
      _section('دمج يتعلّم لكل غرفة وخانة ويوم وموسم وطقس', dark: dark),
      _MergeLearnHost(
        title: 'ثقة كل غرفة وخانة ويوم وموسم وطقس وشرحها',
        roomName: 'المعيشة',
        dark: dark,
      ),
      _section(
        'تراجع اثنتي عشرة مرحلة بعدّاد ونقاط — اسحب الجزيرة',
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
            'مراجعة',
            'إغلاق',
          ],
        ),
      ),
      _section(
        dark ? 'الجيل العشرون — فاتح' : 'الجيل العشرون — داكن',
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
            _tenCard(
              context,
              title: dark ? 'عشر غرف بالنهار' : 'عشر غرف بالليل',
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
                'سطح',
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
                  'مراجعة',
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
