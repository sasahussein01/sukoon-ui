// Sukoon UI v19 (child C) tests: recipe code generation (Flutter
// Dart + web React TSX/CSS from the v18 recipe model) and the
// phone/tablet/web platform preview.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v18/sukoon_photo_theme_v18.dart';
import 'package:sukoon_ui/src/sukoon/v18/sukoon_recipe_studio_v18.dart';
import 'package:sukoon_ui/src/sukoon/v19/sukoon_recipe_codegen_v19.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    home: Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
}

/// Every block type, both chart variants, two navs, two islands.
SukoonCommunityRecipe _fullRecipe() {
  SukoonRecipeBlock b(
    String id,
    SukoonRecipeBlockType type,
    String label, {
    String? variant,
    double value = 0.62,
  }) {
    return SukoonRecipeBlock(
      id: id,
      type: type,
      props: <String, Object?>{
        'label': label,
        'variant': variant ?? type.variants.first,
        'radius': 26,
        'tint': 0.4,
        'value': value,
      },
    );
  }

  return SukoonCommunityRecipe(
    name: 'وصفة كاملة',
    author: 'مجتمع سكون',
    tags: const <String>['اختبار'],
    version: '1.0.0',
    blocks: <SukoonRecipeBlock>[
      b('hero', SukoonRecipeBlockType.hero, 'صباح هادئ'),
      b('island', SukoonRecipeBlockType.island, 'أغنية الصباح'),
      b(
        'island2',
        SukoonRecipeBlockType.island,
        'طلبك قرب',
        variant: 'delivery',
        value: 0.8,
      ),
      b('card', SukoonRecipeBlockType.card, 'رصيد الهدوء'),
      b('toggle', SukoonRecipeBlockType.toggle, 'الوضع الليلي', value: 1),
      b('slider', SukoonRecipeBlockType.slider, 'إضاءة الشاشة', value: 0.5),
      b('list', SukoonRecipeBlockType.list, 'مهام اليوم', variant: 'checks'),
      b('chart', SukoonRecipeBlockType.chart, 'نشاط الأسبوع'),
      b(
        'chart2',
        SukoonRecipeBlockType.chart,
        'تركيز الأسبوع',
        variant: 'line',
      ),
      b('button', SukoonRecipeBlockType.button, 'ابدأ بهدوء'),
      b('nav', SukoonRecipeBlockType.nav, 'الرئيسية'),
      b('nav2', SukoonRecipeBlockType.nav, 'المزيد', variant: 'rail'),
    ],
  );
}

bool _balanced(String code) {
  int braces = 0;
  int parens = 0;
  int brackets = 0;
  for (final int unit in code.codeUnits) {
    switch (unit) {
      case 0x7B: // {
        braces++;
      case 0x7D: // }
        braces--;
      case 0x28: // (
        parens++;
      case 0x29: // )
        parens--;
      case 0x5B: // [
        brackets++;
      case 0x5D: // ]
        brackets--;
    }
    if (braces < 0 || parens < 0 || brackets < 0) return false;
  }
  return braces == 0 && parens == 0 && brackets == 0;
}

