import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v31 demo — education/finance/productivity interactive
// ledger kits, personal summary time + rule week simulation, duet
// segment alignment, audience QR-H ticket + live clap island,
// health/travel/food project templates. Solid surfaces, glass only
// in island pills, one sage accent, gold seed micro only, Arabic
// line-height 1.8, no letter-spacing on Arabic. Sample data is
// declared sample data from the library factories.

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

class V31EducationScreen extends StatelessWidget {
  const V31EducationScreen({super.key, this.dark = false});
  final bool dark;
  @override
  Widget build(BuildContext context) =>
      SukoonEducationKitV31(dark: dark, onEventAr: (m) => _snack(context, m));
}

class V31FinanceScreen extends StatelessWidget {
  const V31FinanceScreen({super.key, this.dark = false});
  final bool dark;
  @override
  Widget build(BuildContext context) =>
      SukoonFinanceKitV31(dark: dark, onEventAr: (m) => _snack(context, m));
}

class V31ProductivityScreen extends StatelessWidget {
  const V31ProductivityScreen({super.key, this.dark = false});
  final bool dark;
  @override
  Widget build(BuildContext context) => SukoonProductivityKitV31(
    dark: dark,
    onEventAr: (m) => _snack(context, m),
  );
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

/// Personal summary time + week simulation of a channel rule.
class V31MorningScreen extends StatelessWidget {
  const V31MorningScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final now = DateTime(2026, 12, 26, 9);
    final suggestion = const SukoonPersonalSummaryTimeLearner().suggest(
      events: <SukoonMorningEngagementEvent>[
        for (int d = 1; d <= 8; d++)
          SukoonMorningEngagementEvent(
            appId: 'shop',
            channelId: 'promo',
            outcome: SukoonMorningOutcome.opened,
            at: DateTime(2026, 12, 26 - d, 7, 30),
          ),
        for (int d = 1; d <= 6; d++)
          SukoonMorningEngagementEvent(
            appId: 'shop',
            channelId: 'promo',
            outcome: SukoonMorningOutcome.ignored,
            at: DateTime(2026, 12, 26 - d, 9, 15),
          ),
      ],
      appId: 'shop',
      channelId: 'promo',
      currentHour: 9,
      at: now,
    );
    final simulation = const SukoonChannelRuleWeekSimulator().simulateForecast(
      appId: 'shop',
      channelId: 'promo',
      channelLabelAr: 'عروض المتجر',
      proposedKind: SukoonChannelRuleKind.morningSummaryOnly,
      expectedPerDay: 5,
      urgentPerDay: 1,
      startAt: DateTime(2026, 12, 20),
    );
    return _page(<Widget>[
      const SukoonIslandPillV28(
        textAr: 'v31 — وقت ملخصك بيتعلم من فتحك وتجاهلك',
      ),
      const SizedBox(height: 24),
      const SukoonEditorialHeaderV28(
        eyebrow: 'سكون · الإصدار ٣١ · صبح أذكى',
        title: 'الملخص ييجي في وقتك، والقاعدة تتجرب أسبوع قبل ما تتطبق',
        lede:
            'بيانات تجريبية معلنة: فتحت العروض ٧:٣٠ وتجاهلتها ٩:١٥، '
            'فالمكتبة بتقترح وقتًا وتحاكي أثر القاعدة ٧ أيام.',
        numeral: '31',
      ),
      const SizedBox(height: 24),
      SukoonSummaryTimeSuggestionCard(
        suggestion: suggestion,
        onApply: () => _snack(context, 'اتطبق وقت الملخص المقترح'),
        onKeepCurrent: () => _snack(context, 'فضل الوقت الحالي زي ما هو'),
      ),
      const SizedBox(height: 16),
      SukoonRuleWeekSimulationCard(
        simulation: simulation,
        onApply: () => _snack(context, 'اتطبقت القاعدة بعد المحاكاة'),
        onKeepCurrent: () => _snack(context, 'ما اتطبقش حاجة'),
      ),
    ]);
  }
}

