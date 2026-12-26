import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v60 demo — controls generation 21. Eleven-room
// live island (eleven transitions in one black island, rows
// ٦+٥), ten-file export bundle that describes itself with
// Arabic README, CHANGELOG, CONTRIBUTING, SECURITY,
// CODE_OF_CONDUCT, SUPPORT and GOVERNANCE beside CSV +
// Markdown + manifest, schedule merge that learns per room
// AND slot AND weekday AND season AND weather AND time
// bucket (each sextuple's confidence and history separate,
// explained in Arabic), thirteen-stage compact undo swipe
// preview whose always-visible counter names the current
// stage above thirteen mini seed-dots. Remaining textual
// hubs recomposed with controls: clinic, bakery, cinema
// night (dark). Solid calm surfaces, functional glass only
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

/// Eleven rooms, every ramp live at ٨:٣٠ (minute ٥١٠):
/// starts ٤٨٠/٤٩٥/٤٧٠/٥٠٠/٤٨٥/٤٩٠/٤٧٥/٥٠٥/٤٨٨/٤٩٢/٤٩٨,
/// lengths ٦٠/٤٥/٨٠/٥٠/٧٠/٥٥/٦٥/٤٠/٥٨/٥٢/٤٨.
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
  String k,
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
  SukoonRoomSceneV56(
    name: k,
    fromScene: 'سكون',
    toScene: 'استقبال',
    fromTemp: 20,
    toTemp: 22,
    startMinute: 498,
    durationMinutes: 48,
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

Widget _elevenCard(
  BuildContext context, {
  required String title,
  required String caption,
  required List<SukoonRoomSceneV56> rooms,
  bool dark = false,
}) {
  final state = sukoonElevenRoomTransitionV60(rooms: rooms, nowMinute: 510);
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
        SukoonElevenRoomLiveIslandV60(
          rooms: rooms,
          nowMinute: 510,
          dark: dark,
          onRoomTap: (i) => _snack(
            context,
            '${rooms[i].name}: ${_arDec(state.states[i].currentTemp)}° دلوقتي',
          ),
        ),
        _note('الغرف الإحدى عشرة ومشاهدها بيانات تجريبية معلنة.', dark: dark),
      ],
    ),
  );
}

