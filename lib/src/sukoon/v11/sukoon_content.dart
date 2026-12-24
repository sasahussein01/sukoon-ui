// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// محتوى سكون v11 — مستندات جاهزة للطباعة، قوالب بريد، أقسام صفحة هبوط
// ومتجر قابلة لإعادة الاستخدام، وقارئ مقالات وكتب. مكتبة أولًا: كل
// مكوّن يأخذ نموذج بيانات و callbacks، وصفحة الهبوط الكاملة تُبنى
// بسطر واحد. كل «الصور» فن إجرائي مرسوم بالكود — لا أصول خارجية.
// Sukoon Content (v11): print-ready documents, email templates,
// composable landing/storefront sections and article/book readers.
// Library-first: every piece takes a data model + callbacks, and a
// finished luxury landing page is one constructor call. All artwork
// is procedural; no external images.
//
// ```dart
// SukoonLandingPage(
//   brand: 'سكون',
//   headline: 'تصميم هادئ… يليق بمنتجك',
//   onPrimaryCta: () => start(),
// )
// SukoonInvoiceDoc(data: SukoonContentSamples.invoice)
// SukoonArticleReader(data: article)
// ```

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../color_scheme.dart';
import '../../colors.dart';
import '../../icons.dart';
import '../../theme.dart';
import '../sukoon_shapes.dart';
import '../sukoon_tokens.dart';

// ---------------------------------------------------------------------------
// Shared helpers
// ---------------------------------------------------------------------------

/// زوايا البتلة الاتجاهية: 28/28/28/10 — زاوية البذرة عند بداية القراءة.
/// Directional petal corners; the small seed corner follows reading start.
BorderRadiusDirectional _petal([double r = SukoonRadius.lg]) =>
    BorderRadiusDirectional.only(
      topStart: Radius.circular(r),
      topEnd: Radius.circular(r),
      bottomEnd: Radius.circular(r),
      bottomStart: Radius.circular(math.min(SukoonRadius.xs, r)),
    );

/// تنسيق مبالغ المستندات: فواصل آلاف وخانتان عشريتان، بلا مكتبات.
/// Document amount formatting (thousands separators, two decimals).
abstract final class SukoonDocFormat {
  /// `1234567.5` → `1,234,567.50`.
  static String amount(double value) {
    final bool negative = value < 0;
    final String fixed = value.abs().toStringAsFixed(2);
    final int dot = fixed.indexOf('.');
    final String whole = fixed.substring(0, dot);
    final String frac = fixed.substring(dot + 1);
    final StringBuffer out = StringBuffer(negative ? '-' : '');
    for (int i = 0; i < whole.length; i++) {
      if (i > 0 && (whole.length - i) % 3 == 0) out.write(',');
      out.write(whole[i]);
    }
    out
      ..write('.')
      ..write(frac);
    return out.toString();
  }

  /// مبلغ مع عملته، مثل `1,250.00 ر.س`.
  static String money(double value, String currency) =>
      '${amount(value)} $currency';
}

/// ختم البذرة الذهبية للمستندات: حلقة بتلات حول بذرة قطرة.
/// The golden seed seal used on documents (petal ring + teardrop seed).
class SukoonDocumentSeal extends StatelessWidget {
  const SukoonDocumentSeal({super.key, this.size = 40, this.color});

  final double size;

  /// Defaults to the scheme's tertiary (the golden seed).
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final Color c = color ?? Theme.of(context).colorScheme.tertiary;
    return Semantics(
      label: 'ختم سكون',
      child: CustomPaint(size: Size.square(size), painter: _SealPainter(c)),
    );
  }
}

class _SealPainter extends CustomPainter {
  const _SealPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double r = size.width / 2;
    final Paint ring = Paint()
      ..color = color.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.2, size.width * 0.055)
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 3; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r * 0.88),
        -math.pi / 2 + i * (math.pi * 2 / 3) + 0.24,
        math.pi * 2 / 3 - 0.48,
        false,
        ring,
      );
    }
    final Path seed = Path()
      ..moveTo(center.dx, center.dy - r * 0.5)
      ..quadraticBezierTo(
        center.dx + r * 0.42,
        center.dy + r * 0.04,
        center.dx,
        center.dy + r * 0.5,
      )
      ..quadraticBezierTo(
        center.dx - r * 0.42,
        center.dy + r * 0.04,
        center.dx,
        center.dy - r * 0.5,
      );
    canvas.drawPath(seed, Paint()..color = color);
    canvas.drawCircle(
      center + Offset(0, r * 0.14),
      r * 0.12,
      Paint()..color = Colors.black.withValues(alpha: 0.28),
    );
  }

  @override
  bool shouldRepaint(_SealPainter old) => old.color != color;
}

/// نمط QR إجرائي (عنصر نائب بصري، ليس رمزًا قابلًا للمسح): وحدات
/// حتمية من تجزئة النص مع مربعات التموضع الثلاثة ونقطة بذرة وسطية.
/// Procedural QR-like placeholder pattern — deterministic modules from
/// a hash of [data], three finder squares and a seed dot. Visual only;
/// it is NOT a scannable code.
class SukoonQrPlaceholder extends StatelessWidget {
  const SukoonQrPlaceholder({
    super.key,
    required this.data,
    this.size = 84,
    this.color,
    this.background,
  });

  /// Seed text (invoice number, credential id…): same text, same pattern.
  final String data;
  final double size;

  /// Module color; defaults to `onSurface`.
  final Color? color;

  /// Plate color; defaults to `surfaceContainerLowest`.
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: 'رمز تحقق $data',
      child: CustomPaint(
        size: Size.square(size),
        painter: SukoonQrPatternPainter(
          data: data,
          color: color ?? scheme.onSurface,
          background: background ?? scheme.surfaceContainerLowest,
          seedColor: scheme.tertiary,
        ),
      ),
    );
  }
}

/// رسّام نمط الـ QR الإجرائي — مكشوف لإعادة الاستخدام في رسومات مخصصة.
/// Painter behind [SukoonQrPlaceholder], public for custom canvases.
class SukoonQrPatternPainter extends CustomPainter {
  const SukoonQrPatternPainter({
    required this.data,
    required this.color,
    required this.background,
    required this.seedColor,
    this.modules = 21,
  });

  final String data;
  final Color color;
  final Color background;
  final Color seedColor;

  /// Grid resolution (21 mimics a version-1 QR).
  final int modules;

  int _hash(int x, int y) {
    int h = 2166136261;
    for (final int unit in data.codeUnits) {
      h = ((h ^ unit) * 16777619) & 0x7fffffff;
    }
    h = ((h ^ (x * 374761393)) * 668265263) & 0x7fffffff;
    h = ((h ^ (y * 2246822519 & 0x7fffffff)) * 3266489917) & 0x7fffffff;
    return h;
  }

  bool _inFinder(int x, int y) {
    bool box(int ox, int oy) => x >= ox && x < ox + 7 && y >= oy && y < oy + 7;
    return box(0, 0) || box(modules - 7, 0) || box(0, modules - 7);
  }

  bool _finderOn(int x, int y) {
    int lx = x, ly = y;
    if (x >= modules - 7) lx = x - (modules - 7);
    if (y >= modules - 7) ly = y - (modules - 7);
    final bool edge = lx == 0 || lx == 6 || ly == 0 || ly == 6;
    final bool core = lx >= 2 && lx <= 4 && ly >= 2 && ly <= 4;
    return edge || core;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final RRect plate = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(10),
    );
    canvas.drawRRect(plate, Paint()..color = background);
    final double quiet = size.width * 0.07;
    final double cell = (size.width - quiet * 2) / modules;
    final Paint ink = Paint()..color = color;
    for (int y = 0; y < modules; y++) {
      for (int x = 0; x < modules; x++) {
        final bool on = _inFinder(x, y)
            ? _finderOn(x, y)
            : _hash(x, y) % 100 < 46;
        if (!on) continue;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              quiet + x * cell,
              quiet + y * cell,
              cell * 0.92,
              cell * 0.92,
            ),
            Radius.circular(cell * 0.28),
          ),
          ink,
        );
      }
    }
    // Golden seed at the heart of the pattern.
    canvas.drawCircle(
      size.center(Offset.zero),
      cell * 1.15,
      Paint()..color = background,
    );
    canvas.drawCircle(
      size.center(Offset.zero),
      cell * 0.72,
      Paint()..color = seedColor,
    );
  }

  @override
  bool shouldRepaint(SukoonQrPatternPainter old) =>
      old.data != data ||
      old.color != color ||
      old.background != background ||
      old.seedColor != seedColor ||
      old.modules != modules;
}

/// هيكل ورقة A4: نسبة 210/297، سطح فاتح، شريط بذرة علوي وعلامة مائية.
/// A4-ratio document shell shared by invoice / report / certificate.
class _DocShell extends StatelessWidget {
  const _DocShell({
    required this.child,
    required this.semanticLabel,
    this.watermark = true,
  });

