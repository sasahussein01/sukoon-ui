// Sukoon UI v6 part A tests: new presets, materials, gradients,
// specular border, icon containers, type scale and the seed icon set.
// New foundation files are imported directly until the coordinator
// exports them from sukoon_ui.dart.
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/foundation/sukoon_presets.dart';
import 'package:sukoon_ui/sukoon_ui.dart' hide SukoonPreset, SukoonPresetScheme;

Widget _wrap(Widget child, {bool dark = false, bool rtl = true}) {
  return MaterialApp(
    theme: SukoonTheme.light(preset: SukoonPreset.aurora),
    darkTheme: SukoonTheme.dark(preset: SukoonPreset.midnight),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    locale: rtl ? const Locale('ar') : const Locale('en'),
    supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('presets v6', () {
    test('nine presets with the three new identities', () {
      expect(SukoonPreset.values.length, 9);
      expect(SukoonPreset.aurora.label, 'Aurora');
      expect(SukoonPreset.aurora.arabicLabel, 'أورورا');
      expect(SukoonPreset.aurora.seed, const Color(0xFF0E7C86));
      expect(SukoonPreset.aurora.accent, const Color(0xFF7C5CD6));
      expect(SukoonPreset.pearl.label, 'Pearl');
      expect(SukoonPreset.pearl.arabicLabel, 'لؤلؤي');
      expect(SukoonPreset.pearl.seed, const Color(0xFF8A7B5C));
      expect(SukoonPreset.pearl.accent, const Color(0xFFC9A86A));
      expect(SukoonPreset.midnight.label, 'Midnight');
      expect(SukoonPreset.midnight.arabicLabel, 'منتصف الليل');
      expect(SukoonPreset.midnight.seed, const Color(0xFF1B3A6B));
      expect(SukoonPreset.midnight.accent, const Color(0xFFD9A441));
    });

    test('every preset scheme differs in light and dark', () {
      for (final Brightness brightness in Brightness.values) {
        final Set<Color> primaries = <Color>{
          for (final SukoonPreset preset in SukoonPreset.values)
            preset.colorScheme(brightness).primary,
        };
        final Set<Color> surfaces = <Color>{
          for (final SukoonPreset preset in SukoonPreset.values)
            preset.colorScheme(brightness).surface,
        };
        expect(primaries.length, SukoonPreset.values.length);
        expect(surfaces.length, greaterThan(1));
        for (final SukoonPreset preset in SukoonPreset.values) {
          expect(preset.colorScheme(brightness).brightness, brightness);
        }
      }
    });
  });

  group('gradients and shadows', () {
    test('all signature gradients are rich and scheme-aware', () {
      for (final Brightness brightness in Brightness.values) {
        final ColorScheme scheme = SukoonPreset.aurora.colorScheme(brightness);
        final List<LinearGradient> gradients = <LinearGradient>[
          SukoonGradients.mesh(scheme),
          SukoonGradients.dawn(scheme),
          SukoonGradients.oceanDepth(scheme),
          SukoonGradients.goldHour(scheme),
          SukoonGradients.aurora(scheme),
          SukoonGradients.midnight(scheme),
        ];
        for (final LinearGradient gradient in gradients) {
          expect(gradient.colors.length, greaterThanOrEqualTo(3));
          expect(gradient.colors.toSet().length, greaterThan(1));
          expect(gradient.stops, isNotNull);
          expect(gradient.stops!.length, gradient.colors.length);
        }
        for (final SukoonMaterial material in SukoonMaterial.values) {
          expect(
            SukoonGradients.forMaterial(material, scheme).colors,
            isNotEmpty,
          );
        }
      }
      // Aurora gradient actually shifts teal -> violet.
      final LinearGradient aurora = SukoonGradients.aurora(
        SukoonPreset.aurora.colorScheme(Brightness.light),
      );
      expect(aurora.colors.first, isNot(aurora.colors.last));
    });

    test('tinted shadows layer and scale with elevation', () {
      final List<BoxShadow> resting = SukoonShadows.tinted(
        const Color(0xFF0E7C86),
        elevation: 0.5,
      );
      final List<BoxShadow> lifted = SukoonShadows.tinted(
        const Color(0xFF0E7C86),
        elevation: 2,
      );
      expect(resting.length, 2);
      expect(lifted.first.blurRadius, greaterThan(resting.first.blurRadius));
      expect(resting.first.color.a, greaterThan(0));
      expect(resting.first.color.a, lessThan(0.5));
    });

    test('specular decoration exists for every material', () {
      final ColorScheme scheme = SukoonPreset.pearl.colorScheme(
        Brightness.light,
      );
      for (final SukoonMaterial material in SukoonMaterial.values) {
        final BoxDecoration decoration = SukoonSpecularBorder.decoration(
          scheme: scheme,
          material: material,
          radius: 28,
          textDirection: TextDirection.rtl,
        );
        expect(decoration.borderRadius, isNotNull);
        expect(decoration.boxShadow, isNotEmpty);
        expect(decoration.color != null || decoration.gradient != null, isTrue);
      }
      // Petal seed corner mirrors with direction.
      final BorderRadius rtl = SukoonSpecularBorder.petalRadius(
        28,
        TextDirection.rtl,
      );
      final BorderRadius ltr = SukoonSpecularBorder.petalRadius(
        28,
        TextDirection.ltr,
      );
      expect(rtl.bottomLeft.x, 28);
      expect(rtl.bottomRight.x, lessThan(28));
      expect(ltr.bottomRight.x, 28);
      expect(ltr.bottomLeft.x, lessThan(28));
    });
  });

  group('material card', () {
    testWidgets('renders all four materials, light RTL and dark', (
      WidgetTester tester,
    ) async {
      for (final bool dark in <bool>[false, true]) {
        await tester.pumpWidget(
          _wrap(
            Column(
              children: <Widget>[
                for (final SukoonMaterial material in SukoonMaterial.values)
                  SukoonMaterialCard(
                    material: material,
                    child: Text(material.arabicLabel),
                  ),
              ],
            ),
            dark: dark,
          ),
        );
        await tester.pump();
        expect(find.byType(SukoonMaterialCard), findsNWidgets(4));
        for (final SukoonMaterial material in SukoonMaterial.values) {
          expect(find.text(material.arabicLabel), findsOneWidget);
        }
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('tap fires and reduced motion still renders', (
      WidgetTester tester,
    ) async {
      int taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: SukoonTheme.light(),
          home: Builder(
            builder: (BuildContext context) {
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(disableAnimations: true),
                child: Scaffold(
                  body: SukoonMaterialCard(
                    material: SukoonMaterial.pearl,
                    semanticLabel: 'بطاقة لؤلؤية',
                    onTap: () => taps++,
                    child: const Text('اضغط'),
                  ),
                ),
              );
            },
          ),
        ),
      );
      await tester.tap(find.text('اضغط'));
      await tester.pump();
      expect(taps, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('icon container renders all variants', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          Row(
            children: <Widget>[
              for (final SukoonIconContainerVariant variant
                  in SukoonIconContainerVariant.values)
                SukoonIconContainer(
                  variant: variant,
                  child: const SukoonIcon(SukoonIconName.home),
                ),
            ],
          ),
        ),
      );
      expect(find.byType(SukoonIconContainer), findsNWidgets(3));
      expect(tester.takeException(), isNull);
    });
  });

  group('seed icons', () {
    test('icon set covers the v6 catalogue', () {
      expect(SukoonIconName.values.length, greaterThanOrEqualTo(40));
      for (final SukoonIconName name in SukoonIconName.values) {
        expect(name.label, isNotEmpty);
        expect(name.arabicLabel, isNotEmpty);
      }
    });

    testWidgets('every icon renders, outline and filled, RTL and LTR', (
      WidgetTester tester,
    ) async {
      for (final bool filled in <bool>[false, true]) {
        await tester.pumpWidget(
          _wrap(
            Wrap(
              children: <Widget>[
                for (final SukoonIconName name in SukoonIconName.values)
                  SukoonIcon(name, size: 28, filled: filled),
              ],
            ),
            rtl: !filled,
          ),
        );
        await tester.pump();
        expect(
          find.byType(SukoonIcon),
          findsNWidgets(SukoonIconName.values.length),
        );
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('helpers and semantics label work', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _wrap(
          Row(
            children: <Widget>[
              SukoonIcons.wallet(filled: true),
              SukoonIcon(
                SukoonIconName.heart,
                semanticLabel: SukoonIconName.heart.arabicLabel,
              ),
            ],
          ),
        ),
      );
      expect(find.byType(SukoonIcon), findsNWidgets(2));
      expect(find.bySemanticsLabel('صحة'), findsOneWidget);
      handle.dispose();
    });
  });

  group('type scale', () {
    test('tabular figures and display tracking', () {
      const TextStyle base = TextStyle(fontSize: 32);
      final TextStyle tabular = base.tabular;
      expect(
        tabular.fontFeatures,
        contains(const FontFeature.tabularFigures()),
      );
      expect(SukoonTypeScale.numeric(base).fontFeatures, tabular.fontFeatures);
      expect(
        SukoonTypeScale.display(base).letterSpacing,
        SukoonTypeScale.displayTracking,
      );
      expect(base.displayTracked.letterSpacing, lessThan(0));
      final TextTheme scaled = SukoonTypeScale.apply(
        const TextTheme(
          displayLarge: TextStyle(fontSize: 57),
          labelSmall: TextStyle(fontSize: 11),
        ),
      );
      expect(scaled.displayLarge!.letterSpacing, lessThan(0));
      expect(scaled.labelSmall!.letterSpacing, greaterThan(0));
    });
  });
}
