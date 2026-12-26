import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v27 demo screens — anti-slop everywhere: every legacy
// hub v11–v26 rebuilt as a ledger (archive), rejection prediction
// with a voice script, sleep debt wired into the morning + island,
// duet scheduling across time zones, weekly playlist deep link, and
// a project generator that hands over an actual ZIP with PNG icons.
// Solid surfaces, one sage accent, gold seed only, Arabic body
// line-height 1.8, no letter-spacing on Arabic, glass only in the
// island/dock. Demo is a catalog; the library is the product.

Widget _page(List<Widget> children) => SafeArea(
  child: ListView(
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
    children: children,
  ),
);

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

// Seeded demo data (fixed dates: screenshots must not drift) ---------------

SukoonRejectionPredictor _seededPredictor() {
  final SukoonRejectionPredictor p = SukoonRejectionPredictor(
    clock: () => DateTime(2026, 12, 26, 9),
  );
  for (int d = 1; d <= 12; d++) {
    final DateTime day = DateTime(2026, 12, 26).subtract(Duration(days: d));
    p.record(
      SukoonRejectionEvent(
        appId: 'المتجر',
        channelId: 'عروض',
        at: DateTime(day.year, day.month, day.day, 9),
        outcome: d.isEven
            ? SukoonNotificationOutcome.rejected
            : SukoonNotificationOutcome.dismissed,
      ),
    );
    p.record(
      SukoonRejectionEvent(
        appId: 'المتجر',
        channelId: 'عروض',
        at: DateTime(day.year, day.month, day.day, 19),
        outcome: SukoonNotificationOutcome.opened,
      ),
    );
    p.record(
      SukoonRejectionEvent(
        appId: 'الرسائل',
        channelId: 'العيلة',
        at: DateTime(day.year, day.month, day.day, 9),
        outcome: SukoonNotificationOutcome.opened,
      ),
    );
  }
  return p;
}

SukoonSleepDebt _seededSleepDebt() => SukoonSleepDebt(
  nights: <SukoonSleepNight>[
    for (int i = 0; i < 7; i++)
      SukoonSleepNight(
        date: DateTime(2026, 12, 20 + i),
        actualHours: <double>[7.5, 6.8, 7.1, 6.4, 7.9, 6.6, 6.9][i],
      ),
  ],
);

SukoonWeeklySharePlaylist _seededPlaylist() => SukoonWeeklySharePlaylist(
  titleAr: 'قائمة أسبوع الهدوء',
  weekLabelAr: 'أسبوع ٢٦ ديسمبر',
  tracks: const <SukoonShareTrack>[
    SukoonShareTrack(
      id: 't1',
      titleAr: 'بيانو الغروب',
      artistAr: 'سارة الحلبي',
      genreAr: 'بيانو',
      moodAr: 'هادئ',
      plays: 14,
      likes: 9,
      skips: 0,
      durationMinutes: 4.0,
    ),
    SukoonShareTrack(
      id: 't2',
      titleAr: 'مطر على الشباك',
      artistAr: 'ليان عمر',
      genreAr: 'أكوستيك',
      moodAr: 'دافئ',
      plays: 11,
      likes: 8,
      skips: 1,
      durationMinutes: 3.6,
    ),
    SukoonShareTrack(
      id: 't3',
      titleAr: 'قهوة الصباح',
      artistAr: 'فرقة النيل',
      genreAr: 'جاز خفيف',
      moodAr: 'صافي',
      plays: 9,
      likes: 7,
      skips: 0,
      durationMinutes: 5.2,
    ),
    SukoonShareTrack(
      id: 't4',
      titleAr: 'آخر قطار',
      artistAr: 'سارة الحلبي',
      genreAr: 'بيانو',
      moodAr: 'ليلي',
      plays: 8,
      likes: 6,
      skips: 2,
      durationMinutes: 4.4,
    ),
  ],
);

