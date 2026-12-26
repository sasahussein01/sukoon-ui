import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v32 demo — social/commerce/media interactive ledger kits,
// sleep-debt-linked morning summary + voice + month rule simulation,
// duet auto section alignment from lyrics + multitrack manifest,
// audience seat tickets + offline check-in ledger, social/commerce/
// media project templates. Solid surfaces, glass only in island
// pills, one sage accent, gold seed micro only, Arabic line-height
// 1.8, no letter-spacing on Arabic. Sample data is declared sample
// data from the library factories.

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

class V32SocialScreen extends StatelessWidget {
  const V32SocialScreen({super.key, this.dark = false});
  final bool dark;
  @override
  Widget build(BuildContext context) =>
      SukoonSocialKitV32(dark: dark, onEventAr: (m) => _snack(context, m));
}

class V32CommerceScreen extends StatelessWidget {
  const V32CommerceScreen({super.key, this.dark = false});
  final bool dark;
  @override
  Widget build(BuildContext context) =>
      SukoonCommerceKitV32(dark: dark, onEventAr: (m) => _snack(context, m));
}

class V32MediaScreen extends StatelessWidget {
  const V32MediaScreen({super.key, this.dark = false});
  final bool dark;
  @override
  Widget build(BuildContext context) =>
      SukoonMediaKitV32(dark: dark, onEventAr: (m) => _snack(context, m));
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

/// Morning summary linked to sleep debt + voice + month simulation.
class V32MorningScreen extends StatelessWidget {
  const V32MorningScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return _page(<Widget>[
      const SukoonIslandPillV28(
        textAr: 'v32 — نومك القليل بيأخر ملخص الصبح، مش بيلغيه',
      ),
      const SizedBox(height: 24),
      const SukoonEditorialHeaderV28(
        eyebrow: 'سكون · الإصدار ٣٢ · صبح ونوم',
        title: 'دين النوم يحرّك وقت الملخص، والقاعدة تتجرب شهر',
        lede:
            'بيانات تجريبية معلنة: التأخير بدرجات دين النوم وبسقف '
            'معلن، والعاجل يوصل فورًا وما يستناش الملخص أبدًا، '
            'ومحاكاة الشهر توقع معلن مش شهر حصل فعلًا.',
        numeral: '32',
      ),
      const SizedBox(height: 24),
      SukoonSleepLinkedSummaryCardV32(
        plan: SukoonSleepLinkedSummaryPlanV32.demo(),
        onApply: () => _snack(context, 'اتطبق وقت الملخص المرتبط بالنوم'),
        onKeepBase: () => _snack(context, 'فضل الوقت الأساسي زي ما هو'),
      ),
      const SizedBox(height: 16),
      SukoonMorningVoiceSummaryCardV32(
        summary: SukoonMorningVoiceSummaryV32.demo(),
        onSpeak: () => _snack(context, 'النطق من محوّل التطبيق المضيف'),
      ),
      const SizedBox(height: 16),
      SukoonRuleMonthSimulationCardV32(
        simulation: SukoonRuleMonthSimulationV32.demo(),
        onApply: () => _snack(context, 'اتطبقت القاعدة بعد محاكاة الشهر'),
        onKeepCurrent: () => _snack(context, 'ما اتطبقش حاجة'),
      ),
    ]);
  }
}

/// Duet auto section alignment from lyrics + multitrack manifest.
class V32DuetScreen extends StatelessWidget {
  const V32DuetScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return _page(<Widget>[
      const SukoonIslandPillV28(
        textAr: 'v32 — الكلمات نفسها بتقسم الأغنية لأجزاء',
      ),
      const SizedBox(height: 24),
      const SukoonEditorialHeaderV28(
        eyebrow: 'سكون · الإصدار ٣٢ · دويتو',
        title: 'الكوبليه واللازمة بيتلقطوا من الكلمات، والنقرات تتوزع',
        lede:
            'كلمات ونقرات تجريبية معلنة؛ كل جزء له إزاحته ودرجته، '
            'والمسارات بتتصدّر بملف WAV من عينات المضيف بس — '
            'المكتبة ما بتسجلش ولا بتخترع صوت.',
        numeral: '32',
      ),
      const SizedBox(height: 24),
      SukoonLyricsAlignmentCardV32(
        alignment: SukoonLyricsAlignmentV32.demo(),
        onExportManifest: () => _snack(context, 'بيان المسارات جاهز'),
      ),
      const SizedBox(height: 16),
      SukoonMultitrackManifestCardV32(
        manifest: SukoonMultitrackManifestV32.demo(),
        onExport: () => _snack(context, 'المسارات جاهزة للتصدير'),
      ),
    ]);
  }
}

