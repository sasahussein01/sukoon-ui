import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v25 flagship screens — explainable delivery + correction
// learning, evening->morning sleep continuity, private conversation
// replies, lyrics alignment editor, remote duet + weekly taste,
// map ETA / heart-rate / cooking-voice live activities, bundle
// studio project package. Arabic RTL, frosted matte glass, black
// island, petal + gold seed, no glow. Demo is a catalog.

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

SukoonDeliveryPredictor _seeded() {
  final p = SukoonDeliveryPredictor(clock: () => _now);
  for (int d = 1; d <= 14; d++) {
    final day = _now.subtract(Duration(days: d));
    for (final hour in <int>[19, 20, 20, 21]) {
      p.recordOpen(
        appId: 'shop',
        channelId: 'promo',
        at: DateTime(day.year, day.month, day.day, hour),
      );
    }
  }
  return p;
}

const _promo = SukoonIncomingNotificationV24(
  id: 'promo',
  appId: 'shop',
  channelId: 'promo',
  title: 'عرض جديد',
);

class V25HubScreen extends StatelessWidget {
  const V25HubScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final eta = SukoonMapEtaLive.sample(_now);
    return _page([
      _title(
        'SUKOON UI V25',
        'قرارات مفسّرة وليل متصل',
        'شرح بصري لقرار التوصيل، استمرارية مساء لصباح، ردود خاصة، '
            'موسيقى أعمق وأنشطة حية أوسع.',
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
            SukoonMapEtaPill(eta: eta),
            const SizedBox(height: 10),
            const SukoonHeartRatePill(heartRate: SukoonHeartRateLive.sample),
          ],
        ),
      ),
      const SizedBox(height: 16),
      for (final (t, s) in <(String, String)>[
        ('ليه الإشعار ده دلوقتي؟', 'عوامل مرئية وتصحيحاتك بتعلّم القرار'),
        ('من المساء للصباح', 'نشاط نوم حي وطابور صباح من بقايا المساء'),
        ('ردود من سياق المحادثة', 'قوالب خاصة محلية، مفيش شبكة'),
        ('محرر محاذاة الترجمة', 'ضبط توقيت كل سطر وتصدير LRC'),
        ('دويتو عن بُعد وذوق أسبوعي', 'مزامنة ساعة ونقاط عادلة مع التأخير'),
        ('أنشطة حية أوسع', 'وصول بثقة، نبض قلب، طبخ بالصوت'),
        ('حزمة مشروع جاهزة', 'أيقونات وباتشات وZIP قابل للتنزيل'),
      ])
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _dark(
            Row(
              children: [
                const SukoonGlassSeed(size: 8),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t, style: _t(16, w: FontWeight.w800, c: _cream)),
                      Text(s, style: _t(13, w: FontWeight.w500, c: _gold)),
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

class V25DeliveryExplainScreen extends StatelessWidget {
  const V25DeliveryExplainScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final learner = SukoonDeliveryCorrectionLearner();
    for (int i = 0; i < 3; i++) {
      learner.recordOverrideFor(
        _promo,
        override: SukoonDeliveryOverrideV25.deliverNow,
        at: _now.subtract(Duration(days: i)),
      );
    }
    final result = learner.explainWithCorrections(
      predictor: _seeded(),
      notification: _promo,
      now: _now,
    );
    return _page([
      _title(
        'قرار مفسّر',
        'ليه الإشعار ده دلوقتي؟',
        'كل عامل بوزنه وسببه، وتصحيحاتك ظاهرة في الحساب.',
      ),
      const SizedBox(height: 16),
      SukoonDeliveryExplainCard(explanation: result.explanation),
      const SizedBox(height: 14),
      _dark(
        Text(
          learner.summaryArabic(at: _now),
          style: _t(14.5, w: FontWeight.w600, c: _cream),
        ),
      ),
    ]);
  }
}

class V25SleepScreen extends StatelessWidget {
  const V25SleepScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final c = SukoonNightContinuity(
      evening: SukoonEveningSummary.sample(
        date: DateTime(2026, 12, 26, 21, 30),
      ),
      wakeAt: DateTime(2026, 12, 27, 7),
      clock: () => DateTime(2026, 12, 26, 23),
    )..beginSleep(at: DateTime(2026, 12, 26, 23));
    final at = DateTime(2026, 12, 27, 3);
    return _page([
      _title(
        'استمرارية الليل',
        'من المساء للصباح',
        'ملخص المساء يكمل كنشاط نوم حي، والصباح يبدأ من بقاياه.',
      ),
      const SizedBox(height: 16),
      SukoonSleepLivePill(continuity: c, now: at),
      const SizedBox(height: 14),
      SukoonSleepLiveIslandCard(continuity: c, now: at),
      const SizedBox(height: 14),
      _dark(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'طابور الصباح بعد فتح القفل',
              style: _t(15, w: FontWeight.w800, c: _cream),
            ),
            const SizedBox(height: 8),
            for (final item in c.morningQueue.take(4))
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    const SukoonGlassSeed(size: 6),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item.title,
                        style: _t(14, w: FontWeight.w600, c: _gold),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ]);
  }
}

class V25RepliesScreen extends StatelessWidget {
  const V25RepliesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final engine = SukoonConversationReplyEngine();
    final s = engine.suggest(
      messages: const <SukoonConversationMessageV25>[
        SukoonConversationMessageV25(text: 'هنقابل بكرة الساعة كام؟'),
      ],
      contactName: 'عمر',
    );
    return _page([
      _title(
        'ردود سياقية',
        'رد من سياق المحادثة',
        'تصنيف محلي وقوالبك الخاصة. مفيش شبكة، ومفيش حاجة بتطلع بره الجهاز.',
      ),
      const SizedBox(height: 16),
      SukoonConversationReplyIslandBar(
        suggestion: s,
        senderLabelArabic: 'عمر',
        incomingPreview: 'هنقابل بكرة الساعة كام؟',
        onSend: (_) {},
      ),
      const SizedBox(height: 14),
      _dark(
        Text(
          SukoonReplyTemplateStore.privacyNoteArabic,
          style: _t(14.5, w: FontWeight.w600, c: _cream),
        ),
      ),
    ]);
  }
}

