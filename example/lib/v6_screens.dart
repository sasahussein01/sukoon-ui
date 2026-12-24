import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v6 demo screens: visual flagship + elevation pack.

class _Sub extends StatelessWidget {
  const _Sub(this.title, this.body);
  final String title;
  final Widget body;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
          children: [body],
        ),
      ),
    );
  }
}

class _HubTile extends StatelessWidget {
  const _HubTile(this.icon, this.title, this.subtitle, this.screen);
  final SukoonIconName icon;
  final String title;
  final String subtitle;
  final Widget screen;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SukoonMaterialCard(
      material: SukoonMaterial.frosted,
      padding: const EdgeInsets.all(16),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => _Sub(title, screen)),
      ),
      child: Row(
        children: [
          SukoonIconContainer(
            variant: SukoonIconContainerVariant.gradient,
            child: SukoonIcon(icon, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleSmall),
                Text(subtitle, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded,
              color: theme.colorScheme.onSurfaceVariant),
        ],
      ),
    );
  }
}

class ElevationScreen extends StatelessWidget {
  const ElevationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 130),
        children: [
          Row(
            children: [
              Text('الارتقاء', style: theme.textTheme.headlineMedium),
              const SizedBox(width: 8),
              const SukoonSeedDot(size: 9),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'حزمة v6: ويدجت، ستاندباي، مركز تحكم، قفل، دفع، كاميرا وأكثر',
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 18),
          SukoonMaterialCard(
            material: SukoonMaterial.glossy,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('ألوان أورورا ولؤلؤي ومنتصف الليل',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text(
                  'تسعة ثيمات، أربع خامات، و٤٢ أيقونة بذرة أصلية',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 13),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    for (final preset in const [
                      SukoonPreset.aurora,
                      SukoonPreset.pearl,
                      SukoonPreset.midnight,
                    ])
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: Chip(
                          avatar: CircleAvatar(
                              backgroundColor: preset.seed, radius: 7),
                          label: Text(preset.arabicLabel),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const _HubTile(SukoonIconName.home, 'ويدجت الشاشة الرئيسية',
              'مكدس وشبكة بوضع تحرير مهتز', _WidgetsDemo()),
          const SizedBox(height: 12),
          const _HubTile(SukoonIconName.clock, 'وضع الانتظار',
              'ساعة وتقويم وصور بصبغة ليلية', _StandByDemo()),
          const SizedBox(height: 12),
          const _HubTile(SukoonIconName.gear, 'مركز التحكم',
              'بلاطات زجاجية وسلايدرات عمودية', SukoonControlCenter()),
          const SizedBox(height: 12),
          const _HubTile(SukoonIconName.lock, 'شاشة القفل',
              'وقت عملاق وإشعارات مكدسة', _LockDemo()),
          const SizedBox(height: 12),
          const _HubTile(SukoonIconName.wallet, 'الدفع والمحفظة',
              'تأكيد بالوجه وبطاقات وبطاقات مرور', _PayDemo()),
          const SizedBox(height: 12),
          const _HubTile(SukoonIconName.camera, 'الكاميرا',
              'عدسة وأوضاع وزوم وتركيز', SukoonCameraKit(height: 620)),
          const SizedBox(height: 12),
          const _HubTile(SukoonIconName.music, 'الكلمات والصوت',
              'كاريوكي وبودكاست ومذكرات صوتية', _AudioDemo()),
          const SizedBox(height: 12),
          const _HubTile(SukoonIconName.radar, 'الرادار والبوصلة',
              'بحث عن الأجهزة وميزان ميل', _RadarDemo()),
          const SizedBox(height: 12),
          const _HubTile(SukoonIconName.focus, 'الاختصارات',
              'مشغلات وإجراءات قابلة للترتيب', SukoonShortcutsBuilder()),
          const SizedBox(height: 12),
          const _HubTile(SukoonIconName.charts, 'لوحات القياس',
              'وقت الشاشة والبطارية والتركيز', _DashDemo()),
          const SizedBox(height: 12),
          const _HubTile(SukoonIconName.note, 'حزم الحياة',
              'ملاحظات وبريد وملفات وخرائط', _LifeDemo()),
          const SizedBox(height: 12),
          const _HubTile(SukoonIconName.island, 'الجزيرة ٣',
              'بث ونقطة اتصال ومشاركة وتمارين', _IslandV3Demo()),
          const SizedBox(height: 12),
          const _HubTile(SukoonIconName.palette, 'الخامات والأيقونات',
              'مطفي وزجاجي ولؤلؤي ولامع', _MaterialsDemo()),
        ],
      ),
    );
  }
}

class _WidgetsDemo extends StatelessWidget {
  const _WidgetsDemo();
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SukoonWidgetStack(
          height: 186,
          children: [
            SukoonMusicWidget(size: SukoonWidgetSize.medium),
            SukoonWeatherWidget(size: SukoonWidgetSize.medium),
            SukoonCalendarWidget(size: SukoonWidgetSize.medium),
          ],
        ),
        const SizedBox(height: 20),
        const SukoonWidgetGrid(
          children: [
            SukoonWeatherWidget(),
            SukoonActivityWidget(),
            SukoonBatteryWidget(),
            SukoonClockWidget(),
            SukoonPhotosWidget(),
            SukoonRemindersWidget(),
          ],
        ),
        const SizedBox(height: 12),
        Text('اضغط مطولًا على الشبكة لوضع التحرير',
            style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _StandByDemo extends StatelessWidget {
  const _StandByDemo();
  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        SukoonStandBy(height: 380),
        SizedBox(height: 16),
        SukoonStandBy(
            mode: SukoonStandByMode.calendar, nightTint: true, height: 380),
      ],
    );
  }
}

