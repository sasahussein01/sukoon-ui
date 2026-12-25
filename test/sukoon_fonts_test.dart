// Sukoon Fonts tests — registry integrity (pubspec ↔ registry ↔ files on
// disk), pairings, theme application, export snippets, and the picker
// widget (render / search / category / selection / iPhone entry).

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

void main() {
  group('SukoonFonts registry integrity', () {
    test('20 bundled families, unique ids and families', () {
      expect(SukoonFonts.all.length, 20);
      expect(
        SukoonFonts.all.map((SukoonFontInfo f) => f.id).toSet().length,
        20,
      );
      expect(
        SukoonFonts.all.map((SukoonFontInfo f) => f.family).toSet().length,
        20,
      );
    });

    test('every registry family is registered in pubspec.yaml', () {
      final String pubspec = File('pubspec.yaml').readAsStringSync();
      for (final SukoonFontInfo font in SukoonFonts.all) {
        expect(
          pubspec.contains('- family: ${font.family}'),
          isTrue,
          reason: '${font.family} missing from pubspec flutter.fonts',
        );
        for (final String asset in font.assets) {
          expect(
            pubspec.contains('asset: $asset'),
            isTrue,
            reason: '$asset missing from pubspec flutter.fonts',
          );
        }
      }
    });

    test('font files and license files exist on disk and are real TTF', () {
      for (final SukoonFontInfo font in SukoonFonts.all) {
        expect(font.license, contains('OFL'));
        final File license = File(font.licenseAsset);
        expect(license.existsSync(), isTrue, reason: font.licenseAsset);
        expect(
          license.readAsStringSync(),
          contains('SIL Open Font License'),
          reason: font.licenseAsset,
        );
        for (final String asset in font.assets) {
          final File file = File(asset);
          expect(file.existsSync(), isTrue, reason: asset);
          final List<int> head = file.readAsBytesSync().sublist(0, 4);
          // TrueType sfnt version 0x00010000.
          expect(head, <int>[0, 1, 0, 0], reason: '$asset is not a TTF');
          expect(file.lengthSync(), greaterThan(10000), reason: asset);
        }
      }
    });

    test('total fonts dir stays under 12 MB', () {
      int total = 0;
      for (final FileSystemEntity e in Directory(
        'assets/fonts',
      ).listSync(recursive: true)) {
        if (e is File) total += e.lengthSync();
      }
      expect(total, lessThan(12 * 1024 * 1024));
    });

    test('categories and Arabic support are sane', () {
      expect(SukoonFonts.byCategory(SukoonFontCategory.arabic).length, 6);
      expect(SukoonFonts.byCategory(SukoonFontCategory.latin).length, 6);
      expect(SukoonFonts.byCategory(SukoonFontCategory.display).length, 6);
      expect(SukoonFonts.byCategory(SukoonFontCategory.mono).length, 2);
      expect(SukoonFonts.arabicFonts.length, 11);
      for (final SukoonFontInfo font in SukoonFonts.arabicFonts) {
        expect(font.sampleAr, contains('سكون'));
      }
    });

    test('search matches Arabic, Latin and id', () {
      expect(
        SukoonFonts.search('القاهرة').map((SukoonFontInfo f) => f.id),
        contains('cairo'),
      );
      expect(SukoonFonts.search('jetbrains').single.id, 'jetbrains-mono');
      expect(
        SukoonFonts.search('', category: SukoonFontCategory.mono).length,
        2,
      );
      expect(SukoonFonts.search('لا يوجد خط بهذا الاسم'), isEmpty);
    });
  });

  group('pairings + iPhone system font', () {
    test('six pairings resolve to bundled fonts', () {
      expect(SukoonFonts.pairings.length, 6);
      for (final SukoonFontPairing pairing in SukoonFonts.pairings) {
        expect(pairing.displayFont, isNotNull);
        expect(pairing.bodyFont, isNotNull);
        expect(pairing.monoFont.category, SukoonFontCategory.mono);
      }
      expect(SukoonFonts.luxury.displayFontId, 'el-messiri');
      expect(SukoonFonts.royal.displayFontId, 'aref-ruqaa');
      expect(SukoonFonts.tech.bodyFontId, 'readex-pro');
    });

    test('iphoneLike names the system font, never bundles SF', () {
      expect(SukoonFonts.iphoneLike.useSystemFontFirst, isTrue);
      expect(SukoonFonts.byId(SukoonFonts.iphoneId), isNull);
      expect(
        SukoonFonts.iphoneFallback,
        containsAll(<String>[
          '.SF UI Text',
          'SF Pro Text',
          'SF Arabic',
          'packages/sukoon_ui/SukoonArabic',
          'packages/sukoon_ui/SukoonSans',
          'packages/sukoon_ui/SukoonReadexPro',
        ]),
      );
      // No bundled asset or family is an Apple font.
      for (final SukoonFontInfo font in SukoonFonts.all) {
        expect(font.family.toLowerCase(), isNot(contains('sfpro')));
        for (final String asset in font.assets) {
          expect(asset.toLowerCase(), isNot(contains('sf-pro')));
          expect(asset.toLowerCase(), isNot(contains('sfpro')));
        }
      }
    });

    test('applyPairing(iphoneLike) uses system-first stack', () {
      final ThemeData theme = SukoonFontTheme.applyPairing(
        SukoonTheme.light(),
        SukoonFonts.iphoneLike,
      );
      expect(theme.textTheme.bodyMedium?.fontFamily, SukoonFonts.iphonePrimaryFamily);
      expect(
        theme.textTheme.bodyMedium?.fontFamilyFallback,
        SukoonFonts.iphoneFallback,
      );
      // Arabic body text is never letter-spaced (joining safety).
      expect(theme.textTheme.bodyMedium?.letterSpacing, 0);
    });

    test('apply(font:) restyles the whole text theme, Arabic-safe', () {
      final SukoonFontInfo cairo = SukoonFonts.byId('cairo')!;
      final ThemeData theme = SukoonFontTheme.apply(
        SukoonTheme.dark(),
        font: cairo,
      );
      expect(theme.textTheme.displayLarge?.fontFamily, 'packages/sukoon_ui/SukoonCairo');
      expect(theme.textTheme.bodyMedium?.fontFamily, 'packages/sukoon_ui/SukoonCairo');
      expect(theme.textTheme.bodyMedium?.letterSpacing, 0);
      expect(
        theme.textTheme.bodyMedium?.fontFamilyFallback,
        contains('packages/sukoon_ui/SukoonSans'),
      );
    });

    test('export snippets mention the font and the iPhone rule', () {
      expect(SukoonFontExport.dartCode('cairo'), contains('SukoonCairo'));
      expect(
        SukoonFontExport.dartCode(SukoonFonts.iphoneId),
        contains('never bundled'),
      );
      expect(
        SukoonFontExport.cssVariables(SukoonFonts.iphoneId),
        contains('-apple-system'),
      );
      expect(
        SukoonFontExport.cssVariables('tajawal'),
        contains('--sk-font-family'),
      );
    });
  });

  group('SukoonFontPicker', () {
    Widget wrap(String selectedId, ValueChanged<String> onChanged) {
      return MaterialApp(
        theme: SukoonTheme.light(),
        locale: const Locale('ar'),
        supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Scaffold(
          body: SukoonFontPicker(
            selectedId: selectedId,
            onChanged: onChanged,
            maxHeight: 600,
          ),
        ),
      );
    }

    testWidgets('renders iPhone entry, chips and previews', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(wrap('cairo', (_) {}));
      await tester.pumpAndSettle();

      expect(find.text('آيفون (نظامي/مشابه)'), findsWidgets);
      for (final String chip in <String>[
        'الكل',
        'عربي',
        'لاتيني',
        'عرض',
        'أحادي',
      ]) {
        expect(find.text(chip), findsWidgets, reason: chip);
      }
      expect(find.text(SukoonFonts.sampleArabic), findsWidgets);
      expect(find.text(SukoonFonts.sampleLatin), findsWidgets);
      expect(
        find.byKey(const ValueKey<String>('sukoon-font-iphone-like')),
        findsOneWidget,
      );
    });

    testWidgets('search filters and tapping reports the id', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      String? picked;
      await tester.pumpWidget(wrap('cairo', (String id) => picked = id));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey<String>('sukoon-font-search')),
        'Tajawal',
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('sukoon-font-tajawal')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('sukoon-font-cairo')),
        findsNothing,
      );

      await tester.tap(
        find.byKey(const ValueKey<String>('sukoon-font-tajawal')),
      );
      await tester.pumpAndSettle();
      expect(picked, 'tajawal');
    });

    testWidgets('mono chip shows only mono families', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(wrap('jetbrains-mono', (_) {}));
      await tester.pumpAndSettle();

      final Finder monoChip = find.widgetWithText(ChoiceChip, 'أحادي');
      await tester.ensureVisible(monoChip);
      await tester.pumpAndSettle();
      await tester.tap(monoChip);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('sukoon-font-jetbrains-mono')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('sukoon-font-cairo')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey<String>('sukoon-font-iphone-like')),
        findsNothing,
      );
    });
  });
}
