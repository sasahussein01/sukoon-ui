// Sukoon UI v30 (part B) demo screens — morning summary learning
// with proposed channel rules, duet recording alignment visual,
// silent audience room.
// Calm identity: solid surfaces, one sage accent, gold seed only,
// Arabic body line-height 1.8, no letter-spacing on Arabic.
// Demo is a catalog; the library is the product.
//
// NOTE for integration: v30 imports point at src/ directly until
// the v30 barrel export lands in lib/sukoon_ui.dart; after that
// these can collapse into `import 'package:sukoon_ui/sukoon_ui.dart';`.
import 'package:sukoon_ui/sukoon_ui.dart';

Widget _page(List<Widget> children) => SafeArea(
  child: ListView(
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
    children: children,
  ),
);

void _push(BuildContext context, String title, Widget screen) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (BuildContext context) => Scaffold(
        extendBody: true,
        appBar: _DemoBar(title: title),
        body: screen,
      ),
    ),
  );
}

/// Calm back bar (same ledger voice as the v29 demo).
class _DemoBar extends StatelessWidget implements PreferredSizeWidget {
  const _DemoBar({required this.title});
  final String title;

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: <Widget>[
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context).pop(),
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'رجوع',
                  style: TextStyle(
                    fontFamilyFallback: <String>[
                      'packages/sukoon_ui/SukoonArabic',
                      'SukoonArabic',
                    ],
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    height: 1.8,
                    color: Color(0xFF3E5C48),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontFamilyFallback: <String>[
                    'packages/sukoon_ui/SukoonArabic',
                    'SukoonArabic',
                  ],
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  height: 1.35,
                  color: Color(0xFF15231A),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const TextStyle _demoBody = TextStyle(
  fontFamilyFallback: <String>[
    'packages/sukoon_ui/SukoonArabic',
    'SukoonArabic',
  ],
  fontSize: 14.5,
  height: 1.8,
  color: Color(0xFF5A6A5C),
);

const TextStyle _demoTitle = TextStyle(
  fontFamilyFallback: <String>[
    'packages/sukoon_ui/SukoonArabic',
    'SukoonArabic',
  ],
  fontSize: 26,
  fontWeight: FontWeight.w800,
  height: 1.35,
  color: Color(0xFF15231A),
);

const TextStyle _demoAction = TextStyle(
  fontFamilyFallback: <String>[
    'packages/sukoon_ui/SukoonArabic',
    'SukoonArabic',
  ],
  fontSize: 14,
  fontWeight: FontWeight.w800,
  height: 1.8,
  color: Color(0xFF3E5C48),
);

Widget _action(String labelAr, VoidCallback onTap) => GestureDetector(
  behavior: HitTestBehavior.opaque,
  onTap: onTap,
  child: Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Text(labelAr, style: _demoAction),
  ),
);

/// v30 smart hub: three ledger entries, each opening its demo.
class SukoonV30SmartHubScreen extends StatelessWidget {
  const SukoonV30SmartHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<(String, String, Widget)> entries = <(String, String, Widget)>[
      (
        'ملخص الصبح بيتعلم منك',
        'اللي بتفتحه واللي بتسيبه بيقترح قواعد للقنوات، وانت توافق أو تتراجع',
        const SukoonV30MorningLearningScreen(),
      ),
      (
        'تسجيلين دويتو على بعض',
        'فرق البداية والانجراف بيتحسبوا بثبات، والتصحيح باين قدامك',
        const SukoonV30AlignmentScreen(),
      ),
      (
        'أوضة مستمعين صامتين',
        'استماع بس، وتصفيق وبذور بحد هادي، والمضيف هو اللي يتحكم',
        const SukoonV30AudienceScreen(),
      ),
    ];
    return _page(<Widget>[
      const Text('سكون ٣٠ — الصبح بيتعلم، والتسجيل بيتحاذى', style: _demoTitle),
      const SizedBox(height: 8),
      const Text(
        'ملخص الصبح اللي v29 عمله بقى بيتعلم من فتحك وتجاهلك وبيقترح '
        'قواعد قنوات بشرح وثقة، وتسجيل الدويتو المحلي بيتحاذى من '
        'بدايات النغمات من غير سيرفر، والمستمعين بقى ليهم أوضة '
        'صامتة بتسمع وتصفق على مهلها.',
        style: _demoBody,
      ),
      const SizedBox(height: 16),
      for (int i = 0; i < entries.length; i++)
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _push(context, entries[i].$1, entries[i].$3),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              border: i == entries.length - 1
                  ? null
                  : const Border(bottom: BorderSide(color: Color(0xFFD8D2BE))),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SizedBox(
                  width: 36,
                  child: Text(
                    '0${i + 1}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFFC9A86A),
                      height: 1.8,
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        entries[i].$1,
                        style: _demoBody.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF15231A),
                        ),
                      ),
                      Text(entries[i].$2, style: _demoBody),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
    ]);
  }
}

// 1. Morning learning ---------------------------------------------------------

