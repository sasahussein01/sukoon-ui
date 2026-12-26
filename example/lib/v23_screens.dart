import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v23 flagship screens — notifications that learn from
// open/dismiss, morning summary with voice/island scheduling, synced
// lyrics + smart playlists + share card, contextual live activities
// (sports/flight/navigation), full system bundle studio.
// Arabic RTL, frosted matte glass, black island, petal + gold seed,
// no glow. Demo is a catalog; the library is the product.

const _ink = Color(0xFF15231A);
const _sage = Color(0xFF3E5C48);
const _muted = Color(0xFF5A6A5C);
const _deep = Color(0xFF122019);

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

SukoonNotificationLearner _seededLearner() {
  final now = DateTime(2026, 12, 26, 9);
  final learner = SukoonNotificationLearner(clock: () => now);
  for (var d = 1; d <= 12; d++) {
    final day = now.subtract(Duration(days: d));
    learner.recordOpen(
      appId: 'messages',
      channelId: 'family',
      appName: 'الرسائل',
      channelName: 'العائلة',
      importance: 2,
      at: DateTime(day.year, day.month, day.day, 9),
    );
    learner.recordDismiss(
      appId: 'shop',
      channelId: 'promo',
      appName: 'المتجر',
      channelName: 'العروض',
      at: DateTime(day.year, day.month, day.day, 23),
    );
    learner.recordDismiss(
      appId: 'shop',
      channelId: 'promo',
      appName: 'المتجر',
      channelName: 'العروض',
      at: DateTime(day.year, day.month, day.day, 14),
    );
    learner.recordOpen(
      appId: 'bank',
      channelId: 'alerts',
      appName: 'البنك',
      channelName: 'التنبيهات',
      importance: 3,
      at: DateTime(day.year, day.month, day.day, 10),
    );
  }
  return learner;
}

class V23HubScreen extends StatelessWidget {
  const V23HubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _page([
      _title(
        'SUKOON UI V23',
        'إشعارات تتعلّم منك',
        'تتعلم من الفتح والتجاهل وتقترح قواعد القنوات، وملخص '
            'صباحي بصوت وجزيرة، وكلمات متزامنة — بهدوء.',
      ),
      const SizedBox(height: 20),
      SukoonMorningSummaryCard(
        summary: SukoonMorningSummary.demo(
          date: DateTime(2026, 12, 26, 7, 30),
        ),
      ),
      const SizedBox(height: 16),
      _dark(SukoonSmartLearningPanel(learner: _seededLearner())),
    ]);
  }
}

class V23LearningScreen extends StatelessWidget {
  const V23LearningScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _page([
      _title(
        'SMART LEARNING',
        'قواعد مقترحة من عاداتك',
        'كل اقتراح بشرح عربي وثقة محسوبة من فتحك وتجاهلك، '
            'وتقدر تطبّقه أو تتراجع عنه.',
      ),
      const SizedBox(height: 20),
      _dark(SukoonSmartLearningPanel(learner: _seededLearner())),
    ]);
  }
}

