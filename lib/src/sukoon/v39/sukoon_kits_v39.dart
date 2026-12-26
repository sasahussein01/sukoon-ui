// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v39 — cinema / books / museums kits as working
/// ledgers: the twenty-fifth, twenty-sixth and twenty-seventh
/// kits.
///
/// v30–v38 built twenty-four kits and their templates. v39
/// adds three culture domains at the same depth: a pure-Dart
/// immutable state class with JSON, a [ChangeNotifier]
/// controller that owns the mutations (refusals are named
/// values, never silent no-ops), and one ledger widget whose
/// taps drive the controller, light and dark.
///
///  * Cinema ([SukoonCinemaStateV39]): films with a rating in
///    exact permille of ten beside its declared source,
///    showtimes with a seat price in whole piastres and a
///    declared booked-seat count, and seat bookings whose
///    total is seats × price in piastres, summed exactly.
///    Occupancy permille and genre shares (largest-remainder
///    basis points summing to exactly 10000) are derived,
///    never typed beside the record. The honesty note is
///    plain: showtimes, prices and seats are what the host
///    declared when recorded, a rating is its source's
///    figure and not a guarantee the film will please, and
///    this ledger neither books nor pays.
///  * Books ([SukoonBooksStateV39]): a shelf of books with
///    total and read pages, so reading progress permille per
///    book and across the shelf is exact; genre page shares
///    are largest-remainder basis points summing to exactly
///    10000; lending records carry a due date in whole days
///    (negative is overdue, counted exactly) and a daily
///    page goal with today's recorded pages. The honesty
///    note says progress and due dates are what was recorded
///    here, not a library notice or a reading verdict.
///  * Museums ([SukoonMuseumsStateV39]): museums, exhibits
///    with a visited flag (visited permille overall and per
///    museum, exact), and timed-entry tickets whose total is
///    visitors × price in whole piastres, summed exactly for
///    booked tickets only. The honesty note says entry times
///    and prices are what the host declared, not a confirmed
///    ticket or a guaranteed entry, and this ledger neither
///    books nor pays.
///
/// Identity unchanged: calm solid surfaces; glass functional
/// only (the black island pill here; dock/sheets/media in
/// the full library); one sage accent with the gold seed as
/// a micro-accent shape; petal corner, Arabic editorial
/// ledger; no glow, blobs, gradient headlines, emoji icons,
/// cards in cards, or identical trios; Arabic RTL first,
/// body line-height 1.8, no letter-spacing on Arabic,
/// spacing on the 4px grid. Each state exposes `auditInput`
/// so `SukoonSlopAudit.check` can re-verify the composition.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../v26/sukoon_anti_slop_v26.dart';
import '../v28/sukoon_legacy_subscreens_v28.dart';
import '../v37/sukoon_kits_v37.dart';
import '../v38/sukoon_kits_v38.dart';

/// Version stamp for v39 kits.
const String sukoonKitsV39Version = '39.0.0';

/// Arabic-Indic digits (٠١٢٣) for any value's string form.
String sukoonArabicDigitsV39(Object input) => sukoonArabicDigitsV38(input);

/// Grouped integer with Arabic thousands separator: «١٬٢٣٤٬٥٦٧».
String sukoonFormatIntArV39(int value) => sukoonFormatIntArV38(value);

/// Basis points as a percentage: 4396 → «٤٣٫٩٪».
String sukoonFormatBasisPointsArV39(int basisPoints) =>
    sukoonFormatBasisPointsArV38(basisPoints);

/// Permille as a percentage: 830 → «٨٣٪», 638 → «٦٣٫٨٪».
String sukoonFormatPermilleArV39(int permille) =>
    sukoonFormatPermilleArV38(permille);

/// Exact permille of [part] over [whole]: floor, 0 when
/// [whole] is not positive. 2 of 3 is 666‰, never 667.
int sukoonPermilleV39(int part, int whole) => sukoonPermilleV38(part, whole);

/// Largest-remainder basis-point shares summing to exactly
/// 10000 whenever the total weight is positive.
List<int> sukoonBasisPointSharesV39(List<int> weights) =>
    sukoonBasisPointSharesV38(weights);

/// Minutes as «٢ س ٥١ د»; whole hours stay whole («٢ س»).
String sukoonFormatMinutesArV39(int minutes) =>
    sukoonFormatMinutesArV38(minutes);

/// Whole piastres as exact pounds: 153000 → «١٬٥٣٠ ج.م»,
/// 15050 → «١٥٠٫٥٠ ج.م». No float ever touches the money.
String sukoonFormatPiastresArV39(int piastres) =>
    sukoonFormatPiastresArV37(piastres);

/// A minute of day as «١٩:٣٠» in Arabic-Indic digits.
String sukoonFormatMinuteOfDayArV39(int minuteOfDay) =>
    sukoonFormatMinuteOfDayArV37(minuteOfDay);

/// A rating permille of ten as «٨٫٦ من ١٠»: 860 → «٨٫٦ من
/// ١٠», 1000 → «١٠ من ١٠», 0 → «٠ من ١٠». The tenths are
/// stated exactly; negative input clamps to zero and input
/// above 1000 clamps to ten, because the record itself is
/// validated to ٠..١٠٠٠ at construction.
String sukoonFormatRatingArV39(int ratingPermille) {
  final int r = math.min(1000, math.max(0, ratingPermille));
  final int whole = r ~/ 100;
  final int tenth = (r % 100) ~/ 10;
  final int hundredth = r % 10;
  if (hundredth == 0 && tenth == 0) {
    return '${sukoonFormatIntArV39(whole)} من ١٠';
  }
  if (hundredth == 0) {
    return '${sukoonFormatIntArV39(whole)}٫'
        '${sukoonArabicDigitsV39(tenth)} من ١٠';
  }
  return '${sukoonFormatIntArV39(whole)}٫'
      '${sukoonArabicDigitsV39(tenth)}'
      '${sukoonArabicDigitsV39(hundredth)} من ١٠';
}

/// A due offset in whole days: 3 → «فاضل ٣ أيام», 1 →
/// «فاضل يوم», 0 → «الاستحقاق النهارده», -2 → «متأخر يومين»
/// (sign kept in the word, never a rounded compliment).
String sukoonFormatDueDaysArV39(int dueInDays) => switch (dueInDays) {
  0 => 'الاستحقاق النهارده',
  1 => 'فاضل يوم على الاستحقاق',
  2 => 'فاضل يومين على الاستحقاق',
  -1 => 'متأخر يوم عن الاستحقاق',
  -2 => 'متأخر يومين عن الاستحقاق',
  _ when dueInDays > 0 =>
    'فاضل ${sukoonFormatIntArV39(dueInDays)} أيام على الاستحقاق',
  _ => 'متأخر ${sukoonFormatIntArV39(-dueInDays)} أيام عن الاستحقاق',
};

/// The three v39 kits — kits twenty-five to twenty-seven.
enum SukoonKitKindV39 { cinema, books, museums }

extension SukoonKitKindV39X on SukoonKitKindV39 {
  String get labelAr => switch (this) {
    SukoonKitKindV39.cinema => 'السينما',
    SukoonKitKindV39.books => 'الكتب',
    SukoonKitKindV39.museums => 'المتاحف',
  };

  String get noteAr => switch (this) {
    SukoonKitKindV39.cinema =>
      'مواعيد عرض ومقاعد بالقرش وتقييم بمصدر معلن مش ضمان',
    SukoonKitKindV39.books =>
      'تقدم قراءة بالألف ورفوف وإعارة بمواعيد استحقاق بالأيام',
    SukoonKitKindV39.museums =>
      'تذاكر دخول بموعد ومعروضات اتزارت بالألف المضبوط',
  };

  /// Stable kit id used by the v39 kit map registry.
  String get kitId => switch (this) {
    SukoonKitKindV39.cinema => 'cinema',
    SukoonKitKindV39.books => 'books',
    SukoonKitKindV39.museums => 'museums',
  };
}

/// Shared audit description for the three kit ledgers, same
/// geometry as v28–v38: varied 4px-grid spacing, one hero
/// tile (no equal siblings), two radii, the full type scale,
/// nothing centred, zero decorative glass — the island pill
/// is the one functional-glass surface — one accent, flat
/// nesting, body line-height 1.8, tap targets ≥ 48.
SukoonSlopAuditInput sukoonKitAuditInputV39(List<String> copyLines) =>
    SukoonSlopAuditInput(
      copyLines: copyLines,
      spacings: const <double>[20, 24, 12, 28, 8, 20],
      cardHeights: const <double>[152],
      radii: const <double>[30, 20],
      typeSizes: SukoonTypeScaleV26.sizes,
      centeredBlocks: 0,
      totalBlocks: 6,
      functionalGlassCount: 1,
      minTapTarget: 48,
    );

bool _listEq<T>(List<T> a, List<T> b) =>
    a.length == b.length &&
    <bool>[for (int i = 0; i < a.length; i++) a[i] == b[i]]
        .every((bool e) => e);

List<Object?> _jsonList<T>(List<T> items, Map<String, Object?> Function(T) f) =>
    <Object?>[for (final T i in items) f(i)];

List<T> _fromJsonList<T>(Object? raw, T Function(Map<String, Object?>) f) =>
    <T>[
      for (final Object? e in (raw as List<Object?>?) ?? const <Object?>[])
        f((e! as Map<Object?, Object?>).cast<String, Object?>()),
    ];

// ---------------------------------------------------------------------------
// Cinema — showtimes, seat prices in piastres, declared-source ratings
// ---------------------------------------------------------------------------

/// The honesty note, shown wherever showtimes, prices or
/// ratings appear: these are host-declared figures recorded
/// in this ledger, not a confirmed booking, and a rating is
/// its declared source's number, never a guarantee.
const String sukoonCinemaHonestyArV39 =
    'تنبيه صريح: مواعيد العرض وأسعار المقاعد والمقاعد '
    'المحجوزة دي كما أعلنها المضيف وقت التسجيل، والتقييم '
    'رقم من مصدره المعلن جنبه ومش ضمان إن الفيلم هيعجبك. '
    'الدفتر ده مش بيحجز ومش بيدفع ومش بيأكد مقعد؛ الحجز '
    'والدفع والتأكيد مسؤولية خدمة السينما أو المضيف.';

/// What kind of film a record is. Genres describe the
/// record; shares are computed from declared booked seats.
enum SukoonFilmGenreV39 { drama, comedy, scienceFiction, documentary, other }

extension SukoonFilmGenreV39X on SukoonFilmGenreV39 {
  String get labelAr => switch (this) {
    SukoonFilmGenreV39.drama => 'دراما',
    SukoonFilmGenreV39.comedy => 'كوميديا',
    SukoonFilmGenreV39.scienceFiction => 'خيال علمي',
    SukoonFilmGenreV39.documentary => 'وثائقي',
    SukoonFilmGenreV39.other => 'أخرى',
  };
}

/// How a showtime is presented, as declared by the host.
enum SukoonShowFormatV39 { standard, threeDimensional, largeScreen }

extension SukoonShowFormatV39X on SukoonShowFormatV39 {
  String get labelAr => switch (this) {
    SukoonShowFormatV39.standard => 'عرض عادي',
    SukoonShowFormatV39.threeDimensional => 'ثلاثي الأبعاد',
    SukoonShowFormatV39.largeScreen => 'شاشة كبيرة',
  };
}

/// One film: runtime in whole minutes and a rating in exact
/// permille of ten (860 is ٨٫٦ من ١٠) beside the source that
/// declared it. The source travels with the number, always.
@immutable
class SukoonFilmV39 {
  const SukoonFilmV39({
    required this.id,
    required this.titleAr,
    required this.genre,
    required this.runtimeMinutes,
    required this.ratingPermille,
    required this.ratingSourceAr,
  });

  final String id;
  final String titleAr;
  final SukoonFilmGenreV39 genre;
  final int runtimeMinutes;

  /// ٠..١٠٠٠ permille of ten, validated by the state.
  final int ratingPermille;

  /// Who declared the rating, in words, shown beside it.
  final String ratingSourceAr;

  String get ratingLabelAr =>
      '${sukoonFormatRatingArV39(ratingPermille)} '
      '(المصدر المعلن: $ratingSourceAr)';

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'titleAr': titleAr,
    'genre': genre.name,
    'runtimeMinutes': runtimeMinutes,
    'ratingPermille': ratingPermille,
    'ratingSourceAr': ratingSourceAr,
  };

  factory SukoonFilmV39.fromJson(Map<String, Object?> json) => SukoonFilmV39(
    id: json['id']! as String,
    titleAr: json['titleAr']! as String,
    genre: SukoonFilmGenreV39.values.byName(json['genre']! as String),
    runtimeMinutes: (json['runtimeMinutes']! as num).toInt(),
    ratingPermille: (json['ratingPermille']! as num).toInt(),
    ratingSourceAr: json['ratingSourceAr']! as String,
  );

  @override
  bool operator ==(Object other) =>
      other is SukoonFilmV39 &&
      other.id == id &&
      other.titleAr == titleAr &&
      other.genre == genre &&
      other.runtimeMinutes == runtimeMinutes &&
      other.ratingPermille == ratingPermille &&
      other.ratingSourceAr == ratingSourceAr;

  @override
  int get hashCode => Object.hash(
    id,
    titleAr,
    genre,
    runtimeMinutes,
    ratingPermille,
    ratingSourceAr,
  );
}

/// One showtime: a film in a hall at a minute of day, a seat
/// price in whole piastres, and the host-declared seat counts.
/// Occupancy permille is derived by the state.
@immutable
class SukoonShowtimeV39 {
  const SukoonShowtimeV39({
    required this.id,
    required this.filmId,
    required this.hallAr,
    required this.startMinuteOfDay,
    required this.seatPricePiastres,
    required this.totalSeats,
    required this.declaredBookedSeats,
    required this.format,
  });

  final String id;
  final String filmId;
  final String hallAr;

  /// ٠..١٤٣٩, validated by the state.
  final int startMinuteOfDay;

  /// Whole piastres per seat; never a float.
  final int seatPricePiastres;
  final int totalSeats;

  /// Seats the host declared booked when recorded. This
  /// ledger's own bookings are counted separately.
  final int declaredBookedSeats;
  final SukoonShowFormatV39 format;

  int get occupancyPermille =>
      sukoonPermilleV39(declaredBookedSeats, totalSeats);
  int get declaredRemainingSeats => totalSeats - declaredBookedSeats;
  String get startLabelAr => sukoonFormatMinuteOfDayArV39(startMinuteOfDay);
  String get seatPriceLabelAr => sukoonFormatPiastresArV39(seatPricePiastres);

  SukoonShowtimeV39 copyWith({int? declaredBookedSeats}) => SukoonShowtimeV39(
    id: id,
    filmId: filmId,
    hallAr: hallAr,
    startMinuteOfDay: startMinuteOfDay,
    seatPricePiastres: seatPricePiastres,
    totalSeats: totalSeats,
    declaredBookedSeats: declaredBookedSeats ?? this.declaredBookedSeats,
    format: format,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'filmId': filmId,
    'hallAr': hallAr,
    'startMinuteOfDay': startMinuteOfDay,
    'seatPricePiastres': seatPricePiastres,
    'totalSeats': totalSeats,
    'declaredBookedSeats': declaredBookedSeats,
    'format': format.name,
  };