/// Seeded history: promo ignored most mornings, family opened
/// nearly always. Proposals appear; apply/undo/dismiss are live,
/// and the urgent row proves urgent is never blocked.
class SukoonV30MorningLearningScreen extends StatefulWidget {
  const SukoonV30MorningLearningScreen({super.key});
  @override
  State<SukoonV30MorningLearningScreen> createState() =>
      _SukoonV30MorningLearningScreenState();
}

class _SukoonV30MorningLearningScreenState
    extends State<SukoonV30MorningLearningScreen> {
  static final DateTime _morning = DateTime(2026, 12, 26, 7, 30);
  final SukoonMorningLearningEngine _engine = SukoonMorningLearningEngine(
    clock: () => _morning,
  );
  String _noteAr = 'دي قواعد مقترحة بس — مفيش حاجة اتطبقت من غيرك.';

  @override
  void initState() {
    super.initState();
    // Two weeks of mornings: promo opened once, ignored nine
    // times; family opened eight, ignored once.
    for (int d = 1; d <= 10; d++) {
      _engine.recordOutcome(
        appId: 'shop',
        channelId: 'promo',
        channelLabelAr: 'عروض المتجر',
        outcome: d == 3
            ? SukoonMorningOutcome.opened
            : SukoonMorningOutcome.ignored,
        at: _morning.subtract(Duration(days: d)),
      );
    }
    for (int d = 1; d <= 9; d++) {
      _engine.recordOutcome(
        appId: 'chat',
        channelId: 'family',
        channelLabelAr: 'العيلة',
        outcome: d == 5
            ? SukoonMorningOutcome.ignored
            : SukoonMorningOutcome.opened,
        at: _morning.subtract(Duration(days: d)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<SukoonChannelRuleProposal> proposals = _engine.proposals(
      at: _morning,
    );
    final SukoonChannelRuleDecision urgent = _engine.decide(
      appId: 'shop',
      channelId: 'promo',
      urgency: SukoonNotificationUrgency.urgent,
    );
    return _page(<Widget>[
      const Text('ملخص الصبح بيتعلم منك', style: _demoTitle),
      const SizedBox(height: 8),
      Text(_noteAr, style: _demoBody),
      const SizedBox(height: 16),
      if (proposals.isEmpty)
        const Text(
          'مفيش اقتراحات دلوقتي — يا إما طبقتها، يا إما السلوك لسه مش واضح.',
          style: _demoBody,
        ),
      for (final SukoonChannelRuleProposal proposal in proposals) ...<Widget>[
        SukoonChannelRuleProposalCard(
          proposal: proposal,
          onApply: () => setState(() {
            _engine.applyProposal(proposal, at: _morning);
            _noteAr =
                'اتطبقت قاعدة «${proposal.channelLabelAr}»: '
                '${proposal.kind.labelAr}. تقدر تتراجع تحت.';
          }),
          onDismiss: () => setState(() {
            _engine.dismissProposal(proposal);
            _noteAr =
                'تمام، مش هنقترح «${proposal.channelLabelAr}» تاني '
                'غير لو اتكرر نفس السلوك أكتر.';
          }),
        ),
        const SizedBox(height: 16),
      ],
      if (_engine.appliedRules.isNotEmpty) ...<Widget>[
        const Text(
          'القواعد اللي شغالة',
          style: TextStyle(
            fontFamilyFallback: <String>[
              'packages/sukoon_ui/SukoonArabic',
              'SukoonArabic',
            ],
            fontSize: 17,
            fontWeight: FontWeight.w800,
            height: 1.35,
            color: Color(0xFF15231A),
          ),
        ),
        for (final SukoonAppliedChannelRule rule in _engine.appliedRules)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(
              '«${rule.channelLabelAr}»: ${rule.kind.labelAr} — '
              '${rule.kind.detailAr}',
              style: _demoBody,
            ),
          ),
        if (_engine.canUndo)
          _action(
            'تراجع عن آخر قاعدة',
            () => setState(() {
              _engine.undoLastApply();
              _noteAr = 'رجعنا للي قبلها.';
            }),
          ),
        const SizedBox(height: 8),
      ],
      Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xFFD8D2BE))),
        ),
        child: Text(
          'العاجل برّه القواعد: ${urgent.explanationAr}',
          style: _demoBody,
        ),
      ),
    ]);
  }
}

// 2. Duet alignment -----------------------------------------------------------

/// Synthetic takes: the guest starts late and drifts. Preset
/// offsets recompute the fit; the timeline shows raw vs corrected.
class SukoonV30AlignmentScreen extends StatefulWidget {
  const SukoonV30AlignmentScreen({super.key});
  @override
  State<SukoonV30AlignmentScreen> createState() =>
      _SukoonV30AlignmentScreenState();
}

class _SukoonV30AlignmentScreenState extends State<SukoonV30AlignmentScreen> {
  double _offsetMs = 320;
  double _driftPpm = 1500;

  SukoonDuetAlignment get _alignment {
    final List<double> reference = <double>[
      for (int i = 0; i < 24; i++) i * 500.0,
    ];
    // Deterministic small jitter + one wrong tap, so the robust
    // fit has something honest to shrug off.
    final List<double> guest = <double>[
      for (int i = 0; i < reference.length; i++)
        _offsetMs +
            reference[i] * (1 + _driftPpm / 1000000) +
            ((i * 37) % 11 - 5) * 2.0 +
            (i == 17 ? 260 : 0),
    ];
    return const SukoonDuetAligner().align(
      referenceOnsetsMs: reference,
      guestOnsetsMs: guest,
    );
  }

