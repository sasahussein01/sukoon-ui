import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v34 demo — finance/productivity templates completing
// the kit map 12/12, morning cap linked to actual summary time +
// week simulation, measured karaoke word timing + linked DAW,
// seat price zones + waitlist + batch entry, slop history v34
// measurement run. Solid surfaces, glass only in island pills,
// one sage accent, gold seed micro only, Arabic line-height 1.8,
// no letter-spacing on Arabic. Sample data is declared sample.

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

/// Finance + productivity templates, kit map 12/12.
class V34TemplatesScreen extends StatelessWidget {
  const V34TemplatesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final projects = SukoonTemplatesV34.generateAll();
    return _page(<Widget>[
      const SukoonIslandPillV28(
        textAr: 'v34 — مالية وإنتاجية: خريطة الكيتس ١٢ من ١٢',
      ),
      const SizedBox(height: 24),
      const SukoonEditorialHeaderV28(
        eyebrow: 'سكون · الإصدار ٣٤ · قوالب',
        title: 'آخر قالبين، وكل كيت بقى له مشروع كامل',
        lede:
            'pubspec مثبّت على v34.0.0 وأيقونات حقيقية وحسابات '
            'دقيقة: حصص مالية مجموعها ١٠٠٠٠ بالضبط وإنجاز '
            'إنتاجية موزون بالأولوية.',
        numeral: '34',
      ),
      const SizedBox(height: 24),
      SukoonTemplatesCardV34(
        projects: projects,
        onTemplateTap: (t) =>
            _snack(context, 'قالب ${t.labelAr} جاهز كمشروع كامل'),
      ),
    ]);
  }
}

/// Kit map registry 12/12.
class V34KitMapScreen extends StatelessWidget {
  const V34KitMapScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return _page(<Widget>[
      const SukoonIslandPillV28(
        textAr: 'v34 — ١٢ كيتًا و١٢ قالبًا، من غير فجوات',
      ),
      const SizedBox(height: 24),
      const SukoonEditorialHeaderV28(
        eyebrow: 'سكون · الإصدار ٣٤ · خريطة الكيتس',
        title: 'خريطة مكتملة: كل كيت له قالب مشروع',
        lede:
            'من صحة v30 لعقارات v33، والمالية والإنتاجية اتقفلوا '
            'في v34 — السجل بيتحقق ضد الكتالوجات الحقيقية.',
        numeral: '12/12',
      ),
      const SizedBox(height: 24),
      const SizedBox(height: 1500, child: SukoonKitMapCardV34()),
    ]);
  }
}

/// Morning cap linked to actual summary time + week simulation.
class V34MorningScreen extends StatelessWidget {
  const V34MorningScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return _page(<Widget>[
      const SukoonIslandPillV28(
        textAr: 'v34 — السقف مربوط بوقت ملخصك الفعلي',
      ),
      const SizedBox(height: 24),
      const SukoonEditorialHeaderV28(
        eyebrow: 'سكون · الإصدار ٣٤ · صبح يتعلم',
        title: 'حد مربوط بالواقع ومحاكاة أسبوع قبل التطبيق',
        lede:
            'بيانات تجريبية معلنة: الحد الفعلي ما يعديش ١١ الصبح '
            'ولا وقتك الفعلي، والمحاكاة توقع معلن ما بيطبقش '
            'حاجة، والعاجل يوصل فورًا دايمًا.',
        numeral: '34',
      ),
      const SizedBox(height: 24),
      SukoonMorningWeekCardV34(
        plan: SukoonLinkedMorningCapPlanV34.demo(),
        simulation: SukoonMorningWeekSimulationV34.demo(),
        onApplyCap: () => _snack(context, 'اتطبق الحد المقترح'),
        onKeepCap: () => _snack(context, 'فضل الحد زي ما هو'),
      ),
    ]);
  }
}

/// Measured karaoke word timing + linked DAW export.
class V34KaraokeScreen extends StatelessWidget {
  const V34KaraokeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return _page(<Widget>[
      const SukoonIslandPillV28(
        textAr: 'v34 — توقيت كلمات مقاس، والتقدير معلّم كتقدير',
      ),
      const SizedBox(height: 24),
      const SukoonEditorialHeaderV28(
        eyebrow: 'سكون · الإصدار ٣٤ · دويتو',
        title: 'كلمات بتوقيت المضيف وملفات صوت مربوطة',
        lede:
            'التوقيت المقاس بيتحقق منه سطر سطر، واللي يفشل يفضل '
            'تقدير معلّم بسبب عربي؛ وتصدير DAW بمسارات المضيف '
            'نفسها — المكتبة ما بتخترعش صوت.',
        numeral: '34',
      ),
      const SizedBox(height: 24),
      SukoonMeasuredKaraokeCardV34(
        result: SukoonMeasuredKaraokeResultV34.demo(),
        linkedDaw: SukoonLinkedDawProjectV34.demo(),
        onExportDaw: () => _snack(context, 'مشروع DAW المربوط جاهز'),
      ),
    ]);
  }
}

