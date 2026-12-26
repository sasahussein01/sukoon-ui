import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v68 demo — controls generation 29. Nineteen-room
// live island (nineteen transitions in one black island, rows
// ١٠+٩), eighteen-file export bundle that describes itself
// with Arabic README, CHANGELOG, CONTRIBUTING, SECURITY,
// CODE_OF_CONDUCT, SUPPORT, GOVERNANCE, FUNDING.yml,
// CITATION.cff, AUTHORS.md, NOTICE.md, THIRD_PARTY.md,
// ROADMAP.md, ARCHITECTURE.md and MIGRATION.md beside CSV +
// Markdown + manifest, schedule merge that learns per room
// AND slot AND weekday AND season AND weather AND time
// bucket AND presence AND lighting AND activity AND mood
// AND energy AND focus AND noise AND humidity (each
// fourteen-tuple's confidence and history separate,
// explained in Arabic), twenty-one-stage compact undo swipe
// preview whose always-visible counter names the current
// stage above twenty-one mini seed-dots. Remaining textual
// hubs recomposed with controls: auto workshop, fish shop,
// pool night (dark). Solid calm surfaces, functional glass
// only island/sheet, one sage accent, gold seed micro, no
// glow/gradient/emoji icons. Arabic RTL, no letter-spacing
// on Arabic, body line-height ~1.8 via the type scale.
// Sample data declared in place as simulated; counts
// derived from it.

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

/// Nineteen rooms, every ramp live at ٨:٣٠ (minute ٥١٠):
/// starts ٤٨٠/٤٩٥/٤٧٠/٥٠٠/٤٨٥/٤٩٠/٤٧٥/٥٠٥/٤٨٨/٤٩٢/٤٩٨/٥٠٢/٤٨٣/٤٩٧/٤٨٦,
/// lengths ٦٠/٤٥/٨٠/٥٠/٧٠/٥٥/٦٥/٤٠/٥٨/٥٢/٤٨/٤٤/٦٢/٥٤/٥٧.
List<SukoonRoomSceneV56> _rooms(List<String> names) {
  const starts = <int>[
    480,
    495,
    470,
    500,
    485,
    490,
    475,
    505,
    488,
    492,
    498,
    502,
    483,
    497,
    486,
    491,
    494,
    489,
    493,
  ];
  const lengths = <int>[
    60,
    45,
    80,
    50,
    70,
    55,
    65,
    40,
    58,
    52,
    48,
    44,
    62,
    54,
    57,
    49,
    52,
    51,
    53,
  ];
  const fromScenes = <String>[
    'صباح',
    'هدوء',
    'نوم',
    'طبخ',
    'لعب',
    'سكون',
    'راحة',
    'ليل',
    'سكون',
    'هدوء',
    'سكون',
    'هدوء',
    'سكون',
    'هدوء',
    'سكون',
    'هدوء',
    'سكون',
    'هدوء',
    'سكون',
  ];
  const toScenes = <String>[
    'عمل',
    'قراءة',
    'صحيان',
    'عشاء',
    'مذاكرة',
    'ضيوف',
    'تركيز',
    'فجر',
    'حركة',
    'نشاط',
    'استقبال',
    'حضور',
    'تجهيز',
    'فتح',
    'بدء',
    'استعداد',
    'حضور',
    'تجهيز',
    'حضور',
  ];
  const fromTemps = <double>[
    20,
    21,
    19,
    24,
    20.5,
    20,
    20.5,
    19.5,
    20,
    20.5,
    20,
    20.5,
    20,
    20.5,
    20,
    20.5,
    20,
    20.5,
    20,
  ];
  const toTemps = <double>[
    23,
    22.5,
    22,
    21.5,
    22,
    21.5,
    22,
    21,
    22.5,
    22,
    22,
    22,
    22.5,
    22,
    22,
    22.5,
    22,
    22,
    22,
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

Widget _nineteenCard(
  BuildContext context, {
  required String title,
  required String caption,
  required List<SukoonRoomSceneV56> rooms,
  bool dark = false,
}) {
  final state = sukoonNineteenRoomTransitionV68(rooms: rooms, nowMinute: 510);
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
        SukoonNineteenRoomLiveIslandV68(
          rooms: rooms,
          nowMinute: 510,
          dark: dark,
          onRoomTap: (i) => _snack(
            context,
            '${rooms[i].name}: ${_arDec(state.states[i].currentTemp)}° دلوقتي',
          ),
        ),
        _note(
          'الغرف التسع عشرة ومشاهدها بيانات تجريبية معلنة (محاكاة).',
          dark: dark,
        ),
      ],
    ),
  );
}