/// Audience seat tickets + offline check-in ledger.
class V32AudienceScreen extends StatelessWidget {
  const V32AudienceScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final ticket = SukoonSeatTicketV32.demo();
    return _page(<Widget>[
      const SukoonIslandPillV28(
        textAr: 'v32 — مقعدك مكتوب في التذكرة، والدخول يشتغل أوفلاين',
      ),
      const SizedBox(height: 24),
      const SukoonEditorialHeaderV28(
        eyebrow: 'سكون · الإصدار ٣٢ · جمهور ومقاعد',
        title: 'تذكرة بمقعد وصف، ودفتر دخول يزامن بعدين',
        lede:
            'البصمة بتلقط التلاعب بس مش توقيع؛ والدخول الأول '
            'بيكسب عند المزامنة، والتكرار بيترفض بسبب عربي '
            'بيسمي أول سجل.',
        numeral: '32',
      ),
      const SizedBox(height: 24),
      SukoonSeatTicketCardV32(
        ticket: ticket,
        verification: sukoonVerifySeatTicketV32(
          ticket.payload,
          at: DateTime(2026, 12, 26, 20),
        ),
        onShare: () => _snack(context, 'التذكرة جاهزة للمشاركة'),
      ),
      const SizedBox(height: 16),
      SukoonCheckInLedgerCardV32(
        ledger: SukoonCheckInLedgerV32.demo(),
        mergeResult: SukoonCheckInLedgerV32.demoMerge(),
      ),
    ]);
  }
}

/// Social/commerce/media project templates.
class V32TemplatesScreen extends StatelessWidget {
  const V32TemplatesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final projects = SukoonTemplatesV32.generateAll();
    return _page(<Widget>[
      const SukoonIslandPillV28(
        textAr: 'v32 — قوالب اجتماعي وتجارة وإعلام من الكيتس نفسها',
      ),
      const SizedBox(height: 24),
      const SukoonEditorialHeaderV28(
        eyebrow: 'سكون · الإصدار ٣٢ · قوالب',
        title: '٣ مشاريع كاملة، كل واحد ٢٢ ملفًا وفحص نشر',
        lede:
            'pubspec مثبّت على v32.0.0 وأيقونات حقيقية وحسابات '
            'دقيقة بالقرش، وZIP حتمي جاهز.',
        numeral: '32',
      ),
      const SizedBox(height: 24),
      SukoonTemplatesCardV32(
        projects: projects,
        onTemplateTap: (p) =>
            _snack(context, 'قالب ${p.labelAr} جاهز كمشروع كامل'),
      ),
    ]);
  }
}

/// v32 hub leading the demo.
class V32HubScreen extends StatelessWidget {
  const V32HubScreen({super.key, this.extraTiles = const <Widget>[]});
  final List<Widget> extraTiles;

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
    final social = sukoonSocialSampleV32();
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
              textAr: 'v32 — اجتماعي وتجارة وإعلام: دفاتر بتتفاعل',
            ),
            const SizedBox(height: 24),
            const SukoonEditorialHeaderV28(
              eyebrow: 'سكون · الإصدار ٣٢ · ضد السلوب',
              title: '٣ كيتس جديدة وصبح مرتبط بالنوم ودويتو من الكلمات',
              lede:
                  'كل رقم بيتحسب من حالته: عدّادات مشتقة، سلة '
                  'بالقرش، وقائمة تشغيل بموضع بالثانية.',
              numeral: '32',
            ),
            const SizedBox(height: 24),
            SukoonHeroTileV28(
              label: 'منشورات محفوظة في العينة',
              value: sukoonFormatPermilleArV32(social.savedPermille),
              caption: 'متابعة وإعجاب وحفظ وتعليقات — اضغط تفتح الكيت',
              onTap: () =>
                  _push(context, 'كيت اجتماعي', const V32SocialScreen()),
            ),
            const SizedBox(height: 28),
            row(
              '01',
              'كيت اجتماعي — فاتح',
              sukoonFormatPermilleArV32(social.savedPermille),
              'منشورات ومتابعة وملحن بتحقق صادق',
              const V32SocialScreen(),
            ),
            row(
              '02',
              'كيت تجارة — فاتح',
              'بالقرش',
              'سلة وكوبون وشحن وضريبة وطلب مجمّد الأسعار',
              const V32CommerceScreen(),
            ),
            row(
              '03',
              'كيت إعلام — داكن',
              'قائمة تشغيل',
              'تشغيل وتنزيلات وتكرار وخلط حتمي',
              const V32MediaScreen(dark: true),
            ),
            row(
              '04',
              'صبح مرتبط بدين النوم ومحاكاة شهر',
              '٣٠ يومًا',
              'الملخص يتأخر بهدوء، والعاجل يوصل دايمًا',
              const V32MorningScreen(),
            ),
            row(
              '05',
              'محاذاة دويتو من الكلمات',
              'كوبليه ولازمة',
              'تقسيم تلقائي ومسارات متعددة للتصدير',
              const V32DuetScreen(),
            ),
            row(
              '06',
              'تذاكر مقاعد ودخول أوفلاين',
              'QR-H',
              'صف ومقعد في التذكرة ودفتر يزامن بعدين',
              const V32AudienceScreen(),
            ),
            row(
              '07',
              'قوالب اجتماعي وتجارة وإعلام',
              '٢٢ ملفًا',
              'ثلاثة مشاريع كاملة وفحص ما قبل نشر',
              const V32TemplatesScreen(),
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