class V25AlignmentScreen extends StatelessWidget {
  const V25AlignmentScreen({super.key});
  @override
  Widget build(BuildContext context) => _page([
    _title(
      'محرر المحاذاة',
      'ترجمة على توقيتها بالضبط',
      'حرّك كل سطر ١٠٠ مللي، اقسم وادمج، وصدّر LRC.',
    ),
    const SizedBox(height: 16),
    SukoonLyricsAlignmentEditorView(
      editor: SukoonLyricsAlignmentEditor.sample,
    ),
  ]);
}

class V25DuetTasteScreen extends StatelessWidget {
  const V25DuetTasteScreen({super.key});
  @override
  Widget build(BuildContext context) => _page([
    _title(
      'موسيقى أعمق',
      'دويتو عن بُعد وذوقك الأسبوعي',
      'مزامنة ساعة تعوّض التأخير، وملف ذوق يتعلم من أسبوعك.',
    ),
    const SizedBox(height: 16),
    SukoonRemoteDuetCard(session: SukoonRemoteDuetSession.sample()),
    const SizedBox(height: 14),
    SukoonWeeklyTasteCard(
      profile: SukoonWeeklyTasteProfile.sample(_now),
      now: _now,
    ),
  ]);
}

class V25LiveScreen extends StatelessWidget {
  const V25LiveScreen({super.key});
  @override
  Widget build(BuildContext context) => _page([
    _title(
      'أنشطة حية V25',
      'وصول ونبض وطبخ بالصوت',
      'تقدير وصول بفترة ثقة، نبض بمناطق، وخطوات طبخ من غير إيدين.',
    ),
    const SizedBox(height: 16),
    SukoonMapEtaCard(eta: SukoonMapEtaLive.sample(_now)),
    const SizedBox(height: 14),
    const SukoonHeartRateCard(heartRate: SukoonHeartRateLive.sample),
    const SizedBox(height: 14),
    SukoonCookingVoiceCard(
      cooking: SukoonCookingVoiceLive.sample(_now),
      now: _now,
    ),
  ]);
}

class V25BundleScreen extends StatelessWidget {
  const V25BundleScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final pkg = const SukoonProjectPackageBuilder().build();
    return _page([
      _title(
        'استوديو الحزمة',
        'حزمة مشروع جاهزة للتنزيل',
        'أيقونات PNG حقيقية، باتشات مانيفست، وZIP واحد بمحتويات واضحة.',
      ),
      const SizedBox(height: 16),
      SukoonBundleStudioCard(package: pkg),
    ]);
  }
}
