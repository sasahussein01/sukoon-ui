// Sukoon UI v6 part B tests: home widgets, standby, control center,
// lock screen, pay sheet + wallet passes, camera kit, lyrics /
// podcast / voice memo.
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';
// Legacy v6 home-widget shell; barrel hides it in favour of the v18
// data-driven SukoonHomeWidget, so qualify it explicitly here.
import 'package:sukoon_ui/src/sukoon/kits/sukoon_kits_v6a.dart' as v6a;

Widget _wrap(
  Widget child, {
  bool disableAnimations = false,
  bool scroll = true,
}) {
  return MaterialApp(
    theme: SukoonTheme.light(),
    darkTheme: SukoonTheme.dark(),
    locale: const Locale('ar'),
    supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    builder: (BuildContext context, Widget? appChild) {
      final MediaQueryData media = MediaQuery.of(context);
      return MediaQuery(
        data: media.copyWith(disableAnimations: disableAnimations),
        child: appChild ?? const SizedBox.shrink(),
      );
    },
    home: Scaffold(
      body: scroll
          ? SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: child,
            )
          : Padding(padding: const EdgeInsets.all(16), child: child),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    final TestWidgetsFlutterBinding binding =
        TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.views.first.physicalSize = const Size(390, 1400);
    binding.platformDispatcher.views.first.devicePixelRatio = 1;
  });

  tearDown(() {
    final TestWidgetsFlutterBinding binding =
        TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.views.first.resetPhysicalSize();
    binding.platformDispatcher.views.first.resetDevicePixelRatio();
  });

  group('home widgets smoke', () {
    testWidgets('all ready widgets pump without overflow', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          Column(
            children: <Widget>[
              const SukoonWeatherWidget(size: SukoonWidgetSize.medium),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(child: SukoonCalendarWidget()),
                  SizedBox(width: 12),
                  Expanded(child: SukoonBatteryWidget()),
                ],
              ),
              const SizedBox(height: 12),
              const Row(
                children: <Widget>[
                  Expanded(child: SukoonActivityWidget()),
                  SizedBox(width: 12),
                  Expanded(child: SukoonPhotosWidget()),
                ],
              ),
              const SizedBox(height: 12),
              const Row(
                children: <Widget>[
                  Expanded(child: SukoonRemindersWidget()),
                  SizedBox(width: 12),
                  Expanded(child: SukoonClockWidget()),
                ],
              ),
              const SizedBox(height: 12),
              const SukoonMusicWidget(),
              const SizedBox(height: 12),
              v6a.SukoonHomeWidget(
                size: SukoonWidgetSize.large,
                title: 'مخصص',
                icon: Icons.star_rounded,
                child: const Center(child: Text('محتوى')),
              ),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('القاهرة'), findsWidgets);
      expect(find.text('ليالي السكون'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('reminders toggle and music play toggle', (
      WidgetTester tester,
    ) async {
      int? toggledIndex;
      bool? toggledDone;
      bool? playing;
      await tester.pumpWidget(
        _wrap(
          Column(
            children: <Widget>[
              SukoonRemindersWidget(
                onToggle: (int i, bool done) {
                  toggledIndex = i;
                  toggledDone = done;
                },
              ),
              const SizedBox(height: 12),
              SukoonMusicWidget(onPlayPause: (bool p) => playing = p),
            ],
          ),
        ),
      );
      await tester.tap(find.text('شراء القهوة'));
      await tester.pump();
      expect(toggledIndex, 0);
      expect(toggledDone, isTrue);
      await tester.tap(find.bySemanticsLabel('تشغيل'));
      await tester.pump();
      expect(playing, isTrue);
    });

    testWidgets('widget stack swipes and reports page', (
      WidgetTester tester,
    ) async {
      int? page;
      await tester.pumpWidget(
        _wrap(
          SukoonWidgetStack(
            onPageChanged: (int p) => page = p,
            children: const <Widget>[
              SukoonWeatherWidget(),
              SukoonCalendarWidget(),
              SukoonBatteryWidget(),
            ],
          ),
          scroll: false,
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.byType(PageView)),
      );
      for (int i = 0; i < 6; i++) {
        await gesture.moveBy(const Offset(0, -20));
        await tester.pump(const Duration(milliseconds: 50));
      }
      await gesture.up();
      await tester.pumpAndSettle();
      expect(page, 1);
    });

    testWidgets('widget grid jiggle edit mode with minus badges', (
      WidgetTester tester,
    ) async {
      int? removed;
      bool? editing;
      await tester.pumpWidget(
        _wrap(
          SukoonWidgetGrid(
            onRemove: (int i) => removed = i,
            onEditModeChanged: (bool e) => editing = e,
            children: const <Widget>[
              SukoonWeatherWidget(),
              SukoonBatteryWidget(),
              SukoonClockWidget(),
              SukoonPhotosWidget(),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byIcon(Icons.remove_rounded), findsNothing);
      await tester.longPress(find.byType(SukoonWeatherWidget));
      await tester.pump(const Duration(milliseconds: 350));
      expect(editing, isTrue);
      expect(find.byIcon(Icons.remove_rounded), findsNWidgets(4));
      await tester.tap(find.byIcon(Icons.remove_rounded).first);
      await tester.pump();
      expect(removed, 0);
      await tester.tap(find.text('تم'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(editing, isFalse);
      expect(find.byIcon(Icons.remove_rounded), findsNothing);
    });

    testWidgets('grid edit mode is reduced-motion safe', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const SukoonWidgetGrid(
            editMode: true,
            children: <Widget>[SukoonWeatherWidget(), SukoonBatteryWidget()],
          ),
          disableAnimations: true,
        ),
      );
      await tester.pump();
      expect(find.byIcon(Icons.remove_rounded), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    });
  });

  group('standby + lock screen', () {
    testWidgets('standby modes and night tint', (WidgetTester tester) async {
      final DateTime t = DateTime(2026, 12, 24, 21, 41);
      for (final SukoonStandByMode mode in SukoonStandByMode.values) {
        await tester.pumpWidget(
          _wrap(SukoonStandBy(mode: mode, time: t, nightTint: true)),
        );
        await tester.pump();
        expect(find.text('9:41'), findsWidgets);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('lock screen + notification stack expands', (
      WidgetTester tester,
    ) async {
      int? tapped;
      await tester.pumpWidget(
        _wrap(
          SukoonLockScreen(
            time: DateTime(2026, 12, 24, 9, 41),
            liveActivities: const <Widget>[
              v6a.SukoonHomeWidget(
                title: 'نشاط مباشر',
                child: Text('الطلب في الطريق · ١٢ دقيقة'),
              ),
            ],
            onNotificationTap: (int i) => tapped = i,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('9:41'), findsOneWidget);
      expect(find.text('الطلب في الطريق · ١٢ دقيقة'), findsOneWidget);
      // Collapsed: only the first notification body is visible.
      expect(find.text('اجتماع الفريق بعد ساعة'), findsNothing);
      await tester.tap(find.text('سارة'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('اجتماع الفريق بعد ساعة'), findsOneWidget);
      await tester.ensureVisible(find.text('تذكير بالاجتماع'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('تذكير بالاجتماع'));
      await tester.pump();
      expect(tapped, 1);
      expect(tester.takeException(), isNull);
    });
  });

  group('control center', () {
    testWidgets('toggles, sliders and long-press expand', (
      WidgetTester tester,
    ) async {
      bool? wifi;
      bool? focus;
      double? brightness;
      await tester.pumpWidget(
        _wrap(
          SukoonControlCenter(
            onWifiChanged: (bool v) => wifi = v,
            onFocusChanged: (bool v) => focus = v,
            onBrightnessChanged: (double v) => brightness = v,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.bySemanticsLabel('الواي فاي: مفعّل'));
      await tester.pump();
      expect(wifi, isFalse);
      expect(find.bySemanticsLabel('الواي فاي: معطّل'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('التركيز: معطّل'));
      await tester.pump();
      expect(focus, isTrue);

      // Drag the brightness slider down.
      final Finder slider = find.byType(SukoonVerticalSlider).first;
      await tester.drag(slider, const Offset(0, 60));
      await tester.pump();
      expect(brightness, isNotNull);
      expect(brightness!, lessThan(0.72));

      // Long-press a tile expands its detail strip.
      await tester.longPress(find.bySemanticsLabel('الكشاف: معطّل'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.textContaining('الكشاف —'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('pay + wallet', () {
    testWidgets('pay sheet state flow: idle -> verifying -> success', (
      WidgetTester tester,
    ) async {
      final List<SukoonPayState> states = <SukoonPayState>[];
      bool succeeded = false;
      await tester.pumpWidget(
        _wrap(
          SukoonPaySheet(
            amount: 48.5,
            onSuccess: () => succeeded = true,
            onStateChanged: states.add,
          ),
        ),
      );
      await tester.pump();
      expect(find.text('تأكيد بالوجه'), findsOneWidget);
      await tester.tap(find.text('تأكيد بالوجه'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('جارٍ التحقق…'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1300));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('تم الدفع بنجاح'), findsOneWidget);
      expect(succeeded, isTrue);
      expect(states, <SukoonPayState>[
        SukoonPayState.verifying,
        SukoonPayState.success,
      ]);
    });

    test('barcode painter is deterministic per seed', () {
      final List<double> a = SukoonBarcodePainter.barWidthsFor('SK-1234');
      final List<double> b = SukoonBarcodePainter.barWidthsFor('SK-1234');
      final List<double> c = SukoonBarcodePainter.barWidthsFor('SK-9999');
      expect(a, b);
      expect(a, isNot(c));
      expect(a.length, 42);
      expect(a.every((double w) => w >= 1 && w <= 3), isTrue);
    });

    testWidgets('wallet pass + pass stack cycles', (WidgetTester tester) async {
      int? front;
      await tester.pumpWidget(
        _wrap(
          SukoonPassStack(
            onFrontChanged: (int i) => front = i,
            passes: const <SukoonWalletPass>[
              SukoonWalletPass(
                title: 'القاهرة ← دبي',
                subtitle: 'رحلة SK 204',
                holder: 'أحمد رضا',
                seed: 'SK204-A1',
                fields: <SukoonPassField>[
                  SukoonPassField(label: 'البوابة', value: 'B7'),
                  SukoonPassField(label: 'المقعد', value: '14A'),
                ],
              ),
              SukoonWalletPass(
                kind: SukoonPassKind.ticket,
                title: 'حفل ليالي السكون',
                subtitle: 'الجمعة ٨ مساءً',
                seed: 'TKT-88',
              ),
              SukoonWalletPass(
                kind: SukoonPassKind.loyalty,
                title: 'نقاط السكون',
                subtitle: '٢٤٠٠ نقطة',
                seed: 'LOY-7',
              ),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('القاهرة ← دبي'), findsOneWidget);
      await tester.tap(find.text('القاهرة ← دبي'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(front, 1);
      expect(find.text('حفل ليالي السكون'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('camera kit', () {
    testWidgets('modes, zoom, focus tap and shutter', (
      WidgetTester tester,
    ) async {
      SukoonCameraMode? mode;
      SukoonCameraMode? captured;
      double? zoom;
      await tester.pumpWidget(
        _wrap(
          SukoonCameraKit(
            onModeChanged: (SukoonCameraMode m) => mode = m,
            onCapture: (SukoonCameraMode m) => captured = m,
            onZoomChanged: (double z) => zoom = z,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.bySemanticsLabel('تقريب 2.0'));
      await tester.pump();
      expect(zoom, 2);

      // Tap the viewfinder to focus (upper area, away from controls).
      final Offset topLeft = tester.getTopLeft(find.byType(SukoonCameraKit));
      await tester.tapAt(topLeft + const Offset(150, 160));
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull);

      await tester.tap(find.bySemanticsLabel('التقاط صورة'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(captured, SukoonCameraMode.photo);

      await tester.tap(find.text('فيديو'));
      await tester.pump();
      expect(mode, SukoonCameraMode.video);
      await tester.tap(find.bySemanticsLabel('بدء التسجيل'));
      await tester.pump();
      expect(find.text('جارٍ التسجيل'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('إيقاف التسجيل'));
      await tester.pump();
      expect(find.text('جارٍ التسجيل'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('lyrics / podcast / voice memo', () {
    testWidgets('lyrics highlight + tap', (WidgetTester tester) async {
      int? tapped;
      await tester.pumpWidget(
        _wrap(
          SukoonLyricsView(
            lines: const <String>[
              'في هدوء الليل يأتي النور',
              'ويسكن القلب بعد العبور',
              'يا سكون الروح يا أجمل حضور',
              'نمشي على مهلٍ نحو السرور',
              'وتزهر الدنيا بلا غرور',
            ],
            activeIndex: 2,
            onLineTap: (int i) => tapped = i,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('يا سكون الروح يا أجمل حضور'), findsOneWidget);
      await tester.tap(find.text('ويسكن القلب بعد العبور'));
      await tester.pump();
      expect(tapped, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('podcast play, skip and speed', (WidgetTester tester) async {
      bool? playing;
      double? speed;
      Duration? seeked;
      await tester.pumpWidget(
        _wrap(
          SukoonPodcastPlayer(
            onPlayPause: (bool p) => playing = p,
            onSpeedChanged: (double s) => speed = s,
            onSeek: (Duration d) => seeked = d,
          ),
        ),
      );
      await tester.pump();
      expect(find.text('13:05'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('تقديم ٣٠ ثانية'));
      await tester.pump();
      expect(seeked, const Duration(minutes: 13, seconds: 35));
      expect(find.text('13:35'), findsOneWidget);

      await tester.tap(find.text('1.0×'));
      await tester.pump();
      expect(speed, 1.25);

      await tester.tap(find.bySemanticsLabel('تشغيل'));
      await tester.pump(const Duration(seconds: 2));
      expect(playing, isTrue);
      await tester.tap(find.bySemanticsLabel('إيقاف مؤقت'));
      await tester.pump();
      expect(playing, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('voice memo record / stop', (WidgetTester tester) async {
      Duration? recorded;
      await tester.pumpWidget(
        _wrap(SukoonVoiceMemoRecorder(onStop: (Duration d) => recorded = d)),
      );
      await tester.pump();
      expect(find.text('00:00'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('بدء التسجيل'));
      await tester.pump(const Duration(milliseconds: 550));
      expect(find.text('جارٍ التسجيل…'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('إيقاف التسجيل'));
      await tester.pump();
      expect(recorded, isNotNull);
      expect(recorded!.inMilliseconds, greaterThanOrEqualTo(500));
      expect(tester.takeException(), isNull);
    });
  });
}