  @override
  Widget build(BuildContext context) {
    final SukoonDuetAlignment alignment = _alignment;
    return _page(<Widget>[
      const Text('تسجيلين دويتو على بعض', style: _demoTitle),
      const SizedBox(height: 8),
      const Text(
        'التسجيل التاني بادئ متأخر وبينجرف على مهله، وفي بداية واحدة '
        'غلط. جرّب تغيّر الفرق وشوف التصحيح بيظبط الخطين إزاي.',
        style: _demoBody,
      ),
      const SizedBox(height: 16),
      SukoonDuetAlignmentCard(alignment: alignment),
      const SizedBox(height: 16),
      Wrap(
        spacing: 20,
        children: <Widget>[
          _action(
            'فرق بسيط',
            () => setState(() {
              _offsetMs = 60;
              _driftPpm = 300;
            }),
          ),
          _action(
            'فرق واضح وانجراف',
            () => setState(() {
              _offsetMs = 320;
              _driftPpm = 1500;
            }),
          ),
          _action(
            'سابق وانجراف عكسي',
            () => setState(() {
              _offsetMs = -210;
              _driftPpm = -1200;
            }),
          ),
        ],
      ),
      const SizedBox(height: 8),
      Text(
        'الخط اللي تحت بعد التصحيح هو اللي هيتخلط فعليًا — '
        'الجدول المصحح بيتصدر JSON للمكسر بتاع التطبيق المضيف.',
        style: _demoBody,
      ),
    ]);
  }
}

// 3. Audience room ------------------------------------------------------------

/// A live room with a few listeners. Applause/seed are live and
/// rate-limited (tap fast to meet the limit), joining fills seats,
/// and the host pause/end controls are wired.
class SukoonV30AudienceScreen extends StatefulWidget {
  const SukoonV30AudienceScreen({super.key});
  @override
  State<SukoonV30AudienceScreen> createState() =>
      _SukoonV30AudienceScreenState();
}

class _SukoonV30AudienceScreenState extends State<SukoonV30AudienceScreen> {
  static final DateTime _start = DateTime(2026, 12, 26, 21);
  late final SukoonAudienceRoom _room;
  int _joined = 0;
  String _noteAr = 'انت مستمع صامت هنا — صفق أو ابعت بذرة، وبس.';

  @override
  void initState() {
    super.initState();
    _room = SukoonAudienceRoom(
      hostId: 'host',
      hostNameAr: 'سارة وليلى',
      capacity: 6,
      clock: () => _start,
    );
    _room.start(actorId: 'host');
    for (final String name in <String>['منى', 'كريم', 'هبة']) {
      _room.join(memberId: name, nameAr: name, at: _start);
    }
    _room.join(memberId: 'me', nameAr: 'انت', at: _start);
  }

  void _react(SukoonAudienceReactionKind kind) {
    final SukoonAudienceReactionResult result = _room.react(
      memberId: 'me',
      kind: kind,
      at: DateTime.now(),
    );
    setState(() => _noteAr = result.reasonAr);
  }

  @override
  Widget build(BuildContext context) {
    return _page(<Widget>[
      const Text('أوضة مستمعين صامتين', style: _demoTitle),
      const SizedBox(height: 8),
      Text(_noteAr, style: _demoBody),
      const SizedBox(height: 16),
      SukoonAudienceRoomCard(
        room: _room,
        onApplause: () => _react(SukoonAudienceReactionKind.applause),
        onSeed: () => _react(SukoonAudienceReactionKind.seed),
      ),
      const SizedBox(height: 16),
      Wrap(
        spacing: 20,
        children: <Widget>[
          _action('مستمع جديد يدخل', () {
            _joined++;
            final SukoonAudienceJoinResult result = _room.join(
              memberId: 'guest-$_joined',
              nameAr: 'ضيف $_joined',
              at: DateTime.now(),
            );
            setState(() => _noteAr = result.reasonAr);
          }),
          _action('المضيف يوقف شوية', () {
            final SukoonAudienceHostResult result =
                _room.phase == SukoonAudienceRoomPhase.paused
                ? _room.resume(actorId: 'host')
                : _room.pause(actorId: 'host');
            setState(() => _noteAr = result.reasonAr);
          }),
          _action('المضيف يقفل التفاعل', () {
            final SukoonAudienceHostResult result = _room.setReactionsEnabled(
              actorId: 'host',
              enabled: !_room.reactionsEnabled,
            );
            setState(() => _noteAr = result.reasonAr);
          }),
        ],
      ),
      const SizedBox(height: 8),
      const Text(
        'السعة ستة مستمعين في العرض ده — اللي ييجي بعد كده بيستنى '
        'مكان يفضى، والتفاعل محدود لكل مستمع عشان الصوت يفضل هادي.',
        style: _demoBody,
      ),
    ]);
  }
}