/// Merge that learns per room AND slot AND weekday AND
/// season AND weather AND time bucket AND presence AND
/// lighting AND activity AND mood: the host owns one learner,
/// seeded with declared past manual choices — this room leans
/// use-source on a hot Saturday morning in summer (morning
/// bucket, at home, in daylight, while working, calm) but
/// keep-target when that same morning is lit warm, when it
/// rains, on a cold Sunday morning in winter, a clear
/// Saturday evening, the same hot Saturday slot decided in
/// the evening bucket, the same hot Saturday morning decided
/// while away, the same morning while reading instead of
/// working, and the same morning while stressed instead of
/// calm, the same morning at low energy instead of steady,
/// scattered instead of deep focus, loud instead of quiet,
/// while «النوم» leans keep-target on the hot Saturday
/// morning in daylight — to show histories never cross rooms,
/// slots, days, seasons, weather, time buckets, presence,
/// lighting, activity, mood, energy, focus or noise;
/// every manual choice in the
/// sheet teaches that undecuple further, and the card re-reads
/// the hot Saturday morning daylight working calm steady-energy bucket's
/// confidence and Arabic explanation after each applied
/// merge.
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
  late final SukoonMergeLearnerV68 _learner = _seededLearner(widget.roomName);
  int _applied = 0;

  static SukoonMergeLearnerV68 _seededLearner(String room) {
    final learner = SukoonMergeLearnerV68();
    void seed(
      String roomName,
      String label,
      int minute,
      int weekday,
      SukoonSeasonV68 season,
      SukoonWeatherV68 weather,
      SukoonTimeBucketV68 bucket,
      SukoonPresenceV68 presence,
      SukoonLightingV68 lighting,
      SukoonActivityV68 activity,
      SukoonMoodV68 mood,
      SukoonEnergyV68 energy,
      SukoonFocusV68 focus,
      SukoonNoiseV68 noise,
      SukoonHumidityV68 humidity,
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
          activity: activity,
          mood: mood,
          energy: energy,
          focus: focus,
          noise: noise,
          humidity: humidity,
          resolution: resolution,
        );
      }
    }

    const use = SukoonConflictResolutionV56.useSource;
    const keep = SukoonConflictResolutionV56.keepTarget;
    // Hot Saturday summer morning, home, daylight, calm: use.
    seed(
      room,
      'صباحًا',
      420,
      6,
      SukoonSeasonV68.summer,
      SukoonWeatherV68.heat,
      SukoonTimeBucketV68.morning,
      SukoonPresenceV68.home,
      SukoonLightingV68.daylight,
      SukoonActivityV68.work,
      SukoonMoodV68.calm,
      SukoonEnergyV68.steady,
      SukoonFocusV68.deep,
      SukoonNoiseV68.quiet,
      SukoonHumidityV68.saturated,
      use,
      3,
    );
    // Same morning, dry instead of saturated: keep (humidity splits).
    seed(
      room,
      'صباحًا',
      420,
      6,
      SukoonSeasonV68.summer,
      SukoonWeatherV68.heat,
      SukoonTimeBucketV68.morning,
      SukoonPresenceV68.home,
      SukoonLightingV68.daylight,
      SukoonActivityV68.work,
      SukoonMoodV68.calm,
      SukoonEnergyV68.steady,
      SukoonFocusV68.deep,
      SukoonNoiseV68.quiet,
      SukoonHumidityV68.dry,
      keep,
      2,
    );
    // Same morning, stressed instead of calm: keep (mood splits).
    seed(
      room,
      'صباحًا',
      420,
      6,
      SukoonSeasonV68.summer,
      SukoonWeatherV68.heat,
      SukoonTimeBucketV68.morning,
      SukoonPresenceV68.home,
      SukoonLightingV68.daylight,
      SukoonActivityV68.work,
      SukoonMoodV68.stressed,
      SukoonEnergyV68.steady,
      SukoonFocusV68.deep,
      SukoonNoiseV68.quiet,
      SukoonHumidityV68.saturated,
      keep,
      2,
    );
    // Same morning, warm lighting: keep-target (lighting splits).
    seed(
      room,
      'صباحًا',
      420,
      6,
      SukoonSeasonV68.summer,
      SukoonWeatherV68.heat,
      SukoonTimeBucketV68.morning,
      SukoonPresenceV68.home,
      SukoonLightingV68.warm,
      SukoonActivityV68.work,
      SukoonMoodV68.calm,
      SukoonEnergyV68.steady,
      SukoonFocusV68.deep,
      SukoonNoiseV68.quiet,
      SukoonHumidityV68.saturated,
      keep,
      2,
    );
    // Cold Sunday winter morning, home, dim: keep-target.
    seed(
      room,
      'صباحًا',
      420,
      7,
      SukoonSeasonV68.winter,
      SukoonWeatherV68.cold,
      SukoonTimeBucketV68.morning,
      SukoonPresenceV68.home,
      SukoonLightingV68.dim,
      SukoonActivityV68.work,
      SukoonMoodV68.calm,
      SukoonEnergyV68.steady,
      SukoonFocusV68.deep,
      SukoonNoiseV68.quiet,
      SukoonHumidityV68.saturated,
      keep,
      3,
    );
    // Clear Saturday summer evening, home, warm: keep-target.
    seed(
      room,
      'مساءً',
      1140,
      6,
      SukoonSeasonV68.summer,
      SukoonWeatherV68.clear,
      SukoonTimeBucketV68.evening,
      SukoonPresenceV68.home,
      SukoonLightingV68.warm,
      SukoonActivityV68.work,
      SukoonMoodV68.calm,
      SukoonEnergyV68.steady,
      SukoonFocusV68.deep,
      SukoonNoiseV68.quiet,
      SukoonHumidityV68.saturated,
      keep,
      2,
    );
    // Other room, same hot Saturday daylight: keep-target.
    seed(
      'النوم',
      'صباحًا',
      420,
      6,
      SukoonSeasonV68.summer,
      SukoonWeatherV68.heat,
      SukoonTimeBucketV68.morning,
      SukoonPresenceV68.home,
      SukoonLightingV68.daylight,
      SukoonActivityV68.work,
      SukoonMoodV68.calm,
      SukoonEnergyV68.steady,
      SukoonFocusV68.deep,
      SukoonNoiseV68.quiet,
      SukoonHumidityV68.saturated,
      keep,
      2,
    );
    // Same morning in rain, daylight: keep-target.
    seed(
      room,
      'صباحًا',
      420,
      6,
      SukoonSeasonV68.summer,
      SukoonWeatherV68.rain,
      SukoonTimeBucketV68.morning,
      SukoonPresenceV68.home,
      SukoonLightingV68.daylight,
      SukoonActivityV68.work,
      SukoonMoodV68.calm,
      SukoonEnergyV68.steady,
      SukoonFocusV68.deep,
      SukoonNoiseV68.quiet,
      SukoonHumidityV68.saturated,
      keep,
      2,
    );
    // Same slot decided in the evening bucket, daylight.
    seed(
      room,
      'صباحًا',
      420,
      6,
      SukoonSeasonV68.summer,
      SukoonWeatherV68.heat,
      SukoonTimeBucketV68.evening,
      SukoonPresenceV68.home,
      SukoonLightingV68.daylight,
      SukoonActivityV68.work,
      SukoonMoodV68.calm,
      SukoonEnergyV68.steady,
      SukoonFocusV68.deep,
      SukoonNoiseV68.quiet,
      SukoonHumidityV68.saturated,
      keep,
      2,
    );
    // Same morning while away, daylight: keep-target.
    seed(
      room,
      'صباحًا',
      420,
      6,
      SukoonSeasonV68.summer,
      SukoonWeatherV68.heat,
      SukoonTimeBucketV68.morning,
      SukoonPresenceV68.away,
      SukoonLightingV68.daylight,
      SukoonActivityV68.work,
      SukoonMoodV68.calm,
      SukoonEnergyV68.steady,
      SukoonFocusV68.deep,
      SukoonNoiseV68.quiet,
      SukoonHumidityV68.saturated,
      keep,
      2,
    );
    // Same morning, reading instead of working: keep-target.
    seed(
      room,
      'صباحًا',
      420,
      6,
      SukoonSeasonV68.summer,
      SukoonWeatherV68.heat,
      SukoonTimeBucketV68.morning,
      SukoonPresenceV68.home,
      SukoonLightingV68.daylight,
      SukoonActivityV68.reading,
      SukoonMoodV68.calm,
      SukoonEnergyV68.steady,
      SukoonFocusV68.deep,
      SukoonNoiseV68.quiet,
      SukoonHumidityV68.saturated,
      keep,
      2,
    );
    // Same morning at low energy instead of steady: keep (energy splits).
    seed(
      room,
      'صباحًا',
      420,
      6,
      SukoonSeasonV68.summer,
      SukoonWeatherV68.heat,
      SukoonTimeBucketV68.morning,
      SukoonPresenceV68.home,
      SukoonLightingV68.daylight,
      SukoonActivityV68.work,
      SukoonMoodV68.calm,
      SukoonEnergyV68.low,
      SukoonFocusV68.deep,
      SukoonNoiseV68.quiet,
      SukoonHumidityV68.saturated,
      keep,
      2,
    );
    // Same morning, scattered instead of deep focus: keep (focus splits).
    seed(
      room,
      'صباحًا',
      420,
      6,
      SukoonSeasonV68.summer,
      SukoonWeatherV68.heat,
      SukoonTimeBucketV68.morning,
      SukoonPresenceV68.home,
      SukoonLightingV68.daylight,
      SukoonActivityV68.work,
      SukoonMoodV68.calm,
      SukoonEnergyV68.steady,
      SukoonFocusV68.scattered,
      SukoonNoiseV68.quiet,
      SukoonHumidityV68.saturated,
      keep,
      2,
    );
    // Same morning, loud instead of quiet: keep (noise splits).
    seed(
      room,
      'صباحًا',
      420,
      6,
      SukoonSeasonV68.summer,
      SukoonWeatherV68.heat,
      SukoonTimeBucketV68.morning,
      SukoonPresenceV68.home,
      SukoonLightingV68.daylight,
      SukoonActivityV68.work,
      SukoonMoodV68.calm,
      SukoonEnergyV68.steady,
      SukoonFocusV68.deep,
      SukoonNoiseV68.loud,
      SukoonHumidityV68.saturated,
      keep,
      2,
    );
    return learner;
  }

  int _confidence(
    String roomName,
    String label,
    int minute,
    int weekday,
    SukoonSeasonV68 season,
    SukoonWeatherV68 weather,
    SukoonTimeBucketV68 bucket,
    SukoonPresenceV68 presence,
    SukoonLightingV68 lighting,
    SukoonActivityV68 activity,
    SukoonMoodV68 mood,
    SukoonEnergyV68 energy,
    SukoonFocusV68 focus,
    SukoonNoiseV68 noise,
    SukoonHumidityV68 humidity,
  ) => _learner
      .confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
        roomName,
        label,
        minute,
        weekday,
        season,
        weather,
        bucket,
        presence,
        lighting,
        activity,
        mood,
        energy,
        focus,
        noise,
        humidity,
      );

  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(widget.dark);
    final room = widget.roomName;
    int conf({
      String? roomName,
      String label = 'صباحًا',
      int minute = 420,
      int weekday = 6,
      SukoonSeasonV68 season = SukoonSeasonV68.summer,
      SukoonWeatherV68 weather = SukoonWeatherV68.heat,
      SukoonTimeBucketV68 bucket = SukoonTimeBucketV68.morning,
      SukoonPresenceV68 presence = SukoonPresenceV68.home,
      SukoonLightingV68 lighting = SukoonLightingV68.daylight,
      SukoonActivityV68 activity = SukoonActivityV68.work,
      SukoonMoodV68 mood = SukoonMoodV68.calm,
      SukoonEnergyV68 energy = SukoonEnergyV68.steady,
      SukoonFocusV68 focus = SukoonFocusV68.deep,
      SukoonNoiseV68 noise = SukoonNoiseV68.quiet,
      SukoonHumidityV68 humidity = SukoonHumidityV68.saturated,
    }) => _confidence(
      roomName ?? room,
      label,
      minute,
      weekday,
      season,
      weather,
      bucket,
      presence,
      lighting,
      activity,
      mood,
      energy,
      focus,
      noise,
      humidity,
    );
    return _card(
      dark: widget.dark,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _valueHead(
            widget.title,
            '${_ar(conf())}‰',
            'ثقة دمج «$room» صباح السبت في الصيف والحر وفترة الصباح '
                'وأنت في البيت وإضاءة النهار وأنت شغال وهادي وطاقتك مستقرة وتركيزك عميق والدنيا هادية والرطوبة مشبعة وحدها من اختياراتك فيها — '
                'اتطبّق ${_ar(_applied)} مرة من الشاشة دي، ونفس الصباح '
                'وأنت متوتر بدل هادي ثقته '
                '${_ar(conf(mood: SukoonMoodV68.stressed))}‰ '
                'في الاتجاه التاني، وبطاقة منخفضة بدل مستقرة '
                '${_ar(conf(energy: SukoonEnergyV68.low))}‰ '
                'في الاتجاه التاني، وبتركيز مشتّت بدل عميق '
                '${_ar(conf(focus: SukoonFocusV68.scattered))}‰ '
                'في الاتجاه التاني، وبضوضاء عالية بدل الهدوء '
                '${_ar(conf(noise: SukoonNoiseV68.loud))}‰ '
                'في الاتجاه التاني، وبرطوبة جافة بدل المشبعة '
                '${_ar(conf(humidity: SukoonHumidityV68.dry))}‰ '
                'في الاتجاه التاني، وبإضاءة دافئة '
                '${_ar(conf(lighting: SukoonLightingV68.warm))}‰ '
                'في الاتجاه التاني، ولو مطر '
                '${_ar(conf(weather: SukoonWeatherV68.rain))}‰، '
                'وصباح الأحد في الشتاء والبرد وإضاءة خافتة '
                '${_ar(conf(weekday: 7, season: SukoonSeasonV68.winter, weather: SukoonWeatherV68.cold, lighting: SukoonLightingV68.dim))}‰، '
                'ومساء السبت الصافي بإضاءة دافئة '
                '${_ar(conf(label: 'مساءً', minute: 1140, weather: SukoonWeatherV68.clear, bucket: SukoonTimeBucketV68.evening, lighting: SukoonLightingV68.warm))}‰، '
                'و«النوم» صباح السبت في الحر وإضاءة النهار '
                '${_ar(conf(roomName: 'النوم'))}‰، '
                'ونفس الخانة لو اتقررت في فترة المساء '
                '${_ar(conf(bucket: SukoonTimeBucketV68.evening))}‰ في الاتجاه التاني، '
                'ونفس الصباح وأنت برّه البيت '
                '${_ar(conf(presence: SukoonPresenceV68.away))}‰ في الاتجاه التاني، '
                'ونفس الصباح وأنت بتقرأ بدل الشغل '
                '${_ar(conf(activity: SukoonActivityV68.reading))}‰ في الاتجاه التاني',
            dark: widget.dark,
          ),
          const SizedBox(height: 8),
          Text(
            _learner
                .explanationArForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidity(
                  room,
                  'صباحًا',
                  420,
                  6,
                  SukoonSeasonV68.summer,
                  SukoonWeatherV68.heat,
                  SukoonTimeBucketV68.morning,
                  SukoonPresenceV68.home,
                  SukoonLightingV68.daylight,
                  SukoonActivityV68.work,
                  SukoonMoodV68.calm,
                  SukoonEnergyV68.steady,
                  SukoonFocusV68.deep,
                  SukoonNoiseV68.quiet,
                  SukoonHumidityV68.saturated,
                ),
            style: SukoonTypeScaleV26.body(palette.ink),
          ),
          const SizedBox(height: 12),
          SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyFocusNoiseHumidityV68(
            target: _targetSlots,
            source: _sourceSlots,
            learner: _learner,
            roomName: room,
            weekday: 6,
            season: SukoonSeasonV68.summer,
            weather: SukoonWeatherV68.heat,
            timeBucket: SukoonTimeBucketV68.morning,
            presence: SukoonPresenceV68.home,
            lighting: SukoonLightingV68.daylight,
            activity: SukoonActivityV68.work,
            mood: SukoonMoodV68.calm,
            energy: SukoonEnergyV68.steady,
            focus: SukoonFocusV68.deep,
            noise: SukoonNoiseV68.quiet,
            humidity: SukoonHumidityV68.saturated,
            dark: widget.dark,
            onApply: (_) {
              setState(() => _applied++);
              _snack(
                context,
                'اتطبّق الدمج — والاختيار اليدوي علّم الغرفة وخانتها ويومها وموسمها وطقسها وفترة وقتها وحضورها وإضاءتها ونشاطها ومزاجها وطاقتها وتركيزها وضوضائها ورطوبتها',
              );
            },
          ),
          _note(
            'الاختيارات المزروعة في المتعلّم بيانات تجريبية معلنة '
            '(محاكاة)، وكل غرفة وخانة ويوم وموسم وطقس وفترة وقت '
            'وحضور وإضاءة ونشاط ومزاج وطاقة وتركيز وضوضاء ورطوبة ورطوبة تتعلّم من اختياراتها وحدها.',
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
          'حزمة اتصدّرت — ثمانية عشر ملفًا جواها README وCHANGELOG '
          'وCONTRIBUTING وSECURITY وCODE_OF_CONDUCT وSUPPORT '
          'وGOVERNANCE وFUNDING.yml وCITATION.cff وAUTHORS.md '
          'وNOTICE.md وTHIRD_PARTY.md وROADMAP.md وARCHITECTURE.md وMIGRATION.md بالعربي بيشرحوا ملفاتها وسلوك المشاركة وطريق الدعم '
          'والتمويل والاستشهاد والمؤلفين والإشعارات والمكونات الخارجية وخارطة الطريق وبنية المشروع ودليل الترحيل وحدود البصمة، وبيانها '
          'فيه حجم كل ملف وبصمته للتحقق',
          dark: dark,
        ),
        const SizedBox(height: 12),
        SukoonRangeCompareBundleMigrationV68(
          title: title,
          periods: _periods(),
          min: 0,
          max: 70,
          unit: unit,
          dark: dark,
          onExport: (SukoonExportBundleMigrationV68 bundle) {
            final issues = sukoonVerifyBundleManifestV68(bundle);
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
          'سلامة محتوى، مش توقيع تشفيري، وCITATION.cff وملف '
          'المؤلفين وNOTICE.md وTHIRD_PARTY.md وROADMAP.md وARCHITECTURE.md وMIGRATION.md قوالب بلا DOI ولا أسماء ولا تراخيص ولا تواريخ ولا بنية ولا إصدارات مخترعة.',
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
    return SukoonUndoSwipePreview21V68(
      entries: _entries,
      dark: widget.dark,
      onUndoSteps: (s) => _apply(undo: true, steps: s),
      onRedoSteps: (s) => _apply(undo: false, steps: s),
    );
  }
}

// --- hub ---

class V68HubScreen extends StatelessWidget {
  const V68HubScreen({super.key, required this.onOpenV67});
  final VoidCallback onOpenV67;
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
                  'الجيل التاسع والعشرون — تسع عشرة غرفة في جزيرة',
                  style: SukoonTypeScaleV26.display(palette.ink),
                ),
                const SizedBox(height: 8),
                Text(
                  'حزمة ثمانية عشر ملفًا تشرح نفسها وبنيتها وترحيلها، دمج '
                  'يتعلّم لكل غرفة وخانة ويوم وموسم وطقس وفترة وقت '
                  'وحضور وإضاءة ونشاط ومزاج وطاقة وتركيز وضوضاء ورطوبة، وتراجع واحد وعشرين مرحلة '
                  'بعدّاد ونقاط مصغّرة.',
                  style: SukoonTypeScaleV26.body(palette.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text('٦٨', style: SukoonTypeScaleV26.display(palette.accent)),
        ],
      ),
      _section('جزيرة التسع عشرة غرفة — صفين ١٠+٩'),
      _nineteenCard(
        context,
        title: 'البيت كله بيتحرك',
        caption: 'تسع عشرة انتقالة في جزيرة سوداء واحدة',
        rooms: _rooms(const [
          'المعيشة',
          'المكتب',
          'النوم',
          'المطبخ',
          'الأطفال',
          'الضيوف',
          'التوصيل',
          'الشرفة',
          'المدخل',
          'السطح',
          'المكتبة',
          'الحديقة',
          'الغسيل',
          'الدراسة',
          'المجلس',
          'الملحق',
          'الجناح',
          'الورشة',
          'المجلس',
        ]),
      ),
      _section(
        'دمج يتعلّم لكل غرفة وخانة ويوم وموسم وطقس وفترة وقت وحضور وإضاءة ونشاط ومزاج وطاقة وتركيز وضوضاء ورطوبة',
      ),
      const _MergeLearnHost(
        title: 'كل غرفة وخانة ويوم وموسم وطقس وفترة وحضور وإضاءة ونشاط ومزاج وطاقة وتركيز وضوضاء ورطوبة تتعلّم لوحدها',
        roomName: 'المعيشة',
      ),
      _section('تراجع واحد وعشرين مرحلة بعدّاد ونقاط'),
      _card(
        const _UndoDemo(
          labels: [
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
            'تعديل الإعدادات',
            'مراجعة اليوم',
            'حفظ النسخة',
            'تأكيد الغد',
            'ترتيب الغد',
            'مراجعة الغد',
            'تجهيز الغد',
            'تحضير الغد',
            'إغلاق اليوم',
          ],
        ),
      ),
      _section('مراكز معاد تركيبها بالكنترولز'),
      _navRow(
        context,
        '٠١',
        'ورشة سيارات',
        '١٩ قسمًا',
        'جزيرة وحزمة ترحيل وتراجع',
        const V68AutoWorkshopScreen(),
      ),
      _navRow(
        context,
        '٠٢',
        'محل أسماك',
        'لكل رطوبة',
        'دمج مواعيد بثقة لكل غرفة وخانة ويوم وموسم وطقس وفترة وحضور وإضاءة ونشاط ومزاج وطاقة وتركيز وضوضاء ورطوبة',
        const V68FishShopScreen(),
      ),
      _navRow(
        context,
        '٠٣',
        'مسبح ليلي',
        'MIGRATION.md',
        'حزمة تشرح ترحيلها بالليل',
        const V68PoolNightDarkScreen(),
        dark: true,
      ),
      _navRow(
        context,
        '٠٤',
        'كل عناصر الجيل التاسع والعشرين',
        '٤ عناصر',
        'فاتح وداكن وسحب واحد وعشرين مرحلة',
        const V68Gen29Screen(),
      ),
      _navRow(
        context,
        '٠٥',
        'معاينة تراجع ٢١ مرحلة',
        '٢١/٢١',
        'اسحب الجزيرة لآخر عتبة والعدّاد يسمّي المرحلة',
        const V68Undo21Screen(),
      ),
      InkWell(
        onTap: onOpenV67,
        child: const SukoonSpecimenRow(
          index: '٦٨',
          label: 'مركز v67 — الجيل الثامن والعشرون',
          value: '١٨ غرفة',
          note: 'الأرشيف كله من هناك',
        ),
      ),
      _note(
        'بيانات الشاشة تجريبية معلنة (محاكاة)، والأعداد مشتقة '
        'منها. التصدير من شاشات الورشة والمسبح',
      ),
    ]);
  }
}

