// Sukoon UI v73 — practical depth: Arabic-first utilities, calm
// data widgets, and everyday app surfaces that were missing.
// Identity rules unchanged: one hue world, solid calm surfaces,
// one primary action, Arabic RTL first, no glow, no fake system
// bars (the phone owns its bars — see v72 edge file).
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../colors.dart';
import '../../divider.dart';
import '../../filled_button.dart';
import '../../icon_button.dart';
import '../../icons.dart';
import '../../list_tile.dart';
import '../../material.dart';
import '../../progress_indicator.dart';
import '../../slider.dart';
import '../../text_button.dart';

import '../v70/sukoon_composition_v70.dart';

TextStyle _t(double size, Color c, {FontWeight w = FontWeight.w700}) =>
    TextStyle(
      fontFamily: 'SukoonArabic',
      fontSize: size,
      fontWeight: w,
      color: c,
      height: 1.5,
    );

// ---------------------------------------------------------------------------
// Arabic text utilities
// ---------------------------------------------------------------------------

/// Arabic-Indic digits, pluralization, relative time, bidi helpers.
abstract final class SukoonArabicText {
  static const _digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

  /// `1234` -> `١٢٣٤`; leaves other characters untouched.
  static String digits(Object value) => value.toString().replaceAllMapped(
    RegExp(r'[0-9]'),
    (m) => _digits[int.parse(m[0]!)],
  );

  /// Grouped money: `48250` -> `٤٨٬٢٥٠` (Arabic thousands separator).
  static String money(num value, {int decimals = 0}) {
    final fixed = value.abs().toStringAsFixed(decimals);
    final parts = fixed.split('.');
    final intPart = parts[0];
    final buf = StringBuffer(value < 0 ? '−' : '');
    for (var i = 0; i < intPart.length; i++) {
      if (i > 0 && (intPart.length - i) % 3 == 0) buf.write('٬');
      buf.write(intPart[i]);
    }
    if (parts.length > 1) buf.write('٫${parts[1]}');
    return digits(buf.toString());
  }

  /// Correct Arabic plural form for [count]:
  /// one / two / few (3-10) / many (11-99) / other (100+).
  static String plural(
    int count, {
    required String one,
    required String two,
    required String few,
    required String many,
    String? other,
  }) {
    if (count == 1) return one;
    if (count == 2) return two;
    final mod = count % 100;
    if (mod >= 3 && mod <= 10) return few;
    if (mod >= 11 && mod <= 99) return many;
    return other ?? many;
  }

  /// `٣ رسائل` / `رسالة واحدة` style counted noun.
  static String counted(
    int count, {
    required String one,
    required String two,
    required String few,
    required String many,
  }) {
    if (count == 1) return one;
    if (count == 2) return two;
    return '${digits(count)} ${plural(count, one: one, two: two, few: few, many: many)}';
  }

  /// Calm Arabic relative time: `الآن`، `قبل ٥ دقائق`، `قبل ساعتين`،
  /// `أمس`، `قبل ٣ أيام`، then a plain date.
  static String relativeTime(DateTime time, {DateTime? now}) {
    final diff = (now ?? DateTime.now()).difference(time);
    if (diff.inSeconds < 45) return 'الآن';
    if (diff.inMinutes < 60) {
      return 'قبل ${counted(diff.inMinutes, one: 'دقيقة', two: 'دقيقتين', few: 'دقائق', many: 'دقيقة')}';
    }
    if (diff.inHours < 24) {
      return 'قبل ${counted(diff.inHours, one: 'ساعة', two: 'ساعتين', few: 'ساعات', many: 'ساعة')}';
    }
    if (diff.inDays == 1) return 'أمس';
    if (diff.inDays < 30) {
      return 'قبل ${counted(diff.inDays, one: 'يوم', two: 'يومين', few: 'أيام', many: 'يومًا')}';
    }
    return '${digits(time.day)}/${digits(time.month)}/${digits(time.year)}';
  }

  /// True when the first strong character is Arabic/Hebrew (RTL).
  static bool isRtl(String text) {
    for (final rune in text.runes) {
      if ((rune >= 0x0590 && rune <= 0x08FF) ||
          (rune >= 0xFB1D && rune <= 0xFDFF)) {
        return true;
      }
      if ((rune >= 0x41 && rune <= 0x5A) || (rune >= 0x61 && rune <= 0x7A)) {
        return false;
      }
    }
    return false;
  }

  /// Egyptian mobile formatting: `01001234567` -> `٠١٠٠ ١٢٣ ٤٥٦٧`.
  static String egyptianPhone(String raw) {
    final d = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (d.length != 11) return digits(d);
    return digits(
      '${d.substring(0, 4)} ${d.substring(4, 7)} ${d.substring(7)}',
    );
  }
}

// ---------------------------------------------------------------------------
// Validators (Arabic messages, real checksums)
// ---------------------------------------------------------------------------

/// Field validators returning Arabic error text or null when valid.
abstract final class SukoonValidators {
  static String? required(String? v, [String label = 'هذا الحقل']) =>
      (v == null || v.trim().isEmpty) ? '$label مطلوب' : null;