void main() {
  group('flutter codegen', () {
    test('built-in recipe generates a complete runnable app', () {
      final String dart = SukoonRecipeCodeGenerator.generateFlutter(
        SukoonCommunityRecipes.builtIn.first,
      );
      expect(dart, contains("import 'package:sukoon_ui/sukoon_ui.dart';"));
      expect(dart, isNot(contains('package:flutter/material.dart')));
      expect(dart, contains('void main() => runApp(const RecipeApp());'));
      expect(dart, contains('SukoonApp('));
      expect(dart, contains("locale: const Locale('ar')"));
      expect(dart, contains('island: true'));
      expect(dart, contains('abstract final class RecipeAppTokens'));
      expect(dart, contains('SukoonGlassTokens('));
      expect(dart, contains('SukoonIslandV5Data('));
      expect(dart, contains('SukoonCalmBackdropV16('));
      expect(dart, contains('صباح الإسكندرية'));
      expect(dart, contains('ابدأ المشوار'));
      expect(_balanced(dart), isTrue);
    });

    test('every block maps to a real Sukoon widget with wired state', () {
      final String dart = SukoonRecipeCodeGenerator.generateFlutter(
        _fullRecipe(),
      );
      for (final String widget in <String>[
        'SukoonGlassButton(',
        'SukoonGlassToggle(',
        'SukoonGlassSlider(',
        'SukoonGlassCard(',
        'SukoonGlassListTile(',
        'SukoonGlassDock(',
        'SukoonIslandV5(',
        'SukoonBarChart(',
        'SukoonLineChart(',
        'bottomNavigationBar:',
        'child: SukoonGlassDock(',
        'bool _toggle4 = true;',
        'double _slider5 = 0.5;',
        'int _navIndex = 0;',
        'setState(() => _toggle4 = v)',
        'setState(() => _slider5 = v)',
        'setState(() => _navIndex = i)',
        'SukoonIslandV5Kind.music',
        'SukoonIslandV5Kind.navigation',
      ]) {
        expect(dart, contains(widget), reason: widget);
      }
      expect(_balanced(dart), isTrue);
    });

    test('photo theme + dark options bake tokens into the output', () {
      final SukoonPhotoThemePreset photo =
          SukoonPhotoThemeSamples.oliveCoast.preset;
      final String dart = SukoonRecipeCodeGenerator.generateFlutter(
        _fullRecipe(),
        options: SukoonRecipeCodegenOptions(dark: true, photoTheme: photo),
      );
      expect(dart, contains('seedColor: RecipeAppTokens.primary'));
      expect(dart, contains('themeMode: ThemeMode.dark'));
      expect(dart, contains('SukoonCalmBackdropPresetV16.oliveNight'));
      expect(dart, contains('dark: true'));
      expect(dart, isNot(contains('preset: SukoonPreset')));
    });

    test('hostile labels are escaped, class names sanitised', () {
      final SukoonCommunityRecipe recipe = SukoonCommunityRecipe(
        name: "x'; evil(); //",
        author: 'a\nb',
        blocks: <SukoonRecipeBlock>[
          SukoonRecipeBlock(
            id: 'b1',
            type: SukoonRecipeBlockType.button,
            props: const <String, Object?>{
              'label': r"it's $100 \o/",
              'variant': 'filled',
            },
          ),
        ],
      );
      final String dart = SukoonRecipeCodeGenerator.generateFlutter(
        recipe,
        options: const SukoonRecipeCodegenOptions(className: '9 bad-name'),
      );
      expect(dart, contains(r"'it\'s \$100 \\o/'"));
      expect(dart, contains('class RecipeApp extends StatelessWidget'));
      expect(dart, isNot(contains('\nb')));
      expect(_balanced(dart), isTrue);
    });

    test('empty recipe and blocks adapter still generate', () {
      final SukoonGeneratedRecipeCode code =
          SukoonRecipeCodeGenerator.generateFromBlocks(
            const <SukoonRecipeBlock>[],
          );
      expect(code.flutterDart, contains('وصفة فاضية'));
      expect(code.reactTsx, contains('وصفة فاضية'));
      expect(_balanced(code.flutterDart), isTrue);
    });

    test('generation is deterministic', () {
      final SukoonCommunityRecipe recipe = _fullRecipe();
      expect(
        SukoonRecipeCodeGenerator.generateFlutter(recipe),
        SukoonRecipeCodeGenerator.generateFlutter(recipe),
      );
      expect(
        SukoonRecipeCodeGenerator.generateWeb(recipe).tsx,
        SukoonRecipeCodeGenerator.generateWeb(recipe).tsx,
      );
    });
  });

  group('web codegen', () {
    test('TSX uses real @sukoon/ui-web components, RTL, wired state', () {
      final SukoonGeneratedWebCode web = SukoonRecipeCodeGenerator.generateWeb(
        _fullRecipe(),
      );
      for (final String snippet in <String>[
        "from '@sukoon/ui-web'",
        "import '@sukoon/ui-web/css';",
        "import './recipe.css';",
        'dir="rtl"',
        'lang="ar"',
        '<SukoonGlassBackdrop fixed wash="sage" />',
        '<SukoonGlassButton variant="primary" block',
        '<SukoonGlassToggle checked={toggle4}',
        '<SukoonGlassSlider',
        '<SukoonIslandMulti',
        '<SukoonGlassDock',
        'fixed',
        '<SukoonGlassListTile',
        'sk-recipe__bars',
        'sk-recipe__line',
        "const [nav, setNav] = useState('home');",
      ]) {
        expect(web.tsx, contains(snippet), reason: snippet);
      }
      expect(_balanced(web.tsx), isTrue);
    });

    test('CSS carries recipe tokens, petal radius, reduced motion', () {
      final SukoonGeneratedWebCode web = SukoonRecipeCodeGenerator.generateWeb(
        _fullRecipe(),
        options: const SukoonRecipeCodegenOptions(dark: true),
      );
      for (final String snippet in <String>[
        '--sk-recipe-seed:',
        '--sk-recipe-primary:',
        '--sk-recipe-accent:',
        '--sk-recipe-island: #0B0C0B;',
        '--sk-recipe-petal:',
        '.sk-recipe__column',
        'prefers-reduced-motion',
      ]) {
        expect(web.css, contains(snippet), reason: snippet);
      }
      expect(web.tsx, contains('wash="onyx-olive"'));
      expect(web.tsx, contains('sk-recipe--dark'));
      expect(_balanced(web.css), isTrue);
    });

    test('unused imports are not emitted', () {
      final SukoonGeneratedWebCode web = SukoonRecipeCodeGenerator.generateWeb(
        SukoonCommunityRecipe(
          name: 'زر بس',
          author: 'سكون',
          blocks: <SukoonRecipeBlock>[
            SukoonRecipeBlock.fresh(SukoonRecipeBlockType.button, id: 'b'),
          ],
        ),
      );
      expect(web.tsx, contains('SukoonGlassButton'));
      expect(web.tsx, isNot(contains('SukoonGlassDock')));
      expect(web.tsx, isNot(contains('useState')));
    });
  });

  group('platform preview', () {
    testWidgets('chips switch phone/tablet/web frames', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(900, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final List<SukoonRecipePreviewPlatform> picked =
          <SukoonRecipePreviewPlatform>[];
      await tester.pumpWidget(
        _wrap(
          SukoonRecipePlatformPreview(
            recipe: SukoonCommunityRecipes.builtIn.first,
            onPlatformChanged: picked.add,
          ),
        ),
      );
      expect(find.text('هاتف'), findsOneWidget);
      expect(find.text('تابلت'), findsOneWidget);
      expect(find.text('ويب'), findsOneWidget);
      expect(find.text('صباح الكورنيش'), findsOneWidget);
      expect(find.text('sukoon.app/recipe'), findsNothing);

      await tester.tap(find.text('ويب'));
      await tester.pumpAndSettle();
      expect(picked, <SukoonRecipePreviewPlatform>[
        SukoonRecipePreviewPlatform.web,
      ]);
      expect(find.text('sukoon.app/recipe'), findsOneWidget);

      await tester.tap(find.text('تابلت'));
      await tester.pumpAndSettle();
      expect(picked.last, SukoonRecipePreviewPlatform.tablet);
      expect(find.text('sukoon.app/recipe'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('dark preview renders every block type', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(700, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _wrap(SukoonRecipePlatformPreview(recipe: _fullRecipe(), dark: true)),
      );
      await tester.pumpAndSettle();
      expect(find.text('وصفة كاملة'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
