// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon Wallet Flagship (v6.1): a premium dark-fintech wallet kit in
// the Sukoon identity — deep olive-charcoal surfaces, warm gold seed
// accents, luminous mint highlights, petal corners, glass island
// confirmations, Arabic RTL first. Inspired by the calm confidence of
// modern fintech, designed originally for Sukoon: no third-party
// branding, logos, or layouts are copied. All data is simulated;
// flows are UI surfaces with callbacks for real integrations.

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../circle_avatar.dart';
import '../../color_scheme.dart';
import '../../colors.dart';
import '../../divider.dart';
import '../../icons.dart';
import '../../input_border.dart';
import '../../input_decorator.dart';
import '../../text_field.dart';
import '../../progress_indicator.dart';
import '../../theme.dart';
import '../charts/sukoon_charts.dart';
import '../feedback/sukoon_effects.dart';
import '../feedback/sukoon_feedback.dart';
import '../feedback/sukoon_haptics.dart';
import '../island/sukoon_island.dart';
import '../sukoon_shapes.dart';
import '../sukoon_tokens.dart';

// ---------------------------------------------------------------------------
// Currency + money formatting
// ---------------------------------------------------------------------------

/// Currencies the wallet kit can display. Rates are indicative demo
/// rates (units per 1 USD); pass real rates in production.
enum SukoonCurrency {
  usd('USD', r'$', 'دولار', 1),
  egp('EGP', 'ج.م', 'جنيه مصري', 48.5),
  sar('SAR', 'ر.س', 'ريال سعودي', 3.75),
  eur('EUR', '€', 'يورو', 0.92);

  const SukoonCurrency(this.code, this.symbol, this.arabicName, this.rate);

  /// ISO code, e.g. `USD`.
  final String code;

  /// Display symbol, e.g. `$`.
  final String symbol;

  /// Arabic display name.
  final String arabicName;

  /// Indicative units per 1 USD.
  final double rate;

  /// Convert an amount in USD into this currency.
  double convert(double amountUsd) => amountUsd * rate;

  /// Convert an amount in this currency back to USD.
  double toUsd(double amount) => amount / rate;
}

/// Money formatting with Arabic-Indic or Western digits, thousands
/// separators, and privacy masking.
abstract final class SukoonMoneyFormatter {
  static const List<String> _arabicDigits = <String>[
    '٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩',
  ];

  /// Replace Western digits (and `.`/`,`) with Arabic-Indic forms.
  static String arabizeDigits(String input) {
    final StringBuffer out = StringBuffer();
    for (final int rune in input.runes) {
      final String ch = String.fromCharCode(rune);
      if (ch.codeUnitAt(0) >= 0x30 && ch.codeUnitAt(0) <= 0x39) {
        out.write(_arabicDigits[ch.codeUnitAt(0) - 0x30]);
      } else if (ch == '.') {
        out.write('٫');
      } else if (ch == ',') {
        out.write('٬');
      } else {
        out.write(ch);
      }
    }
    return out.toString();
  }

  /// Group thousands: `1234567.8` -> `1,234,567.80`.
  static String group(double value, {int decimals = 2}) {
    final bool negative = value < 0;
    final String fixed = value.abs().toStringAsFixed(decimals);
    final List<String> parts = fixed.split('.');
    final String intPart = parts.first;
    final StringBuffer grouped = StringBuffer();
    for (int i = 0; i < intPart.length; i++) {
      if (i > 0 && (intPart.length - i) % 3 == 0) grouped.write(',');
      grouped.write(intPart[i]);
    }
    final String tail = parts.length > 1 ? '.${parts[1]}' : '';
    return '${negative ? '-' : ''}$grouped$tail';
  }

  /// Format [amountUsd] in [currency], e.g. `$1,234.56` or `٦٠٬٠٠٠ ج.م`.
  static String format(
    double amountUsd, {
    SukoonCurrency currency = SukoonCurrency.usd,
    bool arabicDigits = false,
    bool hidden = false,
    bool signed = false,
    int decimals = 2,
  }) {
    if (hidden) return '••••••';
    final double value = currency.convert(amountUsd);
    final String number = group(value, decimals: decimals);
    final String sign = signed && value > 0 ? '+' : '';
    final String text = currency == SukoonCurrency.usd ||
            currency == SukoonCurrency.eur
        ? '$sign${currency.symbol}$number'
        : '$sign$number ${currency.symbol}';
    return arabicDigits ? arabizeDigits(text) : text;
  }
}

/// Animated money amount: counts toward [amountUsd] with tabular
/// numerals, blurring into dots when [hidden] (privacy morph).
class SukoonAnimatedMoney extends StatelessWidget {
  const SukoonAnimatedMoney({
    super.key,
    required this.amountUsd,
    this.currency = SukoonCurrency.usd,
    this.hidden = false,
    this.arabicDigits = false,
    this.style,
    this.signed = false,
  });

  final double amountUsd;
  final SukoonCurrency currency;
  final bool hidden;
  final bool arabicDigits;
  final TextStyle? style;
  final bool signed;

  @override
  Widget build(BuildContext context) {
    final bool reduced = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: amountUsd),
      duration: reduced
          ? Duration.zero
          : const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, double value, Widget? child) {
        final String text = SukoonMoneyFormatter.format(
          value,
          currency: currency,
          arabicDigits: arabicDigits,
          hidden: hidden,
          signed: signed,
        );
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
            text,
            key: ValueKey<String>(hidden ? 'hidden' : 'shown'),
            style: (style ?? const TextStyle()).copyWith(
              fontFeatures: const <FontFeature>[
                FontFeature.tabularFigures(),
              ],
            ),
            ),
          ),
        );
      },
    );
  }
}

/// Privacy blur wrapper: blurs [child] when [hidden] is true, with a
/// soft morph. Long-press toggles via [onToggle] when provided.
class SukoonPrivacyBlur extends StatelessWidget {
  const SukoonPrivacyBlur({
    super.key,
    required this.hidden,
    required this.child,
    this.onToggle,
  });

  final bool hidden;
  final Widget child;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: onToggle,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: hidden ? 9 : 0),
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
        builder: (BuildContext context, double sigma, Widget? child) {
          if (sigma < 0.1) return child!;
          return ImageFiltered(
            imageFilter: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
            child: child,
          );
        },
        child: child,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Models
// ---------------------------------------------------------------------------

/// One asset row in the wallet (simulated market data).
class SukoonWalletAsset {
  const SukoonWalletAsset({
    required this.symbol,
    required this.name,
    required this.priceUsd,
    required this.change24h,
    required this.holdings,
    required this.spark,
    this.color,
  });

  final String symbol;
  final String name;
  final double priceUsd;

  /// 24h change as a fraction, e.g. `0.032` for +3.2%.
  final double change24h;
  final double holdings;
  final List<double> spark;
  final Color? color;

  double get valueUsd => priceUsd * holdings;
}

/// One transaction in the wallet timeline.
class SukoonWalletTx {
  const SukoonWalletTx({
    required this.title,
    required this.subtitle,
    required this.amountUsd,
    required this.dayLabel,
    required this.incoming,
    this.icon = Icons.swap_horiz_rounded,
  });

  final String title;
  final String subtitle;

  /// Signed amount in USD (positive = in, negative = out).
  final double amountUsd;
  final String dayLabel;
  final bool incoming;
  final IconData icon;
}

/// Pure keypad logic for amount entry (unit-testable).
class SukoonKeypadLogic {
  SukoonKeypadLogic({this.maxDecimals = 2, this.maxLength = 12});