SukoonDuetScheduler _seededScheduler() => const SukoonDuetScheduler(
  singers: <SukoonDuetAvailability>[
    SukoonDuetAvailability(
      singerId: 'sara',
      nameAr: 'سارة القاهرة',
      utcOffsetMinutes: 120,
      windows: <(int, int, int)>[
        (4, 19 * 60, 22 * 60),
        (5, 19 * 60, 22 * 60),
        (6, 12 * 60, 22 * 60),
      ],
    ),
    SukoonDuetAvailability(
      singerId: 'omar',
      nameAr: 'عمر الرياض',
      utcOffsetMinutes: 180,
      windows: <(int, int, int)>[
        (4, 20 * 60, 23 * 60),
        (5, 20 * 60, 23 * 60),
        (6, 13 * 60, 23 * 60),
      ],
    ),
    SukoonDuetAvailability(
      singerId: 'layan',
      nameAr: 'ليان لندن',
      utcOffsetMinutes: 0,
      windows: <(int, int, int)>[
        (4, 17 * 60, 20 * 60),
        (5, 17 * 60, 20 * 60),
        (6, 10 * 60, 20 * 60),
      ],
    ),
  ],
);

// Hub ----------------------------------------------------------------------

class V27HubScreen extends StatelessWidget {
  const V27HubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SukoonRejectionPrediction prediction = _seededPredictor().predict(
      appId: 'المتجر',
      channelId: 'عروض',
      at: DateTime(2026, 12, 26, 9),
    );
    return _page(<Widget>[
      const SukoonEditorialHeader(
        eyebrow: 'سكون · الإصدار ٢٧',
        title: 'ضد السلوب في كل شاشة، مش الرئيسية بس',
        lede:
            '١٦ مركزًا قديمًا اتعاد بناؤه كدفتر: بطل واحد، سطور بأرقام، '
            'زجاج وظيفي للجزيرة والدوك، وسطح صلب في الباقي.',
        numeral: '27',
      ),
      const SizedBox(height: 24),
      SukoonAsymmetricTile(
        span: SukoonTileSpan.wide,
        label: 'احتمال رفض إشعار عروض ٩ الصبح',
        value: '${prediction.rejectionPercent}٪',
        caption: 'هيتأجل لـ٧ مساءً — هناك بتفتحه فعلًا',
        onTap: () => _push(context, 'توقع الرفض', const V27RejectionScreen()),
      ),
      const SizedBox(height: 12),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: SukoonAsymmetricTile(
              span: SukoonTileSpan.compact,
              label: 'مراكز اتعاد بناؤها',
              value: '١٦',
              caption: 'v11 لحد v26',
              onTap: () =>
                  _push(context, 'أرشيف المراكز', const V27ArchiveScreen()),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SukoonAsymmetricTile(
              span: SukoonTileSpan.tall,
              label: 'دين نوم الأسبوع',
              value: '٤٫٥ ساعة',
              caption: 'مربوط بملخص الصباح والجزيرة، وقيلولة محسوبة',
              onTap: () =>
                  _push(context, 'نوم وصباح', const V27SleepMorningScreen()),
            ),
          ),
        ],
      ),
      const SizedBox(height: 28),
      _navRow(
        context,
        '01',
        'توقع الرفض وشرح صوتي',
        'محول صوت',
        'القرار وعوامله، ونص يتقال بصوت الجهاز',
        const V27RejectionScreen(),
      ),
      _navRow(
        context,
        '02',
        'أرشيف المراكز v11–v26',
        'قبل / بعد',
        'كل مركز بدرجة سلوبه قبل وبعد الإصلاح',
        const V27ArchiveScreen(),
      ),
      _navRow(
        context,
        '03',
        'دين نوم وصباح وجزيرة',
        'مربوط',
        'سطر صباح واحد وموعد ليلة وقيلولة لحد ٣٠ دقيقة',
        const V27SleepMorningScreen(),
      ),
      _navRow(
        context,
        '04',
        'جدولة دويتو حية',
        '٣ مدن',
        'القاهرة والرياض ولندن على موعد واحد عادل',
        const V27DuetScreen(),
      ),
      _navRow(
        context,
        '05',
        'قائمة أسبوعية برابط',
        'رابط عميق',
        'مشاركة وفتح بحمولة موقعة وبتنتهي',
        const V27PlaylistScreen(),
      ),
      _navRow(
        context,
        '06',
        'مشروع ZIP وأيقونات PNG',
        'جاهز',
        'فحص بنيوي ببنود تعدي أو تقع بالاسم',
        const V27ProjectScreen(),
        last: true,
      ),
    ]);
  }

  Widget _navRow(
    BuildContext context,
    String index,
    String label,
    String value,
    String note,
    Widget screen, {
    bool last = false,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _push(context, label, screen),
      child: SukoonSpecimenRow(
        index: index,
        label: label,
        value: value,
        note: note,
        showHairline: !last,
      ),
    );
  }
}

