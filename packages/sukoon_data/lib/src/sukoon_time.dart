// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Time / number / money helpers (intl + timezone): Arabic relative
// time with correct plural forms («منذ ٥ دقائق», «منذ ساعتين»), Arabic-
// Indic digits, EGP/SAR/USD currency, and IANA timezone conversion
// (Africa/Cairo, Asia/Riyadh, …). All pure + unit-tested.

import 'package:intl/intl.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// أرقام عربية مشرقية — `123` → `١٢٣`.
String sukoonArabicDigits(String input) {
  const List<String> digits = <String>[
    '٠',
    '١',
    '٢',
    '٣',
    '٤',
    '٥',
    '٦',
    '٧',
    '٨',
    '٩',
  ];
  return input.replaceAllMapped(
    RegExp(r'[0-9]'),
    (Match m) => digits[int.parse(m.group(0)!)],
  );
}

/// أرقام لاتينية — `١٢٣` (and Eastern `۱۲۳`) → `123`. For OTP/phone input.
String sukoonLatinDigits(String input) {
  return input.replaceAllMapped(RegExp(r'[٠-٩۰-۹]'), (Match m) {
    final int code = m.group(0)!.codeUnitAt(0);
    final int value = code >= 0x06F0 ? code - 0x06F0 : code - 0x0660;
    return value.toString();
  });
}

// Arabic plural picker: 1 → one, 2 → two, 3–10 → few, 11+ → many.
String _arabicUnit(int n, String one, String two, String few, String many) {
  if (n == 1) return one;
  if (n == 2) return two;
  if (n >= 3 && n <= 10) return '$n $few';
  return '$n $many';
}

/// وقت نسبي بالعربية — Arabic (or English) relative time.
///
/// `sukoonRelativeTime(now.subtract(Duration(minutes: 5)))` →
/// «منذ ٥ دقائق». Future times read «بعد ساعة». [arabicDigits] switches
/// ٥ ↔ 5. English: `5 minutes ago` / `in 1 hour`.
String sukoonRelativeTime(
  DateTime time, {
  DateTime? now,
  String locale = 'ar',
  bool arabicDigits = true,
}) {
  final DateTime reference = now ?? DateTime.now();
  final Duration diff = reference.difference(time);
  final bool past = !diff.isNegative;
  final Duration abs = diff.abs();
  final bool ar = locale.startsWith('ar');

  String finish(String body) {
    final String text = ar
        ? (past ? 'منذ $body' : 'بعد $body')
        : (past ? '$body ago' : 'in $body');
    return ar && arabicDigits ? sukoonArabicDigits(text) : text;
  }

  if (abs.inSeconds < 45) return ar ? 'الآن' : 'now';
  if (abs.inMinutes < 60) {
    final int n = abs.inMinutes < 1 ? 1 : abs.inMinutes;
    return finish(
      ar
          ? _arabicUnit(n, 'دقيقة', 'دقيقتين', 'دقائق', 'دقيقة')
          : (n == 1 ? '1 minute' : '$n minutes'),
    );
  }
  if (abs.inHours < 24) {
    final int n = abs.inHours;
    return finish(
      ar
          ? _arabicUnit(n, 'ساعة', 'ساعتين', 'ساعات', 'ساعة')
          : (n == 1 ? '1 hour' : '$n hours'),
    );
  }
  if (abs.inDays < 7) {
    final int n = abs.inDays;
    return finish(
      ar
          ? _arabicUnit(n, 'يوم', 'يومين', 'أيام', 'يومًا')
          : (n == 1 ? '1 day' : '$n days'),
    );
  }
  if (abs.inDays < 30) {
    final int n = (abs.inDays / 7).floor();
    return finish(
      ar
          ? _arabicUnit(n, 'أسبوع', 'أسبوعين', 'أسابيع', 'أسبوعًا')
          : (n == 1 ? '1 week' : '$n weeks'),
    );
  }
  if (abs.inDays < 365) {
    final int n = (abs.inDays / 30).floor();
    return finish(
      ar
          ? _arabicUnit(n, 'شهر', 'شهرين', 'أشهر', 'شهرًا')
          : (n == 1 ? '1 month' : '$n months'),
    );
  }
  final int n = (abs.inDays / 365).floor();
  return finish(
    ar
        ? _arabicUnit(n, 'سنة', 'سنتين', 'سنوات', 'سنة')
        : (n == 1 ? '1 year' : '$n years'),
  );
}

/// تنسيق أرقام — grouped number, Arabic locale by default.
String sukoonFormatNumber(
  num value, {
  String locale = 'ar_EG',
  int decimalDigits = 0,
  bool arabicDigits = true,
}) {
  final String text = NumberFormat.decimalPatternDigits(
    locale: locale,
    decimalDigits: decimalDigits,
  ).format(value);
  // intl ar_EG already emits Arabic-Indic digits; normalize on request.
  return arabicDigits ? text : sukoonLatinDigits(text);
}