  final int maxDecimals;
  final int maxLength;
  String _input = '';

  String get input => _input.isEmpty ? '0' : _input;
  double get value => double.tryParse(_input) ?? 0;
  bool get isEmpty => _input.isEmpty;

  /// Press a key: `0`-`9`, `.`, `back`, or `clear`.
  void press(String key) {
    if (key == 'clear') {
      _input = '';
      return;
    }
    if (key == 'back') {
      if (_input.isNotEmpty) {
        _input = _input.substring(0, _input.length - 1);
      }
      return;
    }
    if (key == '.') {
      if (_input.contains('.')) return;
      _input = _input.isEmpty ? '0.' : '$_input.';
      return;
    }
    if (_input.length >= maxLength) return;
    final int dot = _input.indexOf('.');
    if (dot >= 0 && _input.length - dot - 1 >= maxDecimals) return;
    if (_input == '0') {
      _input = key;
    } else {
      _input = '$_input$key';
    }
  }

  void setValue(double v) {
    _input = v == 0 ? '' : v.toStringAsFixed(maxDecimals);
  }
}

// ---------------------------------------------------------------------------
// Textured premium header
// ---------------------------------------------------------------------------

/// Procedural woven/ribbed texture painter for the wallet card header.
/// Original Sukoon pattern: vertical seed ribs with a soft sheen sweep.
class SukoonWovenTexturePainter extends CustomPainter {
  const SukoonWovenTexturePainter({
    required this.base,
    required this.rib,
    required this.sheen,
  });

  final Color base;
  final Color rib;
  final Color sheen;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint bg = Paint()..color = base;
    canvas.drawRect(Offset.zero & size, bg);
    const double ribW = 9;
    final Paint ribPaint = Paint();
    for (double x = 0; x < size.width + ribW; x += ribW) {
      final double phase = (x / ribW).floor().isEven ? 0.16 : 0.05;
      ribPaint.color = rib.withValues(alpha: phase);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, -6, ribW * 0.62, size.height + 12),
          const Radius.circular(4),
        ),
        ribPaint,
      );
      // Horizontal weave breaks, staggered like woven fabric.
      ribPaint.color = base.withValues(alpha: 0.35);
      final double offset = ((x / ribW).floor() % 3) * 14.0;
      for (double y = offset; y < size.height; y += 42) {
        canvas.drawRect(Rect.fromLTWH(x, y, ribW * 0.62, 3), ribPaint);
      }
    }
    // Diagonal sheen sweep.
    final Paint sheenPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(size.width * 0.55, 0),
        Offset(size.width, size.height),
        <Color>[
          sheen.withValues(alpha: 0),
          sheen.withValues(alpha: 0.14),
          sheen.withValues(alpha: 0),
        ],
        const <double>[0, 0.5, 1],
      );
    canvas.drawRect(Offset.zero & size, sheenPaint);
    // Bottom fade into the balance card.
    final Paint fade = Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, size.height * 0.55),
        Offset(0, size.height),
        <Color>[base.withValues(alpha: 0), base.withValues(alpha: 0.55)],
      );
    canvas.drawRect(Offset.zero & size, fade);
  }

  @override
  bool shouldRepaint(SukoonWovenTexturePainter old) =>
      old.base != base || old.rib != rib || old.sheen != sheen;
}

/// Seed emblem: a golden seed in a petal ring, drawn originally.
class SukoonSeedEmblem extends StatelessWidget {
  const SukoonSeedEmblem({super.key, this.size = 34, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final Color c = color ?? Theme.of(context).colorScheme.tertiary;
    return CustomPaint(
      size: Size.square(size),
      painter: _SeedEmblemPainter(c),
    );
  }
}

class _SeedEmblemPainter extends CustomPainter {
  const _SeedEmblemPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double r = size.width / 2;
    final Paint ring = Paint()
      ..color = color.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.07;
    // Petal ring: three arcs with gaps.
    for (int i = 0; i < 3; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r * 0.86),
        -math.pi / 2 + i * (math.pi * 2 / 3) + 0.22,
        math.pi * 2 / 3 - 0.44,
        false,
        ring,
      );
    }
    // Seed: teardrop.
    final Path seed = Path()
      ..moveTo(center.dx, center.dy - r * 0.52)
      ..quadraticBezierTo(
        center.dx + r * 0.44,
        center.dy + r * 0.05,
        center.dx,
        center.dy + r * 0.52,
      )
      ..quadraticBezierTo(
        center.dx - r * 0.44,
        center.dy + r * 0.05,
        center.dx,
        center.dy - r * 0.52,
      );
    canvas.drawPath(seed, Paint()..color = color);
    canvas.drawCircle(
      center + Offset(0, r * 0.12),
      r * 0.13,
      Paint()..color = Colors.black.withValues(alpha: 0.35),
    );
  }

  @override
  bool shouldRepaint(_SeedEmblemPainter old) => old.color != color;
}

// ---------------------------------------------------------------------------
// Shared wallet pieces
// ---------------------------------------------------------------------------

BorderRadius _petal(double r) => BorderRadius.only(
      topRight: Radius.circular(r),
      topLeft: Radius.circular(r),
      bottomLeft: Radius.circular(r),
      bottomRight: Radius.circular(r * 0.36),
    );

BoxDecoration _cardDeco(ColorScheme scheme, {Color? color}) {
  return BoxDecoration(
    color: color ?? scheme.surfaceContainer,
    borderRadius: _petal(28),
    border: Border.all(
      color: scheme.outlineVariant.withValues(alpha: 0.55),
      width: 0.8,
    ),
  );
}

TextStyle _moneyStyle(BuildContext context, double size,
    {FontWeight weight = FontWeight.w800, Color? color}) {
  return TextStyle(
    fontFamily: SukoonType.latinFamily,
    fontFamilyFallback: const <String>[SukoonType.arabicFamily],
    fontSize: size,
    fontWeight: weight,
    letterSpacing: -0.5,
    color: color ?? Theme.of(context).colorScheme.onSurface,
    fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
  );
}

/// Textured premium wallet header: woven dark card, seed emblem,
/// masked account pill, and eye privacy toggle.
class SukoonWalletHeader extends StatelessWidget {
  const SukoonWalletHeader({
    super.key,
    this.accountLast4 = '1155',
    this.hidden = false,
    this.onToggleHidden,
    this.title = 'محفظة سكون',
    this.height = 124,
  });

  final String accountLast4;
  final bool hidden;
  final VoidCallback? onToggleHidden;
  final String title;
  final double height;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool dark = scheme.brightness == Brightness.dark;
    final Color base =
        dark ? const Color(0xFF191C12) : const Color(0xFF2E3524);
    return ClipRRect(
      borderRadius: _petal(30),
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            CustomPaint(
              painter: SukoonWovenTexturePainter(
                base: base,
                rib: const Color(0xFF9DB38A),
                sheen: const Color(0xFFD9B36A),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 34),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const SukoonSeedEmblem(size: 36),
                  const SizedBox(width: 10),
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontFamily: SukoonType.arabicFamily,
                        fontFamilyFallback: <String>[
                          SukoonType.latinFamily
                        ],
                        color: Color(0xFFF4F3EC),
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3A3E2E),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: const Color(0xFFD9B36A)
                            .withValues(alpha: 0.35),
                      ),
                    ),
                    child: Text(
                      '•••• $accountLast4',
                      style: const TextStyle(
                        fontFamily: SukoonType.latinFamily,
                        color: Color(0xFFF4F3EC),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2,
                        fontFeatures: <FontFeature>[
                          FontFeature.tabularFigures()
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SukoonPressable(
                    onTap: onToggleHidden,
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.10),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.16),
                        ),
                      ),
                      child: Icon(
                        hidden
                            ? Icons.visibility_off_rounded
                            : Icons.visibility_rounded,
                        size: 19,
                        color: const Color(0xFFF4F3EC),
                      ),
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