// Archive: every legacy hub, before/after scores ---------------------------

class V27ArchiveScreen extends StatelessWidget {
  const V27ArchiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final int before = sukoonArchiveHubsV27.fold<int>(
      0,
      (int s, SukoonArchiveHubData h) => s + h.scoreBefore,
    );
    final int after = sukoonArchiveHubsV27.fold<int>(
      0,
      (int s, SukoonArchiveHubData h) => s + h.scoreAfter,
    );
    return _page(<Widget>[
      const SukoonEditorialHeader(
        eyebrow: 'أرشيف سكون · ضد السلوب',
        title: '١٦ مركزًا، درجة واحدة لكل مركز',
        lede:
            'اضغط أي سطر تشوف المركز بعد إعادة بنائه: بطل واحد، دفتر، '
            'سطح صلب، مميز sage والذهبي بذرة بس.',
        numeral: '16',
      ),
      const SizedBox(height: 24),
      SukoonAsymmetricTile(
        span: SukoonTileSpan.wide,
        label: 'مجموع درجات السلوب قبل / بعد',
        value: '$before ← $after',
        caption: 'من ٤٨٠ — بوابة الشحن: كل مركز ٥ أو أقل من ٣٠ بعد الإصلاح',
      ),
      const SizedBox(height: 28),
      for (int i = 0; i < sukoonArchiveHubsV27.length; i++)
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _push(
            context,
            'مركز v${sukoonArchiveHubsV27[i].version}',
            SukoonArchiveHubScreenV27(data: sukoonArchiveHubsV27[i]),
          ),
          child: SukoonSpecimenRow(
            index: 'v${sukoonArchiveHubsV27[i].version}',
            label: sukoonArchiveHubsV27[i].titleAr,
            value:
                '${sukoonArchiveHubsV27[i].scoreBefore} ← '
                '${sukoonArchiveHubsV27[i].scoreAfter}',
            note: sukoonArchiveHubsV27[i].mainFixAr,
            showHairline: i != sukoonArchiveHubsV27.length - 1,
          ),
        ),
    ]);
  }
}

// Feature screens ------------------------------------------------------------

class V27RejectionScreen extends StatefulWidget {
  const V27RejectionScreen({super.key});
  @override
  State<V27RejectionScreen> createState() => _V27RejectionScreenState();
}

class _V27RejectionScreenState extends State<V27RejectionScreen> {
  final SukoonRecordingVoiceAdapter _voice = SukoonRecordingVoiceAdapter();
  String? _spoken;

