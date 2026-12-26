import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v24 flagship screens — delivery-time prediction, evening
// summary, morning unlock-read + island quick replies, bilingual /
// duet lyrics + skip learning, delivery/workout/cooking live
// activities, bundle studio PNG icons + manifest merge check.
// Arabic RTL, frosted matte glass, black island, petal + gold seed,
// no glow. Demo is a catalog; the library is the product.

const _ink = Color(0xFF15231A);
const _sage = Color(0xFF3E5C48);
const _muted = Color(0xFF5A6A5C);
const _deep = Color(0xFF122019);
const _cream = Color(0xFFF3EFE3);
const _gold = Color(0xFFC9B26A);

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
    Text(sub, style: _t(14.5, w: FontWeight.w500, c: _muted)),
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

SukoonDeliveryPredictor _seededPredictor() {
  final now = DateTime(2026, 12, 26, 15);
  final predictor = SukoonDeliveryPredictor(clock: () => now);
  for (var d = 1; d <= 14; d++) {
    final day = now.subtract(Duration(days: d));
    for (final hour in [19, 20, 20, 21]) {
      predictor.recordOpen(
        appId: 'shop',
        channelId: 'promo',
        at: DateTime(day.year, day.month, day.day, hour),
      );
    }
    predictor.recordDismiss(
      appId: 'shop',
      channelId: 'promo',
      at: DateTime(day.year, day.month, day.day, 9),
    );
    predictor.recordOpen(
      appId: 'messages',
      channelId: 'family',
      at: DateTime(day.year, day.month, day.day, 9),
    );
  }
  return predictor;
}

Widget _decisionRow(String label, SukoonDeliveryDecisionV24 decision) =>
    Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SukoonGlassSeed(size: 6),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: _t(15, w: FontWeight.w800, c: _cream)),
                Text(
                  decision.reasonArabic,
                  style: _t(13.5, w: FontWeight.w500, c: _cream),
                ),
              ],
            ),
          ),
          Text(
            decision.actionLabelArabic,
            style: _t(13.5, w: FontWeight.w800, c: _gold),
          ),
        ],
      ),
    );

class V24HubScreen extends StatelessWidget {
  const V24HubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime(2026, 12, 26, 15);
    final predictor = _seededPredictor();
    final window = predictor.predictBestWindow(
      appId: 'shop',
      channelId: 'promo',
    );
    return _page([
      _title(
        'SUKOON UI V24',
        'الإشعار يوصلك في وقته',
        'نتوقع أنسب وقت لتوصيل كل إشعار من عادات فتحك، ونقفل '
            'اليوم بملخص مسائي هادئ.',
      ),
      const SizedBox(height: 20),
      SukoonEveningSummaryCard(
        summary: SukoonEveningSummary.sample(date: now),
      ),
      const SizedBox(height: 16),
      _dark(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'أفضل وقت للعروض: ${window.labelArabic}',
              style: _t(16, w: FontWeight.w800, c: _cream),
            ),
            const SizedBox(height: 6),
            Text(
              window.reasonArabic,
              style: _t(13.5, w: FontWeight.w500, c: _cream),
            ),
          ],
        ),
      ),
    ]);
  }
}

class V24DeliveryScreen extends StatelessWidget {
  const V24DeliveryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final predictor = _seededPredictor();
    SukoonDeliveryDecisionV24 decide(
      String app,
      String channel,
      SukoonDeliveryUrgencyV24 urgency,
    ) => predictor.decideDelivery(
      SukoonIncomingNotificationV24(
        id: '$app-$channel',
        appId: app,
        channelId: channel,
        title: 'إشعار',
        urgency: urgency,
      ),
    );
    return _page([
      _title(
        'DELIVERY PREDICTION',
        'توقع وقت التوصيل',
        'العروض تستنى وقت فتحك المعتاد، والعاجل يوصل فورًا '
            'حتى في ساعات الهدوء.',
      ),
      const SizedBox(height: 20),
      _dark(
        Column(
          children: [
            _decisionRow(
              'عرض من المتجر',
              decide('shop', 'promo', SukoonDeliveryUrgencyV24.normal),
            ),
            _decisionRow(
              'رسالة العائلة',
              decide('messages', 'family', SukoonDeliveryUrgencyV24.normal),
            ),
            _decisionRow(
              'كود تحقق البنك',
              decide('bank', 'otp', SukoonDeliveryUrgencyV24.urgent),
            ),
          ],
        ),
      ),
    ]);
  }
}

class V24EveningScreen extends StatelessWidget {
  const V24EveningScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _page([
      _title(
        'EVENING SUMMARY',
        'قفل اليوم بهدوء',
        'ما أنجزته، ولمحة عن بكرة، وغير المقروء في ملخص '
            'الصباح، واقتراح تهدئة واحد.',
      ),
      const SizedBox(height: 20),
      SukoonEveningSummaryCard(
        summary: SukoonEveningSummary.sample(
          date: DateTime(2026, 12, 26, 21, 30),
        ),
      ),
    ]);
  }
}