/// Duet verse/chorus segment alignment.
class V31DuetScreen extends StatelessWidget {
  const V31DuetScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final alignment = const SukoonDuetSegmentAligner().align(
      <SukoonDuetSegmentInput>[
        const SukoonDuetSegmentInput(
          id: 'verse',
          labelAr: 'الكوبليه',
          kind: SukoonDuetSegmentKind.verse,
          referenceStartMs: 0,
          referenceEndMs: 10000,
          referenceOnsetsMs: <double>[0, 1000, 2000, 3000, 4000],
          guestOnsetsMs: <double>[120, 1120, 2120, 3120, 4120],
        ),
        const SukoonDuetSegmentInput(
          id: 'chorus',
          labelAr: 'اللازمة',
          kind: SukoonDuetSegmentKind.chorus,
          referenceStartMs: 10000,
          referenceEndMs: 20000,
          referenceOnsetsMs: <double>[10000, 11000, 12000, 13000],
          guestOnsetsMs: <double>[10180, 11190, 12200, 13210],
        ),
      ],
    );
    return _page(<Widget>[
      const SukoonIslandPillV28(
        textAr: 'v31 — كل جزء من الأغنية له إزاحته ودرجته',
      ),
      const SizedBox(height: 24),
      const SukoonEditorialHeaderV28(
        eyebrow: 'سكون · الإصدار ٣١ · دويتو',
        title: 'الكوبليه مظبوط واللازمة بتزحف، والأرقام بتقول',
        lede:
            'بدايات تجريبية معلنة من التطبيق؛ المكتبة بتحسب الإزاحة '
            'والانجراف لكل جزء وبتصدّر خطًا مصححًا وWAV من عينات المضيف.',
        numeral: '31',
      ),
      const SizedBox(height: 24),
      SukoonDuetSegmentAlignmentCard(
        alignment: alignment,
        onExportTimeline: () => _snack(context, 'الخط المصحح جاهز للتصدير'),
      ),
    ]);
  }
}

/// Audience QR-H ticket + live clap island.
class V31AudienceScreen extends StatelessWidget {
  const V31AudienceScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final now = DateTime(2026, 12, 26, 20);
    final ticket = SukoonAudienceTicket.issue(
      ticketId: 't-31',
      roomId: 'room-7',
      holderLabelAr: 'سارة',
      issuedAt: DateTime(2026, 12, 26, 18),
      expiresAt: DateTime(2026, 12, 26, 23),
    );
    final island = SukoonLiveClapIsland(clock: () => now);
    for (int i = 0; i < 9; i++) {
      island.clap(memberId: 'm$i', at: now);
    }
    return _page(<Widget>[
      const SukoonIslandPillV28(
        textAr: 'v31 — تذكرة ببذرة ذهبية وتصفيق في الجزيرة',
      ),
      const SizedBox(height: 24),
      const SukoonEditorialHeaderV28(
        eyebrow: 'سكون · الإصدار ٣١ · جمهور صامت',
        title: 'تذكرة QR بتصحيح H وتصفيق حي من غير دوشة',
        lede:
            'التذكرة فيها بصمة وانتهاء، والتلاعب بيتلقط قبل فحص '
            'الانتهاء؛ والتصفيق له حد معدل وبيهدا لوحده.',
        numeral: '31',
      ),
      const SizedBox(height: 24),
      SukoonAudienceTicketCard(
        ticket: ticket,
        verification: sukoonVerifyAudienceTicket(ticket.payload, at: now),
      ),
      const SizedBox(height: 16),
      SukoonLiveClapIslandCard(
        island: island,
        at: now,
        onClap: () => _snack(context, 'وصل تصفيقك للجزيرة'),
      ),
    ]);
  }
}