  static String? email(String? v) {
    if (v == null || v.trim().isEmpty) return 'البريد الإلكتروني مطلوب';
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$').hasMatch(v.trim());
    return ok ? null : 'اكتب بريدًا إلكترونيًا صحيحًا';
  }

  /// Egyptian mobile: 010/011/012/015 + 8 digits.
  static String? egyptianMobile(String? v) {
    final d = (v ?? '').replaceAll(RegExp(r'[^0-9]'), '');
    final ok = RegExp(r'^01[0125][0-9]{8}$').hasMatch(d);
    return ok ? null : 'اكتب رقم موبايل مصري صحيح (١١ رقمًا)';
  }

  /// Saudi mobile: 05 + 8 digits (or +9665...).
  static String? saudiMobile(String? v) {
    var d = (v ?? '').replaceAll(RegExp(r'[^0-9]'), '');
    if (d.startsWith('966')) d = '0${d.substring(3)}';
    final ok = RegExp(r'^05[0-9]{8}$').hasMatch(d);
    return ok ? null : 'اكتب رقم جوال سعودي صحيح';
  }

  /// IBAN with real mod-97 checksum.
  static bool isValidIban(String raw) {
    final s = raw.replaceAll(RegExp(r'\s'), '').toUpperCase();
    if (!RegExp(r'^[A-Z]{2}[0-9]{2}[A-Z0-9]{11,30}$').hasMatch(s)) {
      return false;
    }
    final rearranged = s.substring(4) + s.substring(0, 4);
    var remainder = 0;
    for (final ch in rearranged.split('')) {
      final code = ch.codeUnitAt(0);
      final digits = (code >= 48 && code <= 57)
          ? ch
          : (code - 55).toString(); // A=10 ... Z=35
      for (final d in digits.split('')) {
        remainder = (remainder * 10 + int.parse(d)) % 97;
      }
    }
    return remainder == 1;
  }

  static String? iban(String? v) =>
      isValidIban(v ?? '') ? null : 'رقم IBAN غير صحيح، راجع الأرقام';

  /// Payment card with real Luhn checksum; returns brand name.
  static String? cardBrand(String raw) {
    final d = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (d.startsWith('4')) return 'Visa';
    if (RegExp(r'^5[1-5]').hasMatch(d) || RegExp(r'^2[2-7]').hasMatch(d)) {
      return 'Mastercard';
    }
    if (RegExp(r'^3[47]').hasMatch(d)) return 'Amex';
    if (d.startsWith('6')) return 'Discover';
    if (d.startsWith('5078') || d.startsWith('5888')) return 'mada';
    return null;
  }

  static bool isValidCard(String raw) {
    final d = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (d.length < 13 || d.length > 19) return false;
    var sum = 0;
    var doubleIt = false;
    for (var i = d.length - 1; i >= 0; i--) {
      var n = int.parse(d[i]);
      if (doubleIt) {
        n *= 2;
        if (n > 9) n -= 9;
      }
      sum += n;
      doubleIt = !doubleIt;
    }
    return sum % 10 == 0;
  }

  static String? card(String? v) =>
      isValidCard(v ?? '') ? null : 'رقم البطاقة غير صحيح';

  /// Egyptian national ID: 14 digits, century + birthdate sanity.
  static bool isValidEgyptianNationalId(String raw) {
    final d = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (!RegExp(r'^[23][0-9]{13}$').hasMatch(d)) return false;
    final month = int.parse(d.substring(3, 5));
    final day = int.parse(d.substring(5, 7));
    return month >= 1 && month <= 12 && day >= 1 && day <= 31;
  }

  static String? egyptianNationalId(String? v) =>
      isValidEgyptianNationalId(v ?? '')
      ? null
      : 'الرقم القومي ١٤ رقمًا، راجعه';
}

// ---------------------------------------------------------------------------
// Async helpers: result, debounce, retry, TTL cache
// ---------------------------------------------------------------------------

/// Typed success/failure instead of thrown strings.
sealed class SukoonResult<T> {
  const SukoonResult();
  bool get isOk => this is SukoonOk<T>;
  T? get valueOrNull => switch (this) {
    SukoonOk<T>(:final value) => value,
    SukoonErr<T>() => null,
  };
  String? get errorOrNull => switch (this) {
    SukoonOk<T>() => null,
    SukoonErr<T>(:final message) => message,
  };
  SukoonResult<R> map<R>(R Function(T) f) => switch (this) {
    SukoonOk<T>(:final value) => SukoonOk(f(value)),
    SukoonErr<T>(:final message) => SukoonErr(message),
  };
}

final class SukoonOk<T> extends SukoonResult<T> {
  const SukoonOk(this.value);
  final T value;
}

final class SukoonErr<T> extends SukoonResult<T> {
  const SukoonErr(this.message);
  final String message;
}

/// Debounce for search fields etc. Cancel on dispose.
class SukoonDebouncer {
  SukoonDebouncer([this.delay = const Duration(milliseconds: 350)]);
  final Duration delay;
  Timer? _timer;
  void run(void Function() action) {
    _timer?.cancel();
    _timer = Timer(delay, action);
  }

