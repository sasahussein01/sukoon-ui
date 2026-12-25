// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// v16 workstream C: Island Studio v5 + refraction live preview.
/// Imports the new file directly (coordinator wires the exports).
library;

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/studio/sukoon_island_studio_v16.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Widget _host(Widget child, {bool dark = false}) {
  return MaterialApp(
    theme: SukoonTheme.light(),
    darkTheme: SukoonTheme.dark(),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    home: Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: SukoonBackdrop(
          preset: dark
              ? SukoonGlassPreset.onyxOliveGlass
              : SukoonGlassPreset.ivoryGlass,
          dark: dark,
          child: SafeArea(child: child),
        ),
      ),
    ),
  );
}

void _bigSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(900, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  group('SukoonIslandRecipe model', () {
    const SukoonIslandRecipe recipe = SukoonIslandRecipe(
      state: SukoonIslandStudioState.split,
      glyph: SukoonIslandGlyph.music,
      title: 'أغنية هادئة',
      subtitle: 'قائمة المساء',
      accent: Color(0xFF9A5B4A),
      progress: 0.35,
      showActions: false,
    );

    test('json round-trip (through real JSON text)', () {
      final String text = jsonEncode(recipe.toJson());
      final SukoonIslandRecipe back = SukoonIslandRecipe.fromJson(
        (jsonDecode(text) as Map<dynamic, dynamic>).cast<String, Object?>(),
      );
      expect(back, recipe);
      expect(back.hashCode, recipe.hashCode);
      expect(back.valueText, '35٪');
    });

    test('fromJson is tolerant and clamps', () {
      final SukoonIslandRecipe r = SukoonIslandRecipe.fromJson(
        <String, Object?>{
          'state': 'nope',
          'glyph': 42,
          'progress': 7,
          'accent': 'red',
        },
      );
      expect(r.state, SukoonIslandStudioState.live);
      expect(r.glyph, SukoonIslandGlyph.seed);
      expect(r.progress, 1);
      expect(r.subtitle, isNull);
    });

    test('copyWith clamps progress and can clear subtitle', () {
      expect(recipe.copyWith(progress: 2).progress, 1);
      expect(recipe.copyWith(subtitle: null).subtitle, isNull);
      expect(recipe.copyWith().subtitle, 'قائمة المساء');
      expect(recipe.copyWith(title: 'جديد').title, 'جديد');
    });

    test('dart code export contains the designed values', () {
      final String code = recipe.toDartCode();
      expect(code, contains('SukoonIslandRecipe('));
      expect(code, contains('SukoonIslandStudioState.split'));
      expect(code, contains('SukoonIslandGlyph.music'));
      expect(code, contains("'أغنية هادئة'"));
      expect(code, contains('Color(0xFF9A5B4A)'));
      expect(code, contains('progress: 0.35'));
      expect(code, contains('showActions: false'));
    });

    test('bridges map state and content to v4/v5 data', () {
      expect(recipe.state.v4State, SukoonIslandV4State.split);
      expect(
        SukoonIslandStudioState.lock.v4State,
        SukoonIslandV4State.lockStack,
      );
      final SukoonIslandV4Data v4 = recipe.toIslandV4Data();
      expect(v4.title, recipe.title);
      expect(v4.trailingText, '35٪');
      expect(v4.accent, recipe.accent);

      bool accepted = false;
      final SukoonIslandV5Data v5 = recipe
          .copyWith(showActions: true)
          .toIslandV5Data(onAccept: () => accepted = true);
      expect(v5.kind, SukoonIslandV5Kind.generic);
      v5.onAccept!();
      expect(accepted, isTrue);
      // Actions off → callbacks dropped.
      expect(recipe.toIslandV5Data(onAccept: () {}).onAccept, isNull);
      expect(
        const SukoonIslandRecipe(state: SukoonIslandStudioState.compact)
            .toIslandV5Data()
            .kind,
        SukoonIslandV5Kind.compact,
      );
    });

    test('accent swatches are distinct calm colours', () {
      final Set<Color> colours = SukoonIslandRecipe.accentSwatches
          .map(((Color, String) s) => s.$1)
          .toSet();
      expect(colours.length, SukoonIslandRecipe.accentSwatches.length);
      expect(colours.length, greaterThanOrEqualTo(6));
    });
  });

  group('SukoonRefractionRecipe model', () {
    const SukoonRefractionRecipe recipe = SukoonRefractionRecipe(
      blur: 30,
      tintOpacity: 0.2,
      edgeLight: 0.6,
      saturation: 1.3,
      petalRadius: 36,
      dark: true,
    );

    test('json round-trip (through real JSON text)', () {
      final SukoonRefractionRecipe back = SukoonRefractionRecipe.fromJson(
        (jsonDecode(jsonEncode(recipe.toJson())) as Map<dynamic, dynamic>)
            .cast<String, Object?>(),
      );
      expect(back, recipe);
    });

    test('copyWith/fromJson clamp every range', () {
      final SukoonRefractionRecipe r = recipe.copyWith(
        blur: 99,
        saturation: 3,
        petalRadius: 1,
      );
      expect(r.blur, 40);
      expect(r.saturation, 1.5);
      expect(r.petalRadius, 8);
      expect(
        SukoonRefractionRecipe.fromJson(<String, Object?>{'blur': -5}).blur,
        0,
      );
    });

    test('token mapping derives calm refraction values', () {
      final SukoonGlassTokens t = recipe.toGlassTokens();
      expect(t.blur, 30);
      expect(t.radius, 36);
      expect(t.dark, isTrue);
      final SukoonGlassRefractionTokens r = recipe.toRefractionTokens();
      expect(r.saturation, 1.3);
      expect(r.edgeLight, 0.6);
      expect(r.edgeShade, closeTo(0.24, 1e-9));
      expect(r.contrast, closeTo(1.105, 1e-9));
      expect(r.specular, lessThanOrEqualTo(0.5)); // anti-glow ceiling
    });

    test('dart code export contains both token sets and values', () {
      final String code = recipe.toDartCode();
      expect(code, contains('SukoonGlassTokens('));
      expect(code, contains('SukoonGlassRefractionTokens('));
      expect(code, contains('blur: 30'));
      expect(code, contains('saturation: 1.30'));
      expect(code, contains('radius: 36'));
      expect(code, contains('dark: true'));
    });

    test('presets are distinct; flat preset kills saturation boost', () {
      final Set<SukoonRefractionRecipe> all = SukoonRefractionPreset.values
          .map((SukoonRefractionPreset p) => p.recipe)
          .toSet();
      expect(all.length, SukoonRefractionPreset.values.length);
      expect(SukoonRefractionPreset.flat.recipe.saturation, 1);
      expect(SukoonRefractionPreset.onyxOlive.recipe.dark, isTrue);
    });
  });

  group('Island Studio v5 widget', () {
    testWidgets('smoke: preview, chips, fields, export render (RTL)', (
      WidgetTester tester,
    ) async {
      _bigSurface(tester);
      await tester.pumpWidget(_host(const SukoonIslandStudioV5()));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('استوديو الجزيرة'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('sukoon-island-studio-preview')),
        findsOneWidget,
      );
      expect(find.text('طلبك في الطريق'), findsWidgets);
      expect(find.text('مباشر'), findsOneWidget); // live state default
      expect(find.text('قبول'), findsOneWidget); // actions on
      expect(find.textContaining('SukoonIslandRecipe('), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('state chip + glyph + swatch + toggle update recipe', (
      WidgetTester tester,
    ) async {
      _bigSurface(tester);
      SukoonIslandRecipe? last;
      await tester.pumpWidget(
        _host(
          SukoonIslandStudioV5(onChanged: (SukoonIslandRecipe r) => last = r),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));

      await tester.tap(
        find.byKey(const ValueKey<String>('sukoon-island-state-split')),
      );
      await tester.pump(const Duration(milliseconds: 600));
      expect(last?.state, SukoonIslandStudioState.split);

      await tester.tap(
        find.byKey(const ValueKey<String>('sukoon-island-glyph-music')),
      );
      await tester.pump();
      expect(last?.glyph, SukoonIslandGlyph.music);

      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('sukoon-accent-swatch-3')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('sukoon-accent-swatch-3')),
      );
      await tester.pump();
      expect(last?.accent, const Color(0xFF9A5B4A));

      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('sukoon-studio-actions-toggle')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('sukoon-studio-actions-toggle')),
      );
      await tester.pump();
      expect(last?.showActions, isFalse);
    });

    testWidgets('title field + progress slider + copy callback', (
      WidgetTester tester,
    ) async {
      _bigSurface(tester);
      SukoonIslandRecipe? last;
      String? copied;
      await tester.pumpWidget(
        _host(
          SukoonIslandStudioV5(
            onChanged: (SukoonIslandRecipe r) => last = r,
            onCopy: (String code) => copied = code,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));

      await tester.ensureVisible(find.byType(EditableText).first);
      await tester.enterText(find.byType(EditableText).first, 'عنوان جديد');
      await tester.pump();
      expect(last?.title, 'عنوان جديد');
      expect(find.text('عنوان جديد'), findsWidgets); // preview follows

      final Finder slider = find.byKey(
        const ValueKey<String>('sukoon-studio-progress-slider'),
      );
      await tester.ensureVisible(slider);
      final Rect rect = tester.getRect(slider);
      // RTL: value grows from the start (right) side, so tapping near
      // the left edge drives progress high.
      await tester.tapAt(Offset(rect.left + rect.width * 0.08, rect.center.dy));
      await tester.pump();
      expect(last?.progress, greaterThan(0.8));

      await tester.ensureVisible(find.text('نسخ الكود'));
      await tester.tap(find.text('نسخ الكود'));
      await tester.pump();
      expect(copied, isNotNull);
      expect(copied, contains("'عنوان جديد'"));
      expect(find.text('تم النسخ'), findsOneWidget);
    });

    testWidgets('every state previews without overflow (dark)', (
      WidgetTester tester,
    ) async {
      _bigSurface(tester);
      for (final SukoonIslandStudioState s in SukoonIslandStudioState.values) {
        await tester.pumpWidget(
          _host(
            SukoonIslandRecipePreview(recipe: SukoonIslandRecipe(state: s)),
            dark: true,
          ),
        );
        await tester.pump(const Duration(milliseconds: 600));
        expect(tester.takeException(), isNull, reason: 'state ${s.name}');
      }
    });
  });

  group('Refraction preview widget', () {
    testWidgets('smoke + preset chip + blur slider + copy', (
      WidgetTester tester,
    ) async {
      _bigSurface(tester);
      SukoonRefractionRecipe? last;
      String? copied;
      await tester.pumpWidget(
        _host(
          SukoonRefractionPreview(
            onChanged: (SukoonRefractionRecipe r) => last = r,
            onCopy: (String code) => copied = code,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('معاينة الانكسار'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('sukoon-refraction-surface')),
        findsOneWidget,
      );
      expect(find.text('زجاج ينكسر بهدوء'), findsOneWidget);

      await tester.tap(
        find.byKey(
          const ValueKey<String>('sukoon-refraction-preset-onyxOlive'),
        ),
      );
      await tester.pump();
      expect(last?.dark, isTrue);
      expect(last?.blur, 24);

      final Finder slider = find.byKey(
        const ValueKey<String>('sukoon-refraction-blur-slider'),
      );
      await tester.ensureVisible(slider);
      final Rect rect = tester.getRect(slider);
      // RTL: tapping near the right (start) edge drives blur low.
      await tester.tapAt(
        Offset(rect.right - rect.width * 0.06, rect.center.dy),
      );
      await tester.pump();
      expect(last?.blur, lessThan(8));

      await tester.ensureVisible(find.text('نسخ الكود'));
      await tester.tap(find.text('نسخ الكود'));
      await tester.pump();
      expect(copied, contains('SukoonGlassRefractionTokens('));
      expect(copied, contains('dark: true'));
      expect(tester.takeException(), isNull);
    });

    testWidgets('combined SukoonStudioV16 page renders both tools', (
      WidgetTester tester,
    ) async {
      _bigSurface(tester);
      await tester.pumpWidget(_host(const SukoonStudioV16()));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('استوديو الجزيرة'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