/// Merge that learns per room AND slot AND weekday AND
/// season AND weather AND time bucket: the host owns one
/// learner, seeded with declared past manual choices — this
/// room leans use-source on a hot Saturday morning in summer
/// (morning bucket) but keep-target when that same morning
/// rains, keep-target on a cold Sunday morning in winter, a
/// clear Saturday evening, and the same hot Saturday slot
/// decided in the evening bucket, while «النوم» leans
/// keep-target on the hot Saturday morning — to show
/// histories never cross rooms, slots, days, seasons,
/// weather or time buckets; every manual choice in the sheet
/// teaches that sextuple further, and the card re-reads the
/// hot Saturday morning bucket's confidence and Arabic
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
  late final SukoonMergeLearnerV60 _learner = SukoonMergeLearnerV60()
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 6,
      season: SukoonSeasonV60.summer,
      weather: SukoonWeatherV60.heat,
      timeBucket: SukoonTimeBucketV60.morning,
      resolution: SukoonConflictResolutionV56.useSource,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 6,
      season: SukoonSeasonV60.summer,
      weather: SukoonWeatherV60.heat,
      timeBucket: SukoonTimeBucketV60.morning,
      resolution: SukoonConflictResolutionV56.useSource,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 6,
      season: SukoonSeasonV60.summer,
      weather: SukoonWeatherV60.heat,
      timeBucket: SukoonTimeBucketV60.morning,
      resolution: SukoonConflictResolutionV56.useSource,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 7,
      season: SukoonSeasonV60.winter,
      weather: SukoonWeatherV60.cold,
      timeBucket: SukoonTimeBucketV60.morning,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 7,
      season: SukoonSeasonV60.winter,
      weather: SukoonWeatherV60.cold,
      timeBucket: SukoonTimeBucketV60.morning,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 7,
      season: SukoonSeasonV60.winter,
      weather: SukoonWeatherV60.cold,
      timeBucket: SukoonTimeBucketV60.morning,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'مساءً',
      minute: 1140,
      weekday: 6,
      season: SukoonSeasonV60.summer,
      weather: SukoonWeatherV60.clear,
      timeBucket: SukoonTimeBucketV60.evening,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'مساءً',
      minute: 1140,
      weekday: 6,
      season: SukoonSeasonV60.summer,
      weather: SukoonWeatherV60.clear,
      timeBucket: SukoonTimeBucketV60.evening,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: 'النوم',
      label: 'صباحًا',
      minute: 420,
      weekday: 6,
      season: SukoonSeasonV60.summer,
      weather: SukoonWeatherV60.heat,
      timeBucket: SukoonTimeBucketV60.morning,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: 'النوم',
      label: 'صباحًا',
      minute: 420,
      weekday: 6,
      season: SukoonSeasonV60.summer,
      weather: SukoonWeatherV60.heat,
      timeBucket: SukoonTimeBucketV60.morning,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 6,
      season: SukoonSeasonV60.summer,
      weather: SukoonWeatherV60.rain,
      timeBucket: SukoonTimeBucketV60.morning,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 6,
      season: SukoonSeasonV60.summer,
      weather: SukoonWeatherV60.rain,
      timeBucket: SukoonTimeBucketV60.morning,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 6,
      season: SukoonSeasonV60.summer,
      weather: SukoonWeatherV60.heat,
      timeBucket: SukoonTimeBucketV60.evening,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 6,
      season: SukoonSeasonV60.summer,
      weather: SukoonWeatherV60.heat,
      timeBucket: SukoonTimeBucketV60.evening,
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
            '${_ar(_learner.confidencePermilleForRoomSlotDaySeasonWeatherTime(widget.roomName, 'صباحًا', 420, 6, SukoonSeasonV60.summer, SukoonWeatherV60.heat, SukoonTimeBucketV60.morning))}‰',
            'ثقة دمج «${widget.roomName}» صباح السبت في الصيف والحر وفترة الصباح وحدها '
                'من اختياراتك فيها — اتطبّق ${_ar(_applied)} مرة '
                'من الشاشة دي، ونفس الصباح لو مطر ثقته '
                '${_ar(_learner.confidencePermilleForRoomSlotDaySeasonWeatherTime(widget.roomName, 'صباحًا', 420, 6, SukoonSeasonV60.summer, SukoonWeatherV60.rain, SukoonTimeBucketV60.morning))}‰ '
                'في الاتجاه التاني، وصباح الأحد في الشتاء والبرد '
                '${_ar(_learner.confidencePermilleForRoomSlotDaySeasonWeatherTime(widget.roomName, 'صباحًا', 420, 7, SukoonSeasonV60.winter, SukoonWeatherV60.cold, SukoonTimeBucketV60.morning))}‰، '
                'ومساء السبت الصافي '
                '${_ar(_learner.confidencePermilleForRoomSlotDaySeasonWeatherTime(widget.roomName, 'مساءً', 1140, 6, SukoonSeasonV60.summer, SukoonWeatherV60.clear, SukoonTimeBucketV60.evening))}‰، '
                'و«النوم» صباح السبت في الحر '
                '${_ar(_learner.confidencePermilleForRoomSlotDaySeasonWeatherTime('النوم', 'صباحًا', 420, 6, SukoonSeasonV60.summer, SukoonWeatherV60.heat, SukoonTimeBucketV60.morning))}‰، '
                'ونفس الخانة لو اتقررت في فترة المساء '
                '${_ar(_learner.confidencePermilleForRoomSlotDaySeasonWeatherTime(widget.roomName, 'صباحًا', 420, 6, SukoonSeasonV60.summer, SukoonWeatherV60.heat, SukoonTimeBucketV60.evening))}‰ في الاتجاه التاني',
            dark: widget.dark,
          ),
          const SizedBox(height: 8),
          Text(
            _learner.explanationArForRoomSlotDaySeasonWeatherTime(
              widget.roomName,
              'صباحًا',
              420,
              6,
              SukoonSeasonV60.summer,
              SukoonWeatherV60.heat,
              SukoonTimeBucketV60.morning,
            ),
            style: SukoonTypeScaleV26.body(palette.ink),
          ),
          const SizedBox(height: 12),
          SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeV60(
            target: _targetSlots,
            source: _sourceSlots,
            learner: _learner,
            roomName: widget.roomName,
            weekday: 6,
            season: SukoonSeasonV60.summer,
            weather: SukoonWeatherV60.heat,
            timeBucket: SukoonTimeBucketV60.morning,
            dark: widget.dark,
            onApply: (_) {
              setState(() => _applied++);
              _snack(
                context,
                'اتطبّق الدمج — والاختيار اليدوي علّم الغرفة وخانتها ويومها وموسمها وطقسها وفترة وقتها',
              );
            },
          ),
          _note(
            'الاختيارات المزروعة في المتعلّم بيانات تجريبية معلنة، '
            'وكل غرفة وخانة ويوم وموسم وطقس وفترة وقت تتعلّم من اختياراتها وحدها.',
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
          'حزمة اتصدّرت — عشرة ملفات جواها README وCHANGELOG '
          'وCONTRIBUTING وSECURITY وCODE_OF_CONDUCT وSUPPORT '
          'وGOVERNANCE بالعربي بيشرحوا ملفاتها وسلوك المشاركة '
          'وطريق الدعم وحوكمة القرار وحدود البصمة، وبيانها فيه '
          'حجم كل ملف وبصمته للتحقق',
          dark: dark,
        ),
        const SizedBox(height: 12),
        SukoonRangeCompareBundleGovernanceV60(
          title: title,
          periods: _periods(),
          min: 0,
          max: 70,
          unit: unit,
          dark: dark,
          onExport: (SukoonExportBundleGovernanceV60 bundle) {
            final issues = sukoonVerifyBundleManifestV60(bundle);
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
    return SukoonUndoSwipePreview13V60(
      entries: _entries,
      dark: widget.dark,
      onUndoSteps: (s) => _apply(undo: true, steps: s),
      onRedoSteps: (s) => _apply(undo: false, steps: s),
    );
  }
}

