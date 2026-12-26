import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/foundation/sukoon_presets.dart';
import 'package:sukoon_ui/src/sukoon/v26/sukoon_anti_slop_v26.dart';
import 'package:sukoon_ui/src/sukoon/v28/sukoon_legacy_subscreens_v28.dart';
import 'package:sukoon_ui/src/sukoon/v38/sukoon_legacy_v38.dart';

// Sukoon UI v38 legacy — the sunset-dark home
// (13-sunset-dark.png, measured severity 46.343, four
// findings) recomposed as a solid editorial ledger: the
// sunset as one hero number (minutes from a declared sample
// sunset) instead of green + orange gradient fields, the
// evening as ledger rows instead of four equal tiles and a
// six-tab dock, and the real 10-preset catalogue as written
// rows with counts, search and paging — seed colours written
// as hex text, never painted. Sample figures are declared
// sample; state, controller refusals, JSON round-trip,
// auditInput through SukoonSlopAudit.check, tap interactions
// dark + light.

Widget _host(Widget child, {Size size = const Size(390, 4200)}) =>
    Directionality(
      textDirection: TextDirection.rtl,
      child: MediaQuery(
        data: MediaQueryData(size: size),
        child: SizedBox(width: size.width, height: size.height, child: child),
      ),
    );

/// Tall viewport so the lazy ListView builds the whole ledger;
/// the golden render (coordinator's) uses the real phone size.
Future<void> _pumpTall(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(390, 4200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_host(child));
}