  factory SukoonShowtimeV39.fromJson(Map<String, Object?> json) =>
      SukoonShowtimeV39(
        id: json['id']! as String,
        filmId: json['filmId']! as String,
        hallAr: json['hallAr']! as String,
        startMinuteOfDay: (json['startMinuteOfDay']! as num).toInt(),
        seatPricePiastres: (json['seatPricePiastres']! as num).toInt(),
        totalSeats: (json['totalSeats']! as num).toInt(),
        declaredBookedSeats: (json['declaredBookedSeats']! as num).toInt(),
        format: SukoonShowFormatV39.values.byName(json['format']! as String),
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonShowtimeV39 &&
      other.id == id &&
      other.filmId == filmId &&
      other.hallAr == hallAr &&
      other.startMinuteOfDay == startMinuteOfDay &&
      other.seatPricePiastres == seatPricePiastres &&
      other.totalSeats == totalSeats &&
      other.declaredBookedSeats == declaredBookedSeats &&
      other.format == format;

  @override
  int get hashCode => Object.hash(
    id,
    filmId,
    hallAr,
    startMinuteOfDay,
    seatPricePiastres,
    totalSeats,
    declaredBookedSeats,
    format,
  );
}

/// One seat booking recorded in this ledger. The total is
/// derived by the state as seats × the showtime's declared
/// seat price in piastres — never typed beside the record.
@immutable
class SukoonSeatBookingV39 {
  const SukoonSeatBookingV39({
    required this.id,
    required this.showtimeId,
    required this.seats,
  });

  final String id;
  final String showtimeId;
  final int seats;

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'showtimeId': showtimeId,
    'seats': seats,
  };

  factory SukoonSeatBookingV39.fromJson(Map<String, Object?> json) =>
      SukoonSeatBookingV39(
        id: json['id']! as String,
        showtimeId: json['showtimeId']! as String,
        seats: (json['seats']! as num).toInt(),
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonSeatBookingV39 &&
      other.id == id &&
      other.showtimeId == showtimeId &&
      other.seats == seats;

  @override
  int get hashCode => Object.hash(id, showtimeId, seats);
}

/// Named outcomes of cinema mutations.
enum SukoonCinemaResultV39 {
  filmAdded,
  showtimeAdded,
  seatsBooked,
  bookingCancelled,
  declaredBookedUpdated,
  refusedDuplicateId,
  refusedUnknownFilm,
  refusedUnknownShowtime,
  refusedUnknownBooking,
  refusedInvalidFilm,
  refusedInvalidShowtime,
  refusedInvalidSeats,
  refusedNotEnoughSeats,
}

extension SukoonCinemaResultV39X on SukoonCinemaResultV39 {
  String get labelAr => switch (this) {
    SukoonCinemaResultV39.filmAdded => 'انضاف الفيلم بتقييمه ومصدره المعلن',
    SukoonCinemaResultV39.showtimeAdded => 'انضاف موعد العرض بسعره بالقرش',
    SukoonCinemaResultV39.seatsBooked =>
      'اتسجل حجز المقاعد في الدفتر؛ التأكيد عند خدمة السينما',
    SukoonCinemaResultV39.bookingCancelled => 'اتلغى حجز المقاعد من الدفتر',
    SukoonCinemaResultV39.declaredBookedUpdated =>
      'اتحدث عدد المقاعد المحجوزة كما أعلنه المضيف',
    SukoonCinemaResultV39.refusedDuplicateId =>
      'مرفوض: فيه سجل بنفس المعرف أصلًا',
    SukoonCinemaResultV39.refusedUnknownFilm => 'مرفوض: الفيلم ده مش في الدفتر',
    SukoonCinemaResultV39.refusedUnknownShowtime =>
      'مرفوض: موعد العرض ده مش في الدفتر',
    SukoonCinemaResultV39.refusedUnknownBooking =>
      'مرفوض: الحجز ده مش في الدفتر',
    SukoonCinemaResultV39.refusedInvalidFilm =>
      'مرفوض: التقييم لازم بين صفر وألف بالألف ومدة الفيلم موجبة ومصدره مكتوب',
    SukoonCinemaResultV39.refusedInvalidShowtime => 'مرفوض: السعر والمقاعد لازم موجبين والمحجوز المعلن جوه الكلي والموعد جوه اليوم',
    SukoonCinemaResultV39.refusedInvalidSeats =>
      'مرفوض: عدد المقاعد لازم عدد صحيح موجب',
    SukoonCinemaResultV39.refusedNotEnoughSeats =>
      'مرفوض: المقاعد الباقية المعلنة أقل من المطلوب',
  };

  bool get isRefusal => name.startsWith('refused');
}

/// The cinema ledger: films, showtimes and seat bookings.
/// Every figure — occupancy permille, remaining seats,
/// booking totals in piastres, genre shares in basis points
/// summing to exactly 10000 — is derived from the record.
@immutable
class SukoonCinemaStateV39 {
  SukoonCinemaStateV39({
    List<SukoonFilmV39> films = const <SukoonFilmV39>[],
    List<SukoonShowtimeV39> showtimes = const <SukoonShowtimeV39>[],
    List<SukoonSeatBookingV39> bookings = const <SukoonSeatBookingV39>[],
  }) : films = List<SukoonFilmV39>.unmodifiable(films),
       showtimes = List<SukoonShowtimeV39>.unmodifiable(showtimes),
       bookings = List<SukoonSeatBookingV39>.unmodifiable(bookings) {
    final Set<String> filmIds = <String>{};
    for (final SukoonFilmV39 f in films) {
      if (!filmIds.add(f.id)) throw ArgumentError('duplicate film ${f.id}');
      if (f.runtimeMinutes <= 0) {
        throw ArgumentError('film ${f.id}: runtime must be positive');
      }
      if (f.ratingPermille < 0 || f.ratingPermille > 1000) {
        throw ArgumentError('film ${f.id}: rating outside 0..1000 permille');
      }
      if (f.ratingSourceAr.trim().isEmpty) {
        throw ArgumentError('film ${f.id}: rating source must be declared');
      }
    }
    final Set<String> showtimeIds = <String>{};
    for (final SukoonShowtimeV39 s in showtimes) {
      if (!showtimeIds.add(s.id)) {
        throw ArgumentError('duplicate showtime ${s.id}');
      }
      if (!filmIds.contains(s.filmId)) {
        throw ArgumentError('showtime ${s.id}: unknown film ${s.filmId}');
      }
      if (s.startMinuteOfDay < 0 || s.startMinuteOfDay > 1439) {
        throw ArgumentError('showtime ${s.id}: start outside the day');
      }
      if (s.seatPricePiastres <= 0) {
        throw ArgumentError('showtime ${s.id}: seat price must be positive');
      }
      if (s.totalSeats <= 0 ||
          s.declaredBookedSeats < 0 ||
          s.declaredBookedSeats > s.totalSeats) {
        throw ArgumentError('showtime ${s.id}: declared seats outside total');
      }
    }
    final Set<String> bookingIds = <String>{};
    for (final SukoonSeatBookingV39 b in bookings) {
      if (!bookingIds.add(b.id)) {
        throw ArgumentError('duplicate booking ${b.id}');
      }
      if (!showtimeIds.contains(b.showtimeId)) {
        throw ArgumentError('booking ${b.id}: unknown showtime');
      }
      if (b.seats <= 0) {
        throw ArgumentError('booking ${b.id}: seats must be positive');
      }
    }
    for (final SukoonShowtimeV39 s in showtimes) {
      if (mySeatsFor(s.id) > s.declaredRemainingSeats) {
        throw ArgumentError(
          'showtime ${s.id}: ledger bookings exceed declared remaining',
        );
      }
    }
  }

  /// Declared sample data (see [sukoonCinemaSampleV39]).
  factory SukoonCinemaStateV39.sample() => sukoonCinemaSampleV39();

  /// Alias matching the v37 `demo()` naming.
  factory SukoonCinemaStateV39.demo() => sukoonCinemaSampleV39();

  final List<SukoonFilmV39> films;
  final List<SukoonShowtimeV39> showtimes;
  final List<SukoonSeatBookingV39> bookings;

  String get honestyNoteAr => sukoonCinemaHonestyArV39;
  int get filmCount => films.length;
  int get showtimeCount => showtimes.length;
  int get bookingCount => bookings.length;

  SukoonFilmV39? filmById(String id) {
    for (final SukoonFilmV39 f in films) {
      if (f.id == id) return f;
    }
    return null;
  }

  SukoonShowtimeV39? showtimeById(String id) {
    for (final SukoonShowtimeV39 s in showtimes) {
      if (s.id == id) return s;
    }
    return null;
  }

  SukoonSeatBookingV39? bookingById(String id) {
    for (final SukoonSeatBookingV39 b in bookings) {
      if (b.id == id) return b;
    }
    return null;
  }

  /// Mean declared rating, exact permille floor of the sum
  /// over the film count. A mean of declared figures, stated
  /// as such — not a verdict on any film.
  int get averageRatingPermille => filmCount == 0
      ? 0
      : films.fold<int>(0, (int s, SukoonFilmV39 f) => s + f.ratingPermille) ~/
            filmCount;

  int get totalSeats =>
      showtimes.fold<int>(0, (int s, SukoonShowtimeV39 e) => s + e.totalSeats);
  int get declaredBookedSeats => showtimes.fold<int>(
    0,
    (int s, SukoonShowtimeV39 e) => s + e.declaredBookedSeats,
  );

  /// Declared booked over declared total, exact permille.
  int get occupancyPermille =>
      sukoonPermilleV39(declaredBookedSeats, totalSeats);

  /// This ledger's own booked seats for one showtime.
  int mySeatsFor(String showtimeId) => bookings
      .where((SukoonSeatBookingV39 b) => b.showtimeId == showtimeId)
      .fold<int>(0, (int s, SukoonSeatBookingV39 b) => s + b.seats);

  int get mySeatCount =>
      bookings.fold<int>(0, (int s, SukoonSeatBookingV39 b) => s + b.seats);

  /// Seats still bookable on the declared figures: declared
  /// remaining minus this ledger's own bookings. Never
  /// negative in a valid state.
  int remainingSeatsFor(String showtimeId) {
    final SukoonShowtimeV39? s = showtimeById(showtimeId);
    if (s == null) return 0;
    return s.declaredRemainingSeats - mySeatsFor(showtimeId);
  }

  int get totalRemainingSeats => showtimes.fold<int>(
    0,
    (int s, SukoonShowtimeV39 e) => s + remainingSeatsFor(e.id),
  );

  /// One booking's total: seats × declared seat price,
  /// whole piastres, exact.
  int bookingTotalPiastres(SukoonSeatBookingV39 booking) =>
      booking.seats * showtimeById(booking.showtimeId)!.seatPricePiastres;

  /// All bookings summed in piastres. Exact integer sum.
  int get bookingsTotalPiastres => bookings.fold<int>(
    0,
    (int s, SukoonSeatBookingV39 b) => s + bookingTotalPiastres(b),
  );

  int get cheapestSeatPiastres => showtimes.fold<int>(
    0,
    (int s, SukoonShowtimeV39 e) =>
        s == 0 ? e.seatPricePiastres : math.min(s, e.seatPricePiastres),
  );

  /// The earliest showtime by start minute, or null.
  SukoonShowtimeV39? get earliestShowtime {
    SukoonShowtimeV39? best;
    for (final SukoonShowtimeV39 s in showtimes) {
      if (best == null || s.startMinuteOfDay < best.startMinuteOfDay) {
        best = s;
      }
    }
    return best;
  }

  int genreDeclaredBookedSeats(SukoonFilmGenreV39 genre) => showtimes
      .where((SukoonShowtimeV39 s) => filmById(s.filmId)!.genre == genre)
      .fold<int>(0, (int s, SukoonShowtimeV39 e) => s + e.declaredBookedSeats);

  int genreShowtimeCount(SukoonFilmGenreV39 genre) => showtimes
      .where((SukoonShowtimeV39 s) => filmById(s.filmId)!.genre == genre)
      .length;

  /// Genre shares of declared booked seats in basis points,
  /// largest remainder, summing to exactly 10000 whenever any
  /// seat is declared booked. Order is
  /// [SukoonFilmGenreV39.values].
  List<int> get genreShareBasisPoints => sukoonBasisPointSharesV39(<int>[
    for (final SukoonFilmGenreV39 g in SukoonFilmGenreV39.values)
      genreDeclaredBookedSeats(g),
  ]);

  SukoonCinemaStateV39 copyWith({
    List<SukoonFilmV39>? films,
    List<SukoonShowtimeV39>? showtimes,
    List<SukoonSeatBookingV39>? bookings,
  }) => SukoonCinemaStateV39(
    films: films ?? this.films,
    showtimes: showtimes ?? this.showtimes,
    bookings: bookings ?? this.bookings,
  );

  List<String> get copyLines => <String>[
    'سينما: ${sukoonFormatIntArV39(filmCount)} أفلام و'
        '${sukoonFormatIntArV39(showtimeCount)} مواعيد عرض، '
        'ومتوسط التقييم المعلن '
        '${sukoonFormatRatingArV39(averageRatingPermille)} '
        'من مصادرها المكتوبة جنب كل فيلم',
    'المقاعد المحجوزة كما أعلنها المضيف '
        '${sukoonFormatIntArV39(declaredBookedSeats)} من '
        '${sukoonFormatIntArV39(totalSeats)} '
        '(${sukoonFormatPermilleArV39(occupancyPermille)})، '
        'والباقي على الأرقام المعلنة '
        '${sukoonFormatIntArV39(totalRemainingSeats)} مقعد',
    'حجوزات الدفتر ${sukoonFormatIntArV39(bookingCount)} '
        'بمجموع ${sukoonFormatIntArV39(mySeatCount)} مقاعد و'
        '${sukoonFormatPiastresArV39(bookingsTotalPiastres)} '
        'بالقرش المضبوط، وأرخص مقعد معلن '
        '${sukoonFormatPiastresArV39(cheapestSeatPiastres)}',
    'توزيع المقاعد المحجوزة المعلنة: دراما '
        '${sukoonFormatBasisPointsArV39(genreShareBasisPoints[0])}، '
        'كوميديا '
        '${sukoonFormatBasisPointsArV39(genreShareBasisPoints[1])}، '
        'خيال علمي '
        '${sukoonFormatBasisPointsArV39(genreShareBasisPoints[2])}، '
        'وثائقي '
        '${sukoonFormatBasisPointsArV39(genreShareBasisPoints[3])}، '
        'أخرى '
        '${sukoonFormatBasisPointsArV39(genreShareBasisPoints[4])}',
    sukoonCinemaHonestyArV39,
  ];

  SukoonSlopAuditInput get auditInput => sukoonKitAuditInputV39(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'films': _jsonList(films, (SukoonFilmV39 f) => f.toJson()),
    'showtimes': _jsonList(showtimes, (SukoonShowtimeV39 s) => s.toJson()),
    'bookings': _jsonList(bookings, (SukoonSeatBookingV39 b) => b.toJson()),
  };