// --- hub ---

class V60HubScreen extends StatelessWidget {
  const V60HubScreen({super.key, required this.onOpenV59});
  final VoidCallback onOpenV59;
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
                  'الجيل الحادي والعشرون — إحدى عشرة غرفة في جزيرة',
                  style: SukoonTypeScaleV26.display(palette.ink),
                ),
                const SizedBox(height: 8),
                Text(
                  'حزمة عشرة ملفات تشرح نفسها وحوكمتها، دمج '
                  'يتعلّم لكل غرفة وخانة ويوم وموسم وطقس وفترة '
                  'وقت، وتراجع ثلاث عشرة مرحلة بعدّاد ونقاط '
                  'مصغّرة.',
                  style: SukoonTypeScaleV26.body(palette.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text('٦٠', style: SukoonTypeScaleV26.display(palette.accent)),
        ],
      ),
      _section('جزيرة الإحدى عشرة غرفة — صفين ٦+٥'),
      _elevenCard(
        context,
        title: 'البيت كله بيتحرك',
        caption: 'إحدى عشرة انتقالة في جزيرة سوداء واحدة',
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
          'المكتبة',
        ),
      ),
      _section('دمج يتعلّم لكل غرفة وخانة ويوم وموسم وطقس وفترة وقت'),
      const _MergeLearnHost(
        title: 'كل غرفة وخانة ويوم وموسم وطقس وفترة تتعلّم لوحدها',
        roomName: 'المعيشة',
      ),
      _section('تراجع ثلاث عشرة مرحلة بعدّاد ونقاط'),
      _card(
        const _UndoDemo(
          labels: [
            'تهيئة اليوم',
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
        'العيادة',
        '١١ قسمًا',
        'جزيرة وحزمة حوكمة وتراجع',
        const V60ClinicScreen(),
      ),
      _navRow(
        context,
        '٠٢',
        'المخبز',
        'لكل فترة وقت',
        'دمج مواعيد بثقة لكل غرفة وخانة ويوم وموسم وطقس وفترة',
        const V60BakeryScreen(),
      ),
      _navRow(
        context,
        '٠٣',
        'سينما الليل',
        'GOVERNANCE',
        'حزمة تشرح حوكمتها بالليل',
        const V60CinemaNightDarkScreen(),
        dark: true,
      ),
      _navRow(
        context,
        '٠٤',
        'كل عناصر الجيل الحادي والعشرين',
        '٤ عناصر',
        'فاتح وداكن وسحب ثلاث عشرة مرحلة',
        const V60Gen21Screen(),
      ),
      _navRow(
        context,
        '٠٥',
        'معاينة تراجع ١٣ مرحلة',
        '١٣/١٣',
        'اسحب الجزيرة لآخر عتبة والعدّاد يسمّي المرحلة',
        const V60Undo13Screen(),
      ),
      InkWell(
        onTap: onOpenV59,
        child: const SukoonSpecimenRow(
          index: '٥٩',
          label: 'مركز v59 — الجيل العشرون',
          value: '١٠ غرف',
          note: 'الأرشيف كله من هناك',
        ),
      ),
      _note(
        'بيانات الشاشة تجريبية معلنة، والأعداد مشتقة منها. '
        'التصدير من شاشات العيادة وسينما الليل',
      ),
    ]);
  }
}