  void cancel() => _timer?.cancel();
}

/// Retry with calm exponential backoff (never hammer a server).
Future<T> sukoonRetry<T>(
  Future<T> Function() task, {
  int attempts = 3,
  Duration baseDelay = const Duration(milliseconds: 400),
  bool Function(Object error)? retryIf,
}) async {
  Object? last;
  for (var i = 0; i < attempts; i++) {
    try {
      return await task();
    } catch (e) {
      last = e;
      if (i == attempts - 1 || (retryIf != null && !retryIf(e))) rethrow;
      await Future<void>.delayed(baseDelay * (1 << i));
    }
  }
  throw last!;
}

/// Tiny in-memory TTL cache with stale-while-revalidate support.
class SukoonTtlCache<K, V> {
  SukoonTtlCache({this.ttl = const Duration(minutes: 5)});
  final Duration ttl;
  final _store = <K, (V, DateTime)>{};

  V? get(K key) {
    final hit = _store[key];
    if (hit == null) return null;
    if (DateTime.now().difference(hit.$2) > ttl) {
      _store.remove(key);
      return null;
    }
    return hit.$1;
  }

  void put(K key, V value) => _store[key] = (value, DateTime.now());
  void invalidate([K? key]) =>
      key == null ? _store.clear() : _store.remove(key);

  Future<V> fetch(K key, Future<V> Function() loader) async {
    final hit = get(key);
    if (hit != null) return hit;
    final value = await loader();
    put(key, value);
    return value;
  }
}

// ---------------------------------------------------------------------------
// Hijri date (tabular calendar), zakat, qibla bearing
// ---------------------------------------------------------------------------

/// Tabular (arithmetic) Hijri date. Note: official month starts
/// follow moon sighting/Umm al-Qura and can differ by a day; hosts
/// that need official dates should inject them.
class SukoonHijriDate {
  const SukoonHijriDate(this.year, this.month, this.day);
  final int year;
  final int month;
  final int day;

  static const monthNames = [
    'محرم',
    'صفر',
    'ربيع الأول',
    'ربيع الآخر',
    'جمادى الأولى',
    'جمادى الآخرة',
    'رجب',
    'شعبان',
    'رمضان',
    'شوال',
    'ذو القعدة',
    'ذو الحجة',
  ];

  factory SukoonHijriDate.fromGregorian(DateTime date) {
    // Julian day number, then arithmetic Islamic calendar.
    final a = (14 - date.month) ~/ 12;
    final y = date.year + 4800 - a;
    final m = date.month + 12 * a - 3;
    final jdn =
        date.day +
        ((153 * m + 2) ~/ 5) +
        365 * y +
        y ~/ 4 -
        y ~/ 100 +
        y ~/ 400 -
        32045;
    var l = jdn - 1948440 + 10632;
    final n = (l - 1) ~/ 10631;
    l = l - 10631 * n + 354;
    final j =
        ((10985 - l) ~/ 5316) * ((50 * l) ~/ 17719) +
        (l ~/ 5670) * ((43 * l) ~/ 15238);
    l =
        l -
        ((30 - j) ~/ 15) * ((17719 * j) ~/ 50) -
        (j ~/ 16) * ((15238 * j) ~/ 43) +
        29;
    final month = (24 * l) ~/ 709;
    final day = l - (709 * month) ~/ 24;
    final year = 30 * n + j - 30;
    return SukoonHijriDate(year, month, day);
  }

  String get label =>
      '${SukoonArabicText.digits(day)} ${monthNames[month - 1]} ${SukoonArabicText.digits(year)} هـ';

  @override
  String toString() => label;
}

/// Zakat on money: 2.5% above nisab (85g gold equivalent).
abstract final class SukoonZakat {
  static const rate = 0.025;
  static const nisabGoldGrams = 85.0;

  /// [goldPricePerGram] in the same currency as [wealth].
  static double nisab(double goldPricePerGram) =>
      nisabGoldGrams * goldPricePerGram;

  static bool isDue({
    required double wealth,
    required double goldPricePerGram,
  }) => wealth >= nisab(goldPricePerGram);

  static double amount({
    required double wealth,
    required double goldPricePerGram,
  }) => isDue(wealth: wealth, goldPricePerGram: goldPricePerGram)
      ? wealth * rate
      : 0;
}

/// Qibla bearing (degrees from true north) from any lat/lng —
/// great-circle initial bearing to the Kaaba. Pure math, offline.
double sukoonQiblaBearing(double latitude, double longitude) {
  const kaabaLat = 21.4225 * math.pi / 180;
  const kaabaLng = 39.8262 * math.pi / 180;
  final lat = latitude * math.pi / 180;
  final dLng = kaabaLng - longitude * math.pi / 180;
  final y = math.sin(dLng);
  final x = math.cos(lat) * math.tan(kaabaLat) - math.sin(lat) * math.cos(dLng);
  var bearing = math.atan2(y, x) * 180 / math.pi;
  if (bearing < 0) bearing += 360;
  return bearing;
}

