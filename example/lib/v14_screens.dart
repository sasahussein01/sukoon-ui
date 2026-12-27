import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v14 flagship screens — Sukoon Glass (Concept D).
// Calm frosted glass over soft matte backdrops, black island/notch,
// petal corner + gold seed kept subtle, NO glow overload. Arabic RTL,
// iPhone-grade spacing. Every screen owns its backdrop + island (+ dock
// or composer where flagship), so goldens run with nav:false.

const _ink = Color(0xFF1E241E);
const _inkDark = Color(0xFFF2F0E6);
const _sage = Color(0xFF3E5C48);
const _gold = Color(0xFFB9975B);
const _mutedLight = Color(0xFF6B7268);
const _mutedDark = Color(0xFFA9B1A3);

Color _fg(bool dark) => dark ? _inkDark : _ink;
Color _muted(bool dark) => dark ? _mutedDark : _mutedLight;

TextStyle _t(
  double size, {
  required bool dark,
  FontWeight w = FontWeight.w500,
  Color? color,
  double h = 1.45,
}) => TextStyle(
  fontSize: size,
  fontWeight: w,
  color: color ?? _fg(dark),
  height: h,
);

/// Gold seed: three round corners, one tight corner — the quiet signature.
Widget _seed([double s = 7, Color c = _gold]) => Container(
  width: s,
  height: s,
  decoration: BoxDecoration(
    color: c,
    borderRadius: const BorderRadius.only(
      topLeft: Radius.circular(99),
      topRight: Radius.circular(99),
      bottomLeft: Radius.circular(99),
      bottomRight: Radius.circular(2),
    ),
  ),
);

Widget _eyebrow(String text, bool dark) => Row(
  mainAxisSize: MainAxisSize.min,
  children: [
    _seed(6),
    const SizedBox(width: 7),
    Text(
      text,
      style: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w700,
        color: dark ? _gold : _sage,
      ),
    ),
  ],
);

Widget _sectionLabel(String text, bool dark) => Row(
  children: [
    Container(
      width: 7,
      height: 7,
      decoration: BoxDecoration(
        color: dark ? _gold : _sage,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(99),
          topRight: Radius.circular(99),
          bottomLeft: Radius.circular(99),
          bottomRight: Radius.circular(2),
        ),
      ),
    ),
    const SizedBox(width: 8),
    Text(
      text,
      style: _t(14.5, dark: dark, w: FontWeight.w600, color: _muted(dark)),
    ),
  ],
);

