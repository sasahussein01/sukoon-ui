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
import 'package:sukoon_ui/src/sukoon/v38/sukoon_templates_v38.dart';
import 'package:sukoon_ui/src/sukoon/v39/sukoon_kits_v39.dart';
import 'package:sukoon_ui/src/sukoon/v39/sukoon_templates_v39.dart';

// Sukoon UI v39 — cinema / books / museums kits and
// templates (kits twenty-five to twenty-seven). Cinema
// showtimes with seat prices in whole piastres, occupancy
// permille, declared-source ratings that are not a
// guarantee, genre shares summing to 10000; books with
// reading progress permille, shelf genre shares summing to
// 10000 and lending due dates with overdue counted exactly;
// museums with timed-entry tickets in piastres and exhibits
// visited permille. Templates: complete deterministic
// 22-file projects pinned to v39.0.0, deflate ZIP
// round-trip, the twenty-seven-kit map registry
// cross-checked against the real v30–v39 template
// catalogues (27/27, previous 24/24, earlier 21/21, mid
// 18/18, fifteen 15/15 and earliest 12/12 stated),
// pre-publish v39 (layered on v38) catching planted secrets
// / stale refs / vague domains, and the APK smoke model
// never claiming a built APK it did not build. JSON
// round-trips, auditInput re-verified through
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
  group('exact helpers (permille, piastres, rating, due days)', () {
    test('permille floors and formats in Arabic', () {
      expect(sukoonKitsV39Version, '39.0.0');
      expect(sukoonPermilleV39(422, 580), 727);
      expect(sukoonPermilleV39(944, 1450), 651);
      expect(sukoonPermilleV39(2, 3), 666);
      expect(sukoonPermilleV39(5, 0), 0);
      expect(sukoonFormatPermilleArV39(727), '٧٢٫٧٪');
      expect(sukoonBasisPointSharesV39(<int>[1, 1, 1]), <int>[
        3334,
        3333,
        3333,
      ]);
      expect(sukoonFormatBasisPointsArV39(4407), '٤٤٪');
      expect(sukoonFormatBasisPointsArV39(4483), '٤٤٫٨٪');
    });

    test('piastres, rating and due days format exactly', () {
      expect(sukoonFormatPiastresArV39(153000), '١٬٥٣٠ ج.م');
      expect(sukoonFormatPiastresArV39(15050), '١٥٠٫٥٠ ج.م');
      expect(sukoonFormatPiastresArV39(34000), '٣٤٠ ج.م');
      expect(sukoonFormatRatingArV39(860), '٨٫٦ من ١٠');
      expect(sukoonFormatRatingArV39(850), '٨٫٥ من ١٠');
      expect(sukoonFormatRatingArV39(1000), '١٠ من ١٠');
      expect(sukoonFormatRatingArV39(0), '٠ من ١٠');
      expect(sukoonFormatDueDaysArV39(3), contains('٣ أيام'));
      expect(sukoonFormatDueDaysArV39(0), contains('النهارده'));
      expect(sukoonFormatDueDaysArV39(-2), contains('متأخر يومين'));
      expect(sukoonFormatMinuteOfDayArV39(1170), contains('٣٠'));
    });

    test('kit kinds name the three new domains', () {
      expect(SukoonKitKindV39.values, hasLength(3));
      expect(
        SukoonKitKindV39.values.map((SukoonKitKindV39 k) => k.kitId).toList(),
        <String>['cinema', 'books', 'museums'],
      );
      expect(SukoonKitKindV39.cinema.labelAr, 'السينما');
      expect(SukoonKitKindV39.books.noteAr, contains('استحقاق'));
      expect(SukoonKitKindV39.museums.noteAr, contains('بموعد'));
    });
  });

  group('cinema state (showtimes, seats in piastres, ratings)', () {
    test('sample: occupancy, bookings and rating derived exactly', () {
      final SukoonCinemaStateV39 s = sukoonCinemaSampleV39();
      expect(s.filmCount, 4);
      expect(s.showtimeCount, 6);
      expect(s.bookingCount, 3);
      expect(s.totalSeats, 580);
      expect(s.declaredBookedSeats, 422);
      expect(s.occupancyPermille, 727);
      expect(s.averageRatingPermille, 850);
      expect(s.mySeatCount, 9);
      expect(s.bookingsTotalPiastres, 153000);
      expect(s.cheapestSeatPiastres, 10000);
      expect(s.showtimeById('s1')!.occupancyPermille, 700);
      expect(s.showtimeById('s4')!.occupancyPermille, 900);
      expect(s.remainingSeatsFor('s1'), 34);
      expect(s.remainingSeatsFor('s4'), 5);
      expect(s.totalRemainingSeats, 149);
      expect(s.earliestShowtime!.id, 's5');
      expect(s.filmById('f3')!.ratingLabelAr, contains('متوسط نقاد'));
      expect(s.honestyNoteAr, contains('مش ضمان'));
      expect(s.honestyNoteAr, contains('مش بيحجز'));
    });

    test('genre shares are largest-remainder bp summing to 10000', () {
      final SukoonCinemaStateV39 s = sukoonCinemaSampleV39();
      expect(s.genreDeclaredBookedSeats(SukoonFilmGenreV39.drama), 186);
      expect(s.genreDeclaredBookedSeats(SukoonFilmGenreV39.comedy), 143);
      expect(s.genreDeclaredBookedSeats(SukoonFilmGenreV39.scienceFiction), 72);
      expect(s.genreDeclaredBookedSeats(SukoonFilmGenreV39.documentary), 21);
      expect(s.genreShareBasisPoints, <int>[4407, 3389, 1706, 498, 0]);
      expect(
        s.genreShareBasisPoints.fold<int>(0, (int a, int b) => a + b),
        10000,
      );
    });

    test('empty state is honest zeros', () {
      final SukoonCinemaStateV39 s = SukoonCinemaStateV39();
      expect(s.occupancyPermille, 0);
      expect(s.bookingsTotalPiastres, 0);
      expect(s.averageRatingPermille, 0);
      expect(s.earliestShowtime, isNull);
      expect(s.genreShareBasisPoints, <int>[0, 0, 0, 0, 0]);
    });

    test('invalid records are rejected at construction', () {
      expect(
        () => SukoonCinemaStateV39(
          films: const <SukoonFilmV39>[
            SukoonFilmV39(
              id: 'x',
              titleAr: 'فيلم',
              genre: SukoonFilmGenreV39.drama,
              runtimeMinutes: 90,
              ratingPermille: 1001,
              ratingSourceAr: 'مصدر',
            ),
          ],
        ),
        throwsArgumentError,
      );
      expect(
        () => SukoonCinemaStateV39(
          films: const <SukoonFilmV39>[
            SukoonFilmV39(
              id: 'x',
              titleAr: 'فيلم',
              genre: SukoonFilmGenreV39.drama,
              runtimeMinutes: 90,
              ratingPermille: 800,
              ratingSourceAr: ' ',
            ),
          ],
        ),
        throwsArgumentError,
      );
      final SukoonCinemaStateV39 s = sukoonCinemaSampleV39();
      expect(
        () => s.copyWith(
          bookings: const <SukoonSeatBookingV39>[
            SukoonSeatBookingV39(id: 'big', showtimeId: 's4', seats: 99),
          ],
        ),
        throwsArgumentError,
      );
    });

    test('controller mutations and named refusals', () {
      final SukoonCinemaControllerV39 c = SukoonCinemaControllerV39();
      addTearDown(c.dispose);
      expect(
        c.bookSeats(
          const SukoonSeatBookingV39(id: 'n1', showtimeId: 's5', seats: 2),
        ),
        SukoonCinemaResultV39.seatsBooked,
      );
      expect(c.state.bookingsTotalPiastres, 173000);
      expect(
        c.bookSeats(
          const SukoonSeatBookingV39(id: 'n1', showtimeId: 's5', seats: 1),
        ),
        SukoonCinemaResultV39.refusedDuplicateId,
      );
      expect(
        c.bookSeats(
          const SukoonSeatBookingV39(id: 'n2', showtimeId: 'zz', seats: 1),
        ),
        SukoonCinemaResultV39.refusedUnknownShowtime,
      );
      expect(
        c.bookSeats(
          const SukoonSeatBookingV39(id: 'n3', showtimeId: 's4', seats: 6),
        ),
        SukoonCinemaResultV39.refusedNotEnoughSeats,
      );
      expect(
        c.bookSeats(
          const SukoonSeatBookingV39(id: 'n4', showtimeId: 's4', seats: 0),
        ),
        SukoonCinemaResultV39.refusedInvalidSeats,
      );
      expect(c.cancelBooking('n1'), SukoonCinemaResultV39.bookingCancelled);
      expect(c.state.bookingsTotalPiastres, 153000);
      expect(
        c.cancelBooking('n1'),
        SukoonCinemaResultV39.refusedUnknownBooking,
      );
      expect(
        c.updateDeclaredBookedSeats('s1', 119),
        SukoonCinemaResultV39.refusedInvalidShowtime,
      );
      expect(
        c.updateDeclaredBookedSeats('s1', 90),
        SukoonCinemaResultV39.declaredBookedUpdated,
      );
      expect(c.state.remainingSeatsFor('s1'), 28);
      expect(
        c.addFilm(
          const SukoonFilmV39(
            id: 'f9',
            titleAr: 'فيلم جديد',
            genre: SukoonFilmGenreV39.other,
            runtimeMinutes: 80,
            ratingPermille: 700,
            ratingSourceAr: 'مصدر معلن',
          ),
        ),
        SukoonCinemaResultV39.filmAdded,
      );
      expect(
        c.addShowtime(
          const SukoonShowtimeV39(
            id: 's9',
            filmId: 'zz',
            hallAr: 'قاعة',
            startMinuteOfDay: 600,
            seatPricePiastres: 9000,
            totalSeats: 50,
            declaredBookedSeats: 0,
            format: SukoonShowFormatV39.standard,
          ),
        ),
        SukoonCinemaResultV39.refusedUnknownFilm,
      );
    });
  });

  group('books state (progress permille, shelf, lending due dates)', () {
    test('sample: progress, finished and goal derived exactly', () {
      final SukoonBooksStateV39 s = sukoonBooksSampleV39();
      expect(s.bookCount, 6);
      expect(s.totalPages, 1450);
      expect(s.readPages, 944);
      expect(s.remainingPages, 506);
      expect(s.progressPermille, 651);
      expect(s.finishedCount, 2);
      expect(s.finishedPermille, 333);
      expect(s.readingCount, 4);
      expect(s.unstartedCount, 0);
      expect(s.goalPermille, 800);
      expect(s.pagesToGoal, 6);
      expect(s.bookById('k1')!.progressPermille, 650);
      expect(s.bookById('k3')!.progressPermille, 250);
      expect(s.honestyNoteAr, contains('مش إشعار مكتبة'));
    });

    test('lending due dates: overdue and due soon counted exactly', () {
      final SukoonBooksStateV39 s = sukoonBooksSampleV39();
      expect(s.activeLoanCount, 2);
      expect(s.overdueLoanCount, 1);
      expect(s.dueSoonLoanCount, 1);
      expect(s.returnedLoanCount, 1);
      expect(s.mostOverdueLoan!.id, 'l1');
      expect(s.activeLoanFor('k6')!.borrowerAr, 'سارة');
      expect(s.activeLoanFor('k1'), isNull);
      expect(s.loanById('l1')!.dueLabelAr, contains('متأخر يومين'));
    });

    test('genre page shares sum to exactly 10000', () {
      final SukoonBooksStateV39 s = sukoonBooksSampleV39();
      expect(s.genreTotalPages(SukoonBookGenreV39.history), 650);
      expect(s.genreShareBasisPoints, <int>[2207, 4483, 1931, 827, 552, 0]);
      expect(
        s.genreShareBasisPoints.fold<int>(0, (int a, int b) => a + b),
        10000,
      );
    });

    test('controller: advance, lend, return, goal refusals', () {
      final SukoonBooksControllerV39 c = SukoonBooksControllerV39();
      addTearDown(c.dispose);
      expect(c.advancePages('k3', 70), SukoonBooksResultV39.pagesAdvanced);
      expect(c.state.bookById('k3')!.progressPermille, 500);
      expect(
        c.advancePages('k2', 1),
        SukoonBooksResultV39.refusedAlreadyFinished,
      );
      expect(
        c.advancePages('k1', 999),
        SukoonBooksResultV39.refusedInvalidPages,
      );
      expect(c.advancePages('zz', 1), SukoonBooksResultV39.refusedUnknownBook);
      expect(
        c.lendBook(
          const SukoonBookLoanV39(
            id: 'l9',
            bookId: 'k6',
            borrowerAr: 'هبة',
            lentDaysAgo: 0,
            dueInDays: 14,
            returned: false,
          ),
        ),
        SukoonBooksResultV39.refusedAlreadyLent,
      );
      expect(c.returnBook('l1'), SukoonBooksResultV39.bookReturned);
      expect(c.state.overdueLoanCount, 0);
      expect(c.returnBook('l1'), SukoonBooksResultV39.refusedAlreadyReturned);
      expect(
        c.lendBook(
          const SukoonBookLoanV39(
            id: 'l9',
            bookId: 'k6',
            borrowerAr: 'هبة',
            lentDaysAgo: 0,
            dueInDays: 14,
            returned: false,
          ),
        ),
        SukoonBooksResultV39.bookLent,
      );
      expect(c.recordTodayPages(6), SukoonBooksResultV39.todayPagesRecorded);
      expect(c.state.goalPermille, 1000);
      expect(c.setDailyGoalPages(0), SukoonBooksResultV39.refusedInvalidGoal);
      expect(
        () => SukoonBooksStateV39(
          books: const <SukoonBookV39>[
            SukoonBookV39(
              id: 'x',
              titleAr: 'كتاب',
              authorAr: 'كاتب',
              genre: SukoonBookGenreV39.other,
              shelfAr: 'رف',
              totalPages: 100,
              readPages: 101,
            ),
          ],
        ),
        throwsArgumentError,
      );
    });
  });

  group('museums state (tickets, exhibits visited, timed entry)', () {
    test('sample: visited permille and ticket totals exact', () {
      final SukoonMuseumsStateV39 s = sukoonMuseumsSampleV39();
      expect(s.museumCount, 3);
      expect(s.exhibitCount, 8);
      expect(s.visitedCount, 4);
      expect(s.visitedPermille, 500);
      expect(s.remainingExhibitCount, 4);
      expect(s.remainingSuggestedMinutes, 115);
      expect(s.visitedSuggestedMinutes, 95);
      expect(s.visitedPermilleFor('m1'), 500);
      expect(s.visitedPermilleFor('m2'), 500);
      expect(s.bookedTicketCount, 2);
      expect(s.usedTicketCount, 1);
      expect(s.cancelledTicketCount, 1);
      expect(s.bookedTicketsTotalPiastres, 34000);
      expect(s.bookedVisitorCount, 5);
      expect(s.nextBookedTicket!.id, 't1');
      expect(s.nextBookedTicket!.entryLabelAr, contains('٠٠'));
      expect(s.honestyNoteAr, contains('مش ضمان دخول'));
    });

    test('category shares sum to exactly 10000', () {
      final SukoonMuseumsStateV39 s = sukoonMuseumsSampleV39();
      expect(s.categoryShareBasisPoints, <int>[
        1250,
        2500,
        1250,
        2500,
        2500,
        0,
      ]);
      expect(
        s.categoryShareBasisPoints.fold<int>(0, (int a, int b) => a + b),
        10000,
      );
    });

    test('controller: visit, ticket lifecycle, refusals', () {
      final SukoonMuseumsControllerV39 c = SukoonMuseumsControllerV39();
      addTearDown(c.dispose);
      expect(c.markVisited('e3'), SukoonMuseumsResultV39.exhibitVisited);
      expect(c.state.visitedPermille, 625);
      expect(c.markVisited('e3'), SukoonMuseumsResultV39.refusedAlreadyVisited);
      expect(c.markUnvisited('e3'), SukoonMuseumsResultV39.exhibitUnvisited);
      expect(c.markUnvisited('e3'), SukoonMuseumsResultV39.refusedNotVisited);
      expect(
        c.bookTicket(
          const SukoonMuseumTicketV39(
            id: 't9',
            museumId: 'm3',
            inDays: 7,
            entryMinuteOfDay: 630,
            visitors: 2,
            pricePerVisitorPiastres: 5000,
            status: SukoonMuseumTicketStatusV39.booked,
          ),
        ),
        SukoonMuseumsResultV39.ticketBooked,
      );
      expect(c.state.bookedTicketsTotalPiastres, 44000);
      expect(c.useTicket('t9'), SukoonMuseumsResultV39.ticketUsed);
      expect(c.state.bookedTicketsTotalPiastres, 34000);
      expect(
        c.cancelTicket('t9'),
        SukoonMuseumsResultV39.refusedTicketNotBooked,
      );
      expect(c.cancelTicket('t2'), SukoonMuseumsResultV39.ticketCancelled);
      expect(c.state.bookedTicketsTotalPiastres, 16000);
      expect(
        c.bookTicket(
          const SukoonMuseumTicketV39(
            id: 't10',
            museumId: 'zz',
            inDays: 1,
            entryMinuteOfDay: 600,
            visitors: 1,
            pricePerVisitorPiastres: 5000,
            status: SukoonMuseumTicketStatusV39.booked,
          ),
        ),
        SukoonMuseumsResultV39.refusedUnknownMuseum,
      );
      expect(
        () => SukoonMuseumsStateV39(
          museums: const <SukoonMuseumV39>[
            SukoonMuseumV39(id: 'm', nameAr: 'متحف', cityAr: 'مدينة'),
          ],
          tickets: const <SukoonMuseumTicketV39>[
            SukoonMuseumTicketV39(
              id: 't',
              museumId: 'm',
              inDays: 1,
              entryMinuteOfDay: 1440,
              visitors: 1,
              pricePerVisitorPiastres: 100,
              status: SukoonMuseumTicketStatusV39.booked,
            ),
          ],
        ),
        throwsArgumentError,
      );
    });
  });

  group('JSON round-trips and audit', () {
    test('all three states survive JSON exactly', () {
      final SukoonCinemaStateV39 cinema = sukoonCinemaSampleV39();
      expect(
        SukoonCinemaStateV39.fromJson(
          jsonDecode(jsonEncode(cinema.toJson())) as Map<String, Object?>,
        ),
        cinema,
      );
      final SukoonBooksStateV39 books = sukoonBooksSampleV39();
      expect(
        SukoonBooksStateV39.fromJson(
          jsonDecode(jsonEncode(books.toJson())) as Map<String, Object?>,
        ),
        books,
      );
      final SukoonMuseumsStateV39 museums = sukoonMuseumsSampleV39();
      expect(
        SukoonMuseumsStateV39.fromJson(
          jsonDecode(jsonEncode(museums.toJson())) as Map<String, Object?>,
        ),
        museums,
      );
      expect(SukoonCinemaStateV39.sample(), cinema);
      expect(SukoonBooksStateV39.demo(), books);
      expect(SukoonMuseumsStateV39.sample(), museums);
    });

    test('auditInput passes SukoonSlopAudit for all three kits', () {
      final List<SukoonSlopAuditInput> inputs = <SukoonSlopAuditInput>[
        sukoonCinemaSampleV39().auditInput,
        sukoonBooksSampleV39().auditInput,
        sukoonMuseumsSampleV39().auditInput,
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

    testWidgets('cinema: book two seats, honesty on screen', (
      WidgetTester tester,
    ) async {
      final SukoonCinemaControllerV39 c = SukoonCinemaControllerV39();
      addTearDown(c.dispose);
      final List<String> events = <String>[];
      await tester.pumpWidget(
        _host(SukoonCinemaKitV39(controller: c, onEventAr: events.add)),
      );
      expect(find.textContaining('مواعيد عرض'), findsWidgets);
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v39-cinema-book-s5')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('v39-cinema-book-s5')),
      );
      await tester.pumpAndSettle();
      expect(c.state.bookingCount, 4);
      expect(c.state.bookingsTotalPiastres, 173000);
      await scrollTo(tester, find.textContaining('مش ضمان'));
      expect(find.textContaining('مش ضمان'), findsWidgets);
      expect(events, isNotEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('books dark: advance pages, record return', (
      WidgetTester tester,
    ) async {
      final SukoonBooksControllerV39 c = SukoonBooksControllerV39();
      addTearDown(c.dispose);
      await tester.pumpWidget(
        _host(SukoonBooksKitV39(controller: c, dark: true)),
      );
      expect(find.textContaining('صفحة من'), findsWidgets);
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v39-books-advance-k3')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('v39-books-advance-k3')),
      );
      await tester.pumpAndSettle();
      expect(c.state.bookById('k3')!.readPages, 80);
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v39-books-return-l1')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('v39-books-return-l1')),
      );
      await tester.pumpAndSettle();
      expect(c.state.overdueLoanCount, 0);
      await scrollTo(tester, find.textContaining('مش إشعار مكتبة'));
      expect(find.textContaining('مش إشعار مكتبة'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('museums: mark visited, use ticket', (
      WidgetTester tester,
    ) async {
      final SukoonMuseumsControllerV39 c = SukoonMuseumsControllerV39();
      addTearDown(c.dispose);
      final List<String> events = <String>[];
      await tester.pumpWidget(
        _host(SukoonMuseumsKitV39(controller: c, onEventAr: events.add)),
      );
      expect(find.textContaining('معروضات اتزارت'), findsWidgets);
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v39-museums-visit-e3')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('v39-museums-visit-e3')),
      );
      await tester.pumpAndSettle();
      expect(c.state.visitedCount, 5);
      await scrollTo(
        tester,
        find.byKey(const ValueKey<String>('v39-museums-use-t1')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('v39-museums-use-t1')),
      );
      await tester.pumpAndSettle();
      expect(c.state.bookedTicketsTotalPiastres, 18000);
      await scrollTo(tester, find.textContaining('مش ضمان دخول'));
      expect(find.textContaining('مش ضمان دخول'), findsWidgets);
      expect(events, isNotEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('all three kits render dark without overflow', (
      WidgetTester tester,
    ) async {
      for (final Widget kit in <Widget>[
        const SukoonCinemaKitV39(dark: true),
        const SukoonBooksKitV39(dark: true),
        const SukoonMuseumsKitV39(dark: true),
      ]) {
        await tester.pumpWidget(_host(kit));
        await tester.pumpAndSettle();
        expect(find.byType(ListView), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('template catalogue', () {
    test('cinema + books + museums, pinned v39, honest kits', () {
      expect(SukoonAppTemplateV39.values, hasLength(3));
      expect(sukoonTemplatesV39Version, '39.0.0');
      expect(sukoonTemplatesV39GitRef, 'v39.0.0');
      for (final SukoonAppTemplateV39 t in SukoonAppTemplateV39.values) {
        expect(t.kitId, t.id, reason: t.id);
        expect(t.kit, isNull, reason: t.id);
        expect(t.mediaSession, isFalse, reason: t.id);
        expect(t.screenFiles, hasLength(3), reason: t.id);
        expect(t.screenClasses, hasLength(3), reason: t.id);
        expect(t.screenLabelsAr, hasLength(3), reason: t.id);
        expect(t.recipe.island, isTrue, reason: t.id);
        expect(SukoonAppTemplateV39.byId(t.id), t, reason: t.id);
      }
      expect(SukoonAppTemplateV39.byId('wallet'), isNull);
      expect(SukoonAppTemplateV39.cinema.screenClasses, <String>[
        'ShowtimesScreen',
        'FilmsScreen',
        'BookingsScreen',
      ]);
      expect(
        SukoonAppTemplateV39.books.domainFile,
        'lib/domain/books_domain.dart',
      );
      expect(SukoonAppTemplateV39.museums.packageId, 'com.sukoon.museums');
    });
  });

  group('twenty-seven-kit map registry', () {
    test('27 kits, 27 templates, coverage stated exactly', () {
      expect(SukoonKitMapV39.entries, hasLength(27));
      expect(SukoonKitMapV39.totalKits, 27);
      expect(SukoonKitMapV39.templatedKits, 27);
      expect(SukoonKitMapV39.missingTemplates, isEmpty);
      expect(SukoonKitMapV39.isComplete, isTrue);
      expect(SukoonKitMapV39.coveragePermille, 1000);
      expect(SukoonKitMapV39.coverageLabel, '27/27');
      expect(SukoonKitMapV39.previousCoverageLabel, '24/24');
      expect(SukoonKitMapV39.earlierCoverageLabel, '21/21');
      expect(SukoonKitMapV39.midCoverageLabel, '18/18');
      expect(SukoonKitMapV39.fifteenCoverageLabel, '15/15');
      expect(SukoonKitMapV39.earliestCoverageLabel, '12/12');
      expect(SukoonKitMapV39.summaryAr, contains('27/27'));
      expect(SukoonKitMapV39.summaryAr, contains('24/24'));
      final Set<String> kitIds = SukoonKitMapV39.entries
          .map((SukoonKitMapEntryV39 e) => e.kitId)
          .toSet();
      expect(kitIds, hasLength(27));
      final Map<String, Object?> json = SukoonKitMapV39.toJson();
      expect(json['coverage'], '27/27');
      expect(json['previousCoverage'], '24/24');
      expect(json['earlierCoverage'], '21/21');
      expect(json['midCoverage'], '18/18');
      expect(json['fifteenCoverage'], '15/15');
      expect(json['earliestCoverage'], '12/12');
      expect(json['isComplete'], isTrue);
      expect(json['entries'], hasLength(27));
    });

    test('first twenty-four rows reuse the v38 registry exactly', () {
      for (int i = 0; i < SukoonKitMapV38.entries.length; i++) {
        final SukoonKitMapEntryV38 old = SukoonKitMapV38.entries[i];
        final SukoonKitMapEntryV39 row = SukoonKitMapV39.entries[i];
        expect(row.kitId, old.kitId, reason: old.kitId);
        expect(row.labelAr, old.labelAr, reason: old.kitId);
        expect(row.kitVersion, old.kitVersion, reason: old.kitId);
        expect(row.templateId, old.templateId, reason: old.kitId);
        expect(row.templateVersion, old.templateVersion, reason: old.kitId);
        expect(row.addedInV39, isFalse, reason: old.kitId);
      }
    });

    test('the three v39 kits arrive with their templates', () {
      for (final String kitId in <String>['cinema', 'books', 'museums']) {
        final SukoonKitMapEntryV39 entry = SukoonKitMapV39.byKitId(kitId)!;
        expect(entry.kitVersion, '39.0.0', reason: kitId);
        expect(entry.templateId, kitId, reason: kitId);
        expect(entry.templateVersion, '39.0.0', reason: kitId);
        expect(entry.addedInV39, isTrue, reason: kitId);
        expect(entry.hasTemplate, isTrue, reason: kitId);
        expect(entry.statusAr, contains('قالب كامل'), reason: kitId);
      }
      expect(SukoonKitMapV39.byKitId('wallet'), isNull);
      expect(
        SukoonKitMapV39.entries
            .where((SukoonKitMapEntryV39 e) => e.addedInV39)
            .length,
        3,
      );
      expect(
        SukoonKitKindV39.values.map((SukoonKitKindV39 k) => k.kitId).toSet(),
        <String>{'cinema', 'books', 'museums'},
      );
    });

    test('every registry template id exists in its real catalogue', () {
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
        for (final SukoonAppTemplateV39 t in SukoonAppTemplateV39.values) t.id,
      };
      for (final SukoonKitMapEntryV39 e in SukoonKitMapV39.entries) {
        expect(
          shippedTemplateIds,
          contains(e.templateId),
          reason: '${e.kitId} -> ${e.templateId}',
        );
      }
      expect(
        shippedTemplateIds,
        containsAll(<String>[
          'games',
          'podcast',
          'social-maps',
          'cinema',
          'books',
          'museums',
        ]),
      );
    });
  });

  group('generated file sets', () {
    for (final SukoonAppTemplateV39 template in SukoonAppTemplateV39.values) {
      test('${template.id}: complete runnable project, 22 files', () {
        final SukoonTemplateProjectV39 project = SukoonTemplatesV39.generate(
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
        final String pubspec = project.textFiles['pubspec.yaml']!;
        expect(pubspec, contains('ref: v39.0.0'));
        expect(pubspec, isNot(contains('v26.0.0')));
        expect(pubspec, isNot(contains('v38.0.0')));
        expect(pubspec, contains('name: ${project.spec.dartPackageName}'));
        final String readme = project.textFiles['README.md']!;
        expect(readme, contains('الأذونات وليه'));
        expect(readme, contains('سياسة الخصوصية'));
        expect(readme, contains('v39.0.0'));
        expect(readme, contains('27/27'));
        expect(readme, contains('24/24'));
        expect(readme, contains('21/21'));
        expect(readme, contains('18/18'));
        expect(readme, contains('15/15'));
        expect(readme, contains('12/12'));
        expect(readme, contains('flutter build apk --debug'));
        final Map<String, Object?> meta = jsonDecode(
          project.textFiles['sukoon/template.json']!,
        ) as Map<String, Object?>;
        expect(meta['template'], template.id);
        expect(meta['kitId'], template.kitId);
        expect(meta['sukoonVersion'], '39.0.0');
        expect(meta['sukoonGitRef'], 'v39.0.0');
        expect(meta['domainFile'], template.domainFile);
        expect(meta['kitMapCoverage'], '27/27');
        expect(meta['previousKitMapCoverage'], '24/24');
        expect(meta['earlierKitMapCoverage'], '21/21');
        expect(meta['midKitMapCoverage'], '18/18');
        expect(meta['fifteenKitMapCoverage'], '15/15');
        expect(meta['earliestKitMapCoverage'], '12/12');
        expect(project.summaryAr, contains('22 ملف'));
        expect(project.summaryAr, contains('27/27'));
      });

      test('${template.id}: generated code uses real Sukoon APIs', () {
        final SukoonTemplateProjectV39 project = SukoonTemplatesV39.generate(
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
        final String allText = project.textFiles.values.join('\n');
        expect(allText, isNot(contains('v38.0.0')));
        expect(allText, isNot(contains('v37.0.0')));
        expect(allText, isNot(contains('v26.0.0')));
      });

      test('${template.id}: deterministic files and ZIP bytes', () {
        final SukoonTemplateProjectV39 a = SukoonTemplatesV39.generate(
          template,
        );
        final SukoonTemplateProjectV39 b = SukoonTemplatesV39.generate(
          template,
        );
        expect(a.textFiles, b.textFiles);
        expect(a.zipBytes, b.zipBytes);
        expect(a.zipFileName, endsWith('-sukoon-v39.zip'));
      });

      test('${template.id}: ZIP round-trips with CRC verification', () {
        final SukoonTemplateProjectV39 project = SukoonTemplatesV39.generate(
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
      final SukoonTemplateProjectV39 project = SukoonTemplatesV39.generateBooks(
        spec: const SukoonProjectRecipeSpec(
          appNameAr: 'كتب الحي',
          appNameEn: 'Home Books',
          packageId: 'com.example.books',
          kits: <SukoonProjectKit>[],
        ),
      );
      expect(project.textFiles['lib/main.dart'], contains('كتب الحي'));
      expect(project.zipFileName, contains('home_books'));
      expect(project.fileCount, 22);
    });
  });

  group('exact math in generated domain code', () {
    test('cinema: seat piastres, shares sum 10000, honesty', () {
      final SukoonTemplateProjectV39 project =
          SukoonTemplatesV39.generateCinema();
      final String domain = project.textFiles['lib/domain/cinema_domain.dart']!;
      final String domainTest = project.textFiles['test/domain_test.dart']!;
      expect(domain, contains('seatPricePiastres'));
      expect(domain, contains('bookingsTotalPiastres'));
      expect(domain, contains('genreShareBasisPoints'));
      expect(domain, contains('10000'));
      expect(domain, contains('مش ضمان'));
      expect(domain, contains('تجريبية'));
      expect(domainTest, contains('153000'));
      expect(domainTest, contains('727'));
    });

    test('books: progress permille, due dates, honesty', () {
      final SukoonTemplateProjectV39 project =
          SukoonTemplatesV39.generateBooks();
      final String domain = project.textFiles['lib/domain/books_domain.dart']!;
      final String domainTest = project.textFiles['test/domain_test.dart']!;
      expect(domain, contains('progressPermille'));
      expect(domain, contains('overdueLoanCount'));
      expect(domain, contains('مش إشعار مكتبة'));
      expect(domainTest, contains('651'));
      expect(domainTest, contains('1450'));
    });

    test('museums: visited permille, ticket piastres, honesty', () {
      final SukoonTemplateProjectV39 project =
          SukoonTemplatesV39.generateMuseums();
      final String domain =
          project.textFiles['lib/domain/museums_domain.dart']!;
      final String domainTest = project.textFiles['test/domain_test.dart']!;
      expect(domain, contains('visitedPermille'));
      expect(domain, contains('bookedTicketsTotalPiastres'));
      expect(domain, contains('مش ضمان دخول'));
      expect(domainTest, contains('[1250, 2500, 1250, 2500, 2500, 0]'));
      expect(domainTest, contains('34000'));
    });
  });

  group('pre-publish check v39', () {
    test('clean templates pass with a high score', () {
      for (final SukoonTemplateProjectV39 project
          in SukoonTemplatesV39.generateAll()) {
        final SukoonPrePublishReportV39 report = project.prePublish();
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
        expect(json['checkVersion'], '39.0.0');
        expect(json['kitMapCoverage'], '27/27');
        expect(json['previousKitMapCoverage'], '24/24');
        expect(json['score'], report.score);
      }
    });

    test('planted secrets are caught through the inherited layers', () {
      final SukoonTemplateProjectV39 project =
          SukoonTemplatesV39.generateCinema();
      final Map<String, String> dirty = <String, String>{
        ...project.textFiles,
        'lib/config.dart': "const String apiKey = 'abcd1234efgh5678';\n",
      };
      final SukoonPrePublishReportV39 report =
          SukoonPrePublishCheckV39.checkFiles(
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

    test('v39 layer: stale v38 ref, vague domains, undeclared map', () {
      final SukoonTemplateProjectV39 cinema =
          SukoonTemplatesV39.generateCinema();
      final Map<String, String> stale = <String, String>{
        ...cinema.textFiles,
        'README.md': '${cinema.textFiles['README.md']}\nمثبتة على v38.0.0\n',
      };
      final SukoonPrePublishReportV39 staleReport =
          SukoonPrePublishCheckV39.checkFiles(
            stale,
            binaryPaths: cinema.iconPngs.keys,
          );
      expect(
        staleReport.extraFindings.any(
          (SukoonPublishFinding f) => f.id == 'stale-ref-v39',
        ),
        isTrue,
      );

      final Map<String, String> vagueCinema = <String, String>{
        ...cinema.textFiles,
        'lib/domain/cinema_domain.dart':
            '// دومين سينما من غير مقاعد بالقرش\n'
            'class Film { const Film(); }\n',
      };
      final SukoonPrePublishReportV39 vagueCinemaReport =
          SukoonPrePublishCheckV39.checkFiles(
            vagueCinema,
            binaryPaths: cinema.iconPngs.keys,
          );
      expect(
        vagueCinemaReport.extraFindings.any(
          (SukoonPublishFinding f) => f.id == 'cinema-seats-v39',
        ),
        isTrue,
      );

      final SukoonTemplateProjectV39 books = SukoonTemplatesV39.generateBooks();
      final Map<String, String> vagueBooks = <String, String>{
        ...books.textFiles,
        'lib/domain/books_domain.dart':
            '// دومين كتب من غير تقدم ولا استحقاق\n'
            'class Book { const Book(); }\n',
      };
      final SukoonPrePublishReportV39 vagueBooksReport =
          SukoonPrePublishCheckV39.checkFiles(
            vagueBooks,
            binaryPaths: books.iconPngs.keys,
          );
      expect(
        vagueBooksReport.extraFindings.any(
          (SukoonPublishFinding f) => f.id == 'books-progress-v39',
        ),
        isTrue,
      );

      final SukoonTemplateProjectV39 museums =
          SukoonTemplatesV39.generateMuseums();
      final Map<String, String> vagueMuseums = <String, String>{
        ...museums.textFiles,
        'lib/domain/museums_domain.dart':
            '// دومين متاحف من غير زيارات ولا تذاكر\n'
            'class Museum { const Museum(); }\n',
      };
      final SukoonPrePublishReportV39 vagueMuseumsReport =
          SukoonPrePublishCheckV39.checkFiles(
            vagueMuseums,
            binaryPaths: museums.iconPngs.keys,
          );
      expect(
        vagueMuseumsReport.extraFindings.any(
          (SukoonPublishFinding f) => f.id == 'museums-visited-v39',
        ),
        isTrue,
      );

      final Map<String, String> undeclared = <String, String>{
        ...cinema.textFiles,
        'sukoon/template.json': cinema.textFiles['sukoon/template.json']!
            .replaceAll('27/27', '24/27'),
      };
      final SukoonPrePublishReportV39 undeclaredReport =
          SukoonPrePublishCheckV39.checkFiles(
            undeclared,
            binaryPaths: cinema.iconPngs.keys,
          );
      expect(
        undeclaredReport.extraFindings.any(
          (SukoonPublishFinding f) => f.id == 'kit-map-v39',
        ),
        isTrue,
      );
    });

    test('moving ref is caught', () {
      final SukoonTemplateProjectV39 project =
          SukoonTemplatesV39.generateMuseums();
      final Map<String, String> unpinned = <String, String>{
        ...project.textFiles,
        'pubspec.yaml': project.textFiles['pubspec.yaml']!.replaceAll(
          'ref: v39.0.0',
          'ref: main',
        ),
      };
      final SukoonPrePublishReportV39 report =
          SukoonPrePublishCheckV39.checkFiles(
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
      final SukoonTemplateProjectV39 project =
          SukoonTemplatesV39.generateCinema();
      final SukoonApkSmokePlanV39 plan = project.smokePlan;
      expect(plan.steps, hasLength(6));
      expect(
        plan.steps.map((SukoonApkSmokeStepV39 s) => s.stage).toList(),
        SukoonApkSmokeStageV39.values,
      );
      expect(plan.steps.last.command, 'flutter build apk --debug');
      expect(plan.steps[1].command, contains('--project-name sukoon_cinema'));
      expect(plan.summaryAr, contains('مش إثبات'));
    });

    test('not-run and blocked results never claim a built APK', () {
      final SukoonApkSmokePlanV39 plan =
          SukoonTemplatesV39.generateBooks().smokePlan;
      final SukoonApkSmokeResultV39 notRun = SukoonApkSmokeResultV39.notRun(
        plan,
      );
      expect(notRun.apkBuilt, isFalse);
      expect(notRun.summaryAr, contains('مفيش APK مبني'));

      final List<SukoonApkSmokeStepV39> steps = <SukoonApkSmokeStepV39>[
        for (final SukoonApkSmokeStepV39 s in plan.steps)
          switch (s.stage) {
            SukoonApkSmokeStageV39.buildApk => s.copyWith(
              status: SukoonApkSmokeStatusV39.blocked,
              exitCode: 1,
              detailAr: 'Gradle: Connection refused (sandbox)',
            ),
            SukoonApkSmokeStageV39.analyze || SukoonApkSmokeStageV39.test =>
              s.copyWith(status: SukoonApkSmokeStatusV39.passed, exitCode: 0),
            _ => s.copyWith(status: SukoonApkSmokeStatusV39.passed),
          },
      ];
      final SukoonApkSmokeResultV39 blocked = SukoonApkSmokeResultV39(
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
      final SukoonApkSmokePlanV39 plan =
          SukoonTemplatesV39.generateMuseums().smokePlan;
      final SukoonApkSmokeResultV39 done = SukoonApkSmokeResultV39(
        templateId: plan.templateId,
        steps: <SukoonApkSmokeStepV39>[
          for (final SukoonApkSmokeStepV39 s in plan.steps)
            s.copyWith(status: SukoonApkSmokeStatusV39.passed, exitCode: 0),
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
      final List<SukoonTemplateProjectV39> projects =
          SukoonTemplatesV39.generateAll();
      SukoonAppTemplateV39? tapped;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.rtl,
          child: SukoonTemplatesCardV39(
            projects: projects,
            onTemplateTap: (SukoonAppTemplateV39 t) => tapped = t,
          ),
        ),
      );
      expect(find.textContaining('تطبيق سينما'), findsOneWidget);
      expect(find.textContaining('تطبيق كتب'), findsOneWidget);
      expect(find.textContaining('تطبيق متاحف'), findsOneWidget);
      expect(find.textContaining('27/27'), findsWidgets);
      expect(find.textContaining('/100'), findsNWidgets(3));
      await tester.tap(find.textContaining('تطبيق كتب'));
      expect(tapped, SukoonAppTemplateV39.books);
      expect(tester.takeException(), isNull);
    });

    testWidgets('kit map card lists all twenty-seven kits as templated', (
      WidgetTester tester,
    ) async {
      SukoonKitMapEntryV39? tapped;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.rtl,
          child: SingleChildScrollView(
            child: SukoonKitMapCardV39(
              dark: true,
              onEntryTap: (SukoonKitMapEntryV39 e) => tapped = e,
            ),
          ),
        ),
      );
      expect(find.textContaining('خريطة الكيتس 27/27'), findsOneWidget);
      expect(find.text('قالب كامل'), findsNWidgets(27));
      expect(find.text('ناقص'), findsNothing);
      expect(find.textContaining('جديد في v39'), findsNWidgets(3));
      await tester.ensureVisible(find.text('الكتب'));
      await tester.tap(find.text('الكتب'));
      expect(tapped?.kitId, 'books');
      expect(tester.takeException(), isNull);
    });
  });
}
