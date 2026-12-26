import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v33 demo — news/sports/real-estate interactive ledger
// kits + complete kit map, morning delay learning with personal cap
// and island/voice schedule, duet karaoke from alignment + DAW
// export, audience seat map + camera scan check-in, slop score
// history with degradation alerts, news/sports/real-estate project
// templates. Solid surfaces, glass only in island pills, one sage
// accent, gold seed micro only, Arabic line-height 1.8, no
// letter-spacing on Arabic. Sample data is declared sample data.

void _push(BuildContext context, String title, Widget screen) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => Scaffold(
        extendBody: true,
        appBar: AppBar(title: Text(title)),
        body: screen,
      ),
    ),
  );
}

void _snack(BuildContext context, String messageAr) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(messageAr)));
}

class V33NewsScreen extends StatelessWidget {
  const V33NewsScreen({super.key, this.dark = false});
  final bool dark;
  @override
  Widget build(BuildContext context) =>
      SukoonNewsKitV33(dark: dark, onEventAr: (m) => _snack(context, m));
}

class V33SportsScreen extends StatelessWidget {
  const V33SportsScreen({super.key, this.dark = false});
  final bool dark;
  @override
  Widget build(BuildContext context) =>
      SukoonSportsKitV33(dark: dark, onEventAr: (m) => _snack(context, m));
}

class V33RealEstateScreen extends StatelessWidget {
  const V33RealEstateScreen({super.key, this.dark = false});
  final bool dark;
  @override
  Widget build(BuildContext context) =>
      SukoonRealEstateKitV33(dark: dark, onEventAr: (m) => _snack(context, m));
}

Widget _page(List<Widget> children) {
  const palette = SukoonV28Palette.light;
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

/// Morning delay learning + island/voice schedule.
class V33MorningScreen extends StatelessWidget {
  const V33MorningScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return _page(<Widget>[
      const SukoonIslandPillV28(
        textAr: 'v33 — رد فعلك على التأخير بيعلّم سقفك الشخصي',
      ),
      const SizedBox(height: 24),
      const SukoonEditorialHeaderV28(
        eyebrow: 'سكون · الإصدار ٣٣ · صبح يتعلم',
        title: 'سقف تأخير شخصي من رد فعلك، وجدولة جزيرة وصوت',
        lede:
            'بيانات تجريبية معلنة: اللي أبقيته واللي لغيته واللي '
            'اشتكيت منه بيوزنوا السقف، وما يعديش السقف الصلب ولا '
            '١١ الصبح، والعاجل يوصل فورًا دايمًا.',
        numeral: '33',
      ),
      const SizedBox(height: 24),
      SukoonMorningCapCardV33(
        suggestion: SukoonMorningCapSuggestionV33.demo(),
        schedule: SukoonIslandVoiceSchedulePlanV33.demo(),
        onApplyCap: () => _snack(context, 'اتطبق السقف الشخصي المقترح'),
        onKeepCap: () => _snack(context, 'فضل السقف زي ما هو'),
      ),
    ]);
  }
}

/// Duet karaoke from alignment + DAW export.
class V33KaraokeScreen extends StatelessWidget {
  const V33KaraokeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final track = SukoonKaraokeTrackV33.demo();
    return _page(<Widget>[
      const SukoonIslandPillV28(
        textAr: 'v33 — المحاذاة نفسها بقت كاراوكي ومشروع صوت',
      ),
      const SizedBox(height: 24),
      const SukoonEditorialHeaderV28(
        eyebrow: 'سكون · الإصدار ٣٣ · دويتو',
        title: 'كلمات متزامنة كلمة كلمة، وتصدير لمحطة الصوت',
        lede:
            'توقيت الكلمات مقدّر من طولها ومُعلن كتقدير؛ وتصدير '
            'DAW بمسارات وعلامات أجزاء من عينات المضيف بس — '
            'المكتبة ما بتسجلش ولا بتخترع صوت.',
        numeral: '33',
      ),
      const SizedBox(height: 24),
      SukoonKaraokeCardV33(
        track: track,
        positionMs: track.lines.isEmpty ? 0 : track.lines.first.startMs + 1200,
        dawProject: SukoonDawProjectV33.demo(),
        onExportDaw: () => _snack(context, 'مشروع DAW جاهز للتصدير'),
      ),
    ]);
  }
}