/// Debt payoff plan: months + total interest for a fixed payment.
class SukoonDebtPlan {
  const SukoonDebtPlan({
    required this.months,
    required this.totalInterest,
    required this.neverPaysOff,
  });
  final int months;
  final double totalInterest;
  final bool neverPaysOff;

  factory SukoonDebtPlan.compute({
    required double balance,
    required double monthlyPayment,
    double annualRatePercent = 0,
  }) {
    if (monthlyPayment <= 0) {
      return const SukoonDebtPlan(
        months: 0,
        totalInterest: 0,
        neverPaysOff: true,
      );
    }
    var remaining = balance;
    var interest = 0.0;
    var months = 0;
    final monthlyRate = annualRatePercent / 100 / 12;
    while (remaining > 0 && months < 1200) {
      final monthInterest = remaining * monthlyRate;
      if (monthlyPayment <= monthInterest) {
        return SukoonDebtPlan(
          months: months,
          totalInterest: interest,
          neverPaysOff: true,
        );
      }
      interest += monthInterest;
      remaining = remaining + monthInterest - monthlyPayment;
      months++;
    }
    return SukoonDebtPlan(
      months: months,
      totalInterest: interest,
      neverPaysOff: false,
    );
  }
}

/// Strong password generator (uses Random.secure).
String sukoonGeneratePassword({int length = 16, bool symbols = true}) {
  const lower = 'abcdefghijkmnpqrstuvwxyz';
  const upper = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
  const digits = '23456789';
  const syms = '!@#\$%^&*-_=+';
  final pool = lower + upper + digits + (symbols ? syms : '');
  final rng = math.Random.secure();
  final chars = <String>[
    lower[rng.nextInt(lower.length)],
    upper[rng.nextInt(upper.length)],
    digits[rng.nextInt(digits.length)],
    if (symbols) syms[rng.nextInt(syms.length)],
  ];
  while (chars.length < length) {
    chars.add(pool[rng.nextInt(pool.length)]);
  }
  chars.shuffle(rng);
  return chars.join();
}

/// Deep-link parsing: `sukoon://product/42?ref=share` -> parts.
class SukoonDeepLink {
  const SukoonDeepLink({
    required this.scheme,
    required this.host,
    required this.segments,
    required this.query,
  });
  final String scheme;
  final String host;
  final List<String> segments;
  final Map<String, String> query;

  static SukoonDeepLink? parse(String raw) {
    final uri = Uri.tryParse(raw.trim());
    if (uri == null || uri.scheme.isEmpty) return null;
    return SukoonDeepLink(
      scheme: uri.scheme,
      host: uri.host,
      segments: uri.pathSegments.where((s) => s.isNotEmpty).toList(),
      query: uri.queryParameters,
    );
  }

  String? get id => segments.isEmpty ? null : segments.last;
}

// ---------------------------------------------------------------------------
// Calm data widgets
// ---------------------------------------------------------------------------

/// Infinite-scroll list with calm loading/end/error footers.
/// [loadMore] returns false when there are no more pages.
class SukoonInfiniteList<T> extends StatefulWidget {
  const SukoonInfiniteList({
    super.key,
    required this.items,
    required this.itemBuilder,
    required this.loadMore,
    this.world = SukoonHueWorld.sage,
    this.padding = const EdgeInsets.fromLTRB(22, 16, 22, 40),
  });
  final List<T> items;
  final Widget Function(BuildContext, T, int) itemBuilder;
  final Future<bool> Function() loadMore;
  final SukoonHueWorld world;
  final EdgeInsets padding;

  @override
  State<SukoonInfiniteList<T>> createState() => _SukoonInfiniteListState<T>();
}

class _SukoonInfiniteListState<T> extends State<SukoonInfiniteList<T>> {
  bool _loading = false;
  bool _ended = false;
  bool _failed = false;

  Future<void> _more() async {
    if (_loading || _ended) return;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final hasMore = await widget.loadMore();
      if (!mounted) return;
      setState(() {
        _loading = false;
        _ended = !hasMore;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.world;
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.metrics.pixels > n.metrics.maxScrollExtent - 320) _more();
        return false;
      },
      child: ListView.builder(
        padding: widget.padding,
        itemCount: widget.items.length + 1,
        itemBuilder: (context, i) {
          if (i < widget.items.length) {
            return widget.itemBuilder(context, widget.items[i], i);
          }
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 22),
            child: Center(
              child: _loading
                  ? SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: w.primary,
                      ),
                    )
                  : _failed
                  ? TextButton(
                      onPressed: _more,
                      child: Text(
                        'حصلت مشكلة، حاول تاني',
                        style: _t(14, w.primary, w: FontWeight.w800),
                      ),
                    )
                  : _ended && widget.items.isNotEmpty
                  ? Text('وصلت للنهاية', style: _t(13, w.muted))
                  : const SizedBox.shrink(),
            ),
          );
        },
      ),
    );
  }
}