  factory SukoonCinemaStateV39.fromJson(Map<String, Object?> json) =>
      SukoonCinemaStateV39(
        films: _fromJsonList(json['films'], SukoonFilmV39.fromJson),
        showtimes: _fromJsonList(json['showtimes'], SukoonShowtimeV39.fromJson),
        bookings: _fromJsonList(
          json['bookings'],
          SukoonSeatBookingV39.fromJson,
        ),
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonCinemaStateV39 &&
      _listEq(other.films, films) &&
      _listEq(other.showtimes, showtimes) &&
      _listEq(other.bookings, bookings);

  @override
  int get hashCode => Object.hash(
    Object.hashAll(films),
    Object.hashAll(showtimes),
    Object.hashAll(bookings),
  );
}

/// Deterministic sample: ٤ أفلام متوسط تقييمها المعلن ٨٫٥
/// من ١٠، ٦ مواعيد عرض بمقاعد معلنة محجوزة ٤٢٢ من ٥٨٠
/// (٧٢٧ بالألف)، و٣ حجوزات دفتر بمجموع ١٥٣٬٠٠٠ قرش.
/// Sample data, labelled as such wherever it is shown.
SukoonCinemaStateV39 sukoonCinemaSampleV39() => SukoonCinemaStateV39(
  films: const <SukoonFilmV39>[
    SukoonFilmV39(
      id: 'f1',
      titleAr: 'نهر المدينة',
      genre: SukoonFilmGenreV39.drama,
      runtimeMinutes: 118,
      ratingPermille: 860,
      ratingSourceAr: 'تقييم جمهور أعلنه المضيف',
    ),
    SukoonFilmV39(
      id: 'f2',
      titleAr: 'ضحكة الحارة',
      genre: SukoonFilmGenreV39.comedy,
      runtimeMinutes: 96,
      ratingPermille: 790,
      ratingSourceAr: 'تقييم جمهور أعلنه المضيف',
    ),
    SukoonFilmV39(
      id: 'f3',
      titleAr: 'مدار أخير',
      genre: SukoonFilmGenreV39.scienceFiction,
      runtimeMinutes: 132,
      ratingPermille: 910,
      ratingSourceAr: 'متوسط نقاد أعلنه المضيف',
    ),
    SukoonFilmV39(
      id: 'f4',
      titleAr: 'أرشيف الصور',
      genre: SukoonFilmGenreV39.documentary,
      runtimeMinutes: 84,
      ratingPermille: 840,
      ratingSourceAr: 'تقييم جمهور أعلنه المضيف',
    ),
  ],
  showtimes: const <SukoonShowtimeV39>[
    SukoonShowtimeV39(
      id: 's1',
      filmId: 'f1',
      hallAr: 'قاعة ١',
      startMinuteOfDay: 1170,
      seatPricePiastres: 15000,
      totalSeats: 120,
      declaredBookedSeats: 84,
      format: SukoonShowFormatV39.standard,
    ),
    SukoonShowtimeV39(
      id: 's2',
      filmId: 'f1',
      hallAr: 'قاعة ١',
      startMinuteOfDay: 1320,
      seatPricePiastres: 18000,
      totalSeats: 120,
      declaredBookedSeats: 102,
      format: SukoonShowFormatV39.standard,
    ),
    SukoonShowtimeV39(
      id: 's3',
      filmId: 'f2',
      hallAr: 'قاعة ٢',
      startMinuteOfDay: 1035,
      seatPricePiastres: 12000,
      totalSeats: 100,
      declaredBookedSeats: 55,
      format: SukoonShowFormatV39.standard,
    ),
    SukoonShowtimeV39(
      id: 's4',
      filmId: 'f3',
      hallAr: 'قاعة الشاشة الكبيرة',
      startMinuteOfDay: 1245,
      seatPricePiastres: 25000,
      totalSeats: 80,
      declaredBookedSeats: 72,
      format: SukoonShowFormatV39.largeScreen,
    ),
    SukoonShowtimeV39(
      id: 's5',
      filmId: 'f4',
      hallAr: 'قاعة ٣',
      startMinuteOfDay: 960,
      seatPricePiastres: 10000,
      totalSeats: 60,
      declaredBookedSeats: 21,
      format: SukoonShowFormatV39.standard,
    ),
    SukoonShowtimeV39(
      id: 's6',
      filmId: 'f2',
      hallAr: 'قاعة ٢',
      startMinuteOfDay: 1290,
      seatPricePiastres: 15000,
      totalSeats: 100,
      declaredBookedSeats: 88,
      format: SukoonShowFormatV39.threeDimensional,
    ),
  ],
  bookings: const <SukoonSeatBookingV39>[
    SukoonSeatBookingV39(id: 'b1', showtimeId: 's1', seats: 2),
    SukoonSeatBookingV39(id: 'b2', showtimeId: 's4', seats: 3),
    SukoonSeatBookingV39(id: 'b3', showtimeId: 's3', seats: 4),
  ],
);

/// Owns the cinema mutations. Refusals are named
/// [SukoonCinemaResultV39] values, never silent no-ops.
class SukoonCinemaControllerV39 extends ChangeNotifier {
  SukoonCinemaControllerV39([SukoonCinemaStateV39? initial])
    : _state = initial ?? sukoonCinemaSampleV39();

  SukoonCinemaStateV39 _state;
  SukoonCinemaStateV39 get state => _state;

  void _replace(SukoonCinemaStateV39 next) {
    _state = next;
    notifyListeners();
  }

  SukoonCinemaResultV39 addFilm(SukoonFilmV39 film) {
    if (_state.filmById(film.id) != null) {
      return SukoonCinemaResultV39.refusedDuplicateId;
    }
    if (film.runtimeMinutes <= 0 ||
        film.ratingPermille < 0 ||
        film.ratingPermille > 1000 ||
        film.ratingSourceAr.trim().isEmpty) {
      return SukoonCinemaResultV39.refusedInvalidFilm;
    }
    _replace(_state.copyWith(films: <SukoonFilmV39>[..._state.films, film]));
    return SukoonCinemaResultV39.filmAdded;
  }

  SukoonCinemaResultV39 addShowtime(SukoonShowtimeV39 showtime) {
    if (_state.showtimeById(showtime.id) != null) {
      return SukoonCinemaResultV39.refusedDuplicateId;
    }
    if (_state.filmById(showtime.filmId) == null) {
      return SukoonCinemaResultV39.refusedUnknownFilm;
    }
    if (showtime.startMinuteOfDay < 0 ||
        showtime.startMinuteOfDay > 1439 ||
        showtime.seatPricePiastres <= 0 ||
        showtime.totalSeats <= 0 ||
        showtime.declaredBookedSeats < 0 ||
        showtime.declaredBookedSeats > showtime.totalSeats) {
      return SukoonCinemaResultV39.refusedInvalidShowtime;
    }
    _replace(
      _state.copyWith(
        showtimes: <SukoonShowtimeV39>[..._state.showtimes, showtime],
      ),
    );
    return SukoonCinemaResultV39.showtimeAdded;
  }

  SukoonCinemaResultV39 bookSeats(SukoonSeatBookingV39 booking) {
    if (_state.bookingById(booking.id) != null) {
      return SukoonCinemaResultV39.refusedDuplicateId;
    }
    if (_state.showtimeById(booking.showtimeId) == null) {
      return SukoonCinemaResultV39.refusedUnknownShowtime;
    }
    if (booking.seats <= 0) return SukoonCinemaResultV39.refusedInvalidSeats;
    if (booking.seats > _state.remainingSeatsFor(booking.showtimeId)) {
      return SukoonCinemaResultV39.refusedNotEnoughSeats;
    }
    _replace(
      _state.copyWith(
        bookings: <SukoonSeatBookingV39>[..._state.bookings, booking],
      ),
    );
    return SukoonCinemaResultV39.seatsBooked;
  }

  SukoonCinemaResultV39 cancelBooking(String bookingId) {
    if (_state.bookingById(bookingId) == null) {
      return SukoonCinemaResultV39.refusedUnknownBooking;
    }
    _replace(
      _state.copyWith(
        bookings: <SukoonSeatBookingV39>[
          for (final SukoonSeatBookingV39 b in _state.bookings)
            if (b.id != bookingId) b,
        ],
      ),
    );
    return SukoonCinemaResultV39.bookingCancelled;
  }

  /// Records a fresh host-declared booked count. Refused if
  /// it would strand this ledger's own bookings beyond the
  /// declared remaining seats.
  SukoonCinemaResultV39 updateDeclaredBookedSeats(
    String showtimeId,
    int declaredBookedSeats,
  ) {
    final SukoonShowtimeV39? showtime = _state.showtimeById(showtimeId);
    if (showtime == null) return SukoonCinemaResultV39.refusedUnknownShowtime;
    if (declaredBookedSeats < 0 ||
        declaredBookedSeats > showtime.totalSeats ||
        _state.mySeatsFor(showtimeId) >
            showtime.totalSeats - declaredBookedSeats) {
      return SukoonCinemaResultV39.refusedInvalidShowtime;
    }
    _replace(
      _state.copyWith(
        showtimes: <SukoonShowtimeV39>[
          for (final SukoonShowtimeV39 s in _state.showtimes)
            if (s.id == showtimeId)
              s.copyWith(declaredBookedSeats: declaredBookedSeats)
            else
              s,
        ],
      ),
    );
    return SukoonCinemaResultV39.declaredBookedUpdated;
  }

  void reset(SukoonCinemaStateV39 next) => _replace(next);
}

// ---------------------------------------------------------------------------
// Books — reading progress permille, shelf, lending due dates
// ---------------------------------------------------------------------------

/// The honesty note, shown wherever progress or due dates
/// appear: these are pages and dates recorded in this
/// ledger, not a library notice and not a reading verdict.
const String sukoonBooksHonestyArV39 =
    'تنبيه صريح: تقدم القراءة ومواعيد استحقاق الإعارة دي '
    'صفحات وتواريخ مسجلة في الدفتر ده بس، مش إشعار مكتبة '
    'ومش حكم على فهم أو سرعة قراءة. أي غرامة أو تجديد أو '
    'حجز عند مكتبة حقيقية مسؤولية نظامها وقواعدها المعلنة.';

/// Days before the due date at which a loan counts as due
/// soon (the due day itself included, overdue excluded).
const int sukoonBooksDueSoonDaysV39 = 3;

/// What shelf a book lives on. Shelves describe the record;
/// shares are computed from the pages, never typed.
enum SukoonBookGenreV39 { fiction, history, science, poetry, children, other }

extension SukoonBookGenreV39X on SukoonBookGenreV39 {
  String get labelAr => switch (this) {
    SukoonBookGenreV39.fiction => 'روايات',
    SukoonBookGenreV39.history => 'تاريخ',
    SukoonBookGenreV39.science => 'علوم',
    SukoonBookGenreV39.poetry => 'شعر',
    SukoonBookGenreV39.children => 'أطفال',
    SukoonBookGenreV39.other => 'أخرى',
  };
}

/// One book on the shelf: total pages and recorded read
/// pages. Progress permille is derived, never typed.
@immutable
class SukoonBookV39 {
  const SukoonBookV39({
    required this.id,
    required this.titleAr,
    required this.authorAr,
    required this.genre,
    required this.shelfAr,
    required this.totalPages,
    required this.readPages,
  });

  final String id;
  final String titleAr;
  final String authorAr;
  final SukoonBookGenreV39 genre;

  /// Where it physically sits, in words («رف الروايات»).
  final String shelfAr;
  final int totalPages;

  /// ٠ ≤ readPages ≤ totalPages, enforced by the state.
  final int readPages;

  int get progressPermille => sukoonPermilleV39(readPages, totalPages);
  int get remainingPages => totalPages - readPages;
  bool get finished => readPages >= totalPages;
  bool get started => readPages > 0;
  String get progressLabelAr =>
      '${sukoonFormatIntArV39(readPages)} من '
      '${sukoonFormatIntArV39(totalPages)} صفحة '
      '(${sukoonFormatPermilleArV39(progressPermille)})';

  SukoonBookV39 copyWith({int? readPages, String? shelfAr}) => SukoonBookV39(
    id: id,
    titleAr: titleAr,
    authorAr: authorAr,
    genre: genre,
    shelfAr: shelfAr ?? this.shelfAr,
    totalPages: totalPages,
    readPages: readPages ?? this.readPages,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'titleAr': titleAr,
    'authorAr': authorAr,
    'genre': genre.name,
    'shelfAr': shelfAr,
    'totalPages': totalPages,
    'readPages': readPages,
  };

  factory SukoonBookV39.fromJson(Map<String, Object?> json) => SukoonBookV39(
    id: json['id']! as String,
    titleAr: json['titleAr']! as String,
    authorAr: json['authorAr']! as String,
    genre: SukoonBookGenreV39.values.byName(json['genre']! as String),
    shelfAr: json['shelfAr']! as String,
    totalPages: (json['totalPages']! as num).toInt(),
    readPages: (json['readPages']! as num).toInt(),
  );

  @override
  bool operator ==(Object other) =>
      other is SukoonBookV39 &&
      other.id == id &&
      other.titleAr == titleAr &&
      other.authorAr == authorAr &&
      other.genre == genre &&
      other.shelfAr == shelfAr &&
      other.totalPages == totalPages &&
      other.readPages == readPages;

  @override
  int get hashCode =>
      Object.hash(id, titleAr, authorAr, genre, shelfAr, totalPages, readPages);
}

/// One lending record: who has the book, since how many
/// whole days, and the due offset in whole days from today
/// (negative is overdue). A returned loan stays in the
/// record and stops counting as active.
@immutable
class SukoonBookLoanV39 {
  const SukoonBookLoanV39({
    required this.id,
    required this.bookId,
    required this.borrowerAr,
    required this.lentDaysAgo,
    required this.dueInDays,
    required this.returned,
  });

  final String id;
  final String bookId;
  final String borrowerAr;
  final int lentDaysAgo;

  /// Whole days until due; negative means overdue by that
  /// many days. Stated exactly, never rounded to «قريب».
  final int dueInDays;
  final bool returned;

  bool get active => !returned;
  bool get overdue => active && dueInDays < 0;
  bool get dueSoon =>
      active && dueInDays >= 0 && dueInDays <= sukoonBooksDueSoonDaysV39;
  String get dueLabelAr =>
      returned ? 'رجع واتسجل في الدفتر' : sukoonFormatDueDaysArV39(dueInDays);

  SukoonBookLoanV39 copyWith({bool? returned, int? dueInDays}) =>
      SukoonBookLoanV39(
        id: id,
        bookId: bookId,
        borrowerAr: borrowerAr,
        lentDaysAgo: lentDaysAgo,
        dueInDays: dueInDays ?? this.dueInDays,
        returned: returned ?? this.returned,
      );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'bookId': bookId,
    'borrowerAr': borrowerAr,
    'lentDaysAgo': lentDaysAgo,
    'dueInDays': dueInDays,
    'returned': returned,
  };