/// Audience seat map + camera scan.
class V33SeatMapScreen extends StatelessWidget {
  const V33SeatMapScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return _page(<Widget>[
      const SukoonIslandPillV28(
        textAr: 'v33 — اختار مقعدك من الخريطة، والدخول بمسح الكاميرا',
      ),
      const SizedBox(height: 24),
      const SukoonEditorialHeaderV28(
        eyebrow: 'سكون · الإصدار ٣٣ · جمهور ومقاعد',
        title: 'خريطة مقاعد تفاعلية وأفضل مقاعد متجاورة بالحساب',
        lede:
            'الأسعار بالقرش الصحيح، والحجز بينتهي بوقته، ومسح '
            'الكاميرا محوّل من التطبيق بيغذي دفتر الدخول — '
            'التكرار والتلاعب بيترفضوا بسبب عربي.',
        numeral: '33',
      ),
      const SizedBox(height: 24),
      SukoonSeatMapCardV33(
        seatMap: SukoonAudienceSeatMapV33.demo(),
        onSeatTap: (cell) => _snack(context, 'مقعد ${cell.row} / ${cell.seat}'),
      ),
    ]);
  }
}

/// Slop score history + degradation alerts.
class V33SlopHistoryScreen extends StatelessWidget {
  const V33SlopHistoryScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return _page(<Widget>[
      const SukoonIslandPillV28(
        textAr: 'v33 — درجة السلوب بتتسجل كل إصدار، والتدهور بيتنبه',
      ),
      const SizedBox(height: 24),
      const SukoonEditorialHeaderV28(
        eyebrow: 'سكون · الإصدار ٣٣ · ضد السلوب',
        title: 'سجل درجات تاريخي وتنبيه عند التدهور التدريجي',
        lede:
            'نقاط الأساس التقديرية بتتعرض بس ما بتدخلش حساب '
            'الاتجاه، فمفيش تدهور وهمي؛ التنبيه من قياسات حقيقية '
            'بس عبر الإصدارات.',
        numeral: '33',
      ),
      const SizedBox(height: 24),
      SukoonSlopHistoryLedgerCardV33(ledger: SukoonSlopHistoryLedgerV33.demo()),
    ]);
  }
}

/// News/sports/real-estate project templates + complete kit map.
class V33TemplatesScreen extends StatelessWidget {
  const V33TemplatesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final projects = SukoonTemplatesV33.generateAll();
    return _page(<Widget>[
      const SukoonIslandPillV28(
        textAr: 'v33 — قوالب أخبار ورياضة وعقارات وخريطة كيتس كاملة',
      ),
      const SizedBox(height: 24),
      const SukoonEditorialHeaderV28(
        eyebrow: 'سكون · الإصدار ٣٣ · قوالب',
        title: '٣ مشاريع كاملة و١٢ كيتًا في خريطة واحدة',
        lede:
            'pubspec مثبّت على v33.0.0 وأيقونات حقيقية وحسابات '
            'دقيقة، والخريطة بتقول بصدق مين له قالب ومين لسه.',
        numeral: '33',
      ),
      const SizedBox(height: 24),
      SukoonTemplatesCardV33(
        projects: projects,
        onTemplateTap: (p) =>
            _snack(context, 'قالب ${p.labelAr} جاهز كمشروع كامل'),
      ),
      const SizedBox(height: 16),
      const SizedBox(height: 640, child: SukoonKitMapCardV33()),
    ]);
  }
}

