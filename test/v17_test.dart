// Sukoon UI v17 tests: photo wash, audio island logic, theme export,
// recipe gallery round-trip, flagship kits render + interact.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Widget _wrap(Widget child, {bool dark = false}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    home: Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: dark
            ? const Color(0xFF23281E)
            : const Color(0xFFF4F1E6),
        body: child,
      ),
    ),
  );
}

void main() {
  group('photo calm wash', () {
    test('saturated photo is calmed, never neon', () {
      final SukoonCalmWash wash = SukoonCalmWashExtractor.fromSamples(
        const <Color>[
          Color(0xFFFF0000),
          Color(0xFFFF2200),
          Color(0xFF00FF44),
          Color(0xFFEEEEEE),
        ],
      );
      for (final Color stop in wash.stops) {
        expect(
          HSLColor.fromColor(stop).saturation,
          lessThanOrEqualTo(SukoonCalmWashExtractor.maxSaturation + 0.01),
        );
        expect(HSLColor.fromColor(stop).lightness, greaterThan(0.7));
      }
      expect(wash.sourceHues, isNotEmpty);
    });

    test('dark wash stays deep with readable ink', () {
      final SukoonCalmWash wash = SukoonCalmWashExtractor.fromSamples(
        const <Color>[Color(0xFF3366FF), Color(0xFF2244AA)],
        dark: true,
      );
      expect(HSLColor.fromColor(wash.middle).lightness, lessThan(0.25));
      expect(
        SukoonCalmWashExtractor.contrastRatio(wash.ink, wash.middle),
        greaterThan(4.5),
      );
    });

    test('empty samples fall back to sage wash', () {
      final SukoonCalmWash wash = SukoonCalmWashExtractor.fromSamples(
        const <Color>[],
      );
      expect(wash.dark, isFalse);
      expect(wash.toJson()['top'], startsWith('#'));
    });

    testWidgets('photo backdrop renders child over wash', (tester) async {
      await tester.pumpWidget(
        _wrap(
          SukoonPhotoBackdrop(
            wash: SukoonCalmWashExtractor.fromSamples(
              const <Color>[Color(0xFF7A9B76)],
            ),
            child: const Center(child: Text('هدوء')),
          ),
        ),
      );
      expect(find.text('هدوء'), findsOneWidget);
    });
  });

  group('audio island', () {
    test('smoother attacks fast, releases slowly', () {
      final SukoonAudioLevelSmoother s = SukoonAudioLevelSmoother();
      final double up = s.add(1);
      expect(up, greaterThan(0.4));
      final double down = s.add(0);
      expect(down, greaterThan(up * 0.7));
      expect(s.add(5), lessThanOrEqualTo(1));
    });

    test('bar heights bounded and centre-led', () {
      final List<double> bars = sukoonIslandBarHeights(level: 1, phase: 0);
      expect(bars.length, 5);
      for (final double h in bars) {
        expect(h, inInclusiveRange(0.1, 1.0));
      }
      final List<double> quiet = sukoonIslandBarHeights(level: 0, phase: 0);
      expect(quiet.first, lessThan(bars.first));
    });

    testWidgets('island reacts to level stream and tap', (tester) async {
      final StreamController<double> levels = StreamController<double>();
      bool tapped = false;
      await tester.pumpWidget(
        _wrap(
          Center(
            child: SukoonIslandAudio(
              source: SukoonStreamLevelSource(levels.stream),
              title: 'ليالي هادئة',
              subtitle: 'قائمة سكون',
              expanded: true,
              onTap: () => tapped = true,
            ),
          ),
        ),
      );
      levels.add(0.9);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('ليالي هادئة'), findsOneWidget);
      await tester.tap(find.text('ليالي هادئة'));
      expect(tapped, isTrue);
      await levels.close();
    });
  });

  group('theme studio export', () {
    const SukoonThemeRecipe recipe = SukoonThemeRecipe(name: 'اختبار');

    test('every platform export carries the seed colour', () {
      for (final SukoonExportPlatform p in SukoonExportPlatform.values) {
        final String code = SukoonThemeExporter.export(recipe, p);
        expect(code, isNotEmpty, reason: p.label);
        if (p != SukoonExportPlatform.swift) {
          expect(code.toUpperCase(), contains('3E5C48'), reason: p.label);
        }
      }
    });

    test('JSON round-trips through the recipe', () {
      final SukoonThemeRecipe back = SukoonThemeRecipe.fromJson(
        recipe.toJson(),
      );
      expect(back.seed, recipe.seed);
      expect(back.blur, recipe.blur);
      expect(back.name, recipe.name);
    });

    testWidgets('studio renders preview and export code', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const SingleChildScrollView(
            padding: EdgeInsets.all(20),
            child: SukoonThemeStudioV17(),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('لون البذرة'), findsOneWidget);
      expect(find.textContaining('SukoonThemeRecipe'), findsOneWidget);
    });
  });

  group('recipe gallery', () {
    test('built-in recipes encode/decode round-trip', () {
      for (final SukoonShareableRecipe r
          in SukoonRecipeGalleryData.builtIn) {
        final SukoonShareableRecipe? back = SukoonShareableRecipe.tryDecode(
          r.encode(),
        );
        expect(back, isNotNull);
        expect(back!.id, r.id);
        expect(back.title, r.title);
        expect(back.theme.seed, r.theme.seed);
      }
    });

    test('malformed share text is rejected safely', () {
      expect(SukoonShareableRecipe.tryDecode('hello'), isNull);
      expect(SukoonShareableRecipe.tryDecode('{"sukoonRecipe": 3}'), isNull);
      expect(SukoonShareableRecipe.tryDecode(''), isNull);
    });

    testWidgets('gallery previews recipes', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const SingleChildScrollView(
            padding: EdgeInsets.all(20),
            child: SukoonRecipeGallery(
              recipes: <SukoonShareableRecipe>[
                SukoonShareableRecipe(
                  id: 'x',
                  title: 'وصفة اختبار',
                  subtitle: 'هادئة',
                  progress: 0.5,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('وصفة اختبار'), findsOneWidget);
      expect(find.text('شارك الوصفة'), findsOneWidget);
    });
  });

  group('flagship kits v2', () {
    testWidgets('banking hides balance', (tester) async {
      await tester.pumpWidget(_wrap(const SukoonBankingKitV17(), dark: true));
      await tester.pump();
      expect(find.textContaining('٤٨'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.visibility_rounded));
      await tester.pump();
      expect(find.text('••••••'), findsOneWidget);
    });

    testWidgets('sleep ritual toggles', (tester) async {
      await tester.pumpWidget(_wrap(const SukoonSleepKitV17(), dark: true));
      await tester.pump();
      expect(find.text('طقوس التهدئة'), findsOneWidget);
      await tester.tap(find.text('قراءة هادئة'));
      await tester.pump();
      expect(find.byIcon(Icons.check_circle_rounded), findsNWidgets(2));
    });

    testWidgets('learning quiz answers calmly', (tester) async {
      bool? correct;
      await tester.pumpWidget(
        _wrap(SukoonLearningKitV17(onQuizAnswer: (bool v) => correct = v)),
      );
      await tester.pump();
      await tester.ensureVisible(find.text('ضبابية مطفية وحافة شعرية'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ضبابية مطفية وحافة شعرية'));
      await tester.pump();
      expect(correct, isTrue);
    });

    testWidgets('wallet, health, social render', (tester) async {
      await tester.pumpWidget(_wrap(const SukoonWalletKitV17(), dark: true));
      await tester.pump();
      expect(find.text('أصولك بهدوء'), findsOneWidget);

      await tester.pumpWidget(_wrap(const SukoonHealthKitV17()));
      await tester.pump();
      expect(find.text('حلقات النشاط'), findsOneWidget);

      await tester.pumpWidget(
        _wrap(
          SukoonSocialKitV17(
            levelSource: SukoonStreamLevelSource(
              const Stream<double>.empty(),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('رسالة صوتية من ليلى'), findsOneWidget);
    });
  });

  group('refraction shader fallback', () {
    testWidgets('disabled shader uses frosted fallback', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const Center(
            child: SukoonRefractionGlass(
              enabled: false,
              child: Text('زجاج هادئ'),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('زجاج هادئ'), findsOneWidget);
      expect(find.byType(SukoonGlassRefraction), findsOneWidget);
    });
  });

  group('glass shared transition', () {
    testWidgets('shared element + route push works', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: Builder(
                builder: (BuildContext context) => Center(
                  child: GestureDetector(
                    onTap: () => SukoonGlassNavV17.push(
                      context,
                      const Scaffold(
                        body: Center(
                          child: SukoonGlassSharedV17(
                            tag: 'card',
                            child: Padding(
                              padding: EdgeInsets.all(20),
                              child: Text('التفاصيل'),
                            ),
                          ),
                        ),
                      ),
                    ),
                    child: const SukoonGlassSharedV17(
                      tag: 'card',
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Text('البطاقة'),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('البطاقة'));
      await tester.pumpAndSettle();
      expect(find.text('التفاصيل'), findsOneWidget);
    });
  });
}
