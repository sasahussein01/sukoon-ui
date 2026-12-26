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
import 'package:sukoon_ui/src/sukoon/v37/sukoon_templates_v37.dart';
import 'package:sukoon_ui/src/sukoon/v38/sukoon_kits_v38.dart';
import 'package:sukoon_ui/src/sukoon/v38/sukoon_templates_v38.dart';

// Sukoon UI v38 — games / podcast / social maps kits and
// templates (kits twenty-two to twenty-four). Recorded game
// sessions with score/win permille, streaks, level bands and
// category shares summing to 10000; podcast episodes in
// seconds with download bytes against a budget in basis
// points and a queue re-timed at speed permille; social
// maps with no precise coordinates, sharing off by default
// and effectively-shared exactly zero. Templates: complete
// deterministic 22-file projects pinned to v38.0.0, deflate
// ZIP round-trip, the twenty-four-kit map registry
// cross-checked against the real v30–v38 template
// catalogues (24/24, previous 21/21, earlier 18/18, mid
// 15/15 and earliest 12/12 stated), pre-publish v38
// (layered on v37) catching planted secrets / stale refs /
// vague domains, and the APK smoke model never claiming a
// built APK it did not build. JSON round-trips, auditInput
// re-verified through SukoonSlopAudit.check, tap
// interactions light + dark.

Widget _host(Widget child, {Size size = const Size(390, 844)}) =>
    Directionality(
      textDirection: TextDirection.rtl,
      child: MediaQuery(
        data: MediaQueryData(size: size),
        child: SizedBox(width: size.width, height: size.height, child: child),
      ),
    );

