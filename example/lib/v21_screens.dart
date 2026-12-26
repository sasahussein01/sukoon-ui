import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v21 flagship screens — media + system notifications:
// designer studio, notification center, channels/badges, now playing
// with queue/lyrics/output, podcast/radio/audiobook kits.
// Arabic RTL, frosted matte glass, black island, petal + gold seed,
// no glow. Demo is a catalog; the library is the product.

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

class V21HubScreen extends StatelessWidget {
  const V21HubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _page([
      _title(
        'SUKOON UI V21',
        'وسائط وإشعارات نظام',
        'أغنية في الخلفية كبطاقة مربعة خرافية، وإشعارات حقيقية '
            'بهوية سكون — بهدوء، من غير توهج.',
      ),
      const SizedBox(height: 20),
      const SukoonMediaNotificationCard(
        track: SukoonNowPlaying(
          title: 'بيانو الغروب',
          artist: 'سارة الحلبي',
          album: 'ألبوم الهدوء',
          position: Duration(minutes: 1, seconds: 42),
          duration: Duration(minutes: 3, seconds: 58),
          isPlaying: true,
        ),
      ),
      const SizedBox(height: 16),
      const SukoonRichNotificationCard(
        kind: SukoonRichNotificationKind.messaging,
        title: 'سارة',
        body: 'سمعت الأغنية الجديدة؟ خرافية بهدوء.',
        appName: 'سكون شات',
        actions: ['رد', 'تمت القراءة'],
      ),
      const SizedBox(height: 16),
      const SukoonChannelGallery(dark: false),
    ]);
  }
}

class V21DesignerScreen extends StatelessWidget {
  const V21DesignerScreen({super.key});

  @override
  Widget build(BuildContext context) => _page([
    _title('استوديو', 'مصمّم الإشعارات', 'صمّم إشعار النظام وعاينه حيًا.'),
    const SizedBox(height: 16),
    const SukoonNotificationDesignerStudio(dark: false),
  ]);
}

class V21CenterScreen extends StatelessWidget {
  const V21CenterScreen({super.key});

  @override
  Widget build(BuildContext context) => _page([
    _title('مركز', 'إشعاراتك بهدوء', 'مجموعات وقنوات وساعات هدوء وشارات.'),
    const SizedBox(height: 16),
    const SukoonNotificationCenterV21(dark: false),
  ]);
}

class V21ChannelsScreen extends StatelessWidget {
  const V21ChannelsScreen({super.key});

  @override
  Widget build(BuildContext context) => _page([
    _title('قنوات', 'قنوات وشارات', 'أهمية وصوت واهتزاز وشارة لكل قناة.'),
    const SizedBox(height: 16),
    const SukoonChannelGallery(dark: false),
  ]);
}
