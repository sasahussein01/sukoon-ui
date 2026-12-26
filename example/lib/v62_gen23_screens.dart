import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v62 demo — controls generation 23. NOTE: the
// sibling v62_screens.dart is the legacy v6.2 notification
// pack (NotificationsScreen / V62PackScreen, still wired in
// main.dart), so generation 23 lives in this file instead of
// clobbering it. Thirteen-room live island (thirteen
// transitions in one black island, rows ٧+٦), twelve-file
// export bundle that describes itself with Arabic README,
// CHANGELOG, CONTRIBUTING, SECURITY, CODE_OF_CONDUCT,
// SUPPORT, GOVERNANCE, FUNDING.yml and CITATION.cff beside
// CSV + Markdown + manifest, schedule merge that learns per
// room AND slot AND weekday AND season AND weather AND time
// bucket AND presence AND lighting (each octuple's confidence
// and history separate, explained in Arabic), fifteen-stage
// compact undo swipe preview whose always-visible counter
// names the current stage above fifteen mini seed-dots.
// Remaining textual hubs recomposed with controls: barber
// salon, carpentry workshop, rooftop night (dark). Solid calm
// surfaces, functional glass only island/sheet, one sage
// accent, gold seed micro, no glow/gradient/emoji icons.
// Arabic RTL, no letter-spacing on Arabic, body line-height
// ~1.8 via the type scale. Sample data declared in place as
// simulated; counts derived from it.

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

// --- shared sample data (declared simulated, derived counts) ---

/// Thirteen rooms, every ramp live at ٨:٣٠ (minute ٥١٠):
/// starts ٤٨٠/٤٩٥/٤٧٠/٥٠٠/٤٨٥/٤٩٠/٤٧٥/٥٠٥/٤٨٨/٤٩٢/٤٩٨/٥٠٢/٤٨٣,
/// lengths ٦٠/٤٥/٨٠/٥٠/٧٠/٥٥/٦٥/٤٠/٥٨/٥٢/٤٨/٤٤/٦٢.
List<SukoonRoomSceneV56> _rooms(List<String> names) {
  const starts = <int>[
    480, 495, 470, 500, 485, 490, 475, 505, 488, 492, 498, 502, 483,
  ];
  const lengths = <int>[60, 45, 80, 50, 70, 55, 65, 40, 58, 52, 48, 44, 62];
  const fromScenes = <String>[
    'صباح', 'هدوء', 'نوم', 'طبخ', 'لعب', 'سكون', 'راحة',
    'ليل', 'سكون', 'هدوء', 'سكون', 'هدوء', 'سكون',
  ];
  const toScenes = <String>[
    'عمل', 'قراءة', 'صحيان', 'عشاء', 'مذاكرة', 'ضيوف', 'تركيز',
    'فجر', 'حركة', 'نشاط', 'استقبال', 'حضور', 'تجهيز',
  ];
  const fromTemps = <double>[
    20, 21, 19, 24, 20.5, 20, 20.5, 19.5, 20, 20.5, 20, 20.5, 20,
  ];
  const toTemps = <double>[
    23, 22.5, 22, 21.5, 22, 21.5, 22, 21, 22.5, 22, 22, 22, 22.5,
  ];
  return <SukoonRoomSceneV56>[
    for (int i = 0; i < names.length; i++)
      SukoonRoomSceneV56(
        name: names[i],
        fromScene: fromScenes[i],
        toScene: toScenes[i],
        fromTemp: fromTemps[i],
        toTemp: toTemps[i],
        startMinute: starts[i],
        durationMinutes: lengths[i],
      ),
  ];
}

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

Widget _thirteenCard(
  BuildContext context, {
  required String title,
  required String caption,
  required List<SukoonRoomSceneV56> rooms,
  bool dark = false,
}) {
  final state = sukoonThirteenRoomTransitionV62(rooms: rooms, nowMinute: 510);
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
        SukoonThirteenRoomLiveIslandV62(
          rooms: rooms,
          nowMinute: 510,
          dark: dark,
          onRoomTap: (i) => _snack(
            context,
            '${rooms[i].name}: ${_arDec(state.states[i].currentTemp)}° دلوقتي',
          ),
        ),
        _note(
          'الغرف الثلاث عشرة ومشاهدها بيانات تجريبية معلنة (محاكاة).',
          dark: dark,
        ),
      ],
    ),
  );
}

