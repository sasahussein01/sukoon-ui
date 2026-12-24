// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon v7 accessibility + i18n: font-scale presets, high-contrast
// colours, colour-blind-safe palettes with preview, Arabic/English digit
// conversion, pure-Dart date/number/currency/relative-time formatters,
// and an RTL audit helper. No intl dependency — everything is testable
// pure Dart.

import 'package:flutter/widgets.dart';

import '../../../colors.dart';
import '../../../icons.dart';
import '../../app/sukoon_app.dart';
import '../../sukoon_shapes.dart';
import '../../sukoon_tokens.dart';

// ---------------------------------------------------------------------------
// Digits
// ---------------------------------------------------------------------------

/// تحويل الأرقام العربية/الإنجليزية — Arabic ↔ Latin digit conversion.
abstract final class SukoonDigits {
  static const String _arabic = '٠١٢٣٤٥٦٧٨٩';
  static const String _latin = '0123456789';

  /// إلى أرقام عربية مشرقية — convert Latin digits to Arabic-Indic.
  static String toArabic(String input) => input.replaceAllMapped(
    RegExp('[0-9]'),
    (Match m) => _arabic[int.parse(m[0]!)],
  );

  /// إلى أرقام لاتينية — convert Arabic-Indic digits to Latin.
  static String toLatin(String input) => input.replaceAllMapped(
    RegExp('[٠-٩]'),
    (Match m) => _latin[_arabic.indexOf(m[0]!)],
  );

  /// هل النص يحتوي أرقامًا عربية — whether [input] has Arabic-Indic digits.
  static bool hasArabicDigits(String input) => RegExp('[٠-٩]').hasMatch(input);

  /// تحليل عدد من نص بأي أرقام — parse a number written in either digit set.
  static num? parse(String input) {
    final String cleaned = toLatin(input)
        .replaceAll('٬', '')
        .replaceAll(',', '')
        .replaceAll('٫', '.')
        .trim();
    return num.tryParse(cleaned);
  }
}

// ---------------------------------------------------------------------------
// Formatters (pure Dart)
// ---------------------------------------------------------------------------

