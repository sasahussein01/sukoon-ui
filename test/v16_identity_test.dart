// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// v16 workstream A: core identity depth — calm backdrop, seed-tinted
/// glass, island scroll reactor, light-glass auto policy.
/// Imports the new file directly (coordinator wires the exports).
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/glass/sukoon_glass_a11y_perf_v15.dart';
import 'package:sukoon_ui/src/sukoon/glass/sukoon_glass_identity_v16.dart';
import 'package:sukoon_ui/src/sukoon/glass/sukoon_glass_surface.dart';
import 'package:sukoon_ui/src/sukoon/glass/sukoon_glass_tokens.dart';
import 'package:sukoon_ui/src/sukoon/glass/sukoon_island_v5.dart';

Widget _host(Widget child, {bool reducedMotion = true}) {
  return MaterialApp(
    theme: ThemeData(useMaterial3: true),
    home: Builder(
      builder: (BuildContext context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reducedMotion),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(body: child),
        ),
      ),
    ),
  );
}

void main() {
  group('calm backdrop presets', () {
    test('four presets, only olive-night is dark, Arabic labels', () {
      expect(SukoonCalmBackdropPresetV16.values, hasLength(4));
      for (final SukoonCalmBackdropPresetV16 p
          in SukoonCalmBackdropPresetV16.values) {
        expect(p.labelAr, isNotEmpty);
        expect(p.palette.dark, p.isDark);
        expect(p.glassTokens.dark, p.isDark);
      }
      expect(SukoonCalmBackdropPresetV16.oliveNight.isDark, isTrue);
      expect(SukoonCalmBackdropPresetV16.dawn.isDark, isFalse);
    });

    test('backdrop luminance ordering is sane', () {
      final double ivory =
          SukoonCalmBackdropPresetV16.ivory.palette.backdropLuminance;
      final double meadow =
          SukoonCalmBackdropPresetV16.meadow.palette.backdropLuminance;
      final double night =
          SukoonCalmBackdropPresetV16.oliveNight.palette.backdropLuminance;
      expect(ivory, greaterThan(0.7));
      expect(meadow, greaterThan(0.5));
      expect(night, lessThan(0.05));
      expect(ivory, greaterThan(meadow));
      expect(meadow, greaterThan(night));
    });

    test('wash centers stay in bounds and drift only slightly', () {
      for (double phase = 0; phase <= 1; phase += 0.1) {
        final List<Offset> centers = sukoonCalmWashCentersV16(phase);
        expect(centers, hasLength(4));
        for (final Offset c in centers) {
          expect(c.dx, inInclusiveRange(0, 1));
          expect(c.dy, inInclusiveRange(0, 1));
        }
      }
      final List<Offset> a = sukoonCalmWashCentersV16(0);
      final List<Offset> b = sukoonCalmWashCentersV16(0.5);
      for (int i = 0; i < 4; i++) {
        expect((a[i] - b[i]).distance, lessThan(0.16));
      }
    });

    test('RTL mirrors wash composition horizontally', () {
      final List<Offset> rtl = sukoonCalmWashCentersV16(0.3, rtl: true);
      final List<Offset> ltr = sukoonCalmWashCentersV16(0.3, rtl: false);
      for (int i = 0; i < 4; i++) {
        expect(rtl[i].dx, closeTo(1 - ltr[i].dx, 0.001));
        expect(rtl[i].dy, closeTo(ltr[i].dy, 0.001));
      }
    });

    testWidgets('backdrop renders RTL, static under reduced motion', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const SukoonCalmBackdropV16(
            preset: SukoonCalmBackdropPresetV16.meadow,
            child: Center(child: Text('خلفية هادية')),
          ),
        ),
      );
      expect(find.text('خلفية هادية'), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
    });

    testWidgets('backdrop animates when motion is allowed', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const SukoonCalmBackdropV16(
            preset: SukoonCalmBackdropPresetV16.dawn,
            child: Center(child: Text('فجر')),
          ),
          reducedMotion: false,
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('فجر'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });

  group('seed-tinted glass', () {
    test('gold seed over ivory: light glass, AA ink', () {
      final SukoonSeedGlassTokensV16 t = SukoonSeedGlassTokensV16.derive(
        seed: SukoonGlassColors.gold,
        backdrop: SukoonGlassColors.ivory,
      );
      expect(t.dark, isFalse);
      expect(t.contrastRatio, greaterThanOrEqualTo(4.5));
      expect(
        SukoonGlassA11yContrast.luminance(t.ink),
        lessThan(SukoonGlassA11yContrast.luminance(t.effectiveColor)),
      );
    });

    test('sage seed over olive night: dark glass, AA ink', () {
      final SukoonSeedGlassTokensV16 t = SukoonSeedGlassTokensV16.derive(
        seed: SukoonGlassColors.sageSoft,
        backdrop: const Color(0xFF171C11),
      );
      expect(t.dark, isTrue);
      expect(t.contrastRatio, greaterThanOrEqualTo(4.5));
      expect(
        SukoonGlassA11yContrast.luminance(t.ink),
        greaterThan(SukoonGlassA11yContrast.luminance(t.effectiveColor)),
      );
    });

    test('neon seed is calmed: saturation capped, still AA', () {
      final SukoonSeedGlassTokensV16 t = SukoonSeedGlassTokensV16.derive(
        seed: const Color(0xFF00FF00),
        backdrop: const Color(0xFFFFFFFF),
      );
      expect(
        HSLColor.fromColor(t.glass.tintColor).saturation,
        lessThanOrEqualTo(0.40),
      );
      expect(t.contrastRatio, greaterThanOrEqualTo(4.5));
    });

    test('every preset derivation clears AA and matches polarity', () {
      for (final SukoonCalmBackdropPresetV16 p
          in SukoonCalmBackdropPresetV16.values) {
        final SukoonSeedGlassTokensV16 t = SukoonSeedGlassTokensV16.fromPreset(
          p,
        );
        expect(t.dark, p.isDark, reason: p.label);
        expect(t.contrastRatio, greaterThanOrEqualTo(4.5), reason: p.label);
        // Muted ink stays usable for large/secondary text.
        expect(
          SukoonGlassA11yContrast.ratio(t.mutedInk, t.effectiveColor),
          greaterThanOrEqualTo(3),
          reason: p.label,
        );
      }
    });

    test('mid-luminance backdrop still yields AA ink', () {
      for (final Color backdrop in <Color>[
        SukoonGlassColors.gold,
        SukoonGlassColors.olive,
        SukoonGlassColors.sage,
        const Color(0xFF808080),
      ]) {
        final SukoonSeedGlassTokensV16 t = SukoonSeedGlassTokensV16.derive(
          seed: SukoonGlassColors.sage,
          backdrop: backdrop,
        );
        expect(t.contrastRatio, greaterThanOrEqualTo(4.5), reason: '$backdrop');
      }
    });

    test('luminance estimate and safe-ink helpers', () {
      expect(
        sukoonEstimateBackdropLuminanceV16(const <Color>[Color(0xFFFFFFFF)]),
        closeTo(1, 0.001),
      );
      expect(
        sukoonEstimateBackdropLuminanceV16(const <Color>[Color(0xFF000000)]),
        closeTo(0, 0.001),
      );
      expect(sukoonEstimateBackdropLuminanceV16(const <Color>[]), 0);
      // One of the two strong inks clears AA on any grey.
      for (int v = 0; v <= 255; v += 15) {
        final Color grey = Color.fromARGB(255, v, v, v);
        expect(
          SukoonGlassA11yContrast.ratio(sukoonContrastSafeInkV16(grey), grey),
          greaterThanOrEqualTo(4.5),
          reason: 'grey $v',
        );
      }
      expect(
        sukoonSeedGlassTextColorV16(
          seed: SukoonGlassColors.gold,
          backdrop: SukoonGlassColors.ivory,
        ),
        SukoonSeedGlassTokensV16.derive(
          seed: SukoonGlassColors.gold,
          backdrop: SukoonGlassColors.ivory,
        ).ink,
      );
    });

    testWidgets('seed glass surface smoke (RTL, seed dot)', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const SukoonCalmBackdropV16(
            preset: SukoonCalmBackdropPresetV16.meadow,
            child: Center(
              child: SukoonSeedGlassSurface(
                preset: SukoonCalmBackdropPresetV16.meadow,
                child: Text('زجاج ملوّن بالبذرة'),
              ),
            ),
          ),
        ),
      );
      expect(find.text('زجاج ملوّن بالبذرة'), findsOneWidget);
      expect(find.byType(SukoonGlassSeed), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('island scroll logic', () {
    test('expanded at top, compact scrolling down, peek back up', () {
      final SukoonIslandScrollLogicV16 logic = SukoonIslandScrollLogicV16();
      expect(logic.snapshot.state, SukoonIslandScrollStateV16.expandedAtTop);

      // Short scroll: past top but before compactAfter stays expanded.
      SukoonIslandScrollSnapshotV16 s = logic.update(
        offset: 60,
        maxExtent: 1000,
      );
      expect(s.state, SukoonIslandScrollStateV16.expandedAtTop);
      expect(s.fraction, closeTo(0.06, 0.001));

      // Deliberate downward scroll compacts.
      s = logic.update(offset: 320, maxExtent: 1000);
      expect(s.state, SukoonIslandScrollStateV16.compactScrolling);
      expect(s.percent, 32);

      // Jitter does not flip state.
      s = logic.update(offset: 326, maxExtent: 1000);
      expect(s.state, SukoonIslandScrollStateV16.compactScrolling);
      s = logic.update(offset: 318, maxExtent: 1000);
      expect(s.state, SukoonIslandScrollStateV16.compactScrolling);

      // Deliberate scroll back up reveals peek.
      s = logic.update(offset: 270, maxExtent: 1000);
      expect(s.state, SukoonIslandScrollStateV16.peekRevealed);
      expect(s.compactness, 0.45);

      // Back to top expands fully.
      s = logic.update(offset: 8, maxExtent: 1000);
      expect(s.state, SukoonIslandScrollStateV16.expandedAtTop);
      expect(s.isAtTop, isTrue);
    });

    test('fraction clamps; non-scrolling content is 0', () {
      final SukoonIslandScrollLogicV16 logic = SukoonIslandScrollLogicV16();
      expect(logic.update(offset: 5000, maxExtent: 1000).fraction, 1);
      expect(logic.update(offset: 0, maxExtent: 0).fraction, 0);
      logic.reset();
      expect(logic.snapshot, SukoonIslandScrollSnapshotV16.initial);
    });

    test('controller notifies and syncs the v5 island', () {
      final SukoonIslandV5Controller island = SukoonIslandV5Controller(
        data: const SukoonIslandV5Data(
          kind: SukoonIslandV5Kind.generic,
          title: 'سكون',
        ),
        expanded: true,
      );
      final SukoonIslandScrollControllerV16 controller =
          SukoonIslandScrollControllerV16(islandController: island);
      int notifications = 0;
      controller.addListener(() => notifications++);

      controller.update(offset: 400, maxExtent: 1000);
      expect(controller.state, SukoonIslandScrollStateV16.compactScrolling);
      expect(island.expanded, isFalse);
      expect(notifications, greaterThan(0));

      controller.update(offset: 0, maxExtent: 1000);
      expect(controller.state, SukoonIslandScrollStateV16.expandedAtTop);
      expect(island.expanded, isTrue);

      controller.dispose();
      island.dispose();
    });

    testWidgets('reactor pill compacts on scroll and expands at top', (
      WidgetTester tester,
    ) async {
      final ScrollController scroll = ScrollController();
      final SukoonIslandScrollControllerV16 controller =
          SukoonIslandScrollControllerV16();
      await tester.pumpWidget(
        _host(
          SukoonIslandScrollReactor(
            controller: controller,
            scrollController: scroll,
            child: ListView.builder(
              controller: scroll,
              itemCount: 60,
              itemBuilder: (BuildContext context, int i) =>
                  SizedBox(height: 64, child: Text('عنصر $i')),
            ),
          ),
        ),
      );
      expect(find.text('سكون'), findsOneWidget);
      expect(controller.state, SukoonIslandScrollStateV16.expandedAtTop);

      scroll.jumpTo(900);
      await tester.pump();
      expect(controller.state, SukoonIslandScrollStateV16.compactScrolling);
      expect(controller.fraction, greaterThan(0.2));

      // Progress ring painter carries the same fraction.
      final Iterable<CustomPaint> paints = tester.widgetList<CustomPaint>(
        find.byType(CustomPaint),
      );
      final SukoonIslandProgressRingPainterV16 ring = paints
          .map((CustomPaint p) => p.painter)
          .whereType<SukoonIslandProgressRingPainterV16>()
          .single;
      expect(ring.fraction, closeTo(controller.fraction, 0.001));
      expect(ring.rtl, isTrue);

      scroll.jumpTo(0);
      await tester.pump();
      expect(controller.state, SukoonIslandScrollStateV16.expandedAtTop);
      expect(controller.fraction, 0);

      controller.dispose();
      scroll.dispose();
    });
  });

  group('light-glass auto policy', () {
    void feed(SukoonLightGlassPolicyV16 policy, double ms, int frames) {
      for (int i = 0; i < frames; i++) {
        policy.addFrameMs(ms);
      }
    }

    test('percentile helper', () {
      expect(sukoonFramePercentileV16(const <double>[], 0.9), 0);
      expect(
        sukoonFramePercentileV16(
          List<double>.generate(10, (int i) => (i + 1).toDouble()),
          0.9,
        ),
        9,
      );
      expect(sukoonFramePercentileV16(const <double>[5], 0.5), 5);
    });

    test('tier adaptation: blur scale and frost compensation', () {
      const SukoonGlassTokens base = SukoonGlassTokens.ivory;
      expect(SukoonLightGlassTierV16.full.applyTo(base), base);
      final SukoonGlassTokens reduced = SukoonLightGlassTierV16.reduced.applyTo(
        base,
      );
      expect(reduced.blur, closeTo(base.blur * 0.45, 0.001));
      expect(reduced.tintOpacity, greaterThanOrEqualTo(0.62));
      final SukoonGlassTokens solid = SukoonLightGlassTierV16.solid.applyTo(
        base,
      );
      expect(solid.blur, 0);
      expect(solid.tintOpacity, greaterThanOrEqualTo(0.92));
    });

    test('healthy frames and a single spike keep full glass', () {
      final SukoonLightGlassPolicyV16 policy = SukoonLightGlassPolicyV16();
      feed(policy, 9, 60);
      policy.addFrameMs(90); // one bad frame must not move the tier
      feed(policy, 9, 60);
      expect(policy.tier, SukoonLightGlassTierV16.full);
      policy.dispose();
    });

    test('sustained jank steps down gradually, severe drops to solid', () {
      final SukoonLightGlassPolicyV16 policy = SukoonLightGlassPolicyV16();
      feed(policy, 24, 30); // ~42fps sustained
      expect(policy.tier, SukoonLightGlassTierV16.reduced);
      feed(policy, 24, 120); // still janking after cooldown
      expect(policy.tier, SukoonLightGlassTierV16.solid);
      expect(policy.lastChangeReason, contains('jank'));
      policy.dispose();

      final SukoonLightGlassPolicyV16 severe = SukoonLightGlassPolicyV16();
      feed(severe, 45, 30); // two missed vsyncs
      expect(severe.tier, SukoonLightGlassTierV16.solid);
      expect(severe.lastChangeReason, contains('severe'));
      severe.dispose();
    });

    test('hysteresis: in-between frames neither degrade nor recover', () {
      final SukoonLightGlassPolicyV16 policy = SukoonLightGlassPolicyV16(
        initialTier: SukoonLightGlassTierV16.reduced,
      );
      feed(policy, 15, 200); // under budget, above recover threshold
      expect(policy.tier, SukoonLightGlassTierV16.reduced);
      policy.dispose();
    });

    test('recovery is slow: streak + cooldown before stepping up', () {
      final SukoonLightGlassPolicyV16 policy = SukoonLightGlassPolicyV16(
        initialTier: SukoonLightGlassTierV16.solid,
      );
      feed(policy, 24, 30); // fill window with jank first
      feed(policy, 10, 20); // brief healthy burst: no instant upgrade
      expect(policy.tier, SukoonLightGlassTierV16.solid);
      feed(policy, 10, 400); // sustained health recovers fully
      expect(policy.tier, SukoonLightGlassTierV16.full);
      expect(policy.lastChangeReason, contains('recovered'));
      policy.dispose();
    });

    test('forceTier locks out automatic decisions until unlock', () {
      final SukoonLightGlassPolicyV16 policy = SukoonLightGlassPolicyV16();
      policy.forceTier(SukoonLightGlassTierV16.full, reason: 'settings');
      feed(policy, 45, 60);
      expect(policy.tier, SukoonLightGlassTierV16.full);
      expect(policy.isLocked, isTrue);
      policy.unlock();
      feed(policy, 45, 60);
      expect(policy.tier, SukoonLightGlassTierV16.solid);
      policy.dispose();
    });

    testWidgets('auto scope publishes tier; adaptive surface follows', (
      WidgetTester tester,
    ) async {
      final SukoonLightGlassPolicyV16 policy = SukoonLightGlassPolicyV16();
      final List<SukoonLightGlassTierV16> changes = <SukoonLightGlassTierV16>[];
      await tester.pumpWidget(
        _host(
          SukoonLightGlassAuto(
            policy: policy,
            enabled: false, // manual policy drive in tests
            onTierChanged: changes.add,
            child: const Center(
              child: SukoonAdaptiveGlassSurfaceV16(child: Text('زجاج متكيّف')),
            ),
          ),
        ),
      );
      SukoonGlassSurface surface() =>
          tester.widget<SukoonGlassSurface>(find.byType(SukoonGlassSurface));
      expect(surface().tokens!.blur, SukoonGlassTokens.ivory.blur);

      policy.forceTier(SukoonLightGlassTierV16.solid);
      await tester.pump();
      expect(surface().tokens!.blur, 0);
      expect(changes, <SukoonLightGlassTierV16>[SukoonLightGlassTierV16.solid]);
      expect(find.text('زجاج متكيّف'), findsOneWidget);
      policy.dispose();
    });

    test('policy statistics are honest', () {
      final SukoonLightGlassPolicyV16 policy = SukoonLightGlassPolicyV16();
      feed(policy, 10, 20);
      feed(policy, 30, 10);
      expect(policy.sampleCount, 30);
      expect(policy.meanMs, closeTo(16.67, 0.1));
      expect(policy.p90Ms, 30);
      expect(policy.jankRatio, closeTo(1 / 3, 0.01));
      // Window is capped.
      feed(policy, 10, 50);
      expect(policy.sampleCount, policy.windowSize);
      expect(math.max(policy.p90Ms, 0), policy.p90Ms);
      policy.dispose();
    });
  });
}
