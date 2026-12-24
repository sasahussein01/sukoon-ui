import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v8 demo screen: «المنصات» — the multi-platform family.
// Flutter stays the flagship at the repo root; SwiftUI, React Native, Web,
// Jetpack Compose and design tokens live under packages/.

class _Platform {
  const _Platform({
    required this.icon,
    required this.name,
    required this.arabic,
    required this.status,
    required this.path,
    required this.snippet,
  });

  final IconData icon;
  final String name;
  final String arabic;
  final String status;
  final String path;
  final String snippet;
}

const _platforms = <_Platform>[
  _Platform(
    icon: Icons.flutter_dash_rounded,
    name: 'Flutter',
    arabic: 'المنصة الرائدة — 629 نوعًا و14 موديولًا',
    status: 'رائدة · v8.0.0',
    path: 'جذر المستودع',
    snippet:
        "sukoon_ui:\n"
        "  git:\n"
        "    url: https://github.com/\n"
        "      sasahussein01/sukoon-ui.git\n"
        "    ref: v8.0.0",
  ),
  _Platform(
    icon: Icons.phone_iphone_rounded,
    name: 'SwiftUI',
    arabic: 'iOS 17+ وmacOS 14+ — زوايا بتلة وجزيرة',
    status: 'حزمة محلية',
    path: 'packages/sukoon-swiftui',
    snippet:
        '.package(path:\n'
        '  "../sukoon-ui/packages/\n'
        '   sukoon-swiftui")\n'
        '// .sukoonTheme(.sukoon)',
  ),
  _Platform(
    icon: Icons.hub_outlined,
    name: 'React Native',
    arabic: 'Expo وRN — بلا تبعيات أصلية، Animated فقط',
    status: 'TypeScript صارم',
    path: 'packages/sukoon-react-native',
    snippet:
        'npm install file:../sukoon-ui/\n'
        '  packages/sukoon-react-native\n'
        '<SukoonProvider preset="sukoon">',
  ),
  _Platform(
    icon: Icons.language_rounded,
    name: 'Web',
    arabic: 'CSS لأي إطار + مكوّنات React',
    status: 'CSS + React',
    path: 'packages/sukoon-web',
    snippet:
        '<html dir="rtl"\n'
        '  data-sukoon-preset="sukoon">\n'
        '<button class="sk-btn\n'
        '  sk-btn--primary">ابدأ</button>',
  ),
  _Platform(
    icon: Icons.token_outlined,
    name: 'Tokens',
    arabic: 'مصدر الحقيقة: CSS وTS وSwift وKotlin وDart',
    status: '2603 فحص اتساق',
    path: 'packages/sukoon-tokens',
    snippet:
        'python3 generate.py\n'
        'python3 check_consistency.py\n'
        '// OK: 2603 checks',
  ),
  _Platform(
    icon: Icons.android_rounded,
    name: 'Jetpack Compose',
    arabic: 'أندرويد أصلي — 22 مكوّنًا بـ Kotlin',
    status: 'مضمّنة · Kotlin',
    path: 'packages/sukoon-compose',
    snippet:
        'SukoonTheme(\n'
        '  preset = SukoonPreset.Sukoon\n'
        ') {\n'
        '  SukoonButton("ابدأ") { }\n'
        '}',
  ),
];

/// «المنصات» — v8 multi-platform showcase.
class PlatformsScreen extends StatelessWidget {
  const PlatformsScreen({super.key});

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
              Flexible(
                child: Text('المنصات', style: theme.textTheme.headlineMedium),
              ),
              const SizedBox(width: 8),
              const SukoonSeedDot(size: 9),
              const Spacer(),
              Chip(
                label: const Text('v8.0.0'),
                backgroundColor: scheme.primaryContainer,
                side: BorderSide.none,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'هوية واحدة على كل منصة: زوايا بتلة، بذرة ذهبية، '
            'وعشر هويات لونية — وفلاتر هي الرائدة.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          // Preset dots: the 10 shared identities.
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'الهويات العشر المشتركة',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final preset in SukoonPreset.values)
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: preset.seed,
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(12),
                                  topRight: Radius.circular(12),
                                  bottomLeft: Radius.circular(12),
                                  bottomRight: Radius.circular(4),
                                ),
                                border: Border.all(
                                  color: scheme.outlineVariant,
                                ),
                              ),
                              child: Align(
                                alignment: Alignment.bottomLeft,
                                child: Container(
                                  width: 7,
                                  height: 7,
                                  margin: const EdgeInsets.all(3),
                                  decoration: BoxDecoration(
                                    color: preset.accent,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              preset.arabicLabel,
                              style: theme.textTheme.labelSmall,
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < _platforms.length; i++) ...[
            SukoonBloomIn(
              index: i,
              child: _PlatformCard(platform: _platforms[i]),
            ),
            if (i != _platforms.length - 1) const SizedBox(height: 14),
          ],
          const SizedBox(height: 18),
          Text(
            'التفاصيل والمصفوفة الكاملة في docs/PLATFORMS.md — '
            'وكل حزمة تحمل README خاصًا بها داخل packages/.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}

class _PlatformCard extends StatelessWidget {
  const _PlatformCard({required this.platform});

  final _Platform platform;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: SukoonRadius.petalSmall,
                  ),
                  child: Icon(
                    platform.icon,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            platform.name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      Text(
                        platform.arabic,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Chip(
                  label: Text(platform.status),
                  visualDensity: VisualDensity.compact,
                  backgroundColor: scheme.tertiaryContainer,
                  side: BorderSide.none,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Text(
                  platform.snippet,
                  style: TextStyle(
                    fontFamily: 'SukoonSans',
                    fontSize: 11.5,
                    height: 1.55,
                    color: scheme.onSurface,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const SukoonSeedDot(size: 6),
                const SizedBox(width: 6),
                Expanded(
                  child: Directionality(
                    textDirection: platform.path.contains('/')
                        ? TextDirection.ltr
                        : TextDirection.rtl,
                    child: Align(
                      alignment: platform.path.contains('/')
                          ? Alignment.centerLeft
                          : Alignment.centerRight,
                      child: Text(
                        platform.path,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
