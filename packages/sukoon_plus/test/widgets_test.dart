// Sukoon Plus widget tests — every card renders in Arabic RTL with
// mock data, no accounts, devices or network involved.

import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_plus/sukoon_plus.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Widget _host(Widget child) {
  return MaterialApp(
    theme: SukoonTheme.light(),
    home: Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: child,
      ),
    ),
  );
}

void main() {
  testWidgets('AI provider card + picker render Arabic', (
    WidgetTester tester,
  ) async {
    SukoonAiProvider? picked;
    await tester.pumpWidget(
      _host(
        Column(
          children: <Widget>[
            SukoonAiProviderCard(
              provider: SukoonAiProvider.anthropic,
              selected: true,
              onSelect: () {},
            ),
            const SizedBox(height: 12),
            SukoonAiProviderPicker(
              provider: SukoonAiProvider.openAi,
              modelId: 'gpt-4o',
              onChanged: (SukoonAiProvider p, String modelId) => picked = p,
            ),
          ],
        ),
      ),
    );
    expect(find.text('أنثروبيك'), findsWidgets);
    expect(find.text('وضع تجريبي'), findsOneWidget);
    await tester.tap(find.text('جيميني'));
    expect(picked, SukoonAiProvider.gemini);
  });

  testWidgets('AI chat panel streams a mock reply', (
    WidgetTester tester,
  ) async {
    final SukoonAiClient client = SukoonAiClient(
      config: const SukoonAiConfig(mockChunkDelay: Duration.zero),
    );
    await tester.pumpWidget(
      _host(SukoonAiChatPanel(client: client, height: 480)),
    );
    await tester.enterText(find.byType(TextField), 'ما هو سكون؟');
    await tester.tap(find.text('إرسال'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();
    expect(find.textContaining('ردّ تجريبي'), findsOneWidget);
    client.dispose();
  });

  testWidgets('paywall shows mock products and buys', (
    WidgetTester tester,
  ) async {
    final SukoonPayments payments = SukoonPayments(
      config: const SukoonPaymentsConfig(mockDelay: Duration.zero),
    );
    await tester.pumpWidget(_host(SukoonPaywall(payments: payments)));
    await tester.pumpAndSettle();
    expect(find.text('سكون بلس — شهري'), findsOneWidget);
    expect(find.text('الأكثر اختيارًا'), findsOneWidget);
    await tester.tap(find.text('اشترك الآن').first);
    await tester.pumpAndSettle();
    expect(find.text('مفعّل لديك'), findsOneWidget);
    expect(find.text('تم الشراء بنجاح'), findsOneWidget);
    payments.dispose();
  });

  testWidgets('stripe card mock-pays with Arabic result', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(
        SukoonStripeCard(
          stripeBridge: SukoonStripe(
            config: const SukoonStripeConfig(mockDelay: Duration.zero),
          ),
        ),
      ),
    );
    expect(find.text('الدفع بالبطاقة'), findsOneWidget);
    await tester.tap(find.text('ادفع بالبطاقة'));
    await tester.pumpAndSettle();
    expect(find.textContaining('دفع تجريبي ناجح'), findsOneWidget);
  });

  testWidgets('ads mock cards are labelled', (WidgetTester tester) async {
    await tester.pumpWidget(
      _host(
        const Column(
          children: <Widget>[
            SukoonBannerAdCard(),
            SizedBox(height: 12),
            SukoonNativeAdCard(),
          ],
        ),
      ),
    );
    expect(find.text('مساحة إعلانية'), findsOneWidget);
    expect(find.text('إعلان مموّل'), findsOneWidget);
  });

  testWidgets('voice panel shows orb and listens in mock mode', (
    WidgetTester tester,
  ) async {
    final SukoonVoice voice = SukoonVoice(
      config: const SukoonVoiceConfig(
        mockDelay: Duration(milliseconds: 30),
        mockPhraseAr: 'افتح الخريطة',
      ),
    );
    String? heard;
    await tester.pumpWidget(
      _host(
        SukoonPlusVoicePanel(
          voice: voice,
          onFinalResult: (String text) => heard = text,
        ),
      ),
    );
    expect(find.byType(SukoonVoiceOrb), findsOneWidget);
    expect(find.text('المساعد الصوتي'), findsOneWidget);
    await tester.tap(find.text('استمع'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(heard, 'افتح الخريطة');
    expect(find.textContaining('افتح الخريطة'), findsOneWidget);
    voice.dispose();
  });

  testWidgets('device info card shows mock snapshot', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_host(const SukoonDeviceInfoCard()));
    await tester.pumpAndSettle();
    expect(find.text('الجهاز والتطبيق'), findsOneWidget);
    expect(find.textContaining('Sukoon-Home'), findsOneWidget);
  });

  testWidgets('browser screen island bar without WebView', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: SukoonTheme.light(),
        home: const SukoonBrowserScreen(
          initialUrl: 'sukoon.dev',
          enableWebView: false,
        ),
      ),
    );
    expect(find.byIcon(Icons.lock_rounded), findsOneWidget);
    expect(find.textContaining('https://sukoon.dev'), findsWidgets);
    expect(find.text('معاينة المتصفح (بدون WebView)'), findsOneWidget);
  });

  testWidgets('BLE scanner card discovers mock devices', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(
        SukoonBleScannerCard(
          scanner: SukoonMockBleScanner(stepDelay: Duration.zero),
        ),
      ),
    );
    await tester.tap(find.text('ابدأ المسح'));
    await tester.pumpAndSettle();
    expect(find.text('سماعات سكون'), findsOneWidget);
    expect(find.textContaining('إشارة ممتازة'), findsOneWidget);
  });

  testWidgets('NFC card reads a mock tag', (WidgetTester tester) async {
    await tester.pumpWidget(_host(const SukoonNfcCard()));
    await tester.pumpAndSettle();
    expect(find.text('قارئ NFC'), findsOneWidget);
    await tester.tap(find.text('ابدأ القراءة'));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    expect(find.textContaining('بطاقة سكون التجريبية'), findsOneWidget);
  });

  testWidgets('video player poster when disabled', (WidgetTester tester) async {
    await tester.pumpWidget(
      _host(
        const SukoonVideoPlayer(
          source: SukoonNetworkVideo('https://example.com/v.mp4'),
          titleAr: 'فيديو تعريفي بسكون',
          enablePlayer: false,
        ),
      ),
    );
    expect(find.text('فيديو تعريفي بسكون'), findsOneWidget);
    expect(find.text('معاينة فيديو (المشغّل معطّل)'), findsOneWidget);
  });

  testWidgets('directions card shows ETA and steps', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _host(
        SukoonDirectionsCard(
          departure: DateTime(2026, 1, 1, 10, 0),
          onStart: () {},
        ),
      ),
    );
    expect(find.text('إلى مدينة نصر'), findsOneWidget);
    expect(find.text('٣٦ دقيقة'), findsOneWidget);
    expect(find.text('١٠:٣٦ ص'), findsOneWidget);
    expect(find.textContaining('ازدحام يضيف'), findsOneWidget);
    expect(find.text('ابدأ الملاحة'), findsOneWidget);
  });

  testWidgets('analytics debug card lists recent events', (
    WidgetTester tester,
  ) async {
    final SukoonAnalytics analytics = SukoonAnalytics();
    await analytics.logEvent('app_open');
    await tester.pumpWidget(
      _host(SukoonAnalyticsDebugCard(analytics: analytics)),
    );
    expect(find.text('التحليلات'), findsOneWidget);
    expect(find.text('app_open'), findsOneWidget);
  });
}
