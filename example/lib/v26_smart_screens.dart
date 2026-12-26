import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v26 part B flagship screens — explanation learns from
// rejection + what-if timeline, sleep debt with a gentle bedtime
// plan, reply template pack, multi-singer duet room + weekly share
// playlist, multimodal ETA + parallel cooking timers.
// Arabic RTL, frosted matte glass, black island, petal + gold seed,
// no glow. All demo numbers are simulated and labelled as such.

const _ink = Color(0xFF15231A);
const _sage = Color(0xFF3E5C48);
const _muted = Color(0xFF5A6A5C);
const _deep = Color(0xFF122019);
const _cream = Color(0xFFF3EFE3);
const _gold = Color(0xFFC9B26A);

final _now = DateTime(2026, 12, 26, 17);

TextStyle _t(double size, {FontWeight w = FontWeight.w600, Color? c}) =>
    TextStyle(fontSize: size, fontWeight: w, color: c ?? _ink, height: size >= 20 ? 1.3 : 1.8);

Widget _title(String eyebrow, String title, String sub) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Row(
      children: [
        const SukoonGlassSeed(size: 7),
        const SizedBox(width: 8),
        Text(
          eyebrow,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: _sage,
          ),
        ),
      ],
    ),
    const SizedBox(height: 8),
    Text(title, style: _t(27, w: FontWeight.w800)),
    const SizedBox(height: 4),
    Text(
      sub,
      style: _t(14.5, w: FontWeight.w500, c: _muted),
    ),
  ],
);

Widget _page(List<Widget> children) => SafeArea(
  child: ListView(
    padding: const EdgeInsets.fromLTRB(20, 18, 20, 110),
    children: children,
  ),
);

Widget _dark(Widget child) => Container(
  padding: const EdgeInsets.all(16),
  decoration: BoxDecoration(
    color: _deep,
    borderRadius: const BorderRadius.only(
      topRight: Radius.circular(34),
      topLeft: Radius.circular(34),
      bottomLeft: Radius.circular(34),
      bottomRight: Radius.circular(10),
    ),
  ),
  child: child,
);

Widget _note(String text) => Padding(
  padding: const EdgeInsets.only(top: 14),
  child: Text(
    text,
    style: _t(12.5, w: FontWeight.w500, c: _muted),
  ),
);

SukoonRejectionLearner _seededLearner() {
  final learner = SukoonRejectionLearner(clock: () => _now);
  // Simulated history: the user kept rejecting "timing" explanations.
  for (int i = 0; i < 4; i++) {
    learner.recordRejection(
      SukoonExplanationFactor.timing,
      at: _now.subtract(Duration(days: i * 2)),
    );
  }
  learner.recordRejection(
    SukoonExplanationFactor.frequency,
    at: _now.subtract(const Duration(days: 1)),
  );
  for (int i = 0; i < 3; i++) {
    learner.recordAcceptance(
      SukoonExplanationFactor.relevance,
      at: _now.subtract(Duration(days: i)),
    );
  }
  return learner;
}

SukoonWhatIfTimeline _timeline(SukoonRejectionLearner learner) =>
    SukoonWhatIfTimeline(
      hourlyActivity: const <int, double>{
        8: 0.35,
        9: 0.55,
        10: 0.6,
        11: 0.55,
        12: 0.65,
        13: 0.45,
        14: 0.5,
        15: 0.55,
        16: 0.6,
        17: 0.7,
        18: 0.8,
        19: 0.92,
        20: 1,
        21: 0.9,
        22: 0.6,
        23: 0.3,
      },
      relevance: 0.82,
      senderTrust: 0.7,
      quietHours: const <int>{23},
      recentNotificationsAtHour: const <int, int>{17: 2},
      learner: learner,
      now: _now,
    );

/// Explanation learns from rejection + what-if delivery timeline.
class V26WhatIfScreen extends StatefulWidget {
  const V26WhatIfScreen({super.key});

  @override
  State<V26WhatIfScreen> createState() => _V26WhatIfScreenState();
}

class _V26WhatIfScreenState extends State<V26WhatIfScreen> {
  late final SukoonRejectionLearner _learner = _seededLearner();
  int _selectedHour = 17;
  String? _lastAction;

