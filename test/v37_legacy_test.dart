import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v11/sukoon_emoji.dart';
import 'package:sukoon_ui/src/sukoon/v26/sukoon_anti_slop_v26.dart';
import 'package:sukoon_ui/src/sukoon/v28/sukoon_legacy_subscreens_v28.dart';
import 'package:sukoon_ui/src/sukoon/v37/sukoon_legacy_v37.dart';

// Sukoon UI v37 legacy — the emoji picker (84-emoji-picker.png,
// measured severity 55.135, five findings) recomposed as a
// solid editorial ledger: 18 glyphs per page instead of the
// legacy 88-glyph wall, written category chips with counts
// instead of emoji tab icons, whole-registry search, selected
// ledger strip, recents ledger rows, one primary action
// naming its glyph. Glyphs are content; the chrome copy is
// what auditInput judges, and it carries no emoji. State,
// controller refusals, JSON round-trip, auditInput through
// SukoonSlopAudit.check, tap interactions dark + light.

Widget _host(Widget child, {Size size = const Size(390, 844)}) =>
    Directionality(
      textDirection: TextDirection.rtl,
      child: MediaQuery(
        data: MediaQueryData(size: size),
        child: SizedBox(width: size.width, height: size.height, child: child),
      ),
    );

void main() {
  group('legacy facts and exact helpers', () {
    test('measured legacy severity and projection range are stated', () {
      expect(sukoonLegacyV37Version, '37.0.0');
      expect(SukoonLegacyEmojiSlopV37.legacyFile, '84-emoji-picker.png');
      expect(SukoonLegacyEmojiSlopV37.legacySeverity, 55.135);
      expect(SukoonLegacyEmojiSlopV37.legacyFindings, 5);
      expect(SukoonLegacyEmojiSlopV37.legacyVisibleGlyphs, 88);
      expect(SukoonLegacyEmojiSlopV37.visibleGlyphCap, 18);
      // A colour-glyph grid cannot project to a wallet's ~1.0;
      // the range is the honest claim, still far under 55.135.
      expect(SukoonLegacyEmojiSlopV37.projectedDarkLow, 12.0);
      expect(SukoonLegacyEmojiSlopV37.projectedDarkHigh, 23.0);
      expect(SukoonLegacyEmojiSlopV37.projectedLightLow, 2.0);
      expect(SukoonLegacyEmojiSlopV37.projectedLightHigh, 12.0);
      expect(
        SukoonLegacyEmojiSlopV37.projectedSumDropDarkMid,
        closeTo(37.635, 0.001),
      );
    });

    test('Arabic digits, grouping and tenths are exact', () {
      expect(sukoonLegacyArabicDigitsV37(334), '٣٣٤');
      expect(sukoonLegacyFormatIntArV37(1234), '١٬٢٣٤');
      expect(sukoonLegacyFormatIntArV37(88), '٨٨');
      expect(sukoonLegacyFormatTenthsArV37(551), '٥٥٫١');
      expect(sukoonLegacyFormatTenthsArV37(120), '١٢٫٠');
    });

    test('identity colours are the solid ledger palette', () {
      expect(SukoonLegacyV37Colors.background, const Color(0xFFF3EFE3));
      expect(SukoonLegacyV37Colors.backgroundDark, const Color(0xFF0E1712));
      expect(SukoonLegacyV37Colors.sage, const Color(0xFF33513D));
      expect(SukoonLegacyV37Colors.goldSeed, const Color(0xFFC9A86A));
      expect(SukoonV28Palette.light.passesBodyContrast, isTrue);
      expect(SukoonV28Palette.darkPalette.passesBodyContrast, isTrue);
    });
  });

  group('picker state (density cap, paging, search, recents)', () {
    test('sample: 18 of 88 smileys visible, 204 permille', () {
      final SukoonEmojiPickerStateV37 s = sukoonEmojiPickerSampleV37();
      expect(s.registryCount, 334);
      expect(s.category, SukoonPremiumEmojiCategory.smileys);
      expect(s.resultCount, 88);
      expect(s.visibleGlyphCount, 18);
      expect(s.hiddenGlyphCount, 70);
      expect(s.pageCount, 5);
      expect(s.effectivePage, 0);
      expect(s.visiblePermille, 204);
      expect(s.selectedGlyph?.slug, 'face_with_tears_of_joy');
      expect(s.selectedGlyph?.arabicName, 'وجه بدموع الفرح');
      expect(s.selectedPositionInResults, 5);
      expect(s.recentSlugs, <String>[
        'face_with_tears_of_joy',
        'red_heart',
        'fire',
        'thumbs_up',
      ]);
      expect(s.recentGlyphs.length, 4);
    });

    test('category counts are written facts summing to the registry', () {
      final SukoonEmojiPickerStateV37 s = sukoonEmojiPickerSampleV37();
      int total = 0;
      for (final SukoonPremiumEmojiCategory c
          in SukoonPremiumEmojiCategory.values) {
        total += s.countInCategory(c);
        expect(s.countInCategory(c), greaterThan(0), reason: c.name);
      }
      expect(total, 334);
      expect(s.countInCategory(SukoonPremiumEmojiCategory.flags), 8);
      final SukoonEmojiPickerStateV37 flags = s.copyWith(
        category: SukoonPremiumEmojiCategory.flags,
      );
      expect(flags.pageCount, 1);
      expect(flags.visibleGlyphCount, 8);
      expect(flags.hiddenGlyphCount, 0);
    });

    test('last page shows the remainder, stale pages clamp', () {
      final SukoonEmojiPickerStateV37 s = sukoonEmojiPickerSampleV37()
          .copyWith(page: 4);
      expect(s.visibleGlyphCount, 16);
      expect(s.hasNextPage, isFalse);
      expect(s.hasPreviousPage, isTrue);
      final SukoonEmojiPickerStateV37 stale = sukoonEmojiPickerSampleV37()
          .copyWith(page: 99);
      expect(stale.effectivePage, 4);
      expect(stale.visibleGlyphCount, 16);
    });

    test('search runs over the whole registry by Arabic name', () {
      final SukoonEmojiPickerStateV37 hearts = sukoonEmojiPickerSampleV37()
          .copyWith(query: 'قلب');
      expect(hearts.isSearching, isTrue);
      expect(
        hearts.results.map((SukoonEmoji e) => e.slug),
        contains('red_heart'),
      );
      expect(hearts.visibleGlyphCount, lessThanOrEqualTo(18));
      final SukoonEmojiPickerStateV37 none = sukoonEmojiPickerSampleV37()
          .copyWith(query: 'qqqqzz');
      expect(none.resultCount, 0);
      expect(none.pageCount, 1);
      expect(none.visibleGlyphCount, 0);
      expect(none.visiblePermille, 0);
    });

    test('invalid state is refused at construction', () {
      expect(
        () => SukoonEmojiPickerStateV37(selectedSlug: 'no_such_glyph'),
        throwsArgumentError,
      );
      expect(
        () => SukoonEmojiPickerStateV37(
          recentSlugs: const <String>['fire', 'fire'],
        ),
        throwsArgumentError,
      );
      expect(
        () => SukoonEmojiPickerStateV37(page: -1),
        throwsArgumentError,
      );
      expect(
        () => SukoonEmojiPickerStateV37(
          recentSlugs: const <String>[
            'fire',
            'red_heart',
            'thumbs_up',
            'waving_hand',
            'cat_face',
            'pizza',
            'rocket',
            'crown',
            'grinning_face',
          ],
        ),
        throwsArgumentError,
      );
    });

    test('JSON round-trips exactly', () {
      final SukoonEmojiPickerStateV37 s = sukoonEmojiPickerSampleV37()
          .copyWith(
            category: SukoonPremiumEmojiCategory.food,
            query: 'بيتزا',
            page: 1,
          );
      final SukoonEmojiPickerStateV37 back =
          SukoonEmojiPickerStateV37.fromJson(
            jsonDecode(jsonEncode(s.toJson())) as Map<String, Object?>,
          );
      expect(back, s);
      expect(back.hashCode, s.hashCode);
      expect(jsonEncode(back.toJson()), jsonEncode(s.toJson()));
    });

    test('auditInput passes and chrome copy carries no emoji', () {
      final SukoonEmojiPickerStateV37 s = sukoonEmojiPickerSampleV37();
      final SukoonSlopAuditInput input = s.auditInput;
      final SukoonSlopAuditResult result = SukoonSlopAudit.check(input);
      expect(result.passed, isTrue, reason: result.summaryAr);
      expect(result.totalPoints, lessThanOrEqualTo(5));
      expect(input.accentCount, 1);
      expect(input.functionalGlassCount, 1);
      expect(input.decorativeGlassCount, 0);
      expect(input.gradientCount, 0);
      for (final String line in input.copyLines) {
        expect(SukoonSlopAudit.containsEmoji(line), isFalse, reason: line);
      }
      // Density is judged where it lives: the glyph count.
      expect(s.visibleGlyphCount, SukoonLegacyEmojiSlopV37.visibleGlyphCap);
    });
  });

  group('picker controller (named refusals, recents discipline)', () {
    test('select moves to recents front, deduplicated and capped', () {
      final SukoonEmojiPickerControllerV37 c =
          SukoonEmojiPickerControllerV37();
      addTearDown(c.dispose);
      expect(
        c.selectGlyph('red_heart'),
        SukoonEmojiPickerResultV37.selected,
      );
      expect(c.state.selectedSlug, 'red_heart');
      expect(c.state.recentSlugs.first, 'red_heart');
      expect(
        c.state.recentSlugs.where((String s) => s == 'red_heart').length,
        1,
      );
      expect(
        c.selectGlyph('no_such_glyph'),
        SukoonEmojiPickerResultV37.refusedUnknownGlyph,
      );
      expect(c.state.selectedSlug, 'red_heart');
      for (final String slug in <String>[
        'cat_face',
        'pizza',
        'rocket',
        'crown',
        'grinning_face',
        'waving_hand',
        'fire',
        'thumbs_up',
        'face_with_tears_of_joy',
      ]) {
        expect(c.selectGlyph(slug), SukoonEmojiPickerResultV37.selected);
      }
      expect(c.state.recentSlugs.length, 8);
      expect(c.state.recentSlugs.first, 'face_with_tears_of_joy');
    });

    test('category and query changes return to page one', () {
      final SukoonEmojiPickerControllerV37 c =
          SukoonEmojiPickerControllerV37();
      addTearDown(c.dispose);
      expect(c.goToPage(4), SukoonEmojiPickerResultV37.pageChanged);
      expect(c.state.visibleGlyphCount, 16);
      expect(
        c.nextPage(),
        SukoonEmojiPickerResultV37.refusedPageOutOfRange,
      );
      expect(
        c.selectCategory(SukoonPremiumEmojiCategory.food),
        SukoonEmojiPickerResultV37.categoryChanged,
      );
      expect(c.state.page, 0);
      expect(c.state.query, '');
      expect(c.state.resultCount, 27);
      expect(c.setQuery('قلب'), SukoonEmojiPickerResultV37.queryChanged);
      expect(c.state.isSearching, isTrue);
      expect(c.state.page, 0);
      expect(c.clearQuery(), SukoonEmojiPickerResultV37.queryChanged);
      expect(c.state.isSearching, isFalse);
      expect(
        c.goToPage(-1),
        SukoonEmojiPickerResultV37.refusedPageOutOfRange,
      );
      expect(
        c.previousPage(),
        SukoonEmojiPickerResultV37.refusedPageOutOfRange,
      );
    });

    test('clearing recents keeps the selection; insertion refuses empty',
        () {
      final SukoonEmojiPickerControllerV37 c =
          SukoonEmojiPickerControllerV37();
      addTearDown(c.dispose);
      expect(
        c.clearRecents(),
        SukoonEmojiPickerResultV37.recentsCleared,
      );
      expect(c.state.recentSlugs, isEmpty);
      expect(c.state.selectedSlug, 'face_with_tears_of_joy');
      final (SukoonEmojiPickerResultV37 ok, SukoonEmoji? glyph) =
          c.insertionCandidate();
      expect(ok, SukoonEmojiPickerResultV37.selected);
      expect(glyph?.slug, 'face_with_tears_of_joy');

      final SukoonEmojiPickerControllerV37 empty =
          SukoonEmojiPickerControllerV37(SukoonEmojiPickerStateV37());
      addTearDown(empty.dispose);
      final (SukoonEmojiPickerResultV37 refused, SukoonEmoji? none) =
          empty.insertionCandidate();
      expect(refused, SukoonEmojiPickerResultV37.refusedNoSelection);
      expect(refused.isRefusal, isTrue);
      expect(none, isNull);
    });
  });

  group('interactive widget (tap drives state, dark + light)', () {
    Future<void> scrollTo(WidgetTester tester, Finder finder) async {
      for (int i = 0; i < 24 && finder.evaluate().isEmpty; i++) {
        await tester.drag(find.byType(ListView).first, const Offset(0, -520));
        await tester.pumpAndSettle();
      }
      expect(finder, findsWidgets);
      await tester.ensureVisible(finder.first);
      await tester.pumpAndSettle();
    }

    testWidgets('dark: select, page, search, insert', (
      WidgetTester tester,
    ) async {
      final SukoonEmojiPickerControllerV37 c =
          SukoonEmojiPickerControllerV37();
      addTearDown(c.dispose);
      final List<String> inserted = <String>[];
      await tester.pumpWidget(
        _host(
          SukoonLegacyEmojiPickerV37(
            controller: c,
            onInsert: (SukoonEmoji e) => inserted.add(e.slug),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('رمزًا في الصفحة'), findsWidgets);
      expect(find.textContaining('وجه بدموع الفرح'), findsWidgets);

      final Finder cell = find.byKey(
        const ValueKey<String>('v37-emoji-cell-grinning_face'),
      );
      await scrollTo(tester, cell);
      await tester.tap(cell);
      await tester.pumpAndSettle();
      expect(c.state.selectedSlug, 'grinning_face');
      expect(c.state.recentSlugs.first, 'grinning_face');

      final Finder next = find.byKey(const ValueKey<String>('v37-emoji-next'));
      await scrollTo(tester, next);
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(c.state.effectivePage, 1);
      expect(find.textContaining('صفحة ٢ من ٥'), findsWidgets);

      final Finder search = find.byKey(
        const ValueKey<String>('v37-emoji-search'),
      );
      await tester.drag(find.byType(ListView).first, const Offset(0, 1200));
      await tester.pumpAndSettle();
      await scrollTo(tester, search);
      await tester.enterText(search, 'قلب');
      await tester.pumpAndSettle();
      expect(c.state.query, 'قلب');
      expect(c.state.isSearching, isTrue);
      expect(c.state.page, 0);

      final Finder clear = find.byKey(
        const ValueKey<String>('v37-emoji-clear-query'),
      );
      await tester.tap(clear);
      await tester.pumpAndSettle();
      expect(c.state.query, '');

      final Finder insert = find.byKey(
        const ValueKey<String>('v37-emoji-insert'),
      );
      await scrollTo(tester, insert);
      await tester.tap(insert);
      await tester.pumpAndSettle();
      expect(inserted, <String>['grinning_face']);
    });

    testWidgets('light: category chip and recent row select', (
      WidgetTester tester,
    ) async {
      final SukoonEmojiPickerControllerV37 c =
          SukoonEmojiPickerControllerV37();
      addTearDown(c.dispose);
      await tester.pumpWidget(
        _host(SukoonLegacyEmojiPickerV37(controller: c, dark: false)),
      );
      await tester.pumpAndSettle();

      final Finder food = find.byKey(
        const ValueKey<String>('v37-emoji-cat-food'),
      );
      await tester.ensureVisible(food);
      await tester.pumpAndSettle();
      await tester.tap(food);
      await tester.pumpAndSettle();
      expect(c.state.category, SukoonPremiumEmojiCategory.food);
      expect(c.state.resultCount, 27);
      expect(find.textContaining('الطعام والشراب'), findsWidgets);

      final Finder recent = find.byKey(
        const ValueKey<String>('v37-emoji-recent-red_heart'),
      );
      await scrollTo(tester, recent);
      await tester.tap(recent);
      await tester.pumpAndSettle();
      expect(c.state.selectedSlug, 'red_heart');
      expect(c.state.recentSlugs.first, 'red_heart');
    });
  });
}
