import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v26/sukoon_anti_slop_v26.dart';
import 'package:sukoon_ui/src/sukoon/v27/sukoon_archive_hub_v27.dart';
import 'package:sukoon_ui/src/sukoon/v28/sukoon_archive_dark_v28.dart';
import 'package:sukoon_ui/src/sukoon/v28/sukoon_legacy_subscreens_v28.dart';

// Sukoon UI v28 part A — legacy sub-screens recomposed + dark archive.
// Data integrity, ship-gate scores, measured contrast, and light/dark
// rendering of every screen. Scores "before" are the visual audit in
// docs/ANTI_SLOP.md; "after" must stay ≤ 5 and the recomposed layout
// description must pass SukoonSlopAudit.check in code.

bool _hasDigit(String s) => s.runes.any(
  (int r) => (r >= 0x30 && r <= 0x39) || (r >= 0x660 && r <= 0x669),
);

Widget _host(Widget child) => Directionality(
  textDirection: TextDirection.rtl,
  child: MediaQuery(
    data: const MediaQueryData(size: Size(390, 844)),
    child: child,
  ),
);

void main() {
  group('legacy sub-screen data integrity', () {
    test('twelve screens: wallet 4, agent 4, kits 4, unique ids', () {
      expect(sukoonLegacySubScreensV28, hasLength(12));
      for (final SukoonLegacyGroupV28 group in SukoonLegacyGroupV28.values) {
        expect(
          SukoonLegacySubScreensV28.byGroup(group),
          hasLength(4),
          reason: group.labelAr,
        );
      }
      final Set<String> ids = sukoonLegacySubScreensV28
          .map((SukoonLegacySubScreenDataV28 s) => s.id)
          .toSet();
      expect(ids, hasLength(12));
      expect(
        ids,
        containsAll(<String>[
          'wallet-send',
          'wallet-earn',
          'wallet-transactions',
          'wallet-asset',
          'agent-thread',
          'agent-model',
          'agent-history',
          'agent-settings',
          'kit-music',
          'kit-health',
          'kit-travel',
          'kit-food',
        ]),
      );
      expect(SukoonLegacySubScreensV28.byId('wallet-send'), isNotNull);
      expect(SukoonLegacySubScreensV28.byId('nope'), isNull);
      expect(sukoonLegacySubScreensV28Version, '28.0.0');
    });

    test('every hero is a specific number, every screen has a ledger', () {
      for (final SukoonLegacySubScreenDataV28 s in sukoonLegacySubScreensV28) {
        expect(_hasDigit(s.heroValue), isTrue, reason: '${s.id} hero');
        expect(_hasDigit(s.titleAr), isTrue, reason: '${s.id} title');
        expect(_hasDigit(s.heroAr), isTrue, reason: '${s.id} lede');
        expect(s.rows.length, inInclusiveRange(4, 5), reason: s.id);
        expect(s.primaryActionAr, isNotEmpty, reason: s.id);
        expect(s.islandAr, isNotEmpty, reason: s.id);
        expect(s.legacySourceAr, contains('v'), reason: s.id);
        // Ledger values are facts: most carry a digit, none is empty.
        final int digitRows = s.rows
            .where((SukoonLegacyRowV28 r) => _hasDigit(r.value))
            .length;
        expect(digitRows, greaterThanOrEqualTo(3), reason: s.id);
        for (final SukoonLegacyRowV28 r in s.rows) {
          expect(r.label, isNotEmpty, reason: s.id);
          expect(r.value, isNotEmpty, reason: s.id);
          expect(r.note, isNotEmpty, reason: s.id);
        }
      }
    });

    test('copy is clean: no emoji icons, no vague phrases', () {
      for (final SukoonLegacySubScreenDataV28 s in sukoonLegacySubScreensV28) {
        for (final String line in s.copyLines) {
          expect(
            SukoonSlopAudit.containsEmoji(line),
            isFalse,
            reason: '${s.id}: $line',
          );
          for (final String vague in SukoonSlopAudit.vaguePhrasesAr) {
            expect(
              line.contains(vague),
              isFalse,
              reason: '${s.id}: "$vague" in "$line"',
            );
          }
        }
      }
    });
  });

  group('slop scores and the ship gate', () {
    test('every screen after ≤ 5, before was worse, totals add up', () {
      for (final SukoonLegacySubScreenDataV28 s in sukoonLegacySubScreensV28) {
        expect(s.scoreAfter, lessThanOrEqualTo(5), reason: s.id);
        expect(s.scoreAfter, greaterThanOrEqualTo(0), reason: s.id);
        expect(s.scoreBefore, greaterThan(s.scoreAfter), reason: s.id);
        expect(s.scoreBefore, lessThanOrEqualTo(30), reason: s.id);
      }
      expect(SukoonLegacySubScreensV28.allPassShipGate, isTrue);
      expect(
        SukoonLegacySubScreensV28.totalBefore,
        sukoonLegacySubScreensV28.fold<int>(
          0,
          (int a, SukoonLegacySubScreenDataV28 s) => a + s.scoreBefore,
        ),
      );
      expect(SukoonLegacySubScreensV28.totalBefore, 96);
      expect(SukoonLegacySubScreensV28.totalAfter, 22);
      // The worst legacy screen was music (gradient squares, 11/30).
      final SukoonLegacySubScreenDataV28 music = SukoonLegacySubScreensV28.byId(
        'kit-music',
      )!;
      expect(music.scoreBefore, 11);
      expect(music.scoreAfter, lessThanOrEqualTo(5));
    });

    test('recomposed layout description passes SukoonSlopAudit', () {
      for (final SukoonLegacySubScreenDataV28 s in sukoonLegacySubScreensV28) {
        final SukoonSlopAuditResult r = SukoonSlopAudit.check(s.auditInput);
        expect(r.passed, isTrue, reason: '${s.id}: ${r.summaryAr}');
        expect(r.totalPoints, lessThanOrEqualTo(5), reason: s.id);
        expect(r.items, hasLength(15), reason: s.id);
      }
    });
  });

  group('palette contrast is measured, light and dark', () {
    test('both palettes clear 4.5:1 on every text pairing', () {
      for (final SukoonV28Palette p in <SukoonV28Palette>[
        SukoonV28Palette.light,
        SukoonV28Palette.darkPalette,
      ]) {
        expect(p.passesBodyContrast, isTrue, reason: 'dark=${p.dark}');
        expect(p.inkContrast, greaterThanOrEqualTo(4.5));
        expect(p.mutedContrast, greaterThanOrEqualTo(4.5));
        expect(p.accentContrast, greaterThanOrEqualTo(4.5));
        expect(p.surfaceInkContrast, greaterThanOrEqualTo(4.5));
        expect(p.surfaceMutedContrast, greaterThanOrEqualTo(4.5));
        expect(p.buttonContrast, greaterThanOrEqualTo(4.5));
        expect(p.islandContrast, greaterThanOrEqualTo(4.5));
      }
      // Dark is a solid dark ground, not light colours inverted, and
      // the island is darker still so it stays a separate surface.
      expect(
        SukoonV28Palette.darkPalette.background.computeLuminance(),
        lessThan(0.02),
      );
      expect(
        SukoonV28Palette.darkPalette.island.computeLuminance(),
        lessThan(SukoonV28Palette.darkPalette.background.computeLuminance()),
      );
      expect(
        SukoonV28Palette.light.background.computeLuminance(),
        greaterThan(0.7),
      );
      // Contrast ratio sanity: black on white is 21:1.
      expect(
        SukoonV28Palette.contrastRatio(
          const Color(0xFF000000),
          const Color(0xFFFFFFFF),
        ),
        closeTo(21, 0.1),
      );
    });
  });

  group('dark archive reuses v27 data', () {
    test('same list, same totals, every hub passes the gate', () {
      expect(identical(sukoonArchiveDarkHubsV28, sukoonArchiveHubsV27), isTrue);
      expect(sukoonArchiveDarkHubsV28, hasLength(16));
      expect(SukoonArchiveDarkV28.totalBefore, 127);
      expect(SukoonArchiveDarkV28.totalAfter, 33);
      expect(SukoonArchiveDarkV28.allPassShipGate, isTrue);
      expect(SukoonArchiveDarkV28.byVersion(14)?.scoreBefore, 13);
      expect(SukoonArchiveDarkV28.byVersion(99), isNull);
      expect(sukoonArchiveDarkV28Version, '28.0.0');
    });

    test('measured contrast table all passes and matches the palette', () {
      expect(sukoonArchiveDarkContrastV28, hasLength(7));
      expect(sukoonArchiveDarkContrastPassesV28, isTrue);
      for (final SukoonContrastCheckV28 c in sukoonArchiveDarkContrastV28) {
        expect(c.passes, isTrue, reason: c.summaryAr);
        expect(
          c.ratio,
          closeTo(
            SukoonV28Palette.contrastRatio(c.foreground, c.background),
            0.001,
          ),
          reason: c.labelAr,
        );
      }
    });
  });

  group('widgets render light and dark', () {
    testWidgets('every sub-screen renders in both variants', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final bool dark in <bool>[false, true]) {
        for (final SukoonLegacySubScreenDataV28 s
            in sukoonLegacySubScreensV28) {
          await tester.pumpWidget(
            _host(
              SukoonLegacySubScreenV28(
                key: ValueKey<String>('${s.id}-$dark'),
                data: s,
                dark: dark,
              ),
            ),
          );
          expect(tester.takeException(), isNull, reason: '${s.id} $dark');
          expect(find.text(s.heroValue), findsOneWidget, reason: s.id);
          await tester.scrollUntilVisible(find.text(s.primaryActionAr), 160);
          expect(find.text(s.primaryActionAr), findsOneWidget, reason: s.id);
          await tester.scrollUntilVisible(
            find.text('${s.scoreBefore} ← ${s.scoreAfter} /30'),
            160,
          );
          expect(
            find.text('${s.scoreBefore} ← ${s.scoreAfter} /30'),
            findsOneWidget,
            reason: s.id,
          );
          // The painted ground is the palette's, light or dark.
          final ColoredBox box = tester.widget<ColoredBox>(
            find.byType(ColoredBox).first,
          );
          expect(box.color, SukoonV28Palette.of(dark).background);
        }
      }
    });

    testWidgets('index renders light and dark and reports taps', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SukoonLegacySubScreenDataV28? opened;
      for (final bool dark in <bool>[false, true]) {
        await tester.pumpWidget(
          _host(
            SukoonLegacySubIndexV28(
              dark: dark,
              onOpen: (SukoonLegacySubScreenDataV28 s) => opened = s,
            ),
          ),
        );
        expect(tester.takeException(), isNull, reason: 'dark=$dark');
        expect(
          find.text(
            '${SukoonLegacySubScreensV28.totalBefore} ← '
            '${SukoonLegacySubScreensV28.totalAfter}',
          ),
          findsOneWidget,
        );
        expect(find.text('المحفظة'), findsWidgets);
      }
      await tester.scrollUntilVisible(
        find.textContaining('٢٬٥٠٠ جنيه لسارة'),
        160,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('٢٬٥٠٠ جنيه لسارة'));
      await tester.pump();
      expect(opened?.id, 'wallet-send');
    });

    testWidgets('primary action fires', (WidgetTester tester) async {
      int taps = 0;
      final SukoonLegacySubScreenDataV28 send = SukoonLegacySubScreensV28.byId(
        'wallet-send',
      )!;
      await tester.pumpWidget(
        _host(
          SukoonLegacySubScreenV28(
            data: send,
            dark: true,
            onPrimaryAction: () => taps++,
          ),
        ),
      );
      await tester.scrollUntilVisible(find.text(send.primaryActionAr), 120);
      await tester.tap(find.text(send.primaryActionAr));
      expect(taps, 1);
    });

    testWidgets('dark archive index and hub render on the dark ground', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SukoonArchiveHubData? opened;
      await tester.pumpWidget(
        _host(
          SukoonArchiveDarkScreenV28(
            onOpen: (SukoonArchiveHubData h) => opened = h,
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('127 ← 33'), findsOneWidget);
      final ColoredBox box = tester.widget<ColoredBox>(
        find.byType(ColoredBox).first,
      );
      expect(box.color, SukoonV28Palette.darkPalette.background);
      await tester.scrollUntilVisible(
        find.textContaining('تصميم بلا سلوب'),
        160,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('تصميم بلا سلوب'));
      await tester.pump();
      expect(opened?.version, 26);

      final SukoonArchiveHubData v14 = SukoonArchiveDarkV28.byVersion(14)!;
      await tester.pumpWidget(
        _host(
          SukoonArchiveHubDarkV28(
            key: const ValueKey<String>('v14-dark'),
            data: v14,
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text(v14.heroValue), findsOneWidget);
      await tester.scrollUntilVisible(find.text('13 ← 2 /30'), 160);
      expect(find.text('13 ← 2 /30'), findsOneWidget);
    });
  });
}