/// Merge that learns per room AND slot AND weekday AND
/// season AND weather AND time bucket AND presence AND
/// lighting: the host owns one learner, seeded with declared
/// past manual choices — this room leans use-source on a hot
/// Saturday morning in summer (morning bucket, at home, in
/// daylight) but keep-target when that same morning is lit
/// warm, when it rains, on a cold Sunday morning in winter, a
/// clear Saturday evening, the same hot Saturday slot decided
/// in the evening bucket, and the same hot Saturday morning
/// decided while away, while «النوم» leans keep-target on the
/// hot Saturday morning in daylight — to show histories never
/// cross rooms, slots, days, seasons, weather, time buckets,
/// presence or lighting; every manual choice in the sheet
/// teaches that octuple further, and the card re-reads the
/// hot Saturday morning daylight bucket's confidence and
/// Arabic explanation after each applied merge.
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
  late final SukoonMergeLearnerV62 _learner = _seededLearner(widget.roomName);
  int _applied = 0;

  static SukoonMergeLearnerV62 _seededLearner(String room) {
    final learner = SukoonMergeLearnerV62();
    void seed(
      String roomName,
      String label,
      int minute,
      int weekday,
      SukoonSeasonV62 season,
      SukoonWeatherV62 weather,
      SukoonTimeBucketV62 bucket,
      SukoonPresenceV62 presence,
      SukoonLightingV62 lighting,
      SukoonConflictResolutionV56 resolution,
      int times,
    ) {
      for (int i = 0; i < times; i++) {
        learner.recordManualChoice(
          roomName: roomName,
          label: label,
          minute: minute,
          weekday: weekday,
          season: season,
          weather: weather,
          timeBucket: bucket,
          presence: presence,
          lighting: lighting,
          resolution: resolution,
        );
      }
    }

    const use = SukoonConflictResolutionV56.useSource;
    const keep = SukoonConflictResolutionV56.keepTarget;
    // Hot Saturday summer morning, home, daylight: use-source.
    seed(room, 'صباحًا', 420, 6, SukoonSeasonV62.summer,
        SukoonWeatherV62.heat, SukoonTimeBucketV62.morning,
        SukoonPresenceV62.home, SukoonLightingV62.daylight, use, 3);
    // Same morning, warm lighting: keep-target (lighting splits).
    seed(room, 'صباحًا', 420, 6, SukoonSeasonV62.summer,
        SukoonWeatherV62.heat, SukoonTimeBucketV62.morning,
        SukoonPresenceV62.home, SukoonLightingV62.warm, keep, 2);
    // Cold Sunday winter morning, home, dim: keep-target.
    seed(room, 'صباحًا', 420, 7, SukoonSeasonV62.winter,
        SukoonWeatherV62.cold, SukoonTimeBucketV62.morning,
        SukoonPresenceV62.home, SukoonLightingV62.dim, keep, 3);
    // Clear Saturday summer evening, home, warm: keep-target.
    seed(room, 'مساءً', 1140, 6, SukoonSeasonV62.summer,
        SukoonWeatherV62.clear, SukoonTimeBucketV62.evening,
        SukoonPresenceV62.home, SukoonLightingV62.warm, keep, 2);
    // Other room, same hot Saturday daylight: keep-target.
    seed('النوم', 'صباحًا', 420, 6, SukoonSeasonV62.summer,
        SukoonWeatherV62.heat, SukoonTimeBucketV62.morning,
        SukoonPresenceV62.home, SukoonLightingV62.daylight, keep, 2);
    // Same morning in rain, daylight: keep-target.
    seed(room, 'صباحًا', 420, 6, SukoonSeasonV62.summer,
        SukoonWeatherV62.rain, SukoonTimeBucketV62.morning,
        SukoonPresenceV62.home, SukoonLightingV62.daylight, keep, 2);
    // Same slot decided in the evening bucket, daylight.
    seed(room, 'صباحًا', 420, 6, SukoonSeasonV62.summer,
        SukoonWeatherV62.heat, SukoonTimeBucketV62.evening,
        SukoonPresenceV62.home, SukoonLightingV62.daylight, keep, 2);
    // Same morning while away, daylight: keep-target.
    seed(room, 'صباحًا', 420, 6, SukoonSeasonV62.summer,
        SukoonWeatherV62.heat, SukoonTimeBucketV62.morning,
        SukoonPresenceV62.away, SukoonLightingV62.daylight, keep, 2);
    return learner;
  }

  int _confidence(
    String roomName,
    String label,
    int minute,
    int weekday,
    SukoonSeasonV62 season,
    SukoonWeatherV62 weather,
    SukoonTimeBucketV62 bucket,
    SukoonPresenceV62 presence,
    SukoonLightingV62 lighting,
  ) => _learner.confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLighting(
    roomName,
    label,
    minute,
    weekday,
    season,
    weather,
    bucket,
    presence,
    lighting,
  );

  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(widget.dark);
    final room = widget.roomName;
    return _card(
      dark: widget.dark,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _valueHead(
            widget.title,
            '${_ar(_confidence(room, 'صباحًا', 420, 6, SukoonSeasonV62.summer, SukoonWeatherV62.heat, SukoonTimeBucketV62.morning, SukoonPresenceV62.home, SukoonLightingV62.daylight))}‰',
            'ثقة دمج «$room» صباح السبت في الصيف والحر وفترة الصباح '
                'وأنت في البيت وإضاءة النهار وحدها من اختياراتك فيها — '
                'اتطبّق ${_ar(_applied)} مرة من الشاشة دي، ونفس الصباح '
                'بإضاءة دافئة ثقته '
                '${_ar(_confidence(room, 'صباحًا', 420, 6, SukoonSeasonV62.summer, SukoonWeatherV62.heat, SukoonTimeBucketV62.morning, SukoonPresenceV62.home, SukoonLightingV62.warm))}‰ '
                'في الاتجاه التاني، ولو مطر '
                '${_ar(_confidence(room, 'صباحًا', 420, 6, SukoonSeasonV62.summer, SukoonWeatherV62.rain, SukoonTimeBucketV62.morning, SukoonPresenceV62.home, SukoonLightingV62.daylight))}‰، '
                'وصباح الأحد في الشتاء والبرد وإضاءة خافتة '
                '${_ar(_confidence(room, 'صباحًا', 420, 7, SukoonSeasonV62.winter, SukoonWeatherV62.cold, SukoonTimeBucketV62.morning, SukoonPresenceV62.home, SukoonLightingV62.dim))}‰، '
                'ومساء السبت الصافي بإضاءة دافئة '
                '${_ar(_confidence(room, 'مساءً', 1140, 6, SukoonSeasonV62.summer, SukoonWeatherV62.clear, SukoonTimeBucketV62.evening, SukoonPresenceV62.home, SukoonLightingV62.warm))}‰، '
                'و«النوم» صباح السبت في الحر وإضاءة النهار '
                '${_ar(_confidence('النوم', 'صباحًا', 420, 6, SukoonSeasonV62.summer, SukoonWeatherV62.heat, SukoonTimeBucketV62.morning, SukoonPresenceV62.home, SukoonLightingV62.daylight))}‰، '
                'ونفس الخانة لو اتقررت في فترة المساء '
                '${_ar(_confidence(room, 'صباحًا', 420, 6, SukoonSeasonV62.summer, SukoonWeatherV62.heat, SukoonTimeBucketV62.evening, SukoonPresenceV62.home, SukoonLightingV62.daylight))}‰ في الاتجاه التاني، '
                'ونفس الصباح وأنت برّه البيت '
                '${_ar(_confidence(room, 'صباحًا', 420, 6, SukoonSeasonV62.summer, SukoonWeatherV62.heat, SukoonTimeBucketV62.morning, SukoonPresenceV62.away, SukoonLightingV62.daylight))}‰ في الاتجاه التاني',
            dark: widget.dark,
          ),
          const SizedBox(height: 8),
          Text(
            _learner.explanationArForRoomSlotDaySeasonWeatherTimePresenceLighting(
              room,
              'صباحًا',
              420,
              6,
              SukoonSeasonV62.summer,
              SukoonWeatherV62.heat,
              SukoonTimeBucketV62.morning,
              SukoonPresenceV62.home,
              SukoonLightingV62.daylight,
            ),
            style: SukoonTypeScaleV26.body(palette.ink),
          ),
          const SizedBox(height: 12),
          SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingV62(
            target: _targetSlots,
            source: _sourceSlots,
            learner: _learner,
            roomName: room,
            weekday: 6,
            season: SukoonSeasonV62.summer,
            weather: SukoonWeatherV62.heat,
            timeBucket: SukoonTimeBucketV62.morning,
            presence: SukoonPresenceV62.home,
            lighting: SukoonLightingV62.daylight,
            dark: widget.dark,
            onApply: (_) {
              setState(() => _applied++);
              _snack(
                context,
                'اتطبّق الدمج — والاختيار اليدوي علّم الغرفة وخانتها ويومها وموسمها وطقسها وفترة وقتها وحضورها وإضاءتها',
              );
            },
          ),
          _note(
            'الاختيارات المزروعة في المتعلّم بيانات تجريبية معلنة '
            '(محاكاة)، وكل غرفة وخانة ويوم وموسم وطقس وفترة وقت '
            'وحضور وإضاءة تتعلّم من اختياراتها وحدها.',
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
          'حزمة اتصدّرت — اثنا عشر ملفًا جواها README وCHANGELOG '
          'وCONTRIBUTING وSECURITY وCODE_OF_CONDUCT وSUPPORT '
          'وGOVERNANCE وFUNDING.yml وCITATION.cff بالعربي بيشرحوا '
          'ملفاتها وسلوك المشاركة وطريق الدعم والتمويل والاستشهاد '
          'وحدود البصمة، وبيانها فيه حجم كل ملف وبصمته للتحقق',
          dark: dark,
        ),
        const SizedBox(height: 12),
        SukoonRangeCompareBundleCitationV62(
          title: title,
          periods: _periods(),
          min: 0,
          max: 70,
          unit: unit,
          dark: dark,
          onExport: (SukoonExportBundleCitationV62 bundle) {
            final issues = sukoonVerifyBundleManifestV62(bundle);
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
          'أرقام الفترات بيانات تجريبية معلنة (محاكاة). البصمة '
          'سلامة محتوى، مش توقيع تشفيري، وCITATION.cff قالب '
          'بلا DOI مخترع.',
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
    return SukoonUndoSwipePreview15V62(
      entries: _entries,
      dark: widget.dark,
      onUndoSteps: (s) => _apply(undo: true, steps: s),
      onRedoSteps: (s) => _apply(undo: false, steps: s),
    );
  }
}

// --- hub ---

class V62HubScreen extends StatelessWidget {
  const V62HubScreen({super.key, required this.onOpenV61});
  final VoidCallback onOpenV61;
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
                  'الجيل الثالث والعشرون — ثلاث عشرة غرفة في جزيرة',
                  style: SukoonTypeScaleV26.display(palette.ink),
                ),
                const SizedBox(height: 8),
                Text(
                  'حزمة اثني عشر ملفًا تشرح نفسها واستشهادها، دمج '
                  'يتعلّم لكل غرفة وخانة ويوم وموسم وطقس وفترة وقت '
                  'وحضور وإضاءة، وتراجع خمس عشرة مرحلة بعدّاد ونقاط '
                  'مصغّرة.',
                  style: SukoonTypeScaleV26.body(palette.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text('٦٢', style: SukoonTypeScaleV26.display(palette.accent)),
        ],
      ),
      _section('جزيرة الثلاث عشرة غرفة — صفين ٧+٦'),
      _thirteenCard(
        context,
        title: 'البيت كله بيتحرك',
        caption: 'ثلاث عشرة انتقالة في جزيرة سوداء واحدة',
        rooms: _rooms(const [
          'المعيشة', 'المكتب', 'النوم', 'المطبخ', 'الأطفال', 'الضيوف',
          'المخزن', 'الشرفة', 'المدخل', 'السطح', 'المكتبة', 'الحديقة',
          'الغسيل',
        ]),
      ),
      _section('دمج يتعلّم لكل غرفة وخانة ويوم وموسم وطقس وفترة وقت وحضور وإضاءة'),
      const _MergeLearnHost(
        title: 'كل غرفة وخانة ويوم وموسم وطقس وفترة وحضور وإضاءة تتعلّم لوحدها',
        roomName: 'المعيشة',
      ),
      _section('تراجع خمس عشرة مرحلة بعدّاد ونقاط'),
      _card(
        const _UndoDemo(
          labels: [
            'تهيئة اليوم', 'تفعيل مشهد الصباح', 'تأجيل التذكير',
            'حفظ البحث', 'إضافة للسلة', 'تثبيت المصروف', 'إرسال الرد',
            'أرشفة الرسالة', 'تصدير الحزمة', 'دمج الجدول', 'حفظ الجدول',
            'تعديل الإعدادات', 'مراجعة اليوم', 'حفظ النسخة',
            'تأكيد الغد', 'إغلاق اليوم',
          ],
        ),
      ),
      _section('مراكز معاد تركيبها بالكنترولز'),
      _navRow(
        context,
        '٠١',
        'صالون حلاقة',
        '١٣ قسمًا',
        'جزيرة وحزمة استشهاد وتراجع',
        const V62BarberScreen(),
      ),
      _navRow(
        context,
        '٠٢',
        'ورشة نجارة',
        'لكل إضاءة',
        'دمج مواعيد بثقة لكل غرفة وخانة ويوم وموسم وطقس وفترة وحضور وإضاءة',
        const V62CarpentryScreen(),
      ),
      _navRow(
        context,
        '٠٣',
        'سطح ليلي',
        'CITATION.cff',
        'حزمة تشرح استشهادها بالليل',
        const V62RooftopDarkScreen(),
        dark: true,
      ),
      _navRow(
        context,
        '٠٤',
        'كل عناصر الجيل الثالث والعشرين',
        '٤ عناصر',
        'فاتح وداكن وسحب خمس عشرة مرحلة',
        const V62Gen23Screen(),
      ),
      _navRow(
        context,
        '٠٥',
        'معاينة تراجع ١٥ مرحلة',
        '١٥/١٥',
        'اسحب الجزيرة لآخر عتبة والعدّاد يسمّي المرحلة',
        const V62Undo15Screen(),
      ),
      InkWell(
        onTap: onOpenV61,
        child: const SukoonSpecimenRow(
          index: '٦١',
          label: 'مركز v61 — الجيل الثاني والعشرون',
          value: '١٢ غرفة',
          note: 'الأرشيف كله من هناك',
        ),
      ),
      _note(
        'بيانات الشاشة تجريبية معلنة (محاكاة)، والأعداد مشتقة '
        'منها. التصدير من شاشات الصالون والسطح الليلي',
      ),
    ]);
  }
}

