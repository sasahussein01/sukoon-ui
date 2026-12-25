// Sukoon UI v20 — recipe studio round-trip + travelling element tests.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/glass/sukoon_glass_tokens.dart';
import 'package:sukoon_ui/src/sukoon/v20/sukoon_recipe_studio_v20.dart';
import 'package:sukoon_ui/src/sukoon/v20/sukoon_traveling_v20.dart';

void main() {
  group('recipe code round-trip', () {
    test('model -> code -> parse -> model is equal (defaults)', () {
      const SukoonRecipeStudioModel model = SukoonRecipeStudioModel();
      final SukoonRecipeParseResult result = SukoonRecipeCodeParser.parse(
        model.generatedCode,
      );
      expect(result.isValid, isTrue, reason: '${result.errorsAr}');
      expect(result.model, model);
      expect(
        result.recognizedFields,
        containsAll(<String>[
          'title',
          'accent',
          'petalRadius',
          'glassBlur',
          'dark',
          'island',
        ]),
      );
    });

    test('round-trips edited values incl. fractional numbers', () {
      const SukoonRecipeStudioModel model = SukoonRecipeStudioModel(
        title: 'مساء الزيتون',
        accent: SukoonGlassColors.sage,
        petalRadius: 33.5,
        glassBlur: 12.25,
        dark: true,
        island: false,
      );
      final SukoonRecipeParseResult result = SukoonRecipeCodeParser.parse(
        SukoonRecipeCodeEmitter.emit(model),
      );
      expect(result.model, model);
    });

    test('round-trips titles needing escaping', () {
      const SukoonRecipeStudioModel model = SukoonRecipeStudioModel(
        title: "عنوان 'خاص' \$٥",
      );
      final SukoonRecipeParseResult result = SukoonRecipeCodeParser.parse(
        model.generatedCode,
      );
      expect(result.model?.title, model.title);
    });

    test('parser is tolerant: spacing, quotes, css hex, v19 spellings', () {
      final SukoonRecipeParseResult result = SukoonRecipeCodeParser.parse(
        'title: "ليلة هادئة", accent = \'#3E5C48\', radius:30, blur = 9,'
        ' themeMode: ThemeMode.dark, island: false',
      );
      expect(result.isValid, isTrue, reason: '${result.errorsAr}');
      expect(result.model?.title, 'ليلة هادئة');
      expect(result.model?.accent, SukoonGlassColors.sage);
      expect(result.model?.petalRadius, 30);
      expect(result.model?.glassBlur, 9);
      expect(result.model?.dark, isTrue);
      expect(result.model?.island, isFalse);
    });

    test('parser clamps out-of-range numbers instead of failing', () {
      final SukoonRecipeParseResult result = SukoonRecipeCodeParser.parse(
        'petalRadius = 999; glassBlur = -4;',
      );
      expect(result.model?.petalRadius, 48);
      expect(result.model?.glassBlur, 0);
    });

    test('garbage is rejected gracefully, never throws', () {
      for (final String garbage in <String>[
        '',
        'hello world !!!',
        'title = ; accent = banana; petalRadius = كتير; dark = يمكن;',
        '}}}} {{{{ ====',
      ]) {
        final SukoonRecipeParseResult result = SukoonRecipeCodeParser.parse(
          garbage,
        );
        expect(result.isValid, isFalse, reason: garbage);
        expect(result.errorsAr, isNotEmpty, reason: garbage);
      }
    });

    test('partial edits apply on top of the fallback model', () {
      const SukoonRecipeStudioModel fallback = SukoonRecipeStudioModel(
        title: 'الأصلي',
        petalRadius: 20,
      );
      final SukoonRecipeParseResult result = SukoonRecipeCodeParser.parse(
        'petalRadius = 40; dark = مش-قيمة;',
        fallback: fallback,
      );
      expect(result.model?.title, 'الأصلي');
      expect(result.model?.petalRadius, 40);
      expect(result.errorsAr, isNotEmpty);
    });

    test('model bridges to v18 recipe and v19 full code', () {
      const SukoonRecipeStudioModel model = SukoonRecipeStudioModel(
        title: 'وصفتي',
        dark: true,
      );
      final recipe = model.toCommunityRecipe();
      expect(recipe.name, 'وصفتي');
      expect(recipe.blocks, isNotEmpty);
      expect(model.fullFlutterCode, contains('SukoonApp'));
      expect(model.fullFlutterCode, contains('وصفتي'));
    });
  });

  group('recipe studio widget', () {
    Future<void> pumpStudio(
      WidgetTester tester, {
      ValueChanged<SukoonRecipeStudioModel>? onModelChanged,
      ValueChanged<String>? onCopyCode,
    }) async {
      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SukoonRecipeStudioV20(
              onModelChanged: onModelChanged,
              onCopyCode: onCopyCode,
            ),
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('pumps three panes with preview and code', (tester) async {
      await pumpStudio(tester);
      expect(find.text('التحكّم'), findsOneWidget);
      expect(find.text('معاينة حيّة'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('sukoon-studio-code')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('sukoon-studio-island')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('editing the title updates preview and code text', (
      tester,
    ) async {
      SukoonRecipeStudioModel? latest;
      await pumpStudio(tester, onModelChanged: (m) => latest = m);
      await tester.enterText(
        find.byKey(const ValueKey<String>('sukoon-studio-title')),
        'عنوان جديد',
      );
      await tester.pump();
      expect(latest?.title, 'عنوان جديد');
      final TextField codeField = tester.widget<TextField>(
        find.byKey(const ValueKey<String>('sukoon-studio-code')),
      );
      expect(codeField.controller!.text, contains("title = 'عنوان جديد'"));
      expect(find.text('عنوان جديد'), findsWidgets);
    });

    testWidgets('editing code flows back into the model', (tester) async {
      SukoonRecipeStudioModel? latest;
      await pumpStudio(tester, onModelChanged: (m) => latest = m);
      final TextField codeField = tester.widget<TextField>(
        find.byKey(const ValueKey<String>('sukoon-studio-code')),
      );
      final String edited = codeField.controller!.text.replaceAll(
        'petalRadius = 28',
        'petalRadius = 40',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('sukoon-studio-code')),
        edited,
      );
      await tester.pump();
      expect(latest?.petalRadius, 40);
    });

    testWidgets('garbage code shows a calm Arabic error, keeps model', (
      tester,
    ) async {
      await pumpStudio(tester);
      await tester.enterText(
        find.byKey(const ValueKey<String>('sukoon-studio-code')),
        'مش كود خالص',
      );
      await tester.pump();
      expect(find.textContaining('مش لاقي'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('copy button reports the code', (tester) async {
      String? copied;
      await pumpStudio(tester, onCopyCode: (String c) => copied = c);
      await tester.tap(
        find.byKey(const ValueKey<String>('sukoon-studio-copy')),
      );
      await tester.pump();
      expect(copied, contains('RecipeStudioTokens'));
    });
  });

  group('travelling controller', () {
    test('next/previous clamp at the ends, goTo/cycle/reset work', () {
      final SukoonTravelingControllerV20 c = SukoonTravelingControllerV20();
      expect(c.stage, SukoonTravelingStage.island);
      c.previous();
      expect(c.stage, SukoonTravelingStage.island);
      c.next();
      expect(c.stage, SukoonTravelingStage.card);
      expect(c.previousStage, SukoonTravelingStage.island);
      c.next();
      expect(c.stage, SukoonTravelingStage.page);
      c.next();
      expect(c.stage, SukoonTravelingStage.page);
      expect(c.canGoNext, isFalse);
      c.previous();
      expect(c.stage, SukoonTravelingStage.card);
      c.cycle();
      expect(c.stage, SukoonTravelingStage.page);
      c.cycle();
      expect(c.stage, SukoonTravelingStage.island);
      c.goTo(SukoonTravelingStage.page);
      expect(c.stage, SukoonTravelingStage.page);
      c.reset();
      expect(c.stage, SukoonTravelingStage.island);
      c.dispose();
    });

    test('geometry: island is black pill, page fills viewport', () {
      const Size viewport = Size(390, 700);
      final SukoonTravelingGeometryV20 island =
          SukoonTravelingGeometryV20.forStage(
            SukoonTravelingStage.island,
            viewport: viewport,
          );
      final SukoonTravelingGeometryV20 card =
          SukoonTravelingGeometryV20.forStage(
            SukoonTravelingStage.card,
            viewport: viewport,
          );
      final SukoonTravelingGeometryV20 page =
          SukoonTravelingGeometryV20.forStage(
            SukoonTravelingStage.page,
            viewport: viewport,
          );
      expect(island.tintColor, SukoonGlassColors.island);
      expect(island.blur, 0);
      expect(card.size.height, greaterThan(island.size.height));
      expect(card.blur, greaterThan(0));
      expect(page.size, viewport);
      expect(page.radius, 0);
      final SukoonTravelingGeometryV20 mid = SukoonTravelingGeometryV20.lerp(
        island,
        page,
        0.5,
      );
      expect(
        mid.size.width,
        inInclusiveRange(island.size.width, page.size.width),
      );
    });
  });

  group('travelling widgets', () {
    testWidgets('element pumps and travels island -> card -> page', (
      tester,
    ) async {
      final SukoonTravelingControllerV20 controller =
          SukoonTravelingControllerV20();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SukoonTravelingElementV20(
              controller: controller,
              progress: 0.42,
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('يُشغَّل الآن'), findsOneWidget);

      controller.next();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      expect(controller.stage, SukoonTravelingStage.card);
      expect(find.text('اضغط عشان تفتح الصفحة الكاملة'), findsOneWidget);

      controller.goTo(SukoonTravelingStage.page);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.textContaining('الصفحة الكاملة'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('reduced motion cuts instantly', (tester) async {
      final SukoonTravelingControllerV20 controller =
          SukoonTravelingControllerV20();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Scaffold(
              body: SukoonTravelingElementV20(controller: controller),
            ),
          ),
        ),
      );
      await tester.pump();
      controller.goTo(SukoonTravelingStage.page);
      await tester.pump();
      // No animation frames needed: page content is already there.
      expect(find.textContaining('الصفحة الكاملة'), findsOneWidget);
      expect(controller.isAnimating, isFalse);
    });

    testWidgets('scaffold pumps with Arabic controls and travels', (
      tester,
    ) async {
      final SukoonTravelingControllerV20 controller =
          SukoonTravelingControllerV20();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(home: SukoonTravelingScaffold(controller: controller)),
      );
      await tester.pump();
      expect(find.text('الجزيرة'), findsWidgets);
      expect(find.text('البطاقة'), findsOneWidget);
      expect(find.text('الصفحة'), findsOneWidget);

      await tester.tap(find.text('الصفحة'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      expect(controller.stage, SukoonTravelingStage.page);
      expect(tester.takeException(), isNull);
    });

    testWidgets('per-stage content builders are honoured', (tester) async {
      final SukoonTravelingControllerV20 controller =
          SukoonTravelingControllerV20();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SukoonTravelingElementV20(
              controller: controller,
              islandBuilder: (context, stage) => const Text('محتوى الجزيرة'),
              pageBuilder: (context, stage) => const Text('محتوى الصفحة'),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('محتوى الجزيرة'), findsOneWidget);
      controller.goTo(SukoonTravelingStage.page);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.text('محتوى الصفحة'), findsOneWidget);
    });
  });
}