/// Master-detail split that collapses calmly on phones.
class SukoonSplitView extends StatelessWidget {
  const SukoonSplitView({
    super.key,
    required this.master,
    required this.detail,
    this.breakpoint = 760,
    this.masterWidth = 340,
    this.world = SukoonHueWorld.sage,
  });
  final Widget master;
  final Widget detail;
  final double breakpoint;
  final double masterWidth;
  final SukoonHueWorld world;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth < breakpoint) return detail;
        return Row(
          children: [
            SizedBox(width: masterWidth, child: master),
            VerticalDivider(width: 1, color: world.tintDeep),
            Expanded(child: detail),
          ],
        );
      },
    );
  }
}

/// Catches build errors and shows a calm Arabic fallback instead
/// of the red screen. Wrap risky subtrees (charts, webviews...).
class SukoonErrorBoundary extends StatefulWidget {
  const SukoonErrorBoundary({
    super.key,
    required this.child,
    this.world = SukoonHueWorld.sage,
    this.onRetry,
  });
  final Widget child;
  final SukoonHueWorld world;
  final VoidCallback? onRetry;

  @override
  State<SukoonErrorBoundary> createState() => _SukoonErrorBoundaryState();
}

class _SukoonErrorBoundaryState extends State<SukoonErrorBoundary> {
  Object? _error;
  FlutterExceptionHandler? _previous;

  @override
  void initState() {
    super.initState();
    _previous = FlutterError.onError;
    FlutterError.onError = (details) {
      if (mounted && _error == null) {
        setState(() => _error = details.exception);
      }
      _previous?.call(details);
    };
  }

  @override
  void dispose() {
    FlutterError.onError = _previous;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_error == null) return widget.child;
    final w = widget.world;
    return Material(
      color: w.background,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: w.seed,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'حصلت مشكلة صغيرة',
                style: _t(20, w.ink, w: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                'باقي التطبيق شغال عادي. جرّب تاني.',
                style: _t(14, w.muted),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: w.primary,
                  foregroundColor: w.onPrimary,
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 26,
                    vertical: 13,
                  ),
                ),
                onPressed: () {
                  setState(() => _error = null);
                  widget.onRetry?.call();
                },
                child: Text(
                  'حاول تاني',
                  style: _t(15, w.onPrimary, w: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Read-only value with one-tap copy + island-style confirmation.
class SukoonCopyField extends StatelessWidget {
  const SukoonCopyField({
    super.key,
    required this.label,
    required this.value,
    this.world = SukoonHueWorld.sage,
    this.onCopied,
  });
  final String label;
  final String value;
  final SukoonHueWorld world;
  final VoidCallback? onCopied;

  @override
  Widget build(BuildContext context) {
    final w = world;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 10, 14),
      decoration: BoxDecoration(
        color: w.tint.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: _t(12.5, w.muted)),
                const SizedBox(height: 2),
                Text(value, style: _t(16, w.ink, w: FontWeight.w800)),
              ],
            ),
          ),
          IconButton(
            tooltip: 'نسخ',
            icon: Icon(Icons.copy_rounded, color: w.primary, size: 20),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: value));
              onCopied?.call();
            },
          ),
        ],
      ),
    );
  }
}

/// OTP resend countdown button (calm, Arabic numerals).
class SukoonResendCodeButton extends StatefulWidget {
  const SukoonResendCodeButton({
    super.key,
    required this.onResend,
    this.seconds = 30,
    this.world = SukoonHueWorld.sage,
  });
  final VoidCallback onResend;
  final int seconds;
  final SukoonHueWorld world;

  @override
  State<SukoonResendCodeButton> createState() => _SukoonResendCodeButtonState();
}

class _SukoonResendCodeButtonState extends State<SukoonResendCodeButton> {
  late int _left = widget.seconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _left--);
      if (_left <= 0) t.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.world;
    if (_left > 0) {
      return Text(
        'إعادة الإرسال بعد ${SukoonArabicText.digits(_left)} ثانية',
        style: _t(13.5, w.muted),
      );
    }
    return TextButton(
      onPressed: () {
        widget.onResend();
        setState(() => _left = widget.seconds);
        _start();
      },
      child: Text(
        'إعادة إرسال الكود',
        style: _t(14, w.primary, w: FontWeight.w800),
      ),
    );
  }
}

/// File upload field with calm states (idle/uploading/done/error).
enum SukoonUploadState { idle, uploading, done, error }

class SukoonFileUploadField extends StatelessWidget {
  const SukoonFileUploadField({
    super.key,
    required this.label,
    this.fileName,
    this.state = SukoonUploadState.idle,
    this.progress = 0,
    this.onPick,
    this.onRemove,
    this.world = SukoonHueWorld.sage,
  });
  final String label;
  final String? fileName;
  final SukoonUploadState state;
  final double progress;
  final VoidCallback? onPick;
  final VoidCallback? onRemove;
  final SukoonHueWorld world;