/// Health/travel/food project templates.
class V31TemplatesScreen extends StatelessWidget {
  const V31TemplatesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final projects = SukoonTemplatesV31.generateAll();
    return _page(<Widget>[
      const SukoonIslandPillV28(
        textAr: 'v31 — قوالب صحة وسفر وطعام من الكيتس نفسها',
      ),
      const SizedBox(height: 24),
      const SukoonEditorialHeaderV28(
        eyebrow: 'سكون · الإصدار ٣١ · قوالب',
        title: '٣ مشاريع كاملة، كل واحد ٢٢ ملفًا وفحص نشر',
        lede:
            'pubspec مثبّت على v31.0.0 وأيقونات حقيقية وحسابات '
            'دقيقة بالقرش، وZIP حتمي جاهز.',
        numeral: '31',
      ),
      const SizedBox(height: 24),
      SukoonTemplatesCardV31(
        projects: projects,
        onTemplateTap: (p) =>
            _snack(context, 'قالب ${p.name} جاهز كمشروع كامل'),
      ),
    ]);
  }
}

/// v31 hub leading the demo.
class V31HubScreen extends StatelessWidget {
  const V31HubScreen({super.key, this.extraTiles = const <Widget>[]});
  final List<Widget> extraTiles;

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    final edu = sukoonEducationSampleV31();
    final fin = sukoonFinanceSampleV31();
    final prod = sukoonProductivitySampleV31();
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
              textAr: 'v31 — تعليم ومالية وإنتاجية: دفاتر بتتفاعل',
            ),
            const SizedBox(height: 24),
            const SukoonEditorialHeaderV28(
              eyebrow: 'سكون · الإصدار ٣١ · ضد السلوب',
              title: '٣ كيتس جديدة وصبح يتعلم ودويتو بالأجزاء',
              lede:
                  'كل رقم بيتحسب من حالته: تقدم بالألف، ميزانية '
                  'بالقرش، ومهام بأولويات موزونة.',
              numeral: '31',
            ),
            const SizedBox(height: 24),
            SukoonHeroTileV28(
              label: 'تقدم التعليم التجريبي',
              value: sukoonFormatPermilleArV31(edu.overallPermille),
              caption: 'دروس واختبار موزون وطابور مراجعة — اضغط تفتح الكيت',
              onTap: () =>
                  _push(context, 'كيت التعليم', const V31EducationScreen()),
            ),
            const SizedBox(height: 28),
            row(
              '01',
              'كيت التعليم — فاتح',
              sukoonFormatPermilleArV31(edu.overallPermille),
              'دروس واختبار ومراجعة مجدولة',
              const V31EducationScreen(),
            ),
            row(
              '02',
              'كيت المالية — فاتح',
              sukoonFormatPermilleArV31(fin.savingsGoal.progressPermille),
              'ميزانية بالقرش وحصص مجموعها ١٠٠٪ وهدف ادخار',
              const V31FinanceScreen(),
            ),
            row(
              '03',
              'كيت الإنتاجية — داكن',
              sukoonFormatPermilleArV31(prod.completionPermille),
              'مهام وكانبان وجلسات تركيز',
              const V31ProductivityScreen(dark: true),
            ),
            row(
              '04',
              'وقت ملخص شخصي ومحاكاة أسبوع',
              '٧ أيام',
              'القاعدة تتجرب قبل ما تتطبق، والعاجل يوصل دايمًا',
              const V31MorningScreen(),
            ),
            row(
              '05',
              'محاذاة دويتو بالأجزاء',
              'كوبليه ولازمة',
              'إزاحة وانجراف ودرجة لكل جزء وتصدير WAV',
              const V31DuetScreen(),
            ),
            row(
              '06',
              'تذكرة جمهور وتصفيق حي',
              'QR-H',
              'بذرة ذهبية في قلب الكود وجزيرة تصفيق',
              const V31AudienceScreen(),
            ),
            row(
              '07',
              'قوالب صحة وسفر وطعام',
              '٢٢ ملفًا',
              'ثلاثة مشاريع كاملة وفحص ما قبل نشر',
              const V31TemplatesScreen(),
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