/// Balance hero card: animated counting balance, currency switcher,
/// 24h change chip with sparkline, expandable breakdown donut.
class SukoonBalanceHero extends StatefulWidget {
  const SukoonBalanceHero({
    super.key,
    required this.balanceUsd,
    this.change24h = 0.024,
    this.spark = const <double>[18, 19.2, 18.6, 20.1, 19.4, 20.8, 21.4],
    this.currency = SukoonCurrency.usd,
    this.onCurrencyChanged,
    this.hidden = false,
    this.arabicDigits = false,
    this.breakdown = const <({String label, double value, Color? color})>[
      (label: 'نقدي', value: 0.46, color: null),
      (label: 'أصول رقمية', value: 0.38, color: null),
      (label: 'مكافآت', value: 0.16, color: null),
    ],
  });

  final double balanceUsd;
  final double change24h;
  final List<double> spark;
  final SukoonCurrency currency;
  final ValueChanged<SukoonCurrency>? onCurrencyChanged;
  final bool hidden;
  final bool arabicDigits;
  final List<({String label, double value, Color? color})> breakdown;

  @override
  State<SukoonBalanceHero> createState() => _SukoonBalanceHeroState();
}

class _SukoonBalanceHeroState extends State<SukoonBalanceHero> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool up = widget.change24h >= 0;
    final Color changeColor =
        up ? const Color(0xFF4ADE9E) : const Color(0xFFF28B82);
    return Container(
      decoration: _cardDeco(scheme),
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                'الرصيد الكلي',
                style: TextStyle(
                  fontFamily: SukoonType.arabicFamily,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.chevron_right_rounded,
                  size: 20, color: scheme.onSurfaceVariant),
              const Spacer(),
              for (final SukoonCurrency c in SukoonCurrency.values)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 6),
                  child: SukoonPressable(
                    onTap: () => widget.onCurrencyChanged?.call(c),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 240),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: c == widget.currency
                            ? scheme.primary
                            : scheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        c.code,
                        style: TextStyle(
                          fontFamily: SukoonType.latinFamily,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: c == widget.currency
                              ? scheme.onPrimary
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          SukoonPrivacyBlur(
            hidden: false,
            child: SukoonAnimatedMoney(
              amountUsd: widget.balanceUsd,
              currency: widget.currency,
              hidden: widget.hidden,
              arabicDigits: widget.arabicDigits,
              style: _moneyStyle(context, 47),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: changeColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      up
                          ? Icons.trending_up_rounded
                          : Icons.trending_down_rounded,
                      size: 15,
                      color: changeColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${up ? '+' : ''}${(widget.change24h * 100).toStringAsFixed(1)}% اليوم',
                      style: TextStyle(
                        fontFamily: SukoonType.arabicFamily,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: changeColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: SukoonSparkline(
                  data: widget.spark,
                  height: 34,
                  color: changeColor,
                  seedColor: scheme.tertiary,
                ),
              ),
              const SizedBox(width: 8),
              SukoonPressable(
                onTap: () => setState(() => _expanded = !_expanded),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        'التفاصيل',
                        style: TextStyle(
                          fontFamily: SukoonType.arabicFamily,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: scheme.onSurface,
                        ),
                      ),
                      AnimatedRotation(
                        turns: _expanded ? 0.5 : 0,
                        duration: const Duration(milliseconds: 280),
                        child: Icon(Icons.keyboard_arrow_down_rounded,
                            size: 17, color: scheme.onSurface),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 360),
            sizeCurve: Curves.easeOutCubic,
            crossFadeState: _expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            firstChild: const SizedBox(width: double.infinity),
            secondChild: Padding(
              padding: const EdgeInsets.only(top: 18),
              child: Row(
                children: <Widget>[
                  SukoonDonutChart(
                    size: 118,
                    strokeWidth: 17,
                    segments: <SukoonDonutSegment>[
                      for (final ({String label, double value, Color? color}) b
                          in widget.breakdown)
                        SukoonDonutSegment(
                            value: b.value, label: b.label, color: b.color),
                    ],
                    centerValue: widget.hidden
                        ? '••'
                        : '${(widget.breakdown.first.value * 100).round()}%',
                    centerLabel: widget.breakdown.first.label,
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      children: <Widget>[
                        for (final ({String label, double value, Color? color}) b
                            in widget.breakdown)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            child: Row(
                              children: <Widget>[
                                Container(
                                  width: 9,
                                  height: 9,
                                  decoration: BoxDecoration(
                                    color: b.color ?? scheme.primary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(b.label,
                                    style: TextStyle(
                                      fontFamily: SukoonType.arabicFamily,
                                      fontSize: 13.5,
                                      color: scheme.onSurfaceVariant,
                                    )),
                                const Spacer(),
                                Text(
                                  SukoonMoneyFormatter.format(
                                    widget.balanceUsd * b.value,
                                    currency: widget.currency,
                                    hidden: widget.hidden,
                                    arabicDigits: widget.arabicDigits,
                                  ),
                                  style: _moneyStyle(context, 14,
                                      weight: FontWeight.w700),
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
          ),
        ],
      ),
    );
  }
}

/// Wallet action tiles: Add / Send / Refer / Convert / More.
class SukoonWalletActions extends StatelessWidget {
  const SukoonWalletActions({
    super.key,
    this.onAdd,
    this.onSend,
    this.onRefer,
    this.onConvert,
    this.onMore,
  });

  final VoidCallback? onAdd;
  final VoidCallback? onSend;
  final VoidCallback? onRefer;
  final VoidCallback? onConvert;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final List<({IconData icon, String label, VoidCallback? tap})> actions =
        <({IconData icon, String label, VoidCallback? tap})>[
      (icon: Icons.add_rounded, label: 'إضافة', tap: onAdd),
      (icon: Icons.arrow_upward_rounded, label: 'إرسال', tap: onSend),
      (icon: Icons.card_giftcard_rounded, label: 'دعوة', tap: onRefer),
      (icon: Icons.swap_horiz_rounded, label: 'تحويل', tap: onConvert),
      (icon: Icons.more_horiz_rounded, label: 'المزيد', tap: onMore),
    ];
    return Row(
      children: <Widget>[
        for (int i = 0; i < actions.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: SukoonPressable(
              onTap: actions[i].tap,
              child: Container(
                height: 88,
                decoration: _cardDeco(scheme),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Icon(actions[i].icon,
                        size: 26, color: scheme.onSurface),
                    const SizedBox(height: 8),
                    Text(
                      actions[i].label,
                      style: TextStyle(
                        fontFamily: SukoonType.arabicFamily,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Earn card with gold subtext and tier progress.
class SukoonEarnCard extends StatelessWidget {
  const SukoonEarnCard({
    super.key,
    this.earnedUsd = 0,
    this.apy = 0.085,
    this.currency = SukoonCurrency.usd,
    this.hidden = false,
    this.arabicDigits = false,
    this.onTap,
  });

  final double earnedUsd;
  final double apy;
  final SukoonCurrency currency;
  final bool hidden;
  final bool arabicDigits;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return SukoonPressable(
      onTap: onTap,
      child: Container(
        decoration: _cardDeco(scheme),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text('العائد',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: SukoonType.arabicFamily,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurfaceVariant,
                      )),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: scheme.tertiary.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${(apy * 100).toStringAsFixed(1)}% سنويًا',
                    style: TextStyle(
                      fontFamily: SukoonType.arabicFamily,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: scheme.tertiary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SukoonAnimatedMoney(
              amountUsd: earnedUsd,
              currency: currency,
              hidden: hidden,
              arabicDigits: arabicDigits,
              signed: true,
              style: _moneyStyle(context, 25),
            ),
            const SizedBox(height: 6),
            Text(
              'أرباح مدى الحياة',
              style: TextStyle(
                fontFamily: SukoonType.arabicFamily,
                fontSize: 13.5,
                color: scheme.tertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Rewards card with claim button (confetti + coin sound + island).
class SukoonRewardsCard extends StatefulWidget {
  const SukoonRewardsCard({
    super.key,
    this.rewardsUsd = 22.59,
    this.thisMonthUsd = 0,
    this.tierProgress = 0.68,
    this.currency = SukoonCurrency.usd,
    this.hidden = false,
    this.arabicDigits = false,
    this.onClaim,
  });

  final double rewardsUsd;
  final double thisMonthUsd;
  final double tierProgress;
  final SukoonCurrency currency;
  final bool hidden;
  final bool arabicDigits;
  final VoidCallback? onClaim;

  @override
  State<SukoonRewardsCard> createState() => _SukoonRewardsCardState();
}

class _SukoonRewardsCardState extends State<SukoonRewardsCard> {
  bool _claimed = false;

  void _claim() {
    if (_claimed) return;
    setState(() => _claimed = true);
    SukoonConfetti.burst(context, count: 70);
    SukoonSoundComposer.play(SukoonSoundPackV2.coin);
    SukoonWalletIsland.rewardsClaimed(context, widget.rewardsUsd);
    widget.onClaim?.call();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: _cardDeco(scheme),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('المكافآت المكتسبة',
              style: TextStyle(
                fontFamily: SukoonType.arabicFamily,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: scheme.onSurfaceVariant,
              )),
          const SizedBox(height: 12),
          SukoonAnimatedMoney(
            amountUsd: widget.rewardsUsd,
            currency: widget.currency,
            hidden: widget.hidden,
            arabicDigits: widget.arabicDigits,
            style: _moneyStyle(context, 25),
          ),
          const SizedBox(height: 6),
          Text(
            '${SukoonMoneyFormatter.format(widget.thisMonthUsd, currency: widget.currency, signed: true, decimals: 0)} هذا الشهر',
            style: TextStyle(
              fontFamily: SukoonType.arabicFamily,
              fontSize: 13.5,
              color: scheme.tertiary,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: widget.tierProgress,
              minHeight: 6,
              backgroundColor: scheme.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation<Color>(scheme.tertiary),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'قريب من الذهبي',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: SukoonType.arabicFamily,
                    fontSize: 11.5,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              SukoonPressable(
                onTap: _claim,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: _claimed
                        ? scheme.surfaceContainerHigh
                        : scheme.tertiary,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    _claimed ? 'تم الاستلام ✓' : 'استلام',
                    style: TextStyle(
                      fontFamily: SukoonType.arabicFamily,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: _claimed
                          ? scheme.onSurfaceVariant
                          : scheme.onTertiary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Assets
// ---------------------------------------------------------------------------

/// Original seed-coin icon: petal ring + symbol letter.
class SukoonSeedCoin extends StatelessWidget {
  const SukoonSeedCoin({super.key, required this.symbol, this.color, this.size = 46});

  final String symbol;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color c = color ?? scheme.primary;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.18),
        borderRadius: _petal(size * 0.42),
        border: Border.all(color: c.withValues(alpha: 0.45)),
      ),
      alignment: Alignment.center,
      child: Text(
        symbol.characters.first,
        style: TextStyle(
          fontFamily: SukoonType.latinFamily,
          fontSize: size * 0.4,
          fontWeight: FontWeight.w800,
          color: c,
        ),
      ),
    );
  }
}

/// Asset row: seed-coin, price, colored 24h change, mini sparkline.
class SukoonAssetTile extends StatelessWidget {
  const SukoonAssetTile({
    super.key,
    required this.asset,
    this.currency = SukoonCurrency.usd,
    this.hidden = false,
    this.arabicDigits = false,
    this.onTap,
  });

  final SukoonWalletAsset asset;
  final SukoonCurrency currency;
  final bool hidden;
  final bool arabicDigits;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool up = asset.change24h >= 0;
    final Color changeColor =
        up ? const Color(0xFF4ADE9E) : const Color(0xFFF28B82);
    return SukoonPressable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: <Widget>[
            SukoonSeedCoin(symbol: asset.symbol, color: asset.color),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(asset.name,
                      style: TextStyle(
                        fontFamily: SukoonType.arabicFamily,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                      )),
                  const SizedBox(height: 2),
                  Text(
                    '${asset.holdings} ${asset.symbol}',
                    style: TextStyle(
                      fontFamily: SukoonType.latinFamily,
                      fontSize: 12.5,
                      color: scheme.onSurfaceVariant,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures()
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 64,
              child: SukoonSparkline(
                data: asset.spark,
                height: 30,
                color: changeColor,
                seedColor: scheme.tertiary,
                showArea: false,
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Text(
                  SukoonMoneyFormatter.format(asset.valueUsd,
                      currency: currency,
                      hidden: hidden,
                      arabicDigits: arabicDigits),
                  style: _moneyStyle(context, 15, weight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  '${up ? '+' : ''}${(asset.change24h * 100).toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontFamily: SukoonType.latinFamily,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: changeColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

Widget _sheetHandle(BuildContext context) {
  final ColorScheme scheme = Theme.of(context).colorScheme;
  return Center(
    child: Container(
      width: 44,
      height: 5,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: scheme.outlineVariant,
        borderRadius: BorderRadius.circular(999),
      ),
    ),
  );
}

Widget _primaryButton(BuildContext context, String label,
    {VoidCallback? onTap, IconData? icon}) {
  final ColorScheme scheme = Theme.of(context).colorScheme;
  return SukoonPressable(
    onTap: onTap,
    child: Container(
      height: 56,
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: _petal(20),
      ),
      alignment: Alignment.center,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 20, color: scheme.onPrimary),
            const SizedBox(width: 8),
          ],
          Text(
            label,
            style: TextStyle(
              fontFamily: SukoonType.arabicFamily,
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: scheme.onPrimary,
            ),
          ),
        ],
      ),
    ),
  );
}

/// Asset detail sheet content: big chart + buy/sell.
class SukoonAssetSheet extends StatelessWidget {
  const SukoonAssetSheet({
    super.key,
    required this.asset,
    this.currency = SukoonCurrency.usd,
    this.arabicDigits = false,
  });

  final SukoonWalletAsset asset;
  final SukoonCurrency currency;
  final bool arabicDigits;

  static Future<void> show(BuildContext context, SukoonWalletAsset asset,
      {SukoonCurrency currency = SukoonCurrency.usd,
      bool arabicDigits = false}) {
    return SukoonSheets.show<void>(
      context,
      builder: (BuildContext context) => SukoonAssetSheet(
          asset: asset, currency: currency, arabicDigits: arabicDigits),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool up = asset.change24h >= 0;
    final Color changeColor =
        up ? const Color(0xFF4ADE9E) : const Color(0xFFF28B82);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _sheetHandle(context),
        Row(
          children: <Widget>[
            SukoonSeedCoin(symbol: asset.symbol, color: asset.color, size: 52),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(asset.name,
                      style: TextStyle(
                        fontFamily: SukoonType.arabicFamily,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: scheme.onSurface,
                      )),
                  Text(asset.symbol,
                      style: TextStyle(
                        fontFamily: SukoonType.latinFamily,
                        fontSize: 13,
                        color: scheme.onSurfaceVariant,
                      )),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Text(
                  SukoonMoneyFormatter.format(asset.priceUsd,
                      currency: currency, arabicDigits: arabicDigits),
                  style: _moneyStyle(context, 20),
                ),
                Text(
                  '${up ? '+' : ''}${(asset.change24h * 100).toStringAsFixed(2)}% اليوم',
                  style: TextStyle(
                    fontFamily: SukoonType.arabicFamily,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: changeColor,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 18),
        SukoonLineChart(
          height: 190,
          color: changeColor,
          seedColor: scheme.tertiary,
          points: <SukoonChartPoint>[
            for (int i = 0; i < asset.spark.length; i++)
              SukoonChartPoint(value: asset.spark[i], label: '${i + 1}'),
          ],
          formatter: (double v) => SukoonMoneyFormatter.format(v,
              currency: currency, arabicDigits: arabicDigits),
        ),
        const SizedBox(height: 18),
        Row(
          children: <Widget>[
            Expanded(
              child: _primaryButton(context, 'شراء',
                  icon: Icons.add_rounded, onTap: () {
                Navigator.of(context).pop();
                SukoonWalletIsland.priceAlert(
                    context, asset.symbol, asset.change24h);
              }),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SukoonPressable(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  height: 56,
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHigh,
                    borderRadius: _petal(20),
                  ),
                  alignment: Alignment.center,
                  child: Text('بيع',
                      style: TextStyle(
                        fontFamily: SukoonType.arabicFamily,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: scheme.onSurface,
                      )),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Keypad + flows
// ---------------------------------------------------------------------------

/// Custom amount keypad (Arabic/Western digit aware).
class SukoonAmountKeypad extends StatelessWidget {
  const SukoonAmountKeypad({
    super.key,
    required this.logic,
    required this.onChanged,
    this.arabicDigits = false,
  });

  final SukoonKeypadLogic logic;
  final VoidCallback onChanged;
  final bool arabicDigits;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    const List<List<String>> rows = <List<String>>[
      <String>['1', '2', '3'],
      <String>['4', '5', '6'],
      <String>['7', '8', '9'],
      <String>['.', '0', 'back'],
    ];
    return Column(
      children: <Widget>[
        for (final List<String> row in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: <Widget>[
                for (final String key in row) ...<Widget>[
                  Expanded(
                    child: SukoonPressable(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        logic.press(key);
                        onChanged();
                      },
                      child: Container(
                        height: 58,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainer,
                          borderRadius: _petal(18),
                        ),
                        child: key == 'back'
                            ? Icon(Icons.backspace_outlined,
                                size: 23, color: scheme.onSurface)
                            : Text(
                                arabicDigits
                                    ? SukoonMoneyFormatter.arabizeDigits(key)
                                    : key,
                                style: _moneyStyle(context, 23,
                                    weight: FontWeight.w700),
                              ),
                      ),
                    ),
                  ),
                  if (key != row.last) const SizedBox(width: 8),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

/// Send flow sheet: recipient, custom keypad, fee, face-unlock confirm.
class SukoonSendSheet extends StatefulWidget {
  const SukoonSendSheet({
    super.key,
    this.recipient = 'سارة أحمد',
    this.currency = SukoonCurrency.usd,
    this.arabicDigits = false,
    this.feeRate = 0.005,
  });

  final String recipient;
  final SukoonCurrency currency;
  final bool arabicDigits;
  final double feeRate;

  static Future<void> show(BuildContext context,
      {SukoonCurrency currency = SukoonCurrency.usd,
      bool arabicDigits = false}) {
    return SukoonSheets.show<void>(
      context,
      builder: (BuildContext context) =>
          SukoonSendSheet(currency: currency, arabicDigits: arabicDigits),
    );
  }

  @override
  State<SukoonSendSheet> createState() => _SukoonSendSheetState();
}

class _SukoonSendSheetState extends State<SukoonSendSheet> {
  final SukoonKeypadLogic _logic = SukoonKeypadLogic();
  bool _confirming = false;

  @override
  void initState() {
    super.initState();
    _logic.setValue(50);
  }

  double get _amountUsd => widget.currency.toUsd(_logic.value);
  double get _feeUsd => _amountUsd * widget.feeRate;

  Future<void> _confirm() async {
    if (_logic.value <= 0 || _confirming) return;
    setState(() => _confirming = true);
    HapticFeedback.mediumImpact();
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    if (!mounted) return;
    Navigator.of(context).pop();
    SukoonWalletIsland.transfer(context, _amountUsd, widget.recipient);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _sheetHandle(context),
        Row(
          children: <Widget>[
            CircleAvatar(
              radius: 24,
              backgroundColor: scheme.primaryContainer,
              child: Text(
                widget.recipient.characters.first,
                style: TextStyle(
                  fontFamily: SukoonType.arabicFamily,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: scheme.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('إرسال إلى ${widget.recipient}',
                      style: TextStyle(
                        fontFamily: SukoonType.arabicFamily,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: scheme.onSurface,
                      )),
                  Text('تحويل فوري • •••• 4821',
                      style: TextStyle(
                        fontFamily: SukoonType.arabicFamily,
                        fontSize: 12.5,
                        color: scheme.onSurfaceVariant,
                      )),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          SukoonMoneyFormatter.format(_amountUsd,
              currency: widget.currency, arabicDigits: widget.arabicDigits),
          style: _moneyStyle(context, 44),
        ),
        const SizedBox(height: 6),
        Text(
          'الرسوم ${SukoonMoneyFormatter.format(_feeUsd, currency: widget.currency, arabicDigits: widget.arabicDigits)} • يصل خلال ثوانٍ',
          style: TextStyle(
            fontFamily: SukoonType.arabicFamily,
            fontSize: 13,
            color: scheme.tertiary,
          ),
        ),
        const SizedBox(height: 18),
        SukoonAmountKeypad(
          logic: _logic,
          arabicDigits: widget.arabicDigits,
          onChanged: () => setState(() {}),
        ),
        const SizedBox(height: 10),
        _primaryButton(
          context,
          _confirming ? 'جارٍ التأكيد بالوجه…' : 'تأكيد بالوجه وإرسال',
          icon: Icons.face_retouching_natural_rounded,
          onTap: _confirm,
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

/// Convert flow sheet: flip swap card + live rate.
class SukoonConvertSheet extends StatefulWidget {
  const SukoonConvertSheet({super.key, this.arabicDigits = false});

  final bool arabicDigits;

  static Future<void> show(BuildContext context,
      {bool arabicDigits = false}) {
    return SukoonSheets.show<void>(
      context,
      builder: (BuildContext context) =>
          SukoonConvertSheet(arabicDigits: arabicDigits),
    );
  }

  @override
  State<SukoonConvertSheet> createState() => _SukoonConvertSheetState();
}

class _SukoonConvertSheetState extends State<SukoonConvertSheet> {
  SukoonCurrency _from = SukoonCurrency.usd;
  SukoonCurrency _to = SukoonCurrency.egp;
  final SukoonKeypadLogic _logic = SukoonKeypadLogic();
  int _flips = 0;

  @override
  void initState() {
    super.initState();
    _logic.setValue(100);
  }

  double get _converted =>
      _to.convert(_from.toUsd(_logic.value));

  Widget _currencyCard(BuildContext context, SukoonCurrency c, String amount,
      String caption) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: _cardDeco(scheme),
      padding: const EdgeInsets.all(18),
      child: Row(
        children: <Widget>[
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: _petal(16),
            ),
            alignment: Alignment.center,
            child: Text(c.symbol,
                style: TextStyle(
                  fontFamily: SukoonType.arabicFamily,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: scheme.onPrimaryContainer,
                )),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(caption,
                    style: TextStyle(
                      fontFamily: SukoonType.arabicFamily,
                      fontSize: 12.5,
                      color: scheme.onSurfaceVariant,
                    )),
                Text('${c.arabicName} • ${c.code}',
                    style: TextStyle(
                      fontFamily: SukoonType.arabicFamily,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    )),
              ],
            ),
          ),
          Text(amount, style: _moneyStyle(context, 21)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final String fromAmount = widget.arabicDigits
        ? SukoonMoneyFormatter.arabizeDigits(
            SukoonMoneyFormatter.group(_logic.value))
        : SukoonMoneyFormatter.group(_logic.value);
    final String toAmount = widget.arabicDigits
        ? SukoonMoneyFormatter.arabizeDigits(
            SukoonMoneyFormatter.group(_converted))
        : SukoonMoneyFormatter.group(_converted);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _sheetHandle(context),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text('تحويل العملات',
              style: TextStyle(
                fontFamily: SukoonType.arabicFamily,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: scheme.onSurface,
              )),
        ),
        const SizedBox(height: 16),
        Stack(
          alignment: Alignment.center,
          children: <Widget>[
            Column(
              children: <Widget>[
                _currencyCard(context, _from, fromAmount, 'من'),
                const SizedBox(height: 12),
                _currencyCard(context, _to, toAmount, 'إلى'),
              ],
            ),
            SukoonPressable(
              onTap: () => setState(() {
                final SukoonCurrency tmp = _from;
                _from = _to;
                _to = tmp;
                _flips++;
              }),
              child: AnimatedRotation(
                turns: _flips * 0.5,
                duration: const Duration(milliseconds: 420),
                curve: Curves.easeOutBack,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: scheme.tertiary,
                    shape: BoxShape.circle,
                    border: Border.all(color: scheme.surface, width: 3),
                  ),
                  child: Icon(Icons.swap_vert_rounded,
                      size: 24, color: scheme.onTertiary),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          '1 ${_from.code} = ${(_to.rate / _from.rate).toStringAsFixed(4)} ${_to.code} • بدون رسوم اليوم',
          style: TextStyle(
            fontFamily: SukoonType.arabicFamily,
            fontSize: 13,
            color: scheme.tertiary,
          ),
        ),
        const SizedBox(height: 16),
        SukoonAmountKeypad(
          logic: _logic,
          arabicDigits: widget.arabicDigits,
          onChanged: () => setState(() {}),
        ),
        const SizedBox(height: 10),
        _primaryButton(context, 'تحويل الآن', icon: Icons.swap_horiz_rounded,
            onTap: () {
          Navigator.of(context).pop();
          SukoonIsland.success(context, 'تم التحويل بنجاح');
        }),
        const SizedBox(height: 8),
      ],
    );
  }
}

/// Add-money sheet: funding methods.
class SukoonAddSheet extends StatelessWidget {
  const SukoonAddSheet({super.key});

  static Future<void> show(BuildContext context) {
    return SukoonSheets.show<void>(
      context,
      builder: (BuildContext context) => const SukoonAddSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    const List<({IconData icon, String title, String sub})> methods =
        <({IconData icon, String title, String sub})>[
      (icon: Icons.credit_card_rounded, title: 'بطاقة بنكية', sub: 'فوري • بدون رسوم'),
      (icon: Icons.account_balance_rounded, title: 'تحويل بنكي', sub: 'يصل خلال يوم عمل'),
      (icon: Icons.phone_iphone_rounded, title: 'محفظة موبايل', sub: 'فوري • حد يومي مرن'),
      (icon: Icons.qr_code_2_rounded, title: 'رمز دفع', sub: 'شارك رمزك لاستلام المال'),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _sheetHandle(context),
        Text('إضافة أموال',
            style: TextStyle(
              fontFamily: SukoonType.arabicFamily,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: scheme.onSurface,
            )),
        const SizedBox(height: 14),
        for (final ({IconData icon, String title, String sub}) m in methods)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: SukoonPressable(
              onTap: () {
                Navigator.of(context).pop();
                SukoonIsland.success(context, 'تم اختيار ${m.title}');
              },
              child: Container(
                decoration: _cardDeco(scheme),
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        borderRadius: _petal(16),
                      ),
                      child: Icon(m.icon,
                          size: 23, color: scheme.onPrimaryContainer),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(m.title,
                              style: TextStyle(
                                fontFamily: SukoonType.arabicFamily,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                color: scheme.onSurface,
                              )),
                          Text(m.sub,
                              style: TextStyle(
                                fontFamily: SukoonType.arabicFamily,
                                fontSize: 12.5,
                                color: scheme.onSurfaceVariant,
                              )),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded,
                        color: scheme.onSurfaceVariant),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 6),
      ],
    );
  }
}

/// Referral card: invite code, copy, friend progress, reward tiers.
class SukoonReferCard extends StatelessWidget {
  const SukoonReferCard({
    super.key,
    this.code = 'SUKOON-2026',
    this.friendsJoined = 3,
    this.friendsGoal = 5,
    this.rewardPerFriendUsd = 5,
  });

  final String code;
  final int friendsJoined;
  final int friendsGoal;
  final double rewardPerFriendUsd;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: _cardDeco(scheme),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.card_giftcard_rounded,
                  size: 22, color: scheme.tertiary),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  'ادعُ أصدقاءك واكسب ${SukoonMoneyFormatter.format(rewardPerFriendUsd, decimals: 0)} عن كل صديق',
                  style: TextStyle(
                    fontFamily: SukoonType.arabicFamily,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: scheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: _petal(16),
              border: Border.all(
                color: scheme.tertiary.withValues(alpha: 0.4),
                style: BorderStyle.solid,
              ),
            ),
            child: Row(
              children: <Widget>[
                Text(code,
                    style: TextStyle(
                      fontFamily: SukoonType.latinFamily,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2,
                      color: scheme.onSurface,
                    )),
                const Spacer(),
                SukoonPressable(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: code));
                    SukoonIsland.success(context, 'تم نسخ رمز الدعوة');
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(Icons.copy_rounded,
                          size: 17, color: scheme.primary),
                      const SizedBox(width: 5),
                      Text('نسخ',
                          style: TextStyle(
                            fontFamily: SukoonType.arabicFamily,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: scheme.primary,
                          )),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              for (int i = 0; i < friendsGoal; i++) ...<Widget>[
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: i < friendsJoined
                        ? scheme.primary
                        : scheme.surfaceContainerHighest,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    i < friendsJoined
                        ? Icons.check_rounded
                        : Icons.person_outline_rounded,
                    size: 18,
                    color: i < friendsJoined
                        ? scheme.onPrimary
                        : scheme.onSurfaceVariant,
                  ),
                ),
                if (i < friendsGoal - 1)
                  Expanded(
                    child: Container(
                      height: 3,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: i < friendsJoined - 1
                            ? scheme.primary
                            : scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'انضم $friendsJoined من $friendsGoal أصدقاء • أكمل الهدف لمكافأة ذهبية إضافية',
            style: TextStyle(
              fontFamily: SukoonType.arabicFamily,
              fontSize: 12.5,
              color: scheme.tertiary,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Island integration
// ---------------------------------------------------------------------------

/// Wallet live-island helpers: price alerts, transfer progress,
/// rewards claimed — all through the Sukoon Island.
abstract final class SukoonWalletIsland {
  static Widget _pill(IconData icon, String text, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 19, color: color),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: SukoonType.arabicFamily,
              fontFamilyFallback: <String>[SukoonType.latinFamily],
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  /// Price movement alert pill.
  static void priceAlert(
      BuildContext context, String symbol, double change24h) {
    final bool up = change24h >= 0;
    SukoonIsland.show(
      context,
      SukoonIslandContent(
        compact: _pill(
          up ? Icons.trending_up_rounded : Icons.trending_down_rounded,
          '$symbol ${up ? '+' : ''}${(change24h * 100).toStringAsFixed(1)}% اليوم',
          up ? const Color(0xFF4ADE9E) : const Color(0xFFF28B82),
        ),
        expandedHeight: 118,
      ),
    );
  }

  /// Transfer progress live activity, then success.
  static void transfer(
      BuildContext context, double amountUsd, String recipient) {
    final SukoonLiveActivity activity = SukoonIsland.liveActivity(
      context,
      SukoonIslandContent(
        compact: _pill(Icons.send_rounded,
            'جارٍ إرسال ${SukoonMoneyFormatter.format(amountUsd)}…',
            const Color(0xFFD9B36A)),
        expandedHeight: 118,
      ),
    );
    Future<void>.delayed(const Duration(milliseconds: 1600), () {
      activity.dismiss();
      if (context.mounted) {
        SukoonIsland.success(context, 'وصل المبلغ إلى $recipient');
      }
    });
  }

  /// Rewards claimed celebration pill.
  static void rewardsClaimed(BuildContext context, double amountUsd) {
    SukoonIsland.show(
      context,
      SukoonIslandContent(
        compact: _pill(
          Icons.card_giftcard_rounded,
          'استلمت ${SukoonMoneyFormatter.format(amountUsd)} مكافآت',
          const Color(0xFFD9B36A),
        ),
        expandedHeight: 118,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Flagship wallet screen
// ---------------------------------------------------------------------------

/// Default simulated assets for the flagship wallet.
const List<SukoonWalletAsset> sukoonWalletDemoAssets =
    <SukoonWalletAsset>[
  SukoonWalletAsset(
    symbol: 'SKN',
    name: 'عملة سكون',
    priceUsd: 2.84,
    change24h: 0.064,
    holdings: 420,
    spark: <double>[2.3, 2.45, 2.38, 2.6, 2.52, 2.71, 2.84],
    color: Color(0xFF4ADE9E),
  ),
  SukoonWalletAsset(
    symbol: 'GLD',
    name: 'ذهب رقمي',
    priceUsd: 91.20,
    change24h: 0.012,
    holdings: 6.5,
    spark: <double>[89, 90.1, 89.6, 90.4, 90.9, 91.0, 91.2],
    color: Color(0xFFD9B36A),
  ),
  SukoonWalletAsset(
    symbol: 'EGP',
    name: 'جنيه مصري',
    priceUsd: 0.0206,
    change24h: -0.004,
    holdings: 18500,
    spark: <double>[0.0212, 0.021, 0.0209, 0.0208, 0.0207, 0.0207, 0.0206],
    color: Color(0xFF9DB38A),
  ),
  SukoonWalletAsset(
    symbol: 'USD',
    name: 'دولار أمريكي',
    priceUsd: 1,
    change24h: 0.001,
    holdings: 1240,
    spark: <double>[1, 1, 1.001, 1, 1, 1.001, 1],
    color: Color(0xFF7FD1B9),
  ),
];

/// Default simulated transactions.
const List<SukoonWalletTx> sukoonWalletDemoTxs = <SukoonWalletTx>[
  SukoonWalletTx(
    title: 'راتب شهري',
    subtitle: 'تحويل وارد • ٩:٠٠ ص',
    amountUsd: 1850,
    dayLabel: 'اليوم',
    incoming: true,
    icon: Icons.account_balance_rounded,
  ),
  SukoonWalletTx(
    title: 'قهوة سكون',
    subtitle: 'دفع بالبطاقة • ٨:١٥ ص',
    amountUsd: -6.40,
    dayLabel: 'اليوم',
    incoming: false,
    icon: Icons.coffee_rounded,
  ),
  SukoonWalletTx(
    title: 'مكافأة دعوة',
    subtitle: 'انضم صديق جديد',
    amountUsd: 5,
    dayLabel: 'أمس',
    incoming: true,
    icon: Icons.card_giftcard_rounded,
  ),
  SukoonWalletTx(
    title: 'اشتراك موسيقى',
    subtitle: 'تجديد تلقائي',
    amountUsd: -9.99,
    dayLabel: 'أمس',
    incoming: false,
    icon: Icons.music_note_rounded,
  ),
  SukoonWalletTx(
    title: 'تحويل إلى سارة',
    subtitle: 'تحويل فوري',
    amountUsd: -50,
    dayLabel: 'الاثنين',
    incoming: false,
    icon: Icons.send_rounded,
  ),
];

/// The Wallet Flagship screen: textured header, balance hero, action
/// tiles, earn + rewards, portfolio chart, assets, referral, and a
/// searchable transactions timeline — all wired with island feedback.
///
/// ```dart
/// SukoonApp(
///   preset: SukoonPreset.onyxOlive,
///   themeMode: ThemeMode.dark,
///   island: true,
///   home: const SukoonWalletScreen(),
/// )
/// ```
///
/// Data is simulated by default; pass real values and callbacks to
/// integrate. No real money moves inside the kit.
class SukoonWalletScreen extends StatefulWidget {
  const SukoonWalletScreen({
    super.key,
    this.balanceUsd = 2847.16,
    this.assets = sukoonWalletDemoAssets,
    this.transactions = sukoonWalletDemoTxs,
    this.accountLast4 = '1155',
    this.initialCurrency = SukoonCurrency.usd,
    this.arabicDigits = false,
    this.showPortfolioChart = true,
  });

  final double balanceUsd;
  final List<SukoonWalletAsset> assets;
  final List<SukoonWalletTx> transactions;
  final String accountLast4;
  final SukoonCurrency initialCurrency;
  final bool arabicDigits;
  final bool showPortfolioChart;

  @override
  State<SukoonWalletScreen> createState() => _SukoonWalletScreenState();
}

class _SukoonWalletScreenState extends State<SukoonWalletScreen> {
  late SukoonCurrency _currency = widget.initialCurrency;
  bool _hidden = false;
  String _filter = 'الكل';
  String _query = '';

  List<SukoonWalletTx> get _filteredTxs {
    return widget.transactions.where((SukoonWalletTx tx) {
      final bool filterOk = switch (_filter) {
        'وارد' => tx.incoming,
        'صادر' => !tx.incoming,
        _ => true,
      };
      final bool queryOk =
          _query.isEmpty || tx.title.contains(_query) || tx.subtitle.contains(_query);
      return filterOk && queryOk;
    }).toList();
  }

  Widget _sectionTitle(BuildContext context, String title,
      {String? action, VoidCallback? onAction}) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 26, bottom: 12),
      child: Row(
        children: <Widget>[
          Text(title,
              style: TextStyle(
                fontFamily: SukoonType.arabicFamily,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: scheme.onSurface,
              )),
          const SizedBox(width: 8),
          const SukoonSeedDot(size: 8),
          const Spacer(),
          if (action != null)
            SukoonPressable(
              onTap: onAction,
              child: Text(action,
                  style: TextStyle(
                    fontFamily: SukoonType.arabicFamily,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: scheme.primary,
                  )),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final List<SukoonWalletTx> txs = _filteredTxs;
    String? lastDay;
    final List<Widget> txWidgets = <Widget>[];
    for (final SukoonWalletTx tx in txs) {
      if (tx.dayLabel != lastDay) {
        lastDay = tx.dayLabel;
        txWidgets.add(Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 4),
          child: Text(tx.dayLabel,
              style: TextStyle(
                fontFamily: SukoonType.arabicFamily,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: scheme.onSurfaceVariant,
              )),
        ));
      }
      txWidgets.add(_txTile(context, tx));
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 130),
      children: <Widget>[
        Stack(
          children: <Widget>[
            SukoonWalletHeader(
              accountLast4: widget.accountLast4,
              hidden: _hidden,
              onToggleHidden: () => setState(() => _hidden = !_hidden),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 92),
              child: SukoonBalanceHero(
                balanceUsd: widget.balanceUsd,
                currency: _currency,
                hidden: _hidden,
                arabicDigits: widget.arabicDigits,
                onCurrencyChanged: (SukoonCurrency c) =>
                    setState(() => _currency = c),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SukoonWalletActions(
          onAdd: () => SukoonAddSheet.show(context),
          onSend: () => SukoonSendSheet.show(context,
              currency: _currency, arabicDigits: widget.arabicDigits),
          onRefer: () => SukoonIsland.success(context, 'رمز دعوتك جاهز بالأسفل'),
          onConvert: () => SukoonConvertSheet.show(context,
              arabicDigits: widget.arabicDigits),
          onMore: () => SukoonWalletIsland.priceAlert(context, 'SKN', 0.064),
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: SukoonEarnCard(
                earnedUsd: 128.40,
                currency: _currency,
                hidden: _hidden,
                arabicDigits: widget.arabicDigits,
                onTap: () =>
                    SukoonIsland.success(context, 'عائدك ينمو بهدوء كل يوم'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SukoonRewardsCard(
                currency: _currency,
                hidden: _hidden,
                arabicDigits: widget.arabicDigits,
              ),
            ),
          ],
        ),
        if (widget.showPortfolioChart) ...<Widget>[
          _sectionTitle(context, 'أداء المحفظة'),
          Container(
            decoration: _cardDeco(scheme),
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
            child: SukoonLineChart(
              height: 180,
              color: scheme.primary,
              seedColor: scheme.tertiary,
              points: const <SukoonChartPoint>[
                SukoonChartPoint(value: 2310, label: 'السبت'),
                SukoonChartPoint(value: 2405, label: 'الأحد'),
                SukoonChartPoint(value: 2360, label: 'الاثنين'),
                SukoonChartPoint(value: 2520, label: 'الثلاثاء'),
                SukoonChartPoint(value: 2615, label: 'الأربعاء'),
                SukoonChartPoint(value: 2740, label: 'الخميس'),
                SukoonChartPoint(value: 2847, label: 'اليوم'),
              ],
              formatter: (double v) => SukoonMoneyFormatter.format(v,
                  currency: _currency, arabicDigits: widget.arabicDigits),
            ),
          ),
        ],
        _sectionTitle(context, 'أصولي', action: 'الكل'),
        Container(
          decoration: _cardDeco(scheme),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          child: Column(
            children: <Widget>[
              for (int i = 0; i < widget.assets.length; i++) ...<Widget>[
                SukoonAssetTile(
                  asset: widget.assets[i],
                  currency: _currency,
                  hidden: _hidden,
                  arabicDigits: widget.arabicDigits,
                  onTap: () => SukoonAssetSheet.show(
                      context, widget.assets[i],
                      currency: _currency,
                      arabicDigits: widget.arabicDigits),
                ),
                if (i < widget.assets.length - 1)
                  Divider(
                    height: 1,
                    color: scheme.outlineVariant.withValues(alpha: 0.5),
                  ),
              ],
            ],
          ),
        ),
        _sectionTitle(context, 'الدعوات والمكافآت'),
        const SukoonReferCard(),
        _sectionTitle(context, 'المعاملات'),
        Container(
          decoration: BoxDecoration(
            color: scheme.surfaceContainer,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
                color: scheme.outlineVariant.withValues(alpha: 0.55)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: <Widget>[
              Icon(Icons.search_rounded,
                  size: 20, color: scheme.onSurfaceVariant),
              const SizedBox(width: 9),
              Expanded(
                child: TextField(
                  onChanged: (String v) => setState(() => _query = v.trim()),
                  style: TextStyle(
                    fontFamily: SukoonType.arabicFamily,
                    fontSize: 14.5,
                    color: scheme.onSurface,
                  ),
                  decoration: InputDecoration(
                    hintText: 'ابحث في معاملاتك…',
                    hintStyle: TextStyle(
                      fontFamily: SukoonType.arabicFamily,
                      color: scheme.onSurfaceVariant,
                    ),
                    border: InputBorder.none,
                    filled: false,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: <Widget>[
            for (final String f in const <String>['الكل', 'وارد', 'صادر'])
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: SukoonPressable(
                  onTap: () => setState(() => _filter = f),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 240),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: _filter == f
                          ? scheme.primary
                          : scheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(f,
                        style: TextStyle(
                          fontFamily: SukoonType.arabicFamily,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: _filter == f
                              ? scheme.onPrimary
                              : scheme.onSurfaceVariant,
                        )),
                  ),
                ),
              ),
          ],
        ),
        if (txWidgets.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 28),
            child: Center(
              child: Text('لا معاملات مطابقة',
                  style: TextStyle(
                    fontFamily: SukoonType.arabicFamily,
                    color: scheme.onSurfaceVariant,
                  )),
            ),
          )
        else
          ...txWidgets,
      ],
    );
  }

  Widget _txTile(BuildContext context, SukoonWalletTx tx) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color amountColor =
        tx.incoming ? const Color(0xFF4ADE9E) : scheme.onSurface;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: <Widget>[
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: scheme.surfaceContainer,
              borderRadius: _petal(16),
              border: Border.all(
                  color: scheme.outlineVariant.withValues(alpha: 0.5)),
            ),
            child: Icon(tx.icon, size: 21, color: scheme.onSurface),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(tx.title,
                    style: TextStyle(
                      fontFamily: SukoonType.arabicFamily,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    )),
                Text(tx.subtitle,
                    style: TextStyle(
                      fontFamily: SukoonType.arabicFamily,
                      fontSize: 12.5,
                      color: scheme.onSurfaceVariant,
                    )),
              ],
            ),
          ),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
            SukoonMoneyFormatter.format(tx.amountUsd,
                currency: _currency,
                hidden: _hidden,
                arabicDigits: widget.arabicDigits,
                signed: true),
            style: _moneyStyle(context, 15,
                weight: FontWeight.w700, color: amountColor),
            ),
          ),
        ],
      ),
    );
  }
}