  @override
  Widget build(BuildContext context) {
    final w = world;
    final (icon, sub) = switch (state) {
      SukoonUploadState.idle => (Icons.upload_file_rounded, 'اضغط لاختيار ملف'),
      SukoonUploadState.uploading => (
        Icons.cloud_upload_rounded,
        'بيترفع ${SukoonArabicText.digits((progress * 100).round())}٪',
      ),
      SukoonUploadState.done => (Icons.check_circle_rounded, 'اترفع بنجاح'),
      SukoonUploadState.error => (Icons.error_rounded, 'فشل الرفع، حاول تاني'),
    };
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: state == SukoonUploadState.uploading ? null : onPick,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: w.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: w.tintDeep),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: w.primary, size: 26),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fileName ?? label,
                        style: _t(15.5, w.ink, w: FontWeight.w800),
                      ),
                      Text(sub, style: _t(13, w.muted)),
                    ],
                  ),
                ),
                if (fileName != null && onRemove != null)
                  IconButton(
                    tooltip: 'حذف',
                    icon: Icon(Icons.close_rounded, color: w.muted, size: 20),
                    onPressed: onRemove,
                  ),
              ],
            ),
            if (state == SukoonUploadState.uploading) ...[
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: progress.clamp(0, 1),
                  minHeight: 6,
                  backgroundColor: w.tint,
                  color: w.primary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Poll with animated result bars after voting.
class SukoonPoll extends StatefulWidget {
  const SukoonPoll({
    super.key,
    required this.question,
    required this.options,
    required this.votes,
    this.onVote,
    this.world = SukoonHueWorld.sage,
  });
  final String question;
  final List<String> options;
  final List<int> votes;
  final void Function(int index)? onVote;
  final SukoonHueWorld world;

  @override
  State<SukoonPoll> createState() => _SukoonPollState();
}

class _SukoonPollState extends State<SukoonPoll> {
  int? _picked;

  @override
  Widget build(BuildContext context) {
    final w = widget.world;
    final total =
        widget.votes.fold<int>(0, (a, b) => a + b) + (_picked == null ? 0 : 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.question, style: _t(18, w.ink, w: FontWeight.w800)),
        const SizedBox(height: 14),
        for (var i = 0; i < widget.options.length; i++) ...[
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _picked == null
                ? () {
                    setState(() => _picked = i);
                    widget.onVote?.call(i);
                  }
                : null,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: w.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: _picked == i ? w.primary : w.tintDeep,
                  width: _picked == i ? 1.6 : 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(widget.options[i], style: _t(15, w.ink)),
                      ),
                      if (_picked != null)
                        Text(
                          '${SukoonArabicText.digits(total == 0 ? 0 : ((widget.votes[i] + (_picked == i ? 1 : 0)) * 100 / total).round())}٪',
                          style: _t(14, w.primary, w: FontWeight.w800),
                        ),
                    ],
                  ),
                  if (_picked != null) ...[
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: total == 0
                            ? 0
                            : (widget.votes[i] + (_picked == i ? 1 : 0)) /
                                  total,
                        minHeight: 6,
                        backgroundColor: w.tint,
                        color: w.primary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
        if (_picked != null)
          Text(
            '${SukoonArabicText.counted(total, one: 'صوت واحد', two: 'صوتان', few: 'أصوات', many: 'صوتًا')}',
            style: _t(12.5, w.muted),
          ),
      ],
    );
  }
}

/// Leaderboard ledger (rank, name, points) — editorial, no podium slop.
class SukoonLeaderboard extends StatelessWidget {
  const SukoonLeaderboard({
    super.key,
    required this.entries,
    this.world = SukoonHueWorld.sage,
  });
  final List<(String name, int points)> entries;
  final SukoonHueWorld world;

  @override
  Widget build(BuildContext context) {
    final w = world;
    final sorted = [...entries]..sort((a, b) => b.$2.compareTo(a.$2));
    return Column(
      children: [
        for (var i = 0; i < sorted.length; i++) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == 0 ? w.seed : w.tint,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    SukoonArabicText.digits(i + 1),
                    style: _t(
                      14,
                      i == 0 ? Colors.white : w.ink,
                      w: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    sorted[i].$1,
                    style: _t(16, w.ink, w: FontWeight.w700),
                  ),
                ),
                Text(
                  '${SukoonArabicText.money(sorted[i].$2)} نقطة',
                  style: _t(14, w.primary, w: FontWeight.w800),
                ),
              ],
            ),
          ),
          if (i < sorted.length - 1)
            Divider(height: 1, color: w.tintDeep.withValues(alpha: 0.6)),
        ],
      ],
    );
  }
}

/// Notification inbox grouped by day with unread seed dots.
class SukoonNotificationInbox extends StatelessWidget {
  const SukoonNotificationInbox({
    super.key,
    required this.groups,
    this.world = SukoonHueWorld.sage,
    this.onTap,
  });

  /// (day label, [(title, subtitle, unread)])
  final List<(String, List<(String, String, bool)>)> groups;
  final SukoonHueWorld world;
  final void Function(String title)? onTap;

  @override
  Widget build(BuildContext context) {
    final w = world;
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 40),
      children: [
        for (final (day, items) in groups) ...[
          Padding(
            padding: const EdgeInsets.only(top: 18, bottom: 6),
            child: Text(day, style: _t(14, w.muted, w: FontWeight.w800)),
          ),
          for (final (title, sub, unread) in items)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 9,
                height: 9,
                margin: const EdgeInsets.only(top: 8),
                decoration: BoxDecoration(
                  color: unread ? w.seed : w.tintDeep,
                  shape: BoxShape.circle,
                ),
              ),
              title: Text(
                title,
                style: _t(
                  15.5,
                  w.ink,
                  w: unread ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
              subtitle: Text(sub, style: _t(13, w.muted)),
              onTap: () => onTap?.call(title),
            ),
        ],
      ],
    );
  }
}