/// v33 hub leading the demo.
class V33HubScreen extends StatelessWidget {
  const V33HubScreen({super.key, this.extraTiles = const <Widget>[]});
  final List<Widget> extraTiles;

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    final news = sukoonNewsSampleV33();
    Widget row(
      String i,
      String label,
      String value,
      String note,
      Widget screen, {
      bool last = false,
    }) => SukoonLedgerRowV28(
      index: i,
      label: label,
      value: value,
      note: note,
      showHairline: !last,
      onTap: () => _push(context, label, screen),
    );
    return ColoredBox(
      color: palette.background,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
          children: <Widget>[
            const SukoonIslandPillV28(
              textAr: 'v33 — أخبار ورياضة وعقارات: خريطة الكيتس اكتملت',
            ),
            const SizedBox(height: 24),
            const SukoonEditorialHeaderV28(
              eyebrow: 'سكون · الإصدار ٣٣ · ضد السلوب',
              title: 'آخر ٣ كيتس وصبح يتعلم من التأخير وكاراوكي',
              lede:
                  'كل رقم بيتحسب من حالته: جدول من سجل أحداث، '
                  'سعر متر بباقيه، وسقف صبح من رد فعلك.',
              numeral: '33',
            ),
            const SizedBox(height: 24),
            SukoonHeroTileV28(
              label: 'مقالات محفوظة في العينة',
              value: sukoonFormatPermilleArV33(news.savedPermille),
              caption: 'قراءة وحفظ وملخص ومصادر بوصف صادق — اضغط تفتح',
              onTap: () => _push(context, 'كيت أخبار', const V33NewsScreen()),
            ),
            const SizedBox(height: 28),
            row(
              '01',
              'كيت أخبار — فاتح',
              sukoonFormatPermilleArV33(news.savedPermille),
              'مقالات وملخص ومصادر من غير وعود كذابة',
              const V33NewsScreen(),
            ),
            row(
              '02',
              'كيت رياضة — فاتح',
              'جدول محسوب',
              'نتيجة من سجل أحداث ونقاط وفارق أهداف',
              const V33SportsScreen(),
            ),
            row(
              '03',
              'كيت عقارات — داكن',
              'بالقرش',
              'سعر متر وقسط تمويل ومقارنة بسقف معلن',
              const V33RealEstateScreen(dark: true),
            ),
            row(
              '04',
              'صبح يتعلم من التأخير وجدولة صوت',
              'سقف شخصي',
              'رد فعلك بيوزن السقف، والعاجل يوصل دايمًا',
              const V33MorningScreen(),
            ),
            row(
              '05',
              'كاراوكي من المحاذاة وتصدير DAW',
              'كلمة كلمة',
              'كلمات متزامنة ومسارات وعلامات أجزاء',
              const V33KaraokeScreen(),
            ),
            row(
              '06',
              'خريطة مقاعد ومسح كاميرا',
              'أفضل متجاورة',
              'حجز بينتهي بوقته ودخول بدفتر يرفض التكرار',
              const V33SeatMapScreen(),
            ),
            row(
              '07',
              'سجل درجات السلوب وتنبيه التدهور',
              'عبر الإصدارات',
              'قياسات حقيقية بس، من غير تدهور وهمي',
              const V33SlopHistoryScreen(),
            ),
            row(
              '08',
              'قوالب أخبار ورياضة وعقارات وخريطة الكيتس',
              '١٢ كيتًا',
              'ثلاثة مشاريع كاملة وخريطة صادقة للتغطية',
              const V33TemplatesScreen(),
              last: extraTiles.isEmpty,
            ),
            if (extraTiles.isNotEmpty) ...<Widget>[
              const SizedBox(height: 28),
              Row(
                children: <Widget>[
                  Text(
                    'باقي الإصدارات',
                    style: SukoonTypeScaleV26.title(palette.ink),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(height: 1, color: palette.hairline),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...extraTiles,
            ],
          ],
        ),
      ),
    );
  }
}