  @override
  Widget build(BuildContext context) {
    final timeline = _timeline(_learner);
    return _page([
      _title(
        'SUKOON UI V26',
        'التفسير بيتعلم من رفضك',
        'كل «مش ده السبب» بتقلل وزن العامل ده بهدوء، ومحاكاة «ماذا لو» '
            'بتوريك أنسب ساعة قبل ما نبعت أي حاجة. أرقام تجريبية.',
      ),
      const SizedBox(height: 18),
      SukoonRejectionLearnerCard(
        learner: _learner,
        now: _now,
        onReject: (factor) => setState(() {
          _learner.recordRejection(factor, at: _now);
          _lastAction =
              'سجلنا رفضك لتفسير «${factor.labelAr}» — وزنه قلّ، '
              'وهنعتمد عليه أقل من دلوقتي.';
        }),
      ),
      const SizedBox(height: 16),
      SukoonWhatIfTimelineView(
        timeline: timeline,
        selectedHour: _selectedHour,
        onSelectHour: (hour) => setState(() => _selectedHour = hour),
      ),
      if (_lastAction != null) _note(_lastAction!),
      _note(
        'التعلم محلي بالكامل وبيتنسى تدريجيًا (نصف عمر 14 يوم) — '
        'مفيش عامل بيتلغي نهائيًا، بيتهدّى بس.',
      ),
    ]);
  }
}

/// Sleep debt with an adaptive, ≤15-min/day bedtime plan.
class V26SleepDebtScreen extends StatelessWidget {
  const V26SleepDebtScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final debt = SukoonSleepDebt(
      nights: [
        SukoonSleepNight(date: DateTime(2026, 12, 20), actualHours: 7),
        SukoonSleepNight(date: DateTime(2026, 12, 21), actualHours: 6),
        SukoonSleepNight(date: DateTime(2026, 12, 22), actualHours: 6.5),
        SukoonSleepNight(date: DateTime(2026, 12, 23), actualHours: 5.5),
        SukoonSleepNight(date: DateTime(2026, 12, 24), actualHours: 6),
        SukoonSleepNight(date: DateTime(2026, 12, 25), actualHours: 7),
        SukoonSleepNight(date: DateTime(2026, 12, 26), actualHours: 6.5),
      ],
      needHours: 8,
      currentBedtimeMinutes: 23 * 60 + 45,
      wakeMinutes: 7 * 60,
    );
    return _page([
      _title(
        'SUKOON UI V26',
        'دين النوم يتعوّض بهدوء',
        'بنحسب الفرق بين نومك الفعلي واحتياجك، والخطة بتقرّب معاد نومك '
            '15 دقيقة بالكتير كل يوم — من غير صدمة. ليالي تجريبية.',
      ),
      const SizedBox(height: 18),
      SukoonSleepDebtCard(sleepDebt: debt),
      _note(
        'الدين مرجّح بالأحدث: ليلة امبارح أهم من ليلة الأسبوع اللي فات، '
        'والنوم الزيادة بيعوّض جزء من الدين القديم.',
      ),
    ]);
  }
}

SukoonDuetRoom _seededRoom() {
  final room = SukoonDuetRoom(titleAr: 'ليلة الخميس');
  room.addSinger(
    const SukoonDuetRoomSinger(
      id: 'layan',
      nameAr: 'ليان',
      part: SukoonDuetPart.lead,
      latencyMs: 42,
    ),
  );
  room.addSinger(
    const SukoonDuetRoomSinger(
      id: 'omar',
      nameAr: 'عمر',
      part: SukoonDuetPart.harmony,
      latencyMs: 185,
    ),
  );
  room.addSinger(
    const SukoonDuetRoomSinger(
      id: 'sara',
      nameAr: 'سارة',
      part: SukoonDuetPart.bass,
      latencyMs: 64,
    ),
  );
  room.addSinger(
    const SukoonDuetRoomSinger(
      id: 'karim',
      nameAr: 'كريم',
      part: SukoonDuetPart.rap,
      latencyMs: 96,
    ),
  );
  // Simulated judged turns.
  room.recordScore('layan', rawScore: 92, timingErrorMs: 18);
  room.recordScore('omar', rawScore: 84, timingErrorMs: 95);
  room.recordScore('sara', rawScore: 88, timingErrorMs: 30);
  room.recordScore('layan', rawScore: 90, timingErrorMs: -12);
  return room;
}

SukoonWeeklySharePlaylist _seededPlaylist() =>
    SukoonWeeklySharePlaylist.buildFromTaste(const <SukoonShareTrack>[
      SukoonShareTrack(
        id: 't1',
        titleAr: 'ليل الحارة',
        artistAr: 'فرقة النور',
        genreAr: 'طربي',
        moodAr: 'هادي',
        plays: 22,
        likes: 6,
        durationMinutes: 4.2,
      ),
      SukoonShareTrack(
        id: 't2',
        titleAr: 'صبح جديد',
        artistAr: 'فرقة النور',
        genreAr: 'طربي',
        moodAr: 'مبهج',
        plays: 17,
        likes: 4,
        durationMinutes: 3.4,
      ),
      SukoonShareTrack(
        id: 't3',
        titleAr: 'نبض المدينة',
        artistAr: 'ريم',
        genreAr: 'بوب',
        moodAr: 'مبهج',
        plays: 19,
        likes: 7,
        durationMinutes: 3.1,
      ),
      SukoonShareTrack(
        id: 't4',
        titleAr: 'قهوة ونسيم',
        artistAr: 'يوسف',
        genreAr: 'جاز',
        moodAr: 'هادي',
        plays: 12,
        likes: 5,
        durationMinutes: 5,
      ),
      SukoonShareTrack(
        id: 't5',
        titleAr: 'طريق البحر',
        artistAr: 'ريم',
        genreAr: 'بوب',
        moodAr: 'هادي',
        plays: 14,
        likes: 3,
        skips: 1,
        durationMinutes: 3.8,
      ),
      SukoonShareTrack(
        id: 't6',
        titleAr: 'أغنية بتتخطى دايمًا',
        artistAr: 'حد تاني',
        genreAr: 'بوب',
        plays: 3,
        skips: 9,
      ),
    ], titleAr: 'أسبوعي الهادي');