/// Slim iPhone status row (time + radios), as in Concept D.
/// SCREENSHOT ONLY: in the real app the phone draws its own status
/// bar, so drawing this too duplicates it (v72 bug, fixed v73).
/// Renders only with --dart-define=SUKOON_SIMULATE_SYSTEM_BARS=true.
Widget _statusBar(bool dark) => !sukoonSimulateSystemBarsForScreenshots
    ? const SizedBox(height: 30)
    : Padding(
  padding: const EdgeInsets.fromLTRB(30, 18, 30, 0),
  child: Row(
    children: [
      Text(
        '9:41',
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: _fg(dark),
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      const Spacer(),
      Icon(Icons.signal_cellular_alt_rounded, size: 17, color: _fg(dark)),
      const SizedBox(width: 6),
      Icon(Icons.wifi_rounded, size: 17, color: _fg(dark)),
      const SizedBox(width: 6),
      Icon(Icons.battery_full_rounded, size: 22, color: _fg(dark)),
    ],
  ),
);

/// Single adaptation point for the island core API.
Widget _island(SukoonIslandV4State state, SukoonIslandV4Data? data) =>
    SukoonIslandV4(state: state, data: data);

const _dockItems = <SukoonGlassDockItem>[
  SukoonGlassDockItem(
    icon: Icons.home_outlined,
    activeIcon: Icons.home_rounded,
    label: 'الرئيسية',
  ),
  SukoonGlassDockItem(
    icon: Icons.account_balance_wallet_outlined,
    activeIcon: Icons.account_balance_wallet_rounded,
    label: 'المحفظة',
  ),
  SukoonGlassDockItem(
    icon: Icons.auto_awesome_outlined,
    activeIcon: Icons.auto_awesome_rounded,
    label: 'الوكيل',
  ),
  SukoonGlassDockItem(
    icon: Icons.grid_view_outlined,
    activeIcon: Icons.grid_view_rounded,
    label: 'المكتبة',
  ),
  SukoonGlassDockItem(
    icon: Icons.person_outline_rounded,
    activeIcon: Icons.person_rounded,
    label: 'حسابي',
  ),
];

/// Full-screen glass scaffold: backdrop, status row, island, scrolling
/// content, and a floating dock (or custom bottom bar) over it.
class _GlassScaffold extends StatefulWidget {
  const _GlassScaffold({
    required this.preset,
    required this.dark,
    required this.children,
    this.islandState = SukoonIslandV4State.compact,
    this.islandData,
    this.dockIndex,
    this.bottomBar,
    this.topGap = 18,
  });

  final SukoonGlassPreset preset;
  final bool dark;
  final List<Widget> children;
  final SukoonIslandV4State islandState;
  final SukoonIslandV4Data? islandData;

  /// Null hides the dock (lock screen / composer screens).
  final int? dockIndex;
  final Widget? bottomBar;
  final double topGap;

  @override
  State<_GlassScaffold> createState() => _GlassScaffoldState();
}

class _GlassScaffoldState extends State<_GlassScaffold> {
  late int _dock = widget.dockIndex ?? 0;

  double get _islandHeight => switch (widget.islandState) {
    SukoonIslandV4State.compact => 38,
    SukoonIslandV4State.hidden => 0,
    _ => 86,
  };

  @override
  Widget build(BuildContext context) {
    final bottomPad = widget.dockIndex != null
        ? 128.0
        : widget.bottomBar != null
        ? 118.0
        : 36.0;
    return SukoonBackdrop(
      preset: widget.preset,
      child: Stack(
        children: [
          ListView(
            padding: EdgeInsets.fromLTRB(
              20,
              18 + 24 + 12 + _islandHeight + widget.topGap,
              20,
              bottomPad,
            ),
            children: widget.children,
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Column(
              children: [
                _statusBar(widget.dark),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: _island(widget.islandState, widget.islandData),
                ),
              ],
            ),
          ),
          if (widget.dockIndex != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: 22,
              child: SukoonGlassDock(
                items: _dockItems,
                selectedIndex: _dock,
                onSelected: (i) => setState(() => _dock = i),
              ),
            ),
          if (widget.bottomBar != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: 22,
              child: widget.bottomBar!,
            ),
        ],
      ),
    );
  }
}

/// Small frosted icon tile used across the flagship screens.
Widget _iconTile(
  IconData icon, {
  required bool dark,
  Color? bg,
  Color? fg,
  double size = 46,
  double radius = 15,
}) => Container(
  width: size,
  height: size,
  decoration: BoxDecoration(
    color: bg ?? (dark ? Colors.white.withValues(alpha: 0.10) : _sage),
    borderRadius: BorderRadius.only(
      topLeft: Radius.circular(radius),
      topRight: Radius.circular(radius),
      bottomLeft: Radius.circular(radius),
      bottomRight: Radius.circular(radius * 0.38),
    ),
  ),
  child: Icon(icon, size: size * 0.48, color: fg ?? Colors.white),
);

Widget _circleButton(IconData icon, {required bool dark, double size = 54}) =>
    SukoonGlassSurface(
      radius: size / 2,
      padding: EdgeInsets.zero,
      petal: false,
      seedDot: false,
      child: SizedBox(
        width: size,
        height: size,
        child: Icon(icon, size: 24, color: _fg(dark)),
      ),
    );

/// Full-width settings row: label at the start edge, glass toggle at the
/// end edge (the core toggle hugs its own label, so rows compose here).
Widget _toggleRow(
  bool dark, {
  required String label,
  required bool value,
  required ValueChanged<bool> onChanged,
}) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 5),
  child: Row(
    children: [
      Expanded(
        child: Text(
          label,
          style: _t(15.5, dark: dark, w: FontWeight.w600),
        ),
      ),
      SukoonGlassToggle(value: value, onChanged: onChanged),
    ],
  ),
);

void _open(BuildContext context, Widget screen) {
  Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => Scaffold(body: screen)));
}

// ---------------------------------------------------------------------------
// 105 · Hub
// ---------------------------------------------------------------------------