class V62BarberScreen extends StatelessWidget {
  const V62BarberScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return _page([
      // Varied header: value-led, the chair count carries it.
      _valueHead(
        'صالون حلاقة على مهلك',
        '١٣',
        'قسمًا بيتجهز، وحجوزات القص تتصدّر بحزمة اثني عشر ملفًا '
            'تشرح نفسها واستشهادها وحدود بصمتها.',
      ),
      _section('أقسام بتتجهز'),
      _thirteenCard(
        context,
        title: 'ثلاثة عشر قسمًا قريبًا',
        caption: 'حالتها بتتغير دلوقتي',
        rooms: _rooms(const [
          'الاستقبال', 'الانتظار', 'قص الشعر', 'الحلاقة', 'اللحية',
          'الأطفال', 'الصبغة', 'العناية', 'المساج', 'الحجوزات',
          'الدفع', 'المنتجات', 'المتابعة',
        ]),
      ),
      _section('مقارنة حجوزات الأسابيع'),
      const _BundleHost(title: 'حجوزات قص لكل أسبوع', unit: 'حجز'),
      _section('خطوات الصالون — تراجع خمس عشرة مرحلة'),
      _card(
        const _UndoDemo(
          labels: [
            'تهيئة اليوم', 'تثبيت حجز', 'أرشفة حجز', 'حذف تنبيه',
            'إعادة تسمية', 'مشاركة ملخص', 'جدولة قص', 'تمييز كعاجل',
            'تصدير الحزمة', 'دمج المواعيد', 'حفظ النسخة', 'تعديل الموعد',
            'مراجعة القائمة', 'تأكيد الوصول', 'تسليم العميل',
            'إغلاق اليوم',
          ],
        ),
      ),
    ]);
  }
}

