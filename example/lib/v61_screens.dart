import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v61 demo — controls generation 22. Twelve-room
// live island (twelve transitions in one black island, rows
// ٦+٦), eleven-file export bundle that describes itself with
// Arabic README, CHANGELOG, CONTRIBUTING, SECURITY,
// CODE_OF_CONDUCT, SUPPORT, GOVERNANCE and FUNDING.yml
// beside CSV + Markdown + manifest, schedule merge that
// learns per room AND slot AND weekday AND season AND
// weather AND time bucket AND presence (each septuple's
// confidence and history separate, explained in Arabic),
// fourteen-stage compact undo swipe preview whose
// always-visible counter names the current stage above
// fourteen mini seed-dots. Remaining textual hubs
// recomposed with controls: optics, laundry, observatory
// night (dark). Solid calm surfaces, functional glass only
// island/sheet, one sage accent, gold seed micro, no
// glow/gradient/emoji icons. Arabic RTL, body line-height
// 1.8 via the type scale. Sample data declared in place;
// counts derived. The legacy v6.1 flagship tabs that used
// to live in this file are preserved at the bottom.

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

/// Twelve rooms, every ramp live at ٨:٣٠ (minute ٥١٠):
/// starts ٤٨٠/٤٩٥/٤٧٠/٥٠٠/٤٨٥/٤٩٠/٤٧٥/٥٠٥/٤٨٨/٤٩٢/٤٩٨/٥٠٢,
/// lengths ٦٠/٤٥/٨٠/٥٠/٧٠/٥٥/٦٥/٤٠/٥٨/٥٢/٤٨/٤٤.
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
  String l,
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
  SukoonRoomSceneV56(
    name: l,
    fromScene: 'هدوء',
    toScene: 'حضور',
    fromTemp: 20.5,
    toTemp: 22,
    startMinute: 502,
    durationMinutes: 44,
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

Widget _twelveCard(
  BuildContext context, {
  required String title,
  required String caption,
  required List<SukoonRoomSceneV56> rooms,
  bool dark = false,
}) {
  final state = sukoonTwelveRoomTransitionV61(rooms: rooms, nowMinute: 510);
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
        SukoonTwelveRoomLiveIslandV61(
          rooms: rooms,
          nowMinute: 510,
          dark: dark,
          onRoomTap: (i) => _snack(
            context,
            '${rooms[i].name}: ${_arDec(state.states[i].currentTemp)}° دلوقتي',
          ),
        ),
        _note('الغرف الاثنتي عشرة ومشاهدها بيانات تجريبية معلنة.', dark: dark),
      ],
    ),
  );
}