void main() {
  group('exact helpers (permille, bytes, speed, radius)', () {
    test('permille floors and formats in Arabic', () {
      expect(sukoonKitsV38Version, '38.0.0');
      expect(sukoonPermilleV38(9630, 11600), 830);
      expect(sukoonPermilleV38(11730, 18360), 638);
      expect(sukoonPermilleV38(2, 3), 666);
      expect(sukoonPermilleV38(5, 0), 0);
      expect(sukoonFormatPermilleArV38(830), '٨٣٪');
      expect(sukoonFormatPermilleArV38(638), '٦٣٫٨٪');
      expect(sukoonBasisPointSharesV38(<int>[1, 1, 1]), <int>[
        3334,
        3333,
        3333,
      ]);
      expect(sukoonCeilDivV38(4650000, 1500), 3100);
      expect(sukoonCeilDivV38(1000, 1500), 1);
      expect(sukoonFormatBasisPointsArV38(4396), '٤٣٫٩٪');
    });

    test('bytes, speed and radius format exactly', () {
      expect(sukoonFormatBytesArV38(219840000), '٢١٩٫٨٤ ميجابايت');
      expect(sukoonFormatBytesArV38(500000000), '٥٠٠ ميجابايت');
      expect(sukoonFormatBytesArV38(280160000), '٢٨٠٫١٦ ميجابايت');
      expect(sukoonFormatBytesArV38(1500), '١٫٥ كيلوبايت');
      expect(sukoonFormatBytesArV38(42), '٤٢ بايت');
      expect(sukoonFormatBytesArV38(0), '٠ بايت');
      expect(sukoonFormatBytesArV38(1500000000), '١٫٥ جيجابايت');
      expect(sukoonFormatSpeedArV38(1000), '١×');
      expect(sukoonFormatSpeedArV38(1500), '١٫٥×');
      expect(sukoonFormatSpeedArV38(1250), '١٫٢٥×');
      expect(sukoonFormatSpeedArV38(500), '٠٫٥×');
      expect(sukoonFormatRadiusArV38(500), '٥٠٠ متر');
      expect(sukoonFormatRadiusArV38(1500), '١٫٥ كم');
      expect(sukoonFormatRadiusArV38(5000), '٥ كم');
    });

    test('streaks and kit kinds name the three new domains', () {
      expect(sukoonCurrentStreakV38(<int>{0, 1, 2, 3, 4, 5}), 6);
      expect(sukoonLongestStreakV38(<int>{0, 1, 2, 3, 6, 8, 12}), 4);
      expect(SukoonKitKindV38.values, hasLength(3));
      expect(
        SukoonKitKindV38.values.map((SukoonKitKindV38 k) => k.kitId).toList(),
        <String>['games', 'podcast', 'social-maps'],
      );
      expect(SukoonKitKindV38.games.labelAr, 'الألعاب');
      expect(SukoonKitKindV38.socialMaps.noteAr, contains('مقفولة'));
    });
  });

  group('games state (scores, streaks, achievements)', () {
    test('sample: totals, permille, level and streak derived exactly', () {
      final SukoonGamesStateV38 s = sukoonGamesSampleV38();
      expect(s.sessionCount, 8);
      expect(s.totalScore, 9630);
      expect(s.totalMaxScore, 11600);
      expect(s.scorePermille, 830);
      expect(s.winCount, 6);
      expect(s.winPermille, 750);
      expect(s.totalMinutes, 171);
      expect(s.averageScore, 1203);
      expect(s.bestScore, 1840);
      expect(s.level, 4);
      expect(s.pointsIntoLevel, 2130);
      expect(s.pointsToNextLevel, 370);
      expect(s.levelPermille, 852);
      expect(s.currentStreak, 6);
      expect(s.longestStreak, 6);
      expect(s.playedDayCount, 6);
      expect(s.sessionById('g1')!.scorePermille, 920);
      expect(s.sessionById('g6')!.scorePermille, 533);
    });

    test('category shares are largest-remainder bp summing to 10000', () {
      final SukoonGamesStateV38 s = sukoonGamesSampleV38();
      expect(s.categoryScore(SukoonGameCategoryV38.puzzle), 3550);
      expect(s.categoryScore(SukoonGameCategoryV38.strategy), 1560);
      expect(s.categoryScore(SukoonGameCategoryV38.arcade), 3070);
      expect(s.categoryScore(SukoonGameCategoryV38.words), 1450);
      expect(s.categoryScore(SukoonGameCategoryV38.other), 0);
      expect(s.categoryShareBasisPoints, <int>[3686, 1620, 3188, 1506, 0]);
      expect(
        s.categoryShareBasisPoints.fold<int>(0, (int a, int b) => a + b),
        10000,
      );
      expect(s.categorySessionCount(SukoonGameCategoryV38.puzzle), 2);
    });

    test('achievements unlock at target; progress caps at target', () {
      final SukoonGamesStateV38 s = sukoonGamesSampleV38();
      expect(s.achievementCount, 6);
      expect(s.unlockedCount, 3);
      expect(s.achievementPermille, 500);
      expect(s.countedAchievementProgress, 313);
      expect(s.achievementTargetTotal, 390);
      expect(s.achievementProgressPermille, 802);
      expect(s.achievementById('a2')!.remaining, 13);
      expect(s.achievementById('a2')!.progressPermille, 740);
      const SukoonAchievementV38 over = SukoonAchievementV38(
        id: 'x',
        labelAr: 'زيادة',
        target: 10,
        progress: 14,
      );
      expect(over.unlocked, isTrue);
      expect(over.countedProgress, 10);
      expect(over.remaining, 0);
      expect(over.progressPermille, 1000);
    });

    test('empty state is honest zeros, level one', () {
      final SukoonGamesStateV38 s = SukoonGamesStateV38();
      expect(s.totalScore, 0);
      expect(s.scorePermille, 0);
      expect(s.winPermille, 0);
      expect(s.level, 1);
      expect(s.pointsToNextLevel, 2500);
      expect(s.currentStreak, 0);
      expect(s.categoryShareBasisPoints, <int>[0, 0, 0, 0, 0]);
      expect(s.achievementPermille, 0);
    });

    test('invalid records are rejected at construction', () {
      expect(
        () => SukoonGamesStateV38(
          sessions: const <SukoonGameSessionV38>[
            SukoonGameSessionV38(
              id: 'g',
              labelAr: 'فوق الحد',
              category: SukoonGameCategoryV38.puzzle,
              score: 1200,
              maxScore: 1000,
              minutes: 10,
              daysAgo: 0,
              won: true,
            ),
          ],
        ),
        throwsArgumentError,
      );
      expect(
        () => SukoonGamesStateV38(
          achievements: const <SukoonAchievementV38>[
            SukoonAchievementV38(
              id: 'a',
              labelAr: 'هدف صفر',
              target: 0,
              progress: 0,
            ),
          ],
        ),
        throwsArgumentError,
      );
    });

    test('controller mutations and named refusals', () {
      final SukoonGamesControllerV38 c = SukoonGamesControllerV38();
      addTearDown(c.dispose);
      expect(
        c.recordSession(
          const SukoonGameSessionV38(
            id: 'g9',
            labelAr: 'جلسة جديدة',
            category: SukoonGameCategoryV38.words,
            score: 370,
            maxScore: 800,
            minutes: 9,
            daysAgo: 0,
            won: false,
          ),
        ),
        SukoonGamesResultV38.sessionRecorded,
      );
      expect(c.state.totalScore, 10000);
      expect(c.state.level, 5);
      expect(c.state.pointsIntoLevel, 0);
      expect(
        c.recordSession(c.state.sessionById('g9')!),
        SukoonGamesResultV38.refusedDuplicateId,
      );
      expect(
        c.recordSession(
          const SukoonGameSessionV38(
            id: 'bad',
            labelAr: 'غلط',
            category: SukoonGameCategoryV38.arcade,
            score: -5,
            maxScore: 100,
            minutes: 5,
            daysAgo: 0,
            won: false,
          ),
        ),
        SukoonGamesResultV38.refusedInvalidScore,
      );
      expect(
        c.removeSession('nope'),
        SukoonGamesResultV38.refusedUnknownSession,
      );
      expect(c.removeSession('g9'), SukoonGamesResultV38.sessionRemoved);
      expect(c.state.totalScore, 9630);
      // Advance a2 by its exact remaining 13: it unlocks.
      expect(
        c.advanceAchievement('a2', 13),
        SukoonGamesResultV38.achievementAdvanced,
      );
      expect(c.state.achievementById('a2')!.unlocked, isTrue);
      expect(c.state.unlockedCount, 4);
      expect(
        c.advanceAchievement('a2', 1),
        SukoonGamesResultV38.refusedAlreadyUnlocked,
      );
      expect(
        c.advanceAchievement('a4', 0),
        SukoonGamesResultV38.refusedInvalidAmount,
      );
      expect(
        c.advanceAchievement('nope', 1),
        SukoonGamesResultV38.refusedUnknownAchievement,
      );
      expect(
        c.addAchievement(
          const SukoonAchievementV38(
            id: 'a7',
            labelAr: 'هدف جديد',
            target: 3,
            progress: 0,
          ),
        ),
        SukoonGamesResultV38.achievementAdded,
      );
      expect(SukoonGamesResultV38.refusedInvalidScore.isRefusal, isTrue);
      expect(SukoonGamesResultV38.sessionRecorded.isRefusal, isFalse);
      expect(c.state.honestyNoteAr, contains('مش تصنيف معتمد'));
    });
  });

  group('podcast state (seconds, bytes budget, queue at speed)', () {
    test('sample: listened, finished and storage derived exactly', () {
      final SukoonPodcastStateV38 s = sukoonPodcastSampleV38();
      expect(s.episodeCount, 6);
      expect(s.showCount, 3);
      expect(s.totalDurationSeconds, 18360);
      expect(s.listenedSeconds, 11730);
      expect(s.remainingSeconds, 6630);
      expect(s.listenedPermille, 638);
      expect(s.finishedCount, 2);
      expect(s.inProgressCount, 3);
      expect(s.unstartedCount, 1);
      expect(s.episodeById('p2')!.progressPermille, 347);
      expect(s.episodeById('p4')!.remainingSeconds, 360);
      expect(s.downloadedCount, 4);
      expect(s.downloadedBytesTotal, 219840000);
      expect(s.storageBudgetBytes, 500000000);
      expect(s.storageBudgetBasisPoints, 4396);
      expect(s.storageBudgetPermille, 439);
      expect(s.remainingBudgetBytes, 280160000);
    });

    test('queue remaining re-times at speed with ceiling division', () {
      final SukoonPodcastStateV38 s = sukoonPodcastSampleV38();
      expect(s.queueIds, <String>['p2', 'p4', 'p5']);
      expect(s.queueCount, 3);
      expect(s.queueDurationSeconds, 10440);
      expect(s.queueRemainingSeconds, 4650);
      expect(s.speedPermille, 1500);
      expect(s.speedLabelAr, '١٫٥×');
      expect(s.queueRemainingAtSpeedSeconds, 3100);
      expect(s.remainingAtSpeedSeconds(s.episodeById('p5')!), 1320);
      // Ceiling: 1 remaining second at triple speed is still
      // a whole second, never zero.
      final SukoonPodcastStateV38 fast = s.copyWith(speedPermille: 3000);
      expect(fast.queueRemainingAtSpeedSeconds, 1550);
      expect(
        fast.remainingAtSpeedSeconds(
          const SukoonPodcastEpisodeV38(
            id: 'x',
            showAr: 'برنامج',
            titleAr: 'ثانية',
            durationSeconds: 10,
            positionSeconds: 9,
          ),
        ),
        1,
      );
    });

    test('controller: position, download budget, queue, speed refusals', () {
      final SukoonPodcastControllerV38 c = SukoonPodcastControllerV38();
      addTearDown(c.dispose);
      expect(c.setPosition('p3', 990), SukoonPodcastResultV38.positionSaved);
      expect(c.state.episodeById('p3')!.progressPermille, 500);
      expect(
        c.setPosition('p3', 1981),
        SukoonPodcastResultV38.refusedInvalidPosition,
      );
      expect(
        c.setPosition('nope', 0),
        SukoonPodcastResultV38.refusedUnknownEpisode,
      );
      expect(c.markFinished('p3'), SukoonPodcastResultV38.episodeFinished);
      expect(c.state.finishedCount, 3);
      expect(c.enqueue('p3'), SukoonPodcastResultV38.refusedFinishedEpisode);
      expect(c.resetProgress('p3'), SukoonPodcastResultV38.progressReset);
      expect(c.enqueue('p3'), SukoonPodcastResultV38.queued);
      expect(c.enqueue('p3'), SukoonPodcastResultV38.refusedAlreadyQueued);
      expect(c.dequeue('p3'), SukoonPodcastResultV38.dequeued);
      expect(c.dequeue('p3'), SukoonPodcastResultV38.refusedNotQueued);
      // Download within budget, then one that exceeds it.
      expect(
        c.recordDownload('p3', 40000000),
        SukoonPodcastResultV38.downloadRecorded,
      );
      expect(c.state.downloadedBytesTotal, 259840000);
      expect(c.state.storageBudgetBasisPoints, 5196);
      expect(
        c.recordDownload('p3', 1000),
        SukoonPodcastResultV38.refusedAlreadyDownloaded,
      );
      expect(
        c.recordDownload('p5', 240160001),
        SukoonPodcastResultV38.refusedOverBudget,
      );
      expect(
        c.recordDownload('p5', 0),
        SukoonPodcastResultV38.refusedInvalidBytes,
      );
      expect(c.removeDownload('p3'), SukoonPodcastResultV38.downloadRemoved);
      expect(
        c.removeDownload('p3'),
        SukoonPodcastResultV38.refusedNotDownloaded,
      );
      expect(c.state.downloadedBytesTotal, 219840000);
      expect(c.setSpeedPermille(2000), SukoonPodcastResultV38.speedChanged);
      expect(c.state.queueRemainingAtSpeedSeconds, 2325);
      expect(
        c.setSpeedPermille(499),
        SukoonPodcastResultV38.refusedInvalidSpeed,
      );
      expect(
        c.setSpeedPermille(3001),
        SukoonPodcastResultV38.refusedInvalidSpeed,
      );
      expect(c.state.honestyNoteAr, contains('مش بيشغّل صوت'));
      expect(c.state.honestyNoteAr, contains('محول الصوت'));
    });

    test('invalid state rejected: speed, position, queue, budget', () {
      expect(
        () => SukoonPodcastStateV38(speedPermille: 100),
        throwsArgumentError,
      );
      expect(
        () => SukoonPodcastStateV38(
          episodes: const <SukoonPodcastEpisodeV38>[
            SukoonPodcastEpisodeV38(
              id: 'p',
              showAr: 'برنامج',
              titleAr: 'حلقة',
              durationSeconds: 60,
              positionSeconds: 61,
            ),
          ],
        ),
        throwsArgumentError,
      );
      expect(
        () => SukoonPodcastStateV38(
          episodes: const <SukoonPodcastEpisodeV38>[
            SukoonPodcastEpisodeV38(
              id: 'p',
              showAr: 'برنامج',
              titleAr: 'حلقة',
              durationSeconds: 60,
              downloadedBytes: 2000,
            ),
          ],
          storageBudgetBytes: 1000,
        ),
        throwsArgumentError,
      );
      expect(
        () => SukoonPodcastStateV38(queueIds: const <String>['ghost']),
        throwsArgumentError,
      );
    });
  });

  group('social maps state (privacy, approximate, shares)', () {
    test('sample: sharing off, effectively shared exactly zero', () {
      final SukoonSocialMapsStateV38 s = sukoonSocialMapsSampleV38();
      expect(s.sharingEnabled, isFalse);
      expect(s.approximateRadiusMeters, 500);
      expect(s.radiusLabelAr, '٥٠٠ متر');
      expect(s.placeCount, 6);
      expect(s.savedCount, 4);
      expect(s.totalVisits, 21);
      expect(s.checkInCount, 8);
      expect(s.privateCount, 6);
      expect(s.friendsCount, 2);
      expect(s.publicCount, 0);
      expect(s.intendedSharedCount, 2);
      expect(s.effectivelySharedCount, 0);
      expect(s.effectivelyPrivatePermille, 1000);
      expect(s.recentCheckInCount, 6);
      expect(s.currentStreak, 4);
      expect(s.longestStreak, 4);
      expect(s.mostVisitedPlace!.id, 'm1');
      expect(s.checkInsAtPlace('m1'), 2);
    });

    test('category shares by check-ins and visits sum to 10000', () {
      final SukoonSocialMapsStateV38 s = sukoonSocialMapsSampleV38();
      expect(s.categoryShareBasisPoints, <int>[5000, 1250, 1250, 1250, 1250]);
      expect(
        s.categoryShareBasisPoints.fold<int>(0, (int a, int b) => a + b),
        10000,
      );
      expect(s.categoryVisitShareBasisPoints, <int>[
        5238,
        1905,
        1429,
        952,
        476,
      ]);
      expect(
        s.categoryVisitShareBasisPoints.fold<int>(0, (int a, int b) => a + b),
        10000,
      );
      expect(s.categoryPlaceCount(SukoonPlaceCategoryV38.cafe), 2);
      expect(s.categoryVisits(SukoonPlaceCategoryV38.cafe), 11);
    });

    test('default-constructed state shares nothing', () {
      final SukoonSocialMapsStateV38 s = SukoonSocialMapsStateV38();
      expect(s.sharingEnabled, isFalse);
      expect(s.approximateRadiusMeters, 500);
      expect(s.effectivelySharedCount, 0);
      expect(s.categoryShareBasisPoints, <int>[0, 0, 0, 0, 0]);
      expect(s.mostVisitedPlace, isNull);
    });

    test('controller: sharing gate, radius floor, check-in visits', () {
      final SukoonSocialMapsControllerV38 c = SukoonSocialMapsControllerV38();
      addTearDown(c.dispose);
      // Non-private check-in while sharing is off: refused.
      expect(
        c.checkIn(
          const SukoonCheckInV38(
            id: 'c9',
            placeId: 'm2',
            daysAgo: 0,
            visibility: SukoonCheckInVisibilityV38.friends,
          ),
        ),
        SukoonSocialMapsResultV38.refusedSharingOff,
      );
      expect(c.state.checkInCount, 8);
      // Private check-in works and bumps visits by exactly one.
      expect(
        c.checkIn(const SukoonCheckInV38(id: 'c9', placeId: 'm2', daysAgo: 0)),
        SukoonSocialMapsResultV38.checkedIn,
      );
      expect(c.state.placeById('m2')!.visits, 5);
      expect(c.state.totalVisits, 22);
      expect(
        c.checkIn(const SukoonCheckInV38(id: 'c9', placeId: 'm2', daysAgo: 0)),
        SukoonSocialMapsResultV38.refusedDuplicateId,
      );
      expect(
        c.checkIn(
          const SukoonCheckInV38(id: 'c10', placeId: 'ghost', daysAgo: 0),
        ),
        SukoonSocialMapsResultV38.refusedUnknownPlace,
      );
      // Enabling sharing is explicit; then intent takes effect.
      expect(
        c.setSharingEnabled(true),
        SukoonSocialMapsResultV38.sharingChanged,
      );
      expect(c.state.effectivelySharedCount, 2);
      expect(c.state.effectivelyPrivatePermille, 777);
      expect(
        c.checkIn(
          const SukoonCheckInV38(
            id: 'c10',
            placeId: 'm2',
            daysAgo: 0,
            visibility: SukoonCheckInVisibilityV38.public,
          ),
        ),
        SukoonSocialMapsResultV38.checkedIn,
      );
      expect(c.state.effectivelySharedCount, 3);
      // Turning sharing back off re-holds everything.
      c.setSharingEnabled(false);
      expect(c.state.effectivelySharedCount, 0);
      expect(c.state.effectivelyPrivatePermille, 1000);
      // Radius: too precise and too wide refused by name.
      expect(
        c.setApproximateRadiusMeters(99),
        SukoonSocialMapsResultV38.refusedRadiusTooPrecise,
      );
      expect(
        c.setApproximateRadiusMeters(5001),
        SukoonSocialMapsResultV38.refusedRadiusTooWide,
      );
      expect(
        c.setApproximateRadiusMeters(1000),
        SukoonSocialMapsResultV38.radiusChanged,
      );
      expect(c.state.radiusLabelAr, '١ كم');
      // Places: save toggle, removal guard, check-in removal.
      expect(c.toggleSaved('m3'), SukoonSocialMapsResultV38.savedToggled);
      expect(c.state.savedCount, 5);
      expect(
        c.removePlace('m1'),
        SukoonSocialMapsResultV38.refusedPlaceHasCheckIns,
      );
      expect(
        c.removeCheckIn('nope'),
        SukoonSocialMapsResultV38.refusedUnknownCheckIn,
      );
      expect(c.removeCheckIn('c10'), SukoonSocialMapsResultV38.checkInRemoved);
      expect(c.state.privacyNoteAr, contains('المشاركة مقفولة افتراضيًا'));
      expect(c.state.privacyNoteAr, contains('مش بيخزن إحداثيات دقيقة'));
    });

    test('invalid radius and unknown place rejected at construction', () {
      expect(
        () => SukoonSocialMapsStateV38(approximateRadiusMeters: 50),
        throwsArgumentError,
      );
      expect(
        () => SukoonSocialMapsStateV38(
          checkIns: const <SukoonCheckInV38>[
            SukoonCheckInV38(id: 'c', placeId: 'ghost', daysAgo: 0),
          ],
        ),
        throwsArgumentError,
      );
    });
  });

  group('JSON round-trips and audit', () {
    test('all three states survive JSON exactly', () {
      final SukoonGamesStateV38 games = sukoonGamesSampleV38();
      expect(
        SukoonGamesStateV38.fromJson(
          jsonDecode(jsonEncode(games.toJson())) as Map<String, Object?>,
        ),
        games,
      );
      final SukoonPodcastStateV38 podcast = sukoonPodcastSampleV38();
      expect(
        SukoonPodcastStateV38.fromJson(
          jsonDecode(jsonEncode(podcast.toJson())) as Map<String, Object?>,
        ),
        podcast,
      );
      final SukoonSocialMapsStateV38 maps = sukoonSocialMapsSampleV38();
      expect(
        SukoonSocialMapsStateV38.fromJson(
          jsonDecode(jsonEncode(maps.toJson())) as Map<String, Object?>,
        ),
        maps,
      );
      expect(SukoonGamesStateV38.sample(), games);
      expect(SukoonPodcastStateV38.sample(), podcast);
      expect(SukoonSocialMapsStateV38.sample(), maps);
      expect(SukoonGamesStateV38.demo(), games);
      expect(SukoonPodcastStateV38.demo(), podcast);
      expect(SukoonSocialMapsStateV38.demo(), maps);
      // Sharing-off default survives a sparse JSON record.
      final SukoonSocialMapsStateV38 sparse = SukoonSocialMapsStateV38.fromJson(
        <String, Object?>{'places': <Object?>[], 'checkIns': <Object?>[]},
      );
      expect(sparse.sharingEnabled, isFalse);
      expect(sparse.approximateRadiusMeters, 500);
    });

    test('auditInput passes SukoonSlopAudit for all three kits', () {
      final List<SukoonSlopAuditInput> inputs = <SukoonSlopAuditInput>[
        sukoonGamesSampleV38().auditInput,
        sukoonPodcastSampleV38().auditInput,
        sukoonSocialMapsSampleV38().auditInput,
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

    testWidgets('games: advance achievement, add sample session', (
      WidgetTester tester,
    ) async {
      final SukoonGamesControllerV38 c = SukoonGamesControllerV38();
      addTearDown(c.dispose);
      final List<String> events = <String>[];
      await tester.pumpWidget(
        _host(SukoonGamesKitV38(controller: c, onEventAr: events.add)),
      );
      expect(find.textContaining('٩٬٦٣٠ نقطة'), findsWidgets);
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v38-games-achievement-advance-a4')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('v38-games-achievement-advance-a4')),
      );
      await tester.pumpAndSettle();
      expect(c.state.achievementById('a4')!.progress, 19);
      await scrollTo(tester, find.textContaining('مش تصنيف معتمد'));
      expect(find.textContaining('مش تصنيف معتمد'), findsWidgets);
      await scrollTo(tester, find.textContaining('سجّل جلسة ألغاز تجريبية'));
      await tester.tap(find.textContaining('سجّل جلسة ألغاز تجريبية'));
      await tester.pumpAndSettle();
      expect(c.state.sessionCount, 9);
      expect(c.state.totalScore, 10130);
      expect(events, isNotEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('podcast dark: queue toggle, speed chip, download', (
      WidgetTester tester,
    ) async {
      final SukoonPodcastControllerV38 c = SukoonPodcastControllerV38();
      addTearDown(c.dispose);
      await tester.pumpWidget(
        _host(SukoonPodcastKitV38(controller: c, dark: true)),
      );
      expect(find.textContaining('حلقات من'), findsWidgets);
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v38-podcast-queue-p3')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('v38-podcast-queue-p3')),
      );
      await tester.pumpAndSettle();
      expect(c.state.isQueued('p3'), isTrue);
      expect(c.state.queueRemainingSeconds, 6630);
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v38-podcast-speed-2000')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('v38-podcast-speed-2000')),
      );
      await tester.pumpAndSettle();
      expect(c.state.speedPermille, 2000);
      expect(c.state.queueRemainingAtSpeedSeconds, 3315);
      await scrollTo(tester, find.textContaining('مش بيشغّل صوت'));
      expect(find.textContaining('مش بيشغّل صوت'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('social maps: private check-in, sharing toggle', (
      WidgetTester tester,
    ) async {
      final SukoonSocialMapsControllerV38 c = SukoonSocialMapsControllerV38();
      addTearDown(c.dispose);
      final List<String> events = <String>[];
      await tester.pumpWidget(
        _host(SukoonSocialMapsKitV38(controller: c, onEventAr: events.add)),
      );
      expect(find.textContaining('المشاركة مقفولة'), findsWidgets);
      expect(c.state.effectivelySharedCount, 0);
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v38-maps-checkin-m3')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('v38-maps-checkin-m3')),
      );
      await tester.pumpAndSettle();
      expect(c.state.checkInCount, 9);
      expect(c.state.placeById('m3')!.visits, 4);
      expect(c.state.effectivelySharedCount, 0);
      await scrollTo(tester, find.textContaining('فعّل المشاركة التقريبية'));
      await tester.tap(find.textContaining('فعّل المشاركة التقريبية'));
      await tester.pumpAndSettle();
      expect(c.state.sharingEnabled, isTrue);
      expect(c.state.effectivelySharedCount, 2);
      expect(events, isNotEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('all three kits render dark without overflow', (
      WidgetTester tester,
    ) async {
      for (final Widget kit in <Widget>[
        const SukoonGamesKitV38(dark: true),
        const SukoonPodcastKitV38(dark: true),
        const SukoonSocialMapsKitV38(dark: true),
      ]) {
        await tester.pumpWidget(_host(kit));
        await tester.pumpAndSettle();
        expect(find.byType(ListView), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('template catalogue', () {
    test('games + podcast + social-maps, pinned v38, honest kits', () {
      expect(SukoonAppTemplateV38.values, hasLength(3));
      expect(sukoonTemplatesV38Version, '38.0.0');
      expect(sukoonTemplatesV38GitRef, 'v38.0.0');
      for (final SukoonAppTemplateV38 t in SukoonAppTemplateV38.values) {
        expect(t.kitId, t.id, reason: t.id);
        expect(t.kit, isNull, reason: t.id);
        expect(t.mediaSession, isFalse, reason: t.id);
        expect(t.screenFiles, hasLength(3), reason: t.id);
        expect(t.screenClasses, hasLength(3), reason: t.id);
        expect(t.screenLabelsAr, hasLength(3), reason: t.id);
        expect(t.recipe.island, isTrue, reason: t.id);
        expect(SukoonAppTemplateV38.byId(t.id), t, reason: t.id);
      }
      expect(SukoonAppTemplateV38.byId('wallet'), isNull);
      expect(SukoonAppTemplateV38.games.screenClasses, <String>[
        'SessionsScreen',
        'AchievementsScreen',
        'CategoriesScreen',
      ]);
      expect(
        SukoonAppTemplateV38.podcast.domainFile,
        'lib/domain/podcast_domain.dart',
      );
      expect(
        SukoonAppTemplateV38.socialMaps.packageId,
        'com.sukoon.socialmaps',
      );
    });
  });

  group('twenty-four-kit map registry', () {
    test('24 kits, 24 templates, coverage stated exactly', () {
      expect(SukoonKitMapV38.entries, hasLength(24));
      expect(SukoonKitMapV38.totalKits, 24);
      expect(SukoonKitMapV38.templatedKits, 24);
      expect(SukoonKitMapV38.missingTemplates, isEmpty);
      expect(SukoonKitMapV38.isComplete, isTrue);
      expect(SukoonKitMapV38.coveragePermille, 1000);
      expect(SukoonKitMapV38.coverageLabel, '24/24');
      expect(SukoonKitMapV38.previousCoverageLabel, '21/21');
      expect(SukoonKitMapV38.earlierCoverageLabel, '18/18');
      expect(SukoonKitMapV38.midCoverageLabel, '15/15');
      expect(SukoonKitMapV38.earliestCoverageLabel, '12/12');
      expect(SukoonKitMapV38.summaryAr, contains('24/24'));
      expect(SukoonKitMapV38.summaryAr, contains('21/21'));
      final Set<String> kitIds = SukoonKitMapV38.entries
          .map((SukoonKitMapEntryV38 e) => e.kitId)
          .toSet();
      expect(kitIds, hasLength(24));
      final Map<String, Object?> json = SukoonKitMapV38.toJson();
      expect(json['coverage'], '24/24');
      expect(json['previousCoverage'], '21/21');
      expect(json['earlierCoverage'], '18/18');
      expect(json['midCoverage'], '15/15');
      expect(json['earliestCoverage'], '12/12');
      expect(json['isComplete'], isTrue);
      expect(json['entries'], hasLength(24));
    });

    test('first twenty-one rows reuse the v37 registry exactly', () {
      for (int i = 0; i < SukoonKitMapV37.entries.length; i++) {
        final SukoonKitMapEntryV37 old = SukoonKitMapV37.entries[i];
        final SukoonKitMapEntryV38 row = SukoonKitMapV38.entries[i];
        expect(row.kitId, old.kitId, reason: old.kitId);
        expect(row.labelAr, old.labelAr, reason: old.kitId);
        expect(row.kitVersion, old.kitVersion, reason: old.kitId);
        expect(row.templateId, old.templateId, reason: old.kitId);
        expect(row.templateVersion, old.templateVersion, reason: old.kitId);
        expect(row.addedInV38, isFalse, reason: old.kitId);
      }
    });

    test('the three v38 kits arrive with their templates', () {
      for (final String kitId in <String>['games', 'podcast', 'social-maps']) {
        final SukoonKitMapEntryV38 entry = SukoonKitMapV38.byKitId(kitId)!;
        expect(entry.kitVersion, '38.0.0', reason: kitId);
        expect(entry.templateId, kitId, reason: kitId);
        expect(entry.templateVersion, '38.0.0', reason: kitId);
        expect(entry.addedInV38, isTrue, reason: kitId);
        expect(entry.hasTemplate, isTrue, reason: kitId);
        expect(entry.statusAr, contains('قالب كامل'), reason: kitId);
      }
      expect(SukoonKitMapV38.byKitId('wallet'), isNull);
      expect(
        SukoonKitMapV38.entries
            .where((SukoonKitMapEntryV38 e) => e.addedInV38)
            .length,
        3,
      );
      expect(
        SukoonKitKindV38.values.map((SukoonKitKindV38 k) => k.kitId).toSet(),
        <String>{'games', 'podcast', 'social-maps'},
      );
    });

    test('every registry template id exists in its real catalogue', () {
      // Cross-check against the shipped catalogues, not just
      // the registry's own claims (v30–v38).
      final Set<String> shippedTemplateIds = <String>{
        for (final SukoonAppTemplateV30 t in SukoonAppTemplateV30.values) t.id,
        for (final SukoonAppTemplateV31 t in SukoonAppTemplateV31.values) t.id,
        for (final SukoonAppTemplateV32 t in SukoonAppTemplateV32.values) t.id,
        for (final SukoonAppTemplateV33 t in SukoonAppTemplateV33.values) t.id,
        for (final SukoonAppTemplateV34 t in SukoonAppTemplateV34.values) t.id,
        for (final SukoonAppTemplateV35 t in SukoonAppTemplateV35.values) t.id,
        for (final SukoonAppTemplateV36 t in SukoonAppTemplateV36.values) t.id,
        for (final SukoonAppTemplateV37 t in SukoonAppTemplateV37.values) t.id,
        for (final SukoonAppTemplateV38 t in SukoonAppTemplateV38.values) t.id,
      };
      for (final SukoonKitMapEntryV38 e in SukoonKitMapV38.entries) {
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
          'games',
          'podcast',
          'social-maps',
        ]),
      );
    });
  });

  group('generated file sets', () {
    for (final SukoonAppTemplateV38 template in SukoonAppTemplateV38.values) {
      test('${template.id}: complete runnable project, 22 files', () {
        final SukoonTemplateProjectV38 project = SukoonTemplatesV38.generate(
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
        // Pubspec pinned to the exact v38 ref, no stale refs.
        final String pubspec = project.textFiles['pubspec.yaml']!;
        expect(pubspec, contains('ref: v38.0.0'));
        expect(pubspec, isNot(contains('v26.0.0')));
        expect(pubspec, isNot(contains('v37.0.0')));
        expect(pubspec, contains('name: ${project.spec.dartPackageName}'));
        // Arabic README: permissions, privacy, smoke honesty.
        final String readme = project.textFiles['README.md']!;
        expect(readme, contains('الأذونات وليه'));
        expect(readme, contains('سياسة الخصوصية'));
        expect(readme, contains('v38.0.0'));
        expect(readme, contains('24/24'));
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
        expect(meta['sukoonVersion'], '38.0.0');
        expect(meta['sukoonGitRef'], 'v38.0.0');
        expect(meta['domainFile'], template.domainFile);
        expect(meta['kitMapCoverage'], '24/24');
        expect(meta['previousKitMapCoverage'], '21/21');
        expect(meta['earlierKitMapCoverage'], '18/18');
        expect(meta['midKitMapCoverage'], '15/15');
        expect(meta['earliestKitMapCoverage'], '12/12');
        expect(project.summaryAr, contains('22 ملف'));
        expect(project.summaryAr, contains('24/24'));
      });

      test('${template.id}: generated code uses real Sukoon APIs', () {
        final SukoonTemplateProjectV38 project = SukoonTemplatesV38.generate(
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
        expect(allText, isNot(contains('v37.0.0')));
        expect(allText, isNot(contains('v36.0.0')));
        expect(allText, isNot(contains('v26.0.0')));
      });

      test('${template.id}: deterministic files and ZIP bytes', () {
        final SukoonTemplateProjectV38 a = SukoonTemplatesV38.generate(
          template,
        );
        final SukoonTemplateProjectV38 b = SukoonTemplatesV38.generate(
          template,
        );
        expect(a.textFiles, b.textFiles);
        expect(a.zipBytes, b.zipBytes);
        expect(a.zipFileName, endsWith('-sukoon-v38.zip'));
      });

      test('${template.id}: ZIP round-trips with CRC verification', () {
        final SukoonTemplateProjectV38 project = SukoonTemplatesV38.generate(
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
      final SukoonTemplateProjectV38 project =
          SukoonTemplatesV38.generatePodcast(
            spec: const SukoonProjectRecipeSpec(
              appNameAr: 'بودكاست الحي',
              appNameEn: 'Home Podcast',
              packageId: 'com.example.podcast',
              kits: <SukoonProjectKit>[],
            ),
          );
      expect(project.textFiles['lib/main.dart'], contains('بودكاست الحي'));
      expect(project.zipFileName, contains('home_podcast'));
      expect(project.fileCount, 22);
    });
  });

  group('exact math in generated domain code', () {
    test('games: score permille, shares sum 10000, honesty', () {
      final SukoonTemplateProjectV38 project =
          SukoonTemplatesV38.generateGames();
      final String domain = project.textFiles['lib/domain/games_domain.dart']!;
      final String domainTest = project.textFiles['test/domain_test.dart']!;
      expect(domain, contains('scorePermille'));
      expect(domain, contains('categoryShareBasisPoints'));
      expect(domain, contains('10000'));
      expect(domain, contains('مش تصنيف معتمد'));
      expect(domain, contains('تجريبية'));
      expect(domainTest, contains('9630'));
      expect(domainTest, contains('830'));
      expect(domainTest, contains('[3686, 1620, 3188, 1506, 0]'));
    });

    test('podcast: budget basis points, queue at speed, host note', () {
      final SukoonTemplateProjectV38 project =
          SukoonTemplatesV38.generatePodcast();
      final String domain =
          project.textFiles['lib/domain/podcast_domain.dart']!;
      final String domainTest = project.textFiles['test/domain_test.dart']!;
      expect(domain, contains('storageBudgetBasisPoints'));
      expect(domain, contains('queueRemainingAtSpeedSeconds'));
      expect(domain, contains('مش بيشغّل صوت'));
      expect(domainTest, contains('4396'));
      expect(domainTest, contains('3100'));
      expect(domainTest, contains('219840000'));
    });

    test('social maps: sharing off, effectively shared, shares', () {
      final SukoonTemplateProjectV38 project =
          SukoonTemplatesV38.generateSocialMaps();
      final String domain =
          project.textFiles['lib/domain/social_maps_domain.dart']!;
      final String domainTest = project.textFiles['test/domain_test.dart']!;
      expect(domain, contains('effectivelySharedCount'));
      expect(domain, contains('categoryShareBasisPoints'));
      expect(domain, contains('المشاركة مقفولة افتراضيًا'));
      expect(domain, contains('sharingEnabled = false'));
      expect(domainTest, contains('[5000, 1250, 1250, 1250, 1250]'));
      expect(domainTest, contains('مش بيخزن إحداثيات دقيقة'));
    });
  });

  group('pre-publish check v38', () {
    test('clean templates pass with a high score', () {
      for (final SukoonTemplateProjectV38 project
          in SukoonTemplatesV38.generateAll()) {
        final SukoonPrePublishReportV38 report = project.prePublish();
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
        expect(json['checkVersion'], '38.0.0');
        expect(json['kitMapCoverage'], '24/24');
        expect(json['previousKitMapCoverage'], '21/21');
        expect(json['score'], report.score);
      }
    });

    test('planted secrets are caught through the inherited layers', () {
      final SukoonTemplateProjectV38 project =
          SukoonTemplatesV38.generateGames();
      final Map<String, String> dirty = <String, String>{
        ...project.textFiles,
        'lib/config.dart': "const String apiKey = 'abcd1234efgh5678';\n",
      };
      final SukoonPrePublishReportV38 report =
          SukoonPrePublishCheckV38.checkFiles(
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

    test('v38 layer: stale v37 ref, vague domains, undeclared map', () {
      final SukoonTemplateProjectV38 games = SukoonTemplatesV38.generateGames();
      final Map<String, String> stale = <String, String>{
        ...games.textFiles,
        'README.md': '${games.textFiles['README.md']}\nمثبتة على v37.0.0\n',
      };
      final SukoonPrePublishReportV38 staleReport =
          SukoonPrePublishCheckV38.checkFiles(
            stale,
            binaryPaths: games.iconPngs.keys,
          );
      expect(
        staleReport.extraFindings.any(
          (SukoonPublishFinding f) => f.id == 'stale-ref-v38',
        ),
        isTrue,
      );

      final Map<String, String> vagueGames = <String, String>{
        ...games.textFiles,
        'lib/domain/games_domain.dart':
            '// دومين ألعاب من غير نقاط بالألف\n'
            'class Game { const Game(); }\n',
      };
      final SukoonPrePublishReportV38 vagueGamesReport =
          SukoonPrePublishCheckV38.checkFiles(
            vagueGames,
            binaryPaths: games.iconPngs.keys,
          );
      expect(
        vagueGamesReport.extraFindings.any(
          (SukoonPublishFinding f) => f.id == 'games-score-v38',
        ),
        isTrue,
      );

      final SukoonTemplateProjectV38 podcast =
          SukoonTemplatesV38.generatePodcast();
      final Map<String, String> vaguePodcast = <String, String>{
        ...podcast.textFiles,
        'lib/domain/podcast_domain.dart':
            '// دومين بودكاست من غير ميزانية ولا طابور\n'
            'class Episode { const Episode(); }\n',
      };
      final SukoonPrePublishReportV38 vaguePodcastReport =
          SukoonPrePublishCheckV38.checkFiles(
            vaguePodcast,
            binaryPaths: podcast.iconPngs.keys,
          );
      expect(
        vaguePodcastReport.extraFindings.any(
          (SukoonPublishFinding f) => f.id == 'podcast-storage-v38',
        ),
        isTrue,
      );

      final SukoonTemplateProjectV38 maps =
          SukoonTemplatesV38.generateSocialMaps();
      final Map<String, String> vagueMaps = <String, String>{
        ...maps.textFiles,
        'lib/domain/social_maps_domain.dart':
            '// دومين خرائط من غير مشترك فعلي ولا خصوصية\n'
            'class Place { const Place(); }\n',
      };
      final SukoonPrePublishReportV38 vagueMapsReport =
          SukoonPrePublishCheckV38.checkFiles(
            vagueMaps,
            binaryPaths: maps.iconPngs.keys,
          );
      expect(
        vagueMapsReport.extraFindings.any(
          (SukoonPublishFinding f) => f.id == 'social-maps-sharing-v38',
        ),
        isTrue,
      );

      final Map<String, String> undeclared = <String, String>{
        ...games.textFiles,
        'sukoon/template.json': games.textFiles['sukoon/template.json']!
            .replaceAll('24/24', '21/24'),
      };
      final SukoonPrePublishReportV38 undeclaredReport =
          SukoonPrePublishCheckV38.checkFiles(
            undeclared,
            binaryPaths: games.iconPngs.keys,
          );
      expect(
        undeclaredReport.extraFindings.any(
          (SukoonPublishFinding f) => f.id == 'kit-map-v38',
        ),
        isTrue,
      );
    });

    test('moving ref is caught', () {
      final SukoonTemplateProjectV38 project =
          SukoonTemplatesV38.generateSocialMaps();
      final Map<String, String> unpinned = <String, String>{
        ...project.textFiles,
        'pubspec.yaml': project.textFiles['pubspec.yaml']!.replaceAll(
          'ref: v38.0.0',
          'ref: main',
        ),
      };
      final SukoonPrePublishReportV38 report =
          SukoonPrePublishCheckV38.checkFiles(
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
      final SukoonTemplateProjectV38 project =
          SukoonTemplatesV38.generateGames();
      final SukoonApkSmokePlanV38 plan = project.smokePlan;
      expect(plan.steps, hasLength(6));
      expect(
        plan.steps.map((SukoonApkSmokeStepV38 s) => s.stage).toList(),
        SukoonApkSmokeStageV38.values,
      );
      expect(plan.steps.last.command, 'flutter build apk --debug');
      expect(plan.steps[1].command, contains('--project-name sukoon_games'));
      expect(plan.summaryAr, contains('مش إثبات'));
    });

    test('not-run and blocked results never claim a built APK', () {
      final SukoonApkSmokePlanV38 plan =
          SukoonTemplatesV38.generatePodcast().smokePlan;
      final SukoonApkSmokeResultV38 notRun = SukoonApkSmokeResultV38.notRun(
        plan,
      );
      expect(notRun.apkBuilt, isFalse);
      expect(notRun.summaryAr, contains('مفيش APK مبني'));

      final List<SukoonApkSmokeStepV38> steps = <SukoonApkSmokeStepV38>[
        for (final SukoonApkSmokeStepV38 s in plan.steps)
          switch (s.stage) {
            SukoonApkSmokeStageV38.buildApk => s.copyWith(
              status: SukoonApkSmokeStatusV38.blocked,
              exitCode: 1,
              detailAr: 'Gradle: Connection refused (sandbox)',
            ),
            SukoonApkSmokeStageV38.analyze || SukoonApkSmokeStageV38.test =>
              s.copyWith(status: SukoonApkSmokeStatusV38.passed, exitCode: 0),
            _ => s.copyWith(status: SukoonApkSmokeStatusV38.passed),
          },
      ];
      final SukoonApkSmokeResultV38 blocked = SukoonApkSmokeResultV38(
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
      final SukoonApkSmokePlanV38 plan =
          SukoonTemplatesV38.generateSocialMaps().smokePlan;
      final SukoonApkSmokeResultV38 done = SukoonApkSmokeResultV38(
        templateId: plan.templateId,
        steps: <SukoonApkSmokeStepV38>[
          for (final SukoonApkSmokeStepV38 s in plan.steps)
            s.copyWith(status: SukoonApkSmokeStatusV38.passed, exitCode: 0),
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
      final List<SukoonTemplateProjectV38> projects =
          SukoonTemplatesV38.generateAll();
      SukoonAppTemplateV38? tapped;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.rtl,
          child: SukoonTemplatesCardV38(
            projects: projects,
            onTemplateTap: (SukoonAppTemplateV38 t) => tapped = t,
          ),
        ),
      );
      expect(find.textContaining('تطبيق ألعاب'), findsOneWidget);
      expect(find.textContaining('تطبيق بودكاست'), findsOneWidget);
      expect(find.textContaining('تطبيق خرائط اجتماعية'), findsOneWidget);
      expect(find.textContaining('24/24'), findsWidgets);
      expect(find.textContaining('/100'), findsNWidgets(3));
      await tester.tap(find.textContaining('تطبيق بودكاست'));
      expect(tapped, SukoonAppTemplateV38.podcast);
      expect(tester.takeException(), isNull);
    });

    testWidgets('kit map card lists all twenty-four kits as templated', (
      WidgetTester tester,
    ) async {
      SukoonKitMapEntryV38? tapped;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.rtl,
          child: SingleChildScrollView(
            child: SukoonKitMapCardV38(
              dark: true,
              onEntryTap: (SukoonKitMapEntryV38 e) => tapped = e,
            ),
          ),
        ),
      );
      expect(find.textContaining('خريطة الكيتس 24/24'), findsOneWidget);
      expect(find.text('قالب كامل'), findsNWidgets(24));
      expect(find.text('ناقص'), findsNothing);
      expect(find.textContaining('جديد في v38'), findsNWidgets(3));
      await tester.ensureVisible(find.text('البودكاست'));
      await tester.tap(find.text('البودكاست'));
      expect(tapped?.kitId, 'podcast');
      expect(tester.takeException(), isNull);
    });
  });
}