void main() {
  group('legacy facts and exact helpers', () {
    test('measured legacy severity and projection range are stated', () {
      expect(sukoonLegacyV38Version, '38.0.0');
      expect(SukoonLegacySunsetSlopV38.legacyFile, '13-sunset-dark.png');
      expect(SukoonLegacySunsetSlopV38.legacySeverity, 46.343);
      expect(SukoonLegacySunsetSlopV38.legacyFindings, 4);
      expect(SukoonLegacySunsetSlopV38.legacySaturatedPercent, 35);
      expect(SukoonLegacySunsetSlopV38.legacyQuickTiles, 4);
      expect(SukoonLegacySunsetSlopV38.legacyDockTabs, 6);
      expect(SukoonLegacySunsetSlopV38.presetPageCap, 4);
      expect(SukoonLegacySunsetSlopV38.schemesPerPreset, 2);
      // A solid ledger projects near the recent recompositions'
      // ~1.0, stated as a range far under 46.343.
      expect(SukoonLegacySunsetSlopV38.projectedLow, 0.8);
      expect(SukoonLegacySunsetSlopV38.projectedHigh, 1.8);
      expect(
        SukoonLegacySunsetSlopV38.projectedSumDropMid,
        closeTo(45.043, 0.001),
      );
    });

    test('Arabic digits, grouping, tenths and clock are exact', () {
      expect(sukoonLegacyArabicDigitsV38(38), '٣٨');
      expect(sukoonLegacyFormatIntArV38(4180), '٤٬١٨٠');
      expect(sukoonLegacyFormatIntArV38(44), '٤٤');
      expect(sukoonLegacyFormatTenthsArV38(463), '٤٦٫٣');
      expect(sukoonLegacyFormatTenthsArV38(8), '٠٫٨');
      expect(sukoonLegacyFormatTenthsArV38(18), '١٫٨');
      expect(sukoonLegacyClockArV38(18, 42), '٦:٤٢ مساءً');
      expect(sukoonLegacyClockArV38(17, 58), '٥:٥٨ مساءً');
      expect(sukoonLegacyClockArV38(0, 5), '١٢:٠٥ ليلًا');
      expect(sukoonLegacyClockArV38(12, 0), '١٢:٠٠ ظهرًا');
      expect(sukoonLegacyClockArV38(9, 30), '٩:٣٠ صباحًا');
    });

    test('seed hex is the real preset seed, written as text', () {
      expect(sukoonLegacySeedHexV38(SukoonPreset.sunset.seed), '#C8562B');
      expect(sukoonLegacySeedHexV38(SukoonPreset.sukoon.seed), '#0B6552');
    });

    test('identity colours are the solid ledger palette', () {
      expect(SukoonLegacyV38Colors.background, const Color(0xFFF3EFE3));
      expect(SukoonLegacyV38Colors.backgroundDark, const Color(0xFF0E1712));
      expect(SukoonLegacyV38Colors.sage, const Color(0xFF33513D));
      expect(SukoonLegacyV38Colors.goldSeed, const Color(0xFFC9A86A));
      expect(SukoonV28Palette.light.passesBodyContrast, isTrue);
      expect(SukoonV28Palette.darkPalette.passesBodyContrast, isTrue);
    });
  });

  group('sunset state (hero number, rows, presets)', () {
    test('sample: 44 minutes after a declared 17:58 sunset', () {
      final SukoonLegacySunsetStateV38 s = sukoonLegacySunsetSampleV38();
      expect(s.hour, 18);
      expect(s.minute, 42);
      expect(s.timeAr, '٦:٤٢ مساءً');
      expect(s.sunsetTimeAr, '٥:٥٨ مساءً');
      expect(s.sunsetDeltaMinutes, 44);
      expect(s.sunsetDeltaAbs, 44);
      expect(s.isAfterSunset, isTrue);
      expect(s.greetingAr, 'مساء السكون');
      expect(s.notificationCount, 3);
      expect(s.entries.length, 6);
      expect(s.selectedEntry?.id, 'track-layali');
      expect(s.trackEntry?.label, 'ليالي السكون — فرقة النور');
      expect(s.playing, isFalse);
      expect(s.preset, SukoonPreset.sunset);
    });

    test('sample presets: 4 of the real 10 visible, 3 pages', () {
      final SukoonLegacySunsetStateV38 s = sukoonLegacySunsetSampleV38();
      expect(s.presetCount, 10);
      expect(s.presetResultCount, 10);
      expect(s.visiblePresetCount, 4);
      expect(s.hiddenPresetCount, 6);
      expect(s.presetPageCount, 3);
      expect(s.effectivePresetPage, 0);
      expect(s.visiblePresets.first, SukoonPreset.sukoon);
      expect(s.visiblePresets, contains(SukoonPreset.sunset));
      expect(s.presetPositionInResults(SukoonPreset.sunset), 3);
      expect(s.hasPreviousPresetPage, isFalse);
      expect(s.hasNextPresetPage, isTrue);
    });

    test('before sunset the hero number counts down, greeting follows', () {
      final SukoonLegacySunsetStateV38 s = sukoonLegacySunsetSampleV38()
          .copyWith(hour: 17, minute: 30);
      expect(s.sunsetDeltaMinutes, -28);
      expect(s.sunsetDeltaAbs, 28);
      expect(s.isAfterSunset, isFalse);
      expect(s.greetingAr, 'مساء السكون');
      expect(
        sukoonLegacySunsetSampleV38().copyWith(hour: 8).greetingAr,
        'صباح السكون',
      );
      expect(
        sukoonLegacySunsetSampleV38().copyWith(hour: 13).greetingAr,
        'نهار السكون',
      );
      expect(
        sukoonLegacySunsetSampleV38().copyWith(hour: 2).greetingAr,
        'ليل السكون',
      );
    });

    test('preset search matches Arabic, English and enum name', () {
      final SukoonLegacySunsetStateV38 base = sukoonLegacySunsetSampleV38();
      expect(base.copyWith(presetQuery: 'غروب').presetResults, <SukoonPreset>[
        SukoonPreset.sunset,
      ]);
      expect(base.copyWith(presetQuery: 'sunset').presetResults, <SukoonPreset>[
        SukoonPreset.sunset,
      ]);
      expect(
        base.copyWith(presetQuery: 'onyxOlive').presetResults,
        <SukoonPreset>[SukoonPreset.onyxOlive],
      );
      final SukoonLegacySunsetStateV38 none = base.copyWith(
        presetQuery: 'مفيش',
        presetPage: 2,
      );
      expect(none.presetResultCount, 0);
      expect(none.presetPageCount, 1);
      expect(none.effectivePresetPage, 0);
      expect(none.visiblePresets, isEmpty);
      expect(none.presetPositionInResults(SukoonPreset.sunset), isNull);
    });

    test('validation refuses impossible clocks and rows', () {
      final SukoonLegacySunsetStateV38 s = sukoonLegacySunsetSampleV38();
      expect(() => s.copyWith(hour: 24), throwsArgumentError);
      expect(() => s.copyWith(minute: 60), throwsArgumentError);
      expect(() => s.copyWith(sunsetHour: -1), throwsArgumentError);
      expect(() => s.copyWith(notificationCount: -1), throwsArgumentError);
      expect(() => s.copyWith(presetPage: -1), throwsArgumentError);
      expect(
        () => s.copyWith(entries: const <SukoonSunsetEntryV38>[]),
        throwsArgumentError,
      );
      expect(() => s.copyWith(selectedEntryId: 'nope'), throwsArgumentError);
      expect(
        () => s.copyWith(
          entries: <SukoonSunsetEntryV38>[s.entries.first, s.entries.first],
        ),
        throwsArgumentError,
      );
    });

    test('JSON round-trip preserves the whole ledger', () {
      final SukoonLegacySunsetStateV38 s = sukoonLegacySunsetSampleV38()
          .copyWith(preset: SukoonPreset.ocean, presetPage: 1, playing: true);
      final Map<String, Object?> json =
          jsonDecode(jsonEncode(s.toJson())) as Map<String, Object?>;
      expect(SukoonLegacySunsetStateV38.fromJson(json), s);
    });

    test('auditInput passes and chrome copy carries no emoji', () {
      final SukoonLegacySunsetStateV38 s = sukoonLegacySunsetSampleV38();
      final SukoonSlopAuditResult result = SukoonSlopAudit.check(s.auditInput);
      expect(result.passed, isTrue, reason: result.summaryAr);
      expect(result.totalPoints, lessThanOrEqualTo(5));
      // Sample status is written beside the sample figures.
      expect(s.copyLines.join('\n'), contains('عيّنة'));
      expect(s.copyLines.join('\n'), contains('٤٤ دقيقة بعد غروب العيّنة'));
      expect(s.copyLines.join('\n'), contains('#C8562B'));
    });
  });

  group('controller mutations and named refusals', () {
    test('select entry and preset; unknown ones refuse by name', () {
      final SukoonLegacySunsetControllerV38 c =
          SukoonLegacySunsetControllerV38();
      expect(
        c.selectEntry('wallet-balance'),
        SukoonLegacySunsetResultV38.entrySelected,
      );
      expect(c.state.selectedEntry?.id, 'wallet-balance');
      expect(
        c.selectEntry('nope'),
        SukoonLegacySunsetResultV38.refusedUnknownEntry,
      );
      expect(c.state.selectedEntry?.id, 'wallet-balance');
      expect(
        c.selectPreset(SukoonPreset.ocean),
        SukoonLegacySunsetResultV38.presetChanged,
      );
      expect(c.state.preset, SukoonPreset.ocean);
      expect(
        c.selectPresetByName('pearl'),
        SukoonLegacySunsetResultV38.presetChanged,
      );
      expect(c.state.preset, SukoonPreset.pearl);
      expect(
        c.selectPresetByName('neon'),
        SukoonLegacySunsetResultV38.refusedUnknownPreset,
      );
      expect(c.state.preset, SukoonPreset.pearl);
      for (final SukoonLegacySunsetResultV38 r
          in SukoonLegacySunsetResultV38.values) {
        expect(r.labelAr, isNotEmpty);
        expect(r.isRefusal, r.name.startsWith('refused'));
      }
      c.dispose();
    });

    test('paging walks 4+4+2 and refuses out of range', () {
      final SukoonLegacySunsetControllerV38 c =
          SukoonLegacySunsetControllerV38();
      expect(
        c.previousPresetPage(),
        SukoonLegacySunsetResultV38.refusedPageOutOfRange,
      );
      expect(c.nextPresetPage(), SukoonLegacySunsetResultV38.pageChanged);
      expect(c.state.visiblePresetCount, 4);
      expect(c.nextPresetPage(), SukoonLegacySunsetResultV38.pageChanged);
      expect(c.state.visiblePresetCount, 2);
      expect(c.state.hiddenPresetCount, 8);
      expect(
        c.nextPresetPage(),
        SukoonLegacySunsetResultV38.refusedPageOutOfRange,
      );
      expect(c.goToPresetPage(0), SukoonLegacySunsetResultV38.pageChanged);
      // A new search returns to page one.
      c.goToPresetPage(2);
      expect(
        c.setPresetQuery('محيط'),
        SukoonLegacySunsetResultV38.queryChanged,
      );
      expect(c.state.effectivePresetPage, 0);
      expect(c.state.presetResults, <SukoonPreset>[SukoonPreset.ocean]);
      expect(c.clearPresetQuery(), SukoonLegacySunsetResultV38.queryChanged);
      expect(c.state.presetResultCount, 10);
      c.dispose();
    });

    test('playback toggles; a ledger without a track refuses', () {
      final SukoonLegacySunsetControllerV38 c =
          SukoonLegacySunsetControllerV38();
      expect(c.togglePlayback(), SukoonLegacySunsetResultV38.playbackToggled);
      expect(c.state.playing, isTrue);
      expect(c.togglePlayback(), SukoonLegacySunsetResultV38.playbackToggled);
      expect(c.state.playing, isFalse);
      c.dispose();

      final SukoonLegacySunsetStateV38 noTrack = sukoonLegacySunsetSampleV38()
          .copyWith(
            entries: <SukoonSunsetEntryV38>[
              for (final SukoonSunsetEntryV38 e
                  in sukoonLegacySunsetSampleV38().entries)
                if (e.kind != SukoonSunsetEntryKindV38.music) e,
            ],
            selectedEntryId: 'weather-cairo',
          );
      final SukoonLegacySunsetControllerV38 c2 =
          SukoonLegacySunsetControllerV38(noTrack);
      expect(c2.togglePlayback(), SukoonLegacySunsetResultV38.refusedNoTrack);
      expect(c2.state.playing, isFalse);
      c2.dispose();
    });

    test('notifications clear once, then refuse by name', () {
      final SukoonLegacySunsetControllerV38 c =
          SukoonLegacySunsetControllerV38();
      expect(c.state.notificationCount, 3);
      expect(
        c.markNotificationsRead(),
        SukoonLegacySunsetResultV38.notificationsCleared,
      );
      expect(c.state.notificationCount, 0);
      expect(
        c.markNotificationsRead(),
        SukoonLegacySunsetResultV38.refusedNoNotifications,
      );
      c.dispose();
    });
  });

  group('widget (dark default, light variant)', () {
    testWidgets('dark renders hero, rows and preset page one', (
      WidgetTester tester,
    ) async {
      await _pumpTall(tester, const SukoonLegacySunsetDarkV38());
      expect(find.text('مساء السكون، من غير غروب مرسوم'), findsOneWidget);
      expect(find.text('٤٤ دقيقة'), findsOneWidget);
      expect(find.textContaining('٦:٤٢ مساءً'), findsWidgets);
      expect(find.text('ليالي السكون — فرقة النور'), findsWidgets);
      expect(
        find.byKey(const ValueKey<String>('v38-sunset-entry-weather-cairo')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('v38-sunset-preset-sunset')),
        findsOneWidget,
      );
      // Page one holds 4 presets; the fifth waits on page two.
      expect(
        find.byKey(const ValueKey<String>('v38-sunset-preset-rose')),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('taps select row/preset, play, clear, page, apply', (
      WidgetTester tester,
    ) async {
      final SukoonLegacySunsetControllerV38 c =
          SukoonLegacySunsetControllerV38();
      final List<String> events = <String>[];
      SukoonPreset? applied;
      await _pumpTall(
        tester,
        SukoonLegacySunsetDarkV38(
          controller: c,
          onApplyPreset: (SukoonPreset p) => applied = p,
          onEventAr: events.add,
        ),
      );

      final Finder wallet = find.byKey(
        const ValueKey<String>('v38-sunset-entry-wallet-balance'),
      );
      await tester.ensureVisible(wallet);
      await tester.tap(wallet);
      await tester.pump();
      expect(c.state.selectedEntryId, 'wallet-balance');

      final Finder play = find.byKey(
        const ValueKey<String>('v38-sunset-playback'),
      );
      await tester.ensureVisible(play);
      await tester.tap(play);
      await tester.pump();
      expect(c.state.playing, isTrue);
      expect(find.textContaining('أوقف ليالي السكون'), findsOneWidget);

      final Finder bell = find.byKey(
        const ValueKey<String>('v38-sunset-notifications'),
      );
      await tester.ensureVisible(bell);
      await tester.tap(bell);
      await tester.pump();
      expect(c.state.notificationCount, 0);
      // Second tap surfaces the named refusal, not a silent no-op.
      await tester.tap(bell);
      await tester.pump();
      expect(events.last, contains('مرفوض'));

      final Finder ocean = find.byKey(
        const ValueKey<String>('v38-sunset-preset-ocean'),
      );
      await tester.ensureVisible(ocean);
      await tester.tap(ocean);
      await tester.pump();
      expect(c.state.preset, SukoonPreset.ocean);

      final Finder next = find.byKey(const ValueKey<String>('v38-sunset-next'));
      await tester.ensureVisible(next);
      await tester.tap(next);
      await tester.pump();
      expect(c.state.effectivePresetPage, 1);
      expect(
        find.byKey(const ValueKey<String>('v38-sunset-preset-rose')),
        findsOneWidget,
      );

      final Finder apply = find.byKey(
        const ValueKey<String>('v38-sunset-apply'),
      );
      await tester.ensureVisible(apply);
      await tester.tap(apply);
      await tester.pump();
      expect(applied, SukoonPreset.ocean);
      expect(tester.takeException(), isNull);
      c.dispose();
    });

    testWidgets('preset search filters rows; empty result is stated', (
      WidgetTester tester,
    ) async {
      final SukoonLegacySunsetControllerV38 c =
          SukoonLegacySunsetControllerV38();
      await _pumpTall(tester, SukoonLegacySunsetDarkV38(controller: c));
      final Finder search = find.byKey(
        const ValueKey<String>('v38-sunset-search'),
      );
      await tester.ensureVisible(search);
      await tester.enterText(search, 'لؤلؤي');
      await tester.pump();
      expect(c.state.presetResults, <SukoonPreset>[SukoonPreset.pearl]);
      expect(
        find.byKey(const ValueKey<String>('v38-sunset-preset-pearl')),
        findsOneWidget,
      );
      await tester.enterText(search, 'مفيش');
      await tester.pump();
      expect(find.text('مفيش مظهر بالاسم ده'), findsOneWidget);
      final Finder clear = find.byKey(
        const ValueKey<String>('v38-sunset-clear-query'),
      );
      await tester.ensureVisible(clear);
      await tester.tap(clear);
      await tester.pump();
      expect(c.state.presetResultCount, 10);
      expect(tester.takeException(), isNull);
      c.dispose();
    });

    testWidgets('light variant renders the same ledger', (
      WidgetTester tester,
    ) async {
      await _pumpTall(tester, const SukoonLegacySunsetDarkV38(dark: false));
      expect(find.text('٤٤ دقيقة'), findsOneWidget);
      expect(find.text('سجل المساء'), findsOneWidget);
      expect(find.text('مظاهر الثيم'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