/// Merge that learns per room AND slot AND weekday AND
/// season AND weather AND time bucket AND presence: the
/// host owns one
/// learner, seeded with declared past manual choices — this
/// room leans use-source on a hot Saturday morning in summer
/// (morning bucket) but keep-target when that same morning
/// rains, keep-target on a cold Sunday morning in winter, a
/// clear Saturday evening, and the same hot Saturday slot
/// decided in the evening bucket, and the same hot Saturday
/// morning decided while away, while «النوم» leans
/// keep-target on the hot Saturday morning — to show
/// histories never cross rooms, slots, days, seasons,
/// weather, time buckets or presence; every manual choice in the sheet
/// teaches that septuple further, and the card re-reads the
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
  late final SukoonMergeLearnerV61 _learner = SukoonMergeLearnerV61()
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 6,
      season: SukoonSeasonV61.summer,
      weather: SukoonWeatherV61.heat,
      timeBucket: SukoonTimeBucketV61.morning,
      presence: SukoonPresenceV61.home,
      resolution: SukoonConflictResolutionV56.useSource,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 6,
      season: SukoonSeasonV61.summer,
      weather: SukoonWeatherV61.heat,
      timeBucket: SukoonTimeBucketV61.morning,
      presence: SukoonPresenceV61.home,
      resolution: SukoonConflictResolutionV56.useSource,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 6,
      season: SukoonSeasonV61.summer,
      weather: SukoonWeatherV61.heat,
      timeBucket: SukoonTimeBucketV61.morning,
      presence: SukoonPresenceV61.home,
      resolution: SukoonConflictResolutionV56.useSource,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 7,
      season: SukoonSeasonV61.winter,
      weather: SukoonWeatherV61.cold,
      timeBucket: SukoonTimeBucketV61.morning,
      presence: SukoonPresenceV61.home,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 7,
      season: SukoonSeasonV61.winter,
      weather: SukoonWeatherV61.cold,
      timeBucket: SukoonTimeBucketV61.morning,
      presence: SukoonPresenceV61.home,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 7,
      season: SukoonSeasonV61.winter,
      weather: SukoonWeatherV61.cold,
      timeBucket: SukoonTimeBucketV61.morning,
      presence: SukoonPresenceV61.home,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'مساءً',
      minute: 1140,
      weekday: 6,
      season: SukoonSeasonV61.summer,
      weather: SukoonWeatherV61.clear,
      timeBucket: SukoonTimeBucketV61.evening,
      presence: SukoonPresenceV61.home,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'مساءً',
      minute: 1140,
      weekday: 6,
      season: SukoonSeasonV61.summer,
      weather: SukoonWeatherV61.clear,
      timeBucket: SukoonTimeBucketV61.evening,
      presence: SukoonPresenceV61.home,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: 'النوم',
      label: 'صباحًا',
      minute: 420,
      weekday: 6,
      season: SukoonSeasonV61.summer,
      weather: SukoonWeatherV61.heat,
      timeBucket: SukoonTimeBucketV61.morning,
      presence: SukoonPresenceV61.home,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: 'النوم',
      label: 'صباحًا',
      minute: 420,
      weekday: 6,
      season: SukoonSeasonV61.summer,
      weather: SukoonWeatherV61.heat,
      timeBucket: SukoonTimeBucketV61.morning,
      presence: SukoonPresenceV61.home,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 6,
      season: SukoonSeasonV61.summer,
      weather: SukoonWeatherV61.rain,
      timeBucket: SukoonTimeBucketV61.morning,
      presence: SukoonPresenceV61.home,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 6,
      season: SukoonSeasonV61.summer,
      weather: SukoonWeatherV61.rain,
      timeBucket: SukoonTimeBucketV61.morning,
      presence: SukoonPresenceV61.home,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 6,
      season: SukoonSeasonV61.summer,
      weather: SukoonWeatherV61.heat,
      timeBucket: SukoonTimeBucketV61.evening,
      presence: SukoonPresenceV61.home,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 6,
      season: SukoonSeasonV61.summer,
      weather: SukoonWeatherV61.heat,
      timeBucket: SukoonTimeBucketV61.evening,
      presence: SukoonPresenceV61.home,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 6,
      season: SukoonSeasonV61.summer,
      weather: SukoonWeatherV61.heat,
      timeBucket: SukoonTimeBucketV61.morning,
      presence: SukoonPresenceV61.away,
      resolution: SukoonConflictResolutionV56.keepTarget,
    )
    ..recordManualChoice(
      roomName: widget.roomName,
      label: 'صباحًا',
      minute: 420,
      weekday: 6,
      season: SukoonSeasonV61.summer,
      weather: SukoonWeatherV61.heat,
      timeBucket: SukoonTimeBucketV61.morning,
      presence: SukoonPresenceV61.away,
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
            '${_ar(_learner.confidencePermilleForRoomSlotDaySeasonWeatherTimePresence(widget.roomName, 'صباحًا', 420, 6, SukoonSeasonV61.summer, SukoonWeatherV61.heat, SukoonTimeBucketV61.morning, SukoonPresenceV61.home))}‰',
            'ثقة دمج «${widget.roomName}» صباح السبت في الصيف والحر وفترة الصباح وأنت في البيت وحدها '
                'من اختياراتك فيها — اتطبّق ${_ar(_applied)} مرة '
                'من الشاشة دي، ونفس الصباح لو مطر ثقته '
                '${_ar(_learner.confidencePermilleForRoomSlotDaySeasonWeatherTimePresence(widget.roomName, 'صباحًا', 420, 6, SukoonSeasonV61.summer, SukoonWeatherV61.rain, SukoonTimeBucketV61.morning, SukoonPresenceV61.home))}‰ '
                'في الاتجاه التاني، وصباح الأحد في الشتاء والبرد '
                '${_ar(_learner.confidencePermilleForRoomSlotDaySeasonWeatherTimePresence(widget.roomName, 'صباحًا', 420, 7, SukoonSeasonV61.winter, SukoonWeatherV61.cold, SukoonTimeBucketV61.morning, SukoonPresenceV61.home))}‰، '
                'ومساء السبت الصافي '
                '${_ar(_learner.confidencePermilleForRoomSlotDaySeasonWeatherTimePresence(widget.roomName, 'مساءً', 1140, 6, SukoonSeasonV61.summer, SukoonWeatherV61.clear, SukoonTimeBucketV61.evening, SukoonPresenceV61.home))}‰، '
                'و«النوم» صباح السبت في الحر '
                '${_ar(_learner.confidencePermilleForRoomSlotDaySeasonWeatherTimePresence('النوم', 'صباحًا', 420, 6, SukoonSeasonV61.summer, SukoonWeatherV61.heat, SukoonTimeBucketV61.morning, SukoonPresenceV61.home))}‰، '
                'ونفس الخانة لو اتقررت في فترة المساء '
                '${_ar(_learner.confidencePermilleForRoomSlotDaySeasonWeatherTimePresence(widget.roomName, 'صباحًا', 420, 6, SukoonSeasonV61.summer, SukoonWeatherV61.heat, SukoonTimeBucketV61.evening, SukoonPresenceV61.home))}‰ في الاتجاه التاني، '
                'ونفس الصباح وأنت برّه البيت '
                '${_ar(_learner.confidencePermilleForRoomSlotDaySeasonWeatherTimePresence(widget.roomName, 'صباحًا', 420, 6, SukoonSeasonV61.summer, SukoonWeatherV61.heat, SukoonTimeBucketV61.morning, SukoonPresenceV61.away))}‰ في الاتجاه التاني',
            dark: widget.dark,
          ),
          const SizedBox(height: 8),
          Text(
            _learner.explanationArForRoomSlotDaySeasonWeatherTimePresence(
              widget.roomName,
              'صباحًا',
              420,
              6,
              SukoonSeasonV61.summer,
              SukoonWeatherV61.heat,
              SukoonTimeBucketV61.morning,
              SukoonPresenceV61.home,
            ),
            style: SukoonTypeScaleV26.body(palette.ink),
          ),
          const SizedBox(height: 12),
          SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceV61(
            target: _targetSlots,
            source: _sourceSlots,
            learner: _learner,
            roomName: widget.roomName,
            weekday: 6,
            season: SukoonSeasonV61.summer,
            weather: SukoonWeatherV61.heat,
            timeBucket: SukoonTimeBucketV61.morning,
            presence: SukoonPresenceV61.home,
            dark: widget.dark,
            onApply: (_) {
              setState(() => _applied++);
              _snack(
                context,
                'اتطبّق الدمج — والاختيار اليدوي علّم الغرفة وخانتها ويومها وموسمها وطقسها وفترة وقتها وحضورها',
              );
            },
          ),
          _note(
            'الاختيارات المزروعة في المتعلّم بيانات تجريبية معلنة، '
            'وكل غرفة وخانة ويوم وموسم وطقس وفترة وقت وحضور تتعلّم من اختياراتها وحدها.',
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
          'حزمة اتصدّرت — أحد عشر ملفًا جواها README وCHANGELOG '
          'وCONTRIBUTING وSECURITY وCODE_OF_CONDUCT وSUPPORT '
          'وGOVERNANCE وFUNDING.yml بالعربي بيشرحوا ملفاتها '
          'وسلوك المشاركة '
          'وطريق الدعم والتمويل وحدود البصمة، وبيانها فيه '
          'حجم كل ملف وبصمته للتحقق',
          dark: dark,
        ),
        const SizedBox(height: 12),
        SukoonRangeCompareBundleFundingV61(
          title: title,
          periods: _periods(),
          min: 0,
          max: 70,
          unit: unit,
          dark: dark,
          onExport: (SukoonExportBundleFundingV61 bundle) {
            final issues = sukoonVerifyBundleManifestV61(bundle);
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
    return SukoonUndoSwipePreview14V61(
      entries: _entries,
      dark: widget.dark,
      onUndoSteps: (s) => _apply(undo: true, steps: s),
      onRedoSteps: (s) => _apply(undo: false, steps: s),
    );
  }
}

