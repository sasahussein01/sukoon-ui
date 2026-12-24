// Sukoon v7 commerce / social / food / travel module tests:
// rendering + key interactions (add-to-cart totals, coupon, follow
// toggle, seat select, countdown, story advance, currency swap…).
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Widget _wrap(Widget child, {bool scroll = false}) {
  return MaterialApp(
    theme: SukoonTheme.light(),
    darkTheme: SukoonTheme.dark(),
    locale: const Locale('ar'),
    supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: Scaffold(body: scroll ? SingleChildScrollView(child: child) : child),
  );
}

void _phoneSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(900, 1800);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
}

void main() {
  group('commerce product', () {
    testWidgets('product page: pick size + qty, add to cart totals', (
      WidgetTester tester,
    ) async {
      _phoneSurface(tester);
      SukoonCommerceCartLine? added;
      await tester.pumpWidget(
        _wrap(
          SukoonCommerceProductPage(
            product: SukoonCommerceSamples.heroProduct,
            offers: SukoonCommerceSamples.offers,
            onAddToCart: (SukoonCommerceCartLine line) => added = line,
          ),
        ),
      );
      await tester.pump();
      expect(find.text('حذاء سكون رانر — إصدار البتلة'), findsOneWidget);
      expect(find.byType(SukoonCommerceGallery), findsOneWidget);

      // Adding without a size shows the hint and does not submit.
      await tester.tap(find.text('أضف إلى السلة'));
      await tester.pump();
      expect(added, isNull);
      expect(find.text('اختار المقاس الأول عشان نكمّل'), findsOneWidget);

      // Pick size 42, raise quantity to 2, add.
      await tester.ensureVisible(find.text('٤٢'));
      await tester.tap(find.text('٤٢'));
      await tester.pump();
      await tester.ensureVisible(find.byIcon(Icons.add_rounded).last);
      await tester.tap(find.byIcon(Icons.add_rounded).last);
      await tester.pump();
      await tester.tap(find.text('أضف إلى السلة'));
      await tester.pump();
      expect(added, isNotNull);
      expect(added!.quantity, 2);
      expect(added!.size?.id, '42');
      expect(added!.total, 1899 * 2);
    });

    testWidgets('gallery swipes and dots move', (WidgetTester tester) async {
      _phoneSurface(tester);
      int page = -1;
      await tester.pumpWidget(
        _wrap(
          SukoonCommerceGallery(
            product: SukoonCommerceSamples.heroProduct,
            onPageChanged: (int i) => page = i,
          ),
        ),
      );
      await tester.pump();
      await tester.drag(
        find.byType(SukoonCommerceGallery),
        const Offset(300, 0),
      );
      await tester.pumpAndSettle();
      // RTL: dragging right advances to the next photo.
      expect(page, 1);
    });

    testWidgets('flash sale countdown ticks down', (WidgetTester tester) async {
      _phoneSurface(tester);
      final DateTime t0 = DateTime(2026, 12, 24, 12);
      DateTime fakeNow = t0;
      bool finished = false;
      await tester.pumpWidget(
        _wrap(
          SukoonCommerceFlashSaleTimer(
            endsAt: t0.add(const Duration(seconds: 65)),
            now: () => fakeNow,
            onFinished: () => finished = true,
          ),
        ),
      );
      await tester.pump();
      expect(find.text('٠٥'), findsOneWidget); // 65s → 01:05
      fakeNow = t0.add(const Duration(seconds: 2));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('٠٣'), findsOneWidget);
      fakeNow = t0.add(const Duration(seconds: 66));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('انتهى العرض'), findsOneWidget);
      expect(finished, isTrue);
    });

    testWidgets('price comparison highlights cheapest and selects', (
      WidgetTester tester,
    ) async {
      _phoneSurface(tester);
      SukoonCommercePriceOffer? picked;
      await tester.pumpWidget(
        _wrap(
          SukoonCommercePriceComparison(
            offers: SukoonCommerceSamples.offers,
            onSelectOffer: (SukoonCommercePriceOffer o) => picked = o,
          ),
          scroll: true,
        ),
      );
      await tester.pump();
      expect(find.text('الأرخص'), findsOneWidget);
      // Official store: 1899 + free shipping is the cheapest in stock.
      await tester.tap(find.text('متجر سكون الرسمي'));
      await tester.pump();
      expect(picked?.seller, 'متجر سكون الرسمي');
    });
  });

  group('commerce cart & checkout', () {
    testWidgets('cart totals, qty stepper, coupon apply', (
      WidgetTester tester,
    ) async {
      _phoneSurface(tester);
      List<SukoonCommerceCartLine> lines = SukoonCommerceSamples.cart;
      SukoonCommerceTotals? checkoutTotals;
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return _wrap(
              SukoonCommerceCartView(
                lines: lines,
                onLinesChanged: (List<SukoonCommerceCartLine> next) =>
                    setState(() => lines = next),
                onCheckout: (SukoonCommerceTotals t) => checkoutTotals = t,
              ),
            );
          },
        ),
      );
      await tester.pump();
      // 1899 + 449*2 = 2797, free shipping over 500.
      expect(find.textContaining('٢٬٧٩٧'), findsWidgets);
      expect(find.text('مبروك! الشحن مجاني على طلبك'), findsOneWidget);

      // Raise the bottle quantity 2 → 3 via its stepper (+ icon, 2nd line).
      await tester.tap(find.byIcon(Icons.add_rounded).at(1));
      await tester.pump();
      expect(lines[1].quantity, 3);
      expect(find.textContaining('٣٬٢٤٦'), findsWidgets); // 1899+449*3

      // Apply SUKOON10 → 10% off.
      await tester.enterText(find.byType(TextField), 'SUKOON10');
      await tester.tap(find.text('تطبيق'));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('خصم ١٠٪ اتطبّق على طلبك'), findsOneWidget);
      expect(find.text('خصم الكوبون'), findsOneWidget);

      await tester.tap(find.text('إتمام الشراء'));
      await tester.pump();
      expect(checkoutTotals, isNotNull);
      expect(checkoutTotals!.discount, closeTo(324.6, 0.01));
      expect(checkoutTotals!.total, closeTo(3246 - 324.6, 0.01));
    });

    testWidgets('coupon invalid + below-minimum states', (
      WidgetTester tester,
    ) async {
      _phoneSurface(tester);
      final List<SukoonCommerceCouponResult> results =
          <SukoonCommerceCouponResult>[];
      await tester.pumpWidget(
        _wrap(
          SukoonCommerceCouponField(subtotal: 300, onResult: results.add),
          scroll: true,
        ),
      );
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'NOPE');
      await tester.tap(find.text('تطبيق'));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('الكوبون ده مش صالح أو انتهت مدته'), findsOneWidget);
      expect(results.last.status, SukoonCommerceCouponStatus.invalid);

      await tester.enterText(find.byType(TextField), 'SEED200');
      await tester.tap(find.text('تطبيق'));
      await tester.pump(const Duration(milliseconds: 600));
      expect(results.last.status, SukoonCommerceCouponStatus.belowMinimum);
    });

    testWidgets('swipe removes a cart line', (WidgetTester tester) async {
      _phoneSurface(tester);
      List<SukoonCommerceCartLine> lines = SukoonCommerceSamples.cart;
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return _wrap(
              SukoonCommerceCartView(
                lines: lines,
                onLinesChanged: (List<SukoonCommerceCartLine> next) =>
                    setState(() => lines = next),
              ),
            );
          },
        ),
      );
      await tester.pump();
      // RTL end-to-start = swipe rightwards.
      await tester.drag(find.byType(Dismissible).first, const Offset(500, 0));
      await tester.pumpAndSettle();
      expect(lines.length, 1);
    });

    testWidgets('checkout walks address → payment → review → order', (
      WidgetTester tester,
    ) async {
      _phoneSurface(tester);
      String? placedWith;
      await tester.pumpWidget(
        _wrap(
          SukoonCommerceCheckout(
            lines: SukoonCommerceSamples.cart,
            onPlaceOrder:
                (
                  SukoonCommerceAddress address,
                  SukoonCommercePaymentMethod payment,
                  SukoonCommerceTotals totals,
                ) {
                  placedWith = '${address.label}/${payment.id}';
                  expect(totals.total, 2797);
                },
          ),
        ),
      );
      await tester.pump();
      expect(find.text('عنوان التوصيل'), findsOneWidget);
      await tester.tap(find.text('متابعة للدفع'));
      await tester.pumpAndSettle();
      expect(find.text('وسيلة الدفع'), findsOneWidget);
      await tester.tap(find.text('محفظة إلكترونية'));
      await tester.pump();
      await tester.tap(find.text('مراجعة الطلب'));
      await tester.pumpAndSettle();
      expect(find.text('مراجعة الطلب'), findsWidgets);
      await tester.tap(find.textContaining('تأكيد الطلب'));
      await tester.pump();
      expect(placedWith, 'البيت/wallet');
    });

    testWidgets('order tracking, wishlist, reviews render + interact', (
      WidgetTester tester,
    ) async {
      _phoneSurface(tester);
      SukoonCommerceProduct? moved;
      await tester.pumpWidget(
        _wrap(
          Column(
            children: <Widget>[
              const SukoonCommerceOrderTracking(
                steps: SukoonCommerceSamples.orderSteps,
                currentStage: SukoonCommerceOrderStage.shipped,
                orderId: 'SK-١٠٢٤',
                etaLabel: 'يصلك اليوم',
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: <Widget>[
                      SukoonCommerceWishlistGrid(
                        products: SukoonCommerceSamples.catalogue
                            .take(2)
                            .toList(),
                        onMoveToCart: (SukoonCommerceProduct p) => moved = p,
                      ),
                      const SukoonCommerceReviews(
                        reviews: SukoonCommerceSamples.reviews,
                        totalCount: 1284,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
      await tester.pump();
      expect(find.text('تتبّع الطلب'), findsOneWidget);
      expect(find.text('خرج للتوصيل'), findsOneWidget);
      expect(find.text('آراء العملاء'), findsOneWidget);
      expect(find.text('مريم أحمد'), findsOneWidget);

      final Finder moveToCart = find
          .byIcon(Icons.add_shopping_cart_rounded)
          .first;
      await tester.ensureVisible(moveToCart);
      await tester.pump();
      await tester.tap(moveToCart);
      await tester.pump();
      expect(moved?.id, 'sukoon-runner');

      await tester.ensureVisible(find.textContaining('مفيد (٤٢)'));
      await tester.tap(find.textContaining('مفيد (٤٢)'));
      await tester.pump();
      expect(find.textContaining('مفيد (٤٣)'), findsOneWidget);
    });
  });

  group('social', () {
    testWidgets('post card like burst, save, reactions', (
      WidgetTester tester,
    ) async {
      _phoneSurface(tester);
      bool? liked;
      bool? saved;
      SukoonSocialReaction? reaction;
      await tester.pumpWidget(
        _wrap(
          SukoonSocialPostCard(
            post: SukoonSocialSamples.posts.first,
            onLikeChanged: (bool v) => liked = v,
            onSaveChanged: (bool v) => saved = v,
            onReaction: (SukoonSocialReaction r) => reaction = r,
          ),
          scroll: true,
        ),
      );
      await tester.pump();
      expect(find.byType(SukoonSocialVerifiedBadge), findsOneWidget);
      await tester.tap(find.byType(SukoonSocialLikeBurst));
      await tester.pump(const Duration(milliseconds: 700));
      expect(liked, isTrue);
      // Like button + media double-tap heart overlay share the icon.
      expect(find.byIcon(Icons.favorite_rounded), findsWidgets);
      expect(find.byIcon(Icons.favorite_border_rounded), findsNothing);

      await tester.tap(find.byIcon(Icons.bookmark_border_rounded));
      await tester.pump();
      expect(saved, isTrue);
      expect(find.byIcon(Icons.bookmark_rounded), findsOneWidget);

      // Long-press reveals reactions; pick "love".
      await tester.longPress(find.byType(SukoonSocialLikeBurst));
      await tester.pumpAndSettle();
      expect(find.byType(SukoonSocialReactionsPicker), findsOneWidget);
      await tester.tap(find.text('أحببته'));
      await tester.pump();
      expect(reaction, SukoonSocialReaction.love);
    });

    testWidgets('live badge + share sheet grid', (WidgetTester tester) async {
      _phoneSurface(tester);
      SukoonSocialShareTarget? shared;
      await tester.pumpWidget(
        _wrap(
          Column(
            children: <Widget>[
              const SukoonSocialLiveBadge(viewers: 3400),
              SukoonSocialShareSheet(
                link: 'https://sukoon.app/p/42',
                onShare: (SukoonSocialShareTarget t) => shared = t,
              ),
            ],
          ),
          scroll: true,
        ),
      );
      await tester.pump();
      expect(find.text('مباشر'), findsOneWidget);
      expect(find.text('٣٫٤ ألف'), findsOneWidget);
      await tester.tap(find.text('واتساب'));
      await tester.pump();
      expect(shared?.id, 'whatsapp');
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('stories tray opens, viewer advances on tap + timer', (
      WidgetTester tester,
    ) async {
      _phoneSurface(tester);
      int? opened;
      await tester.pumpWidget(
        _wrap(
          SukoonSocialStoriesTray(
            stories: SukoonSocialStorySamples.stories,
            onOpenStory: (int i) => opened = i,
            onAddStory: () {},
          ),
        ),
      );
      await tester.pump();
      expect(find.text('قصتي'), findsOneWidget);
      await tester.tap(find.text('مريم أحمد'));
      await tester.pump();
      expect(opened, 0);

      bool closed = false;
      await tester.pumpWidget(
        _wrap(
          SukoonSocialStoryViewer(
            stories: SukoonSocialStorySamples.stories,
            onClose: () => closed = true,
          ),
        ),
      );
      await tester.pump();
      expect(find.text('قهوة الصبح بهدوء ☕'), findsOneWidget);
      // Tap the "next" zone (right side in RTL).
      await tester.tapAt(const Offset(420, 450));
      await tester.pump();
      expect(find.text('مشي على الكورنيش'), findsOneWidget);
      // Auto-advance after the frame duration → next story.
      await tester.pump(const Duration(seconds: 6));
      expect(find.text('إصدار البتلة وصل 🌿'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pump();
      expect(closed, isTrue);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('comments: expand replies, like, submit reply', (
      WidgetTester tester,
    ) async {
      _phoneSurface(tester);
      String? submitted;
      String? parentId;
      await tester.pumpWidget(
        _wrap(
          SukoonSocialCommentsThread(
            comments: SukoonSocialStorySamples.comments,
            onSubmit: (String text, String? parent) {
              submitted = text;
              parentId = parent;
            },
          ),
          scroll: true,
        ),
      );
      await tester.pump();
      expect(find.text('نور الدين'), findsOneWidget);
      expect(find.textContaining('شكرًا يا نور'), findsNothing);
      await tester.tap(find.text('عرض ٢ رد'));
      await tester.pump();
      expect(find.textContaining('شكرًا يا نور'), findsOneWidget);

      // Reply targeting + composer submit.
      await tester.tap(find.text('رد').first);
      await tester.pump();
      expect(find.text('بترد على نور الدين'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'تعليق جميل فعلًا');
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pump();
      expect(submitted, 'تعليق جميل فعلًا');
      expect(parentId, 'c1');
    });

    testWidgets('profile header follow toggle updates state + count', (
      WidgetTester tester,
    ) async {
      _phoneSurface(tester);
      SukoonSocialFollowState? state;
      await tester.pumpWidget(
        _wrap(
          const SukoonSocialProfileHeader(
            profile: SukoonSocialProfile(
              name: 'مريم أحمد',
              handle: '@mariam',
              bio: 'مصممة واجهات هادية 🌿',
              verified: true,
              postCount: 128,
              followerCount: 999,
              followingCount: 180,
              highlights: <String>['سفر', 'تصميم'],
            ),
          ),
          scroll: true,
        ),
      );
      // Wire callback through a second pump with the real header.
      await tester.pumpWidget(
        _wrap(
          SukoonSocialProfileHeader(
            profile: const SukoonSocialProfile(
              name: 'مريم أحمد',
              handle: '@mariam',
              followerCount: 999,
              followingCount: 180,
            ),
            onFollowChanged: (SukoonSocialFollowState s) => state = s,
          ),
          scroll: true,
        ),
      );
      await tester.pump();
      expect(find.text('٩٩٩'), findsOneWidget);
      await tester.tap(find.text('متابعة'));
      await tester.pump();
      expect(state, SukoonSocialFollowState.following);
      expect(find.text('تتابعه'), findsOneWidget);
      expect(find.text('١ ألف'), findsOneWidget);
      await tester.tap(find.text('تتابعه'));
      await tester.pump();
      expect(state, SukoonSocialFollowState.notFollowing);
      expect(find.text('٩٩٩'), findsOneWidget);
    });
  });

  group('food', () {
    testWidgets('restaurant cards + menu category rail + add dish', (
      WidgetTester tester,
    ) async {
      _phoneSurface(tester);
      SukoonFoodDish? added;
      await tester.pumpWidget(
        _wrap(
          Column(
            children: <Widget>[
              SukoonFoodRestaurantCard(
                restaurant: SukoonFoodSamples.restaurants.first,
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: SukoonFoodMenuView(
                    dishes: SukoonFoodSamples.menu,
                    onAddDish: (SukoonFoodDish d) => added = d,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
      await tester.pump();
      expect(find.text('بيت سكون'), findsOneWidget);
      expect(find.text('برجر البتلة الدبل'), findsOneWidget);
      await tester.tap(find.text('أضف').first);
      await tester.pump();
      expect(added?.id, 'petal-burger-dish');

      // Switch category → salads.
      await tester.tap(find.text('سلطات'));
      await tester.pump();
      expect(find.text('سلطة حديقة سكون'), findsOneWidget);
      expect(find.text('برجر البتلة الدبل'), findsNothing);
    });

    testWidgets('dish customizer extras + spice + qty total', (
      WidgetTester tester,
    ) async {
      _phoneSurface(tester);
      SukoonFoodCartLine? line;
      await tester.pumpWidget(
        _wrap(
          SukoonFoodDishCustomizer(
            dish: SukoonFoodSamples.menu.first,
            onAdd: (SukoonFoodCartLine l) => line = l,
          ),
          scroll: true,
        ),
      );
      await tester.pump();
      // Base 185 + default sauce 15 = 200.
      expect(find.textContaining('٢٠٠ ج.م'), findsOneWidget);
      await tester.tap(find.text('جبنة إضافية')); // +25
      await tester.pump();
      expect(find.textContaining('٢٢٥ ج.م'), findsOneWidget);
      await tester.ensureVisible(find.text('حار'));
      await tester.tap(find.text('حار'));
      await tester.pump();
      await tester.ensureVisible(find.byIcon(Icons.add_rounded));
      await tester.tap(find.byIcon(Icons.add_rounded)); // qty 2
      await tester.pump();
      expect(find.textContaining('٤٥٠ ج.م'), findsOneWidget);
      await tester.tap(find.textContaining('أضف إلى السلة'));
      await tester.pump();
      expect(line, isNotNull);
      expect(line!.quantity, 2);
      expect(line!.spice, SukoonFoodSpice.hot);
      expect(line!.total, 450);
      expect(line!.extras.length, 2);
    });

    testWidgets('delivery tracking + rating summary + floating bar', (
      WidgetTester tester,
    ) async {
      _phoneSurface(tester);
      bool cartTapped = false;
      await tester.pumpWidget(
        _wrap(
          Stack(
            children: <Widget>[
              const SingleChildScrollView(
                child: Column(
                  children: <Widget>[
                    SukoonFoodDeliveryTracking(
                      stage: SukoonFoodDeliveryStage.onTheWay,
                      progress: 0.62,
                      etaMinutes: 12,
                      courier: SukoonFoodSamples.courier,
                      restaurantName: 'بيت سكون',
                      orderId: 'FD-٧٧',
                    ),
                    SizedBox(height: 16),
                    SukoonFoodRatingSummary(rating: 4.8, reviewCount: 3240),
                    SizedBox(height: 120),
                  ],
                ),
              ),
              PositionedDirectional(
                bottom: 0,
                start: 0,
                end: 0,
                child: SukoonFoodFloatingCartBar(
                  itemCount: 3,
                  total: 545,
                  restaurantName: 'بيت سكون',
                  onTap: () => cartTapped = true,
                ),
              ),
            ],
          ),
        ),
      );
      await tester.pump();
      expect(find.text('يصل خلال ١٢ دقيقة'), findsOneWidget);
      expect(find.text('أحمد الشاذلي'), findsOneWidget);
      expect(find.byType(SukoonFoodRoutePainter), findsNothing);
      expect(
        find.byWidgetPredicate(
          (Widget w) => w is CustomPaint && w.painter is SukoonFoodRoutePainter,
        ),
        findsOneWidget,
      );
      expect(find.text('جودة الأكل'), findsOneWidget);
      await tester.tap(find.text('عرض السلة'));
      await tester.pump();
      expect(cartTapped, isTrue);
    });
  });

  group('travel', () {
    testWidgets('flight + hotel + destination cards render', (
      WidgetTester tester,
    ) async {
      _phoneSurface(tester);
      await tester.pumpWidget(
        _wrap(
          Column(
            children: <Widget>[
              SukoonTravelFlightCard(
                flight: SukoonTravelSamples.flights.first,
                cheapest: true,
              ),
              SukoonTravelFlightCard(flight: SukoonTravelSamples.flights[1]),
              SukoonTravelHotelCard(hotel: SukoonTravelSamples.hotels.first),
              SizedBox(
                height: 280,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: <Widget>[
                    for (final SukoonTravelDestinationSpot spot
                        in SukoonTravelSamples.destinations)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 12),
                        child: SukoonTravelDestinationCard(spot: spot),
                      ),
                  ],
                ),
              ),
            ],
          ),
          scroll: true,
        ),
      );
      await tester.pump();
      expect(find.text('طيران سكون'), findsOneWidget);
      expect(find.text('مباشرة'), findsOneWidget);
      expect(find.textContaining('توقف واحد'), findsOneWidget);
      expect(find.text('منتجع بتلة البحر الأحمر'), findsOneWidget);
      expect(find.text('الغردقة'), findsWidgets);
    });

    testWidgets('seat picker select / occupied / fee', (
      WidgetTester tester,
    ) async {
      _phoneSurface(tester);
      const List<SukoonTravelSeat> seats = <SukoonTravelSeat>[
        SukoonTravelSeat(
          id: '14A',
          row: 14,
          column: 'A',
          kind: SukoonTravelSeatKind.extraLegroom,
          price: 180,
        ),
        SukoonTravelSeat(id: '14B', row: 14, column: 'B', occupied: true),
        SukoonTravelSeat(id: '14C', row: 14, column: 'C'),
        SukoonTravelSeat(id: '14D', row: 14, column: 'D'),
        SukoonTravelSeat(id: '14E', row: 14, column: 'E'),
        SukoonTravelSeat(id: '14F', row: 14, column: 'F'),
        SukoonTravelSeat(id: '15A', row: 15, column: 'A'),
        SukoonTravelSeat(id: '15B', row: 15, column: 'B'),
        SukoonTravelSeat(id: '15C', row: 15, column: 'C'),
        SukoonTravelSeat(id: '15D', row: 15, column: 'D'),
        SukoonTravelSeat(id: '15E', row: 15, column: 'E'),
        SukoonTravelSeat(id: '15F', row: 15, column: 'F'),
      ];
      Set<String>? selected;
      await tester.pumpWidget(
        _wrap(
          SukoonTravelSeatPicker(
            seats: seats,
            onChanged: (Set<String> s) => selected = s,
          ),
          scroll: true,
        ),
      );
      await tester.pump();
      expect(find.textContaining('لم تختر مقعدًا'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel(RegExp('مقعد 14A')));
      await tester.pump();
      expect(selected, <String>{'14A'});
      expect(find.textContaining('مقعدك: 14A'), findsOneWidget);
      expect(find.textContaining('١٨٠ ج.م'), findsOneWidget);
      // Occupied seat does nothing.
      await tester.tap(find.bySemanticsLabel(RegExp('مقعد 14B')));
      await tester.pump();
      expect(selected, <String>{'14A'});
      // Selecting another seat replaces (maxSelectable = 1).
      await tester.tap(find.bySemanticsLabel(RegExp('مقعد 15C')));
      await tester.pump();
      expect(selected, <String>{'15C'});
      expect(find.text('مجانًا'), findsWidgets);
    });

    testWidgets('boarding pass + itinerary render', (
      WidgetTester tester,
    ) async {
      _phoneSurface(tester);
      await tester.pumpWidget(
        _wrap(
          Column(
            children: <Widget>[
              SukoonTravelBoardingPass(
                passenger: 'أحمد حسين',
                flight: SukoonTravelSamples.flights[2],
                seat: '14A',
                gate: 'B7',
                boardingLabel: '٦:٢٠ ص',
                dateLabel: 'الخميس ١٢ مارس',
              ),
              const SizedBox(height: 20),
              const SukoonTravelItinerary(days: SukoonTravelSamples.itinerary),
            ],
          ),
          scroll: true,
        ),
      );
      await tester.pump();
      expect(find.text('14A'), findsOneWidget);
      expect(find.text('B7'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (Widget w) =>
              w is CustomPaint && w.painter is SukoonTravelBarcodePainter,
        ),
        findsOneWidget,
      );
      expect(find.text('اليوم الأول'), findsOneWidget);
      expect(find.textContaining('جزيرة الجفتون'), findsOneWidget);
    });

    testWidgets('currency converter converts, edits and swaps', (
      WidgetTester tester,
    ) async {
      _phoneSurface(tester);
      await tester.pumpWidget(
        _wrap(const SukoonTravelCurrencyConverter(), scroll: true),
      );
      await tester.pump();
      // 1000 EGP / 48.5 = 20.62 USD.
      expect(find.text('20.62'), findsOneWidget);
      expect(find.textContaining('١ EGP'), findsOneWidget);

      // Quick amount 5000 → 103.09 USD.
      await tester.tap(find.text('٥٬٠٠٠'));
      await tester.pump();
      expect(find.text('103.09'), findsOneWidget);

      // Swap: now USD → EGP with 103.09 in the from field.
      await tester.tap(find.byIcon(Icons.swap_vert_rounded));
      await tester.pump();
      expect(find.textContaining('١ USD'), findsOneWidget);
      final List<TextField> fields = tester
          .widgetList<TextField>(find.byType(TextField))
          .toList();
      expect(fields.first.controller!.text, '103.09');
      expect(double.parse(fields.last.controller!.text), closeTo(5000, 1));
    });
  });

  group('life common', () {
    test('format helpers', () {
      expect(SukoonLifeFormat.digits(42), '٤٢');
      expect(SukoonLifeFormat.money(1250), '١٬٢٥٠ ج.م');
      expect(SukoonLifeFormat.compactCount(999), '٩٩٩');
      expect(SukoonLifeFormat.compactCount(3400), '٣٫٤ ألف');
      expect(SukoonLifeFormat.compactCount(128400), '١٢٨٫٤ ألف');
      expect(SukoonLifeFormat.clock(const Duration(seconds: 65)), '٠١:٠٥');
    });

    testWidgets('qty stepper + star rating interact', (
      WidgetTester tester,
    ) async {
      _phoneSurface(tester);
      int qty = 1;
      int? rated;
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return _wrap(
              Column(
                children: <Widget>[
                  SukoonLifeQtyStepper(
                    quantity: qty,
                    onChanged: (int q) => setState(() => qty = q),
                  ),
                  SukoonLifeStarRating(rating: 3, onRate: (int r) => rated = r),
                ],
              ),
              scroll: true,
            );
          },
        ),
      );
      await tester.pump();
      await tester.tap(find.byIcon(Icons.add_rounded));
      await tester.pump();
      expect(qty, 2);
      await tester.tap(find.bySemanticsLabel('٥ نجوم'));
      await tester.pump();
      expect(rated, 5);
    });
  });
}