class V62CarpentryScreen extends StatelessWidget {
  const V62CarpentryScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(false);
    return _page([
      // Varied header: eyebrow-first, then a short display line.
      _section('ورشة نجارة — خشب وهدوء'),
      Text(
        'كل إضاءة ولها درسها',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      const SizedBox(height: 8),
      Text(
        'مواعيد الورشة تندمج بثقة لكل غرفة وخانة ويوم وموسم وطقس '
        'وفترة وقت وحضور وإضاءة، وكل اختيار يدوي درس للإضاءة دي '
        'بس — ضوء النهار مش الإضاءة الدافئة.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      _section('أقسام بتتجهز'),
      _thirteenCard(
        context,
        title: 'ثلاثة عشر قسمًا',
        caption: 'انتقالاتها شغالة دلوقتي',
        rooms: _rooms(const [
          'التقطيع', 'الصنفرة', 'التجميع', 'الدهان', 'الأبواب',
          'المطابخ', 'المكتبات', 'الكراسي', 'الطاولات', 'الطلبات',
          'التوصيل', 'الاستلام', 'المخزن',
        ]),
      ),
      _section('دمج مواعيد الورشة'),
      const _MergeLearnHost(
        title: 'جدولان يندمجوا — وكل إضاءة تتعلّم',
        roomName: 'قسم التقطيع',
      ),
      _section('مقارنة طلبات الأسابيع'),
      const _BundleHost(title: 'طلبات نجارة لكل أسبوع', unit: 'طلب'),
    ]);
  }
}

class V62RooftopDarkScreen extends StatelessWidget {
  const V62RooftopDarkScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(true);
    return _page(dark: true, [
      // Varied header: indented night line, seed at the margin.
      Padding(
        padding: const EdgeInsetsDirectional.only(start: 36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'سطح ليلي، بهدوء',
              style: SukoonTypeScaleV26.display(palette.ink),
            ),
            const SizedBox(height: 8),
            Text(
              'ثلاثة عشر قسمًا بيتبدل وحزم تشرح استشهادها وتراجع — '
              'من غير زحمة.',
              style: SukoonTypeScaleV26.body(palette.muted),
            ),
          ],
        ),
      ),
      _section('أقسام السطح الثلاثة عشر', dark: true),
      _thirteenCard(
        context,
        title: 'الأقسام بتهدى',
        caption: 'انتقالات الليل شغالة',
        rooms: _rooms(const [
          'الجلسة', 'المشروبات', 'الشواء', 'الأرجوحة', 'النباتات',
          'الإضاءة', 'الموسيقى', 'السينما', 'الأطفال', 'الضيوف',
          'القراءة', 'الأفق', 'المخزن',
        ]),
        dark: true,
      ),
      _section('تصدير مقارنة الزيارات', dark: true),
      const _BundleHost(title: 'زيارات لكل أسبوع', unit: 'زيارة', dark: true),
      _section('إجراءات السطح — تراجع خمس عشرة مرحلة', dark: true),
      _card(
        dark: true,
        const _UndoDemo(
          dark: true,
          labels: [
            'تهيئة الجلسة', 'حجز زيارة', 'إعادة تسمية', 'دمج عرضين',
            'حذف نسخة', 'مشاركة مسار', 'جدولة وصول', 'تصدير الحزمة',
            'أرشفة زيارة', 'ترتيب الأقسام', 'حفظ النسخة', 'تعديل الموعد',
            'مراجعة القائمة', 'إطفاء الأنوار', 'تأكيد الغد',
            'إغلاق اليوم',
          ],
        ),
      ),
    ]);
  }
}

