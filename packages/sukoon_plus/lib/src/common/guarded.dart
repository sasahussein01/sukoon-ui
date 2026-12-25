// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// الأساس المشترك لسكون بلس — عقد الحماية: لا انهيار بدون حساب أو جهاز
// أو إعدادات؛ الوضع التجريبي (mock) هو الافتراضي في كل جسر.
// Shared foundation for Sukoon Plus. The contract for every bridge in
// this package: never crash because an account, a device capability or
// a config value is missing. Mock/demo mode is the default; real mode
// is opt-in per integration, and every platform call is guarded.

import 'package:sukoon_ui/sukoon_ui.dart';

/// وضع تشغيل أي تكامل في سكون بلس.
/// How a Sukoon Plus integration runs.
enum SukoonPlusMode {
  /// وضع تجريبي آمن: بيانات وهمية حتمية، بدون شبكة أو حساب أو إذن.
  /// Safe demo: deterministic fake data, no network/account/permission.
  mock,

  /// وضع حقيقي: يستدعي الخدمة/الجهاز فعليًا (ما زال محميًا من الأخطاء).
  /// Real: actually calls the service/device (still error-guarded).
  live,
}

/// حالة جاهزية تكامل ما، تُعرض في الواجهة بدل الانهيار.
/// Readiness of an integration, surfaced in UI instead of crashing.
enum SukoonPlusStatus {
  /// جاهز في الوضع التجريبي.
  mockReady,

  /// جاهز فعليًا.
  ready,

  /// ينقصه إعداد (مفتاح/معرّف/تهيئة).
  needsConfig,

  /// غير متاح على هذا الجهاز/المنصة.
  unavailable,

  /// يحتاج إذنًا من المستخدم.
  needsPermission,

  /// حدث خطأ وتم احتواؤه.
  error,
}

/// تسميات عربية لحالات الجاهزية.
extension SukoonPlusStatusLabel on SukoonPlusStatus {
  String get labelAr => switch (this) {
    SukoonPlusStatus.mockReady => 'وضع تجريبي',
    SukoonPlusStatus.ready => 'جاهز',
    SukoonPlusStatus.needsConfig => 'يحتاج إعدادًا',
    SukoonPlusStatus.unavailable => 'غير متاح هنا',
    SukoonPlusStatus.needsPermission => 'يحتاج إذنًا',
    SukoonPlusStatus.error => 'حدث خطأ',
  };

  IconData get icon => switch (this) {
    SukoonPlusStatus.mockReady => Icons.science_rounded,
    SukoonPlusStatus.ready => Icons.check_circle_rounded,
    SukoonPlusStatus.needsConfig => Icons.settings_rounded,
    SukoonPlusStatus.unavailable => Icons.block_rounded,
    SukoonPlusStatus.needsPermission => Icons.lock_rounded,
    SukoonPlusStatus.error => Icons.error_rounded,
  };
}

/// نتيجة محمية: قيمة أو سبب فشل عربي، بدون استثناءات تتسرب للواجهة.
/// A guarded result: a value, or an Arabic failure reason. Bridges
/// return this instead of throwing into the UI.
class SukoonPlusResult<T> {
  const SukoonPlusResult.ok(this.value, {this.status = SukoonPlusStatus.ready})
    : errorAr = null,
      error = null;

  const SukoonPlusResult.fail(
    this.errorAr, {
    this.status = SukoonPlusStatus.error,
    this.error,
  }) : value = null;

  final T? value;
  final String? errorAr;
  final Object? error;
  final SukoonPlusStatus status;

  bool get isOk => errorAr == null;
}

/// ينفّذ [body] ويحوّل أي استثناء إلى [SukoonPlusResult.fail].
/// Runs [body], converting any throw into a guarded failure result.
Future<SukoonPlusResult<T>> sukoonPlusGuard<T>(
  Future<T> Function() body, {
  String errorAr = 'تعذّر إتمام العملية الآن',
  SukoonPlusStatus errorStatus = SukoonPlusStatus.error,
}) async {
  try {
    return SukoonPlusResult<T>.ok(await body());
  } catch (e) {
    return SukoonPlusResult<T>.fail(errorAr, status: errorStatus, error: e);
  }
}