/// Multi-singer duet room + weekly share playlist + reply pack.
class V26DuetRoomScreen extends StatefulWidget {
  const V26DuetRoomScreen({super.key});

  @override
  State<V26DuetRoomScreen> createState() => _V26DuetRoomScreenState();
}

class _V26DuetRoomScreenState extends State<V26DuetRoomScreen> {
  late final SukoonDuetRoom _room = _seededRoom();
  String? _sharedText;
  String? _pickedReply;

  @override
  Widget build(BuildContext context) {
    return _page([
      _title(
        'SUKOON UI V26',
        'غرفة دويتو لحد 6 مغنيين',
        'أدوار وأصوات وترتيب عادل، والنقاط معدّلة حسب زمن الاتصال. '
            'النقل الصوتي مسؤولية التطبيق المضيف — دي منطق الغرفة. '
            'أرقام تجريبية.',
      ),
      const SizedBox(height: 18),
      SukoonDuetRoomView(room: _room, currentSingerId: 'omar'),
      const SizedBox(height: 16),
      SukoonWeeklySharePlaylistView(
        playlist: _seededPlaylist(),
        onShareText: (text) => setState(() => _sharedText = text),
      ),
      if (_sharedText != null) ...[
        const SizedBox(height: 14),
        _dark(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'نص المشاركة الجاهز',
                style: _t(13, w: FontWeight.w700, c: _gold),
              ),
              const SizedBox(height: 8),
              Text(_sharedText!, style: _t(13.5, c: _cream)),
            ],
          ),
        ),
      ],
      const SizedBox(height: 16),
      SukoonReplyTemplateChips(
        pack: SukoonReplyTemplatePackV26(),
        contextAr: 'نتقابل بكرة؟ الاجتماع الساعة 8 مساءً',
        name: 'سارة',
        time: 'بكرة 8 مساءً',
        onPick: (text) => setState(() => _pickedReply = text),
      ),
      if (_pickedReply != null)
        _note('اخترت الرد: «$_pickedReply» — عدّله براحتك قبل الإرسال.'),
    ]);
  }
}

/// Live v26: multimodal ETA (island pill + card) and parallel
/// cooking timers with a staggered start plan.
class V26LiveV26Screen extends StatefulWidget {
  const V26LiveV26Screen({super.key});

  @override
  State<V26LiveV26Screen> createState() => _V26LiveV26ScreenState();
}

class _V26LiveV26ScreenState extends State<V26LiveV26Screen> {
  late final SukoonParallelCooking _cooking = SukoonParallelCooking.sample(
    startedAt: _now,
  );

  @override
  Widget build(BuildContext context) {
    final eta = SukoonMultimodalEta.sample(_now);
    final serveAt = DateTime(2026, 12, 26, 20);
    return _page([
      _title(
        'SUKOON UI V26',
        'طريق متعدد ومطبخ متوازي',
        'مشي ومترو وسيارة في حساب واحد بثقة ومخاطرة تبديل، ومؤقتات طبخ '
            'متزامنة بخطة بدء متدرجة من معاد التقديم. أرقام تجريبية.',
      ),
      const SizedBox(height: 18),
      _dark(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'الجزيرة الآن',
              style: _t(13, w: FontWeight.w700, c: _gold),
            ),
            const SizedBox(height: 10),
            SukoonMultimodalEtaPill(eta: eta),
          ],
        ),
      ),
      const SizedBox(height: 16),
      SukoonMultimodalEtaCard(eta: eta),
      const SizedBox(height: 16),
      SukoonParallelCookingView(
        cooking: _cooking,
        now: _now,
        serveAt: serveAt,
        onStartTimer: (id) => setState(() => _cooking.start(id, at: _now)),
      ),
      _note(
        'مفيش خرائط حقيقية هنا: التطبيق المضيف بيغذي الأرجل والأزمنة، '
        'وسكون بيحسب المجموع والثقة والمخاطرة بصراحة.',
      ),
    ]);
  }
}
