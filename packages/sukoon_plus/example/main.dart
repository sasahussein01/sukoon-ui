// Sukoon Plus — مثال شامل: كل التكاملات في شاشة واحدة بالوضع
// التجريبي (بدون مفاتيح أو حسابات). فعّل الوضع الحقيقي لكل تكامل
// على حدة كما في README.
// Sukoon Plus example: every integration on one screen in mock mode
// (no keys or accounts). Enable live mode per integration per README.

import 'package:sukoon_plus/sukoon_plus.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

void main() => runApp(const SukoonPlusExample());

class SukoonPlusExample extends StatelessWidget {
  const SukoonPlusExample({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: SukoonTheme.light(),
      darkTheme: SukoonTheme.dark(),
      home: const _PlusHome(),
    );
  }
}

class _PlusHome extends StatefulWidget {
  const _PlusHome();

  @override
  State<_PlusHome> createState() => _PlusHomeState();
}

class _PlusHomeState extends State<_PlusHome> {
  final SukoonAnalytics _analytics = SukoonAnalytics(
    sinks: <SukoonAnalyticsSink>[
      SukoonMemoryAnalyticsSink(),
      const SukoonConsoleAnalyticsSink(),
    ],
  );

  @override
  void initState() {
    super.initState();
    _analytics.logScreen('sukoon_plus_example');
    _analytics.funnelStep('onboarding', 'opened');
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('سكون بلس — كل التكاملات')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            const _SectionTitle('الذكاء الاصطناعي'),
            const SukoonAiChatPanel(height: 460),
            const SizedBox(height: 12),
            const SukoonAiProviderCard(provider: SukoonAiProvider.gemini),
            const _SectionTitle('المدفوعات'),
            const SukoonPaywall(),
            const SizedBox(height: 12),
            const SukoonStripeCard(),
            const _SectionTitle('الصوت'),
            const SukoonPlusVoicePanel(),
            const _SectionTitle('الإعلانات'),
            const SukoonBannerAdCard(),
            const SizedBox(height: 12),
            const SukoonNativeAdCard(),
            const _SectionTitle('الجهاز والمتصفح'),
            const SukoonDeviceInfoCard(),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => sukoonOpenBrowser(
                context,
                'https://flutter.dev',
                titleAr: 'متصفح سكون',
              ),
              icon: const Icon(Icons.language_rounded),
              label: const Text('افتح متصفح سكون الداخلي'),
            ),
            const _SectionTitle('العتاد القريب'),
            const SukoonBleScannerCard(),
            const SizedBox(height: 12),
            const SukoonNfcCard(),
            const _SectionTitle('الفيديو'),
            const SukoonVideoPlayer(
              source: SukoonNetworkVideo(
                'https://flutter.github.io/assets-for-api-docs/'
                'assets/videos/bee.mp4',
              ),
              titleAr: 'فيديو تجريبي — نحلة سكون',
            ),
            const _SectionTitle('الاتجاهات'),
            SukoonDirectionsCard(onStart: () {}),
            const _SectionTitle('التحليلات'),
            SukoonAnalyticsDebugCard(analytics: _analytics),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.textAr);

  final String textAr;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 24, 4, 12),
      child: Text(
        textAr,
        style: Theme.of(context).textTheme.titleLarge
            ?.copyWith(fontWeight: FontWeight.w800),
      ),
    );
  }
}