/// أرقام عربية مشرقية (٠١٢٣) لعرض الأسعار والمسافات والوقت.
/// Eastern Arabic numerals for prices, distances and times.
String sukoonPlusArabicDigits(Object value) {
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
  return value.toString().split('').map((String c) {
    final int? n = int.tryParse(c);
    return n == null ? (c == '.' ? '٫' : c) : digits[n];
  }).join();
}

/// مدة بالعربية: «٤٥ دقيقة» / «ساعة و٢٠ دقيقة» / «٣٠ ثانية».
/// Arabic duration label.
String sukoonPlusArabicDuration(Duration d) {
  if (d.inSeconds < 60) {
    return '${sukoonPlusArabicDigits(d.inSeconds)} ثانية';
  }
  final int hours = d.inHours;
  final int minutes = d.inMinutes % 60;
  if (hours == 0) return '${sukoonPlusArabicDigits(minutes)} دقيقة';
  final String h = hours == 1
      ? 'ساعة'
      : hours == 2
      ? 'ساعتان'
      : '${sukoonPlusArabicDigits(hours)} ساعات';
  if (minutes == 0) return h;
  return '$h و${sukoonPlusArabicDigits(minutes)} دقيقة';
}

/// مسافة بالعربية: «٨٥٠ م» / «٢٫٤ كم».
/// Arabic distance label.
String sukoonPlusArabicDistance(double meters) {
  if (meters < 1000) {
    return '${sukoonPlusArabicDigits(meters.round())} م';
  }
  final double km = meters / 1000;
  final String text = km >= 10 ? km.round().toString() : km.toStringAsFixed(1);
  return '${sukoonPlusArabicDigits(text)} كم';
}

/// بطاقة سكون بلس الموحّدة: سطح هادئ، زاوية بتلة، عنوان عربي،
/// وشارة حالة اختيارية. كل بطاقات الحزمة تُبنى عليها.
/// The shared Sukoon Plus card shell every card in this package uses:
/// calm surface, petal corner, Arabic title, optional status chip.
class SukoonPlusCard extends StatelessWidget {
  const SukoonPlusCard({
    super.key,
    required this.titleAr,
    this.subtitleAr,
    this.icon,
    this.status,
    this.trailing,
    required this.child,
    this.textDirection = TextDirection.rtl,
  });

  final String titleAr;
  final String? subtitleAr;
  final IconData? icon;
  final SukoonPlusStatus? status;
  final Widget? trailing;
  final Widget child;
  final TextDirection textDirection;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Directionality(
      textDirection: textDirection,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: SukoonRadius.petalLarge,
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                if (icon != null) ...<Widget>[
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(SukoonRadius.md),
                    ),
                    child: Icon(icon, color: scheme.onPrimaryContainer),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        titleAr,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (subtitleAr != null)
                        Text(
                          subtitleAr!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                if (status != null) SukoonPlusStatusChip(status: status!),
                ?trailing,
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

/// شارة حالة صغيرة (تجريبي/جاهز/يحتاج إعدادًا…).
/// Small status chip (mock/ready/needs-config…).
class SukoonPlusStatusChip extends StatelessWidget {
  const SukoonPlusStatusChip({super.key, required this.status});

  final SukoonPlusStatus status;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool good =
        status == SukoonPlusStatus.ready ||
        status == SukoonPlusStatus.mockReady;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: good ? scheme.secondaryContainer : scheme.errorContainer,
        borderRadius: BorderRadius.circular(SukoonRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            status.icon,
            size: 14,
            color: good ? scheme.onSecondaryContainer : scheme.onErrorContainer,
          ),
          const SizedBox(width: 4),
          Text(
            status.labelAr,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: good
                  ? scheme.onSecondaryContainer
                  : scheme.onErrorContainer,
            ),
          ),
        ],
      ),
    );
  }
}

/// صف معلومة: تسمية عربية + قيمة (تُعرض LTR عند الحاجة كالروابط).
/// Info row: Arabic label + value.
class SukoonPlusInfoRow extends StatelessWidget {
  const SukoonPlusInfoRow({
    super.key,
    required this.labelAr,
    required this.value,
    this.icon,
  });

  final String labelAr;
  final String value;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 18, color: scheme.onSurfaceVariant),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              labelAr,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