  factory SukoonBookLoanV39.fromJson(Map<String, Object?> json) =>
      SukoonBookLoanV39(
        id: json['id']! as String,
        bookId: json['bookId']! as String,
        borrowerAr: json['borrowerAr']! as String,
        lentDaysAgo: (json['lentDaysAgo']! as num).toInt(),
        dueInDays: (json['dueInDays']! as num).toInt(),
        returned: json['returned'] == true,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonBookLoanV39 &&
      other.id == id &&
      other.bookId == bookId &&
      other.borrowerAr == borrowerAr &&
      other.lentDaysAgo == lentDaysAgo &&
      other.dueInDays == dueInDays &&
      other.returned == returned;

  @override
  int get hashCode =>
      Object.hash(id, bookId, borrowerAr, lentDaysAgo, dueInDays, returned);
}

/// Named outcomes of books mutations.
enum SukoonBooksResultV39 {
  bookAdded,
  pagesAdvanced,
  bookLent,
  bookReturned,
  goalChanged,
  todayPagesRecorded,
  refusedDuplicateId,
  refusedUnknownBook,
  refusedUnknownLoan,
  refusedInvalidBook,
  refusedInvalidPages,
  refusedAlreadyFinished,
  refusedAlreadyLent,
  refusedAlreadyReturned,
  refusedInvalidGoal,
}

extension SukoonBooksResultV39X on SukoonBooksResultV39 {
  String get labelAr => switch (this) {
    SukoonBooksResultV39.bookAdded => 'انضاف الكتاب على الرف بصفحاته',
    SukoonBooksResultV39.pagesAdvanced => 'اتقدمت القراءة بالصفحات المسجلة',
    SukoonBooksResultV39.bookLent => 'اتسجلت الإعارة بموعد استحقاقها',
    SukoonBooksResultV39.bookReturned => 'اتسجل رجوع الكتاب وقفلت الإعارة',
    SukoonBooksResultV39.goalChanged => 'اتغير هدف صفحات اليوم المعلن',
    SukoonBooksResultV39.todayPagesRecorded => 'اتسجلت صفحات النهارده',
    SukoonBooksResultV39.refusedDuplicateId =>
      'مرفوض: فيه سجل بنفس المعرف أصلًا',
    SukoonBooksResultV39.refusedUnknownBook => 'مرفوض: الكتاب ده مش على الرف',
    SukoonBooksResultV39.refusedUnknownLoan => 'مرفوض: الإعارة دي مش في الدفتر',
    SukoonBooksResultV39.refusedInvalidBook =>
      'مرفوض: الصفحات المقروءة لازم بين صفر وكلي الكتاب',
    SukoonBooksResultV39.refusedInvalidPages =>
      'مرفوض: التقدم لازم صفحات موجبة وجوه الباقي من الكتاب',
    SukoonBooksResultV39.refusedAlreadyFinished =>
      'مرفوض: الكتاب ده مخلص أصلًا وتقدمه كامل',
    SukoonBooksResultV39.refusedAlreadyLent =>
      'مرفوض: الكتاب ده معار أصلًا ولسه ما رجعش',
    SukoonBooksResultV39.refusedAlreadyReturned =>
      'مرفوض: الإعارة دي مقفولة والكتاب رجع أصلًا',
    SukoonBooksResultV39.refusedInvalidGoal =>
      'مرفوض: الهدف وصفحات اليوم لازم أعداد صحيحة موجبة',
  };

  bool get isRefusal => name.startsWith('refused');
}

/// The books ledger: shelf, loans, and a daily page goal.
/// Every figure — progress permille, finished permille,
/// genre page shares in basis points summing to exactly
/// 10000, overdue and due-soon counts, goal permille — is
/// derived from the record.
@immutable
class SukoonBooksStateV39 {
  SukoonBooksStateV39({
    List<SukoonBookV39> books = const <SukoonBookV39>[],
    List<SukoonBookLoanV39> loans = const <SukoonBookLoanV39>[],
    this.dailyGoalPages = 30,
    this.todayPages = 0,
  }) : books = List<SukoonBookV39>.unmodifiable(books),
       loans = List<SukoonBookLoanV39>.unmodifiable(loans) {
    if (dailyGoalPages <= 0) {
      throw ArgumentError('daily goal must be positive');
    }
    if (todayPages < 0) throw ArgumentError('today pages negative');
    final Set<String> bookIds = <String>{};
    for (final SukoonBookV39 b in books) {
      if (!bookIds.add(b.id)) throw ArgumentError('duplicate book ${b.id}');
      if (b.totalPages <= 0 || b.readPages < 0 || b.readPages > b.totalPages) {
        throw ArgumentError('book ${b.id}: read pages outside total');
      }
    }
    final Set<String> loanIds = <String>{};
    final Set<String> activelyLent = <String>{};
    for (final SukoonBookLoanV39 l in loans) {
      if (!loanIds.add(l.id)) throw ArgumentError('duplicate loan ${l.id}');
      if (!bookIds.contains(l.bookId)) {
        throw ArgumentError('loan ${l.id}: unknown book ${l.bookId}');
      }
      if (l.lentDaysAgo < 0) {
        throw ArgumentError('loan ${l.id}: negative lent day');
      }
      if (l.active && !activelyLent.add(l.bookId)) {
        throw ArgumentError('book ${l.bookId}: lent twice at once');
      }
    }
  }

  /// Declared sample data (see [sukoonBooksSampleV39]).
  factory SukoonBooksStateV39.sample() => sukoonBooksSampleV39();

  /// Alias matching the v37 `demo()` naming.
  factory SukoonBooksStateV39.demo() => sukoonBooksSampleV39();

  final List<SukoonBookV39> books;
  final List<SukoonBookLoanV39> loans;

  /// Declared daily page goal and today's recorded pages.
  final int dailyGoalPages;
  final int todayPages;

  String get honestyNoteAr => sukoonBooksHonestyArV39;
  int get bookCount => books.length;
  int get loanCount => loans.length;

  SukoonBookV39? bookById(String id) {
    for (final SukoonBookV39 b in books) {
      if (b.id == id) return b;
    }
    return null;
  }

  SukoonBookLoanV39? loanById(String id) {
    for (final SukoonBookLoanV39 l in loans) {
      if (l.id == id) return l;
    }
    return null;
  }

  /// The active loan holding [bookId], or null on the shelf.
  SukoonBookLoanV39? activeLoanFor(String bookId) {
    for (final SukoonBookLoanV39 l in loans) {
      if (l.bookId == bookId && l.active) return l;
    }
    return null;
  }

  int get totalPages =>
      books.fold<int>(0, (int s, SukoonBookV39 b) => s + b.totalPages);
  int get readPages =>
      books.fold<int>(0, (int s, SukoonBookV39 b) => s + b.readPages);
  int get remainingPages => totalPages - readPages;

  /// Shelf-wide reading progress, exact permille.
  int get progressPermille => sukoonPermilleV39(readPages, totalPages);

  int get finishedCount => books.where((SukoonBookV39 b) => b.finished).length;
  int get finishedPermille => sukoonPermilleV39(finishedCount, bookCount);
  int get readingCount =>
      books.where((SukoonBookV39 b) => b.started && !b.finished).length;
  int get unstartedCount => books.where((SukoonBookV39 b) => !b.started).length;

  int get activeLoanCount =>
      loans.where((SukoonBookLoanV39 l) => l.active).length;
  int get overdueLoanCount =>
      loans.where((SukoonBookLoanV39 l) => l.overdue).length;
  int get dueSoonLoanCount =>
      loans.where((SukoonBookLoanV39 l) => l.dueSoon).length;
  int get returnedLoanCount =>
      loans.where((SukoonBookLoanV39 l) => l.returned).length;

  /// The most overdue active loan (smallest due offset),
  /// or null when nothing is overdue.
  SukoonBookLoanV39? get mostOverdueLoan {
    SukoonBookLoanV39? worst;
    for (final SukoonBookLoanV39 l in loans) {
      if (l.overdue && (worst == null || l.dueInDays < worst.dueInDays)) {
        worst = l;
      }
    }
    return worst;
  }

  /// Today's recorded pages against the declared goal,
  /// exact permille (may pass 1000 when the goal is beaten;
  /// the figure stays honest instead of capping).
  int get goalPermille => sukoonPermilleV39(todayPages, dailyGoalPages);
  int get pagesToGoal => math.max(0, dailyGoalPages - todayPages);

  int genreTotalPages(SukoonBookGenreV39 genre) => books
      .where((SukoonBookV39 b) => b.genre == genre)
      .fold<int>(0, (int s, SukoonBookV39 b) => s + b.totalPages);

  int genreBookCount(SukoonBookGenreV39 genre) =>
      books.where((SukoonBookV39 b) => b.genre == genre).length;

  /// Genre page shares in basis points, largest remainder,
  /// summing to exactly 10000 whenever the shelf has pages.
  /// Order is [SukoonBookGenreV39.values].
  List<int> get genreShareBasisPoints => sukoonBasisPointSharesV39(<int>[
    for (final SukoonBookGenreV39 g in SukoonBookGenreV39.values)
      genreTotalPages(g),
  ]);

  SukoonBooksStateV39 copyWith({
    List<SukoonBookV39>? books,
    List<SukoonBookLoanV39>? loans,
    int? dailyGoalPages,
    int? todayPages,
  }) => SukoonBooksStateV39(
    books: books ?? this.books,
    loans: loans ?? this.loans,
    dailyGoalPages: dailyGoalPages ?? this.dailyGoalPages,
    todayPages: todayPages ?? this.todayPages,
  );

  List<String> get copyLines => <String>[
    'كتب: ${sukoonFormatIntArV39(bookCount)} كتب على الرف، '
        'اتقرا ${sukoonFormatIntArV39(readPages)} من '
        '${sukoonFormatIntArV39(totalPages)} صفحة '
        '(${sukoonFormatPermilleArV39(progressPermille)})، '
        'وفاضل ${sukoonFormatIntArV39(remainingPages)} صفحة',
    'المخلص ${sukoonFormatIntArV39(finishedCount)} من '
        '${sukoonFormatIntArV39(bookCount)} كتب '
        '(${sukoonFormatPermilleArV39(finishedPermille)})، '
        'واللي في القراءة ${sukoonFormatIntArV39(readingCount)} '
        'واللي لسه ما بدأش ${sukoonFormatIntArV39(unstartedCount)}',
    'هدف النهارده ${sukoonFormatIntArV39(todayPages)} من '
        '${sukoonFormatIntArV39(dailyGoalPages)} صفحة '
        '(${sukoonFormatPermilleArV39(goalPermille)})، '
        'وفاضل ${sukoonFormatIntArV39(pagesToGoal)} صفحة على الهدف',
    'الإعارة النشطة ${sukoonFormatIntArV39(activeLoanCount)}، '
        'منها متأخر ${sukoonFormatIntArV39(overdueLoanCount)} '
        'وقرب استحقاقها ${sukoonFormatIntArV39(dueSoonLoanCount)}، '
        'واللي رجع ${sukoonFormatIntArV39(returnedLoanCount)}',
    'توزيع صفحات الرف: روايات '
        '${sukoonFormatBasisPointsArV39(genreShareBasisPoints[0])}، '
        'تاريخ '
        '${sukoonFormatBasisPointsArV39(genreShareBasisPoints[1])}، '
        'علوم '
        '${sukoonFormatBasisPointsArV39(genreShareBasisPoints[2])}، '
        'شعر '
        '${sukoonFormatBasisPointsArV39(genreShareBasisPoints[3])}، '
        'أطفال '
        '${sukoonFormatBasisPointsArV39(genreShareBasisPoints[4])}، '
        'أخرى '
        '${sukoonFormatBasisPointsArV39(genreShareBasisPoints[5])}',
    sukoonBooksHonestyArV39,
  ];

  SukoonSlopAuditInput get auditInput => sukoonKitAuditInputV39(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'books': _jsonList(books, (SukoonBookV39 b) => b.toJson()),
    'loans': _jsonList(loans, (SukoonBookLoanV39 l) => l.toJson()),
    'dailyGoalPages': dailyGoalPages,
    'todayPages': todayPages,
  };

  factory SukoonBooksStateV39.fromJson(Map<String, Object?> json) =>
      SukoonBooksStateV39(
        books: _fromJsonList(json['books'], SukoonBookV39.fromJson),
        loans: _fromJsonList(json['loans'], SukoonBookLoanV39.fromJson),
        dailyGoalPages: (json['dailyGoalPages']! as num).toInt(),
        todayPages: (json['todayPages']! as num).toInt(),
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonBooksStateV39 &&
      _listEq(other.books, books) &&
      _listEq(other.loans, loans) &&
      other.dailyGoalPages == dailyGoalPages &&
      other.todayPages == todayPages;

  @override
  int get hashCode => Object.hash(
    Object.hashAll(books),
    Object.hashAll(loans),
    dailyGoalPages,
    todayPages,
  );
}

/// Deterministic sample: ٦ كتب بمجموع ١٬٤٥٠ صفحة اتقرا
/// منها ٩٤٤ (٦٥١ بالألف)، كتابان مخلصين، إعارتان نشطتان
/// واحدة متأخرة يومين وواحدة قرب استحقاقها، وهدف اليوم
/// ٢٤ من ٣٠ صفحة (٨٠٠ بالألف). Sample data, labelled as
/// such wherever it is shown.
SukoonBooksStateV39 sukoonBooksSampleV39() => SukoonBooksStateV39(
  books: const <SukoonBookV39>[
    SukoonBookV39(
      id: 'k1',
      titleAr: 'رواية النيل',
      authorAr: 'ليلى حسن',
      genre: SukoonBookGenreV39.fiction,
      shelfAr: 'رف الروايات',
      totalPages: 320,
      readPages: 208,
    ),
    SukoonBookV39(
      id: 'k2',
      titleAr: 'تاريخ المدن',
      authorAr: 'عمر فاروق',
      genre: SukoonBookGenreV39.history,
      shelfAr: 'رف التاريخ',
      totalPages: 450,
      readPages: 450,
    ),
    SukoonBookV39(
      id: 'k3',
      titleAr: 'فيزياء هادية',
      authorAr: 'سارة نبيل',
      genre: SukoonBookGenreV39.science,
      shelfAr: 'رف العلوم',
      totalPages: 280,
      readPages: 70,
    ),
    SukoonBookV39(
      id: 'k4',
      titleAr: 'ديوان الميناء',
      authorAr: 'يوسف رامي',
      genre: SukoonBookGenreV39.poetry,
      shelfAr: 'رف الشعر',
      totalPages: 120,
      readPages: 96,
    ),
    SukoonBookV39(
      id: 'k5',
      titleAr: 'حكايات قبل النوم',
      authorAr: 'منى سامي',
      genre: SukoonBookGenreV39.children,
      shelfAr: 'رف الأطفال',
      totalPages: 80,
      readPages: 80,
    ),
    SukoonBookV39(
      id: 'k6',
      titleAr: 'خرائط قديمة',
      authorAr: 'كريم عادل',
      genre: SukoonBookGenreV39.history,
      shelfAr: 'رف التاريخ',
      totalPages: 200,
      readPages: 40,
    ),
  ],
  loans: const <SukoonBookLoanV39>[
    SukoonBookLoanV39(
      id: 'l1',
      bookId: 'k6',
      borrowerAr: 'سارة',
      lentDaysAgo: 12,
      dueInDays: -2,
      returned: false,
    ),
    SukoonBookLoanV39(
      id: 'l2',
      bookId: 'k4',
      borrowerAr: 'عمر',
      lentDaysAgo: 5,
      dueInDays: 3,
      returned: false,
    ),
    SukoonBookLoanV39(
      id: 'l3',
      bookId: 'k5',
      borrowerAr: 'منى',
      lentDaysAgo: 20,
      dueInDays: -6,
      returned: true,
    ),
  ],
  dailyGoalPages: 30,
  todayPages: 24,
);

/// Owns the books mutations. Refusals are named
/// [SukoonBooksResultV39] values, never silent no-ops.
class SukoonBooksControllerV39 extends ChangeNotifier {
  SukoonBooksControllerV39([SukoonBooksStateV39? initial])
    : _state = initial ?? sukoonBooksSampleV39();

  SukoonBooksStateV39 _state;
  SukoonBooksStateV39 get state => _state;

  void _replace(SukoonBooksStateV39 next) {
    _state = next;
    notifyListeners();
  }

  SukoonBooksResultV39 addBook(SukoonBookV39 book) {
    if (_state.bookById(book.id) != null) {
      return SukoonBooksResultV39.refusedDuplicateId;
    }
    if (book.totalPages <= 0 ||
        book.readPages < 0 ||
        book.readPages > book.totalPages) {
      return SukoonBooksResultV39.refusedInvalidBook;
    }
    _replace(_state.copyWith(books: <SukoonBookV39>[..._state.books, book]));
    return SukoonBooksResultV39.bookAdded;
  }