class V60ClinicScreen extends StatelessWidget {
  const V60ClinicScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(false);
    return _page([
      Text(
        'عيادة هادئة، مواعيد واضحة',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      const SizedBox(height: 8),
      Text(
        'أحد عشر قسمًا بيتجهز، وملخص يتصدّر بحزمة عشرة '
        'ملفات تشرح نفسها وحوكمة قرارها وحدود بصمتها.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      _section('أقسام بتتجهز'),
      _elevenCard(
        context,
        title: 'أحد عشر قسمًا قريبًا',
        caption: 'حالتها بتتغير دلوقتي',
        rooms: _rooms(
          'الاستقبال',
          'الباطنة',
          'الأطفال',
          'الأسنان',
          'العيون',
          'الجلدية',
          'الأشعة',
          'المعمل',
          'الطوارئ',
          'التطعيمات',
          'المتابعة',
        ),
      ),
      _section('مقارنة حجوزات الأسابيع'),
      const _BundleHost(title: 'حجوزات لكل أسبوع', unit: 'حجز'),
      _section('خطوات العيادة — تراجع ثلاث عشرة مرحلة'),
      _card(
        const _UndoDemo(
          labels: [
            'تهيئة اليوم',
            'تثبيت حجز',
            'أرشفة ملف',
            'حذف تنبيه',
            'إعادة تسمية',
            'مشاركة ملخص',
            'جدولة تحليل',
            'تمييز كعاجل',
            'تصدير الحزمة',
            'دمج المواعيد',
            'حفظ النسخة',
            'تعديل الموعد',
            'مراجعة القائمة',
            'إغلاق اليوم',
          ],
        ),
      ),
    ]);
  }
}

class V60BakeryScreen extends StatelessWidget {
  const V60BakeryScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(false);
    return _page([
      Text(
        'مخبز على مهلك، كل فترة وقت',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      const SizedBox(height: 8),
      Text(
        'مواعيد الخبز تندمج بثقة لكل غرفة وخانة ويوم وموسم '
        'وطقس وفترة وقت، وكل اختيار يدوي درس للفترة دي بس — '
        'الصباح مش المساء.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      _section('أقسام بتتجهز'),
      _elevenCard(
        context,
        title: 'أحد عشر قسمًا',
        caption: 'انتقالاتها شغالة دلوقتي',
        rooms: _rooms(
          'البلدي',
          'الفينو',
          'الكرواسون',
          'الباتيه',
          'الحلويات',
          'التورت',
          'البسكويت',
          'المعجنات',
          'الأسمر',
          'الطلبات',
          'التوصيل',
        ),
      ),
      _section('دمج مواعيد الخبز'),
      const _MergeLearnHost(
        title: 'جدولان يندمجوا — وكل فترة وقت تتعلّم',
        roomName: 'قسم البلدي',
      ),
      _section('مقارنة طلبات الأسابيع'),
      const _BundleHost(title: 'طلبات لكل أسبوع', unit: 'طلب'),
    ]);
  }
}

class V60CinemaNightDarkScreen extends StatelessWidget {
  const V60CinemaNightDarkScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(true);
    return _page(dark: true, [
      Text(
        'سينما الليل، بهدوء',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      const SizedBox(height: 8),
      Text(
        'إحدى عشرة قاعة بتتبدل وحزم تشرح حوكمتها وتراجع — '
        'من غير زحمة.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      _section('قاعاتك الإحدى عشرة', dark: true),
      _elevenCard(
        context,
        title: 'القاعات بتهدى',
        caption: 'انتقالات الليل شغالة',
        rooms: _rooms(
          'النيل',
          'الأهرام',
          'الشمس',
          'القمر',
          'النجوم',
          'البحر',
          'الحديقة',
          'المدينة',
          'الصحراء',
          'الواحة',
          'الأفق',
        ),
        dark: true,
      ),
      _section('تصدير مقارنة التذاكر', dark: true),
      const _BundleHost(title: 'تذاكر لكل أسبوع', unit: 'تذكرة', dark: true),
      _section('إجراءات السينما — تراجع ثلاث عشرة مرحلة', dark: true),
      _card(
        dark: true,
        const _UndoDemo(
          dark: true,
          labels: [
            'تهيئة القاعة',
            'حجز مقعد',
            'إعادة تسمية',
            'دمج عرضين',
            'حذف نسخة',
            'مشاركة مسار',
            'جدولة وصول',
            'تصدير الحزمة',
            'أرشفة تذكرة',
            'ترتيب القاعات',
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

class V60Gen21Screen extends StatelessWidget {
  const V60Gen21Screen({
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
        'عناصر الجيل الحادي والعشرين',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      _section('جزيرة الإحدى عشرة غرفة — صفين ٦+٥', dark: dark),
      _elevenCard(
        context,
        title: 'إحدى عشرة انتقالة معًا',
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
          'المكتبة',
        ),
        dark: dark,
      ),
      _section(
        'حزمة بـREADME وCHANGELOG وCONTRIBUTING وSECURITY وCODE_OF_CONDUCT وSUPPORT وGOVERNANCE',
        dark: dark,
      ),
      _BundleHost(title: 'مقارنة الفترات', unit: 'قيمة', dark: dark),
      _section(
        'دمج يتعلّم لكل غرفة وخانة ويوم وموسم وطقس وفترة وقت',
        dark: dark,
      ),
      _MergeLearnHost(
        title: 'ثقة كل غرفة وخانة ويوم وموسم وطقس وفترة وشرحها',
        roomName: 'المعيشة',
        dark: dark,
      ),
      _section('تراجع ثلاث عشرة مرحلة بعدّاد ونقاط — اسحب الجزيرة', dark: dark),
      _card(
        dark: dark,
        _UndoDemo(
          dark: dark,
          presetUndone: presetUndone,
          labels: const [
            'تهيئة',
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
        dark ? 'الجيل الحادي والعشرون — فاتح' : 'الجيل الحادي والعشرون — داكن',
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
            _elevenCard(
              context,
              title: dark ? 'إحدى عشرة غرفة بالنهار' : 'إحدى عشرة غرفة بالليل',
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
                'مكتبة',
              ),
              dark: otherDark,
            ),
            const SizedBox(height: 16),
            _card(
              dark: otherDark,
              _UndoDemo(
                dark: otherDark,
                labels: const [
                  'تهيئة',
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

/// Dedicated thirteen-stage undo preview: newest action
/// already undone (preset), thirteen stages still available
/// to preview — drag the island toward the reading end and
/// the counter names each stage up to «١٣/١٣ · فتح».
class V60Undo13Screen extends StatelessWidget {
  const V60Undo13Screen({super.key, this.dark = false});
  final bool dark;
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(dark);
    return _page(dark: dark, [
      Text(
        'تراجع ثلاث عشرة مرحلة',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      const SizedBox(height: 8),
      Text(
        'اسحب الجزيرة لنهاية القراءة: كل عتبة مرحلة، '
        'والعدّاد الظاهر دايمًا يسمّي المرحلة الحالية فوق '
        'ثلاث عشرة نقطة بذرة مصغّرة، والإفلات ينفّذ المعاينة '
        'بالضبط.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      _section('اسحب الجزيرة — آخر إجراء متراجع عنه أصلًا', dark: dark),
      _card(
        dark: dark,
        _UndoDemo(
          dark: dark,
          presetUndone: true,
          labels: const [
            'تهيئة اليوم',
            'فتح اليوم',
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
            'مراجعة اليوم',
            'إغلاق اليوم',
          ],
        ),
      ),
      _section('العتبات والعدّاد', dark: dark),
      _card(
        dark: dark,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _valueHead(
              'ثلاث عشرة عتبة مدمجة',
              '٣٩٠',
              'آخر عتبة بالبكسل — قبلها الإفلات يلغي، وبعدها '
                  'المعاينة تقف عند ثلاث عشرة مرحلة والعدّاد '
                  'يسمّي أعمق مرحلة.',
              dark: dark,
            ),
            _note(
              'الإجراءات الأربعة عشر بيانات تجريبية معلنة، '
              'وآخرها متراجع عنه لعرض حالة الإعادة كمان.',
              dark: dark,
            ),
          ],
        ),
      ),
    ]);
  }
}
