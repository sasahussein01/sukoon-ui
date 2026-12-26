import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v26/sukoon_anti_slop_v26.dart';
import 'package:sukoon_ui/src/sukoon/v26/sukoon_project_gen_v26.dart';
import 'package:sukoon_ui/src/sukoon/v28/sukoon_project_deflate_v28.dart';
import 'package:sukoon_ui/src/sukoon/v30/sukoon_templates_v30.dart';
import 'package:sukoon_ui/src/sukoon/v31/sukoon_templates_v31.dart';
import 'package:sukoon_ui/src/sukoon/v32/sukoon_templates_v32.dart';
import 'package:sukoon_ui/src/sukoon/v33/sukoon_templates_v33.dart';
import 'package:sukoon_ui/src/sukoon/v34/sukoon_templates_v34.dart';
import 'package:sukoon_ui/src/sukoon/v35/sukoon_templates_v35.dart';
import 'package:sukoon_ui/src/sukoon/v36/sukoon_templates_v36.dart';
import 'package:sukoon_ui/src/sukoon/v37/sukoon_kits_v37.dart';
import 'package:sukoon_ui/src/sukoon/v37/sukoon_templates_v37.dart';

// Sukoon UI v37 — social travel / language learning / kitchen
// kits and templates (kits nineteen to twenty-one). Group
// expenses in integer piastres with zero-sum balances and a
// settlement that zeroes them, Leitner cards with retention
// permille and box shares summing to 10000, recipes and a
// pantry in whole grams with scaled/missing grams derived.
// Templates: complete deterministic 22-file projects pinned
// to v37.0.0, deflate ZIP round-trip, the twenty-one-kit map
// registry cross-checked against the real v30–v37 template
// catalogues (21/21, previous 18/18, earlier 15/15 and
// earliest 12/12 stated), pre-publish v37 (layered on v36)
// catching planted secrets / stale refs / vague domains, and
// the APK smoke model never claiming a built APK it did not
// build. JSON round-trips, auditInput re-verified through
// SukoonSlopAudit.check, tap interactions light + dark.

Widget _host(Widget child, {Size size = const Size(390, 844)}) =>
    Directionality(
      textDirection: TextDirection.rtl,
      child: MediaQuery(
        data: MediaQueryData(size: size),
        child: SizedBox(width: size.width, height: size.height, child: child),
      ),
    );