/// منسّقات عربية: أعداد، عملة، تواريخ، زمن نسبي.
///
/// Pure-Dart Arabic formatters (no intl): grouped numbers, currency,
/// dates with Arabic month/weekday names, and relative time with correct
/// Arabic pluralisation for minutes/hours/days.
abstract final class SukoonFormatters {
  static const List<String> _months = <String>[
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];
  static const List<String> _weekdays = <String>[
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  /// اسم الشهر — Arabic month name (1–12).
  static String monthName(int month) => _months[(month - 1).clamp(0, 11)];

  /// اسم يوم الأسبوع — Arabic weekday name (Mon=1 … Sun=7).
  static String weekdayName(int weekday) =>
      _weekdays[(weekday - 1).clamp(0, 6)];

  /// عدد مجمّع بفواصل آلاف — grouped number, e.g. ١٢٬٣٤٥٫٦٧.
  static String number(
    num value, {
    int decimals = 0,
    bool arabicDigits = true,
  }) {
    final bool negative = value < 0;
    final String fixed = value.abs().toStringAsFixed(decimals);
    final List<String> parts = fixed.split('.');
    final String intPart = parts[0];
    final StringBuffer grouped = StringBuffer();
    for (int i = 0; i < intPart.length; i++) {
      if (i > 0 && (intPart.length - i) % 3 == 0) grouped.write('٬');
      grouped.write(intPart[i]);
    }
    String out = grouped.toString();
    if (decimals > 0 && parts.length > 1) out = '$out٫${parts[1]}';
    if (negative) out = '-$out';
    return arabicDigits ? SukoonDigits.toArabic(out) : out;
  }

  /// عدد مختصر — compact number (١٫٢ ألف، ٣٫٤ مليون).
  static String compact(num value, {bool arabicDigits = true}) {
    final double abs = value.abs().toDouble();
    String core;
    if (abs >= 1000000000) {
      core = '${_trim(value / 1000000000)} مليار';
    } else if (abs >= 1000000) {
      core = '${_trim(value / 1000000)} مليون';
    } else if (abs >= 1000) {
      core = '${_trim(value / 1000)} ألف';
    } else {
      core = number(value, arabicDigits: false);
    }
    return arabicDigits ? SukoonDigits.toArabic(core) : core;
  }

  static String _trim(double v) {
    String s = v.toStringAsFixed(1);
    if (s.endsWith('.0')) s = s.substring(0, s.length - 2);
    return s.replaceAll('.', '٫');
  }

  /// مبلغ بعملة — currency amount, e.g. ١٬٢٥٠٫٥٠ ر.س.
  static String currency(
    num amount, {
    String symbol = 'ر.س',
    int decimals = 2,
    bool arabicDigits = true,
  }) {
    return '${number(amount, decimals: decimals, arabicDigits: arabicDigits)} $symbol';
  }

  /// نسبة مئوية — percentage, e.g. ٧٥٪.
  static String percent(double fraction, {int decimals = 0}) {
    return '${number(fraction * 100, decimals: decimals)}٪';
  }

  /// تاريخ كامل — full date: الخميس ٢٤ ديسمبر ٢٠٢٦.
  static String date(DateTime d, {bool withWeekday = true}) {
    final String core =
        '${SukoonDigits.toArabic('${d.day}')} ${monthName(d.month)} '
        '${SukoonDigits.toArabic('${d.year}')}';
    return withWeekday ? '${weekdayName(d.weekday)} $core' : core;
  }

  /// تاريخ قصير — short date: ٢٤/١٢/٢٠٢٦.
  static String dateShort(DateTime d) => SukoonDigits.toArabic(
    '${d.day.toString().padLeft(2, '0')}/'
    '${d.month.toString().padLeft(2, '0')}/${d.year}',
  );

  /// وقت — time: ١:٣٠ م.
  static String time(DateTime d, {bool hour24 = false}) {
    final String minute = d.minute.toString().padLeft(2, '0');
    if (hour24) {
      return SukoonDigits.toArabic(
        '${d.hour.toString().padLeft(2, '0')}:$minute',
      );
    }
    final int h12 = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final String suffix = d.hour < 12 ? 'ص' : 'م';
    return '${SukoonDigits.toArabic('$h12:$minute')} $suffix';
  }

  /// مدة — duration: ساعة و٢٥ دقيقة / ٤٥ ثانية.
  static String duration(Duration d) {
    if (d.inSeconds < 60)
      return '${_count(d.inSeconds, 'ثانية', 'ثانيتين', 'ثوانٍ')}';
    if (d.inMinutes < 60) {
      final int s = d.inSeconds.remainder(60);
      final String m = _count(d.inMinutes, 'دقيقة', 'دقيقتين', 'دقائق');
      return s == 0 ? m : '$m و${_count(s, 'ثانية', 'ثانيتين', 'ثوانٍ')}';
    }
    final int m = d.inMinutes.remainder(60);
    final String h = _count(d.inHours, 'ساعة', 'ساعتين', 'ساعات');
    return m == 0 ? h : '$h و${_count(m, 'دقيقة', 'دقيقتين', 'دقائق')}';
  }

  static String _count(int n, String one, String two, String many) {
    if (n == 1) return one;
    if (n == 2) return two;
    if (n >= 3 && n <= 10) return '${SukoonDigits.toArabic('$n')} $many';
    return '${SukoonDigits.toArabic('$n')} $one';
  }

  /// زمن نسبي — relative time: قبل ٥ دقائق / بعد ساعتين / الآن.
  static String relativeTime(DateTime time, {DateTime? now}) {
    final DateTime ref = now ?? DateTime.now();
    final Duration diff = ref.difference(time);
    final bool future = diff.isNegative;
    final Duration abs = diff.abs();
    if (abs.inSeconds < 45) return 'الآن';
    final String phrase;
    if (abs.inMinutes < 60) {
      phrase = _count(abs.inMinutes, 'دقيقة', 'دقيقتين', 'دقائق');
    } else if (abs.inHours < 24) {
      phrase = _count(abs.inHours, 'ساعة', 'ساعتين', 'ساعات');
    } else if (abs.inDays == 1) {
      return future ? 'غدًا' : 'أمس';
    } else if (abs.inDays < 30) {
      phrase = _count(abs.inDays, 'يوم', 'يومين', 'أيام');
    } else if (abs.inDays < 365) {
      phrase = _count(abs.inDays ~/ 30, 'شهر', 'شهرين', 'أشهر');
    } else {
      phrase = _count(abs.inDays ~/ 365, 'سنة', 'سنتين', 'سنوات');
    }
    return future ? 'بعد $phrase' : 'قبل $phrase';
  }

  /// حجم ملف — file size: ٢٫٤ م.ب.
  static String fileSize(int bytes) {
    if (bytes < 1024) return '${SukoonDigits.toArabic('$bytes')} بايت';
    if (bytes < 1024 * 1024) {
      return '${SukoonDigits.toArabic(_trim(bytes / 1024))} ك.ب';
    }
    if (bytes < 1024 * 1024 * 1024) {
      return '${SukoonDigits.toArabic(_trim(bytes / (1024 * 1024)))} م.ب';
    }
    return '${SukoonDigits.toArabic(_trim(bytes / (1024 * 1024 * 1024)))} ج.ب';
  }
}

// ---------------------------------------------------------------------------
// Font scale presets
// ---------------------------------------------------------------------------

/// إعدادات حجم الخط — font scale presets.
enum SukoonTextScalePreset {
  /// صغير — small (0.85×).
  small('صغير', 0.85),

