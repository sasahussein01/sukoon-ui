// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon v9.1 tests: real bundled brand-logo SVG assets exist for every
// brand, load through the asset bundle, and render via SvgPicture.

import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('real brand logo assets (v9.1)', () {
    test('every brand has a bundled SVG asset that loads', () async {
      expect(SukoonBrand.values.length, 44);
      for (final SukoonBrand brand in SukoonBrand.values) {
        expect(brand.assetPath, 'assets/brands/${brand.name}.svg');
        final String svg = await rootBundle.loadString(
          'packages/${SukoonBrand.assetPackage}/${brand.assetPath}',
        );
        expect(svg, contains('<svg'), reason: brand.name);
        expect(svg, contains('<path'), reason: brand.name);
        expect(svg, contains('viewBox'), reason: brand.name);
      }
    });

    testWidgets('brand icon renders an SvgPicture in all variants', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: SukoonTheme.light(),
          home: const Scaffold(
            body: Row(
              children: <Widget>[
                SukoonBrandIcon(SukoonBrand.gmail, size: 48),
                SukoonBrandIcon(
                  SukoonBrand.github,
                  size: 48,
                  variant: SukoonBrandVariant.tile,
                ),
                SukoonBrandIcon(
                  SukoonBrand.python,
                  size: 48,
                  variant: SukoonBrandVariant.mono,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(SvgPicture), findsNWidgets(3));
      expect(find.byType(SukoonBrandIcon), findsNWidgets(3));
    });

    testWidgets('connect button and language chip show real logos', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: SukoonTheme.light(),
          locale: const Locale('ar'),
          supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: Scaffold(
            body: Column(
              children: <Widget>[
                SukoonConnectButton(
                  brand: SukoonBrand.gmail,
                  onPressed: () {},
                ),
                SukoonLanguageChip.forFile('lib/main.dart'),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(SvgPicture), findsNWidgets(2));
    });
  });
}