class V68AutoWorkshopScreen extends StatelessWidget {
  const V68AutoWorkshopScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return _page([
      // Varied header: value-led, the section count carries it.
      _valueHead(
        'ورشة سيارات على مهلك',
        '١٩',
        'قسمًا بيتجهز، وطلبات الورشة تتصدّر بحزمة ثمانية عشر '
            'ملفًا تشرح نفسها وترحيلها وحدود بصمتها.',
      ),
      _section('أقسام بتتجهز'),
      _nineteenCard(
        context,
        title: 'تسعة عشر قسمًا قريبًا',
        caption: 'حالتها بتتغير دلوقتي',
        rooms: _rooms(const [
          'المحرك',
          'الفرامل',
          'الإطارات',
          'البطارية',
          'الكهرباء',
          'التكييف',
          'العفشة',
          'الجير',
          'الدهان',
          'السمكرة',
          'الزجاج',
          'المساعدين',
          'العادم',
          'الوقود',
          'الزيوت',
          'الفلاتر',
          'الفحص',
          'الاستلام',
          'التسليم',
        ]),
      ),
      _section('مقارنة طلبات الأسابيع'),
      const _BundleHost(title: 'طلبات ورشة لكل أسبوع', unit: 'طلب'),
      _section('خطوات الورشة — تراجع واحد وعشرين مرحلة'),
      _card(
        const _UndoDemo(
          labels: [
            'تهيئة اليوم',
            'فتح الورشة',
            'تثبيت طلب',
            'فحص المحرك',
            'تغيير الزيت',
            'إعادة تسمية',
            'مشاركة معاينة',
            'جدولة صيانة',
            'تمييز كعاجل',
            'تصدير الحزمة',
            'دمج الطلبات',
            'حفظ النسخة',
            'تعديل الطلب',
            'مراجعة القائمة',
            'تأكيد الاستلام',
            'تسليم السيارة',
            'ترتيب العدة',
            'مراجعة الغد',
            'تجهيز الرافعة',
            'تحضير الغد',
            'إغلاق اليوم',
          ],
        ),
      ),
    ]);
  }
}