class V24UnlockReplyScreen extends StatelessWidget {
  const V24UnlockReplyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = SukoonUnlockReadSession(
      items: const [
        SukoonUnlockReadItemV24(id: 'weather', title: 'الطقس', spokenText: 'الطقس مشمس، ٢٤ درجة'),
        SukoonUnlockReadItemV24(id: 'cal', title: 'التقويم', spokenText: 'عندك اجتماع الساعة ١٠'),
        SukoonUnlockReadItemV24(id: 'tasks', title: 'المهام', spokenText: 'عندك ٣ مهام اليوم'),
      ],
      adapter: SukoonMockUnlockReadAdapterV24(),
    );
    return _page([
      _title(
        'UNLOCK READ + QUICK REPLIES',
        'افتح، واسمع صباحك',
        'الملخص لا يُقرأ إلا بعد فتح القفل، والردود السريعة '
            'تتعلم من اختياراتك في الجزيرة.',
      ),
      const SizedBox(height: 20),
      _dark(
        Column(
          children: [
            SukoonUnlockReadIslandV24(session: session),
            const SizedBox(height: 18),
            SukoonIslandQuickReplyBar(
              learner: SukoonQuickReplyLearner(),
              contextKey: 'family',
              onSend: (_) {},
            ),
          ],
        ),
      ),
    ]);
  }
}

class V24LyricsScreen extends StatelessWidget {
  const V24LyricsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _page([
      _title(
        'LYRICS TRANSLATION + DUET',
        'كلمات بترجمتها، ودويتو',
        'السطر الحالي وترجمته تحته، ووضع دويتو بينك وبين '
            'شريكك بنقاط توقيت.',
      ),
      const SizedBox(height: 20),
      SukoonBilingualLyricsView(
        position: const Duration(seconds: 42),
        trackDuration: const Duration(minutes: 3, seconds: 48),
        translation: SukoonLyricTranslation.sampleEnglish,
        height: 330,
      ),
      const SizedBox(height: 16),
      const SukoonDuetLyricsView(
        position: Duration(seconds: 42),
        height: 350,
      ),
    ]);
  }
}

class V24SkipScreen extends StatelessWidget {
  const V24SkipScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime(2026, 12, 26, 20);
    final learner = SukoonSkipLearner();
    for (final track in SukoonSmartTrack.samples.take(3)) {
      for (var i = 0; i < 4; i++) {
        learner.recordSkip(track, at: now.subtract(Duration(days: i)));
      }
    }
    for (final track in SukoonSmartTrack.samples.skip(3).take(2)) {
      learner.recordComplete(track, at: now);
      learner.recordLike(track, at: now);
    }
    return _page([
      _title(
        'SKIP LEARNING',
        'القائمة تتعلم تخطيك',
        'كل تخطي يعلّم المكتبة ما لا يناسبك، فتتراجع '
            'الأغاني المتخطاة في القوائم الذكية.',
      ),
      const SizedBox(height: 20),
      SukoonSkipLearningPanel(learner: learner, now: now),
    ]);
  }
}

class V24LiveScreen extends StatelessWidget {
  const V24LiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime(2026, 12, 26, 19, 15);
    return _page([
      _title(
        'LIVE ACTIVITIES',
        'توصيل وتمرين وطبخ في الجزيرة',
        'أنشطة حية برابط مشاركة، تفضل في الجزيرة لحد ما '
            'تخلص.',
      ),
      const SizedBox(height: 20),
      _dark(
        Column(
          children: [
            SukoonDeliveryLiveIslandCard(
              delivery: SukoonDeliveryLive.sample(now),
            ),
            const SizedBox(height: 14),
            const SukoonWorkoutLiveIslandCard(
              workout: SukoonWorkoutLive.sample,
            ),
            const SizedBox(height: 14),
            SukoonCookingTimerLiveIslandCard(
              timer: SukoonCookingTimerLive.sample(now),
            ),
          ],
        ),
      ),
    ]);
  }
}

class V24BundleScreen extends StatelessWidget {
  const V24BundleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final report = SukoonManifestMergeChecker.checkAndroidManifest(
      '<manifest><uses-permission '
      'android:name="android.permission.POST_NOTIFICATIONS"/>'
      '</manifest>',
    );
    return _page([
      _title(
        'BUNDLE STUDIO',
        'أيقونات PNG حقيقية وفحص دمج',
        'الاستوديو يولّد أيقونة البذرة PNG بكل المقاسات، '
            'ويفحص المانيفست قبل الدمج.',
      ),
      const SizedBox(height: 20),
      _dark(
        Column(
          children: [
            const SukoonPngIconPreview(iconSize: 96),
            const SizedBox(height: 16),
            SukoonManifestCheckCard(report: report),
          ],
        ),
      ),
    ]);
  }
}