// --- hub ---

class V61HubScreen extends StatelessWidget {
  const V61HubScreen({super.key, required this.onOpenV60});
  final VoidCallback onOpenV60;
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
                  'الجيل الثاني والعشرون — اثنتا عشرة غرفة في جزيرة',
                  style: SukoonTypeScaleV26.display(palette.ink),
                ),
                const SizedBox(height: 8),
                Text(
                  'حزمة أحد عشر ملفًا تشرح نفسها وتمويلها، دمج '
                  'يتعلّم لكل غرفة وخانة ويوم وموسم وطقس وفترة '
                  'وقت وحضور، وتراجع أربع عشرة مرحلة بعدّاد ونقاط '
                  'مصغّرة.',
                  style: SukoonTypeScaleV26.body(palette.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text('٦١', style: SukoonTypeScaleV26.display(palette.accent)),
        ],
      ),
      _section('جزيرة الاثنتي عشرة غرفة — صفين ٦+٦'),
      _twelveCard(
        context,
        title: 'البيت كله بيتحرك',
        caption: 'اثنتا عشرة انتقالة في جزيرة سوداء واحدة',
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
          'الحديقة',
        ),
      ),
      _section('دمج يتعلّم لكل غرفة وخانة ويوم وموسم وطقس وفترة وقت وحضور'),
      const _MergeLearnHost(
        title: 'كل غرفة وخانة ويوم وموسم وطقس وفترة وحضور تتعلّم لوحدها',
        roomName: 'المعيشة',
      ),
      _section('تراجع أربع عشرة مرحلة بعدّاد ونقاط'),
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
            'حفظ النسخة',
            'إغلاق اليوم',
          ],
        ),
      ),
      _section('مراكز معاد تركيبها بالكنترولز'),
      _navRow(
        context,
        '٠١',
        'البصريات',
        '١٢ قسمًا',
        'جزيرة وحزمة تمويل وتراجع',
        const V61OpticsScreen(),
      ),
      _navRow(
        context,
        '٠٢',
        'المغسلة',
        'لكل حضور',
        'دمج مواعيد بثقة لكل غرفة وخانة ويوم وموسم وطقس وفترة وحضور',
        const V61LaundryScreen(),
      ),
      _navRow(
        context,
        '٠٣',
        'المرصد الليلي',
        'FUNDING.yml',
        'حزمة تشرح تمويلها بالليل',
        const V61ObservatoryDarkScreen(),
        dark: true,
      ),
      _navRow(
        context,
        '٠٤',
        'كل عناصر الجيل الثاني والعشرين',
        '٤ عناصر',
        'فاتح وداكن وسحب أربع عشرة مرحلة',
        const V61Gen22Screen(),
      ),
      _navRow(
        context,
        '٠٥',
        'معاينة تراجع ١٤ مرحلة',
        '١٤/١٤',
        'اسحب الجزيرة لآخر عتبة والعدّاد يسمّي المرحلة',
        const V61Undo14Screen(),
      ),
      InkWell(
        onTap: onOpenV60,
        child: const SukoonSpecimenRow(
          index: '٦٠',
          label: 'مركز v60 — الجيل الحادي والعشرون',
          value: '١١ غرفة',
          note: 'الأرشيف كله من هناك',
        ),
      ),
      _note(
        'بيانات الشاشة تجريبية معلنة، والأعداد مشتقة منها. '
        'التصدير من شاشات البصريات والمرصد الليلي',
      ),
    ]);
  }
}