class V68FishShopScreen extends StatelessWidget {
  const V68FishShopScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(false);
    return _page([
      // Varied header: eyebrow-first, then a short display line.
      _section('محل أسماك — طازة وهدوء'),
      Text(
        'كل رطوبة ولها موعدها',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      const SizedBox(height: 8),
      Text(
        'مواعيد المحل تندمج بثقة لكل غرفة وخانة ويوم وموسم '
        'وطقس وفترة وقت وحضور وإضاءة ونشاط ومزاج وطاقة وتركيز وضوضاء ورطوبة، وكل اختيار '
        'يدوي درس لمستوى الرطوبة ده بس — المشبعة مش الجافة.',
        style: SukoonTypeScaleV26.body(palette.muted),
      ),
      _section('أقسام بتتجهز'),
      _nineteenCard(
        context,
        title: 'تسعة عشر قسمًا',
        caption: 'انتقالاتها شغالة دلوقتي',
        rooms: _rooms(const [
          'البلطي',
          'البوري',
          'الدنيس',
          'القاروص',
          'الجمبري',
          'الكابوريا',
          'السبيط',
          'السردين',
          'الماكريل',
          'التونة',
          'السلمون',
          'الفيليه',
          'المحار',
          'الاستاكوزا',
          'الثلج',
          'التغليف',
          'التوصيل',
          'المخزن',
          'الطلبات',
        ]),
      ),
      _section('دمج مواعيد المحل'),
      const _MergeLearnHost(
        title: 'جدولان يندمجوا — وكل رطوبة تتعلّم',
        roomName: 'قسم البلطي',
      ),
      _section('مقارنة طلبات الأسابيع'),
      const _BundleHost(title: 'طلبات أسماك لكل أسبوع', unit: 'طلب'),
    ]);
  }
}

