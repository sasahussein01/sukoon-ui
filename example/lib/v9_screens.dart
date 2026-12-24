import 'package:sukoon_ui/sukoon_ui.dart';

/// Sukoon UI v9 demo screens: Agent Kit Pro, brand icons, connect buttons,
/// masonry discovery, island logos, agent summary, language chips.

const _sampleMessages = <SukoonAgentMessage>[
  SukoonAgentMessage.user('ابنِ لي شاشة محفظة هادئة وفاخرة بالمكتبة'),
  SukoonAgentMessage.assistant(
    'تمام، هبنيها بهوية سكون: زوايا بتلة، بذرة ذهبية، وحركة إزهار.',
    reasoning: 'أختار ثيم الزيتوني الليلي وأركّب كارت الرصيد والإجراءات.',
    reasoningDuration: Duration(seconds: 11),
    toolCalls: [
      SukoonToolCall(
        title: 'إنشاء ملف المحفظة',
        path: 'lib/wallet/wallet_screen.dart',
        added: 97,
        removed: 0,
      ),
      SukoonToolCall(
        title: 'تحديث الثيم',
        path: 'lib/theme/sukoon_theme.dart',
        added: 53,
        removed: 2,
      ),
    ],
    fileChanges: [
      SukoonFileChange(path: 'lib/wallet/wallet_screen.dart', added: 97),
      SukoonFileChange(
        path: 'lib/theme/sukoon_theme.dart',
        added: 53,
        removed: 2,
      ),
    ],
  ),
];

class AgentScreenV9 extends StatelessWidget {
  const AgentScreenV9({super.key});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: SukoonLuxury.agentDark(),
      child: const SukoonAgentScreen(
      title: 'سكون Agent',
      userName: 'أحمد',
      initialMessages: _sampleMessages,
      ),
    );
  }
}

class BrandIconsScreenV9 extends StatelessWidget {
  const BrandIconsScreenV9({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 130),
        children: [
          Text(
            'أيقونات العلامات واللغات',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 6),
          Text(
            '٤٤ علامة ولغة مرسومة كمتجهات أصلية مبسطة',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          const SukoonBrandGallery(crossAxisCount: 4),
        ],
      ),
    );
  }
}

class ConnectScreenV9 extends StatelessWidget {
  const ConnectScreenV9({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 130),
        children: [
          Text(
            'ربط الحسابات',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 6),
          const Text('الشعار والألوان يظهران تلقائيًا بجانب الزر'),
          const SizedBox(height: 24),
          for (final brand in const [
            SukoonBrand.gmail,
            SukoonBrand.google,
            SukoonBrand.github,
            SukoonBrand.apple,
            SukoonBrand.whatsapp,
            SukoonBrand.spotify,
          ]) ...[
            SukoonConnectButton(brand: brand, onPressed: () {}),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 12),
          SukoonConnectButton(
            brand: SukoonBrand.github,
            style: SukoonConnectButtonStyle.filled,
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}

class MasonryScreenV9 extends StatelessWidget {
  const MasonryScreenV9({super.key});

  @override
  Widget build(BuildContext context) => const SukoonDiscoveryFeed();
}

class IslandLogosScreenV9 extends StatelessWidget {
  const IslandLogosScreenV9({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 130),
        children: [
          Text(
            'جزيرة الشعارات',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 6),
          const Text('أي أيقونة أو شعار داخل إشعار الجزيرة'),
          const SizedBox(height: 20),
          const SukoonIslandLogoGallery(),
        ],
      ),
    );
  }
}

class AgentSummaryScreenV9 extends StatelessWidget {
  const AgentSummaryScreenV9({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 130),
        children: const [
          SukoonSummarySheet(
            steps: [
              SukoonAgentStep(
                title: 'فهم الطلب',
                subtitle: 'محفظة هادئة وفاخرة',
                status: SukoonStepStatus.done,
              ),
              SukoonAgentStep(
                title: 'Creating wallet_screen.dart',
                status: SukoonStepStatus.done,
              ),
              SukoonAgentStep(
                title: 'مراجعة التنسيق والألوان',
                status: SukoonStepStatus.active,
              ),
              SukoonAgentStep(title: 'التسليم مع لقطات'),
            ],
          ),
          SizedBox(height: 16),
          SukoonFilesChangedBar(
            files: [
              SukoonFileChange(path: 'lib/wallet/wallet_screen.dart', added: 97),
              SukoonFileChange(
                path: 'lib/theme/sukoon_theme.dart',
                added: 53,
                removed: 2,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class LanguageChipsScreenV9 extends StatelessWidget {
  const LanguageChipsScreenV9({super.key});

  @override
  Widget build(BuildContext context) {
    const files = [
      'main.py',
      'index.html',
      'styles.css',
      'app.js',
      'types.ts',
      'Main.java',
      'MainActivity.kt',
      'ContentView.swift',
      'main.dart',
      'server.go',
      'lib.rs',
      'Dockerfile',
    ];
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 130),
        children: [
          Text(
            'شرائح اللغات',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 6),
          const Text('الأيقونة واللون تلقائيًا من امتداد الملف'),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final file in files)
                SukoonLanguageChip.forFile(file, showExtension: true),
            ],
          ),
          const SizedBox(height: 24),
          const SukoonCodeBlockPro(
            code: "void main() {\n  runApp(const SukoonAgentApp());\n}",
            language: 'dart',
            fileName: 'main.dart',
          ),
        ],
      ),
    );
  }
}