class V61OpticsScreen extends StatelessWidget {
  const V61OpticsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(false);
    return _page([
      Text(
        'بصريات هادئة، رؤية واضحة',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      const SizedBox(height: 8),
      Text(
        'اثنا عشر قسمًا بيتجهز، وطلبات النظارات تتصدّر بحزمة '
        'أحد عشر ملفًا تشرح نفسها وتمويلها وحدود بصمتها.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      _section('أقسام بتتجهز'),
      _twelveCard(
        context,
        title: 'اثنا عشر قسمًا قريبًا',
        caption: 'حالتها بتتغير دلوقتي',
        rooms: _rooms(
          'الاستقبال',
          'فحص النظر',
          'العدسات',
          'الإطارات',
          'الشمسية',
          'الأطفال',
          'القراءة',
          'الورشة',
          'القياسات',
          'الطلبات',
          'التسليم',
          'المتابعة',
        ),
      ),
      _section('مقارنة طلبات الأسابيع'),
      const _BundleHost(title: 'طلبات نظارات لكل أسبوع', unit: 'طلب'),
      _section('خطوات البصريات — تراجع أربع عشرة مرحلة'),
      _card(
        const _UndoDemo(
          labels: [
            'تهيئة اليوم',
            'تثبيت طلب',
            'أرشفة طلب',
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
            'تأكيد التسليم',
            'إغلاق اليوم',
          ],
        ),
      ),
    ]);
  }
}

class V61LaundryScreen extends StatelessWidget {
  const V61LaundryScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(false);
    return _page([
      Text(
        'مغسلة على مهلك، كل حضور',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      const SizedBox(height: 8),
      Text(
        'مواعيد الغسيل تندمج بثقة لكل غرفة وخانة ويوم وموسم '
        'وطقس وفترة وقت وحضور، وكل اختيار يدوي درس للحضور ده '
        'بس — وأنت في البيت مش وأنت برّه.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      _section('أقسام بتتجهز'),
      _twelveCard(
        context,
        title: 'اثنا عشر قسمًا',
        caption: 'انتقالاتها شغالة دلوقتي',
        rooms: _rooms(
          'الغسيل',
          'الكي',
          'التجفيف',
          'البطاطين',
          'البدلات',
          'الفساتين',
          'الستائر',
          'السجاد',
          'الأطفال',
          'الطلبات',
          'التوصيل',
          'الاستلام',
        ),
      ),
      _section('دمج مواعيد الغسيل'),
      const _MergeLearnHost(
        title: 'جدولان يندمجوا — وكل حضور يتعلّم',
        roomName: 'قسم الغسيل',
      ),
      _section('مقارنة طلبات الأسابيع'),
      const _BundleHost(title: 'طلبات لكل أسبوع', unit: 'طلب'),
    ]);
  }
}

class V61ObservatoryDarkScreen extends StatelessWidget {
  const V61ObservatoryDarkScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(true);
    return _page(dark: true, [
      Text('مرصد ليلي، بهدوء', style: SukoonTypeScaleV26.display(palette.ink)),
      const SizedBox(height: 8),
      Text(
        'اثنا عشر قسمًا بيتبدل وحزم تشرح تمويلها وتراجع — '
        'من غير زحمة.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      _section('أقسام المرصد الاثنا عشر', dark: true),
      _twelveCard(
        context,
        title: 'الأقسام بتهدى',
        caption: 'انتقالات الليل شغالة',
        rooms: _rooms(
          'القبة',
          'التلسكوب',
          'القمر',
          'النجوم',
          'الكواكب',
          'المجرات',
          'الشهب',
          'التصوير',
          'المحاضرات',
          'الأطفال',
          'الضيوف',
          'الأفق',
        ),
        dark: true,
      ),
      _section('تصدير مقارنة الزيارات', dark: true),
      const _BundleHost(title: 'زيارات لكل أسبوع', unit: 'زيارة', dark: true),
      _section('إجراءات المرصد — تراجع أربع عشرة مرحلة', dark: true),
      _card(
        dark: true,
        const _UndoDemo(
          dark: true,
          labels: [
            'تهيئة القبة',
            'حجز زيارة',
            'إعادة تسمية',
            'دمج عرضين',
            'حذف نسخة',
            'مشاركة مسار',
            'جدولة وصول',
            'تصدير الحزمة',
            'أرشفة زيارة',
            'ترتيب الأقسام',
            'حفظ النسخة',
            'تعديل الموعد',
            'مراجعة القائمة',
            'إطفاء الأنوار',
            'إغلاق اليوم',
          ],
        ),
      ),
    ]);
  }
}

class V61Gen22Screen extends StatelessWidget {
  const V61Gen22Screen({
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
        'عناصر الجيل الثاني والعشرين',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      _section('جزيرة الاثنتي عشرة غرفة — صفين ٦+٦', dark: dark),
      _twelveCard(
        context,
        title: 'اثنتا عشرة انتقالة معًا',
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
          'الحديقة',
        ),
        dark: dark,
      ),
      _section(
        'حزمة بـREADME وCHANGELOG وCONTRIBUTING وSECURITY وCODE_OF_CONDUCT وSUPPORT وGOVERNANCE وFUNDING.yml',
        dark: dark,
      ),
      _BundleHost(title: 'مقارنة الفترات', unit: 'قيمة', dark: dark),
      _section(
        'دمج يتعلّم لكل غرفة وخانة ويوم وموسم وطقس وفترة وقت وحضور',
        dark: dark,
      ),
      _MergeLearnHost(
        title: 'ثقة كل غرفة وخانة ويوم وموسم وطقس وفترة وحضور وشرحها',
        roomName: 'المعيشة',
        dark: dark,
      ),
      _section('تراجع أربع عشرة مرحلة بعدّاد ونقاط — اسحب الجزيرة', dark: dark),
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
            'تأكيد',
            'إغلاق',
          ],
        ),
      ),
      _section(
        dark ? 'الجيل الثاني والعشرون — فاتح' : 'الجيل الثاني والعشرون — داكن',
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
            _twelveCard(
              context,
              title: dark
                  ? 'اثنتا عشرة غرفة بالنهار'
                  : 'اثنتا عشرة غرفة بالليل',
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
                'حديقة',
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
                  'تأكيد',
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

/// Dedicated fourteen-stage undo preview: newest action
/// already undone (preset), fourteen stages still available
/// to preview — drag the island toward the reading end and
/// the counter names each stage up to «١٤/١٤ · فتح».
class V61Undo14Screen extends StatelessWidget {
  const V61Undo14Screen({super.key, this.dark = false});
  final bool dark;
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(dark);
    return _page(dark: dark, [
      Text(
        'تراجع أربع عشرة مرحلة',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      const SizedBox(height: 8),
      Text(
        'اسحب الجزيرة لنهاية القراءة: كل عتبة مرحلة، '
        'والعدّاد الظاهر دايمًا يسمّي المرحلة الحالية فوق '
        'أربع عشرة نقطة بذرة مصغّرة، والإفلات ينفّذ المعاينة '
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
            'حفظ النسخة',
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
              'أربع عشرة عتبة مدمجة',
              '٣٩٢',
              'آخر عتبة بالبكسل — قبلها الإفلات يلغي، وبعدها '
                  'المعاينة تقف عند أربع عشرة مرحلة والعدّاد '
                  'يسمّي أعمق مرحلة.',
              dark: dark,
            ),
            _note(
              'الإجراءات الخمسة عشر بيانات تجريبية معلنة، '
              'وآخرها متراجع عنه لعرض حالة الإعادة كمان.',
              dark: dark,
            ),
          ],
        ),
      ),
    ]);
  }
}

// --- legacy v6.1 flagship tabs (kept for main.dart) ---

/// Wallet flagship tab: always in Onyx Olive dark for the money shot.
class WalletFlagshipTab extends StatelessWidget {
  const WalletFlagshipTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: SukoonTheme.dark(preset: SukoonPreset.onyxOlive),
      child: Builder(
        builder: (BuildContext context) => ColoredBox(
          color: Theme.of(context).colorScheme.surface,
          child: const SafeArea(bottom: false, child: SukoonWalletScreen()),
        ),
      ),
    );
  }
}

/// AI chat flagship tab (calm light).
class AIChatTab extends StatelessWidget {
  const AIChatTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const SukoonAIChatScreen(userName: 'مصطفى');
  }
}

/// Template gallery tab.
class TemplatesTab extends StatelessWidget {
  const TemplatesTab({super.key, this.onPick});

  final ValueChanged<String>? onPick;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SukoonTemplateGallery(onPick: onPick),
    );
  }
}