  SukoonBooksResultV39 advancePages(String bookId, int pages) {
    final SukoonBookV39? book = _state.bookById(bookId);
    if (book == null) return SukoonBooksResultV39.refusedUnknownBook;
    if (pages <= 0) return SukoonBooksResultV39.refusedInvalidPages;
    if (book.finished) return SukoonBooksResultV39.refusedAlreadyFinished;
    if (pages > book.remainingPages) {
      return SukoonBooksResultV39.refusedInvalidPages;
    }
    _replace(
      _state.copyWith(
        books: <SukoonBookV39>[
          for (final SukoonBookV39 b in _state.books)
            if (b.id == bookId)
              b.copyWith(readPages: b.readPages + pages)
            else
              b,
        ],
      ),
    );
    return SukoonBooksResultV39.pagesAdvanced;
  }

  SukoonBooksResultV39 lendBook(SukoonBookLoanV39 loan) {
    if (_state.loanById(loan.id) != null) {
      return SukoonBooksResultV39.refusedDuplicateId;
    }
    if (_state.bookById(loan.bookId) == null) {
      return SukoonBooksResultV39.refusedUnknownBook;
    }
    if (loan.returned || loan.lentDaysAgo < 0) {
      return SukoonBooksResultV39.refusedInvalidBook;
    }
    if (_state.activeLoanFor(loan.bookId) != null) {
      return SukoonBooksResultV39.refusedAlreadyLent;
    }
    _replace(
      _state.copyWith(loans: <SukoonBookLoanV39>[..._state.loans, loan]),
    );
    return SukoonBooksResultV39.bookLent;
  }

  SukoonBooksResultV39 returnBook(String loanId) {
    final SukoonBookLoanV39? loan = _state.loanById(loanId);
    if (loan == null) return SukoonBooksResultV39.refusedUnknownLoan;
    if (loan.returned) return SukoonBooksResultV39.refusedAlreadyReturned;
    _replace(
      _state.copyWith(
        loans: <SukoonBookLoanV39>[
          for (final SukoonBookLoanV39 l in _state.loans)
            if (l.id == loanId) l.copyWith(returned: true) else l,
        ],
      ),
    );
    return SukoonBooksResultV39.bookReturned;
  }

  SukoonBooksResultV39 setDailyGoalPages(int goalPages) {
    if (goalPages <= 0) return SukoonBooksResultV39.refusedInvalidGoal;
    _replace(_state.copyWith(dailyGoalPages: goalPages));
    return SukoonBooksResultV39.goalChanged;
  }

  SukoonBooksResultV39 recordTodayPages(int pages) {
    if (pages <= 0) return SukoonBooksResultV39.refusedInvalidGoal;
    _replace(_state.copyWith(todayPages: _state.todayPages + pages));
    return SukoonBooksResultV39.todayPagesRecorded;
  }

  void reset(SukoonBooksStateV39 next) => _replace(next);
}

// ---------------------------------------------------------------------------
// Museums — timed-entry tickets, exhibits visited permille
// ---------------------------------------------------------------------------

/// The honesty note, shown wherever tickets or entry times
/// appear: these are host-declared figures recorded in this
/// ledger, not a confirmed ticket or a guaranteed entry.
const String sukoonMuseumsHonestyArV39 =
    'تنبيه صريح: مواعيد الدخول وأسعار التذاكر دي كما '
    'أعلنها المضيف وقت التسجيل، والدفتر ده مش تذكرة مؤكدة '
    'ومش ضمان دخول ومش بيحجز ومش بيدفع. التأكيد والدخول '
    'مسؤولية المتحف أو خدمة الحجز وقواعدها المعلنة، '
    'والمعروضات اللي اتزارت مسجلة هنا بس.';

/// What kind of exhibit a record is. Categories describe
/// the record; shares are computed from exhibit counts.
enum SukoonExhibitCategoryV39 {
  maps,
  crafts,
  photos,
  maritime,
  documents,
  other,
}

extension SukoonExhibitCategoryV39X on SukoonExhibitCategoryV39 {
  String get labelAr => switch (this) {
    SukoonExhibitCategoryV39.maps => 'خرائط',
    SukoonExhibitCategoryV39.crafts => 'حرف',
    SukoonExhibitCategoryV39.photos => 'صور',
    SukoonExhibitCategoryV39.maritime => 'بحرية',
    SukoonExhibitCategoryV39.documents => 'وثائق',
    SukoonExhibitCategoryV39.other => 'أخرى',
  };
}

/// Where a timed-entry ticket stands in the record.
enum SukoonMuseumTicketStatusV39 { booked, used, cancelled }

extension SukoonMuseumTicketStatusV39X on SukoonMuseumTicketStatusV39 {
  String get labelAr => switch (this) {
    SukoonMuseumTicketStatusV39.booked => 'مسجلة للدخول',
    SukoonMuseumTicketStatusV39.used => 'اتستخدمت',
    SukoonMuseumTicketStatusV39.cancelled => 'ملغية',
  };
}

/// One museum: a name and a city, nothing more claimed.
@immutable
class SukoonMuseumV39 {
  const SukoonMuseumV39({
    required this.id,
    required this.nameAr,
    required this.cityAr,
  });

  final String id;
  final String nameAr;
  final String cityAr;

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'nameAr': nameAr,
    'cityAr': cityAr,
  };

  factory SukoonMuseumV39.fromJson(Map<String, Object?> json) =>
      SukoonMuseumV39(
        id: json['id']! as String,
        nameAr: json['nameAr']! as String,
        cityAr: json['cityAr']! as String,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonMuseumV39 &&
      other.id == id &&
      other.nameAr == nameAr &&
      other.cityAr == cityAr;

  @override
  int get hashCode => Object.hash(id, nameAr, cityAr);
}

/// One exhibit in a hall, with a suggested whole minutes and
/// whether it was visited. Visited permille is derived.
@immutable
class SukoonExhibitV39 {
  const SukoonExhibitV39({
    required this.id,
    required this.museumId,
    required this.titleAr,
    required this.hallAr,
    required this.category,
    required this.suggestedMinutes,
    required this.visited,
  });

  final String id;
  final String museumId;
  final String titleAr;
  final String hallAr;
  final SukoonExhibitCategoryV39 category;
  final int suggestedMinutes;
  final bool visited;

  SukoonExhibitV39 copyWith({bool? visited}) => SukoonExhibitV39(
    id: id,
    museumId: museumId,
    titleAr: titleAr,
    hallAr: hallAr,
    category: category,
    suggestedMinutes: suggestedMinutes,
    visited: visited ?? this.visited,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'museumId': museumId,
    'titleAr': titleAr,
    'hallAr': hallAr,
    'category': category.name,
    'suggestedMinutes': suggestedMinutes,
    'visited': visited,
  };

  factory SukoonExhibitV39.fromJson(Map<String, Object?> json) =>
      SukoonExhibitV39(
        id: json['id']! as String,
        museumId: json['museumId']! as String,
        titleAr: json['titleAr']! as String,
        hallAr: json['hallAr']! as String,
        category: SukoonExhibitCategoryV39.values.byName(
          json['category']! as String,
        ),
        suggestedMinutes: (json['suggestedMinutes']! as num).toInt(),
        visited: json['visited'] == true,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonExhibitV39 &&
      other.id == id &&
      other.museumId == museumId &&
      other.titleAr == titleAr &&
      other.hallAr == hallAr &&
      other.category == category &&
      other.suggestedMinutes == suggestedMinutes &&
      other.visited == visited;

  @override
  int get hashCode => Object.hash(
    id,
    museumId,
    titleAr,
    hallAr,
    category,
    suggestedMinutes,
    visited,
  );
}

/// One timed-entry ticket recorded in this ledger: a day
/// offset, an entry minute of day, visitors, and a price
/// per visitor in whole piastres. The total is derived by
/// the state as visitors × price — never typed.
@immutable
class SukoonMuseumTicketV39 {
  const SukoonMuseumTicketV39({
    required this.id,
    required this.museumId,
    required this.inDays,
    required this.entryMinuteOfDay,
    required this.visitors,
    required this.pricePerVisitorPiastres,
    required this.status,
  });

  final String id;
  final String museumId;

  /// Whole days from today; ٠ is today, negative is past.
  final int inDays;

  /// Timed entry, ٠..١٤٣٩ minute of day.
  final int entryMinuteOfDay;
  final int visitors;

  /// Whole piastres per visitor; never a float.
  final int pricePerVisitorPiastres;
  final SukoonMuseumTicketStatusV39 status;

  int get totalPiastres => visitors * pricePerVisitorPiastres;
  bool get isBooked => status == SukoonMuseumTicketStatusV39.booked;
  String get entryLabelAr => sukoonFormatMinuteOfDayArV39(entryMinuteOfDay);
  String get dayLabelAr => switch (inDays) {
    0 => 'النهارده',
    1 => 'بكره',
    -1 => 'امبارح',
    _ when inDays > 0 => 'بعد ${sukoonFormatIntArV39(inDays)} أيام',
    _ => 'من ${sukoonFormatIntArV39(-inDays)} أيام',
  };

  SukoonMuseumTicketV39 copyWith({SukoonMuseumTicketStatusV39? status}) =>
      SukoonMuseumTicketV39(
        id: id,
        museumId: museumId,
        inDays: inDays,
        entryMinuteOfDay: entryMinuteOfDay,
        visitors: visitors,
        pricePerVisitorPiastres: pricePerVisitorPiastres,
        status: status ?? this.status,
      );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'museumId': museumId,
    'inDays': inDays,
    'entryMinuteOfDay': entryMinuteOfDay,
    'visitors': visitors,
    'pricePerVisitorPiastres': pricePerVisitorPiastres,
    'status': status.name,
  };

  factory SukoonMuseumTicketV39.fromJson(Map<String, Object?> json) =>
      SukoonMuseumTicketV39(
        id: json['id']! as String,
        museumId: json['museumId']! as String,
        inDays: (json['inDays']! as num).toInt(),
        entryMinuteOfDay: (json['entryMinuteOfDay']! as num).toInt(),
        visitors: (json['visitors']! as num).toInt(),
        pricePerVisitorPiastres: (json['pricePerVisitorPiastres']! as num)
            .toInt(),
        status: SukoonMuseumTicketStatusV39.values.byName(
          json['status']! as String,
        ),
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonMuseumTicketV39 &&
      other.id == id &&
      other.museumId == museumId &&
      other.inDays == inDays &&
      other.entryMinuteOfDay == entryMinuteOfDay &&
      other.visitors == visitors &&
      other.pricePerVisitorPiastres == pricePerVisitorPiastres &&
      other.status == status;

  @override
  int get hashCode => Object.hash(
    id,
    museumId,
    inDays,
    entryMinuteOfDay,
    visitors,
    pricePerVisitorPiastres,
    status,
  );
}

/// Named outcomes of museums mutations.
enum SukoonMuseumsResultV39 {
  museumAdded,
  exhibitAdded,
  exhibitVisited,
  exhibitUnvisited,
  ticketBooked,
  ticketUsed,
  ticketCancelled,
  refusedDuplicateId,
  refusedUnknownMuseum,
  refusedUnknownExhibit,
  refusedUnknownTicket,
  refusedInvalidExhibit,
  refusedInvalidTicket,
  refusedAlreadyVisited,
  refusedNotVisited,
  refusedTicketNotBooked,
}

extension SukoonMuseumsResultV39X on SukoonMuseumsResultV39 {
  String get labelAr => switch (this) {
    SukoonMuseumsResultV39.museumAdded => 'انضاف المتحف للدفتر',
    SukoonMuseumsResultV39.exhibitAdded => 'انضافت المعروضة بقاعتها',
    SukoonMuseumsResultV39.exhibitVisited => 'اتسجلت زيارة المعروضة',
    SukoonMuseumsResultV39.exhibitUnvisited => 'اتشالت زيارة المعروضة',
    SukoonMuseumsResultV39.ticketBooked =>
      'اتسجلت تذكرة الدخول بموعدها؛ التأكيد عند المتحف',
    SukoonMuseumsResultV39.ticketUsed => 'اتسجل استخدام التذكرة',
    SukoonMuseumsResultV39.ticketCancelled => 'اتلغت التذكرة من الدفتر',
    SukoonMuseumsResultV39.refusedDuplicateId =>
      'مرفوض: فيه سجل بنفس المعرف أصلًا',
    SukoonMuseumsResultV39.refusedUnknownMuseum =>
      'مرفوض: المتحف ده مش في الدفتر',
    SukoonMuseumsResultV39.refusedUnknownExhibit =>
      'مرفوض: المعروضة دي مش في الدفتر',
    SukoonMuseumsResultV39.refusedUnknownTicket =>
      'مرفوض: التذكرة دي مش في الدفتر',
    SukoonMuseumsResultV39.refusedInvalidExhibit =>
      'مرفوض: دقائق المعروضة المقترحة لازم موجبة',
    SukoonMuseumsResultV39.refusedInvalidTicket =>
      'مرفوض: الزوار والسعر لازم موجبين وموعد الدخول جوه اليوم',
    SukoonMuseumsResultV39.refusedAlreadyVisited =>
      'مرفوض: المعروضة دي متزارة أصلًا في الدفتر',
    SukoonMuseumsResultV39.refusedNotVisited =>
      'مرفوض: المعروضة دي لسه ما اتزارتش أصلًا',
    SukoonMuseumsResultV39.refusedTicketNotBooked =>
      'مرفوض: التذكرة دي مش في حالة مسجلة للدخول',
  };

  bool get isRefusal => name.startsWith('refused');
}

/// The museums ledger: museums, exhibits and timed-entry
/// tickets. Every figure — visited permille overall and per
/// museum, remaining suggested minutes, booked-ticket
/// totals in piastres, category shares in basis points
/// summing to exactly 10000 — is derived from the record.
@immutable
class SukoonMuseumsStateV39 {
  SukoonMuseumsStateV39({
    List<SukoonMuseumV39> museums = const <SukoonMuseumV39>[],
    List<SukoonExhibitV39> exhibits = const <SukoonExhibitV39>[],
    List<SukoonMuseumTicketV39> tickets = const <SukoonMuseumTicketV39>[],
  }) : museums = List<SukoonMuseumV39>.unmodifiable(museums),
       exhibits = List<SukoonExhibitV39>.unmodifiable(exhibits),
       tickets = List<SukoonMuseumTicketV39>.unmodifiable(tickets) {
    final Set<String> museumIds = <String>{};
    for (final SukoonMuseumV39 m in museums) {
      if (!museumIds.add(m.id)) {
        throw ArgumentError('duplicate museum ${m.id}');
      }
    }
    final Set<String> exhibitIds = <String>{};
    for (final SukoonExhibitV39 e in exhibits) {
      if (!exhibitIds.add(e.id)) {
        throw ArgumentError('duplicate exhibit ${e.id}');
      }
      if (!museumIds.contains(e.museumId)) {
        throw ArgumentError('exhibit ${e.id}: unknown museum');
      }
      if (e.suggestedMinutes <= 0) {
        throw ArgumentError('exhibit ${e.id}: minutes must be positive');
      }
    }
    final Set<String> ticketIds = <String>{};
    for (final SukoonMuseumTicketV39 t in tickets) {
      if (!ticketIds.add(t.id)) {
        throw ArgumentError('duplicate ticket ${t.id}');
      }
      if (!museumIds.contains(t.museumId)) {
        throw ArgumentError('ticket ${t.id}: unknown museum');
      }
      if (t.entryMinuteOfDay < 0 || t.entryMinuteOfDay > 1439) {
        throw ArgumentError('ticket ${t.id}: entry outside the day');
      }
      if (t.visitors <= 0 || t.pricePerVisitorPiastres <= 0) {
        throw ArgumentError('ticket ${t.id}: visitors/price must be positive');
      }
    }
  }

  /// Declared sample data (see [sukoonMuseumsSampleV39]).
  factory SukoonMuseumsStateV39.sample() => sukoonMuseumsSampleV39();