class V23MorningScreen extends StatelessWidget {
  const V23MorningScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final plan = SukoonMorningScheduler(wakeHour: 7, wakeMinute: 30).planFor(DateTime(2026, 12, 26));
    return _page([
      _title(
        'MORNING SUMMARY',
        'صباحك في جزيرة واحدة',
        'الجزيرة تتمدد تدريجيًا قبل الاستيقاظ، والملخص يُقرأ '
            'بصوت عبر محوّل يوفره تطبيقك.',
      ),
      const SizedBox(height: 20),
      SukoonMorningSummaryCard(
        summary: SukoonMorningSummary.demo(
          date: DateTime(2026, 12, 26, 7, 30),
        ),
        voiceAdapter: SukoonMockVoiceSummaryAdapter(),
      ),
      const SizedBox(height: 16),
      _dark(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'خطة تمدد الجزيرة',
              style: _t(16, w: FontWeight.w800, c: const Color(0xFFF3EFE3)),
            ),
            const SizedBox(height: 10),
            for (final step in plan.steps)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    const SukoonGlassSeed(size: 6),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        step.labelAr,
                        style: _t(14, c: const Color(0xFFF3EFE3)),
                      ),
                    ),
                    Text(
                      '${step.at(plan.wakeAt).hour.toString().padLeft(2, '0')}:'
                      '${step.at(plan.wakeAt).minute.toString().padLeft(2, '0')}',
                      style: _t(13, c: const Color(0xFFC9B26A)),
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

class V23LyricsScreen extends StatelessWidget {
  const V23LyricsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final playlist = SukoonSmartPlaylistGenerator.generate(
      SukoonSmartTrack.samples,
      SukoonSmartPlaylistRules.morningCalm,
      now: DateTime(2026, 12, 26, 8),
    );
    return _page([
      _title(
        'SYNCED LYRICS',
        'كلمات تمشي مع الأغنية',
        'السطر الحالي يكبر والكلمة المغناة بالذهبي، وقوائم '
            'ذكية حسب مزاجك ووقتك.',
      ),
      const SizedBox(height: 20),
      const SukoonSyncedLyricsView(
        position: Duration(seconds: 42),
        trackDuration: Duration(minutes: 3, seconds: 48),
        height: 340,
      ),
      const SizedBox(height: 16),
      SukoonSmartPlaylistCard(playlist: playlist),
    ]);
  }
}

class V23ShareScreen extends StatelessWidget {
  const V23ShareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _page([
      _title(
        'LIVE SHARE',
        'شارك ما تسمعه الآن',
        'بطاقة مربعة بصورة الأغنية واسمها والسطر المغنى، '
            'جاهزة للقطة والمشاركة.',
      ),
      const SizedBox(height: 20),
      const SukoonMusicShareCard(
        payload: SukoonMusicSharePayload(
          title: 'على مهل الليل',
          artist: 'فرقة سكون',
          album: 'حجر حي',
          position: Duration(seconds: 42),
          duration: Duration(minutes: 3, seconds: 48),
          lyricLine: 'على مهلٍ يمشي الليلُ في الحارة',
        ),
      ),
    ]);
  }
}

class V23LiveContextScreen extends StatelessWidget {
  const V23LiveContextScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime(2026, 12, 26, 20, 15);
    final items = <SukoonContextualLive>[
      const SukoonSportsLive(
        id: 'match',
        homeTeamAr: 'الأهلي',
        awayTeamAr: 'الزمالك',
        homeScore: 2,
        awayScore: 1,
        minute: 87,
        phase: SukoonMatchPhase.secondHalf,
        leagueAr: 'الدوري المصري',
        isFavoriteTeam: true,
        lastEventAr: 'هدف في الدقيقة ٨٥',
      ),
      SukoonFlightLive.sample(now),
      const SukoonNavigationLive(
        id: 'nav',
        destinationAr: 'البيت',
        nextInstructionAr: 'انعطف يمينًا إلى شارع التحرير',
        maneuver: SukoonManeuver.right,
        distanceToTurnMeters: 300,
        remainingMeters: 4200,
        etaMinutes: 14,
        routeProgress: 0.62,
      ),
    ];
    return _page([
      _title(
        'CONTEXTUAL LIVE',
        'الجزيرة تعرف ما يهم الآن',
        'رياضة وطيران وملاحة تتنافس بهدوء، والسياق يقرر '
            'الأولوية مع شرح عربي.',
      ),
      const SizedBox(height: 20),
      _dark(
        Column(
          children: [
            SukoonContextualLiveIsland(
              items: items,
              context: SukoonLiveContext(now: now),
            ),
            const SizedBox(height: 14),
            SukoonContextualLiveIsland(
              items: items,
              context: SukoonLiveContext(isDriving: true, now: now),
            ),
          ],
        ),
      ),
    ]);
  }
}

class V23BundleScreen extends StatelessWidget {
  const V23BundleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const config = SukoonSystemBundleConfig(
        appName: 'تطبيقي',
        appNameEn: 'My App',
        packageId: 'com.example.myapp',
    );
    final bundle = SukoonSystemBundle(
      config: config,
      files: SukoonSystemBundleGenerator.generate(config),
    );
    return _page([
      _title(
        'SYSTEM BUNDLE STUDIO',
        'حزمة نظام كاملة من الاستوديو',
        'مانيفست أندرويد وInfo.plist وامتداد نشاط حي وخدمة '
            'وسائط وقنوات إشعارات — جاهزة للنسخ.',
      ),
      const SizedBox(height: 20),
      _dark(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${bundle.fileNames.length} ملفات · '
              '${bundle.totalLines} سطر',
              style: _t(16, w: FontWeight.w800, c: const Color(0xFFF3EFE3)),
            ),
            const SizedBox(height: 12),
            for (final name in bundle.fileNames)
              Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: Row(
                  children: [
                    const SukoonGlassSeed(size: 6),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        name,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFFF3EFE3),
                        ),
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.left,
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
