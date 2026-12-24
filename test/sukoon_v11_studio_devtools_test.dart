// Sukoon UI v11 — Studio Pro + DevTools overlay tests.
// Imports the new libraries directly (coordinator wires the exports).

import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: SukoonLuxury.calmLight(),
    locale: const Locale('ar'),
    supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: Scaffold(body: child),
  );
}

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 350));
  await tester.pump(const Duration(milliseconds: 350));
}

void main() {
  group('playground codegen (pure)', () {
    test('button variants, disabled and preset note', () {
      final String filled = SukoonPlaygroundCodeGen.generate(
        const SukoonPlaygroundSpec(label: 'تابع'),
      );
      expect(filled, contains('FilledButton('));
      expect(filled, contains("Text('تابع')"));
      expect(filled, contains('SukoonPetalBorder'));

      final String outlined = SukoonPlaygroundCodeGen.generate(
        const SukoonPlaygroundSpec(
          variant: SukoonPlaygroundVariant.outlined,
          enabled: false,
          preset: SukoonPreset.ocean,
        ),
      );
      expect(outlined, contains('OutlinedButton('));
      expect(outlined, contains('onPressed: null'));
      expect(outlined, contains('SukoonPreset.ocean'));
    });

    test('every component generates its widget; labels are escaped', () {
      for (final SukoonPlaygroundComponent component
          in SukoonPlaygroundComponent.values) {
        final String code = SukoonPlaygroundCodeGen.generate(
          SukoonPlaygroundSpec(component: component, label: "it's"),
        );
        expect(code, isNotEmpty, reason: '$component');
        expect(code, isNot(contains("Text('it's')")), reason: '$component');
      }
      expect(
        SukoonPlaygroundCodeGen.generate(
          const SukoonPlaygroundSpec(
            component: SukoonPlaygroundComponent.slider,
            value: 0.25,
          ),
        ),
        contains('value: 0.25'),
      );
    });

    test('icon, animation, sound and preset snippets', () {
      expect(
        SukoonPlaygroundCodeGen.iconCode(
          SukoonIconName.wallet,
          size: 40,
          filled: true,
        ),
        allOf(contains('SukoonIconName.wallet'), contains('filled: true')),
      );
      final String animation = SukoonPlaygroundCodeGen.animationCode(
        effect: SukoonStudioEffect.bloom,
        durationMs: 460,
        curve: SukoonStudioCurve.bloom,
      );
      expect(animation, contains('ScaleTransition'));
      expect(animation, contains('SukoonMotion.bloomCurve'));
      expect(animation, contains('milliseconds: 460'));

      final String sequence = SukoonPlaygroundCodeGen.soundSequenceCode(
        const <SukoonStudioSound>[
          SukoonStudioSound.tap,
          SukoonStudioSound.success,
        ],
      );
      expect(sequence, contains('SukoonSound.tap'));
      expect(sequence, contains('SukoonSound.success'));
      expect(
        SukoonPlaygroundCodeGen.soundSequenceCode(const <SukoonStudioSound>[]),
        contains('//'),
      );
      expect(
        SukoonPlaygroundCodeGen.presetCode(SukoonPreset.violet),
        contains('SukoonPreset.violet'),
      );
    });

    test('grid painter columns respect RTL and margins', () {
      const SukoonGridPainter rtl = SukoonGridPainter(
        columns: 4,
        gutter: 16,
        margin: 20,
        baseline: 8,
        columnColor: Colors.teal,
        baselineColor: Colors.amber,
        rulerColor: Colors.grey,
      );
      final List<Rect> rects = rtl.columnRects(const Size(390, 800));
      expect(rects, hasLength(4));
      // First RTL column hugs the right margin.
      expect(rects.first.right, closeTo(370, 0.01));
      expect(rects.last.left, closeTo(20, 0.01));
    });
  });

  group('devtools logic (pure)', () {
    test('frame stats compute fps, jank and p95', () {
      final SukoonFrameStats stats = SukoonFrameStats.fromDurations(
        const <Duration>[
          Duration(milliseconds: 8),
          Duration(milliseconds: 10),
          Duration(milliseconds: 20),
          Duration(milliseconds: 40),
        ],
      );
      expect(stats.sampleCount, 4);
      expect(stats.jankCount, 2);
      expect(stats.severeJankCount, 1);
      expect(stats.worstMs, 40);
      expect(stats.fps, greaterThan(0));
      expect(SukoonFrameStats.fromDurations(const <Duration>[]).fps, 0);
    });

    test('audit checks flag contrast, touch and overflow', () {
      expect(
        SukoonDesignAudit.checkContrast(
          foreground: Colors.white,
          background: Colors.white,
          label: 'أبيض على أبيض',
        ),
        isNotNull,
      );
      expect(
        SukoonDesignAudit.checkContrast(
          foreground: Colors.black,
          background: Colors.white,
          label: 'أسود على أبيض',
        ),
        isNull,
      );
      expect(
        SukoonDesignAudit.checkTouchTarget(
          size: const Size(32, 48),
          label: 'زر صغير',
        ),
        isNotNull,
      );
      expect(
        SukoonDesignAudit.checkTouchTarget(
          size: const Size(48, 48),
          label: 'زر سليم',
        ),
        isNull,
      );
      expect(
        SukoonDesignAudit.checkOverflowRisk(
          text: 'نص طويل جدًا لا يتسع في هذا العرض الضيق أبدًا',
          availableWidth: 80,
          fontSize: 16,
        ),
        isNotNull,
      );
    });

    test('network entry status helpers', () {
      const SukoonNetworkLogEntry ok = SukoonNetworkLogEntry(
        method: 'GET',
        url: '/items',
        statusCode: 200,
        duration: Duration(milliseconds: 90),
      );
      const SukoonNetworkLogEntry slowError = SukoonNetworkLogEntry(
        method: 'POST',
        url: '/pay',
        statusCode: 500,
        duration: Duration(milliseconds: 1200),
      );
      expect(ok.isSuccess, isTrue);
      expect(ok.statusLabel, 'ناجح');
      expect(slowError.isError, isTrue);
      expect(slowError.isSlow, isTrue);
    });

    test('frame graph painter paints without error', () {
      final ui.PictureRecorder recorder = ui.PictureRecorder();
      final Canvas canvas = Canvas(recorder);
      const SukoonFrameGraphPainter(
        samplesMs: <double>[8, 12, 22, 9, 45, 11],
        barColor: Colors.teal,
        jankColor: Colors.red,
        budgetColor: Colors.amber,
      ).paint(canvas, const Size(300, 120));
      expect(recorder.endRecording(), isNotNull);
    });
  });

  group('studio widgets', () {
    testWidgets('playground renders and prop edits update preview + code', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      SukoonPlaygroundSpec? latest;
      await tester.pumpWidget(
        _wrap(
          SukoonComponentPlayground(
            onSpecChanged: (SukoonPlaygroundSpec spec) => latest = spec,
          ),
        ),
      );
      await _settle(tester);
      expect(find.text('ملعب المكوّنات'), findsOneWidget);
      expect(find.byType(FilledButton), findsWidgets);
      expect(tester.takeException(), isNull);

      await tester.enterText(find.byType(TextField), 'مرحبا سكون');
      await _settle(tester);
      expect(latest?.label, 'مرحبا سكون');
      // Preview button + generated code both carry the new label.
      expect(find.text('مرحبا سكون'), findsWidgets);
      await tester.tap(find.text('بطاقة').first);
      await _settle(tester);
      expect(latest?.component, SukoonPlaygroundComponent.card);
      expect(find.text('بطاقة بتلة هادئة بنقطة بذرة ذهبية'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byType(SukoonCodePanel),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await _settle(tester);
      final SukoonCodePanel panel = tester.widget<SukoonCodePanel>(
        find.byType(SukoonCodePanel),
      );
      expect(panel.code, contains("Text('مرحبا سكون')"));
      expect(tester.takeException(), isNull);
    });

    testWidgets('studio pro tabs: marketplace applies preset via callback', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      SukoonPreset? applied;
      await tester.pumpWidget(
        _wrap(
          SukoonStudioPro(onPresetApplied: (SukoonPreset p) => applied = p),
        ),
      );
      await _settle(tester);
      expect(find.text('استوديو سكون برو'), findsOneWidget);

      await tester.tap(find.text('الثيمات').first);
      await _settle(tester);
      expect(find.text('سوق الثيمات'), findsOneWidget);
      await tester.tap(find.text('محيط').first);
      await _settle(tester);
      expect(applied, SukoonPreset.ocean);
      expect(tester.takeException(), isNull);
    });

    testWidgets('icon, animation and sound studios render and compose', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      final List<SukoonStudioSound> played = <SukoonStudioSound>[];
      await tester.pumpWidget(
        _wrap(SukoonSoundStudio(onPlaySound: played.add)),
      );
      await _settle(tester);
      expect(find.text('استوديو الصوت'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.add).first);
      await _settle(tester);
      expect(find.textContaining('1.'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.play_arrow).first);
      await tester.pump();
      expect(played, isNotEmpty);

      await tester.pumpWidget(_wrap(const SukoonIconStudio()));
      await _settle(tester);
      expect(find.text('استوديو الأيقونات'), findsOneWidget);
      expect(find.byType(SukoonIcon), findsWidgets);

      await tester.pumpWidget(_wrap(const SukoonAnimationStudio()));
      await _settle(tester);
      expect(find.text('استوديو الحركة'), findsOneWidget);
      await tester.tap(find.text('إعادة التشغيل'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.takeException(), isNull);
    });

    testWidgets('grid overlay tap shows spacing measurements', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(
        _wrap(
          const SizedBox(
            height: 400,
            child: SukoonGridOverlay(child: ColoredBox(color: Colors.white)),
          ),
        ),
      );
      await _settle(tester);
      await tester.tapAt(const Offset(120, 160));
      await _settle(tester);
      expect(find.textContaining('من البداية'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('devtools overlay', () {
    testWidgets('controller toggle shows panel; network log renders', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      final SukoonDevToolsController controller = SukoonDevToolsController();
      addTearDown(controller.dispose);
      controller.logNetwork(
        const SukoonNetworkLogEntry(
          method: 'GET',
          url: 'https://api.example.com/items',
          statusCode: 200,
          duration: Duration(milliseconds: 84),
        ),
      );
      controller.setStateValue('المستخدم', 'سارة');
      await tester.pumpWidget(
        _wrap(
          SukoonDevToolsOverlay(
            controller: controller,
            initialFrameSamples: const <Duration>[
              Duration(milliseconds: 9),
              Duration(milliseconds: 21),
              Duration(milliseconds: 11),
            ],
            child: const Center(child: Text('التطبيق')),
          ),
        ),
      );
      await _settle(tester);
      expect(find.text('أدوات مطوّر سكون'), findsNothing);

      controller.show();
      await _settle(tester);
      expect(find.text('أدوات مطوّر سكون'), findsOneWidget);
      expect(find.text('إطار/ثانية'), findsOneWidget);
      expect(find.text('إطارات متعثرة'), findsOneWidget);

      await tester.ensureVisible(find.text('الشبكة').first);
      await tester.pump();
      await tester.tap(find.text('الشبكة').first);
      await _settle(tester);
      expect(find.text('https://api.example.com/items'), findsOneWidget);
      expect(find.text('200'), findsOneWidget);
      expect(find.text('84ms'), findsOneWidget);

      await tester.ensureVisible(find.text('الحالة').first);
      await tester.pump();
      await tester.tap(find.text('الحالة').first);
      await _settle(tester);
      expect(find.text('سارة'), findsOneWidget);

      await tester.ensureVisible(find.text('التدقيق').first);
      await tester.pump();
      await tester.tap(find.text('التدقيق').first);
      await _settle(tester);
      expect(tester.takeException(), isNull);

      controller.hide();
      await _settle(tester);
      expect(find.text('أدوات مطوّر سكون'), findsNothing);
    });

    testWidgets('long-press hotspot toggles; rebuild counter counts', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      SukoonRebuildRegistry.instance.reset();
      await tester.pumpWidget(
        _wrap(
          const SukoonDevToolsOverlay(
            child: Center(
              child: SukoonRebuildCounter(
                label: 'بطاقة اختبار',
                child: Text('محتوى'),
              ),
            ),
          ),
        ),
      );
      await _settle(tester);
      expect(
        SukoonRebuildRegistry.instance.countFor('بطاقة اختبار'),
        greaterThan(0),
      );

      // Hotspot sits at the directional end: left in RTL.
      await tester.longPressAt(const Offset(32, 812));
      await _settle(tester);
      expect(find.text('أدوات مطوّر سكون'), findsOneWidget);

      await tester.ensureVisible(find.text('إعادة البناء').first);
      await tester.pump();
      await tester.tap(find.text('إعادة البناء').first);
      await _settle(tester);
      expect(find.text('بطاقة اختبار'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('disabled overlay renders child untouched', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(
        _wrap(
          const SukoonDevToolsOverlay(
            enabled: false,
            child: Center(child: Text('فقط التطبيق')),
          ),
        ),
      );
      await _settle(tester);
      expect(find.text('فقط التطبيق'), findsOneWidget);
      expect(find.byType(SukoonSeedDot), findsNothing);
    });
  });
}