  /// Alias matching the v37 `demo()` naming.
  factory SukoonMuseumsStateV39.demo() => sukoonMuseumsSampleV39();

  final List<SukoonMuseumV39> museums;
  final List<SukoonExhibitV39> exhibits;
  final List<SukoonMuseumTicketV39> tickets;

  String get honestyNoteAr => sukoonMuseumsHonestyArV39;
  int get museumCount => museums.length;
  int get exhibitCount => exhibits.length;
  int get ticketCount => tickets.length;

  SukoonMuseumV39? museumById(String id) {
    for (final SukoonMuseumV39 m in museums) {
      if (m.id == id) return m;
    }
    return null;
  }

  SukoonExhibitV39? exhibitById(String id) {
    for (final SukoonExhibitV39 e in exhibits) {
      if (e.id == id) return e;
    }
    return null;
  }

  SukoonMuseumTicketV39? ticketById(String id) {
    for (final SukoonMuseumTicketV39 t in tickets) {
      if (t.id == id) return t;
    }
    return null;
  }

  int get visitedCount =>
      exhibits.where((SukoonExhibitV39 e) => e.visited).length;
  int get remainingExhibitCount => exhibitCount - visitedCount;

  /// Visited exhibits over all exhibits, exact permille.
  int get visitedPermille => sukoonPermilleV39(visitedCount, exhibitCount);

  int exhibitCountFor(String museumId) =>
      exhibits.where((SukoonExhibitV39 e) => e.museumId == museumId).length;

  int visitedCountFor(String museumId) => exhibits
      .where((SukoonExhibitV39 e) => e.museumId == museumId && e.visited)
      .length;

  int visitedPermilleFor(String museumId) =>
      sukoonPermilleV39(visitedCountFor(museumId), exhibitCountFor(museumId));

  /// Suggested minutes of the exhibits not yet visited.
  int get remainingSuggestedMinutes => exhibits
      .where((SukoonExhibitV39 e) => !e.visited)
      .fold<int>(0, (int s, SukoonExhibitV39 e) => s + e.suggestedMinutes);

  int get visitedSuggestedMinutes => exhibits
      .where((SukoonExhibitV39 e) => e.visited)
      .fold<int>(0, (int s, SukoonExhibitV39 e) => s + e.suggestedMinutes);

  List<SukoonMuseumTicketV39> get bookedTickets => tickets
      .where((SukoonMuseumTicketV39 t) => t.isBooked)
      .toList(growable: false);

  int get bookedTicketCount => bookedTickets.length;
  int get usedTicketCount => tickets
      .where(
        (SukoonMuseumTicketV39 t) =>
            t.status == SukoonMuseumTicketStatusV39.used,
      )
      .length;
  int get cancelledTicketCount => tickets
      .where(
        (SukoonMuseumTicketV39 t) =>
            t.status == SukoonMuseumTicketStatusV39.cancelled,
      )
      .length;

  /// Booked tickets only, visitors × price, exact piastres.
  /// Used and cancelled tickets never inflate the figure.
  int get bookedTicketsTotalPiastres => bookedTickets.fold<int>(
    0,
    (int s, SukoonMuseumTicketV39 t) => s + t.totalPiastres,
  );

  int get bookedVisitorCount => bookedTickets.fold<int>(
    0,
    (int s, SukoonMuseumTicketV39 t) => s + t.visitors,
  );

  /// The next booked timed entry by day then minute, or null.
  SukoonMuseumTicketV39? get nextBookedTicket {
    SukoonMuseumTicketV39? best;
    for (final SukoonMuseumTicketV39 t in bookedTickets) {
      if (best == null ||
          t.inDays < best.inDays ||
          (t.inDays == best.inDays &&
              t.entryMinuteOfDay < best.entryMinuteOfDay)) {
        best = t;
      }
    }
    return best;
  }

  int categoryExhibitCount(SukoonExhibitCategoryV39 category) =>
      exhibits.where((SukoonExhibitV39 e) => e.category == category).length;

  /// Category shares of exhibits in basis points, largest
  /// remainder, summing to exactly 10000 whenever any
  /// exhibit exists. Order is [SukoonExhibitCategoryV39.values].
  List<int> get categoryShareBasisPoints => sukoonBasisPointSharesV39(<int>[
    for (final SukoonExhibitCategoryV39 c in SukoonExhibitCategoryV39.values)
      categoryExhibitCount(c),
  ]);

  SukoonMuseumsStateV39 copyWith({
    List<SukoonMuseumV39>? museums,
    List<SukoonExhibitV39>? exhibits,
    List<SukoonMuseumTicketV39>? tickets,
  }) => SukoonMuseumsStateV39(
    museums: museums ?? this.museums,
    exhibits: exhibits ?? this.exhibits,
    tickets: tickets ?? this.tickets,
  );

  List<String> get copyLines => <String>[
    'متاحف: ${sukoonFormatIntArV39(museumCount)} متاحف و'
        '${sukoonFormatIntArV39(exhibitCount)} معروضات، '
        'اتزار منها ${sukoonFormatIntArV39(visitedCount)} '
        '(${sukoonFormatPermilleArV39(visitedPermille)})، '
        'وفاضل ${sukoonFormatIntArV39(remainingExhibitCount)}',
    'وقت المعروضات الباقية المقترح '
        '${sukoonFormatMinutesArV39(remainingSuggestedMinutes)}، '
        'واللي اتزارت وقتها المقترح '
        '${sukoonFormatMinutesArV39(visitedSuggestedMinutes)}',
    'تذاكر الدخول بموعد المسجلة '
        '${sukoonFormatIntArV39(bookedTicketCount)} '
        'لـ${sukoonFormatIntArV39(bookedVisitorCount)} زوار '
        'بمجموع '
        '${sukoonFormatPiastresArV39(bookedTicketsTotalPiastres)} '
        'بالقرش المضبوط، والمستخدمة '
        '${sukoonFormatIntArV39(usedTicketCount)} والملغية '
        '${sukoonFormatIntArV39(cancelledTicketCount)} '
        'مش داخلين في المجموع',
    'توزيع المعروضات: خرائط '
        '${sukoonFormatBasisPointsArV39(categoryShareBasisPoints[0])}، '
        'حرف '
        '${sukoonFormatBasisPointsArV39(categoryShareBasisPoints[1])}، '
        'صور '
        '${sukoonFormatBasisPointsArV39(categoryShareBasisPoints[2])}، '
        'بحرية '
        '${sukoonFormatBasisPointsArV39(categoryShareBasisPoints[3])}، '
        'وثائق '
        '${sukoonFormatBasisPointsArV39(categoryShareBasisPoints[4])}، '
        'أخرى '
        '${sukoonFormatBasisPointsArV39(categoryShareBasisPoints[5])}',
    sukoonMuseumsHonestyArV39,
  ];

  SukoonSlopAuditInput get auditInput => sukoonKitAuditInputV39(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'museums': _jsonList(museums, (SukoonMuseumV39 m) => m.toJson()),
    'exhibits': _jsonList(exhibits, (SukoonExhibitV39 e) => e.toJson()),
    'tickets': _jsonList(tickets, (SukoonMuseumTicketV39 t) => t.toJson()),
  };

  factory SukoonMuseumsStateV39.fromJson(Map<String, Object?> json) =>
      SukoonMuseumsStateV39(
        museums: _fromJsonList(json['museums'], SukoonMuseumV39.fromJson),
        exhibits: _fromJsonList(json['exhibits'], SukoonExhibitV39.fromJson),
        tickets: _fromJsonList(json['tickets'], SukoonMuseumTicketV39.fromJson),
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonMuseumsStateV39 &&
      _listEq(other.museums, museums) &&
      _listEq(other.exhibits, exhibits) &&
      _listEq(other.tickets, tickets);

  @override
  int get hashCode => Object.hash(
    Object.hashAll(museums),
    Object.hashAll(exhibits),
    Object.hashAll(tickets),
  );
}

/// Deterministic sample: ٣ متاحف و٨ معروضات اتزار منها ٤
/// (٥٠٠ بالألف)، فاضل وقتها المقترح ١١٥ دقيقة، وتذكرتان
/// دخول بموعد مسجلتين بمجموع ٣٤٬٠٠٠ قرش. Sample data,
/// labelled as such wherever it is shown.
SukoonMuseumsStateV39 sukoonMuseumsSampleV39() => SukoonMuseumsStateV39(
  museums: const <SukoonMuseumV39>[
    SukoonMuseumV39(id: 'm1', nameAr: 'متحف المدينة', cityAr: 'القاهرة'),
    SukoonMuseumV39(id: 'm2', nameAr: 'متحف البحر', cityAr: 'إسكندرية'),
    SukoonMuseumV39(id: 'm3', nameAr: 'بيت الأرشيف', cityAr: 'الجيزة'),
  ],
  exhibits: const <SukoonExhibitV39>[
    SukoonExhibitV39(
      id: 'e1',
      museumId: 'm1',
      titleAr: 'قاعة الخرائط',
      hallAr: 'القاعة الأولى',
      category: SukoonExhibitCategoryV39.maps,
      suggestedMinutes: 35,
      visited: true,
    ),
    SukoonExhibitV39(
      id: 'e2',
      museumId: 'm1',
      titleAr: 'أواني النيل',
      hallAr: 'القاعة الثانية',
      category: SukoonExhibitCategoryV39.crafts,
      suggestedMinutes: 25,
      visited: true,
    ),
    SukoonExhibitV39(
      id: 'e3',
      museumId: 'm1',
      titleAr: 'صور السوق',
      hallAr: 'القاعة الثالثة',
      category: SukoonExhibitCategoryV39.photos,
      suggestedMinutes: 30,
      visited: false,
    ),
    SukoonExhibitV39(
      id: 'e4',
      museumId: 'm1',
      titleAr: 'حرف الورش',
      hallAr: 'القاعة الرابعة',
      category: SukoonExhibitCategoryV39.crafts,
      suggestedMinutes: 40,
      visited: false,
    ),
    SukoonExhibitV39(
      id: 'e5',
      museumId: 'm2',
      titleAr: 'منارة قديمة',
      hallAr: 'قاعة البحر',
      category: SukoonExhibitCategoryV39.maritime,
      suggestedMinutes: 20,
      visited: true,
    ),
    SukoonExhibitV39(
      id: 'e6',
      museumId: 'm2',
      titleAr: 'شباك الصيادين',
      hallAr: 'قاعة البحر',
      category: SukoonExhibitCategoryV39.maritime,
      suggestedMinutes: 25,
      visited: false,
    ),
    SukoonExhibitV39(
      id: 'e7',
      museumId: 'm3',
      titleAr: 'رسائل مكتوبة',
      hallAr: 'قاعة الأرشيف',
      category: SukoonExhibitCategoryV39.documents,
      suggestedMinutes: 15,
      visited: true,
    ),
    SukoonExhibitV39(
      id: 'e8',
      museumId: 'm3',
      titleAr: 'أختام المدينة',
      hallAr: 'قاعة الأرشيف',
      category: SukoonExhibitCategoryV39.documents,
      suggestedMinutes: 20,
      visited: false,
    ),
  ],
  tickets: const <SukoonMuseumTicketV39>[
    SukoonMuseumTicketV39(
      id: 't1',
      museumId: 'm1',
      inDays: 2,
      entryMinuteOfDay: 600,
      visitors: 2,
      pricePerVisitorPiastres: 8000,
      status: SukoonMuseumTicketStatusV39.booked,
    ),
    SukoonMuseumTicketV39(
      id: 't2',
      museumId: 'm2',
      inDays: 5,
      entryMinuteOfDay: 690,
      visitors: 3,
      pricePerVisitorPiastres: 6000,
      status: SukoonMuseumTicketStatusV39.booked,
    ),
    SukoonMuseumTicketV39(
      id: 't3',
      museumId: 'm3',
      inDays: 0,
      entryMinuteOfDay: 540,
      visitors: 1,
      pricePerVisitorPiastres: 5000,
      status: SukoonMuseumTicketStatusV39.used,
    ),
    SukoonMuseumTicketV39(
      id: 't4',
      museumId: 'm1',
      inDays: 3,
      entryMinuteOfDay: 660,
      visitors: 2,
      pricePerVisitorPiastres: 8000,
      status: SukoonMuseumTicketStatusV39.cancelled,
    ),
  ],
);

/// Owns the museums mutations. Refusals are named
/// [SukoonMuseumsResultV39] values, never silent no-ops.
class SukoonMuseumsControllerV39 extends ChangeNotifier {
  SukoonMuseumsControllerV39([SukoonMuseumsStateV39? initial])
    : _state = initial ?? sukoonMuseumsSampleV39();

  SukoonMuseumsStateV39 _state;
  SukoonMuseumsStateV39 get state => _state;

  void _replace(SukoonMuseumsStateV39 next) {
    _state = next;
    notifyListeners();
  }

  SukoonMuseumsResultV39 addMuseum(SukoonMuseumV39 museum) {
    if (_state.museumById(museum.id) != null) {
      return SukoonMuseumsResultV39.refusedDuplicateId;
    }
    _replace(
      _state.copyWith(museums: <SukoonMuseumV39>[..._state.museums, museum]),
    );
    return SukoonMuseumsResultV39.museumAdded;
  }

  SukoonMuseumsResultV39 addExhibit(SukoonExhibitV39 exhibit) {
    if (_state.exhibitById(exhibit.id) != null) {
      return SukoonMuseumsResultV39.refusedDuplicateId;
    }
    if (_state.museumById(exhibit.museumId) == null) {
      return SukoonMuseumsResultV39.refusedUnknownMuseum;
    }
    if (exhibit.suggestedMinutes <= 0) {
      return SukoonMuseumsResultV39.refusedInvalidExhibit;
    }
    _replace(
      _state.copyWith(
        exhibits: <SukoonExhibitV39>[..._state.exhibits, exhibit],
      ),
    );
    return SukoonMuseumsResultV39.exhibitAdded;
  }

  SukoonMuseumsResultV39 markVisited(String exhibitId) {
    final SukoonExhibitV39? exhibit = _state.exhibitById(exhibitId);
    if (exhibit == null) return SukoonMuseumsResultV39.refusedUnknownExhibit;
    if (exhibit.visited) return SukoonMuseumsResultV39.refusedAlreadyVisited;
    _replace(
      _state.copyWith(
        exhibits: <SukoonExhibitV39>[
          for (final SukoonExhibitV39 e in _state.exhibits)
            if (e.id == exhibitId) e.copyWith(visited: true) else e,
        ],
      ),
    );
    return SukoonMuseumsResultV39.exhibitVisited;
  }

  SukoonMuseumsResultV39 markUnvisited(String exhibitId) {
    final SukoonExhibitV39? exhibit = _state.exhibitById(exhibitId);
    if (exhibit == null) return SukoonMuseumsResultV39.refusedUnknownExhibit;
    if (!exhibit.visited) return SukoonMuseumsResultV39.refusedNotVisited;
    _replace(
      _state.copyWith(
        exhibits: <SukoonExhibitV39>[
          for (final SukoonExhibitV39 e in _state.exhibits)
            if (e.id == exhibitId) e.copyWith(visited: false) else e,
        ],
      ),
    );
    return SukoonMuseumsResultV39.exhibitUnvisited;
  }