/// Seat price zones + waitlist + batch entry.
class V34SeatsScreen extends StatelessWidget {
  const V34SeatsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return _page(<Widget>[
      const SukoonIslandPillV28(
        textAr: 'v34 — مناطق أسعار وقائمة انتظار عادلة',
      ),
      const SizedBox(height: 24),
      const SukoonEditorialHeaderV28(
        eyebrow: 'سكون · الإصدار ٣٤ · جمهور ومقاعد',
        title: 'سعر كل منطقة بالقرش، والانتظار بترتيب عادل',
        lede:
            'اللي بره المناطق بسعر الخريطة ومعلّم، والعرض بيحجز '
            'مقاعد حقيقية وبينتهي بوقته، والمسح الجماعي بيبلغ '
            'عن كل تذكرة من غير ما يقف عند أول رفض.',
        numeral: '34',
      ),
      const SizedBox(height: 24),
      SukoonSeatZonesWaitlistCardV34(
        zonePlan: SukoonSeatPriceZonePlanV34.demo(),
        onJoinWaitlist: () => _snack(context, 'انضميت لقائمة الانتظار'),
      ),
    ]);
  }
}

/// Slop history v34 measurement run.
class V34SlopScreen extends StatelessWidget {
  const V34SlopScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return _page(<Widget>[
      const SukoonIslandPillV28(
        textAr: 'v34 — أول قياس سلوب بيقارن بإصدار قبله',
      ),
      const SizedBox(height: 24),
      const SukoonEditorialHeaderV28(
        eyebrow: 'سكون · الإصدار ٣٤ · ضد السلوب',
        title: 'قياس حقيقي واتجاهات من غير تدهور وهمي',
        lede:
            'نقاط الأساس التقديرية بره حساب الاتجاه، والملفات '
            'الجديدة «غير كافية» بصراحة، والتنبيه من قياسات '
            'حقيقية بس عبر الإصدارات.',
        numeral: '34',
      ),
      const SizedBox(height: 24),
      SukoonSlopHistoryLedgerCardV34(
        ledger: SukoonSlopHistoryLedgerV34.demo(),
      ),
    ]);
  }
}

/// v34 hub leading the demo.
class V34HubScreen extends StatelessWidget {
  const V34HubScreen({super.key, this.extraTiles = const <Widget>[]});
  final List<Widget> extraTiles;

  @override
  Widget build(BuildContext context) {
    const palette = SukoonV28Palette.light;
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
              textAr: 'v34 — خريطة الكيتس اكتملت ١٢ من ١٢',
            ),
            const SizedBox(height: 24),
            const SukoonEditorialHeaderV28(
              eyebrow: 'سكون · الإصدار ٣٤ · ضد السلوب',
              title: 'قالبا مالية وإنتاجية وصبح مربوط بالواقع',
              lede:
                  'كل رقم بيتحسب من حالته: حصص مجموعها ١٠٠٠٠، '
                  'حد صبح ما يعديش ١١، وسعر منطقة بالقرش.',
              numeral: '34',
            ),
            const SizedBox(height: 24),
            SukoonHeroTileV28(
              label: 'تغطية قوالب الكيتس',
              value: SukoonKitMapV34.coverageLabel,
              caption: 'مالية وإنتاجية قفلوا الخريطة — اضغط تفتح',
              onTap: () =>
                  _push(context, 'قوالب v34', const V34TemplatesScreen()),
            ),
            const SizedBox(height: 28),
            row(
              '01',
              'قالبا مالية وإنتاجية',
              'مشروعان كاملان',
              'حصص بالضبط وإنجاز موزون وأيقونات حقيقية',
              const V34TemplatesScreen(),
            ),
            row(
              '02',
              'خريطة الكيتس ١٢ من ١٢',
              'مكتملة',
              'سجل متحقق ضد كتالوجات v30 لحد v34',
              const V34KitMapScreen(),
            ),
            row(
              '03',
              'صبح مربوط بوقتك ومحاكاة أسبوع',
              'توقع معلن',
              'المحاكاة ما بتطبقش، والعاجل يوصل دايمًا',
              const V34MorningScreen(),
            ),
            row(
              '04',
              'كاراوكي مقاس وDAW مربوط',
              'كلمة كلمة',
              'المقاس متحقق منه والتقدير معلّم',
              const V34KaraokeScreen(),
            ),
            row(
              '05',
              'مناطق أسعار وانتظار ومسح جماعي',
              'بالقرش',
              'عرض بينتهي بوقته وترتيب عادل',
              const V34SeatsScreen(),
            ),
            row(
              '06',
              'قياس سلوب v34 واتجاهات',
              'قياس حقيقي',
              'أول مقارنة بإصدار مقاس قبله',
              const V34SlopScreen(),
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
