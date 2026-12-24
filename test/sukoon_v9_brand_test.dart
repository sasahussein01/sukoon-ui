// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon v9 tests: brand / language icons, connect button, language
// chip extension mapping, and the brand gallery.

import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Widget _wrap(Widget child, {Locale locale = const Locale('ar')}) {
  return MaterialApp(
    theme: SukoonTheme.light(),
    darkTheme: SukoonTheme.dark(),
    locale: locale,
    supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  group('brand metadata & extension mapping (pure Dart)', () {
    test('every brand has names and colors', () {
      expect(SukoonBrand.values.length, 44);
      for (final SukoonBrand brand in SukoonBrand.values) {
        expect(brand.label, isNotEmpty);
        expect(brand.arabicLabel, isNotEmpty);
      }
      expect(SukoonBrand.gmail.label, 'Gmail');
      expect(SukoonBrand.python.isLanguage, isTrue);
      expect(SukoonBrand.gmail.isLanguage, isFalse);
    });

    test('forExtension resolves languages, tolerates dot/case', () {
      expect(SukoonBrand.forExtension('py'), SukoonBrand.python);
      expect(SukoonBrand.forExtension('.HTML'), SukoonBrand.html5);
      expect(SukoonBrand.forExtension('css'), SukoonBrand.css3);
      expect(SukoonBrand.forExtension('js'), SukoonBrand.javascript);
      expect(SukoonBrand.forExtension('ts'), SukoonBrand.typescript);
      expect(SukoonBrand.forExtension('java'), SukoonBrand.java);
      expect(SukoonBrand.forExtension('kt'), SukoonBrand.kotlin);
      expect(SukoonBrand.forExtension('swift'), SukoonBrand.swift);
      expect(SukoonBrand.forExtension('dart'), SukoonBrand.dart);
      expect(SukoonBrand.forExtension('php'), SukoonBrand.php);
      expect(SukoonBrand.forExtension('rb'), SukoonBrand.ruby);
      expect(SukoonBrand.forExtension('go'), SukoonBrand.go);
      expect(SukoonBrand.forExtension('rs'), SukoonBrand.rust);
      expect(SukoonBrand.forExtension('cpp'), SukoonBrand.cpp);
      expect(SukoonBrand.forExtension('cs'), SukoonBrand.csharp);
      expect(SukoonBrand.forExtension('json'), isNull);
      expect(SukoonBrand.forExtension('md'), isNull);
      expect(SukoonBrand.forExtension('xyz'), isNull);
    });

    test('forFileName resolves paths and special files', () {
      expect(SukoonBrand.forFileName('lib/main.dart'), SukoonBrand.dart);
      expect(SukoonBrand.forFileName('src/index.html'), SukoonBrand.html5);
      expect(SukoonBrand.forFileName('Dockerfile'), SukoonBrand.docker);
      expect(SukoonBrand.forFileName('pubspec.yaml'), SukoonBrand.flutter);
      expect(SukoonBrand.forFileName('README.md'), isNull);
      expect(SukoonBrand.forFileName('noextension'), isNull);
    });

    test('language info covers json/md and unknowns', () {
      final SukoonLanguageInfo json = SukoonLanguageInfo.resolve(
        fileName: 'data.json',
      );
      expect(json.name, 'JSON');
      expect(json.brand, isNull);
      final SukoonLanguageInfo md = SukoonLanguageInfo.resolve(
        fileName: 'README.md',
      );
      expect(md.name, 'Markdown');
      final SukoonLanguageInfo py = SukoonLanguageInfo.resolve(
        extension: '.py',
      );
      expect(py.name, 'Python');
      expect(py.brand, SukoonBrand.python);
      expect(SukoonLanguageInfo.resolve(fileName: 'a.zzz').name, 'ZZZ');
    });
  });

  group('brand icons render', () {
    testWidgets('all brands in all variants build without error', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          Wrap(
            children: <Widget>[
              for (final SukoonBrand brand in SukoonBrand.values)
                for (final SukoonBrandVariant variant
                    in SukoonBrandVariant.values)
                  SukoonBrandIcon(brand, size: 40, variant: variant),
            ],
          ),
        ),
      );
      expect(
        find.byType(SukoonBrandIcon),
        findsNWidgets(SukoonBrand.values.length * 3),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('connect button', () {
    testWidgets('Arabic default label shows logo and fires onPressed', (
      WidgetTester tester,
    ) async {
      int taps = 0;
      await tester.pumpWidget(
        _wrap(
          SukoonConnectButton(
            brand: SukoonBrand.gmail,
            onPressed: () => taps++,
          ),
        ),
      );
      expect(find.text('ربط حساب Gmail'), findsOneWidget);
      expect(find.byType(SukoonBrandIcon), findsOneWidget);
      await tester.tap(find.byType(SukoonConnectButton));
      await tester.pump(const Duration(milliseconds: 200));
      expect(taps, 1);
    });

    testWidgets('English default label, filled style, custom label', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          Column(
            children: <Widget>[
              SukoonConnectButton(brand: SukoonBrand.google, onPressed: () {}),
              SukoonConnectButton(
                brand: SukoonBrand.github,
                label: 'Sign in with GitHub',
                style: SukoonConnectButtonStyle.filled,
                onPressed: () {},
              ),
            ],
          ),
          locale: const Locale('en'),
        ),
      );
      expect(find.text('Continue with Google'), findsOneWidget);
      expect(find.text('Sign in with GitHub'), findsOneWidget);
      expect(find.byType(SukoonBrandIcon), findsNWidgets(2));
    });

    testWidgets('loading blocks taps and disabled state builds', (
      WidgetTester tester,
    ) async {
      int taps = 0;
      await tester.pumpWidget(
        _wrap(
          Column(
            children: <Widget>[
              SukoonConnectButton(
                brand: SukoonBrand.whatsapp,
                loading: true,
                onPressed: () => taps++,
              ),
              const SukoonConnectButton(
                brand: SukoonBrand.telegram,
                onPressed: null,
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.byType(SukoonConnectButton).first);
      await tester.pump(const Duration(milliseconds: 300));
      expect(taps, 0);
      expect(tester.takeException(), isNull);
    });
  });

  group('language chip & gallery', () {
    testWidgets('chip resolves file names to icon + language name', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const Wrap(
            children: <Widget>[
              SukoonLanguageChip.forFile('main.py'),
              SukoonLanguageChip.forFile('index.html'),
              SukoonLanguageChip.forExtension('.ts'),
              SukoonLanguageChip.forFile('data.json'),
            ],
          ),
          locale: const Locale('en'),
        ),
      );
      expect(find.text('Python'), findsOneWidget);
      expect(find.text('HTML5'), findsOneWidget);
      expect(find.text('TypeScript'), findsOneWidget);
      expect(find.text('JSON'), findsOneWidget);
      // Three brand glyphs; JSON falls back to the generic doc glyph.
      expect(find.byType(SukoonBrandIcon), findsNWidgets(3));
    });

    testWidgets('gallery builds all brands and reports taps', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1170, 4000);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      SukoonBrand? tapped;
      await tester.pumpWidget(
        _wrap(
          SukoonBrandGallery(
            crossAxisCount: 5,
            onTap: (SukoonBrand brand) => tapped = brand,
          ),
        ),
      );
      expect(
        find.byType(SukoonBrandIcon),
        findsNWidgets(SukoonBrand.values.length),
      );
      expect(find.text('Gmail'), findsOneWidget);
      expect(find.text('Python'), findsOneWidget);
      await tester.tap(find.text('Gmail'));
      expect(tapped, SukoonBrand.gmail);
      expect(tester.takeException(), isNull);
    });
  });
}