  SukoonMuseumsResultV39 bookTicket(SukoonMuseumTicketV39 ticket) {
    if (_state.ticketById(ticket.id) != null) {
      return SukoonMuseumsResultV39.refusedDuplicateId;
    }
    if (_state.museumById(ticket.museumId) == null) {
      return SukoonMuseumsResultV39.refusedUnknownMuseum;
    }
    if (ticket.entryMinuteOfDay < 0 ||
        ticket.entryMinuteOfDay > 1439 ||
        ticket.visitors <= 0 ||
        ticket.pricePerVisitorPiastres <= 0 ||
        ticket.status != SukoonMuseumTicketStatusV39.booked) {
      return SukoonMuseumsResultV39.refusedInvalidTicket;
    }
    _replace(
      _state.copyWith(
        tickets: <SukoonMuseumTicketV39>[..._state.tickets, ticket],
      ),
    );
    return SukoonMuseumsResultV39.ticketBooked;
  }

  SukoonMuseumsResultV39 useTicket(String ticketId) =>
      _setTicketStatus(ticketId, SukoonMuseumTicketStatusV39.used);

  SukoonMuseumsResultV39 cancelTicket(String ticketId) =>
      _setTicketStatus(ticketId, SukoonMuseumTicketStatusV39.cancelled);

  SukoonMuseumsResultV39 _setTicketStatus(
    String ticketId,
    SukoonMuseumTicketStatusV39 status,
  ) {
    final SukoonMuseumTicketV39? ticket = _state.ticketById(ticketId);
    if (ticket == null) return SukoonMuseumsResultV39.refusedUnknownTicket;
    if (!ticket.isBooked) return SukoonMuseumsResultV39.refusedTicketNotBooked;
    _replace(
      _state.copyWith(
        tickets: <SukoonMuseumTicketV39>[
          for (final SukoonMuseumTicketV39 t in _state.tickets)
            if (t.id == ticketId) t.copyWith(status: status) else t,
        ],
      ),
    );
    return status == SukoonMuseumTicketStatusV39.used
        ? SukoonMuseumsResultV39.ticketUsed
        : SukoonMuseumsResultV39.ticketCancelled;
  }

  void reset(SukoonMuseumsStateV39 next) => _replace(next);
}

// ---------------------------------------------------------------------------
// Ledger widgets — calm solid surfaces; island pill is the functional glass
// ---------------------------------------------------------------------------

/// Petal corner (v26/v28 mark): three generous corners, one
/// tight bottom-end corner trailing the reading direction.
BorderRadiusDirectional _petalV39(double r) => BorderRadiusDirectional.only(
  topStart: Radius.circular(r),
  topEnd: Radius.circular(r),
  bottomStart: Radius.circular(r),
  bottomEnd: Radius.circular(r * 0.3),
);

class _SectionRuleV39 extends StatelessWidget {
  const _SectionRuleV39({
    required this.titleAr,
    required this.trailingAr,
    required this.palette,
  });

  final String titleAr;
  final String trailingAr;
  final SukoonV28Palette palette;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Text(titleAr, style: SukoonTypeScaleV26.title(palette.ink)),
        const SizedBox(width: 12),
        Expanded(child: Container(height: 1, color: palette.hairline)),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            trailingAr,
            textAlign: TextAlign.end,
            style: SukoonTypeScaleV26.caption(palette.muted)
                .copyWith(height: 1.8),
          ),
        ),
      ],
    );
  }
}

/// Computed progress bar: solid track, sage fill, petal
/// corner, 86% measure for the ledger asymmetry. [fraction]
/// is capped for drawing only; labels keep the honest figure.
class _ProgressBarV39 extends StatelessWidget {
  const _ProgressBarV39({required this.fraction, required this.palette});

  final double fraction;
  final SukoonV28Palette palette;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: 0.86,
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        height: 8,
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: _petalV39(8),
          border: Border.all(color: palette.hairline),
        ),
        child: FractionallySizedBox(
          widthFactor: fraction.clamp(0.0, 1.0),
          alignment: AlignmentDirectional.centerStart,
          child: Container(
            decoration: BoxDecoration(
              color: palette.accent,
              borderRadius: _petalV39(8),
            ),
          ),
        ),
      ),
    );
  }
}

/// A 48px tap chip with a written label. Text, not icons.
class _TapChipV39 extends StatelessWidget {
  const _TapChipV39({
    super.key,
    required this.labelAr,
    required this.palette,
    required this.onTap,
    this.filled = false,
  });

  final String labelAr;
  final SukoonV28Palette palette;
  final VoidCallback? onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: labelAr,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 10),
          decoration: BoxDecoration(
            color: filled ? palette.buttonBackground : palette.surface,
            borderRadius: _petalV39(20),
            border: Border.all(
              color: filled ? palette.buttonBackground : palette.hairline,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SukoonSeedMarkV26(size: 7, color: palette.seed),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  labelAr,
                  style: SukoonTypeScaleV26.title(
                    filled ? palette.buttonForeground : palette.ink,
                  ).copyWith(fontSize: 15, height: 1.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A ledger row: title, note, trailing value, optional chips.
class _LedgerRowV39 extends StatelessWidget {
  const _LedgerRowV39({
    super.key,
    required this.labelAr,
    required this.noteAr,
    required this.valueAr,
    required this.palette,
    this.chips = const <Widget>[],
    this.showHairline = true,
    this.valueAccent = false,
  });

  final String labelAr;
  final String noteAr;
  final String valueAr;
  final SukoonV28Palette palette;
  final List<Widget> chips;
  final bool showHairline;
  final bool valueAccent;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsetsDirectional.fromSTEB(2, 12, 2, 12),
      decoration: BoxDecoration(
        border: showHairline
            ? Border(bottom: BorderSide(color: palette.hairline))
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      labelAr,
                      style: SukoonTypeScaleV26.title(palette.ink)
                          .copyWith(fontSize: 16, height: 1.8),
                    ),
                    Text(
                      noteAr,
                      style: SukoonTypeScaleV26.caption(palette.muted)
                          .copyWith(height: 1.8),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  valueAr,
                  textAlign: TextAlign.end,
                  style: SukoonTypeScaleV26.ledgerValue(
                    valueAccent ? palette.accent : palette.ink,
                  ).copyWith(fontSize: 16, height: 1.8),
                ),
              ),
            ],
          ),
          if (chips.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: chips),
          ],
        ],
      ),
    );
  }
}

/// Shared kit scaffold: solid ground, island pill with the
/// one live fact, editorial header, then the kit's ledger.
class _KitScaffoldV39 extends StatelessWidget {
  const _KitScaffoldV39({
    required this.palette,
    required this.islandAr,
    required this.eyebrowAr,
    required this.titleAr,
    required this.ledeAr,
    required this.numeral,
    required this.children,
  });

  final SukoonV28Palette palette;
  final String islandAr;
  final String eyebrowAr;
  final String titleAr;
  final String ledeAr;
  final String numeral;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: palette.background,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
          children: <Widget>[
            SukoonIslandPillV28(textAr: islandAr, palette: palette),
            const SizedBox(height: 24),
            SukoonEditorialHeaderV28(
              eyebrow: eyebrowAr,
              title: titleAr,
              lede: ledeAr,
              numeral: numeral,
              palette: palette,
            ),
            const SizedBox(height: 24),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// Base state plumbing shared by the three kits: own or
/// borrow the controller, rebuild on notify, dispose only
/// if owned.
abstract class _KitStateV39<W extends StatefulWidget, C extends ChangeNotifier>
    extends State<W> {
  late final C controller;
  late final bool _owns;

  C createController();
  C? get providedController;

  @override
  void initState() {
    super.initState();
    _owns = providedController == null;
    controller = providedController ?? createController();
    controller.addListener(_onChanged);
  }

  @override
  void dispose() {
    controller.removeListener(_onChanged);
    if (_owns) controller.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }
}

/// The cinema kit as an interactive ledger: occupancy hero
/// in exact permille, showtimes whose chips book two seats
/// or cancel the ledger booking, films with their declared
/// rating source beside the number, genre shares summing to
/// 10000, and the honesty note in full. Pass [controller]
/// to own the state.
class SukoonCinemaKitV39 extends StatefulWidget {
  const SukoonCinemaKitV39({
    super.key,
    this.controller,
    this.dark = false,
    this.onEventAr,
  });

  final SukoonCinemaControllerV39? controller;
  final bool dark;
  final ValueChanged<String>? onEventAr;

  @override
  State<SukoonCinemaKitV39> createState() => _SukoonCinemaKitV39State();
}

class _SukoonCinemaKitV39State
    extends _KitStateV39<SukoonCinemaKitV39, SukoonCinemaControllerV39> {
  @override
  SukoonCinemaControllerV39 createController() => SukoonCinemaControllerV39();

  @override
  SukoonCinemaControllerV39? get providedController => widget.controller;

  void _event(String line) => widget.onEventAr?.call(line);

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette palette = SukoonV28Palette.of(widget.dark);
    final SukoonCinemaStateV39 s = controller.state;
    return _KitScaffoldV39(
      palette: palette,
      islandAr:
          'إشغال معلن ${sukoonFormatPermilleArV39(s.occupancyPermille)} · '
          'حجوزات الدفتر ${sukoonFormatPiastresArV39(s.bookingsTotalPiastres)}',
      eyebrowAr: 'سكون · الإصدار ٣٩ · السينما',
      titleAr:
          '${sukoonFormatIntArV39(s.showtimeCount)} مواعيد عرض '
          'لـ${sukoonFormatIntArV39(s.filmCount)} أفلام',
      ledeAr:
          'مقاعد محجوزة كما أعلنها المضيف '
          '${sukoonFormatIntArV39(s.declaredBookedSeats)} من '
          '${sukoonFormatIntArV39(s.totalSeats)}، ومتوسط التقييم '
          'المعلن ${sukoonFormatRatingArV39(s.averageRatingPermille)} '
          'من مصادره المكتوبة. بيانات تجريبية، والأزرار '
          'بتغيّر السجل فعلًا.',
      numeral: '39',
      children: <Widget>[
        SukoonHeroTileV28(
          label: 'حجوزات مقاعد الدفتر بالقرش المضبوط',
          value:
              '${sukoonFormatPiastresArV39(s.bookingsTotalPiastres)} · '
              '${sukoonFormatIntArV39(s.mySeatCount)} مقاعد',
          caption:
              'الباقي على الأرقام المعلنة '
              '${sukoonFormatIntArV39(s.totalRemainingSeats)} مقعد · '
              'أرخص مقعد معلن '
              '${sukoonFormatPiastresArV39(s.cheapestSeatPiastres)}',
          palette: palette,
        ),
        const SizedBox(height: 12),
        _ProgressBarV39(fraction: s.occupancyPermille / 1000, palette: palette),
        const SizedBox(height: 28),
        _SectionRuleV39(
          titleAr: 'مواعيد العرض',
          trailingAr:
              'دراما ${sukoonFormatBasisPointsArV39(s.genreShareBasisPoints[0])} · '
              'كوميديا ${sukoonFormatBasisPointsArV39(s.genreShareBasisPoints[1])}',
          palette: palette,
        ),
        const SizedBox(height: 8),
        if (s.showtimes.isEmpty)
          Text(
            'مفيش مواعيد عرض مسجلة لسه؛ ضيف موعد وهتتحسب هنا.',
            style: SukoonTypeScaleV26.body(palette.ink).copyWith(height: 1.8),
          ),
        for (int i = 0; i < s.showtimes.length; i++)
          _LedgerRowV39(
            key: ValueKey<String>('v39-cinema-showtime-${s.showtimes[i].id}'),
            labelAr:
                '${s.filmById(s.showtimes[i].filmId)!.titleAr} · '
                '${s.showtimes[i].startLabelAr}',
            noteAr:
                '${s.showtimes[i].hallAr} · '
                '${s.showtimes[i].format.labelAr} · مقعد '
                '${s.showtimes[i].seatPriceLabelAr} · محجوز معلن '
                '${sukoonFormatIntArV39(s.showtimes[i].declaredBookedSeats)} '
                'من ${sukoonFormatIntArV39(s.showtimes[i].totalSeats)} '
                '(${sukoonFormatPermilleArV39(s.showtimes[i].occupancyPermille)})',
            valueAr:
                'باقي ${sukoonFormatIntArV39(s.remainingSeatsFor(s.showtimes[i].id))}',
            palette: palette,
            valueAccent: s.mySeatsFor(s.showtimes[i].id) > 0,
            showHairline: i < s.showtimes.length - 1,
            chips: <Widget>[
              _TapChipV39(
                key: ValueKey<String>('v39-cinema-book-${s.showtimes[i].id}'),
                labelAr: 'احجز مقعدين في الدفتر',
                palette: palette,
                filled: true,
                onTap: () {
                  int n = s.bookingCount + 1;
                  while (s.bookingById('extra-$n') != null) {
                    n++;
                  }
                  _event(
                    controller
                        .bookSeats(
                          SukoonSeatBookingV39(
                            id: 'extra-$n',
                            showtimeId: s.showtimes[i].id,
                            seats: 2,
                          ),
                        )
                        .labelAr,
                  );
                },
              ),
            ],
          ),
        const SizedBox(height: 28),
        _SectionRuleV39(
          titleAr: 'الأفلام وتقييمها المعلن',
          trailingAr: 'المصدر مكتوب جنب كل رقم',
          palette: palette,
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < s.films.length; i++)
          _LedgerRowV39(
            key: ValueKey<String>('v39-cinema-film-${s.films[i].id}'),
            labelAr: s.films[i].titleAr,
            noteAr:
                '${s.films[i].genre.labelAr} · '
                '${sukoonFormatMinutesArV39(s.films[i].runtimeMinutes)} · '
                '${s.films[i].ratingLabelAr}',
            valueAr: sukoonFormatRatingArV39(s.films[i].ratingPermille),
            palette: palette,
            showHairline: i < s.films.length - 1,
          ),
        const SizedBox(height: 28),
        _SectionRuleV39(
          titleAr: 'حجوزات الدفتر',
          trailingAr:
              'المجموع ${sukoonFormatPiastresArV39(s.bookingsTotalPiastres)}',
          palette: palette,
        ),
        const SizedBox(height: 8),
        if (s.bookings.isEmpty)
          Text(
            'مفيش حجوزات مقاعد في الدفتر لسه.',
            style: SukoonTypeScaleV26.body(palette.ink).copyWith(height: 1.8),
          ),
        for (int i = 0; i < s.bookings.length; i++)
          _LedgerRowV39(
            key: ValueKey<String>('v39-cinema-booking-${s.bookings[i].id}'),
            labelAr:
                '${s.filmById(s.showtimeById(s.bookings[i].showtimeId)!.filmId)!.titleAr} · '
                '${s.showtimeById(s.bookings[i].showtimeId)!.startLabelAr}',
            noteAr:
                '${sukoonFormatIntArV39(s.bookings[i].seats)} مقاعد × '
                '${s.showtimeById(s.bookings[i].showtimeId)!.seatPriceLabelAr}',
            valueAr: sukoonFormatPiastresArV39(
              s.bookingTotalPiastres(s.bookings[i]),
            ),
            palette: palette,
            showHairline: i < s.bookings.length - 1,
            chips: <Widget>[
              _TapChipV39(
                key: ValueKey<String>(
                  'v39-cinema-booking-cancel-${s.bookings[i].id}',
                ),
                labelAr: 'الغِ الحجز ده',
                palette: palette,
                onTap: () =>
                    _event(controller.cancelBooking(s.bookings[i].id).labelAr),
              ),
            ],
          ),
        const SizedBox(height: 20),
        Text(
          sukoonCinemaHonestyArV39,
          style: SukoonTypeScaleV26.body(palette.ink).copyWith(height: 1.8),
        ),
      ],
    );
  }
}

/// The books kit as an interactive ledger: shelf progress
/// hero in exact permille, books whose chips advance ten
/// pages, loans with due dates whose chips record the
/// return, genre page shares summing to 10000, and the
/// honesty note in full. Pass [controller] to own the state.
class SukoonBooksKitV39 extends StatefulWidget {
  const SukoonBooksKitV39({
    super.key,
    this.controller,
    this.dark = false,
    this.onEventAr,
  });

