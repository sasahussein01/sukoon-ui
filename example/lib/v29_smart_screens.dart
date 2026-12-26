// Sukoon UI v29 (part B) demo screens — voice-driven scheduling +
// morning summary, rehearsal room visual sync, QR-H seed card,
// App Links hosting check.
// Calm identity: solid surfaces, one sage accent, gold seed only,
// Arabic body line-height 1.8, no letter-spacing on Arabic.
// Demo is a catalog; the library is the product.
//
// NOTE for integration: v29 imports point at src/ directly until
// the v29 barrel export lands in lib/sukoon_ui.dart; after that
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

/// Calm back bar (same ledger voice as the v28 demo).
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

/// v29 smart hub: four ledger entries, each opening its demo.
class SukoonV29SmartHubScreen extends StatelessWidget {
  const SukoonV29SmartHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<(String, String, Widget)> entries = <(String, String, Widget)>[
      (
        'كلامك بيجدول وبيصحّيك على ملخص',
        '«مش مهم» و«ده مهم» بيقرروا يوصل إمتى، والصبح تعرف اللي اتأجل',
        const SukoonV29VoiceScheduleScreen(),
      ),
      (
        'أوضة بروفة شايفة المزامنة',
        'عدّ ومترونوم وشريط انحراف لكل مغني، وحكم عربي صريح',
        const SukoonV29RehearsalScreen(),
      ),
      (
        'QR ببذرة في النص',
        'تصحيح خطأ H بيستحمل علامة السكون في قلب الكود',
        const SukoonV29QrSeedScreen(),
      ),
      (
        'الاستضافة سليمة ولا لأ',
        'فحص ملفات التحقق اللي على دومينك، بأخطاء وحلول بالعربي',
        const SukoonV29HostingCheckScreen(),
      ),
    ];
    return _page(<Widget>[
      const Text(
        'سكون ٢٩ — الصوت بيجدول، والبذرة في قلب الكود',
        style: _demoTitle,
      ),
      const SizedBox(height: 8),
      const Text(
        'أربع قطع مربوطة بما قبلها: تعلّم v28 الصوتي بقى جدولة وملخص '
        'صباح، ومزامنة الدويتو بقت أوضة بروفة باينة، وQR بقى بتصحيح H '
        'يستحمل البذرة، وملفات App Links بقى ليها فحص استضافة. '
        'النقل الحقيقي بالسوكت في حزمة sukoon_duet_ws الاختيارية.',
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

// 1. Voice scheduling + morning ----------------------------------------------

/// Say a phrase, watch the schedule move; the ledger below shows
/// the morning summary the night would produce.
class SukoonV29VoiceScheduleScreen extends StatefulWidget {
  const SukoonV29VoiceScheduleScreen({super.key});
  @override
  State<SukoonV29VoiceScheduleScreen> createState() =>
      _SukoonV29VoiceScheduleScreenState();
}

class _SukoonV29VoiceScheduleScreenState
    extends State<SukoonV29VoiceScheduleScreen> {
  static final DateTime _morning = DateTime(2026, 12, 26, 9);
  final SukoonRejectionPredictor _predictor = SukoonRejectionPredictor(
    clock: () => _morning,
  );
  final SukoonFeedbackLearner _learner = SukoonFeedbackLearner(
    clock: () => _morning,
  );
  late final SukoonVoiceScheduler _scheduler;
  final SukoonScheduleLedger _ledger = SukoonScheduleLedger();
  late SukoonVoiceScheduleDecision _decision;

  static const SukoonIncomingNotification _promo = SukoonIncomingNotification(
    id: 'promo-1',
    appId: 'shop',
    channelId: 'promo',
    titleAr: 'خصم ٥٠٪ على كل حاجة',
  );

  @override
  void initState() {
    super.initState();
    // History: promo at 9am mostly rejected, sometimes opened.
    for (int d = 1; d <= 10; d++) {
      _predictor.record(
        SukoonRejectionEvent(
          appId: 'shop',
          channelId: 'promo',
          at: DateTime(2026, 12, 26 - d, 9),
          outcome: d <= 6
              ? SukoonNotificationOutcome.dismissed
              : SukoonNotificationOutcome.opened,
        ),
      );
    }
    _scheduler = SukoonVoiceScheduler(predictor: _predictor, learner: _learner);
    _decision = _scheduler.decide(_promo, at: _morning);
    _seedLedger();
  }

  void _seedLedger() {
    final DateTime night = DateTime(2026, 12, 26, 1, 30);
    _ledger.record(
      _scheduler.decide(
        const SukoonIncomingNotification(
          id: 'news-1',
          appId: 'news',
          channelId: 'headlines',
          titleAr: 'عناوين آخر الليل',
        ),
        at: night,
      ),
    );
    _ledger.record(
      _scheduler.decide(
        const SukoonIncomingNotification(
          id: 'bank-1',
          appId: 'bank',
          channelId: 'alerts',
          titleAr: 'تنبيه أمان من البنك',
          urgency: SukoonNotificationUrgency.urgent,
        ),
        at: night,
      ),
    );
  }

  void _say(String phrase) {
    setState(() {
      _decision = _scheduler
          .learnAndDecide(phrase, _promo, at: _morning)
          .decision;
    });
  }

  @override
  Widget build(BuildContext context) => _page(<Widget>[
    const Text('قول، والجدولة تتحرك', style: _demoTitle),
    const SizedBox(height: 8),
    const Text(
      'إشعار عروض الساعة ٩ الصبح، وتاريخه مختلط. قول «مش مهم» '
      'هيروح للملخص، وقول «ده مهم» هيرجع يوصل دلوقتي. '
      'العاجل دايمًا برّه اللعبة دي.',
      style: _demoBody,
    ),
    const SizedBox(height: 16),
    SukoonVoiceScheduleCard(decision: _decision, onPhrase: _say),
    const SizedBox(height: 16),
    SukoonMorningVoiceCard(
      summary: _ledger.morningSummary(at: DateTime(2026, 12, 26, 7, 5)),
    ),
  ]);
}

// 2. Rehearsal room -----------------------------------------------------------

/// Step the beat, nudge the partner's drift, watch the verdict.
class SukoonV29RehearsalScreen extends StatefulWidget {
  const SukoonV29RehearsalScreen({super.key});
  @override
  State<SukoonV29RehearsalScreen> createState() =>
      _SukoonV29RehearsalScreenState();
}

class _SukoonV29RehearsalScreenState extends State<SukoonV29RehearsalScreen> {
  int _beat = 0;
  double _partnerDrift = 24;

  SukoonRehearsalRoomState get _state => SukoonRehearsalRoomState(
    phase: _beat < 4
        ? SukoonRehearsalPhase.countIn
        : SukoonRehearsalPhase.singing,
    bpm: 90,
    beatsPerBar: 4,
    countInBeats: 4,
    currentBeat: _beat % 4,
    singers: <SukoonRehearsalSinger>[
      const SukoonRehearsalSinger(
        id: 'me',
        nameAr: 'انت',
        partAr: 'اللحن الأساسي',
        driftMs: -6,
        isLocal: true,
        ready: true,
      ),
      SukoonRehearsalSinger(
        id: 'partner',
        nameAr: 'ليان',
        partAr: 'هارموني فوق',
        driftMs: _partnerDrift,
        ready: true,
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => _page(<Widget>[
    const Text('أوضة البروفة', style: _demoTitle),
    const SizedBox(height: 8),
    const Text(
      'الشريط اللي في النص هو ساعة الأوضة؛ كل علامة هي بداية مغني '
      'بالمللي ثانية. زوّد انحراف ليان وشوف الحكم بيتبدل إمتى.',
      style: _demoBody,
    ),
    const SizedBox(height: 16),
    SukoonRehearsalRoomCard(
      state: _state,
      onAdvanceBeat: () => setState(() => _beat = (_beat + 1) % 8),
    ),
    const SizedBox(height: 16),
    Wrap(
      spacing: 16,
      children: <Widget>[
        for (final double drift in <double>[10, 55, 140])
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _partnerDrift = drift),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text(
                'انحراف ليان ${drift.round()} مللي',
                style: _demoBody.copyWith(
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF3E5C48),
                ),
              ),
            ),
          ),
      ],
    ),
  ]);
}

// 3. QR-H seed card -----------------------------------------------------------

class SukoonV29QrSeedScreen extends StatefulWidget {
  const SukoonV29QrSeedScreen({super.key});
  @override
  State<SukoonV29QrSeedScreen> createState() => _SukoonV29QrSeedScreenState();
}

class _SukoonV29QrSeedScreenState extends State<SukoonV29QrSeedScreen> {
  bool _showSeed = true;

  @override
  Widget build(BuildContext context) {
    final SukoonQrCodeH qr = SukoonQrCodeH.encode(
      'https://links.example.com/playlist/weekly-2026-12-26',
    );
    return _page(<Widget>[
      const Text('بذرة في قلب الكود', style: _demoTitle),
      const SizedBox(height: 8),
      const Text(
        'تصحيح الخطأ H بيصلّح حوالي ٣٠٪ من الكلمات، فعلامة البذرة '
        'الصغيرة في النص (≤٢٠٪ من العرض) ما بتكسّرش المسح. '
        'بدّل بين بيها ومن غيرها وقارن.',
        style: _demoBody,
      ),
      const SizedBox(height: 16),
      if (_showSeed)
        SukoonQrSeedCard(qr: qr, titleAr: 'قائمة الأسبوع')
      else
        Center(child: SukoonQrSeedView(qr: qr, moduleSize: 5, showSeed: false)),
      const SizedBox(height: 8),
      GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _showSeed = !_showSeed),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            _showSeed ? 'شيل البذرة وقارن' : 'رجّع البذرة',
            style: _demoBody.copyWith(
              fontWeight: FontWeight.w800,
              color: const Color(0xFF3E5C48),
            ),
          ),
        ),
      ),
    ]);
  }
}