/// Savings goal ring with calm ledger caption.
class SukoonSavingsGoal extends StatelessWidget {
  const SukoonSavingsGoal({
    super.key,
    required this.title,
    required this.saved,
    required this.target,
    this.currency = 'ج.م',
    this.world = SukoonHueWorld.sage,
  });
  final String title;
  final double saved;
  final double target;
  final String currency;
  final SukoonHueWorld world;

  @override
  Widget build(BuildContext context) {
    final w = world;
    final ratio = target <= 0 ? 0.0 : (saved / target).clamp(0.0, 1.0);
    return Row(
      children: [
        SizedBox(
          width: 92,
          height: 92,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(
                value: ratio,
                strokeWidth: 9,
                backgroundColor: w.tint,
                color: w.primary,
              ),
              Text(
                '${SukoonArabicText.digits((ratio * 100).round())}٪',
                style: _t(17, w.ink, w: FontWeight.w800),
              ),
            ],
          ),
        ),
        const SizedBox(width: 18),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: _t(17, w.ink, w: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(
                'وفّرت ${SukoonArabicText.money(saved)} من ${SukoonArabicText.money(target)} $currency',
                style: _t(13.5, w.muted),
              ),
              Text(
                'باقي ${SukoonArabicText.money(math.max(0, target - saved))} $currency',
                style: _t(13.5, w.primary, w: FontWeight.w800),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Receipt/invoice ledger with dotted leaders and total.
class SukoonReceipt extends StatelessWidget {
  const SukoonReceipt({
    super.key,
    required this.title,
    required this.lines,
    this.currency = 'ج.م',
    this.world = SukoonHueWorld.sage,
  });
  final String title;
  final List<(String, double)> lines;
  final String currency;
  final SukoonHueWorld world;

  @override
  Widget build(BuildContext context) {
    final w = world;
    final total = lines.fold<double>(0, (a, l) => a + l.$2);
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: w.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: w.tintDeep),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: _t(19, w.ink, w: FontWeight.w800)),
          const SizedBox(height: 14),
          for (final (name, amount) in lines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Text(name, style: _t(14.5, w.ink)),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: CustomPaint(
                        size: const Size(double.infinity, 2),
                        painter: _DottedLeader(w.tintDeep),
                      ),
                    ),
                  ),
                  Text(
                    SukoonArabicText.money(amount, decimals: 2),
                    style: _t(14.5, w.ink, w: FontWeight.w700),
                  ),
                ],
              ),
            ),
          Divider(height: 28, color: w.tintDeep),
          Row(
            children: [
              Text('الإجمالي', style: _t(16, w.ink, w: FontWeight.w800)),
              const Spacer(),
              Text(
                '${SukoonArabicText.money(total, decimals: 2)} $currency',
                style: _t(18, w.primary, w: FontWeight.w800),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DottedLeader extends CustomPainter {
  _DottedLeader(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var x = 0.0; x < size.width; x += 7) {
      canvas.drawCircle(Offset(x, 1), 1.1, paint);
    }
  }

  @override
  bool shouldRepaint(_DottedLeader old) => old.color != color;
}

/// What's-new sheet content (version notes, calm ledger).
class SukoonWhatsNew extends StatelessWidget {
  const SukoonWhatsNew({
    super.key,
    required this.version,
    required this.notes,
    this.world = SukoonHueWorld.sage,
  });
  final String version;
  final List<String> notes;
  final SukoonHueWorld world;

  @override
  Widget build(BuildContext context) {
    final w = world;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'إيه الجديد في $version؟',
          style: _t(21, w.ink, w: FontWeight.w800),
        ),
        const SizedBox(height: 14),
        for (final note in notes)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(top: 8),
                  decoration: BoxDecoration(
                    color: w.seed,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(note, style: _t(15, w.ink))),
              ],
            ),
          ),
      ],
    );
  }
}

/// App-update banner (one action, dismissible, no nagging colors).
class SukoonUpdateBanner extends StatelessWidget {
  const SukoonUpdateBanner({
    super.key,
    required this.message,
    required this.onUpdate,
    this.onDismiss,
    this.world = SukoonHueWorld.sage,
  });
  final String message;
  final VoidCallback onUpdate;
  final VoidCallback? onDismiss;
  final SukoonHueWorld world;

  @override
  Widget build(BuildContext context) {
    final w = world;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 12, 14),
      decoration: BoxDecoration(
        color: w.tint.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(Icons.system_update_rounded, color: w.primary, size: 24),
          const SizedBox(width: 12),
          Expanded(child: Text(message, style: _t(14.5, w.ink))),
          TextButton(
            onPressed: onUpdate,
            child: Text(
              'حدّث دلوقتي',
              style: _t(14, w.primary, w: FontWeight.w800),
            ),
          ),
          if (onDismiss != null)
            IconButton(
              tooltip: 'إغلاق',
              icon: Icon(Icons.close_rounded, color: w.muted, size: 19),
              onPressed: onDismiss,
            ),
        ],
      ),
    );
  }
}

