import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v26/sukoon_anti_slop_v26.dart';
import 'package:sukoon_ui/src/sukoon/v32/sukoon_kits_v32.dart';

// Sukoon UI v32 kits — social / commerce / media as interactive
// ledgers. Derived social counts and composer refusal by name;
// commerce in exact piastres (coupon cap, zoned shipping, VAT,
// stock refusal, frozen order); media queue/play in whole
// seconds and permille, deterministic shuffle, byte-exact
// downloads. JSON round-trips, auditInput re-verified through
// SukoonSlopAudit.check, and tap interactions light + dark.

Widget _host(Widget child, {Size size = const Size(390, 844)}) =>
    Directionality(
      textDirection: TextDirection.rtl,
      child: MediaQuery(
        data: MediaQueryData(size: size),
        child: SizedBox(width: size.width, height: size.height, child: child),
      ),
    );

void main() {
  group('exact helpers (permille, clock, bytes, age)', () {
    test('permille floors and formats in Arabic', () {
      expect(sukoonKitsV32Version, '32.0.0');
      expect(sukoonPermilleV32(1, 6), 166);
      expect(sukoonPermilleV32(75, 176), 426);
      expect(sukoonPermilleV32(5, 0), 0);
      expect(sukoonFormatPermilleArV32(426), '٤٢٫٦٪');
      expect(sukoonFormatPermilleArV32(600), '٦٠٪');
      expect(sukoonBasisPointSharesV32(<int>[29000, 21000]), <int>[5800, 4200]);
    });

    test('clock, bytes and age are integer-exact Arabic', () {
      expect(sukoonFormatClockArV32(75), '١:١٥');
      expect(sukoonFormatClockArV32(820), '١٣:٤٠');
      expect(sukoonFormatClockArV32(3725), '١:٠٢:٠٥');
      expect(sukoonFormatBytesArV32(5242880), '٥٫٠ م.ب');
      expect(sukoonFormatAgeArV32(0), 'دلوقتي');
      expect(sukoonFormatAgeArV32(35), 'منذ ٣٥ دقيقة');
      expect(sukoonFormatAgeArV32(180), 'منذ ٣ ساعات');
      expect(sukoonFormatAgeArV32(2880), 'منذ يومين');
    });
  });

  group('social state (derived counts, composer rules)', () {
    test('sample: feed, discover, suggestions, counts derived', () {
      final SukoonSocialStateV32 s = sukoonSocialSampleV32();
      expect(s.followingOf(s.meId), 2);
      expect(s.followersOf(s.meId), 128);
      // Sara base 1240 + your follow edge = 1241, exactly one.
      expect(s.followersOf('sara'), 1241);
      expect(s.followersOf('nour'), 2315);
      expect(s.feedPosts.map((SukoonPostV32 p) => p.id), <String>[
        'p-sara-1',
        'p-omar-1',
        'p-me-1',
        'p-sara-2',
      ]);
      expect(s.discoverPosts.map((SukoonPostV32 p) => p.id), <String>[
        'p-nour-1',
        'p-layla-1',
      ]);
      expect(s.suggestions.map((SukoonProfileV32 p) => p.id), <String>[
        'nour',
        'layla',
      ]);
      // Omar post base 87 + your like = 88.
      expect(s.likesOf(s.postById('p-omar-1')!), 88);
      expect(s.likesOf(s.postById('p-sara-1')!), 42);
      expect(s.totalComments, 5);
      expect(s.myPostCount, 1);
      expect(s.myReceivedLikes, 19);
      expect(s.myReceivedComments, 1);
      expect(s.savedPermille, 166);
    });

    test('composer validation names every refusal', () {
      final SukoonSocialStateV32 s = sukoonSocialSampleV32();
      expect(s.canPublish, isTrue);
      expect(s.draftRemaining, 227);
      expect(s.composerIssues('   '), <SukoonComposerIssueV32>[
        SukoonComposerIssueV32.empty,
      ]);
      expect(
        s.composerIssues('أ' * 281),
        contains(SukoonComposerIssueV32.tooLong),
      );
      expect(
        s.composerIssues('سطر #أ #ب #ج #د #هـ #و'),
        contains(SukoonComposerIssueV32.hashtagFlood),
      );
      expect(
        s.composerIssues('https://example.com'),
        contains(SukoonComposerIssueV32.linkOnly),
      );
      expect(s.commentRefusalAr(''), isNotNull);
      expect(s.commentRefusalAr('أ' * 141), isNotNull);
      expect(s.commentRefusalAr('تعليق قصير'), isNull);
    });

    test('controller: follow/like/save move counts by exactly one', () {
      final SukoonSocialControllerV32 c = SukoonSocialControllerV32();
      addTearDown(c.dispose);
      expect(c.toggleFollow('nour'), isTrue);
      expect(c.state.followersOf('nour'), 2316);
      expect(c.state.followingOf(c.state.meId), 3);
      expect(c.state.feedPosts.length, 5);
      expect(c.toggleFollow('nour'), isTrue);
      expect(c.state.followersOf('nour'), 2315);
      expect(c.toggleFollow('me'), isFalse);
      expect(c.toggleFollow('ghost'), isFalse);
      expect(c.toggleLike('p-sara-1'), isTrue);
      expect(c.state.likesOf(c.state.postById('p-sara-1')!), 43);
      expect(c.toggleSave('p-sara-1'), isTrue);
      expect(c.state.savedPostIds.length, 2);
      expect(c.toggleLike('ghost'), isFalse);
    });

    test('controller: publish, comment, delete own — refusals hold', () {
      final SukoonSocialControllerV32 c = SukoonSocialControllerV32();
      addTearDown(c.dispose);
      final String? id = c.publish();
      expect(id, 'mine-1');
      expect(c.state.myPostCount, 2);
      expect(c.state.feedPosts.first.id, 'mine-1');
      expect(c.state.composerDraft, '');
      expect(c.publish(), isNull); // empty draft refused
      expect(c.publish('#أ #ب #ج #د #هـ #و سطر'), isNull);
      expect(c.addComment('p-sara-1', 'نقطة واضحة، شكرًا.'), isTrue);
      expect(c.state.postById('p-sara-1')!.commentCount, 3);
      expect(c.addComment('p-sara-1', '   '), isFalse);
      expect(c.addComment('ghost', 'سلام'), isFalse);
      expect(c.deleteOwnPost('p-sara-1'), isFalse); // not yours
      expect(c.deleteOwnPost('mine-1'), isTrue);
      expect(c.state.myPostCount, 1);
    });
  });

  group('commerce state (exact piastres, stock, frozen order)', () {
    test('sample totals: free shipping at threshold, VAT exact', () {
      final SukoonCommerceStateV32 s = sukoonCommerceSampleV32();
      expect(s.subtotalPiasters, 50000);
      expect(s.cartItemCount, 3);
      expect(s.discountPiasters, 0);
      expect(s.freeShipping, isTrue);
      expect(s.shippingPiasters, 0);
      expect(s.taxPiasters, 7000);
      expect(s.totalPiasters, 57000);
      expect(s.total.formatAr(), '٥٧٠ ج.م');
      expect(s.compareAtSavingsPiasters, 12000);
      expect(s.categorySharesBasisPoints, <String, int>{
        'مكتبية': 5800,
        'بيت': 4200,
      });
      expect(
        s.categorySharesBasisPoints.values.fold<int>(
          0,
          (int a, int b) => a + b,
        ),
        10000,
      );
      expect(s.availableOf('notebook'), 22);
      expect(s.productById('bag')!.inStock, isFalse);
      expect(s.productById('bottle')!.discountPermille, 200);
    });

    test('coupon: discount drops below free-shipping, totals exact', () {
      final SukoonCommerceControllerV32 c = SukoonCommerceControllerV32();
      addTearDown(c.dispose);
      expect(c.applyCoupon('ahlan10'), SukoonCouponResultV32.applied);
      expect(c.state.discountPiasters, 5000);
      expect(c.state.discountedSubtotalPiasters, 45000);
      expect(c.state.freeShipping, isFalse);
      expect(c.state.shippingPiasters, 4500);
      expect(c.state.taxPiasters, 6300);
      expect(c.state.totalPiasters, 55800);
      expect(c.state.toFreeShippingPiasters, 5000);
      // Zone change moves only the shipping line.
      c.setZone(SukoonShippingZoneV32.upper);
      expect(c.state.shippingPiasters, 9000);
      expect(c.state.totalPiasters, 60300);
      c.setZone(SukoonShippingZoneV32.cairo);
      // Below-minimum and unknown coupons refuse by name.
      expect(c.applyCoupon('SUKOON15'), SukoonCouponResultV32.belowMinimum);
      expect(c.applyCoupon('NOPE'), SukoonCouponResultV32.unknownCode);
      expect(c.state.appliedCouponCode, 'AHLAN10');
      // Coupon cap and minimum in the value object itself.
      final SukoonCouponV32 coupon = c.state.couponByCode('AHLAN10')!;
      expect(coupon.discountFor(200000), 10000);
      expect(coupon.discountFor(29999), 0);
    });

    test('stock refusal is named and never clamps', () {
      final SukoonCommerceControllerV32 c = SukoonCommerceControllerV32();
      addTearDown(c.dispose);
      expect(c.addToCart('bag'), SukoonCartResultV32.outOfStock);
      expect(c.addToCart('ghost'), SukoonCartResultV32.unknownProduct);
      expect(c.addToCart('lamp', 5), SukoonCartResultV32.exceedsStock);
      expect(c.state.quantityInCart('lamp'), 0);
      expect(c.addToCart('lamp', 4), SukoonCartResultV32.done);
      expect(c.addToCart('lamp'), SukoonCartResultV32.exceedsStock);
      expect(c.setQuantity('mug', 10), SukoonCartResultV32.exceedsStock);
      expect(c.state.quantityInCart('mug'), 1);
      expect(c.setQuantity('mug', 0), SukoonCartResultV32.done);
      expect(c.state.quantityInCart('mug'), 0);
      expect(() => c.addToCart('pen', 0), throwsArgumentError);
    });

    test('checkout freezes order, decrements stock, clears cart', () {
      final SukoonCommerceControllerV32 c = SukoonCommerceControllerV32();
      addTearDown(c.dispose);
      c.applyCoupon('AHLAN10');
      final SukoonOrderV32? order = c.checkout();
      expect(order, isNotNull);
      expect(order!.id, 'order-1');
      expect(order.subtotalPiasters, 50000);
      expect(order.discountPiasters, 5000);
      expect(order.shippingPiasters, 4500);
      expect(order.taxPiasters, 6300);
      expect(order.totalPiasters, 55800);
      expect(order.linesSumToSubtotal, isTrue);
      expect(order.couponCode, 'AHLAN10');
      expect(c.state.cartIsEmpty, isTrue);
      expect(c.state.appliedCouponCode, isNull);
      expect(c.state.productById('notebook')!.stock, 22);
      expect(c.state.productById('mug')!.stock, 8);
      expect(c.checkout(), isNull); // empty cart
      // A later catalog price edit cannot rewrite the order.
      final SukoonCommerceStateV32 edited = c.state.copyWith(
        products: <SukoonProductV32>[
          for (final SukoonProductV32 p in c.state.products)
            p.id == 'notebook' ? p.copyWith(pricePiasters: 99900) : p,
        ],
      );
      expect(edited.lastOrder!.totalPiasters, 55800);
      expect(edited.lastOrder!.lines.first.unitPricePiasters, 14500);
      // Order steps advance to delivered and stop.
      expect(c.advanceOrder('order-1'), isTrue);
      expect(c.state.lastOrder!.step, SukoonOrderStepV32.preparing);
      expect(c.state.lastOrder!.step.progressPermille, 333);
      c.advanceOrder('order-1');
      c.advanceOrder('order-1');
      expect(c.state.lastOrder!.step, SukoonOrderStepV32.delivered);
      expect(c.advanceOrder('order-1'), isFalse);
      expect(c.state.ordersTotalPiasters, 55800);
    });
  });

  group('media state (queue, progress, playlists, downloads)', () {
    test('sample: progress, queue sums, playlist durations, bytes', () {
      final SukoonMediaStateV32 s = sukoonMediaSampleV32();
      expect(s.currentTrack!.id, 'ney-1');
      expect(s.isPlaying, isFalse);
      expect(s.progressPermille, 426);
      expect(s.remainingSeconds, 101);
      expect(s.queueDurationSeconds, 820);
      expect(s.queueElapsedSeconds, 262);
      expect(s.queueProgressPermille, 319);
      expect(s.nextTrackId, 'oud-1');
      expect(s.playlistDurationSeconds(s.playlistById('morning')!), 577);
      expect(s.playlistDurationSeconds(s.playlistById('evening')!), 2615);
      expect(s.downloadedCount, 2);
      expect(s.downloadingCount, 1);
      expect(s.downloadedBytesOf('oud-1'), 3355443);
      expect(s.downloadedBytes, 17773363);
      expect(s.storagePermille, 33);
      expect(s.libraryDurationSeconds, 3192);
    });

    test('transport: play, seek clamp, tick across tracks, repeat', () {
      final SukoonMediaControllerV32 c = SukoonMediaControllerV32();
      addTearDown(c.dispose);
      c.togglePlay();
      expect(c.state.isPlaying, isTrue);
      c.seek(9999);
      expect(c.state.positionSeconds, 176);
      c.seek(75);
      // 75 + 101 crosses exactly into the next track at 0.
      expect(c.tick(101), isTrue);
      expect(c.state.currentTrackId, 'oud-1');
      expect(c.state.positionSeconds, 0);
      // Paused tick does nothing.
      c.togglePlay();
      expect(c.tick(30), isFalse);
      expect(c.state.positionSeconds, 0);
      c.togglePlay();
      // Previous at position 0 steps back; past 3s restarts.
      expect(c.previous(), isTrue);
      expect(c.state.currentTrackId, 'ney-1');
      c.seek(40);
      expect(c.previous(), isTrue);
      expect(c.state.currentTrackId, 'ney-1');
      expect(c.state.positionSeconds, 0);
      // Repeat-one: crossing the end restarts the same track.
      c.cycleRepeat();
      c.cycleRepeat();
      expect(c.state.repeatMode, SukoonRepeatModeV32.one);
      c.seek(170);
      expect(c.tick(10), isFalse);
      expect(c.state.currentTrackId, 'ney-1');
      expect(c.state.positionSeconds, 4);
      // Repeat off at queue end stops parked at the duration.
      c.cycleRepeat();
      expect(c.state.repeatMode, SukoonRepeatModeV32.off);
      c.playTrack('qanun-1');
      c.seek(240);
      c.tick(10);
      expect(c.state.isPlaying, isFalse);
      expect(c.state.positionSeconds, 243);
      expect(c.next(), isFalse);
    });

    test('shuffle is deterministic and keeps current first', () {
      final SukoonMediaControllerV32 a = SukoonMediaControllerV32();
      final SukoonMediaControllerV32 b = SukoonMediaControllerV32();
      addTearDown(a.dispose);
      addTearDown(b.dispose);
      a.toggleShuffle();
      b.toggleShuffle();
      expect(a.state.queueIds, b.state.queueIds);
      expect(a.state.queueIds.first, 'ney-1');
      expect(a.state.queueIds.toSet(), <String>{
        'piano-1',
        'ney-1',
        'oud-1',
        'qanun-1',
      });
      a.toggleShuffle();
      expect(a.state.shuffle, isFalse);
      // Unshuffle restores library order for the queued ids.
      expect(a.state.queueIds, <String>[
        'oud-1',
        'piano-1',
        'qanun-1',
        'ney-1',
      ]);
      // Queue edits: duplicates and current removal refused.
      expect(a.enqueue('ney-1'), isFalse);
      expect(a.enqueue('pod-1'), isTrue);
      expect(a.removeFromQueue('ney-1'), isFalse);
      expect(a.removeFromQueue('pod-1'), isTrue);
    });

    test('playlists and download lifecycle with exact bytes', () {
      final SukoonMediaControllerV32 c = SukoonMediaControllerV32();
      addTearDown(c.dispose);
      expect(c.togglePlaylistTrack('morning', 'qanun-1'), isTrue);
      expect(
        c.state.playlistDurationSeconds(c.state.playlistById('morning')!),
        820,
      );
      expect(c.togglePlaylistTrack('morning', 'qanun-1'), isFalse);
      expect(c.togglePlaylistTrack('ghost', 'qanun-1'), isNull);
      expect(c.playPlaylist('evening'), isTrue);
      expect(c.state.currentTrackId, 'pod-1');
      expect(c.state.queueIds, <String>['pod-1', 'qanun-1', 'vid-1']);
      // Download: advance to done pins permille and full bytes.
      expect(c.advanceDownload('oud-1', 200), isTrue);
      expect(c.state.downloadPermilleOf('oud-1'), 840);
      expect(c.advanceDownload('oud-1', 200), isTrue);
      expect(c.state.downloadStateOf('oud-1'), SukoonDownloadStateV32.done);
      expect(c.state.downloadedBytesOf('oud-1'), 5242880);
      expect(c.startDownload('oud-1'), isFalse); // already done
      // Failed retry keeps partial; pause/resume; delete frees.
      expect(c.startDownload('vid-1'), isTrue);
      expect(c.pauseDownload('vid-1'), isTrue);
      expect(c.advanceDownload('vid-1', 100), isFalse); // paused
      final int before = c.state.downloadedBytes;
      expect(c.deleteDownload('piano-1'), isTrue);
      expect(c.state.downloadedBytes, before - 4194304);
      expect(c.deleteDownload('piano-1'), isFalse);
    });
  });

  group('JSON round-trips and audit', () {
    test('all three states survive JSON exactly', () {
      final SukoonSocialStateV32 social = sukoonSocialSampleV32();
      final SukoonSocialStateV32 social2 = SukoonSocialStateV32.fromJson(
        (jsonDecode(jsonEncode(social.toJson())) as Map<String, Object?>),
      );
      expect(jsonEncode(social2.toJson()), jsonEncode(social.toJson()));

      final SukoonCommerceControllerV32 cc = SukoonCommerceControllerV32();
      addTearDown(cc.dispose);
      cc.applyCoupon('AHLAN10');
      cc.checkout();
      final SukoonCommerceStateV32 commerce2 = SukoonCommerceStateV32.fromJson(
        jsonDecode(jsonEncode(cc.state.toJson())) as Map<String, Object?>,
      );
      expect(jsonEncode(commerce2.toJson()), jsonEncode(cc.state.toJson()));
      expect(commerce2.lastOrder!.totalPiasters, 55800);

      final SukoonMediaStateV32 media = sukoonMediaSampleV32();
      final SukoonMediaStateV32 media2 = SukoonMediaStateV32.fromJson(
        jsonDecode(jsonEncode(media.toJson())) as Map<String, Object?>,
      );
      expect(jsonEncode(media2.toJson()), jsonEncode(media.toJson()));
    });

    test('auditInput passes SukoonSlopAudit for all three kits', () {
      final List<SukoonSlopAuditInput> inputs = <SukoonSlopAuditInput>[
        sukoonSocialSampleV32().auditInput,
        sukoonCommerceSampleV32().auditInput,
        sukoonMediaSampleV32().auditInput,
      ];
      for (final SukoonSlopAuditInput input in inputs) {
        final SukoonSlopAuditResult result = SukoonSlopAudit.check(input);
        expect(result.passed, isTrue, reason: result.summaryAr);
        expect(result.totalPoints, lessThanOrEqualTo(5));
      }
      expect(SukoonKitKindV32.values, hasLength(3));
      expect(SukoonKitKindV32.social.labelAr, 'التواصل');
      expect(SukoonKitKindV32.commerce.labelAr, 'التجارة');
      expect(SukoonKitKindV32.media.labelAr, 'الميديا');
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

    testWidgets('social: publish, like, follow', (WidgetTester tester) async {
      final SukoonSocialControllerV32 c = SukoonSocialControllerV32();
      addTearDown(c.dispose);
      final List<String> events = <String>[];
      await tester.pumpWidget(
        _host(SukoonSocialKitV32(controller: c, onEventAr: events.add)),
      );
      expect(find.textContaining('بتتابع ٢'), findsWidgets);
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v32-social-publish')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('v32-social-publish')),
      );
      await tester.pump();
      expect(c.state.myPostCount, 2);
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v32-like-p-sara-1')),
      );
      await tester.tap(find.byKey(const ValueKey<String>('v32-like-p-sara-1')));
      await tester.pump();
      expect(c.state.likesOf(c.state.postById('p-sara-1')!), 43);
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v32-follow-nour')),
      );
      await tester.tap(find.byKey(const ValueKey<String>('v32-follow-nour')));
      await tester.pump();
      expect(c.state.followersOf('nour'), 2316);
      expect(events, isNotEmpty);
    });

    testWidgets('commerce dark: coupon, add, checkout freezes', (
      WidgetTester tester,
    ) async {
      final SukoonCommerceControllerV32 c = SukoonCommerceControllerV32();
      addTearDown(c.dispose);
      await tester.pumpWidget(
        _host(SukoonCommerceKitV32(controller: c, dark: true)),
      );
      expect(find.textContaining('٥٧٠ ج.م'), findsWidgets);
      await scrollTo(tester, find.byKey(const ValueKey<String>('v32-add-bag')));
      await tester.tap(find.byKey(const ValueKey<String>('v32-add-bag')));
      await tester.pump();
      expect(c.state.quantityInCart('bag'), 0); // stock refusal
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v32-coupon-AHLAN10')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('v32-coupon-AHLAN10')),
      );
      await tester.pump();
      expect(c.state.totalPiasters, 55800);
      // Primary action is the last block; scroll to the end.
      for (int i = 0; i < 12; i++) {
        await tester.drag(find.byType(ListView).first, const Offset(0, -620));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.textContaining('إتمام الشراء'));
      await tester.pump();
      expect(c.state.lastOrder!.totalPiasters, 55800);
      expect(c.state.cartIsEmpty, isTrue);
    });

    testWidgets('media: play toggle, next, download advance', (
      WidgetTester tester,
    ) async {
      final SukoonMediaControllerV32 c = SukoonMediaControllerV32();
      addTearDown(c.dispose);
      await tester.pumpWidget(_host(SukoonMediaKitV32(controller: c)));
      expect(find.textContaining('٤٢٫٦٪'), findsWidgets);
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v32-media-toggle')),
      );
      await tester.tap(find.byKey(const ValueKey<String>('v32-media-toggle')));
      await tester.pump();
      expect(c.state.isPlaying, isTrue);
      await tester.tap(find.byKey(const ValueKey<String>('v32-media-next')));
      await tester.pump();
      expect(c.state.currentTrackId, 'oud-1');
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v32-dl-advance-oud-1')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('v32-dl-advance-oud-1')),
      );
      await tester.pump();
      expect(c.state.downloadPermilleOf('oud-1'), 840);
    });

    testWidgets('all three kits render dark without overflow', (
      WidgetTester tester,
    ) async {
      for (final Widget kit in <Widget>[
        const SukoonSocialKitV32(dark: true),
        const SukoonCommerceKitV32(dark: true),
        const SukoonMediaKitV32(dark: true),
      ]) {
        await tester.pumpWidget(_host(kit));
        await tester.pump();
        expect(tester.takeException(), isNull);
      }
    });
  });
}