class V68PoolNightDarkScreen extends StatelessWidget {
  const V68PoolNightDarkScreen({super.key});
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
              'مسبح ليلي، بهدوء',
              style: SukoonTypeScaleV26.display(palette.ink),
            ),
            const SizedBox(height: 8),
            Text(
              'تسعة عشر ركنًا بيتبدل وحزم تشرح ترحيلها وتراجع — '
              'من غير زحمة.',
              style: SukoonTypeScaleV26.body(palette.muted),
            ),
          ],
        ),
      ),
      _section('أركان المسبح التسعة عشر', dark: true),
      _nineteenCard(
        context,
        title: 'الأركان بتهدى',
        caption: 'انتقالات الليل شغالة',
        rooms: _rooms(const [
          'الضحل',
          'العميق',
          'المنط',
          'السلالم',
          'الدش',
          'غرف الملابس',
          'الكافيه',
          'المظلات',
          'الإضاءة',
          'الفلترة',
          'الكلور',
          'الحرارة',
          'الأمواج',
          'الأطفال',
          'المنقذ',
          'المقاعد',
          'الممرات',
          'البوابة',
          'المخزن',
        ]),
        dark: true,
      ),
      _section('تصدير مقارنة الزيارات', dark: true),
      const _BundleHost(
        title: 'زيارات مسبح لكل أسبوع',
        unit: 'زيارة',
        dark: true,
      ),
      _section('إجراءات المسبح — تراجع واحد وعشرين مرحلة', dark: true),
      _card(
        dark: true,
        const _UndoDemo(
          dark: true,
          labels: [
            'تهيئة المسبح',
            'فتح البوابة',
            'تشغيل الفلترة',
            'قياس الكلور',
            'دمج جدولين',
            'حذف نسخة',
            'مشاركة جدول',
            'جدولة التنظيف',
            'تصدير الحزمة',
            'أرشفة صورة',
            'ترتيب المقاعد',
            'حفظ النسخة',
            'تعديل الموعد',
            'مراجعة القائمة',
            'إطفاء النور',
            'تأكيد الغد',
            'ترتيب المقاعد',
            'مراجعة الغد',
            'تجهيز المناشف',
            'تحضير الغد',
            'إغلاق اليوم',
          ],
        ),
      ),
    ]);
  }
}