/// Offline queue indicator: pending actions waiting for connection.
class SukoonOfflineQueueBadge extends StatelessWidget {
  const SukoonOfflineQueueBadge({
    super.key,
    required this.pending,
    this.world = SukoonHueWorld.sage,
  });
  final int pending;
  final SukoonHueWorld world;

  @override
  Widget build(BuildContext context) {
    if (pending <= 0) return const SizedBox.shrink();
    final w = world;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: w.ink,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.cloud_off_rounded, color: w.background, size: 17),
          const SizedBox(width: 8),
          Text(
            '${SukoonArabicText.counted(pending, one: 'إجراء واحد', two: 'إجراءان', few: 'إجراءات', many: 'إجراءً')} في الانتظار',
            style: _t(13, w.background, w: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

/// Prayer-times ledger UI. Times are supplied by the host (official
/// source); Sukoon does not invent religious times.
class SukoonPrayerTimes extends StatelessWidget {
  const SukoonPrayerTimes({
    super.key,
    required this.times,
    this.nextIndex,
    this.world = SukoonHueWorld.sage,
  });

  /// (name, time label) e.g. ('الفجر', '٥:١٢ ص').
  final List<(String, String)> times;
  final int? nextIndex;
  final SukoonHueWorld world;

  @override
  Widget build(BuildContext context) {
    final w = world;
    return Column(
      children: [
        for (var i = 0; i < times.length; i++)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              color: i == nextIndex ? w.primary : w.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: i == nextIndex ? w.primary : w.tintDeep,
              ),
            ),
            child: Row(
              children: [
                if (i == nextIndex) ...[
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: w.seed,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Text(
                    times[i].$1,
                    style: _t(
                      16,
                      i == nextIndex ? w.onPrimary : w.ink,
                      w: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  times[i].$2,
                  style: _t(
                    15,
                    i == nextIndex ? w.onPrimary : w.muted,
                    w: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Zakat calculator card (money + gold price -> due amount).
class SukoonZakatCard extends StatefulWidget {
  const SukoonZakatCard({
    super.key,
    this.initialWealth = 250000,
    this.goldPricePerGram = 4200,
    this.currency = 'ج.م',
    this.world = SukoonHueWorld.sage,
  });
  final double initialWealth;
  final double goldPricePerGram;
  final String currency;
  final SukoonHueWorld world;

  @override
  State<SukoonZakatCard> createState() => _SukoonZakatCardState();
}

class _SukoonZakatCardState extends State<SukoonZakatCard> {
  late double _wealth = widget.initialWealth;

  @override
  Widget build(BuildContext context) {
    final w = widget.world;
    final due = SukoonZakat.amount(
      wealth: _wealth,
      goldPricePerGram: widget.goldPricePerGram,
    );
    final nisab = SukoonZakat.nisab(widget.goldPricePerGram);
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: w.surface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: w.tintDeep),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('حاسبة الزكاة', style: _t(20, w.ink, w: FontWeight.w800)),
          const SizedBox(height: 6),
          Text(
            'النصاب ${SukoonArabicText.money(nisab)} ${widget.currency} (٨٥ جرام ذهب)',
            style: _t(13.5, w.muted),
          ),
          const SizedBox(height: 18),
          Text('المال الخاضع للزكاة', style: _t(13.5, w.muted)),
          Text(
            '${SukoonArabicText.money(_wealth)} ${widget.currency}',
            style: _t(30, w.ink, w: FontWeight.w800),
          ),
          Slider(
            value: _wealth.clamp(0, 1000000),
            max: 1000000,
            activeColor: w.primary,
            inactiveColor: w.tint,
            onChanged: (v) => setState(() => _wealth = v),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                due > 0 ? 'الزكاة المستحقة' : 'أقل من النصاب',
                style: _t(15, w.ink, w: FontWeight.w700),
              ),
              const Spacer(),
              Text(
                '${SukoonArabicText.money(due)} ${widget.currency}',
                style: _t(20, w.primary, w: FontWeight.w800),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Session timeout guard: calls [onTimeout] after inactivity.
class SukoonSessionGuard extends StatefulWidget {
  const SukoonSessionGuard({
    super.key,
    required this.child,
    required this.onTimeout,
    this.timeout = const Duration(minutes: 15),
  });
  final Widget child;
  final VoidCallback onTimeout;
  final Duration timeout;

  @override
  State<SukoonSessionGuard> createState() => _SukoonSessionGuardState();
}

class _SukoonSessionGuardState extends State<SukoonSessionGuard> {
  Timer? _timer;

  void _reset() {
    _timer?.cancel();
    _timer = Timer(widget.timeout, widget.onTimeout);
  }

  @override
  void initState() {
    super.initState();
    _reset();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(onPointerDown: (_) => _reset(), child: widget.child);
  }
}
