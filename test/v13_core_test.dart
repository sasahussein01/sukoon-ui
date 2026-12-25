// Sukoon UI v13 core tests: Lottie registry/assets, harmony math,
// scroll physics presets, page transitions, smooth helpers, studio v2.
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart' show LottieComposition;
import 'package:sukoon_ui/sukoon_ui.dart';

Widget _wrap(Widget child, {bool rtl = true, Key? key}) {
  return MaterialApp(
    key: key,
    theme: SukoonTheme.light(),
    locale: Locale(rtl ? 'ar' : 'en'),
    supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Lottie registry', () {
    test('has 12 unique animations with ar/en names and categories', () {
      expect(SukoonLottieGallery.all.length, 12);
      expect(SukoonLottieGallery.ids.toSet().length, 12);
      for (final SukoonLottieInfo info in SukoonLottieGallery.all) {
        expect(info.nameAr, isNotEmpty);
        expect(info.nameEn, isNotEmpty);
        expect(info.assetPath, 'assets/lottie/${info.id}.json');
        expect(info.frames, greaterThan(0));
        expect(SukoonLottieGallery.byId(info.id), info);
      }
      expect(SukoonLottieGallery.byId('nope'), isNull);
      expect(
        SukoonLottieGallery.byCategory(SukoonLottieCategory.feedback).length,
        3,
      );
      // The seven v13 additions are registered.
      for (final String id in <String>[
        'error_shake',
        'loading_dots',
        'confetti_burst',
        'seed_growth',
        'island_pulse',
        'check_draw',
        'bell_ring',
      ]) {
        expect(SukoonLottieGallery.byId(id), isNotNull, reason: id);
      }
    });

    test(
      'every registered asset exists, parses as JSON and as Lottie',
      () async {
        for (final SukoonLottieInfo info in SukoonLottieGallery.all) {
          final ByteData data = await rootBundle.load(info.assetPath);
          final Uint8List bytes = data.buffer.asUint8List();
          final Map<String, dynamic> json =
              jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
          for (final String key in <String>[
            'v',
            'fr',
            'ip',
            'op',
            'w',
            'h',
            'layers',
          ]) {
            expect(json.containsKey(key), isTrue, reason: '${info.id}.$key');
          }
          expect(json['op'], info.frames, reason: info.id);
          final LottieComposition composition =
              await LottieComposition.fromBytes(bytes);
          expect(
            composition.duration.inMilliseconds,
            greaterThan(0),
            reason: info.id,
          );
          expect(
            composition.endFrame,
            closeTo(info.frames, 0.1),
            reason: info.id,
          );
        }
      },
    );

    test('segment + settings math and code generation', () {
      const SukoonLottieSegment seg = SukoonLottieSegment(0.25, 0.75);
      expect(seg.length, 0.5);
      const SukoonLottieSettings settings = SukoonLottieSettings(
        speed: 1.5,
        repeat: true,
        segment: seg,
        tint: SukoonColors.lightSeed,
      );
      final String code = settings.toCode('confetti_burst');
      expect(code, contains("SukoonLottie.bundled('confetti_burst'"));
      expect(code, contains('speed: 1.50'));
      expect(code, contains('repeat: true'));
      expect(code, contains('SukoonLottieSegment(0.25, 0.75)'));
      expect(settings.copyWith(clearTint: true).tint, isNull);
    });
  });

  group('Lottie widget', () {
    testWidgets('bundled animation builds and plays', (tester) async {
      await tester.pumpWidget(
        _wrap(SukoonLottie.bundled('check_draw', size: 120)),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(SukoonLottie), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('memory source + tint + segment + reverse builds', (
      tester,
    ) async {
      final ByteData data = await rootBundle.load(
        'assets/lottie/loading_dots.json',
      );
      await tester.pumpWidget(
        _wrap(
          SukoonLottie.memory(
            data.buffer.asUint8List(),
            size: 96,
            repeat: true,
            reverse: true,
            speed: 2,
            segment: const SukoonLottieSegment(0.2, 0.8),
            tint: SukoonColors.lightPrimary,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
    });

    testWidgets('controls editor + gallery grid build in RTL', (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _wrap(
          const Column(
            children: <Widget>[
              SukoonLottieControls(initialId: 'confetti_burst'),
              SukoonLottieGalleryGrid(animate: false),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(SukoonLottieControls), findsOneWidget);
      expect(find.text('انفجار الاحتفال'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  });

  group('harmony math', () {
    test('complementary rotates hue by 180 degrees', () {
      const Color seed = Color(0xFFFF0000); // hue 0
      final SukoonHarmony h = SukoonColorHarmony.generate(
        seed,
        SukoonHarmonyKind.complementary,
      );
      expect(h.colors.length, 2);
      expect(HSLColor.fromColor(h.colors[1]).hue, closeTo(180, 1));
    });

    test('triadic gives 0/120/240 and analogous brackets the seed', () {
      const Color seed = Color(0xFF0B6552);
      final double seedHue = HSLColor.fromColor(seed).hue;
      final SukoonHarmony tri = SukoonColorHarmony.generate(
        seed,
        SukoonHarmonyKind.triadic,
      );
      expect(tri.colors.length, 3);
      expect(
        HSLColor.fromColor(tri.colors[1]).hue,
        closeTo((seedHue + 120) % 360, 1),
      );
      expect(
        HSLColor.fromColor(tri.colors[2]).hue,
        closeTo((seedHue + 240) % 360, 1),
      );
      final SukoonHarmony ana = SukoonColorHarmony.generate(
        seed,
        SukoonHarmonyKind.analogous,
      );
      expect(HSLColor.fromColor(ana.colors[1]).hue, closeTo(seedHue, 1));
      final SukoonHarmony mono = SukoonColorHarmony.generate(
        seed,
        SukoonHarmonyKind.monochromatic,
      );
      expect(mono.colors.length, 4);
      expect(
        HSLColor.fromColor(mono.colors.first).lightness,
        greaterThan(HSLColor.fromColor(mono.colors.last).lightness),
      );
      expect(tri.hexes.first, '#0B6552');
      expect(tri.toCode(), contains('Color(0xFF0B6552)'));
    });
  });

  group('smooth system', () {
    test('physics presets are distinct and applyTo keeps type', () {
      expect(
        SukoonScrollPreset.bounce.physics,
        isA<SukoonBounceScrollPhysics>(),
      );
      expect(SukoonScrollPreset.calm.physics, isA<SukoonCalmScrollPhysics>());
      expect(SukoonScrollPreset.paging.physics, isA<PageScrollPhysics>());
      final ScrollPhysics applied = const SukoonBounceScrollPhysics().applyTo(
        null,
      );
      expect(applied, isA<SukoonBounceScrollPhysics>());
      expect(
        const SukoonCalmScrollPhysics().decelerationRate,
        ScrollDecelerationRate.normal,
      );
      expect(
        const SukoonBounceScrollPhysics().decelerationRate,
        ScrollDecelerationRate.fast,
      );
    });

    test('image cache presets are ordered and tuning applies', () {
      expect(
        SukoonImageCachePreset.calm.maximumSize,
        lessThan(SukoonImageCachePreset.balanced.maximumSize),
      );
      expect(
        SukoonImageCachePreset.balanced.maximumSizeBytes,
        lessThan(SukoonImageCachePreset.gallery.maximumSizeBytes),
      );
      final ({int size, int bytes}) previous = SukoonSmooth.tuneImageCache(
        SukoonImageCachePreset.calm,
      );
      expect(PaintingBinding.instance.imageCache.maximumSize, 100);
      PaintingBinding.instance.imageCache.maximumSize = previous.size;
      PaintingBinding.instance.imageCache.maximumSizeBytes = previous.bytes;
    });

    test('cache extent presets grow', () {
      expect(
        SukoonCacheExtentPreset.tight.pixels,
        lessThan(SukoonCacheExtentPreset.balanced.pixels),
      );
      expect(
        SukoonCacheExtentPreset.balanced.pixels,
        lessThan(SukoonCacheExtentPreset.generous.pixels),
      );
    });

    testWidgets('page transitions build for every kind (RTL + LTR)', (
      tester,
    ) async {
      for (final bool rtl in <bool>[true, false]) {
        for (final SukoonPageTransition kind in SukoonPageTransition.values) {
          await tester.pumpWidget(
            _wrap(
              Builder(
                builder: (BuildContext context) => TextButton(
                  onPressed: () => Navigator.of(context).push(
                    SukoonPageTransitions.route<void>(
                      kind: kind,
                      builder: (_) => const Scaffold(body: Text('صفحة')),
                    ),
                  ),
                  child: const Text('افتح'),
                ),
              ),
              rtl: rtl,
              key: ValueKey<String>('$rtl-${kind.name}'),
            ),
          );
          await tester.tap(find.text('افتح'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 200));
          await tester.pumpAndSettle();
          expect(find.text('صفحة'), findsOneWidget, reason: '$kind rtl=$rtl');
          expect(tester.takeException(), isNull);
        }
      }
      expect(
        SukoonPageTransitions.theme().builders.length,
        TargetPlatform.values.length,
      );
    });

    testWidgets('skeleton morph, deferred, virtual list, jank overlay', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          Column(
            children: <Widget>[
              const SukoonSkeletonMorph(
                loading: true,
                skeleton: SizedBox(height: 40, child: Text('هيكل')),
                child: Text('محتوى'),
              ),
              SukoonDeferred(
                loader: () async => const Text('مؤجّل'),
                placeholder: const Text('انتظر'),
              ),
              SizedBox(
                height: 200,
                child: SukoonVirtualList(
                  itemCount: 50,
                  itemBuilder: (_, int i) => Text('عنصر $i'),
                ),
              ),
            ],
          ),
        ),
      );
      expect(find.text('هيكل'), findsOneWidget);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('مؤجّل'), findsOneWidget);
      expect(find.text('عنصر 0'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          theme: SukoonTheme.light(),
          home: const SukoonJankOverlay(child: Scaffold(body: Text('تطبيق'))),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('تطبيق'), findsOneWidget);
      expect(find.textContaining('fps'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('studio v2 models', () {
    test('gradient, shadow, shape specs produce code + values', () {
      const SukoonGradientSpec gradient = SukoonGradientSpec(
        colors: <Color>[Color(0xFF0B6552), Color(0xFFB57E24)],
        angleDegrees: 90,
      );
      expect(gradient.toGradient().colors.length, 2);
      expect(gradient.toGradient().end, const Alignment(0, 1));
      expect(gradient.toCode(), contains('angleDegrees: 90'));

      const SukoonShadowSpec shadow = SukoonShadowSpec();
      expect(shadow.toBoxShadows().length, 2);
      expect(shadow.toCode(), contains('SukoonShadowSpec'));

      const SukoonShapeSpec shape = SukoonShapeSpec();
      expect(shape.borderRadius.bottomStart.x, SukoonRadius.xs);
      expect(shape.borderRadius.topStart.x, SukoonRadius.lg);
      expect(
        const SukoonShapeSpec(petal: false).borderRadius.bottomStart.x,
        SukoonRadius.lg,
      );
    });

    test('spacing rhythm validator accepts Sukoon scale, flags junk', () {
      final SukoonSpacingReport good = SukoonSpacingRhythm.validate(
        SukoonSpacingRhythm.scale,
      );
      expect(good.isValid, isTrue);
      expect(good.score, 1);
      final SukoonSpacingReport bad = SukoonSpacingRhythm.validate(<double>[
        4,
        7,
        7,
        100,
      ]);
      expect(bad.isValid, isFalse);
      expect(bad.issues, isNotEmpty);
      expect(bad.score, lessThan(1));
      expect(SukoonSpacingRhythm.snap(13), 12);
      expect(SukoonSpacingRhythm.snap(15), 16);
    });

    testWidgets('studio v2 widgets build', (tester) async {
      tester.view.physicalSize = const Size(1200, 3200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_wrap(const SukoonStudioV2()));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(SukoonHarmonyStudio), findsOneWidget);
      expect(find.byType(SukoonGradientStudio), findsOneWidget);
      expect(find.byType(SukoonShadowStudio), findsOneWidget);
      expect(find.byType(SukoonShapeStudio), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