  /// عادي — normal (1×).
  normal('عادي', 1.0),

  /// كبير — large (1.15×).
  large('كبير', 1.15),

  /// أكبر — extra large (1.3×).
  extraLarge('أكبر', 1.3),

  /// ضخم — huge (1.5×).
  huge('ضخم', 1.5);

  const SukoonTextScalePreset(this.arabicLabel, this.factor);

  final String arabicLabel;

  /// معامل التكبير — scale factor.
  final double factor;
}

/// غلاف مقياس خط — applies a [SukoonTextScalePreset] (or raw factor) to
/// the subtree via MediaQuery textScaler, clamped for layout safety.
class SukoonTextScale extends StatelessWidget {
  const SukoonTextScale({
    super.key,
    required this.child,
    this.preset = SukoonTextScalePreset.normal,
    this.factor,
    this.maxFactor = 1.6,
  });

  final Widget child;
  final SukoonTextScalePreset preset;

  /// معامل مخصص يتجاوز الإعداد — custom factor overriding [preset].
  final double? factor;

  /// حد أقصى آمن — safety clamp.
  final double maxFactor;

  @override
  Widget build(BuildContext context) {
    final MediaQueryData mq = MediaQuery.of(context);
    final double f = (factor ?? preset.factor).clamp(0.7, maxFactor);
    return MediaQuery(
      data: mq.copyWith(textScaler: TextScaler.linear(f)),
      child: child,
    );
  }
}

/// منتقي حجم الخط — font-size preset picker with live preview line.
class SukoonTextScalePicker extends StatelessWidget {
  const SukoonTextScalePicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final SukoonTextScalePreset selected;
  final ValueChanged<SukoonTextScalePreset> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      container: true,
      label: 'حجم الخط: ${selected.arabicLabel}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.format_size, size: 20, color: colors.primary),
              const SizedBox(width: SukoonSpacing.xs),
              Text('حجم الخط', style: context.textTheme.titleSmall),
              const Spacer(),
              Text(
                selected.arabicLabel,
                style: context.textTheme.labelLarge?.copyWith(
                  color: colors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.sm),
          Row(
            children: <Widget>[
              for (final SukoonTextScalePreset p
                  in SukoonTextScalePreset.values) ...<Widget>[
                if (p != SukoonTextScalePreset.values.first)
                  const SizedBox(width: SukoonSpacing.xs),
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: p == selected,
                    label: 'حجم خط ${p.arabicLabel}',
                    child: GestureDetector(
                      onTap: () => onChanged(p),
                      child: Container(
                        height: 52,
                        alignment: Alignment.center,
                        decoration: ShapeDecoration(
                          color: p == selected
                              ? colors.primaryContainer
                              : colors.surfaceContainerLow,
                          shape: SukoonPetalBorder(
                            radius: SukoonRadius.sm,
                            side: BorderSide(
                              color: p == selected
                                  ? colors.primary
                                  : colors.outlineVariant,
                            ),
                          ),
                        ),
                        child: Text(
                          'أ',
                          style: TextStyle(
                            fontSize: 13 * p.factor + 4,
                            color: p == selected
                                ? colors.onPrimaryContainer
                                : colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: SukoonSpacing.sm),
          SukoonTextScale(
            preset: selected,
            child: Container(
              padding: const EdgeInsets.all(SukoonSpacing.md),
              decoration: ShapeDecoration(
                color: colors.surfaceContainerLow,
                shape: const SukoonPetalBorder(radius: SukoonRadius.md),
              ),
              child: Text(
                'معاينة: يوم هادئ يبدأ بخطوة صغيرة وبذرة ذهبية.',
                style: context.textTheme.bodyMedium,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// High contrast + colour-blind palettes
// ---------------------------------------------------------------------------

/// ألوان تباين عالٍ — high-contrast colour preset (WCAG-AAA leaning).
abstract final class SukoonHighContrast {
  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF000000);
  static const Color muted = Color(0xFF333333);
  static const Color primary = Color(0xFF004D3B);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color seed = Color(0xFF7A4D00);
  static const Color error = Color(0xFF9E0000);
  static const Color outline = Color(0xFF000000);

  static const Color darkBackground = Color(0xFF000000);
  static const Color darkSurface = Color(0xFF0A0A0A);
  static const Color darkInk = Color(0xFFFFFFFF);
  static const Color darkMuted = Color(0xFFD9D9D9);
  static const Color darkPrimary = Color(0xFF7DFFD4);
  static const Color darkOnPrimary = Color(0xFF000000);
  static const Color darkSeed = Color(0xFFFFD24D);
  static const Color darkError = Color(0xFFFF8A80);
  static const Color darkOutline = Color(0xFFFFFFFF);

  /// نسبة تباين لونين — WCAG contrast ratio between two colours.
  static double contrastRatio(Color a, Color b) {
    final double la = a.computeLuminance();
    final double lb = b.computeLuminance();
    final double hi = la > lb ? la : lb;
    final double lo = la > lb ? lb : la;
    return (hi + 0.05) / (lo + 0.05);
  }

  /// هل يجتاز AA للنص — passes WCAG AA for normal text (≥ 4.5).
  static bool passesAA(Color fg, Color bg) => contrastRatio(fg, bg) >= 4.5;
}

/// أنواع عمى الألوان — colour-vision deficiency kinds.
enum SukoonColorVisionKind {
  /// طبيعي — typical vision.
  typical('طبيعي'),

  /// أحمر — protanopia (red-blind).
  protan('عمى الأحمر'),

  /// أخضر — deuteranopia (green-blind).
  deutan('عمى الأخضر'),

  /// أزرق — tritanopia (blue-blind).
  tritan('عمى الأزرق');

  const SukoonColorVisionKind(this.arabicLabel);

  final String arabicLabel;
}

/// لوحة آمنة لعمى الألوان — colour-blind-safe categorical palette.
class SukoonColorBlindPalette {
  const SukoonColorBlindPalette({required this.kind, required this.colors});

  final SukoonColorVisionKind kind;

  /// ألوان مميزة آمنة — distinguishable safe colours.
  final List<Color> colors;

  /// اللوحات الجاهزة — built-in palettes per vision kind.
  static const Map<SukoonColorVisionKind, SukoonColorBlindPalette> all =
      <SukoonColorVisionKind, SukoonColorBlindPalette>{
        SukoonColorVisionKind.typical: SukoonColorBlindPalette(
          kind: SukoonColorVisionKind.typical,
          colors: <Color>[
            Color(0xFF0B6552),
            Color(0xFFB57E24),
            Color(0xFF3E7CB1),
            Color(0xFFB14E6B),
            Color(0xFF7A5EA8),
            Color(0xFF5B8C5A),
          ],
        ),
        // Okabe–Ito inspired, safe for protan/deutan.
        SukoonColorVisionKind.protan: SukoonColorBlindPalette(
          kind: SukoonColorVisionKind.protan,
          colors: <Color>[
            Color(0xFF0072B2),
            Color(0xFFE69F00),
            Color(0xFF56B4E9),
            Color(0xFF009E73),
            Color(0xFFF0E442),
            Color(0xFFCC79A7),
          ],
        ),
        SukoonColorVisionKind.deutan: SukoonColorBlindPalette(
          kind: SukoonColorVisionKind.deutan,
          colors: <Color>[
            Color(0xFF0072B2),
            Color(0xFFE69F00),
            Color(0xFF56B4E9),
            Color(0xFF009E73),
            Color(0xFFF0E442),
            Color(0xFFD55E00),
          ],
        ),
        SukoonColorVisionKind.tritan: SukoonColorBlindPalette(
          kind: SukoonColorVisionKind.tritan,
          colors: <Color>[
            Color(0xFFD55E00),
            Color(0xFF009E73),
            Color(0xFFE69F00),
            Color(0xFFCC79A7),
            Color(0xFF882255),
            Color(0xFF44AA99),
          ],
        ),
      };

  /// لوحة لنوع رؤية — palette for a vision kind.
  static SukoonColorBlindPalette of(SukoonColorVisionKind kind) => all[kind]!;
}

/// معاينة لوحات عمى الألوان — palette preview + vision-kind picker.
class SukoonColorVisionPreview extends StatelessWidget {
  const SukoonColorVisionPreview({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final SukoonColorVisionKind selected;
  final ValueChanged<SukoonColorVisionKind> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final SukoonColorBlindPalette palette = SukoonColorBlindPalette.of(
      selected,
    );
    return Semantics(
      container: true,
      label: 'لوحة ألوان آمنة: ${selected.arabicLabel}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Wrap(
            spacing: SukoonSpacing.xs,
            runSpacing: SukoonSpacing.xs,
            children: <Widget>[
              for (final SukoonColorVisionKind kind
                  in SukoonColorVisionKind.values)
                Semantics(
                  button: true,
                  selected: kind == selected,
                  label: kind.arabicLabel,
                  child: GestureDetector(
                    onTap: () => onChanged(kind),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: SukoonSpacing.md,
                        vertical: SukoonSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: kind == selected
                            ? colors.primaryContainer
                            : colors.surfaceContainer,
                        borderRadius: BorderRadius.circular(SukoonRadius.pill),
                        border: Border.all(
                          color: kind == selected
                              ? colors.primary
                              : colors.outlineVariant,
                        ),
                      ),
                      child: Text(
                        kind.arabicLabel,
                        style: context.textTheme.labelLarge?.copyWith(
                          color: kind == selected
                              ? colors.onPrimaryContainer
                              : colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.md),
          Row(
            children: <Widget>[
              for (int i = 0; i < palette.colors.length; i++) ...<Widget>[
                if (i > 0) const SizedBox(width: SukoonSpacing.xs),
                Expanded(
                  child: Container(
                    height: 44,
                    decoration: ShapeDecoration(
                      color: palette.colors[i],
                      shape: const SukoonPetalBorder(radius: SukoonRadius.sm),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      SukoonDigits.toArabic('${i + 1}'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: SukoonSpacing.xs),
          Text(
            'ألوان مميزة حتى مع ${selected.arabicLabel} — لا تعتمد على اللون وحده، أضف أيقونة أو نصًا.',
            style: context.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// RTL audit
// ---------------------------------------------------------------------------

/// خطورة مشكلة RTL — RTL issue severity.
enum SukoonRtlSeverity { info, warning, error }

/// مشكلة واحدة من تدقيق RTL — one RTL audit finding.
class SukoonRtlIssue {
  const SukoonRtlIssue({
    required this.severity,
    required this.message,
    this.hint,
  });

  final SukoonRtlSeverity severity;

  /// وصف المشكلة — what is wrong.
  final String message;

  /// اقتراح إصلاح — how to fix it.
  final String? hint;

  @override
  String toString() => '[${severity.name}] $message';
}

/// نتيجة تدقيق RTL — RTL audit result.
class SukoonRtlAuditResult {
  const SukoonRtlAuditResult({
    required this.direction,
    required this.locale,
    required this.issues,
  });

  final TextDirection direction;
  final Locale locale;
  final List<SukoonRtlIssue> issues;

  /// هل سليم — no warnings/errors.
  bool get isClean =>
      issues.every((SukoonRtlIssue i) => i.severity == SukoonRtlSeverity.info);
}

/// مدقّق RTL — RTL audit helper.
///
/// Inspects the ambient [Directionality], locale and text scaler and
/// reports mismatches (e.g. Arabic locale with LTR direction, huge text
/// scale risking overflow). Call from a debug screen or a test.
abstract final class SukoonRtlAudit {
  /// تدقيق السياق الحالي — audit the current [BuildContext].
  static SukoonRtlAuditResult audit(BuildContext context) {
    final TextDirection direction = Directionality.of(context);
    final Locale locale = Localizations.localeOf(context);
    final List<SukoonRtlIssue> issues = <SukoonRtlIssue>[];
    const Set<String> rtlLanguages = <String>{'ar', 'he', 'fa', 'ur'};
    final bool localeIsRtl = rtlLanguages.contains(locale.languageCode);
    if (localeIsRtl && direction == TextDirection.ltr) {
      issues.add(
        const SukoonRtlIssue(
          severity: SukoonRtlSeverity.error,
          message: 'اللغة عربية لكن اتجاه النص من اليسار لليمين',
          hint: 'غلّف التطبيق بـ Directionality أو اضبط locale في MaterialApp',
        ),
      );
    }
    if (!localeIsRtl && direction == TextDirection.rtl) {
      issues.add(
        const SukoonRtlIssue(
          severity: SukoonRtlSeverity.warning,
          message: 'اتجاه RTL مع لغة غير عربية — تأكد أنه مقصود',
        ),
      );
    }
    final double scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    if (scale > 1.6) {
      issues.add(
        SukoonRtlIssue(
          severity: SukoonRtlSeverity.warning,
          message:
              'مقياس الخط كبير (${scale.toStringAsFixed(1)}×) — '
              'اختبر فيض النصوص العربية',
          hint: 'استخدم SukoonTextScale بحد أقصى ١٫٦',
        ),
      );
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      issues.add(
        const SukoonRtlIssue(
          severity: SukoonRtlSeverity.info,
          message: 'تقليل الحركة مفعّل — التأثيرات ستظهر مستقرة',
        ),
      );
    }
    if (issues.isEmpty) {
      issues.add(
        const SukoonRtlIssue(
          severity: SukoonRtlSeverity.info,
          message: 'الاتجاه واللغة متسقان',
        ),
      );
    }
    return SukoonRtlAuditResult(
      direction: direction,
      locale: locale,
      issues: issues,
    );
  }

  /// هل الاتجاه RTL — quick direction check.
  static bool isRtl(BuildContext context) =>
      Directionality.of(context) == TextDirection.rtl;
}

/// بطاقة عرض نتيجة تدقيق RTL — visual RTL audit report card.
class SukoonRtlAuditCard extends StatelessWidget {
  const SukoonRtlAuditCard({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final SukoonRtlAuditResult result = SukoonRtlAudit.audit(context);
    return Semantics(
      container: true,
      label: 'تدقيق اتجاه النص: ${result.issues.length} ملاحظة',
      child: Container(
        padding: const EdgeInsets.all(SukoonSpacing.md),
        decoration: ShapeDecoration(
          color: colors.surfaceContainerLow,
          shape: SukoonPetalBorder(
            radius: SukoonRadius.md,
            side: BorderSide(color: colors.outlineVariant),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  result.isClean
                      ? Icons.check_circle_outline
                      : Icons.warning_amber_outlined,
                  color: result.isClean ? colors.primary : colors.error,
                ),
                const SizedBox(width: SukoonSpacing.xs),
                Text('تدقيق RTL', style: context.textTheme.titleSmall),
                const Spacer(),
                Text(
                  '${result.locale.languageCode} • '
                  '${result.direction == TextDirection.rtl ? 'RTL' : 'LTR'}',
                  style: context.textTheme.labelMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: SukoonSpacing.sm),
            for (final SukoonRtlIssue issue in result.issues)
              Padding(
                padding: const EdgeInsets.only(bottom: SukoonSpacing.xs),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(
                      switch (issue.severity) {
                        SukoonRtlSeverity.info => Icons.info_outline,
                        SukoonRtlSeverity.warning =>
                          Icons.warning_amber_outlined,
                        SukoonRtlSeverity.error => Icons.error_outline,
                      },
                      size: 18,
                      color: switch (issue.severity) {
                        SukoonRtlSeverity.info => colors.onSurfaceVariant,
                        SukoonRtlSeverity.warning => colors.secondary,
                        SukoonRtlSeverity.error => colors.error,
                      },
                    ),
                    const SizedBox(width: SukoonSpacing.xs),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            issue.message,
                            style: context.textTheme.bodyMedium,
                          ),
                          if (issue.hint != null)
                            Text(
                              issue.hint!,
                              style: context.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
