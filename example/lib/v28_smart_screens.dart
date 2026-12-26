// Sukoon UI v28 (part C) demo screens — voice feedback learning,
// duet clock-sync, playlist QR + App Links, project deflate.
// Calm identity: solid surfaces, one sage accent, gold seed only,
// Arabic body line-height 1.8, no letter-spacing on Arabic.
// Demo is a catalog; the library is the product.
//
// NOTE for integration: imports point at src/ directly until the
// v28 barrel exports land in lib/sukoon_ui.dart; after that these
// can collapse into `import 'package:sukoon_ui/sukoon_ui.dart';`.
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

/// Calm back bar (avoids AppBar localization requirements in tests
/// and keeps the demo header in the same ledger voice).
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

/// v28 smart hub: four ledger entries, each opening its demo.
class SukoonV28SmartHubScreen extends StatelessWidget {
  const SukoonV28SmartHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<(String, String, Widget)> entries = <(String, String, Widget)>[
      (
        'كلامك بيعلّم الإشعارات',
        '«مش مهم» و«ده مهم» بيحرّكوا أوزان التوقع، وبيتنسوا بالتدريج',
        const _VoiceFeedbackScreen(),
      ),
      (
        'ساعتين على إيقاع واحد',
        'مزامنة ساعة الدويتو بفرق وانحراف مقاسين، وحكم عربي صريح',
        const _DuetSyncScreen(),
      ),
      (
        'قائمة تتصوّر وتتفتح',
        'QR حقيقي Dart خالص + روابط https موثقة للتطبيق',
        const _PlaylistQrScreen(),
      ),
      (
        'مشروع مضغوط وخطة بناء',
        'ZIP بـ DEFLATE ومقارنة حجم، وسكربت flutter create جاهز',
        const _ProjectDeflateScreen(),
      ),
    ];
    return _page(<Widget>[
      const Text(
        'سكون ٢٨ — ذكاء بيتعلم من كلامك',
        style: TextStyle(
          fontFamilyFallback: <String>[
            'packages/sukoon_ui/SukoonArabic',
            'SukoonArabic',
          ],
          fontSize: 26,
          fontWeight: FontWeight.w800,
          height: 1.35,
          color: Color(0xFF15231A),
        ),
      ),
      const SizedBox(height: 8),
      const Text(
        'أربع قطع مربوطة: تعلّم من صوتك، مزامنة دويتو، '
        'قائمة بـ QR ورابط موثق، ومشروع مضغوط بخطة بناء. '
        'كله منطق محلي — الصوت والسوكت والاستضافة محولات من تطبيقك.',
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

// 1. Voice feedback -----------------------------------------------------------

class _VoiceFeedbackScreen extends StatefulWidget {
  const _VoiceFeedbackScreen();
  @override
  State<_VoiceFeedbackScreen> createState() => _VoiceFeedbackScreenState();
}

class _VoiceFeedbackScreenState extends State<_VoiceFeedbackScreen> {
  final SukoonRejectionPredictor _predictor = SukoonRejectionPredictor(
    clock: () => DateTime(2026, 12, 26, 9),
  );
  final SukoonFeedbackLearner _learner = SukoonFeedbackLearner(
    clock: () => DateTime(2026, 12, 26, 9),
  );
  late SukoonFeedbackLearningResult _result;
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    for (int d = 1; d <= 8; d++) {
      final DateTime day = DateTime(2026, 12, 26).subtract(Duration(days: d));
      _predictor.record(
        SukoonRejectionEvent(
          appId: 'المتجر',
          channelId: 'عروض',
          at: DateTime(day.year, day.month, day.day, 9),
          outcome: d.isEven
              ? SukoonNotificationOutcome.rejected
              : SukoonNotificationOutcome.dismissed,
        ),
      );
    }
    _result = _learner.learn(
      text: 'مش مهم',
      appId: 'المتجر',
      channelId: 'عروض',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _say(String phrase) {
    setState(() {
      _result = _learner.learn(
        text: phrase,
        appId: 'المتجر',
        channelId: 'عروض',
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final SukoonAdjustedPrediction adjusted = _learner.predictAdjusted(
      _predictor,
      appId: 'المتجر',
      channelId: 'عروض',
      at: DateTime(2026, 12, 26, 9),
    );
    final SukoonAdjustedPrediction urgent = _learner.predictAdjusted(
      _predictor,
      appId: 'المتجر',
      channelId: 'عروض',
      urgency: SukoonNotificationUrgency.urgent,
      at: DateTime(2026, 12, 26, 9),
    );
    return _page(<Widget>[
      SukoonVoiceFeedbackCard(result: _result, onPhrase: _say),
      const SizedBox(height: 16),
      Text('التوقع بعد التعلم: ${adjusted.explanationAr}', style: _demoBody),
      const SizedBox(height: 8),
      Text('ولو الإشعار عاجل: ${urgent.explanationAr}', style: _demoBody),
      const SizedBox(height: 16),
      TextField(
        controller: _controller,
        decoration: const InputDecoration(
          labelText: 'اكتب ردّك زي ما هتقوله صوتًا',
          hintText: 'مثال: ابعته بعدين',
        ),
        onSubmitted: (String value) {
          if (value.trim().isNotEmpty) _say(value.trim());
        },
      ),
      const SizedBox(height: 8),
      const Text(
        'التعرف على الصوت نفسه من تطبيقك — المكتبة بتستهلك النص '
        'المفرّغ وبتتعلم منه، والعاجل برّه التعلم دايمًا.',
        style: _demoBody,
      ),
    ]);
  }
}

// 2. Duet clock-sync ----------------------------------------------------------

class _DuetSyncScreen extends StatefulWidget {
  const _DuetSyncScreen();
  @override
  State<_DuetSyncScreen> createState() => _DuetSyncScreenState();
}

class _DuetSyncScreenState extends State<_DuetSyncScreen> {
  final SukoonMockDuetSocketTransport _transport =
      SukoonMockDuetSocketTransport(
        trueOffsetMs: 250,
        trueDriftPpm: 40,
        baseRttMs: 60,
        jitterMs: 8,
      );
  late final SukoonDuetClockSync _sync = SukoonDuetClockSync(
    transport: _transport,
  );
  SukoonClockSyncEstimate? _estimate;
  String? _cueLabel;

  Future<void> _run() async {
    final SukoonClockSyncEstimate estimate = await _sync.sync(rounds: 8);
    final SukoonDuetStartCue cue = await _sync.scheduleCue(
      cueId: 'demo-start',
      nowClientMs: _transport.nowClientMs,
    );
    if (!mounted) return;
    setState(() {
      _estimate = estimate;
      _cueLabel = cue.labelAr(estimate, _transport.nowClientMs);
    });
  }

  @override
  Widget build(BuildContext context) {
    final SukoonClockSyncEstimate estimate = _estimate ?? _sync.estimate;
    return _page(<Widget>[
      SukoonDuetSyncCard(estimate: estimate, cueLabelAr: _cueLabel),
      const SizedBox(height: 16),
      const Text(
        'ده محول وهمي حتمي: سيرفر قدامك ٢٥٠ مللي ثانية وساعتك '
        'بتجري ٤٠ ppm. في تطبيقك السوكت الحقيقي بيملأ نفس '
        'العينات، والمقدّر بيطلع الفرق والانحراف وهامش الثقة.',
        style: _demoBody,
      ),
      const SizedBox(height: 12),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton(
          onPressed: _run,
          child: const Text('زامن ٨ جولات وابدأ عدّ موحّد'),
        ),
      ),
    ]);
  }
}

// 3. Playlist QR + App Links --------------------------------------------------

SukoonWeeklySharePlaylist _demoPlaylist() => SukoonWeeklySharePlaylist(
  titleAr: 'قائمة الأسبوع الهادية',
  weekLabelAr: 'أسبوع ٢٦ ديسمبر',
  tracks: const <SukoonShareTrack>[
    SukoonShareTrack(
      id: 't1',
      titleAr: 'ليل هادي',
      artistAr: 'فرقة سكون',
      moodAr: 'هادي',
      durationMinutes: 4.2,
    ),
    SukoonShareTrack(
      id: 't2',
      titleAr: 'قهوة الصبح',
      artistAr: 'ليان',
      moodAr: 'دافي',
      durationMinutes: 3.6,
    ),
    SukoonShareTrack(
      id: 't3',
      titleAr: 'طريق البحر',
      artistAr: 'عمر فاروق',
      moodAr: 'مفتوح',
      durationMinutes: 5.1,
    ),
  ],
);

const SukoonAppLinkConfig _demoLinkConfig = SukoonAppLinkConfig(
  domain: 'links.example.com',
  androidPackage: 'com.example.sukoon',
  sha256CertFingerprints: <String>[
    'AA:BB:CC:DD:EE:FF:00:11:22:33:44:55:66:77:88:99:'
        'AA:BB:CC:DD:EE:FF:00:11:22:33:44:55:66:77:88:99',
  ],
  iosTeamId: 'ABCDE12345',
  iosBundleId: 'com.example.sukoon',
);

class _PlaylistQrScreen extends StatelessWidget {
  const _PlaylistQrScreen();

  @override
  Widget build(BuildContext context) {
    final SukoonPlaylistQr bundle = SukoonPlaylistQr.build(
      _demoPlaylist(),
      _demoLinkConfig,
      issuedAt: DateTime(2026, 12, 26, 9),
    );
    return _page(<Widget>[
      SukoonPlaylistQrCard(bundle: bundle),
      const SizedBox(height: 16),
      const Text(
        'الدومين هنا مثال (links.example.com). في تطبيقك حط دومينك '
        'وارفع الملفين دول على /.well-known/ عشان الرابط يفتح '
        'التطبيق بدل المتصفح:',
        style: _demoBody,
      ),
      const SizedBox(height: 12),
      const Text('assetlinks.json', style: _demoBody),
      SelectableText(
        SukoonAppLinks.assetLinksJson(_demoLinkConfig),
        style: const TextStyle(fontSize: 12, height: 1.6),
      ),
      const SizedBox(height: 12),
      const Text('apple-app-site-association', style: _demoBody),
      SelectableText(
        SukoonAppLinks.appleAppSiteAssociation(_demoLinkConfig),
        style: const TextStyle(fontSize: 12, height: 1.6),
      ),
      const SizedBox(height: 12),
      SelectableText(
        SukoonAppLinks.setupChecklistAr(_demoLinkConfig),
        style: _demoBody,
      ),
    ]);
  }
}

// 4. Project deflate ----------------------------------------------------------

class _ProjectDeflateScreen extends StatelessWidget {
  const _ProjectDeflateScreen();

  @override
  Widget build(BuildContext context) {
    const SukoonProjectRecipeSpec spec = SukoonProjectRecipeSpec(
      appNameAr: 'محفظتي الهادية',
      appNameEn: 'Calm Wallet',
      packageId: 'com.example.calmwallet',
    );
    final SukoonProjectPackageV27 package = SukoonProjectPackagerV27.generate(
      spec,
    );
    final List<SukoonZipEntryV27> entries = <SukoonZipEntryV27>[
      for (final MapEntry<String, String> e in package.textFiles.entries)
        SukoonZipEntryV27.text(e.key, e.value),
      for (final MapEntry<String, List<int>> e in package.iconPngs.entries)
        SukoonZipEntryV27(path: e.key, bytes: e.value),
    ];
    final SukoonZipSizeComparison comparison = SukoonZipSizeComparison.compare(
      entries,
    );
    final SukoonFlutterCreatePlan plan = SukoonFlutterCreatePlan.generate(
      spec,
      projectDir: spec.dartPackageName,
      zipFileName: '${spec.dartPackageName}-sukoon-v28.zip',
    );
    final SukoonApkSmokeResult smoke = SukoonApkSmokeResult.fromExitCodes(
      const SukoonSmokeStageCodes(),
    );
    return _page(<Widget>[
      SukoonProjectDeflateCard(
        comparison: comparison,
        plan: plan,
        smoke: smoke,
      ),
      const SizedBox(height: 16),
      const Text(
        'السكربت المولّد (راجعه قبل التشغيل — المكتبة ما بتشغّلش '
        'أوامر بنفسها):',
        style: _demoBody,
      ),
      const SizedBox(height: 8),
      SelectableText(
        plan.scriptText,
        style: const TextStyle(fontSize: 12, height: 1.6),
      ),
    ]);
  }
}
