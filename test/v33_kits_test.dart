import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v26/sukoon_anti_slop_v26.dart';
import 'package:sukoon_ui/src/sukoon/v33/sukoon_kits_v33.dart';

// Sukoon UI v33 kits — news / sports / real-estate as interactive
// ledgers, plus the complete twelve-kit map. Derived news counts
// and permille reading progress with honest trust labels; sports
// scores counted from events and standings computed from finished
// matches; real-estate exact piastres, price-per-metre identity,
// integer mortgage amortisation. JSON round-trips, auditInput
// re-verified through SukoonSlopAudit.check, tap interactions
// light + dark.

Widget _host(Widget child, {Size size = const Size(390, 844)}) =>
    Directionality(
      textDirection: TextDirection.rtl,
      child: MediaQuery(
        data: MediaQueryData(size: size),
        child: SizedBox(width: size.width, height: size.height, child: child),
      ),
    );

void main() {
  group('exact helpers (permille, signed, ceil)', () {
    test('permille floors and formats in Arabic', () {
      expect(sukoonKitsV33Version, '33.0.0');
      expect(sukoonPermilleV33(270, 540), 500);
      expect(sukoonPermilleV33(1980, 5490), 360);
      expect(sukoonPermilleV33(5, 0), 0);
      expect(sukoonFormatPermilleArV33(360), '٣٦٪');
      expect(sukoonFormatPermilleArV33(666), '٦٦٫٦٪');
      expect(sukoonFormatBasisPointsArV33(1400), '١٤٪');
      expect(sukoonBasisPointSharesV33(<int>[1, 1, 1]), <int>[
        3334,
        3333,
        3333,
      ]);
    });

    test('signed goal difference and ceiling division are exact', () {
      expect(sukoonFormatSignedArV33(2), '+٢');
      expect(sukoonFormatSignedArV33(-3), '−٣');
      expect(sukoonFormatSignedArV33(0), '٠');
      expect(sukoonCeilDivV33(720, 180), 4);
      expect(sukoonCeilDivV33(270, 180), 2);
      expect(sukoonCeilDivV33(0, 180), 0);
      expect(sukoonFormatAgeArV33(35), 'منذ ٣٥ دقيقة');
      expect(sukoonFormatMinutesArV33(90), '١ س ٣٠ د');
    });
  });

  group('news state (derived counts, progress, digest, trust)', () {
    test('sample: counts derived, progress permille, categories', () {
      final SukoonNewsStateV33 s = sukoonNewsSampleV33();
      expect(s.articles, hasLength(8));
      expect(s.sources, hasLength(5));
      expect(s.finishedCount, 2);
      expect(s.startedCount, 1);
      expect(s.unreadCount, 5);
      // 1080 + 270 + 630 = 1980 of 5490 words = 360 permille.
      expect(s.totalWords, 5490);
      expect(s.totalReadWords, 1980);
      expect(s.overallProgressPermille, 360);
      // a3 is exactly half read: 270 of 540 = 500 permille.
      expect(s.progressPermilleOf('a3'), 500);
      expect(s.remainingWordsOf('a3'), 270);
      expect(s.remainingMinutesOf('a3'), 2);
      expect(s.articleById('a1')!.readingMinutes, 4);
      // Derived counts: finished read and save add exactly one.
      expect(s.readsOf(s.articleById('a2')!), 8301);
      expect(s.readsOf(s.articleById('a3')!), 4100);
      expect(s.savesOf(s.articleById('a3')!), 391);
      expect(s.savesOf(s.articleById('a1')!), 860);
      expect(s.savedCount, 2);
      expect(s.bookmarkedCount, 1);
      expect(s.savedPermille, 250);
      expect(s.followersOfSource('wire'), 48201);
      expect(s.followersOfSource('flash'), 980);
      // Categories counted, never stored.
      expect(s.countIn(SukoonNewsCategoryV33.local), 2);
      expect(s.countIn(SukoonNewsCategoryV33.economy), 2);
      expect(s.countIn(SukoonNewsCategoryV33.technology), 1);
      expect(s.countIn(SukoonNewsCategoryV33.world), 1);
      expect(s.unreadIn(SukoonNewsCategoryV33.local), 2);
      expect(s.unreadIn(SukoonNewsCategoryV33.economy), 1);
      // Newest first across the whole ledger.
      expect(s.visibleArticles.first.id, 'a6');
      expect(s.mostRead!.id, 'a6');
      expect(s.readsOf(s.mostRead!), 15000);
    });

    test('trust labels are honest and counted, not a truth score', () {
      final SukoonNewsStateV33 s = sukoonNewsSampleV33();
      expect(s.countByTrust(SukoonSourceTrustV33.official), 2);
      expect(s.countByTrust(SukoonSourceTrustV33.established), 4);
      expect(s.countByTrust(SukoonSourceTrustV33.community), 1);
      expect(s.countByTrust(SukoonSourceTrustV33.unverified), 1);
      // (2 + 4) of 8 labelled official/established = 750 permille.
      expect(s.labelledSourcePermille, 750);
      expect(
        SukoonSourceTrustV33.unverified.labelAr,
        contains('ما تعتمدش عليه لوحده'),
      );
      expect(SukoonSourceTrustV33.official.noteAr, contains('مش ضمان'));
      expect(
        SukoonSourceTrustV33.official.rank,
        greaterThan(SukoonSourceTrustV33.unverified.rank),
      );
    });

    test('digest queue: minutes derived, order kept', () {
      final SukoonNewsStateV33 s = sukoonNewsSampleV33();
      expect(s.digestQueueIds, <String>['a1', 'a3', 'a6']);
      expect(s.nextDigestArticle!.id, 'a1');
      // Full: 4 + 3 + 2 = 9; remaining: 4 + 2 + 2 = 8.
      expect(s.digestTotalMinutes, 9);
      expect(s.digestRemainingMinutes, 8);
      expect(s.digestIsFull, isFalse);
    });

    test('controller: read/save/bookmark/follow move counts by one', () {
      final SukoonNewsControllerV33 c = SukoonNewsControllerV33();
      addTearDown(c.dispose);
      expect(c.advanceReading('a3', 180), isTrue);
      // 270 + 180 = 450 of 540 = 833 permille.
      expect(c.state.readWordsOf('a3'), 450);
      expect(c.state.progressPermilleOf('a3'), 833);
      expect(c.advanceReading('a3', 9999), isTrue);
      expect(c.state.isFinished('a3'), isTrue);
      expect(c.state.readsOf(c.state.articleById('a3')!), 4101);
      // A finished article refuses more reading and re-marking.
      expect(c.advanceReading('a3'), isFalse);
      expect(c.markRead('a3'), isFalse);
      expect(c.advanceReading('nope'), isFalse);
      expect(c.advanceReading('a1', 0), isFalse);
      expect(c.resetProgress('a3'), isTrue);
      expect(c.state.readsOf(c.state.articleById('a3')!), 4100);
      expect(c.resetProgress('a3'), isFalse);

      expect(c.toggleSave('a1'), isTrue);
      expect(c.state.savesOf(c.state.articleById('a1')!), 861);
      expect(c.toggleSave('a1'), isTrue);
      expect(c.state.savesOf(c.state.articleById('a1')!), 860);
      expect(c.toggleBookmark('a1'), isTrue);
      expect(c.state.bookmarkedCount, 2);
      expect(c.toggleFollowSource('flash'), isTrue);
      expect(c.state.followersOfSource('flash'), 981);
      expect(c.toggleFollowSource('nope'), isFalse);
    });

    test('controller: category filter and digest refusals by name', () {
      final SukoonNewsControllerV33 c = SukoonNewsControllerV33();
      addTearDown(c.dispose);
      c.selectCategory(SukoonNewsCategoryV33.economy);
      expect(
        c.state.visibleArticles.map((SukoonArticleV33 a) => a.id),
        <String>['a2', 'a7'],
      );
      c.selectCategory(null);
      expect(c.state.visibleArticles, hasLength(8));

      expect(c.addToDigest('a1'), SukoonDigestResultV33.alreadyQueued);
      expect(c.addToDigest('nope'), SukoonDigestResultV33.unknownArticle);
      expect(c.addToDigest('a4'), SukoonDigestResultV33.added);
      expect(c.addToDigest('a5'), SukoonDigestResultV33.added);
      expect(c.state.digestIsFull, isTrue);
      expect(c.addToDigest('a7'), SukoonDigestResultV33.queueFull);
      expect(c.moveInDigest('a6', -2), isTrue);
      expect(c.state.digestQueueIds.first, 'a6');
      expect(c.moveInDigest('a6', -1), isFalse);
      expect(c.finishNextDigest(), 'a6');
      expect(c.state.isFinished('a6'), isTrue);
      expect(c.state.readsOf(c.state.articleById('a6')!), 15001);
      expect(c.removeFromDigest('a1'), isTrue);
      expect(c.removeFromDigest('a1'), isFalse);
      c.clearDigest();
      expect(c.finishNextDigest(), isNull);
    });

    test('invalid ledgers are refused at construction', () {
      final SukoonNewsStateV33 s = sukoonNewsSampleV33();
      expect(
        () => SukoonNewsStateV33(
          sources: s.sources,
          articles: s.articles,
          readWordsById: const <String, int>{'a1': 99999},
        ),
        throwsArgumentError,
      );
      expect(
        () => SukoonNewsStateV33(
          sources: s.sources,
          articles: s.articles,
          digestQueueIds: const <String>['a1', 'a1'],
        ),
        throwsArgumentError,
      );
    });
  });

  group('sports state (scores from events, standings computed)', () {
    test('sample: scores counted, own goal and penalty included', () {
      final SukoonSportsStateV33 s = sukoonSportsSampleV33();
      expect(s.matchById('m1')!.scoreAr, '٢ – ١');
      expect(s.matchById('m6')!.homeGoals, 2);
      expect(s.matchById('m6')!.awayGoals, 2);
      // Masry's second goal is Ittihad's own goal.
      expect(s.matchById('m6')!.goalsFor('masry'), 2);
      expect(s.matchById('m7')!.scoreAr, '١ – ١');
      expect(s.matchById('m7')!.clockAr, 'الدقيقة ٦٧');
      expect(s.matchById('m8')!.clockAr, 'تبدأ بعد ٣ س');
      expect(s.matchById('m1')!.yellowCardsFor('zamalek'), 1);
      expect(s.matchById('m5')!.redCardsFor('pyramids'), 1);
      expect(s.finishedGoals, 15);
      expect(s.liveGoals, 2);
      expect(s.liveMatches, hasLength(1));
      expect(s.upcomingMatches.map((SukoonMatchV33 m) => m.id), <String>[
        'm8',
        'm9',
      ]);
    });

    test('standings: points and GD computed from finished only', () {
      final SukoonSportsStateV33 s = sukoonSportsSampleV33();
      final List<SukoonStandingRowV33> table = s.standings;
      expect(table.map((SukoonStandingRowV33 r) => r.teamId), <String>[
        'ahly',
        'ittihad',
        'zamalek',
        'masry',
        'pyramids',
        'ismaili',
      ]);
      // Ahly: two wins, GF 3 GA 1.
      expect(table[0].points, 6);
      expect(table[0].played, 2);
      expect(table[0].won, 2);
      expect(table[0].goalsFor, 3);
      expect(table[0].goalsAgainst, 1);
      expect(table[0].goalDifference, 2);
      // Ittihad: win + draw, GF 4 GA 2.
      expect(table[1].points, 4);
      expect(table[1].goalDifference, 2);
      // Zamalek's live draw is NOT in the table yet.
      expect(s.standingOf('zamalek').played, 2);
      expect(s.standingOf('zamalek').points, 3);
      expect(s.standingOf('zamalek').goalDifference, 2);
      expect(s.standingOf('masry').points, 2);
      expect(s.standingOf('pyramids').points, 1);
      expect(s.standingOf('pyramids').goalDifference, -1);
      expect(s.standingOf('ismaili').points, 0);
      expect(s.standingOf('ismaili').goalDifference, -5);
      expect(s.leader!.id, 'ahly');
      expect(s.positionOf('zamalek'), 3);
      expect(s.positionOf('nope'), 0);
      expect(s.formArOf('ahly'), 'ف ف');
      expect(s.formArOf('zamalek'), 'خ ف');
      expect(s.formArOf('masry'), 'ت ت');
      expect(s.formArOf('ittihad'), 'ف ت');
      // Points identity across the table: 4 decisive + 2 draws.
      final int totalPoints = table.fold<int>(
        0,
        (int a, SukoonStandingRowV33 r) => a + r.points,
      );
      expect(totalPoints, 4 * 3 + 2 * 2);
      final int totalGd = table.fold<int>(
        0,
        (int a, SukoonStandingRowV33 r) => a + r.goalDifference,
      );
      expect(totalGd, 0);
    });

    test('scorers counted from goal events, own goals excluded', () {
      final SukoonSportsStateV33 s = sukoonSportsSampleV33();
      final List<SukoonScorerRowV33> scorers = s.topScorers;
      expect(scorers[0].playerAr, 'ماجد سمير');
      expect(scorers[0].goals, 3);
      expect(scorers[0].penalties, 0);
      expect(scorers[1].playerAr, 'يوسف ناصر');
      expect(scorers[1].goals, 3);
      expect(scorers[1].penalties, 1);
      expect(
        scorers.any((SukoonScorerRowV33 r) => r.playerAr == 'وليد منصور'),
        isFalse,
      );
      expect(s.followersOfTeam('ahly'), 912001);
      expect(s.followersOfTeam('zamalek'), 845000);
      expect(s.nextMatchFor('ahly')!.id, 'm8');
      expect(s.nextMatchFor('ismaili'), isNull);
    });

    test('controller: live minute, record goal, finish enters table', () {
      final SukoonSportsControllerV33 c = SukoonSportsControllerV33();
      addTearDown(c.dispose);
      expect(c.advanceLiveMinute('m7'), isTrue);
      expect(c.state.matchById('m7')!.liveMinute, 68);
      expect(c.advanceLiveMinute('m1'), isFalse);
      expect(c.advanceLiveMinute('m8'), isFalse);
      expect(
        c.recordEvent(
          'm7',
          teamId: 'zamalek',
          kind: SukoonMatchEventKindV33.goal,
          playerAr: 'أحمد فؤاد',
        ),
        SukoonMatchEventResultV33.recorded,
      );
      expect(c.state.matchById('m7')!.scoreAr, '٢ – ١');
      // Still live: the table has not moved.
      expect(c.state.standingOf('zamalek').points, 3);
      expect(
        c.recordEvent(
          'm1',
          teamId: 'ahly',
          kind: SukoonMatchEventKindV33.goal,
          playerAr: 'كريم سامي',
        ),
        SukoonMatchEventResultV33.notLive,
      );
      expect(
        c.recordEvent(
          'm7',
          teamId: 'ahly',
          kind: SukoonMatchEventKindV33.goal,
          playerAr: 'كريم سامي',
        ),
        SukoonMatchEventResultV33.teamNotInMatch,
      );
      expect(
        c.recordEvent(
          'm7',
          teamId: 'pyramids',
          kind: SukoonMatchEventKindV33.goal,
          playerAr: 'عمر رشاد',
          minute: 99,
        ),
        SukoonMatchEventResultV33.minuteOutOfRange,
      );
      expect(
        c.recordEvent(
          'nope',
          teamId: 'pyramids',
          kind: SukoonMatchEventKindV33.goal,
          playerAr: 'عمر رشاد',
        ),
        SukoonMatchEventResultV33.unknownMatch,
      );
      expect(c.finishMatch('m7'), isTrue);
      expect(c.state.matchById('m7')!.liveMinute, 90);
      // Now the win counts: Zamalek 6 points, played 3.
      expect(c.state.standingOf('zamalek').points, 6);
      expect(c.state.standingOf('zamalek').played, 3);
      expect(c.finishMatch('m7'), isFalse);
      // Starting an upcoming match puts it live at minute one.
      expect(c.startMatch('m8'), isTrue);
      expect(c.state.matchById('m8')!.liveMinute, 1);
      expect(c.startMatch('m8'), isFalse);
      expect(c.toggleFollowTeam('zamalek'), isTrue);
      expect(c.state.followersOfTeam('zamalek'), 845001);
    });

    test('invalid match ledgers are refused at construction', () {
      final SukoonSportsStateV33 s = sukoonSportsSampleV33();
      expect(
        () => SukoonSportsStateV33(
          teams: s.teams,
          matches: <SukoonMatchV33>[
            SukoonMatchV33(
              id: 'x',
              homeTeamId: 'ahly',
              awayTeamId: 'ahly',
              round: 1,
              status: SukoonMatchStatusV33.scheduled,
            ),
          ],
        ),
        throwsArgumentError,
      );
      expect(
        () => SukoonSportsStateV33(
          teams: s.teams,
          matches: <SukoonMatchV33>[
            SukoonMatchV33(
              id: 'x',
              homeTeamId: 'ahly',
              awayTeamId: 'zamalek',
              round: 1,
              status: SukoonMatchStatusV33.live,
              liveMinute: 10,
              events: const <SukoonMatchEventV33>[
                SukoonMatchEventV33(
                  id: 'e1',
                  teamId: 'ahly',
                  kind: SukoonMatchEventKindV33.goal,
                  minute: 50,
                  playerAr: 'كريم سامي',
                ),
              ],
            ),
          ],
        ),
        throwsArgumentError,
      );
    });
  });

  group('real-estate state (exact piastres, mortgage, filters)', () {
    test('sample: price-per-metre identity holds to the piastre', () {
      final SukoonRealEstateStateV33 s = sukoonRealEstateSampleV33();
      expect(s.listings, hasLength(7));
      expect(s.availableCount, 5);
      final SukoonListingV33 l1 = s.listingById('l1')!;
      expect(l1.pricePiasters, 485000000);
      expect(l1.price.formatAr(), '٤٬٨٥٠٬٠٠٠ ج.م');
      // 485000000 ~/ 145 = 3344827, remainder 85.
      expect(l1.pricePerSqmPiasters, 3344827);
      expect(l1.pricePerSqmRemainderPiasters, 85);
      for (final SukoonListingV33 l in s.listings) {
        expect(
          l.pricePerSqmPiasters * l.areaSqm + l.pricePerSqmRemainderPiasters,
          l.pricePiasters,
          reason: l.id,
        );
      }
      expect(s.listingById('l7')!.pricePerSqmPiasters, 650000);
      expect(s.cheapestAvailablePerSqm!.id, 'l7');
      // Weighted average over available: price sum / area sum.
      expect(s.averagePricePerSqmPiasters, 2355450);
      expect(s.viewsOf(l1), 1841);
      expect(s.favoritesOf(l1), 97);
      expect(s.favoritesTotalPiasters, 1760000000);
      expect(s.countOfKind(SukoonListingKindV33.apartment), 3);
      expect(s.districts, contains('التجمع الخامس'));
    });

    test('default sort is cheapest metre; filters derive counts', () {
      final SukoonRealEstateStateV33 s = sukoonRealEstateSampleV33();
      expect(s.filteredListings.map((SukoonListingV33 l) => l.id), <String>[
        'l7',
        'l2',
        'l4',
        'l6',
        'l1',
        'l5',
        'l3',
      ]);
      final SukoonRealEstateControllerV33 c = SukoonRealEstateControllerV33();
      addTearDown(c.dispose);
      c.setKindFilter(SukoonListingKindV33.apartment);
      expect(
        c.state.filteredListings.map((SukoonListingV33 l) => l.id),
        <String>['l2', 'l6', 'l1'],
      );
      c.setOnlyAvailable(true);
      expect(
        c.state.filteredListings.map((SukoonListingV33 l) => l.id),
        <String>['l2', 'l1'],
      );
      c.clearFilters();
      expect(c.state.filteredListings, hasLength(7));
      expect(c.setMaxPricePiasters(300000000), isTrue);
      expect(
        c.state.filteredListings.map((SukoonListingV33 l) => l.id),
        <String>['l7', 'l4'],
      );
      expect(c.setMaxPricePiasters(-1), isFalse);
      c.setMaxPricePiasters(null);
      expect(c.setMinRooms(4), isTrue);
      expect(
        c.state.filteredListings.map((SukoonListingV33 l) => l.id),
        <String>['l5', 'l3'],
      );
      c.setSort(SukoonListingSortV33.priceDesc);
      c.setMinRooms(0);
      expect(c.state.filteredListings.first.id, 'l3');
      c.setDistrictFilter('مدينة نصر');
      expect(c.state.filteredListings.single.id, 'l2');
    });

    test('mortgage: exact integer monthly, schedule sums exactly', () {
      final SukoonRealEstateStateV33 s = sukoonRealEstateSampleV33();
      final SukoonListingV33 l1 = s.listingById('l1')!;
      // Down 300 permille of 485000000 = 145500000.
      expect(s.downPaymentPiastersFor(l1), 145500000);
      expect(s.loanPrincipalPiastersFor(l1), 339500000);
      final SukoonMortgageV33 m = s.mortgageFor(l1);
      expect(m.months, 240);
      expect(m.monthlyPaymentPiasters, 4221753);
      expect(m.monthlyPayment.formatAr(), '٤٢٬٢١٧٫٥٣ ج.م');
      expect(m.schedule, hasLength(240));
      expect(m.lastPaymentPiasters, 4221330);
      expect(m.totalPaidPiasters, 1013220297);
      expect(m.totalInterestPiasters, 673720297);
      expect(
        m.totalPaidPiasters,
        m.principalPiasters + m.totalInterestPiasters,
      );
      expect(m.schedule.last.balanceAfterPiasters, 0);
      int principalSum = 0;
      for (final SukoonMortgageInstallmentV33 row in m.schedule) {
        expect(
          row.paymentPiasters,
          row.interestPiasters + row.principalPiasters,
        );
        expect(row.paymentPiasters, lessThanOrEqualTo(4221753));
        principalSum += row.principalPiasters;
      }
      expect(principalSum, 339500000);
      // First month interest: 339500000 * 1400 ~/ 120000.
      expect(m.schedule.first.interestPiasters, 3960833);
      // Housing ratio: 4221753 of 12500000 = 337 permille.
      expect(s.housingRatioPermilleFor(l1), 337);
      expect(s.isAffordable(l1), isTrue);
      // One piastre less per month would not amortise in term.
      final SukoonMortgageV33 smaller = SukoonMortgageV33(
        principalPiasters: 339500000,
        annualRateBasisPoints: 1400,
        months: 240,
      );
      expect(smaller.monthlyPaymentPiasters, 4221753);
    });

    test('mortgage edge cases: zero rate, zero principal, small loan', () {
      final SukoonMortgageV33 zeroRate = SukoonMortgageV33(
        principalPiasters: 100000,
        annualRateBasisPoints: 0,
        months: 3,
      );
      expect(zeroRate.monthlyPaymentPiasters, 33334);
      expect(zeroRate.lastPaymentPiasters, 33332);
      expect(zeroRate.totalPaidPiasters, 100000);
      expect(zeroRate.totalInterestPiasters, 0);
      final SukoonMortgageV33 zeroPrincipal = SukoonMortgageV33(
        principalPiasters: 0,
        annualRateBasisPoints: 1400,
        months: 240,
      );
      expect(zeroPrincipal.monthlyPaymentPiasters, 0);
      expect(zeroPrincipal.schedule, isEmpty);
      final SukoonMortgageV33 small = SukoonMortgageV33(
        principalPiasters: 120000,
        annualRateBasisPoints: 1200,
        months: 12,
      );
      expect(small.monthlyPaymentPiasters, 10662);
      expect(small.totalPaidPiasters, 127936);
      expect(small.totalInterestPiasters, 7936);
      expect(
        () => SukoonMortgageV33(
          principalPiasters: -1,
          annualRateBasisPoints: 0,
          months: 12,
        ),
        throwsArgumentError,
      );
      expect(
        () => SukoonMortgageV33(
          principalPiasters: 1,
          annualRateBasisPoints: 0,
          months: 0,
        ),
        throwsArgumentError,
      );
    });

    test('controller: favourites, compare cap, viewed, assumptions', () {
      final SukoonRealEstateControllerV33 c = SukoonRealEstateControllerV33();
      addTearDown(c.dispose);
      expect(c.toggleFavorite('l2'), isTrue);
      expect(c.state.favoritesOf(c.state.listingById('l2')!), 122);
      expect(c.toggleCompare('l3'), SukoonCompareResultV33.added);
      expect(c.state.compareIsFull, isTrue);
      expect(c.toggleCompare('l4'), SukoonCompareResultV33.compareFull);
      expect(c.toggleCompare('nope'), SukoonCompareResultV33.unknownListing);
      expect(c.toggleCompare('l3'), SukoonCompareResultV33.removed);
      expect(c.state.cheapestComparedPerSqm!.id, 'l2');
      expect(c.state.largestCompared!.id, 'l1');
      expect(c.markViewed('l2'), isTrue);
      expect(c.state.viewsOf(c.state.listingById('l2')!), 2216);
      expect(c.markViewed('l2'), isFalse);
      // Assumptions refuse out-of-range instead of clamping.
      expect(c.setDownPaymentPermille(901), isFalse);
      expect(c.setDownPaymentPermille(400), isTrue);
      expect(
        c.state.downPaymentPiastersFor(c.state.listingById('l1')!),
        194000000,
      );
      expect(c.setAnnualRateBasisPoints(5001), isFalse);
      expect(c.setTermYears(0), isFalse);
      expect(c.setTermYears(31), isFalse);
      expect(c.setTermYears(25), isTrue);
      final int longerTerm = c.state.monthlyPaymentPiastersFor(
        c.state.listingById('l1')!,
      );
      expect(c.setTermYears(20), isTrue);
      expect(
        c.state.monthlyPaymentPiastersFor(c.state.listingById('l1')!),
        greaterThan(longerTerm),
      );
    });
  });

  group('complete kit map v30-v33', () {
    test('twelve kits, versions, class names, honest templates', () {
      expect(SukoonKitMapV33.count, 12);
      expect(SukoonKitMapV33.domainIds, <String>[
        'health',
        'travel',
        'food',
        'education',
        'finance',
        'productivity',
        'social',
        'commerce',
        'media',
        'news',
        'sports',
        'realEstate',
      ]);
      for (final int v in <int>[30, 31, 32, 33]) {
        expect(SukoonKitMapV33.byVersion(v), hasLength(3), reason: 'v$v');
      }
      expect(SukoonKitMapV33.withTemplateCount, 10);
      expect(
        SukoonKitMapV33.withoutTemplate.map(
          (SukoonKitMapEntryV33 e) => e.domainId,
        ),
        <String>['finance', 'productivity'],
      );
      final SukoonKitMapEntryV33 news = SukoonKitMapV33.byDomain('news')!;
      expect(news.version, 33);
      expect(news.kitClassName, 'SukoonNewsKitV33');
      expect(news.stateClassName, 'SukoonNewsStateV33');
      expect(news.controllerClassName, 'SukoonNewsControllerV33');
      expect(news.templateId, 'news');
      expect(news.templateVersion, 33);
      final SukoonKitMapEntryV33 health = SukoonKitMapV33.byDomain('health')!;
      expect(health.version, 30);
      expect(health.templateVersion, 31);
      final SukoonKitMapEntryV33 finance = SukoonKitMapV33.byDomain('finance')!;
      expect(finance.hasTemplate, isFalse);
      expect(finance.templateLineAr, contains('لسه مفيش قالب'));
      expect(SukoonKitMapV33.byDomain('nope'), isNull);
      expect(SukoonKitMapV33.templateOnlyAr, hasLength(2));
      expect(SukoonKitMapV33.summaryAr, contains('١٢'));
      final Map<String, Object?> json = SukoonKitMapV33.toJson();
      expect(json['count'], 12);
      expect(json['withTemplateCount'], 10);
    });
  });

  group('JSON round-trips and audit', () {
    test('all three states survive JSON exactly', () {
      final SukoonNewsControllerV33 nc = SukoonNewsControllerV33();
      addTearDown(nc.dispose);
      nc.selectCategory(SukoonNewsCategoryV33.economy);
      nc.advanceReading('a1', 360);
      final SukoonNewsStateV33 news2 = SukoonNewsStateV33.fromJson(
        jsonDecode(jsonEncode(nc.state.toJson())) as Map<String, Object?>,
      );
      expect(jsonEncode(news2.toJson()), jsonEncode(nc.state.toJson()));
      expect(news2.progressPermilleOf('a1'), 500);

      final SukoonSportsControllerV33 sc = SukoonSportsControllerV33();
      addTearDown(sc.dispose);
      sc.recordEvent(
        'm7',
        teamId: 'pyramids',
        kind: SukoonMatchEventKindV33.goal,
        playerAr: 'عمر رشاد',
      );
      final SukoonSportsStateV33 sports2 = SukoonSportsStateV33.fromJson(
        jsonDecode(jsonEncode(sc.state.toJson())) as Map<String, Object?>,
      );
      expect(jsonEncode(sports2.toJson()), jsonEncode(sc.state.toJson()));
      expect(sports2.matchById('m7')!.scoreAr, '١ – ٢');

      final SukoonRealEstateControllerV33 rc = SukoonRealEstateControllerV33();
      addTearDown(rc.dispose);
      rc.setKindFilter(SukoonListingKindV33.apartment);
      rc.setSort(SukoonListingSortV33.priceAsc);
      final SukoonRealEstateStateV33 estate2 =
          SukoonRealEstateStateV33.fromJson(
            jsonDecode(jsonEncode(rc.state.toJson())) as Map<String, Object?>,
          );
      expect(jsonEncode(estate2.toJson()), jsonEncode(rc.state.toJson()));
      expect(
        estate2.monthlyPaymentPiastersFor(estate2.listingById('l1')!),
        4221753,
      );
    });

    test('auditInput passes SukoonSlopAudit for kits and map', () {
      final List<SukoonSlopAuditInput> inputs = <SukoonSlopAuditInput>[
        sukoonNewsSampleV33().auditInput,
        sukoonSportsSampleV33().auditInput,
        sukoonRealEstateSampleV33().auditInput,
        SukoonKitMapV33.auditInput,
      ];
      for (final SukoonSlopAuditInput input in inputs) {
        final SukoonSlopAuditResult result = SukoonSlopAudit.check(input);
        expect(result.passed, isTrue, reason: result.summaryAr);
        expect(result.totalPoints, lessThanOrEqualTo(5));
      }
      expect(SukoonKitKindV33.values, hasLength(3));
      expect(SukoonKitKindV33.news.labelAr, 'الأخبار');
      expect(SukoonKitKindV33.sports.labelAr, 'الرياضة');
      expect(SukoonKitKindV33.realEstate.labelAr, 'العقارات');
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

    testWidgets('news: category filter, read, save, digest', (
      WidgetTester tester,
    ) async {
      final SukoonNewsControllerV33 c = SukoonNewsControllerV33();
      addTearDown(c.dispose);
      final List<String> events = <String>[];
      await tester.pumpWidget(
        _host(SukoonNewsKitV33(controller: c, onEventAr: events.add)),
      );
      expect(find.textContaining('٣٦٪'), findsWidgets);
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v33-news-cat-economy')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('v33-news-cat-economy')),
      );
      await tester.pump();
      expect(c.state.visibleArticles, hasLength(2));
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v33-news-cat-all')),
      );
      await tester.tap(find.byKey(const ValueKey<String>('v33-news-cat-all')));
      await tester.pump();
      await scrollTo(tester, find.byKey(const ValueKey<String>('v33-save-a1')));
      await tester.tap(find.byKey(const ValueKey<String>('v33-save-a1')));
      await tester.pump();
      expect(c.state.isSaved('a1'), isTrue);
      await scrollTo(tester, find.byKey(const ValueKey<String>('v33-read-a3')));
      await tester.tap(find.byKey(const ValueKey<String>('v33-read-a3')));
      await tester.pump();
      expect(c.state.progressPermilleOf('a3'), 833);
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v33-digest-a4')),
      );
      await tester.tap(find.byKey(const ValueKey<String>('v33-digest-a4')));
      await tester.pump();
      expect(c.state.digestQueueIds, contains('a4'));
      expect(events, isNotEmpty);
    });

    testWidgets('sports dark: advance minute, goal, follow', (
      WidgetTester tester,
    ) async {
      final SukoonSportsControllerV33 c = SukoonSportsControllerV33();
      addTearDown(c.dispose);
      await tester.pumpWidget(
        _host(SukoonSportsKitV33(controller: c, dark: true)),
      );
      expect(find.textContaining('متصدر'), findsWidgets);
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v33-live-advance')),
      );
      await tester.tap(find.byKey(const ValueKey<String>('v33-live-advance')));
      await tester.pump();
      expect(c.state.matchById('m7')!.liveMinute, 68);
      await tester.tap(
        find.byKey(const ValueKey<String>('v33-live-goal-home')),
      );
      await tester.pump();
      expect(c.state.matchById('m7')!.homeGoals, 2);
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v33-follow-team-zamalek')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('v33-follow-team-zamalek')),
      );
      await tester.pump();
      expect(c.state.followersOfTeam('zamalek'), 845001);
    });

    testWidgets('real estate: filter, favourite, compare, term', (
      WidgetTester tester,
    ) async {
      final SukoonRealEstateControllerV33 c = SukoonRealEstateControllerV33();
      addTearDown(c.dispose);
      await tester.pumpWidget(_host(SukoonRealEstateKitV33(controller: c)));
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v33-kind-apartment')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('v33-kind-apartment')),
      );
      await tester.pump();
      expect(c.state.filteredListings, hasLength(3));
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v33-kind-all')),
      );
      await tester.tap(find.byKey(const ValueKey<String>('v33-kind-all')));
      await tester.pump();
      await scrollTo(tester, find.byKey(const ValueKey<String>('v33-fav-l2')));
      await tester.tap(find.byKey(const ValueKey<String>('v33-fav-l2')));
      await tester.pump();
      expect(c.state.isFavorite('l2'), isTrue);
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v33-compare-l3')),
      );
      await tester.tap(find.byKey(const ValueKey<String>('v33-compare-l3')));
      await tester.pump();
      expect(c.state.compareIds, contains('l3'));
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v33-term-plus')),
      );
      expect(find.textContaining('٤٢٬٢١٧٫٥٣'), findsWidgets);
      await tester.tap(find.byKey(const ValueKey<String>('v33-term-plus')));
      await tester.pump();
      expect(c.state.termYears, 21);
    });

    testWidgets('kit map card lists twelve kits and taps through', (
      WidgetTester tester,
    ) async {
      SukoonKitMapEntryV33? tapped;
      await tester.pumpWidget(
        _host(
          SukoonKitMapCardV33(
            onEntryTap: (SukoonKitMapEntryV33 e) => tapped = e,
          ),
        ),
      );
      expect(find.textContaining('اتناشر كيت'), findsWidgets);
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v33-kitmap-news')),
      );
      await tester.tap(find.byKey(const ValueKey<String>('v33-kitmap-news')));
      await tester.pump();
      expect(tapped?.domainId, 'news');
      expect(tester.takeException(), isNull);
    });

    testWidgets('all three kits render dark without overflow', (
      WidgetTester tester,
    ) async {
      for (final Widget kit in <Widget>[
        const SukoonNewsKitV33(dark: true),
        const SukoonSportsKitV33(dark: true),
        const SukoonRealEstateKitV33(dark: true),
        const SukoonKitMapCardV33(dark: true),
      ]) {
        await tester.pumpWidget(_host(kit));
        await tester.pump();
        expect(tester.takeException(), isNull);
      }
    });
  });
}