  @override
  Widget build(BuildContext context) {
    final SukoonRejectionPredictor predictor = _seededPredictor();
    final SukoonRejectionPrediction promo = predictor.predict(
      appId: 'المتجر',
      channelId: 'عروض',
      at: DateTime(2026, 12, 26, 9),
    );
    final SukoonRejectionPrediction family = predictor.predict(
      appId: 'الرسائل',
      channelId: 'العيلة',
      at: DateTime(2026, 12, 26, 9),
    );
    final SukoonRejectionPrediction urgent = predictor.predict(
      appId: 'المتجر',
      channelId: 'عروض',
      urgency: SukoonNotificationUrgency.urgent,
      at: DateTime(2026, 12, 26, 9),
    );
    final SukoonVoiceExplanation voice = SukoonVoiceExplanation(
      adapter: _voice,
    );
    return _page(<Widget>[
      const SukoonEditorialHeader(
        eyebrow: 'إشعارات · توقع الرفض',
        title: 'قبل ما يزعجك، بنحسب هترفضه ولا لأ',
        lede:
            'من ١٢ يوم تاريخ: عروض ٩ الصبح بتترفض، و٧ مساءً بتتفتح. '
            'العاجل يوصل دايمًا مهما قال النموذج.',
        numeral: '09',
      ),
      const SizedBox(height: 24),
      SukoonRejectionPredictionCard(
        prediction: promo,
        voiceScriptAr: voice.scriptFor(promo),
        onSpeak: () async {
          final String script = await voice.explain(promo);
          setState(() => _spoken = script);
        },
      ),
      if (_spoken != null) ...<Widget>[
        const SizedBox(height: 12),
        SukoonSpecimenRow(
          index: 'صوت',
          label: 'اتقال عبر المحول',
          value: '${_voice.spokenScripts.length} مرة',
          note: _spoken,
          showHairline: false,
        ),
      ],
      const SizedBox(height: 28),
      SukoonSpecimenRow(
        index: '01',
        label: 'رسائل العيلة ٩ الصبح',
        value: '${family.rejectionPercent}٪ رفض',
        note: family.headlineAr,
      ),
      SukoonSpecimenRow(
        index: '02',
        label: 'عروض عاجلة ٩ الصبح',
        value: '${urgent.rejectionPercent}٪ رفض',
        note: urgent.headlineAr,
        showHairline: false,
      ),
    ]);
  }
}

class V27SleepMorningScreen extends StatelessWidget {
  const V27SleepMorningScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SukoonMorningSleepSummary summary = SukoonMorningSleepLink(
      sleepDebt: _seededSleepDebt(),
    ).summarize(morning: DateTime(2026, 12, 26, 7));
    return _page(<Widget>[
      const SukoonEditorialHeader(
        eyebrow: 'نوم · صباح · جزيرة',
        title: 'دين النوم بقى أول سطر في صباحك',
        lede:
            '٧ ليالي بمتوسط ٧٫١ ساعة: الدين محسوب، وموعد الليلة '
            'بيتقدم ١٥ دقيقة بس، والقيلولة ليها سقف.',
        numeral: '07',
      ),
      const SizedBox(height: 24),
      SukoonMorningSleepCard(summary: summary),
      const SizedBox(height: 28),
      const SukoonSpecimenRow(
        index: '01',
        label: 'الجزيرة تظهر إمتى؟',
        value: 'دين نص ساعة أو أكتر',
        note: 'أقل من كده الجزيرة ساكتة — الهدوء هو الافتراضي',
      ),
      const SukoonSpecimenRow(
        index: '02',
        label: 'سقف القيلولة',
        value: '٣٠ دقيقة',
        note: 'وقبل ٣ العصر، عشان ما تبوّظش نوم الليلة',
        showHairline: false,
      ),
    ]);
  }
}

class V27DuetScreen extends StatelessWidget {
  const V27DuetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SukoonDuetScheduler scheduler = _seededScheduler();
    final List<SukoonDuetSlot> slots = scheduler.propose(
      fromUtc: DateTime.utc(2026, 12, 26, 10),
    );
    final Map<String, SukoonDuetPart> parts = scheduler.rotateParts(1);
    final Map<String, String> names = <String, String>{
      'sara': 'سارة',
      'omar': 'عمر',
      'layan': 'ليان',
    };
    return _page(<Widget>[
      const SukoonEditorialHeader(
        eyebrow: 'دويتو · جدولة حية',
        title: '٣ مدن، موعد بروفة واحد',
        lede:
            'سارة القاهرة وعمر الرياض وليان لندن: النوافذ بتتحول '
            'لوقت كل واحد، والأدوار بتتناوب بعدالة.',
        numeral: '03',
      ),
      const SizedBox(height: 24),
      SukoonDuetScheduleCard(
        slots: slots,
        live: SukoonDuetLiveSnapshot(
          onlineSingerIds: const <String>{'sara', 'omar'},
          latencyMsBySinger: const <String, int>{'sara': 38, 'omar': 96},
          at: DateTime(2026, 12, 26, 18),
        ),
        partsAr: <String, String>{
          for (final MapEntry<String, SukoonDuetPart> e in parts.entries)
            names[e.key] ?? e.key: e.value.labelAr,
        },
      ),
      const SizedBox(height: 28),
      const SukoonSpecimenRow(
        index: '01',
        label: 'محول حي',
        value: 'حضور وتأخير',
        note: 'الشبكة الحقيقية من تطبيقك — المكتبة بتقرأ لقطة بس',
        showHairline: false,
      ),
    ]);
  }
}

