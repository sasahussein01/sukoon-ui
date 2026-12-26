import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v22 flagship screens — smart notifications + full music
// app: auto grouping, morning summary, channel rules, simultaneous
// live activities with learned priority, native-code notification
// studio. Arabic RTL, frosted matte glass, black island, petal +
// gold seed, no glow. Demo is a catalog; the library is the product.

const _ink = Color(0xFF15231A);
const _sage = Color(0xFF3E5C48);
const _muted = Color(0xFF5A6A5C);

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

class V22HubScreen extends StatelessWidget {
  const V22HubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _page([
      _title(
        'SUKOON UI V22',
        'إشعارات ذكية وموسيقى',
        'تجميع تلقائي وملخص صباح وقواعد قنوات، وأنشطة حية '
            'متزامنة بأولوية متعلمة — بهدوء، من غير توهج.',
      ),
      const SizedBox(height: 20),
      const SukoonMultiLiveIsland(),
      const SizedBox(height: 16),
      const _DarkPanel(height: 560, child: SukoonSmartNotificationCenter()),
    ]);
  }
}

class V22MusicAppScreen extends StatelessWidget {
  const V22MusicAppScreen({super.key});

  @override
  Widget build(BuildContext context) => const SafeArea(
    child: SukoonMusicPlayerApp(),
  );
}

class V22SmartCenterScreen extends StatelessWidget {
  const V22SmartCenterScreen({super.key});

  @override
  Widget build(BuildContext context) => _page([
    _title('مركز ذكي', 'إشعاراتك مجمّعة', 'ملخص صباح ومجموعات وقواعد قنوات.'),
    const SizedBox(height: 16),
    const _DarkPanel(height: 640, child: SukoonSmartNotificationCenter()),
  ]);
}

class V22LiveIslandScreen extends StatelessWidget {
  const V22LiveIslandScreen({super.key});

  @override
  Widget build(BuildContext context) => _page([
    _title(
      'جزيرة حية',
      'أنشطة متزامنة',
      'وسائط ومكالمة وتوصيل وتمرين بأولوية متعلمة.',
    ),
    const SizedBox(height: 16),
    const SukoonMultiLiveIsland(),
  ]);
}

class V22StudioScreen extends StatelessWidget {
  const V22StudioScreen({super.key});

  @override
  Widget build(BuildContext context) => _page([
    _title(
      'استوديو',
      'إشعار بكود أصلي',
      'صمّم مرة، وولّد Flutter وKotlin وSwift.',
    ),
    const SizedBox(height: 16),
    const _DarkPanel(height: 660, child: SukoonNotificationStudioV22()),
  ]);
}

class _DarkPanel extends StatelessWidget {
  const _DarkPanel({required this.height, required this.child});
  final double height;
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    height: height,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: const Color(0xFF141A12),
      borderRadius: const BorderRadius.only(
        topRight: Radius.circular(34),
        topLeft: Radius.circular(34),
        bottomLeft: Radius.circular(34),
        bottomRight: Radius.circular(10),
      ),
    ),
    child: child,
  );
}