class V14HubScreen extends StatelessWidget {
  const V14HubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const dark = false;
    final tiles = <(IconData, String, String, Widget)>[
      (
        Icons.tune_rounded,
        'العناصر',
        'أزرار ومفاتيح ومنزلقات',
        const V14GlassControlsScreen(),
      ),
      (
        Icons.home_rounded,
        'الرئيسية',
        'جزيرة موسيقى موسّعة',
        const V14HomeGlassScreen(),
      ),
      (
        Icons.lock_rounded,
        'شاشة القفل',
        'نشاط حيّ وإشعارات',
        const V14LockGlassScreen(),
      ),
      (
        Icons.account_balance_wallet_rounded,
        'المحفظة',
        'أونيكس زيتوني وذهبي',
        const V14WalletGlassScreen(),
      ),
      (
        Icons.auto_awesome_rounded,
        'الوكيل',
        'بريد في الجزيرة وتطبيق',
        const V14AgentGlassScreen(),
      ),
      (
        Icons.settings_rounded,
        'الإعدادات',
        'مجموعات زجاجية هادئة',
        const V14SettingsGlassScreen(),
      ),
    ];
    return _GlassScaffold(
      preset: SukoonGlassPreset.ivoryGlass,
      dark: dark,
      dockIndex: 0,
      children: [
        _eyebrow('SUKOON GLASS · V14', dark),
        const SizedBox(height: 10),
        Text(
          'زجاج هادئ،\nببصمة سكون',
          style: _t(32, dark: dark, w: FontWeight.w700, h: 1.22),
        ),
        const SizedBox(height: 8),
        Text(
          'زجاج مصنفر مطفي، جزيرة سوداء، وبذرة ذهبية بهدوء.',
          style: _t(15, dark: dark, color: _muted(dark)),
        ),
        const SizedBox(height: 18),
        SukoonGlassCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              _iconTile(Icons.nightlight_round, dark: dark, size: 46),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'الجزيرة السوداء',
                      style: _t(17, dark: dark, w: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'مضغوطة، موسّعة، منقسمة، ونشاط حيّ.',
                      style: _t(13.5, dark: dark, color: _muted(dark)),
                    ),
                  ],
                ),
              ),
              _seed(8),
            ],
          ),
        ),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.78,
          children: [
            for (final (icon, title, sub, screen) in tiles)
              SukoonGlassSurface(
                padding: const EdgeInsets.all(12),
                petal: true,
                seedDot: false,
                onTap: () => _open(context, screen),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 21, color: _sage),
                    const SizedBox(height: 7),
                    Text(
                      title,
                      style: _t(16.5, dark: dark, w: FontWeight.w700, h: 1.2),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      sub,
                      style: _t(12.5, dark: dark, color: _muted(dark), h: 1.3),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        SukoonGlassSurface(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          petal: true,
          seedDot: true,
          onTap: () => _open(context, const V14StudioScreen()),
          child: Row(
            children: [
              _iconTile(
                Icons.palette_outlined,
                dark: dark,
                bg: _gold,
                size: 46,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'الاستوديو',
                      style: _t(16.5, dark: dark, w: FontWeight.w700),
                    ),
                    Text(
                      'اضبط الزجاج والجزيرة والخلفيات بنفسك.',
                      style: _t(13, dark: dark, color: _muted(dark)),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 16,
                color: _muted(dark),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 106 · Glass controls
// ---------------------------------------------------------------------------

class V14GlassControlsScreen extends StatefulWidget {
  const V14GlassControlsScreen({super.key});

  @override
  State<V14GlassControlsScreen> createState() => _V14GlassControlsScreenState();
}

class _V14GlassControlsScreenState extends State<V14GlassControlsScreen> {
  bool _calm = true;
  bool _haptics = false;
  double _brightness = 0.62;
  int _chip = 0;

  @override
  Widget build(BuildContext context) {
    const dark = false;
    const chips = ['الكل', 'أزرار', 'زجاج', 'جزيرة'];
    return _GlassScaffold(
      preset: SukoonGlassPreset.ivoryGlass,
      dark: dark,
      dockIndex: 3,
      children: [
        _eyebrow('SUKOON GLASS', dark),
        const SizedBox(height: 10),
        Text(
          'زجاج هادئ،\nببصمة سكون',
          style: _t(30, dark: dark, w: FontWeight.w700, h: 1.22),
        ),
        const SizedBox(height: 18),
        _sectionLabel('الأزرار', dark),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: SukoonGlassButton(
                label: 'ابدأ الآن',
                icon: Icons.arrow_back_rounded,
                primary: true,
                onPressed: () {},
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SukoonGlassButton(
                label: 'استكشف',
                primary: false,
                onPressed: () {},
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        _sectionLabel('المفتاح والمنزلق', dark),
        const SizedBox(height: 12),
        SukoonGlassCard(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
          child: Column(
            children: [
              _toggleRow(
                dark,
                label: 'الوضع الهادئ',
                value: _calm,
                onChanged: (v) => setState(() => _calm = v),
              ),
              _toggleRow(
                dark,
                label: 'اهتزاز خفيف',
                value: _haptics,
                onChanged: (v) => setState(() => _haptics = v),
              ),
              const SizedBox(height: 10),
              SukoonGlassSlider(
                value: _brightness,
                min: 0,
                max: 1,
                label: 'سطوع الزجاج',
                onChanged: (v) => setState(() => _brightness = v),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        _sectionLabel('الحقل والرقائق', dark),
        const SizedBox(height: 12),
        const SukoonGlassInput(
          hint: 'ابحث في سكون…',
          icon: Icons.search_rounded,
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (var i = 0; i < chips.length; i++)
              SukoonGlassChip(
                label: chips[i],
                selected: _chip == i,
                onTap: () => setState(() => _chip = i),
              ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 107 · Home (light, island expanded music, widgets, dock)
// ---------------------------------------------------------------------------

class V14HomeGlassScreen extends StatelessWidget {
  const V14HomeGlassScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const dark = false;
    final actions = <(IconData, String)>[
      (Icons.arrow_upward_rounded, 'إرسال'),
      (Icons.arrow_downward_rounded, 'استلام'),
      (Icons.swap_horiz_rounded, 'تحويل'),
      (Icons.qr_code_scanner_rounded, 'مسح'),
    ];
    return _GlassScaffold(
      preset: SukoonGlassPreset.ivoryGlass,
      dark: dark,
      dockIndex: 0,
      islandState: SukoonIslandV4State.expanded,
      islandData: const SukoonIslandV4Data(
        title: 'ليالي السكون',
        subtitle: 'يُشغَّل الآن · متبقي ٣١ دقيقة',
        icon: Icons.music_note_rounded,
        progress: 0.42,
      ),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'صباح السكون',
                    style: _t(14.5, dark: dark, color: _muted(dark)),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'أهلًا، أحمد',
                    style: _t(30, dark: dark, w: FontWeight.w700, h: 1.2),
                  ),
                ],
              ),
            ),
            _circleButton(Icons.notifications_none_rounded, dark: dark),
          ],
        ),
        const SizedBox(height: 16),
        SukoonGlassCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _seed(7),
                  const SizedBox(width: 8),
                  Text(
                    'رصيد المحفظة',
                    style: _t(14, dark: dark, color: _muted(dark)),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.visibility_outlined,
                    size: 20,
                    color: _muted(dark),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                '٤٨٬٢٥٠ ج.م',
                style: _t(38, dark: dark, w: FontWeight.w700, h: 1.15),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: _sage.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      '+٢٫٤٪ اليوم',
                      style: _t(
                        13,
                        dark: dark,
                        w: FontWeight.w700,
                        color: _sage,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'آخر تحديث الآن',
                    style: _t(13, dark: dark, color: _muted(dark)),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            for (var i = 0; i < actions.length; i++) ...[
              if (i > 0) const SizedBox(width: 12),
              Expanded(
                child: SukoonGlassSurface(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  petal: true,
                  seedDot: false,
                  onTap: () {},
                  child: Column(
                    children: [
                      Icon(actions[i].$1, size: 24, color: _sage),
                      const SizedBox(height: 8),
                      Text(
                        actions[i].$2,
                        style: _t(14, dark: dark, w: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: SukoonGlassCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.wb_sunny_outlined, size: 24, color: _gold),
                    const SizedBox(height: 14),
                    Text(
                      '٢٤°',
                      style: _t(30, dark: dark, w: FontWeight.w700, h: 1.1),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'القاهرة · مشمس',
                      style: _t(13, dark: dark, color: _muted(dark)),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SukoonGlassCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.directions_walk_rounded, size: 24, color: _sage),
                    const SizedBox(height: 14),
                    Text(
                      '٨٬٤٢٠',
                      style: _t(30, dark: dark, w: FontWeight.w700, h: 1.1),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'خطوة اليوم',
                      style: _t(13, dark: dark, color: _muted(dark)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SukoonGlassCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              _iconTile(Icons.music_note_rounded, dark: dark, size: 52),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ليالي السكون',
                      style: _t(16.5, dark: dark, w: FontWeight.w700),
                    ),
                    Text(
                      'قائمة هادئة · ٤٢ دقيقة',
                      style: _t(13, dark: dark, color: _muted(dark)),
                    ),
                  ],
                ),
              ),
              Container(
                width: 46,
                height: 46,
                decoration: const BoxDecoration(
                  color: _sage,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 108 · Lock (dark, live activity, notification stack)
// ---------------------------------------------------------------------------

class V14LockGlassScreen extends StatelessWidget {
  const V14LockGlassScreen({super.key});

  Widget _notification(
    bool dark, {
    required IconData icon,
    required Color tile,
    required String app,
    required String title,
    required String body,
    required String time,
  }) => SukoonGlassSurface(
    padding: const EdgeInsets.all(16),
    petal: true,
    seedDot: false,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _iconTile(icon, dark: dark, bg: tile, size: 46),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      app,
                      style: _t(13, dark: dark, color: _muted(dark)),
                    ),
                  ),
                  Text(
                    time,
                    style: _t(12.5, dark: dark, color: _muted(dark)),
                  ),
                ],
              ),
              const SizedBox(height: 1),
              Text(
                title,
                style: _t(16, dark: dark, w: FontWeight.w700, h: 1.3),
              ),
              Text(
                body,
                style: _t(14, dark: dark, color: _muted(dark), h: 1.4),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    const dark = true;
    return _GlassScaffold(
      preset: SukoonGlassPreset.midnightGlass,
      dark: dark,
      topGap: 30,
      islandState: SukoonIslandV4State.liveActivity,
      islandData: const SukoonIslandV4Data(
        title: 'طلبك في الطريق',
        subtitle: 'يصل خلال ١٢ دقيقة',
        icon: Icons.delivery_dining_rounded,
        progress: 0.68,
        trailingText: '١٢ د',
      ),
      bottomBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _circleButton(Icons.flashlight_on_outlined, dark: dark, size: 58),
              _circleButton(Icons.photo_camera_outlined, dark: dark, size: 58),
            ],
          ),
          const SizedBox(height: 18),
          if (sukoonSimulateSystemBarsForScreenshots)
            Container(
              width: 134,
              height: 5,
            decoration: BoxDecoration(
              color: _fg(dark).withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
        ],
      ),
      children: [
        Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.lock_rounded, size: 17, color: _fg(dark)),
                const SizedBox(width: 7),
                Text(
                  'الخميس، ٢٤ ديسمبر',
                  style: _t(16.5, dark: dark, w: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '9:41',
              style: TextStyle(
                fontSize: 88,
                fontWeight: FontWeight.w700,
                color: _fg(dark),
                height: 1.05,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _seed(7),
                const SizedBox(width: 8),
                Text(
                  'سكون · ٢٤° مشمس',
                  style: _t(14.5, dark: dark, color: _muted(dark)),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 34),
        _notification(
          dark,
          icon: Icons.mail_rounded,
          tile: const Color(0xFFB84A3C),
          app: 'البريد',
          title: 'بريد جديد',
          body: 'من فريق سكون: إصدارك جاهز للمراجعة',
          time: 'الآن',
        ),
        const SizedBox(height: 12),
        _notification(
          dark,
          icon: Icons.chat_bubble_rounded,
          tile: const Color(0xFF3E7C4F),
          app: 'الرسائل',
          title: 'سارة',
          body: 'شكل الجزيرة الجديد خرافي فعلًا',
          time: 'قبل ٥ دقائق',
        ),
        const SizedBox(height: 12),
        _notification(
          dark,
          icon: Icons.account_balance_wallet_rounded,
          tile: _sage,
          app: 'محفظة سكون',
          title: 'تم الاستلام',
          body: 'وصلتك ٢٬٥٠٠ ج.م من عمر',
          time: 'قبل ساعة',
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 109 · Wallet (onyx olive)
// ---------------------------------------------------------------------------

class V14WalletGlassScreen extends StatelessWidget {
  const V14WalletGlassScreen({super.key});

  Widget _tx(
    bool dark, {
    required IconData icon,
    required String title,
    required String sub,
    required String amount,
    required bool positive,
  }) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(
      children: [
        _iconTile(
          icon,
          dark: dark,
          bg: Colors.white.withValues(alpha: 0.10),
          size: 46,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: _t(16, dark: dark, w: FontWeight.w700, h: 1.3),
              ),
              Text(
                sub,
                style: _t(13, dark: dark, color: _muted(dark)),
              ),
            ],
          ),
        ),
        Text(
          amount,
          style: _t(
            15.5,
            dark: dark,
            w: FontWeight.w700,
            color: positive ? const Color(0xFF9CC5A5) : _fg(dark),
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    const dark = true;
    return _GlassScaffold(
      preset: SukoonGlassPreset.onyxOliveGlass,
      dark: dark,
      dockIndex: 1,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                'المحفظة',
                style: _t(32, dark: dark, w: FontWeight.w700, h: 1.2),
              ),
            ),
            _circleButton(Icons.tune_rounded, dark: dark),
          ],
        ),
        const SizedBox(height: 16),
        SukoonGlassCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _seed(7),
                  const SizedBox(width: 8),
                  Text(
                    'الحساب الرئيسي ···· ٤٨٢١',
                    style: _t(13.5, dark: dark, color: _muted(dark)),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: _gold.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      'ذهبي',
                      style: _t(
                        13,
                        dark: dark,
                        w: FontWeight.w700,
                        color: _gold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                '٤٨٬٢٥٠٫٧٥ ج.م',
                style: _t(35, dark: dark, w: FontWeight.w700, h: 1.15),
              ),
              const SizedBox(height: 6),
              Text(
                '≈ ٩٦٥ دولار · +٢٫٤٪ خلال ٢٤ ساعة',
                style: _t(13.5, dark: dark, color: _muted(dark)),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: SukoonGlassButton(
                      label: 'إرسال',
                      icon: Icons.arrow_upward_rounded,
                      primary: true,
                      onPressed: () {},
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SukoonGlassButton(
                      label: 'شحن',
                      primary: false,
                      onPressed: () {},
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SukoonGlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
          child: Column(
            children: [
              _tx(
                dark,
                icon: Icons.shopping_bag_rounded,
                title: 'متجر النور',
                sub: 'اليوم · تسوق',
                amount: '-٨٤٠ ج.م',
                positive: false,
              ),
              Divider(height: 1, color: Colors.white.withValues(alpha: 0.10)),
              _tx(
                dark,
                icon: Icons.person_rounded,
                title: 'عمر خالد',
                sub: 'اليوم · تحويل وارد',
                amount: '+٢٬٥٠٠ ج.م',
                positive: true,
              ),
              Divider(height: 1, color: Colors.white.withValues(alpha: 0.10)),
              _tx(
                dark,
                icon: Icons.play_circle_fill_rounded,
                title: 'اشتراك سكون برو',
                sub: 'أمس · اشتراكات',
                amount: '-١٤٩ ج.م',
                positive: false,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _sectionLabel('تحويل سريع', dark),
        const SizedBox(height: 12),
        Row(
          children: [
            for (final name in ['سارة', 'عمر', 'ليلى', 'كريم', 'نور']) ...[
              Expanded(
                child: Column(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.10),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.16),
                          width: 0.8,
                        ),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(19),
                          topRight: Radius.circular(19),
                          bottomLeft: Radius.circular(19),
                          bottomRight: Radius.circular(7),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          name.characters.first,
                          style: _t(
                            19,
                            dark: dark,
                            w: FontWeight.w700,
                            color: _gold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      name,
                      style: _t(13, dark: dark, color: _muted(dark)),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 110 · Agent (island mail logo, file card Apply, composer)
// ---------------------------------------------------------------------------

class V14AgentGlassScreen extends StatelessWidget {
  const V14AgentGlassScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const dark = false;
    return _GlassScaffold(
      preset: SukoonGlassPreset.ivoryGlass,
      dark: dark,
      islandState: SukoonIslandV4State.expanded,
      islandData: const SukoonIslandV4Data(
        title: 'بريد جديد',
        subtitle: 'من فريق سكون · الآن',
        icon: Icons.mail_rounded,
      ),
      bottomBar: SukoonGlassSurface(
        radius: 34,
        padding: const EdgeInsets.fromLTRB(10, 10, 18, 10),
        petal: false,
        seedDot: false,
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _sage,
                borderRadius: BorderRadius.circular(17),
              ),
              child: const Icon(
                Icons.arrow_upward_rounded,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'اسأل وكيل سكون…',
                style: _t(15.5, dark: dark, color: _muted(dark)),
              ),
            ),
            Icon(Icons.mic_none_rounded, size: 24, color: _muted(dark)),
            const SizedBox(width: 14),
            Icon(Icons.add_rounded, size: 26, color: _muted(dark)),
          ],
        ),
      ),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: const Color(0xFF1C241C),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(19),
                  topRight: Radius.circular(19),
                  bottomLeft: Radius.circular(19),
                  bottomRight: Radius.circular(7),
                ),
              ),
              child: Center(child: _seed(17)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'وكيل سكون',
                    style: _t(22, dark: dark, w: FontWeight.w700, h: 1.25),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Color(0xFF3E7C4F),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 7),
                      Text(
                        'جاهز · يبني بمكتبتك',
                        style: _t(13.5, dark: dark, color: _muted(dark)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            _circleButton(Icons.more_horiz_rounded, dark: dark),
          ],
        ),
        const SizedBox(height: 26),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: const BoxDecoration(
                color: _sage,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(26),
                  topRight: Radius.circular(26),
                  bottomLeft: Radius.circular(26),
                  bottomRight: Radius.circular(9),
                ),
              ),
              child: Text(
                'اعمل لي شاشة محفظة زجاجية هادية بجزيرة إشعارات',
                style: _t(
                  16,
                  dark: true,
                  w: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 315),
            child: SukoonGlassSurface(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              petal: true,
              seedDot: false,
              child: Text(
                'تمام. بنيتها بخامة زجاج سكون: بتلة هادئة، جزيرة بشعار، ومن غير أي توهج مبالغ.',
                style: _t(15.5, dark: dark),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        SukoonGlassCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.description_rounded, size: 22, color: _sage),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'wallet_screen.dart',
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: _ink,
                      ),
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.right,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _sage.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      '+97',
                      style: _t(
                        13,
                        dark: dark,
                        w: FontWeight.w700,
                        color: _sage,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Text(
                'SukoonGlassWallet(island: true, calm: true)',
                style: TextStyle(fontSize: 13.5, color: _mutedLight),
                textDirection: TextDirection.ltr,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: SukoonGlassButton(
                      label: 'تطبيق',
                      icon: Icons.check_rounded,
                      primary: true,
                      onPressed: () {},
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SukoonGlassButton(
                      label: 'معاينة',
                      primary: false,
                      onPressed: () {},
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            SukoonGlassChip(
              label: 'غيّر الخلفية',
              selected: false,
              icon: Icons.wallpaper_rounded,
              onTap: () {},
            ),
            SukoonGlassChip(
              label: 'أضف بصمة',
              selected: false,
              icon: Icons.fingerprint_rounded,
              onTap: () {},
            ),
            SukoonGlassChip(
              label: 'وضع ليلي',
              selected: false,
              icon: Icons.dark_mode_outlined,
              onTap: () {},
            ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 111 · Settings
// ---------------------------------------------------------------------------

class V14SettingsGlassScreen extends StatefulWidget {
  const V14SettingsGlassScreen({super.key});

  @override
  State<V14SettingsGlassScreen> createState() => _V14SettingsGlassScreenState();
}

class _V14SettingsGlassScreenState extends State<V14SettingsGlassScreen> {
  bool _notifications = true;
  bool _calm = true;
  bool _sounds = false;
  double _glass = 0.55;

  Widget _row(
    bool dark, {
    required IconData icon,
    required Color tile,
    required String title,
    String? value,
  }) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        _iconTile(icon, dark: dark, bg: tile, size: 38, radius: 13),
        const SizedBox(width: 13),
        Expanded(
          child: Text(
            title,
            style: _t(15.5, dark: dark, w: FontWeight.w600),
          ),
        ),
        if (value != null) ...[
          Text(
            value,
            style: _t(14, dark: dark, color: _muted(dark)),
          ),
          const SizedBox(width: 6),
        ],
        Icon(Icons.arrow_back_ios_new_rounded, size: 15, color: _muted(dark)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    const dark = false;
    final divider = Divider(
      height: 1,
      indent: 55,
      color: _ink.withValues(alpha: 0.08),
    );
    return _GlassScaffold(
      preset: SukoonGlassPreset.sageGlass,
      dark: dark,
      dockIndex: 4,
      children: [
        Text(
          'الإعدادات',
          style: _t(28, dark: dark, w: FontWeight.w700, h: 1.2),
        ),
        const SizedBox(height: 16),
        SukoonGlassCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: _sage,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                    bottomLeft: Radius.circular(20),
                    bottomRight: Radius.circular(8),
                  ),
                ),
                child: Center(
                  child: Text(
                    'أ',
                    style: _t(
                      24,
                      dark: true,
                      w: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'أحمد السكوني',
                      style: _t(18, dark: dark, w: FontWeight.w700),
                    ),
                    Text(
                      'حساب ذهبي · منذ ٢٠٢٤',
                      style: _t(13.5, dark: dark, color: _muted(dark)),
                    ),
                  ],
                ),
              ),
              _seed(8),
            ],
          ),
        ),
        const SizedBox(height: 13),
        _sectionLabel('الهدوء والزجاج', dark),
        const SizedBox(height: 9),
        SukoonGlassCard(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 6),
          child: Column(
            children: [
              _toggleRow(
                dark,
                label: 'الوضع الهادئ',
                value: _calm,
                onChanged: (v) => setState(() => _calm = v),
              ),
              _toggleRow(
                dark,
                label: 'إشعارات الجزيرة',
                value: _notifications,
                onChanged: (v) => setState(() => _notifications = v),
              ),
              _toggleRow(
                dark,
                label: 'أصوات الواجهة',
                value: _sounds,
                onChanged: (v) => setState(() => _sounds = v),
              ),
              const SizedBox(height: 4),
              SukoonGlassSlider(
                value: _glass,
                min: 0,
                max: 1,
                label: 'شفافية الزجاج',
                onChanged: (v) => setState(() => _glass = v),
              ),
            ],
          ),
        ),
        const SizedBox(height: 13),
        _sectionLabel('عام', dark),
        const SizedBox(height: 9),
        SukoonGlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
          child: Column(
            children: [
              _row(
                dark,
                icon: Icons.palette_outlined,
                tile: _sage,
                title: 'المظهر',
                value: 'زجاج عاجي',
              ),
              divider,
              _row(
                dark,
                icon: Icons.nightlight_round,
                tile: const Color(0xFF1C241C),
                title: 'الجزيرة',
                value: 'بشعار',
              ),
              divider,
              _row(
                dark,
                icon: Icons.lock_outline_rounded,
                tile: _gold,
                title: 'الخصوصية والأمان',
              ),
              divider,
              _row(
                dark,
                icon: Icons.language_rounded,
                tile: const Color(0xFF5B7263),
                title: 'اللغة',
                value: 'العربية',
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _seed(6),
            const SizedBox(width: 8),
            Text(
              'سكون UI · الإصدار ١٤',
              style: _t(13, dark: dark, color: _muted(dark)),
            ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 112 · Studio (glass studio + island studio + backdrop gallery)
// ---------------------------------------------------------------------------

class V14StudioScreen extends StatefulWidget {
  const V14StudioScreen({super.key});

  @override
  State<V14StudioScreen> createState() => _V14StudioScreenState();
}

class _V14StudioScreenState extends State<V14StudioScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    const dark = false;
    const tabs = ['استوديو الزجاج', 'استوديو الجزيرة', 'الخلفيات'];
    return _GlassScaffold(
      preset: SukoonGlassPreset.ivoryGlass,
      dark: dark,
      dockIndex: 3,
      children: [
        _eyebrow('SUKOON STUDIO · V14', dark),
        const SizedBox(height: 10),
        Text(
          'اصنع زجاجك',
          style: _t(32, dark: dark, w: FontWeight.w700, h: 1.2),
        ),
        const SizedBox(height: 6),
        Text(
          'اضبط الخامة والجزيرة والخلفية — وكل تغيير يظهر فورًا بهدوء.',
          style: _t(14.5, dark: dark, color: _muted(dark)),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (var i = 0; i < tabs.length; i++)
              SukoonGlassChip(
                label: tabs[i],
                selected: _tab == i,
                onTap: () => setState(() => _tab = i),
              ),
          ],
        ),
        const SizedBox(height: 18),
        // Bounded height: studio widgets may scroll internally.
        SizedBox(
          height: 470,
          child: switch (_tab) {
            0 => const SukoonGlassStudio(),
            1 => const SukoonIslandStudio(),
            _ => const SukoonBackdropGallery(),
          },
        ),
      ],
    );
  }
}