void main() {
  group('exact helpers (permille, money, grams, streaks)', () {
    test('permille floors and formats in Arabic', () {
      expect(sukoonKitsV37Version, '37.0.0');
      expect(sukoonPermilleV37(874775, 2000000), 437);
      expect(sukoonPermilleV37(69, 89), 775);
      expect(sukoonPermilleV37(2, 3), 666);
      expect(sukoonPermilleV37(5, 0), 0);
      expect(sukoonFormatPermilleArV37(437), '٤٣٫٧٪');
      expect(sukoonBasisPointSharesV37(<int>[1, 1, 1]), <int>[
        3334,
        3333,
        3333,
      ]);
      expect(sukoonCeilDivV37(450, 4), 113);
      expect(sukoonCeilDivV37(400, 4), 100);
    });

    test('piastres and grams format exactly, sign included', () {
      expect(sukoonFormatPiastresArV37(874775), '٨٬٧٤٧٫٧٥ ج.م');
      expect(sukoonFormatPiastresArV37(-36217), '-٣٦٢٫١٧ ج.م');
      expect(sukoonFormatPiastresArV37(480000), '٤٬٨٠٠ ج.م');
      expect(sukoonFormatPiastresArV37(5), '٠٫٠٥ ج.م');
      expect(sukoonFormatPiastresArV37(0), '٠ ج.م');
      expect(sukoonFormatGramsArV37(650), '٦٥٠ جم');
      expect(sukoonFormatGramsArV37(1800), '١٫٨ كجم');
      expect(sukoonFormatGramsArV37(1250), '١٫٢٥ كجم');
      expect(sukoonFormatGramsArV37(1001), '١٫٠٠١ كجم');
      expect(sukoonFormatGramsArV37(2000), '٢ كجم');
    });

    test('streaks and kit kinds name the three new domains', () {
      expect(sukoonCurrentStreakV37(<int>{0, 1, 2, 3, 5, 6}), 4);
      expect(sukoonLongestStreakV37(<int>{0, 1, 2, 3, 5, 6}), 4);
      expect(SukoonKitKindV37.values, hasLength(3));
      expect(
        SukoonKitKindV37.values.map((SukoonKitKindV37 k) => k.kitId).toList(),
        <String>['social-travel', 'language-learning', 'kitchen'],
      );
      expect(SukoonKitKindV37.socialTravel.labelAr, 'السفر الجماعي');
      expect(SukoonKitKindV37.kitchen.noteAr, contains('جرام'));
    });
  });

  group('social travel state (piastres, zero-sum, settlement)', () {
    test('sample: budget, categories and itinerary derived exactly', () {
      final SukoonSocialTravelStateV37 s = sukoonSocialTravelSampleV37();
      expect(s.memberCount, 4);
      expect(s.expenseCount, 6);
      expect(s.totalSpentPiastres, 874775);
      expect(s.budgetPiastres, 2000000);
      expect(s.remainingBudgetPiastres, 1125225);
      expect(s.overBudgetPiastres, 0);
      expect(s.budgetPermille, 437);
      expect(s.averageSpentPerMemberPiastres, 218693);
      expect(
        s.categoryTotalPiastres(SukoonTripExpenseCategoryV37.stay),
        480000,
      );
      expect(
        s.categoryTotalPiastres(SukoonTripExpenseCategoryV37.food),
        199275,
      );
      expect(s.categoryShareBasisPoints, <int>[5487, 2278, 1029, 1206, 0]);
      expect(
        s.categoryShareBasisPoints.fold<int>(0, (int a, int b) => a + b),
        10000,
      );
      expect(s.doneStopCount, 3);
      expect(s.doneStopMinutes, 390);
      expect(s.plannedStopMinutes, 840);
      expect(s.itineraryPermille, 464);
    });

    test('equal splits hand remainder piastres out in member order', () {
      final SukoonSocialTravelStateV37 s = sukoonSocialTravelSampleV37();
      final SukoonTripExpenseV37 dinner = s.expenseById('e2')!;
      // 126050 على ثلاثة: 42017 و42017 و42016 بترتيب الأعضاء.
      expect(s.shareOfPiastres(dinner, 'ahmed'), 42017);
      expect(s.shareOfPiastres(dinner, 'sara'), 42017);
      expect(s.shareOfPiastres(dinner, 'mona'), 42016);
      expect(s.shareOfPiastres(dinner, 'karim'), 0);
      // كل مصروف أنصبته بتجمع مبلغه بالقرش.
      for (final SukoonTripExpenseV37 e in s.expenses) {
        final int sum = s.members.fold<int>(
          0,
          (int a, SukoonTripMemberV37 m) => a + s.shareOfPiastres(e, m.id),
        );
        expect(sum, e.amountPiastres, reason: e.id);
      }
    });

    test('balances sum to zero and settlement zeroes them all', () {
      final SukoonSocialTravelStateV37 s = sukoonSocialTravelSampleV37();
      expect(s.paidByPiastres('ahmed'), 553225);
      expect(s.owedByPiastres('ahmed'), 223926);
      expect(s.balanceOfPiastres('ahmed'), 329299);
      expect(s.balanceOfPiastres('sara'), -36217);
      expect(s.balanceOfPiastres('mona'), -133924);
      expect(s.balanceOfPiastres('karim'), -159158);
      expect(s.balanceSumPiastres, 0);
      expect(s.creditorCount, 1);
      expect(s.debtorCount, 3);
      expect(s.settledMemberCount, 0);
      final List<SukoonSettlementTransferV37> t = s.settlementTransfers;
      expect(t, hasLength(3));
      expect(t[0].fromId, 'karim');
      expect(t[0].toId, 'ahmed');
      expect(t[0].amountPiastres, 159158);
      expect(t[1].fromId, 'mona');
      expect(t[1].amountPiastres, 133924);
      expect(t[2].fromId, 'sara');
      expect(t[2].amountPiastres, 36217);
      expect(s.settlementTotalPiastres, 329299);
      // تطبيق التحويلات بيصفّر كل رصيد.
      final Map<String, int> work = Map<String, int>.of(s.balancesPiastres);
      for (final SukoonSettlementTransferV37 x in t) {
        work[x.fromId] = work[x.fromId]! + x.amountPiastres;
        work[x.toId] = work[x.toId]! - x.amountPiastres;
      }
      expect(work.values.every((int v) => v == 0), isTrue);
    });

    test('privacy note is honest: no money moved, no location', () {
      final SukoonSocialTravelStateV37 s = sukoonSocialTravelSampleV37();
      expect(s.privacyNoteAr, contains('مش بينقل فلوس'));
      expect(s.privacyNoteAr, contains('مش بيشارك موقع'));
      expect(s.copyLines.join('\n'), contains('مش بيشارك موقع'));
    });

    test('controller: add, remove, toggle, refusals named', () {
      final SukoonSocialTravelControllerV37 c =
          SukoonSocialTravelControllerV37();
      addTearDown(c.dispose);
      final SukoonTripExpenseV37 extra = SukoonTripExpenseV37(
        id: 'e7',
        labelAr: 'قهوة على الكورنيش',
        payerId: 'mona',
        amountPiastres: 10001,
        participantIds: const <String>['mona', 'karim'],
        category: SukoonTripExpenseCategoryV37.food,
        daysAgo: 0,
      );
      expect(c.addExpense(extra), SukoonSocialTravelResultV37.expenseAdded);
      expect(c.state.totalSpentPiastres, 884776);
      expect(c.state.balanceSumPiastres, 0);
      // 10001 على اتنين: منى 5001 وكريم 5000 بترتيب الأعضاء.
      expect(c.state.shareOfPiastres(extra, 'mona'), 5001);
      expect(c.state.shareOfPiastres(extra, 'karim'), 5000);
      expect(
        c.addExpense(extra),
        SukoonSocialTravelResultV37.refusedDuplicateId,
      );
      expect(
        c.addExpense(
          SukoonTripExpenseV37(
            id: 'e8',
            labelAr: 'مصروف غلط',
            payerId: 'ghost',
            amountPiastres: 100,
            participantIds: const <String>['mona'],
            category: SukoonTripExpenseCategoryV37.other,
            daysAgo: 0,
          ),
        ),
        SukoonSocialTravelResultV37.refusedUnknownMember,
      );
      expect(
        c.addExpense(
          SukoonTripExpenseV37(
            id: 'e9',
            labelAr: 'مصروف صفر',
            payerId: 'mona',
            amountPiastres: 0,
            participantIds: const <String>['mona'],
            category: SukoonTripExpenseCategoryV37.other,
            daysAgo: 0,
          ),
        ),
        SukoonSocialTravelResultV37.refusedInvalidAmount,
      );
      expect(
        c.addExpense(
          SukoonTripExpenseV37(
            id: 'e10',
            labelAr: 'مصروف وحيد',
            payerId: 'mona',
            amountPiastres: 100,
            participantIds: const <String>[],
            category: SukoonTripExpenseCategoryV37.other,
            daysAgo: 0,
          ),
        ),
        SukoonSocialTravelResultV37.refusedNoParticipants,
      );
      expect(c.toggleStop('s4'), SukoonSocialTravelResultV37.stopToggled);
      expect(c.state.doneStopCount, 4);
      expect(c.state.itineraryPermille, 607);
      expect(
        c.toggleStop('nope'),
        SukoonSocialTravelResultV37.refusedUnknownStop,
      );
      expect(c.removeExpense('e7'), SukoonSocialTravelResultV37.expenseRemoved);
      expect(c.state.totalSpentPiastres, 874775);
      expect(
        c.removeExpense('e7'),
        SukoonSocialTravelResultV37.refusedUnknownExpense,
      );
      expect(
        c.addMember(const SukoonTripMemberV37(id: 'omar', nameAr: 'عمر')),
        SukoonSocialTravelResultV37.memberAdded,
      );
      expect(c.state.balanceOfPiastres('omar'), 0);
      expect(
        c.addMember(const SukoonTripMemberV37(id: 'omar', nameAr: 'عمر')),
        SukoonSocialTravelResultV37.refusedDuplicateId,
      );
      expect(
        SukoonSocialTravelResultV37.refusedUnknownMember.isRefusal,
        isTrue,
      );
      expect(SukoonSocialTravelResultV37.expenseAdded.isRefusal, isFalse);
    });

    test('invalid ledgers are refused at construction', () {
      expect(
        () => SukoonSocialTravelStateV37(
          destinationAr: 'مكان',
          members: const <SukoonTripMemberV37>[],
        ),
        throwsArgumentError,
      );
      expect(
        () => SukoonSocialTravelStateV37(
          destinationAr: 'مكان',
          members: const <SukoonTripMemberV37>[
            SukoonTripMemberV37(id: 'a', nameAr: 'أ'),
            SukoonTripMemberV37(id: 'a', nameAr: 'ب'),
          ],
        ),
        throwsArgumentError,
      );
      expect(
        () => SukoonSocialTravelStateV37(
          destinationAr: 'مكان',
          members: const <SukoonTripMemberV37>[
            SukoonTripMemberV37(id: 'a', nameAr: 'أ'),
          ],
          expenses: <SukoonTripExpenseV37>[
            SukoonTripExpenseV37(
              id: 'x',
              labelAr: 'غلط',
              payerId: 'ghost',
              amountPiastres: 100,
              participantIds: const <String>['a'],
              category: SukoonTripExpenseCategoryV37.other,
              daysAgo: 0,
            ),
          ],
        ),
        throwsArgumentError,
      );
      expect(
        () => SukoonSocialTravelStateV37(
          destinationAr: 'مكان',
          members: const <SukoonTripMemberV37>[
            SukoonTripMemberV37(id: 'a', nameAr: 'أ'),
          ],
          stops: const <SukoonTripStopV37>[
            SukoonTripStopV37(
              id: 's',
              labelAr: 'بره الرحلة',
              dayOffset: 5,
              plannedMinutes: 30,
              done: false,
            ),
          ],
          tripDays: 2,
        ),
        throwsArgumentError,
      );
    });
  });

  group('language state (Leitner, retention, sessions)', () {
    test('sample: due, boxes, retention and mastery exact', () {
      final SukoonLanguageLearningStateV37 s =
          sukoonLanguageLearningSampleV37();
      expect(s.cardCount, 12);
      expect(s.dueCount, 8);
      expect(s.overdueCount, 5);
      expect(s.masteredCount, 2);
      expect(s.masteredPermille, 166);
      expect(s.boxCounts, <int>[2, 2, 3, 3, 2]);
      expect(s.boxShareBasisPoints, <int>[1667, 1667, 2500, 2500, 1666]);
      expect(
        s.boxShareBasisPoints.fold<int>(0, (int a, int b) => a + b),
        10000,
      );
      expect(s.totalReviews, 89);
      expect(s.totalCorrectReviews, 69);
      expect(s.retentionPermille, 775);
      expect(s.boxTotal, 37);
      expect(s.weightedMasteryPermille, 616);
      expect(s.nextDueInDays, 0);
      // طابور المراجعة: الأكثر تأخيرًا الأول.
      expect(s.dueCards.first.id, 'c7');
      expect(
        s.dueCards.map((SukoonLanguageCardV37 c) => c.id).toList(),
        <String>['c7', 'c1', 'c12', 'c10', 'c4', 'c3', 'c5', 'c9'],
      );
      expect(sukoonNextIntervalDaysV37(1), 1);
      expect(sukoonNextIntervalDaysV37(5), 15);
      expect(sukoonLeitnerIntervalDaysV37, <int>[1, 2, 4, 7, 15]);
    });

    test('sessions: goal, accuracy, streak counted from record', () {
      final SukoonLanguageLearningStateV37 s =
          sukoonLanguageLearningSampleV37();
      expect(s.sessionCount, 6);
      expect(s.studyMinutesTotal, 120);
      expect(s.todayMinutes, 25);
      expect(s.dailyGoalPermille, 833);
      expect(s.totalAnswers, 101);
      expect(s.totalCorrectAnswers, 88);
      expect(s.sessionAccuracyPermille, 871);
      expect(s.currentStreak, 4);
      expect(s.longestStreak, 4);
      expect(s.honestyNoteAr, contains('مش مستوى لغة معتمد'));
      expect(s.copyLines.join('\n'), contains('مش وعد بطلاقة'));
    });

    test('controller: review promotes, wrong resets, early refused', () {
      final SukoonLanguageLearningControllerV37 c =
          SukoonLanguageLearningControllerV37();
      addTearDown(c.dispose);
      expect(
        c.reviewCard('c3', correct: true),
        SukoonLanguageResultV37.reviewedCorrect,
      );
      final SukoonLanguageCardV37 c3 = c.state.cardById('c3')!;
      expect(c3.box, 5);
      expect(c3.dueInDays, 15);
      expect(c3.reviews, 11);
      expect(c3.correctReviews, 9);
      expect(c.state.dueCount, 7);
      expect(c.state.masteredCount, 3);
      expect(
        c.reviewCard('c9', correct: false),
        SukoonLanguageResultV37.reviewedWrong,
      );
      final SukoonLanguageCardV37 c9 = c.state.cardById('c9')!;
      expect(c9.box, 1);
      expect(c9.dueInDays, 1);
      expect(c9.reviews, 3);
      expect(c9.correctReviews, 1);
      // بطاقة لسه مش مستحقة: الرفض بالاسم والسجل ما يتغيرش.
      final int reviewsBefore = c.state.totalReviews;
      expect(
        c.reviewCard('c2', correct: true),
        SukoonLanguageResultV37.refusedCardNotDue,
      );
      expect(c.state.totalReviews, reviewsBefore);
      expect(
        c.reviewCard('nope', correct: true),
        SukoonLanguageResultV37.refusedUnknownCard,
      );
      expect(
        c.addCard(
          const SukoonLanguageCardV37(
            id: 'c13',
            word: 'garden',
            meaningAr: 'حديقة',
            box: 1,
            dueInDays: 0,
            reviews: 0,
            correctReviews: 0,
          ),
        ),
        SukoonLanguageResultV37.cardAdded,
      );
      expect(c.state.cardCount, 13);
      expect(
        c.addCard(
          const SukoonLanguageCardV37(
            id: 'c13',
            word: 'garden',
            meaningAr: 'حديقة',
            box: 1,
            dueInDays: 0,
            reviews: 0,
            correctReviews: 0,
          ),
        ),
        SukoonLanguageResultV37.refusedDuplicateId,
      );
      expect(
        c.addCard(
          const SukoonLanguageCardV37(
            id: 'c14',
            word: 'bad',
            meaningAr: 'غلط',
            box: 9,
            dueInDays: 0,
            reviews: 0,
            correctReviews: 0,
          ),
        ),
        SukoonLanguageResultV37.refusedInvalidCard,
      );
      expect(
        c.recordSession(
          const SukoonStudySessionV37(
            id: 'st7',
            labelAr: 'جلسة إضافية',
            daysAgo: 0,
            minutes: 5,
            correctAnswers: 4,
            totalAnswers: 5,
          ),
        ),
        SukoonLanguageResultV37.sessionRecorded,
      );
      expect(c.state.todayMinutes, 30);
      expect(c.state.dailyGoalPermille, 1000);
      expect(
        c.recordSession(
          const SukoonStudySessionV37(
            id: 'st8',
            labelAr: 'جلسة غلط',
            daysAgo: 0,
            minutes: 5,
            correctAnswers: 9,
            totalAnswers: 5,
          ),
        ),
        SukoonLanguageResultV37.refusedInvalidSession,
      );
    });

    test('invalid ledgers are refused at construction', () {
      expect(
        () => SukoonLanguageLearningStateV37(
          languageLabelAr: 'لغة',
          cards: const <SukoonLanguageCardV37>[
            SukoonLanguageCardV37(
              id: 'x',
              word: 'w',
              meaningAr: 'م',
              box: 6,
              dueInDays: 0,
              reviews: 0,
              correctReviews: 0,
            ),
          ],
        ),
        throwsArgumentError,
      );
      expect(
        () => SukoonLanguageLearningStateV37(
          languageLabelAr: 'لغة',
          cards: const <SukoonLanguageCardV37>[
            SukoonLanguageCardV37(
              id: 'x',
              word: 'w',
              meaningAr: 'م',
              box: 1,
              dueInDays: 0,
              reviews: 2,
              correctReviews: 3,
            ),
          ],
        ),
        throwsArgumentError,
      );
      expect(
        () => SukoonLanguageLearningStateV37(
          languageLabelAr: 'لغة',
          cards: const <SukoonLanguageCardV37>[],
          dailyGoalMinutes: 0,
        ),
        throwsArgumentError,
      );
    });
  });

  group('kitchen state (grams, pantry, shopping)', () {
    test('sample: pantry, expiry bands and cookable exact', () {
      final SukoonKitchenStateV37 s = sukoonKitchenSampleV37();
      expect(s.recipeCount, 4);
      expect(s.pantryCount, 10);
      expect(s.pantryGramsTotal, 7390);
      expect(s.lowStockCount, 4);
      expect(
        s.lowStockItems.map((SukoonPantryItemV37 p) => p.id).toList(),
        <String>['oil', 'milk', 'eggs', 'cheese'],
      );
      expect(s.expiredCount, 1);
      expect(s.expiringSoonCount, 2);
      expect(s.expiryBandCounts, <int>[1, 2, 2, 5]);
      expect(s.expiryShareBasisPoints, <int>[1000, 2000, 2000, 5000]);
      expect(
        s.expiryShareBasisPoints.fold<int>(0, (int a, int b) => a + b),
        10000,
      );
      expect(s.cookableRecipeCount, 3);
      expect(s.cookablePermille, 750);
      expect(s.cookedTotal, 21);
      expect(s.favoriteCount, 2);
      expect(s.averageRecipeMinutes, 46);
      expect(s.expiryHonestyAr, contains('مش بيحكم على سلامة الأكل'));
    });

    test('scaled and missing grams are exact ceiling math', () {
      final SukoonKitchenStateV37 s = sukoonKitchenSampleV37();
      final SukoonRecipeV37 chicken = s.recipeById('chicken-rice')!;
      // بصل 150 جم لأربعة حصص يبقى 113 لثلاثة (سقف 112.5).
      expect(chicken.scaledGrams(chicken.ingredients[2], 3), 113);
      expect(s.recipeById('koshari')!.scaledTotalGrams(4), 1260);
      expect(s.recipeById('koshari')!.scaledTotalGrams(8), 2520);
      final SukoonRecipeV37 omelette = s.recipeById('omelette')!;
      expect(s.missingGramsFor(omelette), 80);
      expect(s.missingGramsByItem(omelette)['eggs'], 60);
      expect(s.missingGramsByItem(omelette)['cheese'], 20);
      expect(s.canCookPermille(omelette), 500);
      expect(s.canCook(omelette), isFalse);
      // فراخ وأرز لثمانية: ناقص فراخ 400 جم.
      expect(s.missingGramsFor(chicken, servings: 8), 400);
      expect(s.canCookPermille(chicken, servings: 8), 750);
      // قائمة التسوق: بيض ٦٠ وزيت ٣٠ وجبنة ٢٠، الأكبر أولًا.
      expect(s.shoppingItemCount, 3);
      expect(s.shoppingMissingGrams, 110);
      expect(s.shoppingList[0].itemId, 'eggs');
      expect(s.shoppingList[0].neededGrams, 240);
      expect(s.shoppingList[0].onHandGrams, 180);
      expect(s.shoppingList[1].itemId, 'oil');
      expect(s.shoppingList[1].missingGrams, 30);
      expect(s.shoppingList[2].itemId, 'cheese');
      expect(s.shoppingList[2].missingGrams, 20);
    });

    test('controller: cook deducts, short stock refused, restock', () {
      final SukoonKitchenControllerV37 c = SukoonKitchenControllerV37();
      addTearDown(c.dispose);
      expect(c.cookRecipe('koshari'), SukoonKitchenResultV37.cooked);
      expect(c.state.pantryById('rice')!.gramsOnHand, 1400);
      expect(c.state.pantryById('oil')!.gramsOnHand, 40);
      expect(c.state.recipeById('koshari')!.cookedCount, 7);
      // كشري تاني: الزيت 40 والمحتاج 60، رفض بالاسم.
      expect(
        c.cookRecipe('koshari'),
        SukoonKitchenResultV37.refusedInsufficientStock,
      );
      expect(c.state.pantryById('rice')!.gramsOnHand, 1400);
      expect(
        c.cookRecipe('omelette'),
        SukoonKitchenResultV37.refusedInsufficientStock,
      );
      expect(c.cookRecipe('nope'), SukoonKitchenResultV37.refusedUnknownRecipe);
      expect(
        c.cookRecipe('flatbread', servings: 0),
        SukoonKitchenResultV37.refusedInvalidServings,
      );
      expect(c.restock('eggs', 500), SukoonKitchenResultV37.restocked);
      expect(c.state.pantryById('eggs')!.gramsOnHand, 680);
      expect(c.restock('cheese', 500), SukoonKitchenResultV37.restocked);
      expect(c.cookRecipe('omelette'), SukoonKitchenResultV37.cooked);
      expect(c.state.pantryById('eggs')!.gramsOnHand, 440);
      expect(
        c.restock('ghost', 100),
        SukoonKitchenResultV37.refusedUnknownItem,
      );
      expect(c.restock('eggs', 0), SukoonKitchenResultV37.refusedInvalidGrams);
      expect(
        c.toggleFavorite('flatbread'),
        SukoonKitchenResultV37.favoriteToggled,
      );
      expect(c.state.favoriteCount, 3);
      expect(
        c.addPantryItem(
          const SukoonPantryItemV37(
            id: 'salt',
            labelAr: 'ملح',
            gramsOnHand: 250,
            expiresInDays: 180,
            minGrams: 100,
          ),
        ),
        SukoonKitchenResultV37.itemAdded,
      );
      expect(
        c.addPantryItem(
          const SukoonPantryItemV37(
            id: 'salt',
            labelAr: 'ملح',
            gramsOnHand: 250,
            expiresInDays: 180,
            minGrams: 100,
          ),
        ),
        SukoonKitchenResultV37.refusedDuplicateId,
      );
    });

    test('invalid ledgers are refused at construction', () {
      expect(
        () => SukoonKitchenStateV37(
          recipes: <SukoonRecipeV37>[
            SukoonRecipeV37(
              id: 'r',
              labelAr: 'وصفة',
              noteAr: 'ن',
              baseServings: 2,
              prepMinutes: 5,
              cookMinutes: 5,
              ingredients: const <SukoonRecipeIngredientV37>[
                SukoonRecipeIngredientV37(pantryItemId: 'ghost', grams: 100),
              ],
              cookedCount: 0,
              favorite: false,
            ),
          ],
          pantry: const <SukoonPantryItemV37>[],
        ),
        throwsArgumentError,
      );
      expect(
        () => SukoonKitchenStateV37(
          recipes: const <SukoonRecipeV37>[],
          pantry: const <SukoonPantryItemV37>[
            SukoonPantryItemV37(
              id: 'x',
              labelAr: 'صنف',
              gramsOnHand: -5,
              expiresInDays: 3,
              minGrams: 0,
            ),
          ],
        ),
        throwsArgumentError,
      );
    });
  });

  group('JSON round-trips and audit', () {
    test('all three states survive JSON exactly', () {
      final SukoonSocialTravelStateV37 trip = sukoonSocialTravelSampleV37();
      expect(
        SukoonSocialTravelStateV37.fromJson(
          jsonDecode(jsonEncode(trip.toJson())) as Map<String, Object?>,
        ),
        trip,
      );
      final SukoonLanguageLearningStateV37 lang =
          sukoonLanguageLearningSampleV37();
      expect(
        SukoonLanguageLearningStateV37.fromJson(
          jsonDecode(jsonEncode(lang.toJson())) as Map<String, Object?>,
        ),
        lang,
      );
      final SukoonKitchenStateV37 kitchen = sukoonKitchenSampleV37();
      expect(
        SukoonKitchenStateV37.fromJson(
          jsonDecode(jsonEncode(kitchen.toJson())) as Map<String, Object?>,
        ),
        kitchen,
      );
      expect(SukoonSocialTravelStateV37.demo(), trip);
      expect(SukoonLanguageLearningStateV37.demo(), lang);
      expect(SukoonKitchenStateV37.demo(), kitchen);
    });

    test('auditInput passes SukoonSlopAudit for all three kits', () {
      final List<SukoonSlopAuditInput> inputs = <SukoonSlopAuditInput>[
        sukoonSocialTravelSampleV37().auditInput,
        sukoonLanguageLearningSampleV37().auditInput,
        sukoonKitchenSampleV37().auditInput,
      ];
      for (final SukoonSlopAuditInput input in inputs) {
        final SukoonSlopAuditResult result = SukoonSlopAudit.check(input);
        expect(result.passed, isTrue, reason: result.summaryAr);
        expect(result.totalPoints, lessThanOrEqualTo(5));
        for (final String line in input.copyLines) {
          expect(SukoonSlopAudit.containsEmoji(line), isFalse, reason: line);
        }
      }
    });
  });

  group('interactive widgets (tap updates state, light + dark)', () {
    Future<void> scrollTo(WidgetTester tester, Finder finder) async {
      for (int i = 0; i < 24 && finder.evaluate().isEmpty; i++) {
        await tester.drag(find.byType(ListView).first, const Offset(0, -520));
        await tester.pumpAndSettle();
      }
      expect(finder, findsWidgets);
      await tester.ensureVisible(finder.first);
      await tester.pumpAndSettle();
    }

    testWidgets('social travel: toggle stop and add sample expense', (
      WidgetTester tester,
    ) async {
      final SukoonSocialTravelControllerV37 c =
          SukoonSocialTravelControllerV37();
      addTearDown(c.dispose);
      final List<String> events = <String>[];
      await tester.pumpWidget(
        _host(SukoonSocialTravelKitV37(controller: c, onEventAr: events.add)),
      );
      expect(find.textContaining('رحلة الأقصر'), findsWidgets);
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v37-trip-stop-toggle-s4')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('v37-trip-stop-toggle-s4')),
      );
      await tester.pumpAndSettle();
      expect(c.state.doneStopCount, 4);
      await scrollTo(tester, find.textContaining('مش بيشارك موقع'));
      expect(find.textContaining('مش بيشارك موقع'), findsWidgets);
      await scrollTo(tester, find.textContaining('ضيف مصروف تجريبي'));
      await tester.tap(find.textContaining('ضيف مصروف تجريبي'));
      await tester.pumpAndSettle();
      expect(c.state.expenseCount, 7);
      expect(c.state.totalSpentPiastres, 884775);
      expect(c.state.balanceSumPiastres, 0);
      expect(events, isNotEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('language dark: answer correct and wrong', (
      WidgetTester tester,
    ) async {
      final SukoonLanguageLearningControllerV37 c =
          SukoonLanguageLearningControllerV37();
      addTearDown(c.dispose);
      await tester.pumpWidget(
        _host(SukoonLanguageLearningKitV37(controller: c, dark: true)),
      );
      expect(find.textContaining('بطاقات مستحقة'), findsWidgets);
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v37-lang-correct-c3')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('v37-lang-correct-c3')),
      );
      await tester.pumpAndSettle();
      expect(c.state.cardById('c3')!.box, 5);
      expect(c.state.dueCount, 7);
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v37-lang-wrong-c9')),
      );
      await tester.tap(find.byKey(const ValueKey<String>('v37-lang-wrong-c9')));
      await tester.pumpAndSettle();
      expect(c.state.cardById('c9')!.dueInDays, 1);
      expect(c.state.dueCount, 6);
      expect(tester.takeException(), isNull);
    });

    testWidgets('kitchen: cook koshari, omelette refused, restock', (
      WidgetTester tester,
    ) async {
      final SukoonKitchenControllerV37 c = SukoonKitchenControllerV37();
      addTearDown(c.dispose);
      final List<String> events = <String>[];
      await tester.pumpWidget(
        _host(SukoonKitchenKitV37(controller: c, onEventAr: events.add)),
      );
      expect(find.textContaining('مخزون'), findsWidgets);
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v37-kitchen-cook-koshari')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('v37-kitchen-cook-koshari')),
      );
      await tester.pumpAndSettle();
      expect(c.state.recipeById('koshari')!.cookedCount, 7);
      expect(c.state.pantryById('rice')!.gramsOnHand, 1400);
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v37-kitchen-cook-omelette')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('v37-kitchen-cook-omelette')),
      );
      await tester.pumpAndSettle();
      expect(c.state.recipeById('omelette')!.cookedCount, 9);
      expect(events.last, contains('مرفوض'));
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v37-kitchen-restock-eggs')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('v37-kitchen-restock-eggs')),
      );
      await tester.pumpAndSettle();
      expect(c.state.pantryById('eggs')!.gramsOnHand, 680);
      expect(tester.takeException(), isNull);
    });

    testWidgets('all three kits render dark without overflow', (
      WidgetTester tester,
    ) async {
      for (final Widget kit in <Widget>[
        const SukoonSocialTravelKitV37(dark: true),
        const SukoonLanguageLearningKitV37(dark: true),
        const SukoonKitchenKitV37(dark: true),
      ]) {
        await tester.pumpWidget(_host(kit));
        await tester.pumpAndSettle();
        expect(find.byType(ListView), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('template catalogue', () {
    test('social-travel + language + kitchen, pinned v37, honest kits', () {
      expect(SukoonAppTemplateV37.values, hasLength(3));
      expect(sukoonTemplatesV37Version, '37.0.0');
      expect(sukoonTemplatesV37GitRef, 'v37.0.0');
      for (final SukoonAppTemplateV37 t in SukoonAppTemplateV37.values) {
        expect(t.kitId, t.id, reason: t.id);
        expect(t.kit, isNull, reason: t.id);
        expect(t.mediaSession, isFalse, reason: t.id);
        expect(t.screenFiles, hasLength(3), reason: t.id);
        expect(t.screenClasses, hasLength(3), reason: t.id);
        expect(t.screenLabelsAr, hasLength(3), reason: t.id);
        expect(t.recipe.island, isTrue, reason: t.id);
        expect(SukoonAppTemplateV37.byId(t.id), t, reason: t.id);
      }
      expect(SukoonAppTemplateV37.byId('wallet'), isNull);
      expect(SukoonAppTemplateV37.socialTravel.screenClasses, <String>[
        'TripScreen',
        'ExpensesScreen',
        'SettlementScreen',
      ]);
      expect(
        SukoonAppTemplateV37.languageLearning.domainFile,
        'lib/domain/language_learning_domain.dart',
      );
      expect(SukoonAppTemplateV37.kitchen.packageId, 'com.sukoon.kitchen');
    });
  });

  group('twenty-one-kit map registry', () {
    test('21 kits, 21 templates, coverage stated exactly', () {
      expect(SukoonKitMapV37.entries, hasLength(21));
      expect(SukoonKitMapV37.totalKits, 21);
      expect(SukoonKitMapV37.templatedKits, 21);
      expect(SukoonKitMapV37.missingTemplates, isEmpty);
      expect(SukoonKitMapV37.isComplete, isTrue);
      expect(SukoonKitMapV37.coveragePermille, 1000);
      expect(SukoonKitMapV37.coverageLabel, '21/21');
      expect(SukoonKitMapV37.previousCoverageLabel, '18/18');
      expect(SukoonKitMapV37.earlierCoverageLabel, '15/15');
      expect(SukoonKitMapV37.earliestCoverageLabel, '12/12');
      expect(SukoonKitMapV37.summaryAr, contains('21/21'));
      expect(SukoonKitMapV37.summaryAr, contains('18/18'));
      final Set<String> kitIds = SukoonKitMapV37.entries
          .map((SukoonKitMapEntryV37 e) => e.kitId)
          .toSet();
      expect(kitIds, hasLength(21));
      final Map<String, Object?> json = SukoonKitMapV37.toJson();
      expect(json['coverage'], '21/21');
      expect(json['previousCoverage'], '18/18');
      expect(json['earlierCoverage'], '15/15');
      expect(json['earliestCoverage'], '12/12');
      expect(json['isComplete'], isTrue);
      expect(json['entries'], hasLength(21));
    });

    test('first eighteen rows reuse the v36 registry exactly', () {
      for (int i = 0; i < SukoonKitMapV36.entries.length; i++) {
        final SukoonKitMapEntryV36 old = SukoonKitMapV36.entries[i];
        final SukoonKitMapEntryV37 row = SukoonKitMapV37.entries[i];
        expect(row.kitId, old.kitId, reason: old.kitId);
        expect(row.labelAr, old.labelAr, reason: old.kitId);
        expect(row.kitVersion, old.kitVersion, reason: old.kitId);
        expect(row.templateId, old.templateId, reason: old.kitId);
        expect(row.templateVersion, old.templateVersion, reason: old.kitId);
        expect(row.addedInV37, isFalse, reason: old.kitId);
      }
    });

    test('the three v37 kits arrive with their templates', () {
      for (final String kitId in <String>[
        'social-travel',
        'language-learning',
        'kitchen',
      ]) {
        final SukoonKitMapEntryV37 entry = SukoonKitMapV37.byKitId(kitId)!;
        expect(entry.kitVersion, '37.0.0', reason: kitId);
        expect(entry.templateId, kitId, reason: kitId);
        expect(entry.templateVersion, '37.0.0', reason: kitId);
        expect(entry.addedInV37, isTrue, reason: kitId);
        expect(entry.hasTemplate, isTrue, reason: kitId);
        expect(entry.statusAr, contains('قالب كامل'), reason: kitId);
      }
      expect(SukoonKitMapV37.byKitId('wallet'), isNull);
      expect(
        SukoonKitMapV37.entries
            .where((SukoonKitMapEntryV37 e) => e.addedInV37)
            .length,
        3,
      );
      // كيتات v37 في الكيتس نفسها بنفس المعرفات.
      expect(
        SukoonKitKindV37.values.map((SukoonKitKindV37 k) => k.kitId).toSet(),
        <String>{'social-travel', 'language-learning', 'kitchen'},
      );
    });

    test('every registry template id exists in its real catalogue', () {
      // Cross-check against the shipped catalogues, not just
      // the registry's own claims (v30–v37).
      final Set<String> shippedTemplateIds = <String>{
        for (final SukoonAppTemplateV30 t in SukoonAppTemplateV30.values) t.id,
        for (final SukoonAppTemplateV31 t in SukoonAppTemplateV31.values) t.id,
        for (final SukoonAppTemplateV32 t in SukoonAppTemplateV32.values) t.id,
        for (final SukoonAppTemplateV33 t in SukoonAppTemplateV33.values) t.id,
        for (final SukoonAppTemplateV34 t in SukoonAppTemplateV34.values) t.id,
        for (final SukoonAppTemplateV35 t in SukoonAppTemplateV35.values) t.id,
        for (final SukoonAppTemplateV36 t in SukoonAppTemplateV36.values) t.id,
        for (final SukoonAppTemplateV37 t in SukoonAppTemplateV37.values) t.id,
      };
      for (final SukoonKitMapEntryV37 e in SukoonKitMapV37.entries) {
        expect(
          shippedTemplateIds,
          contains(e.templateId),
          reason: '${e.kitId} -> ${e.templateId}',
        );
      }
      expect(
        shippedTemplateIds,
        containsAll(<String>[
          'education',
          'health',
          'travel',
          'food',
          'social',
          'commerce',
          'media',
          'news',
          'sports',
          'real-estate',
          'finance',
          'productivity',
          'local-ai',
          'privacy',
          'offline',
          'mental-health',
          'habits',
          'journal',
          'social-travel',
          'language-learning',
          'kitchen',
        ]),
      );
    });
  });

  group('generated file sets', () {
    for (final SukoonAppTemplateV37 template in SukoonAppTemplateV37.values) {
      test('${template.id}: complete runnable project, 22 files', () {
        final SukoonTemplateProjectV37 project = SukoonTemplatesV37.generate(
          template,
        );
        final List<String> required = <String>[
          'pubspec.yaml',
          'analysis_options.yaml',
          '.gitignore',
          'lib/main.dart',
          template.domainFile,
          ...template.screenFiles,
          'test/widget_test.dart',
          'test/domain_test.dart',
          'android/AndroidManifest.sukoon-patch.xml',
          'ios/Info.plist.sukoon-patch.xml',
          'sukoon/icon_spec.json',
          'sukoon/recipe.json',
          'sukoon/template.json',
          'README.md',
        ];
        for (final String path in required) {
          expect(project.textFiles, contains(path), reason: path);
          expect(project.textFiles[path], isNotEmpty, reason: path);
        }
        // 16 text + 6 PNG icons = 22 files.
        expect(project.textFiles, hasLength(16));
        expect(project.iconPngs, hasLength(6));
        expect(project.fileCount, 22);
        expect(project.iconPngs.keys, contains('store/icon-512.png'));
        for (final Uint8List png in project.iconPngs.values) {
          expect(png.sublist(0, 8), <int>[137, 80, 78, 71, 13, 10, 26, 10]);
        }
        // Pubspec pinned to the exact v37 ref, no stale refs.
        final String pubspec = project.textFiles['pubspec.yaml']!;
        expect(pubspec, contains('ref: v37.0.0'));
        expect(pubspec, isNot(contains('v26.0.0')));
        expect(pubspec, isNot(contains('v36.0.0')));
        expect(pubspec, contains('name: ${project.spec.dartPackageName}'));
        // Arabic README: permissions, privacy, smoke honesty.
        final String readme = project.textFiles['README.md']!;
        expect(readme, contains('الأذونات وليه'));
        expect(readme, contains('سياسة الخصوصية'));
        expect(readme, contains('v37.0.0'));
        expect(readme, contains('21/21'));
        expect(readme, contains('18/18'));
        expect(readme, contains('15/15'));
        expect(readme, contains('12/12'));
        expect(readme, contains('flutter build apk --debug'));
        // Template metadata agrees with the pin and the map.
        final Map<String, Object?> meta = jsonDecode(
          project.textFiles['sukoon/template.json']!,
        ) as Map<String, Object?>;
        expect(meta['template'], template.id);
        expect(meta['kitId'], template.kitId);
        expect(meta['sukoonVersion'], '37.0.0');
        expect(meta['sukoonGitRef'], 'v37.0.0');
        expect(meta['domainFile'], template.domainFile);
        expect(meta['kitMapCoverage'], '21/21');
        expect(meta['previousKitMapCoverage'], '18/18');
        expect(meta['earlierKitMapCoverage'], '15/15');
        expect(meta['earliestKitMapCoverage'], '12/12');
        expect(project.summaryAr, contains('22 ملف'));
        expect(project.summaryAr, contains('21/21'));
      });

      test('${template.id}: generated code uses real Sukoon APIs', () {
        final SukoonTemplateProjectV37 project = SukoonTemplatesV37.generate(
          template,
        );
        final String main = project.textFiles['lib/main.dart']!;
        expect(main, contains("import 'package:sukoon_ui/sukoon_ui.dart';"));
        expect(main, contains('void main()'));
        expect(main, contains('SukoonApp('));
        expect(main, contains('preset: SukoonPreset.sukoon'));
        expect(main, contains('island: true'));
        for (int i = 0; i < 3; i++) {
          expect(main, contains('${template.screenClasses[i]}()'));
          final String screen = project.textFiles[template.screenFiles[i]]!;
          expect(screen, contains('SukoonEditorialHeader('));
          expect(screen, contains('SukoonSpecimenRow('));
          expect(
            screen,
            contains(
              "import '../domain/${template.domainFile.split('/').last}';",
            ),
          );
          expect(screen, contains('تجريبية'));
        }
        final String allDart = project.textFiles.entries
            .where((MapEntry<String, String> e) => e.key.endsWith('.dart'))
            .map((MapEntry<String, String> e) => e.value)
            .join('\n');
        expect(allDart, isNot(contains('letterSpacing')));
        expect(allDart, isNot(contains('ShaderMask')));
        expect(allDart, isNot(contains('LinearGradient')));
        expect(allDart, contains('height: 1.8'));
        // No stale version stamps anywhere in generated text.
        final String allText = project.textFiles.values.join('\n');
        expect(allText, isNot(contains('v36.0.0')));
        expect(allText, isNot(contains('v35.0.0')));
        expect(allText, isNot(contains('v26.0.0')));
      });

      test('${template.id}: deterministic files and ZIP bytes', () {
        final SukoonTemplateProjectV37 a = SukoonTemplatesV37.generate(
          template,
        );
        final SukoonTemplateProjectV37 b = SukoonTemplatesV37.generate(
          template,
        );
        expect(a.textFiles, b.textFiles);
        expect(a.zipBytes, b.zipBytes);
        expect(a.zipFileName, endsWith('-sukoon-v37.zip'));
      });

      test('${template.id}: ZIP round-trips with CRC verification', () {
        final SukoonTemplateProjectV37 project = SukoonTemplatesV37.generate(
          template,
        );
        expect(project.zipBytes.sublist(0, 4), <int>[0x50, 0x4B, 0x03, 0x04]);
        final SukoonZipVerifyReport verify = SukoonDeflateZipReader.verify(
          project.zipBytes,
        );
        expect(verify.ok, isTrue, reason: verify.summaryAr);
        expect(verify.entryCount, project.fileCount);
        expect(verify.deflatedCount, greaterThan(0));
        final Map<String, Uint8List>? back = SukoonDeflateZipReader.read(
          project.zipBytes,
        );
        expect(back, isNotNull);
        final String root = project.spec.dartPackageName;
        expect(
          utf8.decode(back!['$root/pubspec.yaml']!),
          project.textFiles['pubspec.yaml'],
        );
        expect(
          utf8.decode(back['$root/${template.domainFile}']!),
          project.textFiles[template.domainFile],
        );
        expect(
          back['$root/store/icon-512.png'],
          project.iconPngs['store/icon-512.png'],
        );
        final Uint8List broken = Uint8List.fromList(project.zipBytes);
        broken[broken.length ~/ 2] ^= 0xFF;
        expect(SukoonDeflateZipReader.verify(broken).ok, isFalse);
      });
    }

    test('custom spec renames the app, template keeps its screens', () {
      final SukoonTemplateProjectV37 project =
          SukoonTemplatesV37.generateKitchen(
            spec: const SukoonProjectRecipeSpec(
              appNameAr: 'مطبخ الحي',
              appNameEn: 'Home Kitchen',
              packageId: 'com.example.kitchen',
              kits: <SukoonProjectKit>[],
            ),
          );
      expect(project.textFiles['lib/main.dart'], contains('مطبخ الحي'));
      expect(project.zipFileName, contains('home_kitchen'));
      expect(project.fileCount, 22);
    });
  });

  group('exact math in generated domain code', () {
    test('social travel: zero-sum balances, settlement, privacy', () {
      final SukoonTemplateProjectV37 project =
          SukoonTemplatesV37.generateSocialTravel();
      final String domain =
          project.textFiles['lib/domain/social_travel_domain.dart']!;
      final String domainTest = project.textFiles['test/domain_test.dart']!;
      expect(domain, contains('settlementTransfers'));
      expect(domain, contains('balanceOfPiastres'));
      expect(domain, contains('مش بيشارك موقع'));
      expect(domain, contains('تجريبية'));
      // The generated tests pin the exact arithmetic.
      expect(domainTest, contains('874775'));
      expect(domainTest, contains('329299'));
      expect(domainTest, contains('[5487, 2278, 1029, 1206, 0]'));
      expect(domainTest, contains('مش بينقل فلوس'));
    });

    test('language: retention permille, box shares sum 10000', () {
      final SukoonTemplateProjectV37 project =
          SukoonTemplatesV37.generateLanguageLearning();
      final String domain =
          project.textFiles['lib/domain/language_learning_domain.dart']!;
      final String domainTest = project.textFiles['test/domain_test.dart']!;
      expect(domain, contains('retentionPermille'));
      expect(domain, contains('boxShareBasisPoints'));
      expect(domain, contains('10000'));
      expect(domain, contains('مش مستوى لغة معتمد'));
      expect(domainTest, contains('775'));
      expect(domainTest, contains('[1667, 1667, 2500, 2500, 1666]'));
      expect(domainTest, contains('616'));
    });

    test('kitchen: scaled grams, missing grams, expiry honesty', () {
      final SukoonTemplateProjectV37 project =
          SukoonTemplatesV37.generateKitchen();
      final String domain =
          project.textFiles['lib/domain/kitchen_domain.dart']!;
      final String domainTest = project.textFiles['test/domain_test.dart']!;
      expect(domain, contains('scaledGrams'));
      expect(domain, contains('missingGramsFor'));
      expect(domain, contains('مش بيحكم على سلامة الأكل'));
      expect(domainTest, contains('7390'));
      expect(domainTest, contains('[1000, 2000, 2000, 5000]'));
      expect(domainTest, contains('113'));
    });
  });

  group('pre-publish check v37', () {
    test('clean templates pass with a high score', () {
      for (final SukoonTemplateProjectV37 project
          in SukoonTemplatesV37.generateAll()) {
        final SukoonPrePublishReportV37 report = project.prePublish();
        expect(
          report.readyToPublish,
          isTrue,
          reason:
              '${project.template.id}: '
              '${report.findings.map((SukoonPublishFinding f) => f.titleAr).join('؛ ')}',
        );
        expect(report.errors, 0);
        expect(report.score, greaterThanOrEqualTo(95));
        expect(report.antiSlopFindings, isEmpty);
        expect(report.extraFindings, isEmpty);
        expect(report.summaryAr, contains('${report.score}/100'));
        final Map<String, Object?> json = report.toJson();
        expect(json['checkVersion'], '37.0.0');
        expect(json['kitMapCoverage'], '21/21');
        expect(json['previousKitMapCoverage'], '18/18');
        expect(json['score'], report.score);
      }
    });

    test('planted secrets are caught through the inherited layers', () {
      final SukoonTemplateProjectV37 project =
          SukoonTemplatesV37.generateSocialTravel();
      final Map<String, String> dirty = <String, String>{
        ...project.textFiles,
        'lib/config.dart': "const String apiKey = 'abcd1234efgh5678';\n",
      };
      final SukoonPrePublishReportV37 report =
          SukoonPrePublishCheckV37.checkFiles(
            dirty,
            binaryPaths: project.iconPngs.keys,
          );
      expect(report.readyToPublish, isFalse);
      expect(report.errors, greaterThanOrEqualTo(1));
      expect(
        report.findings.any(
          (SukoonPublishFinding f) => f.id.startsWith('secret-scan'),
        ),
        isTrue,
      );
    });

    test('v37 layer: stale v36 ref, vague domains, undeclared map', () {
      final SukoonTemplateProjectV37 travel =
          SukoonTemplatesV37.generateSocialTravel();
      final Map<String, String> stale = <String, String>{
        ...travel.textFiles,
        'README.md': '${travel.textFiles['README.md']}\nمثبتة على v36.0.0\n',
      };
      final SukoonPrePublishReportV37 staleReport =
          SukoonPrePublishCheckV37.checkFiles(
            stale,
            binaryPaths: travel.iconPngs.keys,
          );
      expect(
        staleReport.extraFindings.any(
          (SukoonPublishFinding f) => f.id == 'stale-ref-v37',
        ),
        isTrue,
      );

      final Map<String, String> vagueTravel = <String, String>{
        ...travel.textFiles,
        'lib/domain/social_travel_domain.dart':
            '// دومين سفر من غير تسوية\n'
            'class Trip { const Trip(); }\n',
      };
      final SukoonPrePublishReportV37 vagueTravelReport =
          SukoonPrePublishCheckV37.checkFiles(
            vagueTravel,
            binaryPaths: travel.iconPngs.keys,
          );
      expect(
        vagueTravelReport.extraFindings.any(
          (SukoonPublishFinding f) => f.id == 'social-travel-settlement-v37',
        ),
        isTrue,
      );

      final SukoonTemplateProjectV37 language =
          SukoonTemplatesV37.generateLanguageLearning();
      final Map<String, String> vagueLanguage = <String, String>{
        ...language.textFiles,
        'lib/domain/language_learning_domain.dart':
            '// دومين لغة من غير احتفاظ ولا حصص\n'
            'class Card { const Card(); }\n',
      };
      final SukoonPrePublishReportV37 vagueLanguageReport =
          SukoonPrePublishCheckV37.checkFiles(
            vagueLanguage,
            binaryPaths: language.iconPngs.keys,
          );
      expect(
        vagueLanguageReport.extraFindings.any(
          (SukoonPublishFinding f) => f.id == 'language-retention-v37',
        ),
        isTrue,
      );

      final SukoonTemplateProjectV37 kitchen =
          SukoonTemplatesV37.generateKitchen();
      final Map<String, String> vagueKitchen = <String, String>{
        ...kitchen.textFiles,
        'lib/domain/kitchen_domain.dart':
            '// دومين مطبخ من غير جرامات ولا ناقص\n'
            'class Recipe { const Recipe(); }\n',
      };
      final SukoonPrePublishReportV37 vagueKitchenReport =
          SukoonPrePublishCheckV37.checkFiles(
            vagueKitchen,
            binaryPaths: kitchen.iconPngs.keys,
          );
      expect(
        vagueKitchenReport.extraFindings.any(
          (SukoonPublishFinding f) => f.id == 'kitchen-grams-v37',
        ),
        isTrue,
      );

      final Map<String, String> undeclared = <String, String>{
        ...travel.textFiles,
        'sukoon/template.json': travel.textFiles['sukoon/template.json']!
            .replaceAll('21/21', '18/21'),
      };
      final SukoonPrePublishReportV37 undeclaredReport =
          SukoonPrePublishCheckV37.checkFiles(
            undeclared,
            binaryPaths: travel.iconPngs.keys,
          );
      expect(
        undeclaredReport.extraFindings.any(
          (SukoonPublishFinding f) => f.id == 'kit-map-v37',
        ),
        isTrue,
      );
    });

    test('moving ref is caught', () {
      final SukoonTemplateProjectV37 project =
          SukoonTemplatesV37.generateKitchen();
      final Map<String, String> unpinned = <String, String>{
        ...project.textFiles,
        'pubspec.yaml': project.textFiles['pubspec.yaml']!.replaceAll(
          'ref: v37.0.0',
          'ref: main',
        ),
      };
      final SukoonPrePublishReportV37 report =
          SukoonPrePublishCheckV37.checkFiles(
            unpinned,
            binaryPaths: project.iconPngs.keys,
          );
      expect(report.readyToPublish, isFalse);
      expect(
        report.findings.any(
          (SukoonPublishFinding f) => f.id.startsWith('unpinned-ref'),
        ),
        isTrue,
      );
    });
  });

  group('APK smoke plan / result model', () {
    test('plan has the six stages with exact commands', () {
      final SukoonTemplateProjectV37 project =
          SukoonTemplatesV37.generateSocialTravel();
      final SukoonApkSmokePlanV37 plan = project.smokePlan;
      expect(plan.steps, hasLength(6));
      expect(
        plan.steps.map((SukoonApkSmokeStepV37 s) => s.stage).toList(),
        SukoonApkSmokeStageV37.values,
      );
      expect(plan.steps.last.command, 'flutter build apk --debug');
      expect(
        plan.steps[1].command,
        contains('--project-name sukoon_social_travel'),
      );
      expect(plan.summaryAr, contains('مش إثبات'));
    });

    test('not-run and blocked results never claim a built APK', () {
      final SukoonApkSmokePlanV37 plan =
          SukoonTemplatesV37.generateLanguageLearning().smokePlan;
      final SukoonApkSmokeResultV37 notRun = SukoonApkSmokeResultV37.notRun(
        plan,
      );
      expect(notRun.apkBuilt, isFalse);
      expect(notRun.summaryAr, contains('مفيش APK مبني'));

      final List<SukoonApkSmokeStepV37> steps = <SukoonApkSmokeStepV37>[
        for (final SukoonApkSmokeStepV37 s in plan.steps)
          switch (s.stage) {
            SukoonApkSmokeStageV37.buildApk => s.copyWith(
              status: SukoonApkSmokeStatusV37.blocked,
              exitCode: 1,
              detailAr: 'Gradle: Connection refused (sandbox)',
            ),
            SukoonApkSmokeStageV37.analyze || SukoonApkSmokeStageV37.test =>
              s.copyWith(status: SukoonApkSmokeStatusV37.passed, exitCode: 0),
            _ => s.copyWith(status: SukoonApkSmokeStatusV37.passed),
          },
      ];
      final SukoonApkSmokeResultV37 blocked = SukoonApkSmokeResultV37(
        templateId: plan.templateId,
        steps: steps,
      );
      expect(blocked.apkBuilt, isFalse);
      expect(blocked.analyzePassed, isTrue);
      expect(blocked.testsPassed, isTrue);
      expect(blocked.summaryAr, contains('اتحجب'));
      expect(blocked.summaryAr, contains('Connection refused'));
      expect(blocked.toJson()['apkBuilt'], isFalse);
    });

    test('apkBuilt only when the build step passed', () {
      final SukoonApkSmokePlanV37 plan =
          SukoonTemplatesV37.generateKitchen().smokePlan;
      final SukoonApkSmokeResultV37 done = SukoonApkSmokeResultV37(
        templateId: plan.templateId,
        steps: <SukoonApkSmokeStepV37>[
          for (final SukoonApkSmokeStepV37 s in plan.steps)
            s.copyWith(status: SukoonApkSmokeStatusV37.passed, exitCode: 0),
        ],
      );
      expect(done.apkBuilt, isTrue);
      expect(done.summaryAr, contains('اتبنى فعلًا'));
    });
  });

  group('ledger cards', () {
    testWidgets('templates card lists three templates with scores', (
      WidgetTester tester,
    ) async {
      final List<SukoonTemplateProjectV37> projects =
          SukoonTemplatesV37.generateAll();
      SukoonAppTemplateV37? tapped;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.rtl,
          child: SukoonTemplatesCardV37(
            projects: projects,
            onTemplateTap: (SukoonAppTemplateV37 t) => tapped = t,
          ),
        ),
      );
      expect(find.textContaining('تطبيق سفر جماعي'), findsOneWidget);
      expect(find.textContaining('تطبيق تعلم لغة'), findsOneWidget);
      expect(find.textContaining('تطبيق مطبخ'), findsOneWidget);
      expect(find.textContaining('21/21'), findsWidgets);
      expect(find.textContaining('/100'), findsNWidgets(3));
      await tester.tap(find.textContaining('تطبيق تعلم لغة'));
      expect(tapped, SukoonAppTemplateV37.languageLearning);
      expect(tester.takeException(), isNull);
    });

    testWidgets('kit map card lists all twenty-one kits as templated', (
      WidgetTester tester,
    ) async {
      SukoonKitMapEntryV37? tapped;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.rtl,
          child: SingleChildScrollView(
            child: SukoonKitMapCardV37(
              dark: true,
              onEntryTap: (SukoonKitMapEntryV37 e) => tapped = e,
            ),
          ),
        ),
      );
      expect(find.textContaining('خريطة الكيتس 21/21'), findsOneWidget);
      expect(find.text('قالب كامل'), findsNWidgets(21));
      expect(find.text('ناقص'), findsNothing);
      expect(find.textContaining('جديد في v37'), findsNWidgets(3));
      await tester.ensureVisible(find.text('المطبخ'));
      await tester.tap(find.text('المطبخ'));
      expect(tapped?.kitId, 'kitchen');
      expect(tester.takeException(), isNull);
    });
  });
}