class V27PlaylistScreen extends StatefulWidget {
  const V27PlaylistScreen({super.key});
  @override
  State<V27PlaylistScreen> createState() => _V27PlaylistScreenState();
}

class _V27PlaylistScreenState extends State<V27PlaylistScreen> {
  String? _opened;

  @override
  Widget build(BuildContext context) {
    final SukoonWeeklySharePlaylist playlist = _seededPlaylist();
    final DateTime issued = DateTime(2026, 12, 26, 18);
    final String link = SukoonPlaylistDeepLink.encode(
      playlist,
      issuedAt: issued,
    );
    return _page(<Widget>[
      const SukoonEditorialHeader(
        eyebrow: 'موسيقى · رابط عميق',
        title: 'قائمة الأسبوع في رابط واحد',
        lede:
            '٤ أغاني، ١٧ دقيقة، حمولة موقعة ببصمة وبتنتهي بعد ١٤ يوم. '
            'الفتح تحقق وفك بس — من غير سيرفر.',
        numeral: '04',
      ),
      const SizedBox(height: 24),
      SukoonPlaylistDeepLinkCard(
        playlist: playlist,
        link: link,
        onShare: () {
          final SukoonPlaylistOpenResult result = SukoonPlaylistDeepLink.open(
            link,
            now: DateTime(2026, 12, 27, 9),
          );
          setState(() => _opened = result.messageAr);
        },
      ),
      if (_opened != null) ...<Widget>[
        const SizedBox(height: 12),
        SukoonSpecimenRow(
          index: 'فتح',
          label: 'نتيجة فتح الرابط',
          value: 'اتحقق',
          note: _opened,
          showHairline: false,
        ),
      ],
      const SizedBox(height: 28),
      const SukoonSpecimenRow(
        index: '01',
        label: 'رابط ناقص أو متعدل',
        value: 'يترفض',
        note: 'البصمة بتكشف القطع في تطبيقات المحادثة',
      ),
      const SukoonSpecimenRow(
        index: '02',
        label: 'رابط منتهي',
        value: '١٤ يوم',
        note: 'القائمة الأسبوعية بتتجدد، فالرابط القديم بيقول كده',
        showHairline: false,
      ),
    ]);
  }
}

class V27ProjectScreen extends StatelessWidget {
  const V27ProjectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SukoonProjectPackageV27 package = SukoonProjectPackagerV27.generate(
      const SukoonProjectRecipeSpec(
        appNameAr: 'هدوء',
        appNameEn: 'Hedoo',
        packageId: 'com.example.hedoo',
        kits: <SukoonProjectKit>[
          SukoonProjectKit.music,
          SukoonProjectKit.health,
        ],
      ),
    );
    final SukoonBuildCheckReport report = SukoonProjectBuildCheck.check(
      package,
    );
    return _page(<Widget>[
      const SukoonEditorialHeader(
        eyebrow: 'استوديو · مشروع جاهز',
        title: 'ZIP حقيقي وأيقونات PNG حقيقية',
        lede:
            'مش خريطة ملفات: أرشيف يفتح في أي أداة، ٦ أيقونات '
            'بمقاسات أندرويد، وسكون مثبّتة على v27.0.0.',
        numeral: '06',
      ),
      const SizedBox(height: 24),
      SukoonProjectPackageCard(package: package, report: report),
      const SizedBox(height: 28),
      const SukoonSpecimenRow(
        index: '01',
        label: 'حد الفحص بصراحة',
        value: 'بنيوي',
        note: 'التحليل الحقيقي بأداة tool/ على المشروع المفكوك',
        showHairline: false,
      ),
    ]);
  }
}