class V62Gen23Screen extends StatelessWidget {
  const V62Gen23Screen({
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
        'عناصر الجيل الثالث والعشرين',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      _section('جزيرة الثلاث عشرة غرفة — صفين ٧+٦', dark: dark),
      _thirteenCard(
        context,
        title: 'ثلاث عشرة انتقالة معًا',
        caption: 'جزيرة واحدة سوداء',
        rooms: _rooms(const [
          'المعيشة', 'المكتب', 'النوم', 'المطبخ', 'الأطفال', 'الضيوف',
          'المخزن', 'الشرفة', 'المدخل', 'السطح', 'المكتبة', 'الحديقة',
          'الغسيل',
        ]),
        dark: dark,
      ),
      _section(
        'حزمة بـREADME وCHANGELOG وCONTRIBUTING وSECURITY وCODE_OF_CONDUCT وSUPPORT وGOVERNANCE وFUNDING.yml وCITATION.cff',
        dark: dark,
      ),
      _BundleHost(title: 'مقارنة الفترات', unit: 'قيمة', dark: dark),
      _section(
        'دمج يتعلّم لكل غرفة وخانة ويوم وموسم وطقس وفترة وقت وحضور وإضاءة',
        dark: dark,
      ),
      _MergeLearnHost(
        title: 'ثقة كل غرفة وخانة ويوم وموسم وطقس وفترة وحضور وإضاءة وشرحها',
        roomName: 'المعيشة',
        dark: dark,
      ),
      _section('تراجع خمس عشرة مرحلة بعدّاد ونقاط — اسحب الجزيرة', dark: dark),
      _card(
        dark: dark,
        _UndoDemo(
          dark: dark,
          presetUndone: presetUndone,
          labels: const [
            'تهيئة', 'إنشاء', 'نقل', 'حذف', 'تسمية', 'ضغط', 'أرشفة',
            'تصدير', 'حفظ', 'دمج', 'نسخ', 'إعدادات', 'مراجعة', 'تأكيد',
            'فتح', 'إغلاق',
          ],
        ),
      ),
      _section(
        dark ? 'الجيل الثالث والعشرون — فاتح' : 'الجيل الثالث والعشرون — داكن',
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
            _thirteenCard(
              context,
              title: dark
                  ? 'ثلاث عشرة غرفة بالنهار'
                  : 'ثلاث عشرة غرفة بالليل',
              caption: 'نفس الجزيرة، أرضية تانية',
              rooms: _rooms(const [
                'الصالة', 'مكتب', 'النوم', 'مطبخ', 'أطفال', 'ضيوف',
                'مخزن', 'شرفة', 'المدخل', 'سطح', 'مكتبة', 'حديقة',
                'غسيل',
              ]),
              dark: otherDark,
            ),
            const SizedBox(height: 16),
            _card(
              dark: otherDark,
              _UndoDemo(
                dark: otherDark,
                labels: const [
                  'تهيئة', 'فتح', 'إغلاق', 'تثبيت', 'كتم', 'مشاركة',
                  'جدولة', 'تأجيل', 'إرسال', 'استلام', 'حفظ', 'إعدادات',
                  'مراجعة', 'تأكيد', 'تجهيز', 'إغلاق',
                ],
              ),
            ),
          ],
        ),
      ),
      _note(
        'كل البيانات تجريبية معلنة (محاكاة)، والكنترولز هي المحتوى.',
        dark: dark,
      ),
    ]);
  }
}