class V68Gen29Screen extends StatelessWidget {
  const V68Gen29Screen({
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
        'عناصر الجيل التاسع والعشرين',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      _section('جزيرة التسع عشرة غرفة — صفين ١٠+٩', dark: dark),
      _nineteenCard(
        context,
        title: 'تسع عشرة انتقالة معًا',
        caption: 'جزيرة واحدة سوداء',
        rooms: _rooms(const [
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
          'الغسيل',
          'الدراسة',
          'المجلس',
          'الملحق',
          'الجناح',
          'الورشة',
          'المجلس',
        ]),
        dark: dark,
      ),
      _section(
        'حزمة بـREADME وCHANGELOG وCONTRIBUTING وSECURITY وCODE_OF_CONDUCT وSUPPORT وGOVERNANCE وFUNDING.yml وCITATION.cff وAUTHORS.md وNOTICE.md وTHIRD_PARTY.md وROADMAP.md وARCHITECTURE.md وMIGRATION.md',
        dark: dark,
      ),
      _BundleHost(title: 'مقارنة الفترات', unit: 'قيمة', dark: dark),
      _section(
        'دمج يتعلّم لكل غرفة وخانة ويوم وموسم وطقس وفترة وقت وحضور وإضاءة ونشاط ومزاج وطاقة وتركيز وضوضاء ورطوبة',
        dark: dark,
      ),
      _MergeLearnHost(
        title: 'ثقة كل غرفة وخانة ويوم وموسم وطقس وفترة وحضور وإضاءة ونشاط ومزاج وطاقة وتركيز وضوضاء ورطوبة وشرحها',
        roomName: 'المعيشة',
        dark: dark,
      ),
      _section(
        'تراجع واحد وعشرين مرحلة بعدّاد ونقاط — اسحب الجزيرة',
        dark: dark,
      ),
      _card(
        dark: dark,
        _UndoDemo(
          dark: dark,
          presetUndone: presetUndone,
          labels: const [
            'تهيئة',
            'فتح',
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
            'فتح الغد',
            'ترتيب',
            'مراجعة الغد',
            'تجهيز',
            'تحضير',
            'إغلاق',
          ],
        ),
      ),
      _section(
        dark ? 'الجيل التاسع والعشرون — فاتح' : 'الجيل التاسع والعشرون — داكن',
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
            _nineteenCard(
              context,
              title: dark ? 'تسع عشرة غرفة بالنهار' : 'تسع عشرة غرفة بالليل',
              caption: 'نفس الجزيرة، أرضية تانية',
              rooms: _rooms(const [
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
                'غسيل',
                'دراسة',
                'مجلس',
                'الملحق',
                'الجناح',
                'ورشة',
                'مجلس',
              ]),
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
                  'تجهيز',
                  'فتح الغد',
                  'ترتيب',
                  'مراجعة الغد',
                  'تحضير',
                  'إغلاق الغد',
                  'إغلاق',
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

/// Dedicated twenty-one-stage undo preview: newest action
/// already undone (preset), twenty-one stages still available
/// to preview — drag the island toward the reading end and
/// the counter names each stage up to «٢١/٢١».
class V68Undo21Screen extends StatelessWidget {
  const V68Undo21Screen({super.key, this.dark = false});
  final bool dark;
  @override
  Widget build(BuildContext context) {
    final palette = SukoonV28Palette.of(dark);
    return _page(dark: dark, [
      Text(
        'تراجع واحد وعشرين مرحلة',
        style: SukoonTypeScaleV26.display(palette.ink),
      ),
      const SizedBox(height: 8),
      Text(
        'اسحب الجزيرة لنهاية القراءة: كل عتبة مرحلة، '
        'والعدّاد الظاهر دايمًا يسمّي المرحلة الحالية فوق '
        'واحد وعشرين نقطة بذرة مصغّرة، والإفلات ينفّذ المعاينة '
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
            'تعديل الإعدادات',
            'مراجعة اليوم',
            'حفظ النسخة',
            'تأكيد الغد',
            'ترتيب الغد',
            'مراجعة الغد',
            'تجهيز الغد',
            'تحضير الغد',
            'تثبيت الغد',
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
              'واحد وعشرون عتبة مدمجة',
              '٢١',
              'مرحلة في سحبة واحدة — قبل أول عتبة الإفلات يلغي، '
                  'وبعد آخرها المعاينة تقف عند واحد وعشرين مرحلة '
                  'والعدّاد يسمّي أعمق مرحلة.',
              dark: dark,
            ),
            _note(
              'الإجراءات الاثنان والعشرون بيانات تجريبية معلنة (محاكاة)، '
              'وآخرها متراجع عنه لعرض حالة الإعادة كمان.',
              dark: dark,
            ),
          ],
        ),
      ),
    ]);
  }
}