class _LockDemo extends StatelessWidget {
  const _LockDemo();
  @override
  Widget build(BuildContext context) {
    return SukoonLockScreen(
      height: 680,
      liveActivities: const [SukoonIslandClock(compact: true)],
    );
  }
}

class _PayDemo extends StatelessWidget {
  const _PayDemo();
  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SukoonPaySheet(amount: 84.50),
        SizedBox(height: 24),
        SukoonPassStack(
          passes: [
            SukoonWalletPass(
                kind: SukoonPassKind.boarding, title: 'رحلة الرياض'),
            SukoonWalletPass(kind: SukoonPassKind.ticket, title: 'حفل النور'),
            SukoonWalletPass(kind: SukoonPassKind.loyalty, title: 'نقاط سكون'),
          ],
        ),
      ],
    );
  }
}

class _AudioDemo extends StatefulWidget {
  const _AudioDemo();
  @override
  State<_AudioDemo> createState() => _AudioDemoState();
}

class _AudioDemoState extends State<_AudioDemo> {
  int _line = 2;
  static const _lines = [
    'في هدوء الليل تسكن الحكاية',
    'بذرة صغيرة تحمل البداية',
    'نور يفيض على ضفاف الروح',
    'وسكون يهمس: كل شيء يروح',
    'ثم يزهر القلب من جديد',
    'على إيقاع صبح وليد',
  ];
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SukoonLyricsView(
          lines: _lines,
          activeIndex: _line,
          onLineTap: (i) => setState(() => _line = i),
        ),
        const SizedBox(height: 20),
        const SukoonPodcastPlayer(),
        const SizedBox(height: 20),
        const SukoonVoiceMemoRecorder(),
      ],
    );
  }
}

class _RadarDemo extends StatelessWidget {
  const _RadarDemo();
  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SukoonRadarKit(),
        SizedBox(height: 20),
        SukoonCompassKit(),
        SizedBox(height: 20),
        SukoonLevelKit(),
      ],
    );
  }
}

class _DashDemo extends StatelessWidget {
  const _DashDemo();
  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SukoonScreenTimeDashboard(),
        SizedBox(height: 20),
        SukoonBatteryHealthDashboard(),
        SizedBox(height: 20),
        SukoonFocusModesPicker(),
        SizedBox(height: 20),
        SukoonAppLibrary(),
      ],
    );
  }
}

class _LifeDemo extends StatelessWidget {
  const _LifeDemo();
  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SukoonMemoriesCarousel(),
        SizedBox(height: 20),
        SukoonNotesKit(),
        SizedBox(height: 20),
        SukoonRemindersKit(),
        SizedBox(height: 20),
        SukoonMailKit(),
        SizedBox(height: 20),
        SukoonFilesKit(),
        SizedBox(height: 20),
        SukoonTranslateKit(),
        SizedBox(height: 20),
        SukoonDialerKit(),
        SizedBox(height: 20),
        SukoonContactsKit(),
        SizedBox(height: 20),
        SukoonMapsSheetKit(),
      ],
    );
  }
}

class _IslandV3Demo extends StatelessWidget {
  const _IslandV3Demo();
  @override
  Widget build(BuildContext context) {
    Widget btn(String label, VoidCallback onTap) => FilledButton.tonal(
          onPressed: onTap,
          child: Text(label),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SukoonIslandWidgetRow(items: [
          SukoonIslandWidgetItem(icon: Icons.flashlight_on_rounded, label: 'المصباح'),
          SukoonIslandWidgetItem(icon: Icons.photo_camera_rounded, label: 'الكاميرا'),
          SukoonIslandWidgetItem(icon: Icons.qr_code_rounded, label: 'رمز QR'),
          SukoonIslandWidgetItem(icon: Icons.mic_rounded, label: 'التسجيل'),
        ]),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            btn('بث إلى جهاز',
                () => SukoonIslandV3.showCastPicker(context)),
            btn('نقطة اتصال', () => SukoonIslandV3.showHotspot(context, connectedDevices: 3)),
            btn('VPN', () => SukoonIslandV3.showVpn(context, server: 'الرياض ١')),
            btn('استقبال مشاركة',
                () => SukoonIslandV3.showShareReceive(context, from: 'سارة', item: '٣ صور', onAccept: () {}, onDecline: () {})),
            btn('تشغيل السيارة',
                () => SukoonIslandV3.showCarNowPlaying(context, title: 'ليلة هادئة', artist: 'سارة')),
            btn('حلقات التمرين',
                () => SukoonIslandV3.showWorkoutRings(context, move: 0.78, exercise: 0.55, stand: 0.9)),
          ],
        ),
      ],
    );
  }
}

class _MaterialsDemo extends StatelessWidget {
  const _MaterialsDemo();
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final material in SukoonMaterial.values) ...[
          SukoonMaterialCard(
            material: material,
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                SukoonIconContainer(
                  variant: SukoonIconContainerVariant.gradient,
                  child: const SukoonIcon(SukoonIconName.star, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(material.arabicLabel,
                          style: theme.textTheme.titleSmall),
                      Text('خامة ${material.label} بحافة مضيئة وظل ملوّن',
                          style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final name in SukoonIconName.values)
              SukoonIconContainer(
                variant: SukoonIconContainerVariant.soft,
                child: SukoonIcon(name, size: 24),
              ),
          ],
        ),
      ],
    );
  }
}