  final Widget child;
  final String semanticLabel;
  final bool watermark;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Semantics(
      container: true,
      label: semanticLabel,
      child: AspectRatio(
        aspectRatio: 210 / 297,
        // Print-preview scaling: the page is designed on a fixed
        // A4-ratio canvas (480x692) and scaled to whatever width it
        // is given, so a phone shows the whole page like paper.
        child: FittedBox(
          fit: BoxFit.contain,
          child: SizedBox(
            width: 480,
            height: 692,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLowest,
                borderRadius: _petal(20),
                border: Border.all(
                  color: scheme.outlineVariant.withValues(alpha: 0.7),
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: scheme.shadow.withValues(alpha: 0.10),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: _petal(20).resolve(Directionality.of(context)),
                child: Stack(
                  children: <Widget>[
                    if (watermark)
                      PositionedDirectional(
                        end: -34,
                        bottom: -34,
                        child: Opacity(
                          opacity: 0.07,
                          child: SukoonDocumentSeal(
                            size: 170,
                            color: scheme.primary,
                          ),
                        ),
                      ),
                    Column(
                      children: <Widget>[
                        // Seed hairline along the top edge.
                        Container(
                          height: 4,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: <Color>[
                                scheme.primary,
                                scheme.tertiary,
                                scheme.primaryContainer,
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(SukoonSpacing.lg),
                            child: child,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Widget _docHeading(
  BuildContext context, {
  required String brand,
  required String title,
  required String meta,
}) {
  final ThemeData theme = Theme.of(context);
  final ColorScheme scheme = theme.colorScheme;
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      const SukoonDocumentSeal(size: 42),
      const SizedBox(width: SukoonSpacing.sm),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              brand,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: scheme.onSurface,
              ),
            ),
            Text(
              title,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      Text(
        meta,
        textAlign: TextAlign.end,
        style: theme.textTheme.labelMedium?.copyWith(
          color: scheme.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    ],
  );
}

Widget _hairline(BuildContext context) {
  final ColorScheme scheme = Theme.of(context).colorScheme;
  return Row(
    children: <Widget>[
      Expanded(
        child: Container(
          height: 1,
          color: scheme.outlineVariant.withValues(alpha: 0.8),
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: SukoonSeedDot(size: 6, color: scheme.tertiary),
      ),
      Expanded(
        child: Container(
          height: 1,
          color: scheme.outlineVariant.withValues(alpha: 0.8),
        ),
      ),
    ],
  );
}

// ---------------------------------------------------------------------------
// Invoice document
// ---------------------------------------------------------------------------

/// بند واحد في الفاتورة.
/// One invoice line.
class SukoonInvoiceItem {
  const SukoonInvoiceItem({
    required this.description,
    this.detail,
    this.quantity = 1,
    required this.unitPrice,
  });

  final String description;

  /// Small line under the description (SKU, period…).
  final String? detail;
  final double quantity;
  final double unitPrice;

  /// إجمالي البند = الكمية × سعر الوحدة.
  double get lineTotal => quantity * unitPrice;
}

/// بيانات فاتورة — كل الإجماليات محسوبة، لا تُدخل يدويًا.
/// Invoice data; every total is computed, never hand-entered.
///
/// ```dart
/// const SukoonInvoiceData(
///   number: 'INV-1042', issuer: 'استوديو سكون', client: 'شركة النور',
///   issuedLabel: '٢٤ ديسمبر ٢٠٢٦', dueLabel: '٧ يناير ٢٠٢٧',
///   taxRate: 0.15,
///   items: [SukoonInvoiceItem(description: 'تصميم هوية', unitPrice: 4000)],
/// )
/// ```
class SukoonInvoiceData {
  const SukoonInvoiceData({
    required this.number,
    required this.issuer,
    required this.client,
    required this.issuedLabel,
    required this.dueLabel,
    required this.items,
    this.taxRate = 0,
    this.discount = 0,
    this.paidAmount = 0,
    this.currency = 'ر.س',
    this.notes,
    this.statusLabel,
  });

  final String number;
  final String issuer;
  final String client;
  final String issuedLabel;
  final String dueLabel;
  final List<SukoonInvoiceItem> items;

  /// نسبة الضريبة (0.15 = ١٥٪) على ما بعد الخصم.
  final double taxRate;

  /// خصم ثابت قبل الضريبة.
  final double discount;

  /// ما دُفع حتى الآن؛ الباقي = [balanceDue].
  final double paidAmount;
  final String currency;
  final String? notes;

  /// شارة الحالة («مدفوعة»، «بانتظار السداد»…). تُشتق من الباقي إن غابت.
  final String? statusLabel;

  double get subtotal =>
      items.fold<double>(0, (double s, SukoonInvoiceItem i) => s + i.lineTotal);

  /// الوعاء الخاضع للضريبة بعد الخصم (لا ينزل عن صفر).
  double get taxableBase => math.max(0, subtotal - discount);

  double get taxAmount => taxableBase * taxRate;

  /// الإجمالي المستحق شاملًا الضريبة.
  double get total => taxableBase + taxAmount;

  /// المتبقي بعد المدفوع (لا ينزل عن صفر).
  double get balanceDue => math.max(0, total - paidAmount);

  bool get isPaid => balanceDue <= 0.005;

  String get effectiveStatus =>
      statusLabel ?? (isPaid ? 'مدفوعة' : 'بانتظار السداد');
}

/// فاتورة A4 جاهزة للطباعة: بنود، ضريبة، خصم، باقٍ، QR تحقق وختم.
/// Print-ready A4 invoice: items, tax, discount, balance, verify-QR, seal.
class SukoonInvoiceDoc extends StatelessWidget {
  const SukoonInvoiceDoc({super.key, required this.data, this.onTap});

  final SukoonInvoiceData data;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final SukoonInvoiceData d = data;
    Widget moneyRow(String label, double value, {bool strong = false}) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                label,
                style:
                    (strong
                            ? theme.textTheme.titleSmall
                            : theme.textTheme.bodySmall)
                        ?.copyWith(
                          color: strong
                              ? scheme.onSurface
                              : scheme.onSurfaceVariant,
                          fontWeight: strong
                              ? FontWeight.w800
                              : FontWeight.w500,
                        ),
              ),
            ),
            Text(
              SukoonDocFormat.money(value, d.currency),
              style:
                  (strong
                          ? theme.textTheme.titleSmall
                          : theme.textTheme.bodySmall)
                      ?.copyWith(
                        color: strong ? scheme.primary : scheme.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
            ),
          ],
        ),
      );
    }

    final Widget doc = _DocShell(
      semanticLabel:
          'فاتورة ${d.number} من ${d.issuer} إلى ${d.client}، '
          'الإجمالي ${SukoonDocFormat.money(d.total, d.currency)}، '
          '${d.effectiveStatus}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _docHeading(
            context,
            brand: d.issuer,
            title: 'فاتورة ضريبية',
            meta: '#${d.number}',
          ),
          const SizedBox(height: SukoonSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'فاتورة إلى',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      d.client,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    'الإصدار: ${d.issuedLabel}',
                    style: theme.textTheme.bodySmall,
                  ),
                  Text(
                    'الاستحقاق: ${d.dueLabel}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: d.isPaid
                          ? scheme.primaryContainer
                          : scheme.tertiaryContainer,
                      borderRadius: _petal(999),
                    ),
                    child: Text(
                      d.effectiveStatus,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: d.isPaid
                            ? scheme.onPrimaryContainer
                            : scheme.onTertiaryContainer,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.md),
          _hairline(context),
          const SizedBox(height: SukoonSpacing.sm),
          Expanded(
            child: ListView(
              physics: const NeverScrollableScrollPhysics(),
              children: <Widget>[
                for (final SukoonInvoiceItem item in d.items)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                            top: 7,
                            end: 8,
                          ),
                          child: SukoonSeedDot(size: 5, color: scheme.tertiary),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                item.description,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                <String>[
                                  if (item.detail != null) item.detail!,
                                  '${_trimQty(item.quantity)} × '
                                      '${SukoonDocFormat.amount(item.unitPrice)}',
                                ].join(' · '),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          SukoonDocFormat.amount(item.lineTotal),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          _hairline(context),
          const SizedBox(height: SukoonSpacing.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              SukoonQrPlaceholder(data: 'sukoon-invoice:${d.number}', size: 76),
              const SizedBox(width: SukoonSpacing.md),
              Expanded(
                child: Column(
                  children: <Widget>[
                    moneyRow('المجموع الفرعي', d.subtotal),
                    if (d.discount > 0) moneyRow('الخصم', -d.discount),
                    if (d.taxRate > 0)
                      moneyRow(
                        'ضريبة القيمة المضافة '
                        '(${(d.taxRate * 100).toStringAsFixed(0)}٪)',
                        d.taxAmount,
                      ),
                    moneyRow('الإجمالي', d.total, strong: true),
                    if (d.paidAmount > 0) ...<Widget>[
                      moneyRow('المدفوع', d.paidAmount),
                      moneyRow('المتبقي', d.balanceDue, strong: true),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (d.notes != null) ...<Widget>[
            const SizedBox(height: SukoonSpacing.sm),
            Text(
              d.notes!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
    if (onTap == null) return doc;
    return GestureDetector(onTap: onTap, child: doc);
  }

  static String _trimQty(double q) =>
      q == q.roundToDouble() ? q.toInt().toString() : q.toString();
}

// ---------------------------------------------------------------------------
// Report document
// ---------------------------------------------------------------------------

/// مؤشر واحد في التقرير مع شريط نسبة.
/// One report metric with a proportion bar.
class SukoonReportMetric {
  const SukoonReportMetric({
    required this.label,
    required this.value,
    this.deltaLabel,
    this.deltaPositive = true,
    this.fraction = 0.5,
  }) : assert(fraction >= 0 && fraction <= 1);

  final String label;
  final String value;

  /// تغيّر الفترة، مثل `+١٢٪`.
  final String? deltaLabel;
  final bool deltaPositive;

  /// امتلاء الشريط 0..1.
  final double fraction;
}

/// قسم نصي في التقرير.
/// A text section of a report.
class SukoonReportSection {
  const SukoonReportSection({required this.heading, required this.body});

  final String heading;
  final String body;
}

/// بيانات تقرير A4: ملخص تنفيذي، مؤشرات، وأقسام.
/// A4 report data: executive summary, metrics and sections.
class SukoonReportData {
  const SukoonReportData({
    required this.title,
    required this.brand,
    required this.author,
    required this.dateLabel,
    required this.summary,
    this.metrics = const <SukoonReportMetric>[],
    this.sections = const <SukoonReportSection>[],
    this.reference,
  });

  final String title;
  final String brand;
  final String author;
  final String dateLabel;
  final String summary;
  final List<SukoonReportMetric> metrics;
  final List<SukoonReportSection> sections;

  /// مرجع التحقق لنمط الـ QR.
  final String? reference;
}

/// تقرير A4 جاهز للطباعة بمؤشرات مرئية وختم و QR.
/// Print-ready A4 report with visual metrics, seal and verify-QR.
class SukoonReportDoc extends StatelessWidget {
  const SukoonReportDoc({super.key, required this.data});

  final SukoonReportData data;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final SukoonReportData d = data;
    return _DocShell(
      semanticLabel: 'تقرير ${d.title}، ${d.author}، ${d.dateLabel}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _docHeading(
            context,
            brand: d.brand,
            title: 'تقرير',
            meta: d.dateLabel,
          ),
          const SizedBox(height: SukoonSpacing.lg),
          Text(
            d.title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'إعداد: ${d.author}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          Container(
            padding: const EdgeInsets.all(SukoonSpacing.md),
            decoration: BoxDecoration(
              color: scheme.primaryContainer.withValues(alpha: 0.45),
              borderRadius: _petal(SukoonRadius.md),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SukoonSeedDot(size: 7, color: scheme.tertiary),
                const SizedBox(width: SukoonSpacing.sm),
                Expanded(
                  child: Text(
                    d.summary,
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.7),
                  ),
                ),
              ],
            ),
          ),
          if (d.metrics.isNotEmpty) ...<Widget>[
            const SizedBox(height: SukoonSpacing.md),
            Wrap(
              spacing: SukoonSpacing.sm,
              runSpacing: SukoonSpacing.sm,
              children: <Widget>[
                for (final SukoonReportMetric m in d.metrics)
                  SizedBox(
                    width: 132,
                    child: Container(
                      padding: const EdgeInsets.all(SukoonSpacing.sm),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerLow,
                        borderRadius: _petal(SukoonRadius.md),
                        border: Border.all(
                          color: scheme.outlineVariant.withValues(alpha: 0.6),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            m.label,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  m.value,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              if (m.deltaLabel != null)
                                Text(
                                  m.deltaLabel!,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: m.deltaPositive
                                        ? scheme.primary
                                        : scheme.error,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(99),
                            child: _SeedProgressBar(
                              value: m.fraction,
                              height: 5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: SukoonSpacing.md),
          Expanded(
            child: ListView(
              physics: const NeverScrollableScrollPhysics(),
              children: <Widget>[
                for (final SukoonReportSection s in d.sections) ...<Widget>[
                  Text(
                    s.heading,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    s.body,
                    style: theme.textTheme.bodySmall?.copyWith(height: 1.75),
                  ),
                  const SizedBox(height: SukoonSpacing.sm),
                ],
              ],
            ),
          ),
          Row(
            children: <Widget>[
              SukoonQrPlaceholder(
                data: 'sukoon-report:${d.reference ?? d.title}',
                size: 56,
              ),
              const SizedBox(width: SukoonSpacing.sm),
              Expanded(
                child: Text(
                  'وثيقة مولّدة بهوية سكون — امسح للتحقق من الأصل.',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SukoonDocumentSeal(size: 36),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Certificate document
// ---------------------------------------------------------------------------

/// بيانات شهادة إتمام / تقدير.
/// Certificate data (completion / appreciation).
class SukoonCertificateData {
  const SukoonCertificateData({
    required this.recipient,
    required this.achievement,
    required this.issuer,
    required this.dateLabel,
    required this.credentialId,
    required this.signatory,
    this.signatoryTitle,
    this.levelLabel,
    this.intro = 'تشهد الجهة المانحة بأن',
  });

  final String recipient;

  /// ما أُنجز، مثل «أتمّ بنجاح مسار تصميم الواجهات الاحترافي».
  final String achievement;
  final String issuer;
  final String dateLabel;

  /// رقم الاعتماد — يغذّي نمط الـ QR أيضًا.
  final String credentialId;
  final String signatory;
  final String? signatoryTitle;

  /// شارة المستوى («بامتياز»، «المستوى الذهبي»…).
  final String? levelLabel;
  final String intro;
}

/// شهادة A4 فاخرة: إطار بتلة مزدوج، ختم ذهبي، توقيع و QR اعتماد.
/// Luxury A4 certificate: double petal frame, gold seal, signature, QR.
class SukoonCertificateDoc extends StatelessWidget {
  const SukoonCertificateDoc({super.key, required this.data});

  final SukoonCertificateData data;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final SukoonCertificateData d = data;
    return _DocShell(
      semanticLabel:
          'شهادة ${d.recipient} من ${d.issuer}، اعتماد ${d.credentialId}',
      watermark: false,
      child: Container(
        padding: const EdgeInsets.all(SukoonSpacing.lg),
        decoration: BoxDecoration(
          borderRadius: _petal(SukoonRadius.md),
          border: Border.all(
            color: scheme.tertiary.withValues(alpha: 0.65),
            width: 1.4,
          ),
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: SukoonSpacing.md,
            vertical: SukoonSpacing.lg,
          ),
          decoration: BoxDecoration(
            borderRadius: _petal(SukoonRadius.sm),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.9),
            ),
          ),
          child: Column(
            children: <Widget>[
              const SukoonDocumentSeal(size: 64),
              const SizedBox(height: SukoonSpacing.md),
              Text(
                'شهادة إتمام',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: scheme.primary,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 6),
              _hairline(context),
              const SizedBox(height: SukoonSpacing.lg),
              Text(
                d.intro,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: SukoonSpacing.sm),
              Text(
                d.recipient,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: scheme.onSurface,
                ),
              ),
              if (d.levelLabel != null) ...<Widget>[
                const SizedBox(height: SukoonSpacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.tertiaryContainer,
                    borderRadius: _petal(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.workspace_premium_rounded,
                        size: 16,
                        color: scheme.onTertiaryContainer,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        d.levelLabel!,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onTertiaryContainer,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: SukoonSpacing.md),
              Text(
                d.achievement,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(height: 1.8),
              ),
              const Spacer(),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          d.signatory,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        Container(
                          width: 110,
                          height: 1,
                          margin: const EdgeInsets.symmetric(vertical: 5),
                          color: scheme.outline,
                        ),
                        Text(
                          d.signatoryTitle ?? d.issuer,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          d.dateLabel,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    children: <Widget>[
                      SukoonQrPlaceholder(
                        data: 'sukoon-credential:${d.credentialId}',
                        size: 68,
                      ),
                      const SizedBox(height: 5),
                      Text(
                        d.credentialId,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Email templates
// ---------------------------------------------------------------------------

/// نوع قالب البريد.
/// Email template kind.
enum SukoonEmailKind {
  /// ترحيب بمستخدم جديد.
  welcome,

  /// إيصال عملية / طلب.
  receipt,

  /// نشرة دورية.
  newsletter,
}

/// سطر تفاصيل في إيصال البريد (تسمية + قيمة).
/// One detail line in a receipt email.
class SukoonEmailLine {
  const SukoonEmailLine(this.label, this.value);

  final String label;
  final String value;
}

/// بيانات بريد واحد — الأقسام تُركّب حسب [kind].
/// One email's data; sections compose per [kind].
class SukoonEmailData {
  const SukoonEmailData({
    required this.kind,
    required this.brand,
    required this.subject,
    required this.headline,
    required this.body,
    this.ctaLabel,
    this.heroLabel,
    this.lines = const <SukoonEmailLine>[],
    this.totalLabel,
    this.footerNote = 'وصلك هذا البريد لأنك مشترك في سكون.',
    this.unsubscribeLabel = 'إلغاء الاشتراك',
  });

  final SukoonEmailKind kind;
  final String brand;
  final String subject;
  final String headline;
  final String body;
  final String? ctaLabel;

  /// نص فوق تدرّج البطل (شارة صغيرة).
  final String? heroLabel;

  /// أسطر الإيصال (تظهر في أي نوع إن وُجدت).
  final List<SukoonEmailLine> lines;

  /// سطر الإجمالي المميز أسفل الأسطر.
  final String? totalLabel;
  final String footerNote;
  final String unsubscribeLabel;
}

/// إطار معاينة بريد فاخر: شريط موضوع، ترويسة، بطل متدرج، جسم،
/// زر إجراء، أسطر إيصال اختيارية وتذييل.
/// Luxury email preview frame: subject bar, header, gradient hero,
/// body, CTA, optional receipt lines and footer.
///
/// ```dart
/// SukoonEmailTemplateKit(
///   data: SukoonContentSamples.welcomeEmail,
///   onCta: () {},
/// )
/// ```
class SukoonEmailTemplateKit extends StatelessWidget {
  const SukoonEmailTemplateKit({
    super.key,
    required this.data,
    this.onCta,
    this.onUnsubscribe,
  });

  final SukoonEmailData data;
  final VoidCallback? onCta;
  final VoidCallback? onUnsubscribe;

  IconData get _kindIcon => switch (data.kind) {
    SukoonEmailKind.welcome => Icons.waving_hand_rounded,
    SukoonEmailKind.receipt => Icons.receipt_long_rounded,
    SukoonEmailKind.newsletter => Icons.mark_email_unread_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final SukoonEmailData d = data;
    return Semantics(
      container: true,
      label: 'معاينة بريد: ${d.subject}',
      child: Container(
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLowest,
          borderRadius: _petal(),
          border: Border.all(
            color: scheme.outlineVariant.withValues(alpha: 0.7),
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: scheme.shadow.withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: _petal().resolve(Directionality.of(context)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              // Subject bar (mail-client chrome).
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: SukoonSpacing.md,
                  vertical: SukoonSpacing.sm,
                ),
                color: scheme.surfaceContainerLow,
                child: Row(
                  children: <Widget>[
                    for (final Color dot in <Color>[
                      scheme.error.withValues(alpha: 0.75),
                      scheme.tertiary,
                      scheme.primary,
                    ]) ...<Widget>[
                      Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: dot,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        d.subject,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Icon(_kindIcon, size: 18, color: scheme.primary),
                  ],
                ),
              ),
              // Header: seal + brand.
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  SukoonSpacing.lg,
                  SukoonSpacing.md,
                  SukoonSpacing.lg,
                  0,
                ),
                child: Row(
                  children: <Widget>[
                    const SukoonDocumentSeal(size: 30),
                    const SizedBox(width: SukoonSpacing.sm),
                    Text(
                      d.brand,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const Spacer(),
                    SukoonSeedDot(size: 7, color: scheme.tertiary),
                  ],
                ),
              ),
              // Hero: aurora-ish gradient with headline.
              Container(
                margin: const EdgeInsets.all(SukoonSpacing.lg),
                padding: const EdgeInsets.all(SukoonSpacing.lg),
                decoration: BoxDecoration(
                  borderRadius: _petal(SukoonRadius.md),
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                    colors: <Color>[
                      scheme.primary,
                      Color.lerp(scheme.primary, scheme.tertiary, 0.45)!,
                      scheme.tertiary,
                    ],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (d.heroLabel != null) ...<Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: _petal(999),
                        ),
                        child: Text(
                          d.heroLabel!,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: SukoonSpacing.sm),
                    ],
                    Text(
                      d.headline,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: SukoonSpacing.lg,
                ),
                child: Text(
                  d.body,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.8),
                ),
              ),
              if (d.lines.isNotEmpty) ...<Widget>[
                const SizedBox(height: SukoonSpacing.md),
                Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: SukoonSpacing.lg,
                  ),
                  padding: const EdgeInsets.all(SukoonSpacing.md),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLow,
                    borderRadius: _petal(SukoonRadius.md),
                  ),
                  child: Column(
                    children: <Widget>[
                      for (final SukoonEmailLine line in d.lines)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  line.label,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              Text(
                                line.value,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (d.totalLabel != null) ...<Widget>[
                        const SizedBox(height: 6),
                        _hairline(context),
                        const SizedBox(height: 6),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                'الإجمالي',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            Text(
                              d.totalLabel!,
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: scheme.primary,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              if (d.ctaLabel != null) ...<Widget>[
                const SizedBox(height: SukoonSpacing.lg),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: SukoonSpacing.lg,
                  ),
                  child: _SeedButton(
                    label: d.ctaLabel!,
                    onTap: onCta,
                    icon: Icons.arrow_back_rounded,
                  ),
                ),
              ],
              const SizedBox(height: SukoonSpacing.lg),
              Container(
                padding: const EdgeInsets.all(SukoonSpacing.md),
                color: scheme.surfaceContainerLow,
                child: Column(
                  children: <Widget>[
                    Text(
                      d.footerNote,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 4),
                    GestureDetector(
                      onTap: onUnsubscribe,
                      child: Semantics(
                        button: true,
                        label: d.unsubscribeLabel,
                        child: Text(
                          d.unsubscribeLabel,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// زر البذرة الأساسي المشترك (هبوط / بريد / متجر).
/// Shared primary seed button.
class _SeedButton extends StatelessWidget {
  const _SeedButton({
    required this.label,
    this.onTap,
    this.icon,
    this.filled = true,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: SukoonSpacing.touch),
          padding: const EdgeInsets.symmetric(
            horizontal: SukoonSpacing.lg,
            vertical: 13,
          ),
          decoration: BoxDecoration(
            color: filled ? scheme.primary : Colors.transparent,
            borderRadius: _petal(999),
            border: filled
                ? null
                : Border.all(color: scheme.outline, width: 1.2),
            boxShadow: filled
                ? <BoxShadow>[
                    BoxShadow(
                      color: scheme.primary.withValues(alpha: 0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: filled ? scheme.onPrimary : scheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (icon != null) ...<Widget>[
                const SizedBox(width: 8),
                Icon(
                  icon,
                  size: 18,
                  color: filled ? scheme.tertiary : scheme.primary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Landing kit — composable sections + one-liner page
// ---------------------------------------------------------------------------

/// ميزة واحدة في شبكة المزايا.
/// One feature in the features grid.
class SukoonLandingFeature {
  const SukoonLandingFeature({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;
}

/// خطة تسعير — السعر الشهري والسنوي (للكل شهر عند الدفع السنوي).
/// Pricing plan; [yearlyPerMonth] is the per-month price billed yearly.
class SukoonPricingPlan {
  const SukoonPricingPlan({
    required this.name,
    required this.monthlyPrice,
    required this.yearlyPerMonth,
    required this.features,
    this.tagline,
    this.highlighted = false,
    this.ctaLabel = 'ابدأ الآن',
    this.currency = 'ر.س',
  });

  final String name;
  final double monthlyPrice;
  final double yearlyPerMonth;
  final List<String> features;
  final String? tagline;

  /// الخطة المميزة: إطار ذهبي وشارة «الأكثر اختيارًا».
  final bool highlighted;
  final String ctaLabel;
  final String currency;

  /// السعر المعروض حسب دورة الفوترة.
  double priceFor({required bool yearly}) =>
      yearly ? yearlyPerMonth : monthlyPrice;

  /// نسبة التوفير السنوي 0..1.
  double get yearlySaving => monthlyPrice <= 0
      ? 0
      : (1 - yearlyPerMonth / monthlyPrice).clamp(0.0, 1.0);
}

/// سؤال شائع.
/// One FAQ entry.
class SukoonFaqItem {
  const SukoonFaqItem({required this.question, required this.answer});

  final String question;
  final String answer;
}

/// شهادة عميل.
/// One testimonial.
class SukoonTestimonial {
  const SukoonTestimonial({
    required this.quote,
    required this.name,
    required this.role,
    this.rating = 5,
  }) : assert(rating >= 0 && rating <= 5);

  final String quote;
  final String name;
  final String role;
  final int rating;
}

/// عنوان قسم موحّد: شارة بذرة + عنوان + وصف.
/// Shared section heading (seed eyebrow + title + subtitle).
class SukoonLandingSectionTitle extends StatelessWidget {
  const SukoonLandingSectionTitle({
    super.key,
    required this.title,
    this.eyebrow,
    this.subtitle,
    this.center = true,
  });

  final String title;
  final String? eyebrow;
  final String? subtitle;
  final bool center;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final CrossAxisAlignment align = center
        ? CrossAxisAlignment.center
        : CrossAxisAlignment.start;
    return Column(
      crossAxisAlignment: align,
      children: <Widget>[
        if (eyebrow != null) ...<Widget>[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SukoonSeedDot(size: 7, color: scheme.tertiary),
              const SizedBox(width: 7),
              Text(
                eyebrow!,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.sm),
        ],
        Text(
          title,
          textAlign: center ? TextAlign.center : TextAlign.start,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w900,
            height: 1.35,
          ),
        ),
        if (subtitle != null) ...<Widget>[
          const SizedBox(height: SukoonSpacing.sm),
          Text(
            subtitle!,
            textAlign: center ? TextAlign.center : TextAlign.start,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.7,
            ),
          ),
        ],
      ],
    );
  }
}

/// قسم البطل: شارة، عنوان ضخم، وصف، زرا إجراء، وخلفية شفق إجرائية.
/// Hero section: badge, display headline, subcopy, dual CTA, aurora art.
class SukoonLandingHero extends StatelessWidget {
  const SukoonLandingHero({
    super.key,
    required this.headline,
    this.subheadline,
    this.badge,
    this.primaryCtaLabel = 'ابدأ مجانًا',
    this.secondaryCtaLabel,
    this.onPrimaryCta,
    this.onSecondaryCta,
    this.socialProof,
  });

  final String headline;
  final String? subheadline;
  final String? badge;
  final String primaryCtaLabel;
  final String? secondaryCtaLabel;
  final VoidCallback? onPrimaryCta;
  final VoidCallback? onSecondaryCta;

  /// سطر إثبات اجتماعي صغير أسفل الأزرار.
  final String? socialProof;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: SukoonSpacing.lg,
        vertical: SukoonSpacing.xxl + 12,
      ),
      decoration: BoxDecoration(
        borderRadius: _petal(SukoonRadius.xl),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: <Color>[
            scheme.primaryContainer.withValues(alpha: 0.55),
            scheme.surfaceContainerLowest,
            scheme.tertiaryContainer.withValues(alpha: 0.6),
          ],
        ),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Stack(
        children: <Widget>[
          // Procedural aurora blobs behind the copy.
          PositionedDirectional(
            top: -70,
            end: -50,
            child: _AuroraBlob(color: scheme.tertiary, size: 190),
          ),
          PositionedDirectional(
            bottom: -90,
            start: -60,
            child: _AuroraBlob(color: scheme.primary, size: 210),
          ),
          Column(
            children: <Widget>[
              if (badge != null) ...<Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLowest.withValues(
                      alpha: 0.85,
                    ),
                    borderRadius: _petal(999),
                    border: Border.all(
                      color: scheme.tertiary.withValues(alpha: 0.6),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      SukoonSeedDot(size: 7, color: scheme.tertiary),
                      const SizedBox(width: 7),
                      Flexible(
                        child: Text(
                          badge!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: scheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: SukoonSpacing.lg),
              ],
              Text(
                headline,
                textAlign: TextAlign.center,
                style: theme.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  height: 1.3,
                ),
              ),
              if (subheadline != null) ...<Widget>[
                const SizedBox(height: SukoonSpacing.md),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Text(
                    subheadline!,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.8,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: SukoonSpacing.xl),
              Wrap(
                spacing: SukoonSpacing.sm,
                runSpacing: SukoonSpacing.sm,
                alignment: WrapAlignment.center,
                children: <Widget>[
                  _SeedButton(
                    label: primaryCtaLabel,
                    onTap: onPrimaryCta,
                    icon: Icons.arrow_back_rounded,
                  ),
                  if (secondaryCtaLabel != null)
                    _SeedButton(
                      label: secondaryCtaLabel!,
                      onTap: onSecondaryCta,
                      filled: false,
                    ),
                ],
              ),
              if (socialProof != null) ...<Widget>[
                const SizedBox(height: SukoonSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    for (int i = 0; i < 5; i++)
                      Icon(
                        Icons.star_rounded,
                        size: 16,
                        color: scheme.tertiary,
                      ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        socialProof!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _AuroraBlob extends StatelessWidget {
  const _AuroraBlob({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: <Color>[
              color.withValues(alpha: 0.30),
              color.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }
}

/// شبكة المزايا — أعمدة متجاوبة (هاتف: ١–٢، ويب: حتى ٣).
/// Features grid; responsive columns (phone 1–2, web up to 3).
class SukoonLandingFeatures extends StatelessWidget {
  const SukoonLandingFeatures({
    super.key,
    required this.features,
    this.title = 'لماذا يختارنا المحترفون؟',
    this.eyebrow = 'المزايا',
    this.subtitle,
  });

  final List<SukoonLandingFeature> features;
  final String title;
  final String? eyebrow;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Column(
      children: <Widget>[
        SukoonLandingSectionTitle(
          title: title,
          eyebrow: eyebrow,
          subtitle: subtitle,
        ),
        const SizedBox(height: SukoonSpacing.xl),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints c) {
            final int cols = c.maxWidth >= 900
                ? 3
                : c.maxWidth >= 560
                ? 2
                : 1;
            final double w =
                (c.maxWidth - SukoonSpacing.md * (cols - 1)) / cols;
            return Wrap(
              spacing: SukoonSpacing.md,
              runSpacing: SukoonSpacing.md,
              children: <Widget>[
                for (final SukoonLandingFeature f in features)
                  SizedBox(
                    width: w,
                    child: Container(
                      padding: const EdgeInsets.all(SukoonSpacing.lg),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerLowest,
                        borderRadius: _petal(),
                        border: Border.all(
                          color: scheme.outlineVariant.withValues(alpha: 0.65),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: scheme.primaryContainer,
                              borderRadius: _petal(SukoonRadius.md),
                            ),
                            child: Icon(
                              f.icon,
                              color: scheme.onPrimaryContainer,
                              size: 24,
                            ),
                          ),
                          const SizedBox(height: SukoonSpacing.md),
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  f.title,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              SukoonSeedDot(size: 6, color: scheme.tertiary),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            f.body,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                              height: 1.75,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// قسم التسعير: مبدّل شهري/سنوي، خطط بخطة مميزة مبرزة، و callback اختيار.
/// Pricing section: monthly/yearly toggle, highlighted plan, selection
/// callback. Prices re-render from [SukoonPricingPlan.priceFor].
class SukoonLandingPricing extends StatefulWidget {
  const SukoonLandingPricing({
    super.key,
    required this.plans,
    this.title = 'تسعير هادئ، بلا مفاجآت',
    this.eyebrow = 'الأسعار',
    this.subtitle,
    this.initialYearly = false,
    this.onPlanSelected,
    this.onBillingChanged,
  });

  final List<SukoonPricingPlan> plans;
  final String title;
  final String? eyebrow;
  final String? subtitle;
  final bool initialYearly;

  /// يُستدعى عند اختيار خطة مع دورة الفوترة الحالية.
  final void Function(SukoonPricingPlan plan, bool yearly)? onPlanSelected;
  final ValueChanged<bool>? onBillingChanged;

  @override
  State<SukoonLandingPricing> createState() => _SukoonLandingPricingState();
}

class _SukoonLandingPricingState extends State<SukoonLandingPricing> {
  late bool _yearly = widget.initialYearly;

  void _setYearly(bool value) {
    if (_yearly == value) return;
    setState(() => _yearly = value);
    widget.onBillingChanged?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Column(
      children: <Widget>[
        SukoonLandingSectionTitle(
          title: widget.title,
          eyebrow: widget.eyebrow,
          subtitle: widget.subtitle,
        ),
        const SizedBox(height: SukoonSpacing.lg),
        // Billing toggle pill.
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: scheme.surfaceContainer,
            borderRadius: _petal(999),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.7),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (final (String label, bool yearly) in <(String, bool)>[
                ('شهري', false),
                ('سنوي', true),
              ])
                Semantics(
                  button: true,
                  selected: _yearly == yearly,
                  label: 'فوترة $label',
                  child: GestureDetector(
                    onTap: () => _setYearly(yearly),
                    child: AnimatedContainer(
                      duration: reduceMotion
                          ? Duration.zero
                          : SukoonMotion.bloom,
                      curve: SukoonMotion.bloomCurve,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: _yearly == yearly
                            ? scheme.primary
                            : Colors.transparent,
                        borderRadius: _petal(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            label,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: _yearly == yearly
                                  ? scheme.onPrimary
                                  : scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (yearly) ...<Widget>[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: scheme.tertiaryContainer,
                                borderRadius: _petal(999),
                              ),
                              child: Text(
                                'وفّر ٢٠٪',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: scheme.onTertiaryContainer,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: SukoonSpacing.xl),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints c) {
            final int cols = c.maxWidth >= 860
                ? math.min(3, widget.plans.length)
                : c.maxWidth >= 560
                ? 2
                : 1;
            final double w =
                (c.maxWidth - SukoonSpacing.md * (cols - 1)) / cols;
            return Wrap(
              spacing: SukoonSpacing.md,
              runSpacing: SukoonSpacing.md,
              alignment: WrapAlignment.center,
              children: <Widget>[
                for (final SukoonPricingPlan plan in widget.plans)
                  SizedBox(width: w, child: _planCard(context, plan)),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _planCard(BuildContext context, SukoonPricingPlan plan) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double price = plan.priceFor(yearly: _yearly);
    return Container(
      padding: const EdgeInsets.all(SukoonSpacing.lg),
      decoration: BoxDecoration(
        color: plan.highlighted
            ? scheme.primaryContainer.withValues(alpha: 0.5)
            : scheme.surfaceContainerLowest,
        borderRadius: _petal(),
        border: Border.all(
          color: plan.highlighted
              ? scheme.tertiary
              : scheme.outlineVariant.withValues(alpha: 0.65),
          width: plan.highlighted ? 1.8 : 1,
        ),
        boxShadow: plan.highlighted
            ? <BoxShadow>[
                BoxShadow(
                  color: scheme.tertiary.withValues(alpha: 0.25),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  plan.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              if (plan.highlighted)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.tertiary,
                    borderRadius: _petal(999),
                  ),
                  child: Text(
                    'الأكثر اختيارًا',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onTertiary,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
            ],
          ),
          if (plan.tagline != null) ...<Widget>[
            const SizedBox(height: 4),
            Text(
              plan.tagline!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: SukoonSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                SukoonDocFormat.amount(price).replaceAll('.00', ''),
                style: theme.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: scheme.primary,
                ),
              ),
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  '${plan.currency} / شهر',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          Text(
            _yearly ? 'تُفوتر سنويًا' : 'تُفوتر شهريًا، إلغاء في أي وقت',
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          for (final String feature in plan.features)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(
                    Icons.check_circle_rounded,
                    size: 18,
                    color: scheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      feature,
                      style: theme.textTheme.bodyMedium?.copyWith(height: 1.55),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: SukoonSpacing.lg),
          SizedBox(
            width: double.infinity,
            child: _SeedButton(
              label: plan.ctaLabel,
              filled: plan.highlighted,
              onTap: () => widget.onPlanSelected?.call(plan, _yearly),
            ),
          ),
        ],
      ),
    );
  }
}

/// أسئلة شائعة بأكورديون هادئ (فتح واحد في كل مرة افتراضيًا).
/// FAQ accordion; one open at a time by default.
class SukoonLandingFaq extends StatefulWidget {
  const SukoonLandingFaq({
    super.key,
    required this.items,
    this.title = 'أسئلة شائعة',
    this.eyebrow = 'الأسئلة',
    this.initialOpenIndex = 0,
  });

  final List<SukoonFaqItem> items;
  final String title;
  final String? eyebrow;

  /// -1 يغلق الكل.
  final int initialOpenIndex;

  @override
  State<SukoonLandingFaq> createState() => _SukoonLandingFaqState();
}

class _SukoonLandingFaqState extends State<SukoonLandingFaq> {
  late int _open = widget.initialOpenIndex;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Column(
      children: <Widget>[
        SukoonLandingSectionTitle(title: widget.title, eyebrow: widget.eyebrow),
        const SizedBox(height: SukoonSpacing.xl),
        for (int i = 0; i < widget.items.length; i++) ...<Widget>[
          Container(
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLowest,
              borderRadius: _petal(SukoonRadius.md),
              border: Border.all(
                color: _open == i
                    ? scheme.tertiary.withValues(alpha: 0.7)
                    : scheme.outlineVariant.withValues(alpha: 0.65),
              ),
            ),
            child: Column(
              children: <Widget>[
                Semantics(
                  button: true,
                  expanded: _open == i,
                  label: widget.items[i].question,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _open = _open == i ? -1 : i),
                    child: Padding(
                      padding: const EdgeInsets.all(SukoonSpacing.md),
                      child: Row(
                        children: <Widget>[
                          SukoonSeedDot(
                            size: 7,
                            color: _open == i
                                ? scheme.tertiary
                                : scheme.outline,
                          ),
                          const SizedBox(width: SukoonSpacing.sm),
                          Expanded(
                            child: Text(
                              widget.items[i].question,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          AnimatedRotation(
                            turns: _open == i ? 0.5 : 0,
                            duration: reduceMotion
                                ? Duration.zero
                                : SukoonMotion.quick,
                            child: Icon(
                              Icons.expand_more_rounded,
                              color: scheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                AnimatedCrossFade(
                  duration: reduceMotion ? Duration.zero : SukoonMotion.travel,
                  crossFadeState: _open == i
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  firstChild: const SizedBox(width: double.infinity),
                  secondChild: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      SukoonSpacing.md,
                      0,
                      SukoonSpacing.md,
                      SukoonSpacing.md,
                    ),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        widget.items[i].answer,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.8,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: SukoonSpacing.sm),
        ],
      ],
    );
  }
}

/// بطاقات شهادات العملاء مع نجوم ذهبية وأحرف أولى.
/// Testimonial cards with gold stars and initial avatars.
class SukoonLandingTestimonials extends StatelessWidget {
  const SukoonLandingTestimonials({
    super.key,
    required this.testimonials,
    this.title = 'ماذا يقول عملاؤنا؟',
    this.eyebrow = 'الشهادات',
  });

  final List<SukoonTestimonial> testimonials;
  final String title;
  final String? eyebrow;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Column(
      children: <Widget>[
        SukoonLandingSectionTitle(title: title, eyebrow: eyebrow),
        const SizedBox(height: SukoonSpacing.xl),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints c) {
            final int cols = c.maxWidth >= 900
                ? 3
                : c.maxWidth >= 560
                ? 2
                : 1;
            final double w =
                (c.maxWidth - SukoonSpacing.md * (cols - 1)) / cols;
            return Wrap(
              spacing: SukoonSpacing.md,
              runSpacing: SukoonSpacing.md,
              children: <Widget>[
                for (final SukoonTestimonial t in testimonials)
                  SizedBox(
                    width: w,
                    child: Container(
                      padding: const EdgeInsets.all(SukoonSpacing.lg),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerLowest,
                        borderRadius: _petal(),
                        border: Border.all(
                          color: scheme.outlineVariant.withValues(alpha: 0.65),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              for (int i = 0; i < 5; i++)
                                Icon(
                                  i < t.rating
                                      ? Icons.star_rounded
                                      : Icons.star_border_rounded,
                                  size: 17,
                                  color: scheme.tertiary,
                                ),
                              const Spacer(),
                              Icon(
                                Icons.format_quote_rounded,
                                color: scheme.primaryContainer,
                                size: 26,
                              ),
                            ],
                          ),
                          const SizedBox(height: SukoonSpacing.sm),
                          Text(
                            t.quote,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              height: 1.8,
                            ),
                          ),
                          const SizedBox(height: SukoonSpacing.md),
                          Row(
                            children: <Widget>[
                              Container(
                                width: 42,
                                height: 42,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: scheme.tertiaryContainer,
                                  borderRadius: _petal(SukoonRadius.md),
                                ),
                                child: Text(
                                  t.name.isEmpty ? '؟' : t.name[0],
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: scheme.onTertiaryContainer,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                              const SizedBox(width: SukoonSpacing.sm),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      t.name,
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                    Text(
                                      t.role,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// تذييل صفحة الهبوط: علامة، روابط، وحقوق.
/// Landing footer: brand, link columns and rights line.
class SukoonLandingFooter extends StatelessWidget {
  const SukoonLandingFooter({
    super.key,
    required this.brand,
    this.tagline,
    this.links = const <String>[],
    this.onLinkTap,
    this.rightsLabel,
  });

  final String brand;
  final String? tagline;
  final List<String> links;
  final ValueChanged<String>? onLinkTap;
  final String? rightsLabel;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(SukoonSpacing.lg),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: _petal(),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Column(
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const SukoonDocumentSeal(size: 30),
              const SizedBox(width: SukoonSpacing.sm),
              Text(
                brand,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          if (tagline != null) ...<Widget>[
            const SizedBox(height: 6),
            Text(
              tagline!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
          if (links.isNotEmpty) ...<Widget>[
            const SizedBox(height: SukoonSpacing.md),
            Wrap(
              spacing: SukoonSpacing.lg,
              runSpacing: SukoonSpacing.sm,
              alignment: WrapAlignment.center,
              children: <Widget>[
                for (final String link in links)
                  Semantics(
                    button: true,
                    label: link,
                    child: GestureDetector(
                      onTap: () => onLinkTap?.call(link),
                      child: Text(
                        link,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: SukoonSpacing.md),
          _hairline(context),
          const SizedBox(height: SukoonSpacing.sm),
          Text(
            rightsLabel ?? '© ٢٠٢٦ $brand — صُنع بهدوء مع سكون',
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// تركيب أقسام الهبوط كعمود واحد — أي قسم null يُحذف.
/// Composes landing sections into one column; null sections are omitted.
/// Use it inside your own scroll view, or prefer [SukoonLandingPage].
class SukoonLandingKit extends StatelessWidget {
  const SukoonLandingKit({
    super.key,
    this.hero,
    this.features,
    this.pricing,
    this.testimonials,
    this.faq,
    this.footer,
    this.sectionGap = 56,
  });

  final Widget? hero;
  final Widget? features;
  final Widget? pricing;
  final Widget? testimonials;
  final Widget? faq;
  final Widget? footer;
  final double sectionGap;

  @override
  Widget build(BuildContext context) {
    final List<Widget> sections = <Widget>[
      ?hero,
      ?features,
      ?pricing,
      ?testimonials,
      ?faq,
      ?footer,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (int i = 0; i < sections.length; i++) ...<Widget>[
          if (i > 0) SizedBox(height: sectionGap),
          sections[i],
        ],
      ],
    );
  }
}

/// صفحة هبوط فاخرة كاملة بسطر واحد — هاتف وويب، عربي RTL أولًا.
/// A finished luxury landing page in one constructor call (phone + web,
/// Arabic RTL first). Only [brand] and [headline] are required; every
/// section ships with polished Arabic defaults you can override.
///
/// ```dart
/// SukoonLandingPage(
///   brand: 'سكون',
///   headline: 'تصميم هادئ… يليق بمنتجك',
///   onPrimaryCta: () => Navigator.of(context).pushNamed('/start'),
/// )
/// ```
class SukoonLandingPage extends StatelessWidget {
  const SukoonLandingPage({
    super.key,
    required this.brand,
    required this.headline,
    this.subheadline =
        'منظومة تصميم عربية أولًا: مكونات هادئة وفاخرة، حركة بذرة '
        'مميزة، وتجربة متكاملة على الهاتف والويب من قاعدة كود واحدة.',
    this.badge = 'الإصدار الجديد متاح الآن',
    this.primaryCtaLabel = 'ابدأ مجانًا',
    this.secondaryCtaLabel = 'شاهد العرض',
    this.onPrimaryCta,
    this.onSecondaryCta,
    this.features,
    this.plans,
    this.testimonials,
    this.faq,
    this.onPlanSelected,
    this.onFooterLinkTap,
    this.maxContentWidth = 1120,
    this.scrollable = true,
  });

  final String brand;
  final String headline;
  final String? subheadline;
  final String? badge;
  final String primaryCtaLabel;
  final String? secondaryCtaLabel;
  final VoidCallback? onPrimaryCta;
  final VoidCallback? onSecondaryCta;

  /// تجاوزات اختيارية؛ الافتراضيات عربية جاهزة للنشر.
  final List<SukoonLandingFeature>? features;
  final List<SukoonPricingPlan>? plans;
  final List<SukoonTestimonial>? testimonials;
  final List<SukoonFaqItem>? faq;
  final void Function(SukoonPricingPlan plan, bool yearly)? onPlanSelected;
  final ValueChanged<String>? onFooterLinkTap;

  /// أقصى عرض للمحتوى على الويب.
  final double maxContentWidth;

  /// false عندما تضع الصفحة داخل ScrollView خاص بك.
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final Widget kit = SukoonLandingKit(
      hero: SukoonLandingHero(
        headline: headline,
        subheadline: subheadline,
        badge: badge,
        primaryCtaLabel: primaryCtaLabel,
        secondaryCtaLabel: secondaryCtaLabel,
        onPrimaryCta: onPrimaryCta,
        onSecondaryCta: onSecondaryCta,
        socialProof: 'يثق بنا أكثر من ١٢٬٠٠٠ فريق منتج',
      ),
      features: SukoonLandingFeatures(
        features: features ?? SukoonContentSamples.landingFeatures,
      ),
      pricing: SukoonLandingPricing(
        plans: plans ?? SukoonContentSamples.pricingPlans,
        onPlanSelected: onPlanSelected,
      ),
      testimonials: SukoonLandingTestimonials(
        testimonials: testimonials ?? SukoonContentSamples.testimonials,
      ),
      faq: SukoonLandingFaq(items: faq ?? SukoonContentSamples.faq),
      footer: SukoonLandingFooter(
        brand: brand,
        tagline: 'هدوء يُصمَّم، وفخامة تُبنى.',
        links: const <String>['المنتج', 'الأسعار', 'الوثائق', 'الدعم'],
        onLinkTap: onFooterLinkTap,
      ),
    );
    final Widget centered = Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxContentWidth),
        child: Padding(
          padding: const EdgeInsets.all(SukoonSpacing.page),
          child: kit,
        ),
      ),
    );
    if (!scrollable) return centered;
    return SingleChildScrollView(child: centered);
  }
}

// ---------------------------------------------------------------------------
// Storefront sections
// ---------------------------------------------------------------------------

/// منتج متجر — فنه إجرائي من [seed]، بلا صور خارجية.
/// Store product; its art is procedural from [seed], no external images.
class SukoonStoreProduct {
  const SukoonStoreProduct({
    required this.id,
    required this.name,
    required this.price,
    this.oldPrice,
    this.tag,
    this.rating = 4.8,
    this.seed = 0,
    this.currency = 'ر.س',
  });

  final String id;
  final String name;
  final double price;

  /// السعر قبل الخصم؛ تُحسب نسبة الخصم منه.
  final double? oldPrice;

  /// شارة («جديد»، «الأكثر مبيعًا»…).
  final String? tag;
  final double rating;
  final int seed;
  final String currency;

  /// نسبة الخصم 0..1 (صفر بلا سعر قديم).
  double get discountFraction =>
      (oldPrice == null || oldPrice! <= price) ? 0 : 1 - price / oldPrice!;
}

/// فن منتج إجرائي: تدرج مريمي/ذهبي وبتلات وبذرة، حتمي من البذرة.
/// Procedural product art: sage/gold gradient, petals and a seed.
class SukoonStoreProductArt extends StatelessWidget {
  const SukoonStoreProductArt({super.key, required this.seed, this.height});

  final int seed;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      size: Size(double.infinity, height ?? 150),
      painter: _ProductArtPainter(
        seed: seed,
        primary: scheme.primary,
        container: scheme.primaryContainer,
        seedColor: scheme.tertiary,
        surface: scheme.surfaceContainerLowest,
      ),
    );
  }
}

class _ProductArtPainter extends CustomPainter {
  const _ProductArtPainter({
    required this.seed,
    required this.primary,
    required this.container,
    required this.seedColor,
    required this.surface,
  });

  final int seed;
  final Color primary;
  final Color container;
  final Color seedColor;
  final Color surface;

  double _rand(int i) {
    int h = (seed * 2654435761 + i * 40503) & 0x7fffffff;
    h = (h * 1103515245 + 12345) & 0x7fffffff;
    return h / 0x7fffffff;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[
            container,
            surface,
            seedColor.withValues(alpha: 0.35),
          ],
        ).createShader(rect),
    );
    // Layered petals rising from the seed corner.
    for (int i = 0; i < 4; i++) {
      final double t = i / 4;
      final Offset c = Offset(
        size.width * (0.22 + 0.18 * i + _rand(i) * 0.06),
        size.height * (0.86 - 0.16 * i),
      );
      final double r = size.height * (0.34 - 0.05 * i);
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..color = Color.lerp(
            primary,
            seedColor,
            t,
          )!.withValues(alpha: 0.16 + 0.10 * i),
      );
    }
    // Golden seed, the product's heart.
    final Offset heart = Offset(size.width * 0.5, size.height * 0.46);
    final double hr = size.height * 0.16;
    final Path drop = Path()
      ..moveTo(heart.dx, heart.dy - hr)
      ..quadraticBezierTo(
        heart.dx + hr * 0.85,
        heart.dy + hr * 0.1,
        heart.dx,
        heart.dy + hr,
      )
      ..quadraticBezierTo(
        heart.dx - hr * 0.85,
        heart.dy + hr * 0.1,
        heart.dx,
        heart.dy - hr,
      );
    canvas.drawPath(drop, Paint()..color = seedColor);
    canvas.drawCircle(
      heart + Offset(0, hr * 0.28),
      hr * 0.24,
      Paint()..color = Colors.black.withValues(alpha: 0.25),
    );
    // Sparkle seeds.
    for (int i = 0; i < 7; i++) {
      canvas.drawCircle(
        Offset(size.width * _rand(10 + i), size.height * _rand(30 + i) * 0.7),
        2 + _rand(50 + i) * 2.5,
        Paint()..color = seedColor.withValues(alpha: 0.55),
      );
    }
  }

  @override
  bool shouldRepaint(_ProductArtPainter old) =>
      old.seed != seed || old.primary != primary || old.seedColor != seedColor;
}

/// بطاقة منتج: فن إجرائي، شارة، سعر وخصم، تقييم وزر سلة.
/// Product card: procedural art, tag, price/discount, rating, cart CTA.
class SukoonStoreProductCard extends StatelessWidget {
  const SukoonStoreProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.onAddToCart,
  });

  final SukoonStoreProduct product;
  final VoidCallback? onTap;
  final VoidCallback? onAddToCart;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final SukoonStoreProduct p = product;
    return Semantics(
      container: true,
      label:
          '${p.name}، ${SukoonDocFormat.money(p.price, p.currency)}، '
          'تقييم ${p.rating}',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLowest,
            borderRadius: _petal(),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.65),
            ),
          ),
          child: ClipRRect(
            borderRadius: _petal().resolve(Directionality.of(context)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Stack(
                  children: <Widget>[
                    SukoonStoreProductArt(seed: p.seed, height: 140),
                    if (p.tag != null)
                      PositionedDirectional(
                        top: 12,
                        start: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.tertiary,
                            borderRadius: _petal(999),
                          ),
                          child: Text(
                            p.tag!,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onTertiary,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    if (p.discountFraction > 0)
                      PositionedDirectional(
                        top: 12,
                        end: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.error,
                            borderRadius: _petal(999),
                          ),
                          child: Text(
                            '-${(p.discountFraction * 100).round()}٪',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onError,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.all(SukoonSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        p.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: <Widget>[
                          Icon(
                            Icons.star_rounded,
                            size: 16,
                            color: scheme.tertiary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            p.rating.toStringAsFixed(1),
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const Spacer(),
                          if (p.oldPrice != null)
                            Text(
                              SukoonDocFormat.amount(p.oldPrice!),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: SukoonSpacing.sm),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              SukoonDocFormat.money(p.price, p.currency),
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: scheme.primary,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          Semantics(
                            button: true,
                            label: 'أضف ${p.name} إلى السلة',
                            child: GestureDetector(
                              onTap: onAddToCart,
                              child: Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: scheme.primary,
                                  borderRadius: _petal(SukoonRadius.md),
                                ),
                                child: Icon(
                                  Icons.shopping_bag_rounded,
                                  color: scheme.onPrimary,
                                  size: 21,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// شبكة منتجات متجاوبة (هاتف عمودان، ويب حتى أربعة).
/// Responsive product grid (2 columns on phone, up to 4 on web).
class SukoonStoreProductGrid extends StatelessWidget {
  const SukoonStoreProductGrid({
    super.key,
    required this.products,
    this.onProductTap,
    this.onAddToCart,
  });

  final List<SukoonStoreProduct> products;
  final ValueChanged<SukoonStoreProduct>? onProductTap;
  final ValueChanged<SukoonStoreProduct>? onAddToCart;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final int cols = c.maxWidth >= 1024
            ? 4
            : c.maxWidth >= 720
            ? 3
            : 2;
        final double w = (c.maxWidth - SukoonSpacing.md * (cols - 1)) / cols;
        return Wrap(
          spacing: SukoonSpacing.md,
          runSpacing: SukoonSpacing.md,
          children: <Widget>[
            for (final SukoonStoreProduct p in products)
              SizedBox(
                width: w,
                child: SukoonStoreProductCard(
                  product: p,
                  onTap: () => onProductTap?.call(p),
                  onAddToCart: () => onAddToCart?.call(p),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// واجهة متجر كاملة بسطر واحد: بطل + شبكة منتجات + تذييل.
/// One-call storefront: hero + product grid + footer.
///
/// ```dart
/// SukoonStorefront(
///   brand: 'متجر سكون',
///   headline: 'قطع هادئة… تُقتنى',
///   products: products,
///   onAddToCart: (p) => cart.add(p),
/// )
/// ```
class SukoonStorefront extends StatelessWidget {
  const SukoonStorefront({
    super.key,
    required this.brand,
    required this.headline,
    required this.products,
    this.subheadline,
    this.badge = 'تشكيلة الموسم',
    this.primaryCtaLabel = 'تسوّق الآن',
    this.onPrimaryCta,
    this.onProductTap,
    this.onAddToCart,
    this.productsTitle = 'مختارات لك',
    this.maxContentWidth = 1120,
    this.scrollable = true,
  });

  final String brand;
  final String headline;
  final List<SukoonStoreProduct> products;
  final String? subheadline;
  final String? badge;
  final String primaryCtaLabel;
  final VoidCallback? onPrimaryCta;
  final ValueChanged<SukoonStoreProduct>? onProductTap;
  final ValueChanged<SukoonStoreProduct>? onAddToCart;
  final String productsTitle;
  final double maxContentWidth;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final Widget content = Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxContentWidth),
        child: Padding(
          padding: const EdgeInsets.all(SukoonSpacing.page),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SukoonLandingHero(
                headline: headline,
                subheadline: subheadline,
                badge: badge,
                primaryCtaLabel: primaryCtaLabel,
                onPrimaryCta: onPrimaryCta,
                socialProof: 'شحن سريع وإرجاع مجاني خلال ٣٠ يومًا',
              ),
              const SizedBox(height: 48),
              SukoonLandingSectionTitle(
                title: productsTitle,
                eyebrow: brand,
                center: false,
              ),
              const SizedBox(height: SukoonSpacing.lg),
              SukoonStoreProductGrid(
                products: products,
                onProductTap: onProductTap,
                onAddToCart: onAddToCart,
              ),
              const SizedBox(height: 48),
              SukoonLandingFooter(
                brand: brand,
                tagline: 'هدوء يُقتنى، وفخامة تدوم.',
                links: const <String>['الشحن', 'الإرجاع', 'الدعم'],
              ),
            ],
          ),
        ),
      ),
    );
    if (!scrollable) return content;
    return SingleChildScrollView(child: content);
  }
}

// ---------------------------------------------------------------------------
// Article reader
// ---------------------------------------------------------------------------

/// بيانات مقال: فقرات، اقتباس مبرز، ووقت قراءة محسوب.
/// Article data: paragraphs, pull quote, computed reading time.
class SukoonArticleData {
  const SukoonArticleData({
    required this.title,
    required this.author,
    required this.dateLabel,
    required this.paragraphs,
    this.category,
    this.pullQuote,
    this.wordsPerMinute = 180,
  });

  final String title;
  final String author;
  final String dateLabel;
  final List<String> paragraphs;
  final String? category;

  /// اقتباس يُبرز بعد الفقرة الثانية.
  final String? pullQuote;

  /// سرعة القراءة التقديرية (كلمة/دقيقة).
  final int wordsPerMinute;

  int get wordCount => paragraphs.fold<int>(
    0,
    (int s, String p) =>
        s + p.split(RegExp(r'\s+')).where((String w) => w.isNotEmpty).length,
  );

  /// دقائق القراءة التقديرية (١ على الأقل).
  int get estimatedMinutes => math.max(1, (wordCount / wordsPerMinute).ceil());
}

/// قارئ مقالات: شريط تقدّم ببذرة ذهبية، تحكم بحجم الخط، وقت تقديري،
/// حرف أول مبرز واقتباس. التمرير داخلي أو عبر [controller] خارجي.
/// Article reader: seed progress bar, font-size controls, estimated
/// time, drop-cap opening and pull quote.
class SukoonArticleReader extends StatefulWidget {
  const SukoonArticleReader({
    super.key,
    required this.data,
    this.controller,
    this.initialFontScale = 1.0,
    this.onProgressChanged,
    this.onFontScaleChanged,
  });

  final SukoonArticleData data;

  /// متحكم تمرير خارجي اختياري (لربط التقدّم بواجهتك).
  final ScrollController? controller;
  final double initialFontScale;

  /// تقدّم القراءة 0..1 عند كل تمرير.
  final ValueChanged<double>? onProgressChanged;
  final ValueChanged<double>? onFontScaleChanged;

  @override
  State<SukoonArticleReader> createState() => _SukoonArticleReaderState();
}

class _SukoonArticleReaderState extends State<SukoonArticleReader> {
  late final ScrollController _scroll = widget.controller ?? ScrollController();
  late double _fontScale = widget.initialFontScale.clamp(0.85, 1.4);
  double _progress = 0;

  static const double _minScale = 0.85;
  static const double _maxScale = 1.4;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    if (widget.controller == null) _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    final ScrollPosition pos = _scroll.position;
    final double next = pos.maxScrollExtent <= 0
        ? 1
        : (pos.pixels / pos.maxScrollExtent).clamp(0.0, 1.0);
    if ((next - _progress).abs() > 0.001) {
      setState(() => _progress = next);
      widget.onProgressChanged?.call(next);
    }
  }

  void _bumpFont(double delta) {
    final double next = (_fontScale + delta).clamp(_minScale, _maxScale);
    if (next == _fontScale) return;
    setState(() => _fontScale = next);
    widget.onFontScaleChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final SukoonArticleData d = widget.data;
    final int percent = (_progress * 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        // Progress: hairline track, primary fill, golden seed head.
        Semantics(
          label: 'تقدّم القراءة $percent٪',
          value: '$percent٪',
          child: SizedBox(
            height: 14,
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints c) {
                final bool rtl =
                    Directionality.of(context) == TextDirection.rtl;
                final double headX =
                    (rtl ? 1 - _progress : _progress) * c.maxWidth;
                return Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    Positioned(
                      top: 5,
                      left: 0,
                      right: 0,
                      child: Container(
                        height: 4,
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 5,
                      left: rtl ? null : 0,
                      right: rtl ? 0 : null,
                      width: c.maxWidth * _progress,
                      child: Container(
                        height: 4,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: <Color>[scheme.primary, scheme.tertiary],
                          ),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 1,
                      left: headX - 6,
                      child: SukoonSeedDot(size: 12, color: scheme.tertiary),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        // Toolbar: meta + typography controls.
        Padding(
          padding: const EdgeInsets.symmetric(vertical: SukoonSpacing.sm),
          child: Row(
            children: <Widget>[
              Icon(Icons.schedule_rounded, size: 16, color: scheme.primary),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  '${d.estimatedMinutes} دقائق قراءة · $percent٪',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _FontButton(
                label: 'تصغير الخط',
                text: 'A-',
                enabled: _fontScale > _minScale,
                onTap: () => _bumpFont(-0.1),
              ),
              const SizedBox(width: 6),
              _FontButton(
                label: 'تكبير الخط',
                text: 'A+',
                enabled: _fontScale < _maxScale,
                onTap: () => _bumpFont(0.1),
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            controller: _scroll,
            padding: const EdgeInsets.only(bottom: SukoonSpacing.xxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (d.category != null) ...<Widget>[
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        borderRadius: _petal(999),
                      ),
                      child: Text(
                        d.category!,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: SukoonSpacing.md),
                ],
                Text(
                  d.title,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: SukoonSpacing.sm),
                Row(
                  children: <Widget>[
                    Container(
                      width: 38,
                      height: 38,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: scheme.tertiaryContainer,
                        borderRadius: _petal(SukoonRadius.md),
                      ),
                      child: Text(
                        d.author.isEmpty ? '؟' : d.author[0],
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: scheme.onTertiaryContainer,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(width: SukoonSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            d.author,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            d.dateLabel,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SukoonSeedDot(size: 7, color: scheme.tertiary),
                  ],
                ),
                const SizedBox(height: SukoonSpacing.lg),
                _hairline(context),
                const SizedBox(height: SukoonSpacing.lg),
                for (int i = 0; i < d.paragraphs.length; i++) ...<Widget>[
                  if (i == 0)
                    _DropCapParagraph(
                      text: d.paragraphs[i],
                      fontScale: _fontScale,
                    )
                  else
                    Text(
                      d.paragraphs[i],
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontSize: 17 * _fontScale,
                        height: 1.95,
                      ),
                    ),
                  const SizedBox(height: SukoonSpacing.md),
                  if (i == 1 && d.pullQuote != null) ...<Widget>[
                    Container(
                      padding: const EdgeInsets.all(SukoonSpacing.lg),
                      decoration: BoxDecoration(
                        color: scheme.tertiaryContainer.withValues(alpha: 0.45),
                        borderRadius: _petal(),
                        border: Border.all(
                          color: scheme.tertiary.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Column(
                        children: <Widget>[
                          Icon(
                            Icons.format_quote_rounded,
                            color: scheme.tertiary,
                            size: 28,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            d.pullQuote!,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              height: 1.7,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: SukoonSpacing.md),
                  ],
                ],
                const SizedBox(height: SukoonSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Container(width: 34, height: 1, color: scheme.outline),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: SukoonSeedDot(size: 8, color: scheme.tertiary),
                    ),
                    Container(width: 34, height: 1, color: scheme.outline),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _FontButton extends StatelessWidget {
  const _FontButton({
    required this.label,
    required this.text,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final String text;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: Container(
          width: 44,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: _petal(SukoonRadius.sm),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.8),
            ),
          ),
          child: Text(
            text,
            style: theme.textTheme.labelLarge?.copyWith(
              color: enabled ? scheme.primary : scheme.outline,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }
}

/// فقرة بحرف أول مبرز على هيئة بتلة ذهبية.
/// Opening paragraph with a petal drop-cap.
class _DropCapParagraph extends StatelessWidget {
  const _DropCapParagraph({required this.text, required this.fontScale});

  final String text;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    if (text.isEmpty) return const SizedBox.shrink();
    final String first = text[0];
    final String rest = text.substring(1);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 54 * fontScale,
          height: 54 * fontScale,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: <Color>[scheme.primary, scheme.tertiary],
            ),
            borderRadius: _petal(SukoonRadius.md),
          ),
          child: Text(
            first,
            style: TextStyle(
              color: Colors.white,
              fontSize: 30 * fontScale,
              fontWeight: FontWeight.w900,
              height: 1,
            ),
          ),
        ),
        const SizedBox(width: SukoonSpacing.sm),
        Expanded(
          child: Text(
            rest,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontSize: 17 * fontScale,
              height: 1.95,
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Book reader
// ---------------------------------------------------------------------------

/// صفحة كتاب واحدة.
/// One book page.
class SukoonBookPage {
  const SukoonBookPage({required this.body, this.heading});

  final String body;
  final String? heading;
}

/// بيانات كتاب: عنوان ومؤلف وصفحات.
/// Book data: title, author and pages.
class SukoonBookData {
  const SukoonBookData({
    required this.title,
    required this.author,
    required this.pages,
  });

  final String title;
  final String author;
  final List<SukoonBookPage> pages;
}

/// قارئ كتب: صفحات بسحب وقلب ثلاثي الأبعاد، تحكم بخط وتباعد،
/// علامة مرجعية وتقدّم بالنسبة. «التالي» في RTL يتحرك يسارًا بصريًا.
/// Book reader: swipe pages with a 3D flip transform, font/line-height
/// controls, per-page bookmark and percent progress.
class SukoonBookReader extends StatefulWidget {
  const SukoonBookReader({
    super.key,
    required this.data,
    this.initialPage = 0,
    this.onPageChanged,
    this.onBookmarkChanged,
  });

  final SukoonBookData data;
  final int initialPage;

  /// رقم الصفحة (يبدأ من صفر) عند كل تغيير.
  final ValueChanged<int>? onPageChanged;

  /// (رقم الصفحة، هل وُضعت علامة؟)
  final void Function(int page, bool bookmarked)? onBookmarkChanged;

  @override
  State<SukoonBookReader> createState() => _SukoonBookReaderState();
}

class _SukoonBookReaderState extends State<SukoonBookReader> {
  late final PageController _pages = PageController(
    initialPage: widget.initialPage.clamp(0, widget.data.pages.length - 1),
  );
  late int _page = widget.initialPage.clamp(0, widget.data.pages.length - 1);
  double _fontScale = 1.0;
  double _lineHeight = 1.9;
  final Set<int> _bookmarks = <int>{};

  int get _count => widget.data.pages.length;
  double get _progress => _count <= 1 ? 1 : (_page + 1) / _count;
  bool get _bookmarked => _bookmarks.contains(_page);

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _goTo(int page) {
    final int target = page.clamp(0, _count - 1);
    if (target == _page) return;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      _pages.jumpToPage(target);
    } else {
      _pages.animateToPage(
        target,
        duration: SukoonMotion.travel,
        curve: SukoonMotion.travelCurve,
      );
    }
  }

  void _toggleBookmark() {
    setState(() {
      if (_bookmarked) {
        _bookmarks.remove(_page);
      } else {
        _bookmarks.add(_page);
      }
    });
    widget.onBookmarkChanged?.call(_page, _bookmarked);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final SukoonBookData d = widget.data;
    final int percent = (_progress * 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        // Header: title, bookmark, typography controls.
        Row(
          children: <Widget>[
            const SukoonDocumentSeal(size: 30),
            const SizedBox(width: SukoonSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    d.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    d.author,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            _FontButton(
              label: 'تصغير خط الكتاب',
              text: 'A-',
              enabled: _fontScale > 0.85,
              onTap: () => setState(
                () => _fontScale = (_fontScale - 0.1).clamp(0.85, 1.4),
              ),
            ),
            const SizedBox(width: 6),
            _FontButton(
              label: 'تكبير خط الكتاب',
              text: 'A+',
              enabled: _fontScale < 1.4,
              onTap: () => setState(
                () => _fontScale = (_fontScale + 0.1).clamp(0.85, 1.4),
              ),
            ),
            const SizedBox(width: 6),
            Semantics(
              button: true,
              label: 'تباعد الأسطر',
              child: GestureDetector(
                onTap: () => setState(
                  () => _lineHeight = _lineHeight >= 2.2
                      ? 1.7
                      : _lineHeight + 0.25,
                ),
                child: Container(
                  width: 44,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLow,
                    borderRadius: _petal(SukoonRadius.sm),
                    border: Border.all(
                      color: scheme.outlineVariant.withValues(alpha: 0.8),
                    ),
                  ),
                  child: Icon(
                    Icons.format_line_spacing_rounded,
                    size: 19,
                    color: scheme.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Semantics(
              button: true,
              selected: _bookmarked,
              label: _bookmarked ? 'إزالة العلامة المرجعية' : 'علامة مرجعية',
              child: GestureDetector(
                onTap: _toggleBookmark,
                child: Container(
                  width: 44,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _bookmarked
                        ? scheme.tertiaryContainer
                        : scheme.surfaceContainerLow,
                    borderRadius: _petal(SukoonRadius.sm),
                    border: Border.all(
                      color: _bookmarked
                          ? scheme.tertiary
                          : scheme.outlineVariant.withValues(alpha: 0.8),
                    ),
                  ),
                  child: Icon(
                    _bookmarked
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    size: 19,
                    color: _bookmarked
                        ? scheme.onTertiaryContainer
                        : scheme.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: SukoonSpacing.md),
        // Pages with a flip-ish 3D transform driven by scroll offset.
        Expanded(
          child: PageView.builder(
            controller: _pages,
            itemCount: _count,
            onPageChanged: (int page) {
              setState(() => _page = page);
              widget.onPageChanged?.call(page);
            },
            itemBuilder: (BuildContext context, int index) {
              return AnimatedBuilder(
                animation: _pages,
                builder: (BuildContext context, Widget? child) {
                  double delta = 0;
                  if (_pages.hasClients && _pages.position.haveDimensions) {
                    delta = (_pages.page ?? _page.toDouble()) - index;
                  }
                  final double clamped = delta.clamp(-1.0, 1.0);
                  final bool rtl =
                      Directionality.of(context) == TextDirection.rtl;
                  final double angle = clamped * 0.55 * (rtl ? -1 : 1);
                  final Matrix4 transform = Matrix4.identity()
                    ..setEntry(3, 2, 0.0016)
                    ..rotateY(angle);
                  return Transform(
                    transform: transform,
                    alignment: clamped > 0
                        ? AlignmentDirectional.centerEnd
                        : AlignmentDirectional.centerStart,
                    child: Opacity(
                      opacity: 1 - clamped.abs() * 0.25,
                      child: child,
                    ),
                  );
                },
                child: _BookPageCard(
                  page: d.pages[index],
                  pageNumber: index + 1,
                  fontScale: _fontScale,
                  lineHeight: _lineHeight,
                  bookmarked: _bookmarks.contains(index),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: SukoonSpacing.md),
        // Footer: prev / progress / next.
        Row(
          children: <Widget>[
            _SeedButton(
              label: 'السابق',
              filled: false,
              onTap: _page > 0 ? () => _goTo(_page - 1) : null,
            ),
            const SizedBox(width: SukoonSpacing.md),
            Expanded(
              child: Column(
                children: <Widget>[
                  Semantics(
                    label: 'تقدّم الكتاب $percent٪',
                    value: '$percent٪',
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: _SeedProgressBar(value: _progress),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'صفحة ${_page + 1} من $_count · $percent٪',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: SukoonSpacing.md),
            _SeedButton(
              label: 'التالي',
              icon: Icons.arrow_back_rounded,
              onTap: _page < _count - 1 ? () => _goTo(_page + 1) : null,
            ),
          ],
        ),
      ],
    );
  }
}

class _BookPageCard extends StatelessWidget {
  const _BookPageCard({
    required this.page,
    required this.pageNumber,
    required this.fontScale,
    required this.lineHeight,
    required this.bookmarked,
  });

  final SukoonBookPage page;
  final int pageNumber;
  final double fontScale;
  final double lineHeight;
  final bool bookmarked;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      padding: const EdgeInsets.all(SukoonSpacing.lg),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: _petal(),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.7)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: scheme.shadow.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: <Widget>[
          if (bookmarked)
            PositionedDirectional(
              top: -6,
              end: 6,
              child: Icon(
                Icons.bookmark_rounded,
                color: scheme.tertiary,
                size: 30,
              ),
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (page.heading != null) ...<Widget>[
                Text(
                  page.heading!,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: scheme.primary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: SukoonSpacing.sm),
                _hairline(context),
                const SizedBox(height: SukoonSpacing.md),
              ],
              Expanded(
                child: SingleChildScrollView(
                  physics: const NeverScrollableScrollPhysics(),
                  child: Text(
                    page.body,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontSize: 17 * fontScale,
                      height: lineHeight,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: SukoonSpacing.sm),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  SukoonSeedDot(size: 5, color: scheme.tertiary),
                  const SizedBox(width: 8),
                  Text(
                    '$pageNumber',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 8),
                  SukoonSeedDot(size: 5, color: scheme.tertiary),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// شريط تقدّم بذرة رفيع (داخلي).
/// Thin seed progress bar (internal).
class _SeedProgressBar extends StatelessWidget {
  const _SeedProgressBar({required this.value, this.height = 6});

  final double value;
  final double height;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: height,
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: ColoredBox(color: scheme.surfaceContainerHigh),
          ),
          FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: value.clamp(0.0, 1.0),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[scheme.primary, scheme.tertiary],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Samples — polished Arabic defaults so every kit works in one line
// ---------------------------------------------------------------------------

/// بيانات عيّنة عربية جاهزة: جرّب أي مكوّن بسطر واحد ثم استبدلها ببياناتك.
/// Polished Arabic sample data: try any kit in one line, then swap yours in.
abstract final class SukoonContentSamples {
  static const SukoonInvoiceData invoice = SukoonInvoiceData(
    number: 'INV-1042',
    issuer: 'استوديو سكون',
    client: 'شركة النور للتقنية',
    issuedLabel: '٢٤ ديسمبر ٢٠٢٦',
    dueLabel: '٧ يناير ٢٠٢٧',
    taxRate: 0.15,
    discount: 500,
    paidAmount: 3000,
    notes: 'يُرجى السداد عبر التحويل البنكي مع ذكر رقم الفاتورة.',
    items: <SukoonInvoiceItem>[
      SukoonInvoiceItem(
        description: 'تصميم هوية بصرية متكاملة',
        detail: 'شعار + دليل استخدام',
        unitPrice: 4500,
      ),
      SukoonInvoiceItem(
        description: 'واجهات تطبيق الهاتف',
        detail: '١٢ شاشة بهوية سكون',
        quantity: 12,
        unitPrice: 350,
      ),
      SukoonInvoiceItem(
        description: 'جلسة مراجعة وتسليم',
        quantity: 2,
        unitPrice: 600,
      ),
    ],
  );

  static const SukoonReportData report = SukoonReportData(
    title: 'أداء المنتج في الربع الرابع',
    brand: 'سكون',
    author: 'فريق المنتج',
    dateLabel: 'ديسمبر ٢٠٢٦',
    reference: 'Q4-2026',
    summary:
        'نما الاستخدام النشط بثبات مع تحسّن واضح في الاحتفاظ، '
        'وأصبحت تجربة الهاتف هي القناة الأولى بفضل هدوء الواجهة '
        'وسرعة الإنجاز.',
    metrics: <SukoonReportMetric>[
      SukoonReportMetric(
        label: 'مستخدمون نشطون',
        value: '١٢٨ ألف',
        deltaLabel: '+١٨٪',
        fraction: 0.78,
      ),
      SukoonReportMetric(
        label: 'الاحتفاظ الشهري',
        value: '٦٤٪',
        deltaLabel: '+٦٪',
        fraction: 0.64,
      ),
      SukoonReportMetric(
        label: 'رضا العملاء',
        value: '٤٫٩/٥',
        deltaLabel: '+٠٫٢',
        fraction: 0.92,
      ),
      SukoonReportMetric(
        label: 'زمن الإنجاز',
        value: '٤٢ ث',
        deltaLabel: '-١١٪',
        deltaPositive: false,
        fraction: 0.45,
      ),
    ],
    sections: <SukoonReportSection>[
      SukoonReportSection(
        heading: 'ما الذي تغيّر؟',
        body:
            'أعدنا بناء رحلة البداية بثلاث خطوات هادئة، فارتفع إتمام '
            'التسجيل وقلّت طلبات الدعم المتعلقة بالخطوة الأولى إلى النصف.',
      ),
      SukoonReportSection(
        heading: 'الخطوة التالية',
        body:
            'نركّز في الربع القادم على تجربة الويب بنفس الهوية، مع '
            'قوالب مستندات جاهزة للطباعة وصفحة هبوط بسطر واحد.',
      ),
    ],
  );

  static const SukoonCertificateData certificate = SukoonCertificateData(
    recipient: 'سارة الحربي',
    achievement:
        'أتمّت بنجاح مسار «تصميم الواجهات الاحترافي بهوية سكون» '
        'بواقع ٤٠ ساعة تدريبية ومشروع تخرّج متكامل.',
    issuer: 'أكاديمية سكون',
    dateLabel: '٢٤ ديسمبر ٢٠٢٦',
    credentialId: 'SKN-2026-0842',
    signatory: 'م. مصطفى حسين',
    signatoryTitle: 'مدير الأكاديمية',
    levelLabel: 'بامتياز — المستوى الذهبي',
  );

  static const SukoonEmailData welcomeEmail = SukoonEmailData(
    kind: SukoonEmailKind.welcome,
    brand: 'سكون',
    subject: 'أهلًا بك في سكون — لنبدأ بهدوء',
    heroLabel: 'حسابك جاهز',
    headline: 'أهلًا بك في مكانٍ صُمم ليُهدّئك',
    body:
        'يسعدنا انضمامك. جهّزنا لك مساحة هادئة بكل أدواتك، '
        'وخطوة أولى واحدة فقط تفصلك عن البداية الحقيقية.',
    ctaLabel: 'ابدأ رحلتك',
  );

  static const SukoonEmailData receiptEmail = SukoonEmailData(
    kind: SukoonEmailKind.receipt,
    brand: 'متجر سكون',
    subject: 'إيصال طلبك #٨٤٢١ — شكرًا لثقتك',
    heroLabel: 'تم تأكيد الطلب',
    headline: 'طلبك في طريقه إليك',
    body: 'استلمنا طلبك بنجاح، وسيصلك خلال يومي عمل. إليك التفاصيل:',
    lines: <SukoonEmailLine>[
      SukoonEmailLine('مصباح البذرة الذهبية', '٣٤٩ ر.س'),
      SukoonEmailLine('الشحن', '٢٥ ر.س'),
      SukoonEmailLine('خصم الترحيب', '-٥٠ ر.س'),
    ],
    totalLabel: '٣٢٤ ر.س',
    ctaLabel: 'تتبّع الطلب',
  );

  static const SukoonEmailData newsletterEmail = SukoonEmailData(
    kind: SukoonEmailKind.newsletter,
    brand: 'نشرة سكون',
    subject: 'نشرة الهدوء — عدد ديسمبر',
    heroLabel: 'العدد ١٢',
    headline: 'ثلاثة أشياء صغيرة تصنع فرقًا كبيرًا',
    body:
        'في هذا العدد: كيف تختصر خطوة من رحلة المستخدم، ولماذا '
        'تُقاس الفخامة بالمساحة الفارغة، وقالب صفحة هبوط بسطر واحد.',
    ctaLabel: 'اقرأ العدد كاملًا',
  );

  static const List<SukoonLandingFeature> landingFeatures =
      <SukoonLandingFeature>[
        SukoonLandingFeature(
          icon: Icons.spa_rounded,
          title: 'هدوء بصري مقصود',
          body:
              'مساحات سخية وألوان مريمية وذهبية مدروسة، فتبدو واجهتك '
              'فاخرة من أول نظرة دون أي ضجيج.',
        ),
        SukoonLandingFeature(
          icon: Icons.devices_rounded,
          title: 'هاتف وويب بهوية واحدة',
          body:
              'مكونات متجاوبة تعمل على الهاتف والمتصفح من قاعدة كود '
              'واحدة، مع عربي RTL أولًا دائمًا.',
        ),
        SukoonLandingFeature(
          icon: Icons.auto_awesome_rounded,
          title: 'حركة البذرة المميزة',
          body:
              'انبثاق البتلة وتوهّج البذرة الذهبية يمنحان منتجك بصمة '
              'حركية لا تُشبه أحدًا.',
        ),
        SukoonLandingFeature(
          icon: Icons.description_rounded,
          title: 'مستندات جاهزة للطباعة',
          body:
              'فواتير وتقارير وشهادات بنسبة A4 وختم و QR تحقق — '
              'تُبنى من نموذج بيانات واحد.',
        ),
        SukoonLandingFeature(
          icon: Icons.rocket_launch_rounded,
          title: 'إطلاق بسطر واحد',
          body:
              'صفحة هبوط أو واجهة متجر كاملة بمكوّن واحد وبيانات '
              'افتراضية مصقولة قابلة للاستبدال.',
        ),
        SukoonLandingFeature(
          icon: Icons.accessibility_new_rounded,
          title: 'إتاحة بلا تنازل',
          body:
              'دلالات عربية، احترام تقليل الحركة، وأهداف لمس مريحة '
              'في كل مكوّن من مكتبتنا.',
        ),
      ];

  static const List<SukoonPricingPlan> pricingPlans = <SukoonPricingPlan>[
    SukoonPricingPlan(
      name: 'الأساسية',
      tagline: 'للبدايات الهادئة',
      monthlyPrice: 49,
      yearlyPerMonth: 39,
      features: <String>['مشروع واحد', 'المكونات الأساسية', 'دعم بالبريد'],
    ),
    SukoonPricingPlan(
      name: 'الاحترافية',
      tagline: 'للفرق التي تبني بجدية',
      monthlyPrice: 149,
      yearlyPerMonth: 119,
      highlighted: true,
      features: <String>[
        'مشاريع غير محدودة',
        'كل الأطقم والمستندات',
        'هاتف + ويب',
        'دعم ذو أولوية',
      ],
    ),
    SukoonPricingPlan(
      name: 'المؤسسية',
      tagline: 'لهوية كاملة على مقاسك',
      monthlyPrice: 399,
      yearlyPerMonth: 319,
      features: <String>[
        'كل مزايا الاحترافية',
        'هوية مخصصة',
        'مدير نجاح خاص',
        'اتفاقية مستوى خدمة',
      ],
    ),
  ];

  static const List<SukoonTestimonial> testimonials = <SukoonTestimonial>[
    SukoonTestimonial(
      quote:
          'أطلقنا صفحة الهبوط والمتجر في يوم واحد، وبدت النتيجة '
          'كأن فريق تصميم كامل عمل عليها لأسابيع.',
      name: 'نورة القحطاني',
      role: 'مؤسِّسة متجر إلكتروني',
    ),
    SukoonTestimonial(
      quote:
          'أخيرًا مكتبة عربية أولًا لا تبدو مترجمة. الهدوء في '
          'التفاصيل الصغيرة هو الفخامة الحقيقية.',
      name: 'عمر فاروق',
      role: 'قائد منتج، شركة تقنية مالية',
    ),
    SukoonTestimonial(
      quote:
          'الفواتير والشهادات الجاهزة للطباعة وفّرت علينا بناء '
          'قوالب كاملة من الصفر.',
      name: 'ليلى منصور',
      role: 'مديرة عمليات، أكاديمية تدريب',
    ),
  ];

  static const List<SukoonFaqItem> faq = <SukoonFaqItem>[
    SukoonFaqItem(
      question: 'هل تعمل المكتبة على الهاتف والويب معًا؟',
      answer:
          'نعم، كل الأقسام والمكونات متجاوبة: عمود واحد على الهاتف '
          'وشبكات أوسع على الويب، بهوية عربية RTL واحدة.',
    ),
    SukoonFaqItem(
      question: 'هل أحتاج صورًا خارجية للبدء؟',
      answer:
          'لا. كل الفن إجرائي مرسوم بالكود — تدرجات وبتلات وبذرة '
          'ذهبية — فتبدأ فورًا وتستبدل لاحقًا إن رغبت.',
    ),
    SukoonFaqItem(
      question: 'كيف أخصّص صفحة الهبوط؟',
      answer:
          'مرّر بياناتك للمكوّن الواحد، أو ركّب الأقسام بنفسك: '
          'بطل، مزايا، تسعير، شهادات، أسئلة وتذييل.',
    ),
    SukoonFaqItem(
      question: 'هل يمكنني الإلغاء في أي وقت؟',
      answer: 'بالتأكيد، دون أسئلة ودون رسوم خفية — الهدوء يشمل الفوترة أيضًا.',
    ),
  ];

  static const List<SukoonStoreProduct> storeProducts = <SukoonStoreProduct>[
    SukoonStoreProduct(
      id: 'lamp',
      name: 'مصباح البذرة الذهبية',
      price: 349,
      oldPrice: 449,
      tag: 'الأكثر مبيعًا',
      rating: 4.9,
      seed: 3,
    ),
    SukoonStoreProduct(
      id: 'vase',
      name: 'مزهرية البتلة المريمية',
      price: 189,
      tag: 'جديد',
      rating: 4.8,
      seed: 7,
    ),
    SukoonStoreProduct(
      id: 'candle',
      name: 'شمعة سكون المسائية',
      price: 79,
      oldPrice: 99,
      rating: 4.7,
      seed: 11,
    ),
    SukoonStoreProduct(
      id: 'throw',
      name: 'بطانية الحديقة الهادئة',
      price: 259,
      rating: 4.9,
      seed: 5,
    ),
  ];

  static const SukoonArticleData article = SukoonArticleData(
    title: 'الفخامة الحقيقية: مساحة فارغة في مكانها الصحيح',
    author: 'سارة الحربي',
    dateLabel: '٢٤ ديسمبر ٢٠٢٦',
    category: 'تصميم',
    pullQuote: 'الهدوء ليس غياب التصميم، بل حضوره في أنقى صوره.',
    paragraphs: <String>[
      'حين تنظر إلى منتج فاخر حقًا، أول ما يلفتك ليس ما أُضيف إليه، '
          'بل ما حُذف منه بعناية. المساحة الفارغة ليست فراغًا؛ إنها '
          'إطار يمنح كل عنصر قيمته ويجعل العين تتنفس قبل أن تقرأ.',
      'في التصميم العربي تحديدًا، تزداد أهمية هذا الهدوء. الحرف '
          'العربي غني بالتفاصيل والانحناءات، فإذا حاصرته بعناصر '
          'مزدحمة فقد وقاره، وإذا منحته مساحته بدا كخطّاط يعرف '
          'تمامًا أين يضع قلمه وأين يرفعه.',
      'القاعدة العملية بسيطة: كل عنصر على الشاشة يجب أن يبرر وجوده '
          'بجملة واحدة. إن لم يستطع، فهو ضجيج. وحين يختفي الضجيج، '
          'تظهر البذرة الذهبية الصغيرة في مكانها، فتقود العين '
          'بهدوء إلى أهم إجراء في الصفحة.',
      'لهذا نبني مكوناتنا بإيقاع مساحات ثابت وزوايا بتلة موحدة '
          'وحركة واحدة مميزة. الاتساق ليس مللًا؛ إنه الوعد الذي '
          'يقطعه المنتج لمستخدمه: هنا لن تتفاجأ، هنا ستُنجز بهدوء.',
      'جرّب في مشروعك القادم أن تحذف قبل أن تضيف، وأن توسّع قبل '
          'أن تلوّن. ستكتشف أن الفخامة لم تكن تحتاج ميزانية أكبر، '
          'بل شجاعة أكبر في التبسيط.',
    ],
  );

  static const SukoonBookData book = SukoonBookData(
    title: 'حديقة الهدوء',
    author: 'ليلى منصور',
    pages: <SukoonBookPage>[
      SukoonBookPage(
        heading: 'الفصل الأول — بذرة',
        body:
            'في صباحٍ يشبه أول صفحة بيضاء، وجدت نور بذرة ذهبية صغيرة '
            'على عتبة بيتها. لم تكن تعرف من تركها، لكنها شعرت أن '
            'شيئًا هادئًا على وشك أن يبدأ.\n\nزرعتها في أصيص قرب '
            'النافذة، وسقتها كل يوم بمقدار فنجان، وانتظرت دون عجلة.',
      ),
      SukoonBookPage(
        body:
            'في اليوم السابع، شقّت البتلة الأولى التراب. لم تصرخ '
            'الحديقة ولم تتوهج السماء؛ فقط ورقة صغيرة مريمية '
            'اللون تفتحت كأنها تتنفس.\n\nابتسمت نور وقالت: هكذا '
            'تبدأ الأشياء العظيمة دائمًا… بهدوء.',
      ),
      SukoonBookPage(
        heading: 'الفصل الثاني — الحديقة',
        body:
            'كبرت النبتة وصارت ظلًا لطيفًا في حرّ الظهيرة، وجاء '
            'الجيران يجلسون قربها واحدًا تلو الآخر، كلٌّ يحمل '
            'همًّا ويتركه عند الباب.\n\nلم تكن الحديقة كبيرة، لكنها '
            'كانت واسعة بما يكفي لقلوب كثيرة.',
      ),
      SukoonBookPage(
        body:
            'وحين أزهرت أخيرًا، حملت كل زهرة بذرة ذهبية جديدة. '
            'وزّعتها نور على الجيران وقالت: ازرعوها حيث تحتاجون '
            'الهدوء، ولا تستعجلوها.\n\nوهكذا صارت الحديقة الواحدة '
            'حدائق كثيرة، وصار الهدوء عادة الحي كله.',
      ),
    ],
  );
}