/// رقم مضغوط — `١٢ ألف` / `1.2M` style compact number.
String sukoonFormatCompact(num value, {String locale = 'ar_EG'}) =>
    NumberFormat.compact(locale: locale).format(value);

/// نسبة مئوية — `٠٫٤٢` → `٤٢٪`.
String sukoonFormatPercent(double fraction, {String locale = 'ar_EG'}) =>
    NumberFormat.percentPattern(locale).format(fraction);

/// عملات سكون — money formatting for the currencies Sukoon apps meet
/// most (EGP/SAR/USD first-class, any ISO code works).
abstract final class SukoonMoney {
  static const Map<String, String> _arabicSymbols = <String, String>{
    'EGP': 'ج.م',
    'SAR': 'ر.س',
    'AED': 'د.إ',
    'KWD': 'د.ك',
    'QAR': 'ر.ق',
    'USD': r'$',
    'EUR': '€',
  };

  static const Map<String, String> _latinSymbols = <String, String>{
    'USD': r'$',
    'EUR': '€',
    'GBP': '£',
  };

  static String _defaultLocale(String currency) => switch (currency) {
    'EGP' => 'ar_EG',
    'SAR' => 'ar_SA',
    'AED' => 'ar_AE',
    'KWD' => 'ar_KW',
    'QAR' => 'ar_QA',
    _ => 'en_US',
  };

  /// `SukoonMoney.format(1250.5, 'EGP')` → `١٬٢٥٠٫٥٠ ج.م` (locale-aware).
  /// Pass [arabicDigits] false for Latin digits, [symbol] to override.
  static String format(
    num amount,
    String currency, {
    String? locale,
    int decimalDigits = 2,
    bool arabicDigits = true,
    String? symbol,
  }) {
    final String code = currency.toUpperCase();
    final String loc = locale ?? _defaultLocale(code);
    final bool ar = loc.startsWith('ar');
    final String sym =
        symbol ??
        (ar ? (_arabicSymbols[code] ?? code) : (_latinSymbols[code] ?? code));
    final NumberFormat formatter = NumberFormat.currency(
      locale: loc,
      name: code,
      symbol: sym,
      decimalDigits: decimalDigits,
    );
    final String text = formatter.format(amount);
    return arabicDigits ? text : sukoonLatinDigits(text);
  }

  /// Compact money for cards/charts: `١٢ ألف ج.م`.
  static String compact(num amount, String currency, {String? locale}) {
    final String code = currency.toUpperCase();
    final String loc = locale ?? _defaultLocale(code);
    final String number = NumberFormat.compact(locale: loc).format(amount);
    final String sym = loc.startsWith('ar')
        ? (_arabicSymbols[code] ?? code)
        : (_latinSymbols[code] ?? code);
    return '$number $sym';
  }
}

/// مناطق زمنية — IANA timezone conversion (timezone package).
///
/// Call [ensureInitialized] once (loads the bundled tz database —
/// ~small, no network). Unknown zone names fall back to UTC instead of
/// throwing, so a bad server string never crashes a screen.
abstract final class SukoonTimeZones {
  static const String cairo = 'Africa/Cairo';
  static const String riyadh = 'Asia/Riyadh';
  static const String dubai = 'Asia/Dubai';
  static const String kuwait = 'Asia/Kuwait';
  static const String doha = 'Asia/Qatar';
  static const String utc = 'UTC';

  static bool _initialized = false;

  static void ensureInitialized() {
    if (_initialized) return;
    tzdata.initializeTimeZones();
    _initialized = true;
  }

  /// Location for [zoneName], UTC on unknown names.
  static tz.Location location(String zoneName) {
    ensureInitialized();
    try {
      return tz.getLocation(zoneName);
    } catch (_) {
      return tz.UTC;
    }
  }

  /// Convert an instant (any [DateTime]) into wall-clock time in a zone.
  static tz.TZDateTime inZone(DateTime instant, String zoneName) =>
      tz.TZDateTime.from(instant.toUtc(), location(zoneName));

  /// Current wall-clock time in a zone.
  static tz.TZDateTime nowIn(String zoneName) =>
      tz.TZDateTime.now(location(zoneName));

  /// UTC offset of a zone at [instant] (DST-aware), e.g. Cairo +02:00.
  static Duration offsetAt(DateTime instant, String zoneName) =>
      inZone(instant, zoneName).timeZoneOffset;

  /// Format an instant as seen in a zone: `٣:٣٠ م` style via intl.
  /// Requires `initializeDateFormatting` for non-en locales (intl) —
  /// guarded: falls back to `HH:mm` on failure.
  static String formatInZone(
    DateTime instant,
    String zoneName, {
    String pattern = 'h:mm a',
    String locale = 'ar_EG',
  }) {
    final tz.TZDateTime zoned = inZone(instant, zoneName);
    try {
      return DateFormat(pattern, locale).format(zoned);
    } catch (_) {
      return DateFormat('HH:mm').format(zoned);
    }
  }
}