/// Dedicated fifteen-stage undo preview: newest action
/// already undone (preset), fifteen stages still available
/// to preview — drag the island toward the reading end and
/// the counter names each stage up to «١٥/١٥».
class V62Undo15Screen extends StatelessWidget {
  const V62Undo15Screen({super.key, this.dark = false});
  final bool dark;
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(dark);
    return _page(dark: dark, [
      Text(
        'تراجع خمس عشرة مرحلة',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      const SizedBox(height: 8),
      Text(
        'اسحب الجزيرة لنهاية القراءة: كل عتبة مرحلة، '
        'والعدّاد الظاهر دايمًا يسمّي المرحلة الحالية فوق '
        'خمس عشرة نقطة بذرة مصغّرة، والإفلات ينفّذ المعاينة '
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
            'تهيئة اليوم', 'فتح اليوم', 'تفعيل مشهد الصباح',
            'تأجيل التذكير', 'حفظ البحث', 'إضافة للسلة', 'تثبيت المصروف',
            'إرسال الرد', 'أرشفة الرسالة', 'تصدير الحزمة', 'دمج الجدول',
            'حفظ الجدول', 'مراجعة اليوم', 'حفظ النسخة', 'تأكيد الغد',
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
              'خمس عشرة عتبة مدمجة',
              '٣٩٠',
              'آخر عتبة بالبكسل — قبلها الإفلات يلغي، وبعدها '
                  'المعاينة تقف عند خمس عشرة مرحلة والعدّاد '
                  'يسمّي أعمق مرحلة.',
              dark: dark,
            ),
            _note(
              'الإجراءات الستة عشر بيانات تجريبية معلنة (محاكاة)، '
              'وآخرها متراجع عنه لعرض حالة الإعادة كمان.',
              dark: dark,
            ),
          ],
        ),
      ),
    ]);
  }
}