// 4. Hosting check ------------------------------------------------------------

class SukoonV29HostingCheckScreen extends StatefulWidget {
  const SukoonV29HostingCheckScreen({super.key});
  @override
  State<SukoonV29HostingCheckScreen> createState() =>
      _SukoonV29HostingCheckScreenState();
}

class _SukoonV29HostingCheckScreenState
    extends State<SukoonV29HostingCheckScreen> {
  bool _broken = false;

  static const SukoonAppLinkConfig _config = SukoonAppLinkConfig(
    domain: 'links.example.com',
    androidPackage: 'com.example.sukoon',
    sha256CertFingerprints: <String>[
      'AA:BB:CC:DD:EE:FF:00:11:22:33:44:55:66:77:88:99:'
          'AA:BB:CC:DD:EE:FF:00:11:22:33:44:55:66:77:88:99',
    ],
    iosTeamId: 'ABCDE12345',
    iosBundleId: 'com.example.sukoon',
  );

  SukoonHostingCheckReport get _report => _broken
      ? SukoonAppLinksHostingCheck.checkBoth(
          assetLinksUrl: 'http://links.example.com/assetlinks.json',
          assetLinksBody: '<html><body>Not found</body></html>',
          assetLinksContentType: 'text/html',
          aasaUrl: 'https://links.example.com/.well-known/apple-app-site-association',
          aasaBody: SukoonAppLinks.appleAppSiteAssociation(_config),
          aasaContentType: 'application/json',
          expected: _config,
        )
      : SukoonAppLinksHostingCheck.checkBoth(
          assetLinksUrl:
              'https://links.example.com/.well-known/assetlinks.json',
          assetLinksBody: SukoonAppLinks.assetLinksJson(_config),
          assetLinksContentType: 'application/json',
          aasaUrl: 'https://links.example.com/.well-known/apple-app-site-association',
          aasaBody: SukoonAppLinks.appleAppSiteAssociation(_config),
          aasaContentType: 'application/json',
          expected: _config,
        );

  @override
  Widget build(BuildContext context) => _page(<Widget>[
    const Text('الاستضافة تحت الفحص', style: _demoTitle),
    const SizedBox(height: 8),
    const Text(
      'المكتبة بتولّد الملفات من v28، ودلوقتي بتفحص اللي اترفع فعلًا: '
      'المكان، نوع المحتوى، الحزمة، البصمة، والمسارات. '
      'جرّب النسخة المكسورة وشوف الأخطاء بتتقال إزاي.',
      style: _demoBody,
    ),
    const SizedBox(height: 16),
    SukoonHostingCheckCard(report: _report),
    const SizedBox(height: 8),
    GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _broken = !_broken),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(
          _broken ? 'ارجع للاستضافة السليمة' : 'ورّيني استضافة مكسورة',
          style: _demoBody.copyWith(
            fontWeight: FontWeight.w800,
            color: const Color(0xFF3E5C48),
          ),
        ),
      ),
    ),
  ]);
}