  final SukoonBooksControllerV39? controller;
  final bool dark;
  final ValueChanged<String>? onEventAr;

  @override
  State<SukoonBooksKitV39> createState() => _SukoonBooksKitV39State();
}

class _SukoonBooksKitV39State
    extends _KitStateV39<SukoonBooksKitV39, SukoonBooksControllerV39> {
  @override
  SukoonBooksControllerV39 createController() => SukoonBooksControllerV39();

  @override
  SukoonBooksControllerV39? get providedController => widget.controller;

  void _event(String line) => widget.onEventAr?.call(line);

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette palette = SukoonV28Palette.of(widget.dark);
    final SukoonBooksStateV39 s = controller.state;
    return _KitScaffoldV39(
      palette: palette,
      islandAr:
          'قراءة ${sukoonFormatPermilleArV39(s.progressPermille)} · '
          'هدف النهارده ${sukoonFormatIntArV39(s.todayPages)} من '
          '${sukoonFormatIntArV39(s.dailyGoalPages)} صفحة',
      eyebrowAr: 'سكون · الإصدار ٣٩ · الكتب',
      titleAr:
          '${sukoonFormatIntArV39(s.readPages)} صفحة من '
          '${sukoonFormatIntArV39(s.totalPages)} على الرف',
      ledeAr:
          'المخلص ${sukoonFormatIntArV39(s.finishedCount)} من '
          '${sukoonFormatIntArV39(s.bookCount)} كتب، والإعارة '
          'النشطة ${sukoonFormatIntArV39(s.activeLoanCount)} منها '
          'متأخر ${sukoonFormatIntArV39(s.overdueLoanCount)}. '
          'بيانات تجريبية، والأزرار بتغيّر السجل فعلًا.',
      numeral: '39',
      children: <Widget>[
        SukoonHeroTileV28(
          label: 'تقدم قراءة الرف بالألف المضبوط',
          value:
              '${sukoonFormatPermilleArV39(s.progressPermille)} · '
              'فاضل ${sukoonFormatIntArV39(s.remainingPages)} صفحة',
          caption:
              'في القراءة ${sukoonFormatIntArV39(s.readingCount)} · '
              'لسه ما بدأش ${sukoonFormatIntArV39(s.unstartedCount)} · '
              'هدف النهارده '
              '${sukoonFormatPermilleArV39(s.goalPermille)}',
          palette: palette,
        ),
        const SizedBox(height: 12),
        _ProgressBarV39(fraction: s.progressPermille / 1000, palette: palette),
        const SizedBox(height: 28),
        _SectionRuleV39(
          titleAr: 'كتب الرف',
          trailingAr:
              'تاريخ ${sukoonFormatBasisPointsArV39(s.genreShareBasisPoints[1])} · '
              'روايات ${sukoonFormatBasisPointsArV39(s.genreShareBasisPoints[0])}',
          palette: palette,
        ),
        const SizedBox(height: 8),
        if (s.books.isEmpty)
          Text(
            'الرف فاضي لسه؛ ضيف أول كتاب وهتتحسب هنا.',
            style: SukoonTypeScaleV26.body(palette.ink).copyWith(height: 1.8),
          ),
        for (int i = 0; i < s.books.length; i++)
          _LedgerRowV39(
            key: ValueKey<String>('v39-books-book-${s.books[i].id}'),
            labelAr: s.books[i].titleAr,
            noteAr:
                '${s.books[i].authorAr} · ${s.books[i].genre.labelAr} · '
                '${s.books[i].shelfAr}'
                '${s.activeLoanFor(s.books[i].id) == null ? '' : ' · معار لـ${s.activeLoanFor(s.books[i].id)!.borrowerAr}'}',
            valueAr: s.books[i].progressLabelAr,
            palette: palette,
            valueAccent: s.books[i].finished,
            showHairline: i < s.books.length - 1,
            chips: <Widget>[
              _TapChipV39(
                key: ValueKey<String>('v39-books-advance-${s.books[i].id}'),
                labelAr: 'قدّم ١٠ صفحات',
                palette: palette,
                filled: !s.books[i].finished,
                onTap: () =>
                    _event(controller.advancePages(s.books[i].id, 10).labelAr),
              ),
            ],
          ),
        const SizedBox(height: 28),
        _SectionRuleV39(
          titleAr: 'الإعارة ومواعيد الاستحقاق',
          trailingAr:
              'متأخر ${sukoonFormatIntArV39(s.overdueLoanCount)} · '
              'قرب ${sukoonFormatIntArV39(s.dueSoonLoanCount)}',
          palette: palette,
        ),
        const SizedBox(height: 8),
        if (s.loans.isEmpty)
          Text(
            'مفيش إعارة مسجلة لسه.',
            style: SukoonTypeScaleV26.body(palette.ink).copyWith(height: 1.8),
          ),
        for (int i = 0; i < s.loans.length; i++)
          _LedgerRowV39(
            key: ValueKey<String>('v39-books-loan-${s.loans[i].id}'),
            labelAr:
                '${s.bookById(s.loans[i].bookId)!.titleAr} عند '
                '${s.loans[i].borrowerAr}',
            noteAr:
                'من ${sukoonFormatIntArV39(s.loans[i].lentDaysAgo)} أيام · '
                '${s.loans[i].dueLabelAr}',
            valueAr: s.loans[i].returned
                ? 'رجع'
                : sukoonFormatDueDaysArV39(s.loans[i].dueInDays),
            palette: palette,
            valueAccent: s.loans[i].overdue,
            showHairline: i < s.loans.length - 1,
            chips: <Widget>[
              _TapChipV39(
                key: ValueKey<String>('v39-books-return-${s.loans[i].id}'),
                labelAr: 'سجّل الرجوع',
                palette: palette,
                filled: s.loans[i].active,
                onTap: () =>
                    _event(controller.returnBook(s.loans[i].id).labelAr),
              ),
            ],
          ),
        const SizedBox(height: 28),
        _SectionRuleV39(
          titleAr: 'توزيع صفحات الرف',
          trailingAr: 'حصص مجموعها مية في المية',
          palette: palette,
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < SukoonBookGenreV39.values.length; i++)
          _LedgerRowV39(
            key: ValueKey<String>(
              'v39-books-genre-${SukoonBookGenreV39.values[i].name}',
            ),
            labelAr: SukoonBookGenreV39.values[i].labelAr,
            noteAr:
                '${sukoonFormatIntArV39(s.genreBookCount(SukoonBookGenreV39.values[i]))} كتب على الرف',
            valueAr:
                '${sukoonFormatIntArV39(s.genreTotalPages(SukoonBookGenreV39.values[i]))} صفحة '
                '(${sukoonFormatBasisPointsArV39(s.genreShareBasisPoints[i])})',
            palette: palette,
            showHairline: i < SukoonBookGenreV39.values.length - 1,
          ),
        const SizedBox(height: 20),
        Text(
          sukoonBooksHonestyArV39,
          style: SukoonTypeScaleV26.body(palette.ink).copyWith(height: 1.8),
        ),
        const SizedBox(height: 20),
        SukoonPrimaryActionV28(
          labelAr: 'سجّل ٦ صفحات من قراءة النهارده',
          palette: palette,
          onTap: () => _event(controller.recordTodayPages(6).labelAr),
        ),
      ],
    );
  }
}

/// The museums kit as an interactive ledger: visited hero
/// in exact permille, exhibits whose chips mark the visit,
/// timed-entry tickets whose chips use or cancel them,
/// category shares summing to 10000, and the honesty note
/// in full. Pass [controller] to own the state.
class SukoonMuseumsKitV39 extends StatefulWidget {
  const SukoonMuseumsKitV39({
    super.key,
    this.controller,
    this.dark = false,
    this.onEventAr,
  });

  final SukoonMuseumsControllerV39? controller;
  final bool dark;
  final ValueChanged<String>? onEventAr;

  @override
  State<SukoonMuseumsKitV39> createState() => _SukoonMuseumsKitV39State();
}

class _SukoonMuseumsKitV39State
    extends _KitStateV39<SukoonMuseumsKitV39, SukoonMuseumsControllerV39> {
  @override
  SukoonMuseumsControllerV39 createController() => SukoonMuseumsControllerV39();

  @override
  SukoonMuseumsControllerV39? get providedController => widget.controller;

  void _event(String line) => widget.onEventAr?.call(line);

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette palette = SukoonV28Palette.of(widget.dark);
    final SukoonMuseumsStateV39 s = controller.state;
    final SukoonMuseumTicketV39? next = s.nextBookedTicket;
    return _KitScaffoldV39(
      palette: palette,
      islandAr:
          'اتزار ${sukoonFormatPermilleArV39(s.visitedPermille)} · '
          'تذاكر مسجلة '
          '${sukoonFormatPiastresArV39(s.bookedTicketsTotalPiastres)}',
      eyebrowAr: 'سكون · الإصدار ٣٩ · المتاحف',
      titleAr:
          '${sukoonFormatIntArV39(s.visitedCount)} معروضات اتزارت '
          'من ${sukoonFormatIntArV39(s.exhibitCount)}',
      ledeAr:
          'فاضل ${sukoonFormatIntArV39(s.remainingExhibitCount)} '
          'معروضات وقتها المقترح '
          '${sukoonFormatMinutesArV39(s.remainingSuggestedMinutes)}'
          '${next == null ? '' : '، وأقرب دخول بموعد ${next.dayLabelAr} الساعة ${next.entryLabelAr}'}. '
          'بيانات تجريبية، والأزرار بتغيّر السجل فعلًا.',
      numeral: '39',
      children: <Widget>[
        SukoonHeroTileV28(
          label: 'المعروضات اللي اتزارت بالألف المضبوط',
          value:
              '${sukoonFormatPermilleArV39(s.visitedPermille)} · '
              '${sukoonFormatIntArV39(s.visitedCount)} من '
              '${sukoonFormatIntArV39(s.exhibitCount)}',
          caption:
              'تذاكر دخول بموعد مسجلة '
              '${sukoonFormatIntArV39(s.bookedTicketCount)} '
              'لـ${sukoonFormatIntArV39(s.bookedVisitorCount)} زوار · '
              'المستخدمة والملغية مش داخلين في المجموع',
          palette: palette,
        ),
        const SizedBox(height: 12),
        _ProgressBarV39(fraction: s.visitedPermille / 1000, palette: palette),
        const SizedBox(height: 28),
        _SectionRuleV39(
          titleAr: 'المتاحف',
          trailingAr:
              'حرف ${sukoonFormatBasisPointsArV39(s.categoryShareBasisPoints[1])} · '
              'وثائق ${sukoonFormatBasisPointsArV39(s.categoryShareBasisPoints[4])}',
          palette: palette,
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < s.museums.length; i++)
          _LedgerRowV39(
            key: ValueKey<String>('v39-museums-museum-${s.museums[i].id}'),
            labelAr: s.museums[i].nameAr,
            noteAr:
                '${s.museums[i].cityAr} · اتزار '
                '${sukoonFormatIntArV39(s.visitedCountFor(s.museums[i].id))} '
                'من ${sukoonFormatIntArV39(s.exhibitCountFor(s.museums[i].id))} '
                'معروضات',
            valueAr: sukoonFormatPermilleArV39(
              s.visitedPermilleFor(s.museums[i].id),
            ),
            palette: palette,
            showHairline: i < s.museums.length - 1,
          ),
        const SizedBox(height: 28),
        _SectionRuleV39(
          titleAr: 'المعروضات',
          trailingAr:
              'فاضل وقت مقترح '
              '${sukoonFormatMinutesArV39(s.remainingSuggestedMinutes)}',
          palette: palette,
        ),
        const SizedBox(height: 8),
        if (s.exhibits.isEmpty)
          Text(
            'مفيش معروضات مسجلة لسه؛ ضيف معروضة وهتتحسب هنا.',
            style: SukoonTypeScaleV26.body(palette.ink).copyWith(height: 1.8),
          ),
        for (int i = 0; i < s.exhibits.length; i++)
          _LedgerRowV39(
            key: ValueKey<String>('v39-museums-exhibit-${s.exhibits[i].id}'),
            labelAr: s.exhibits[i].titleAr,
            noteAr:
                '${s.museumById(s.exhibits[i].museumId)!.nameAr} · '
                '${s.exhibits[i].hallAr} · '
                '${s.exhibits[i].category.labelAr} · وقت مقترح '
                '${sukoonFormatMinutesArV39(s.exhibits[i].suggestedMinutes)}',
            valueAr: s.exhibits[i].visited ? 'اتزارت' : 'لسه',
            palette: palette,
            valueAccent: s.exhibits[i].visited,
            showHairline: i < s.exhibits.length - 1,
            chips: <Widget>[
              _TapChipV39(
                key: ValueKey<String>('v39-museums-visit-${s.exhibits[i].id}'),
                labelAr: s.exhibits[i].visited
                    ? 'شيل علامة الزيارة'
                    : 'علّم إنها اتزارت',
                palette: palette,
                filled: !s.exhibits[i].visited,
                onTap: () => _event(
                  (s.exhibits[i].visited
                          ? controller.markUnvisited(s.exhibits[i].id)
                          : controller.markVisited(s.exhibits[i].id))
                      .labelAr,
                ),
              ),
            ],
          ),
        const SizedBox(height: 28),
        _SectionRuleV39(
          titleAr: 'تذاكر الدخول بموعد',
          trailingAr:
              'المسجلة ${sukoonFormatPiastresArV39(s.bookedTicketsTotalPiastres)}',
          palette: palette,
        ),
        const SizedBox(height: 8),
        if (s.tickets.isEmpty)
          Text(
            'مفيش تذاكر دخول مسجلة لسه.',
            style: SukoonTypeScaleV26.body(palette.ink).copyWith(height: 1.8),
          ),
        for (int i = 0; i < s.tickets.length; i++)
          _LedgerRowV39(
            key: ValueKey<String>('v39-museums-ticket-${s.tickets[i].id}'),
            labelAr:
                '${s.museumById(s.tickets[i].museumId)!.nameAr} · '
                '${s.tickets[i].dayLabelAr} الساعة '
                '${s.tickets[i].entryLabelAr}',
            noteAr:
                '${s.tickets[i].status.labelAr} · '
                '${sukoonFormatIntArV39(s.tickets[i].visitors)} زوار × '
                '${sukoonFormatPiastresArV39(s.tickets[i].pricePerVisitorPiastres)}',
            valueAr: sukoonFormatPiastresArV39(s.tickets[i].totalPiastres),
            palette: palette,
            valueAccent: s.tickets[i].isBooked,
            showHairline: i < s.tickets.length - 1,
            chips: <Widget>[
              _TapChipV39(
                key: ValueKey<String>('v39-museums-use-${s.tickets[i].id}'),
                labelAr: 'سجّل الاستخدام',
                palette: palette,
                filled: s.tickets[i].isBooked,
                onTap: () =>
                    _event(controller.useTicket(s.tickets[i].id).labelAr),
              ),
              _TapChipV39(
                key: ValueKey<String>('v39-museums-cancel-${s.tickets[i].id}'),
                labelAr: 'الغِ التذكرة',
                palette: palette,
                onTap: () =>
                    _event(controller.cancelTicket(s.tickets[i].id).labelAr),
              ),
            ],
          ),
        const SizedBox(height: 20),
        Text(
          sukoonMuseumsHonestyArV39,
          style: SukoonTypeScaleV26.body(palette.ink).copyWith(height: 1.8),
        ),
      ],
    );
  }
}
