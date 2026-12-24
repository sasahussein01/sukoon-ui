// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon v7 "life" modules — shared building blocks for the commerce,
// social, food and travel kits: Arabic-first number/money formatting,
// petal cards, quantity steppers, star ratings, painted media thumbs
// and initial avatars. Everything is theme-token driven, RTL-safe and
// honours reduced-motion; no image assets are required.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../colors.dart';
import '../../icons.dart';
import '../../theme.dart';
import '../sukoon_shapes.dart';
import '../sukoon_tokens.dart';
import '../../color_scheme.dart';

/// Arabic-Indic digit + money formatting shared by the life modules.
/// تنسيق الأرقام والأسعار بالعربية لوحدات الحياة.
abstract final class SukoonLifeFormat {
  static const String _arabicDigits = '٠١٢٣٤٥٦٧٨٩';

  /// Converts Latin digits in [value] to Arabic-Indic digits.
  /// يحوّل الأرقام اللاتينية إلى أرقام عربية مشرقية.
  static String digits(Object? value) =>
      (value ?? '').toString().replaceAllMapped(
        RegExp('[0-9]'),
        (Match m) => _arabicDigits[int.parse(m[0]!)],
      );

  /// Groups thousands with the Arabic thousands separator (٬).
  /// يفصل الآلاف بفاصلة الآلاف العربية.
  static String grouped(num value, {int decimals = 0}) {
    final String fixed = value.abs().toStringAsFixed(decimals);
    final List<String> parts = fixed.split('.');
    final String whole = parts.first;
    final StringBuffer out = StringBuffer(value < 0 ? '-' : '');
    for (int i = 0; i < whole.length; i++) {
      if (i > 0 && (whole.length - i) % 3 == 0) {
        out.write('٬');
      }
      out.write(whole[i]);
    }
    if (decimals > 0 && parts.length > 1) {
      out
        ..write('٫')
        ..write(parts[1]);
    }
    return digits(out.toString());
  }

  /// A price like «١٬٢٥٠ ج.م» — amount first, currency after (RTL natural).
  /// سعر بصيغة «١٬٢٥٠ ج.م».
  static String money(num amount, {String currency = 'ج.م', int decimals = 0}) {
    return '${grouped(amount, decimals: decimals)} $currency';
  }

  /// Compact social counts: ٩٩٩، ١٫٢ ألف، ٣٫٤ مليون.
  /// أعداد مختصرة للسوشيال: ألف / مليون.
  static String compactCount(int value) {
    if (value.abs() < 1000) {
      return digits(value);
    }
    if (value.abs() < 1000000) {
      final double k = value / 1000;
      final String s = k == k.roundToDouble()
          ? grouped(k)
          : grouped(k, decimals: 1);
      return '$s ألف';
    }
    final double m = value / 1000000;
    final String s = m == m.roundToDouble()
        ? grouped(m)
        : grouped(m, decimals: 1);
    return '$s مليون';
  }

  /// Two-digit clock part for countdowns, e.g. ٠٧.
  /// جزء ساعة من رقمين للعدّادات.
  static String twoDigits(int value) =>
      digits(value.toString().padLeft(2, '0'));

  /// A duration as «٠١:٢٣:٤٥» (hours shown only when needed).
  /// مدة بصيغة ساعة:دقيقة:ثانية.
  static String clock(Duration d) {
    final int h = d.inHours;
    final int m = d.inMinutes.remainder(60);
    final int s = d.inSeconds.remainder(60);
    if (h > 0) {
      return '${twoDigits(h)}:${twoDigits(m)}:${twoDigits(s)}';
    }
    return '${twoDigits(m)}:${twoDigits(s)}';
  }
}

/// The calm petal card every life module sits on: tonal surface, hairline
/// outline, signature seed corner. بطاقة البتلة الهادئة الأساسية.
class SukoonLifeCard extends StatelessWidget {
  const SukoonLifeCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsetsDirectional.all(SukoonSpacing.md),
    this.color,
    this.onTap,
    this.semanticLabel,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    Widget card = Container(
      padding: padding,
      decoration: ShapeDecoration(
        color: color ?? scheme.surfaceContainerLowest,
        shape: SukoonPetalBorder(
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      child: child,
    );
    if (onTap != null) {
      card = SukoonPressable(onTap: onTap, child: card);
    }
    if (semanticLabel != null) {
      card = Semantics(
        label: semanticLabel,
        button: onTap != null,
        child: card,
      );
    }
    return card;
  }
}

/// Section heading with the golden seed dot. عنوان قسم مع نقطة البذرة.
class SukoonLifeSectionTitle extends StatelessWidget {
  const SukoonLifeSectionTitle({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Padding(
          padding: EdgeInsetsDirectional.only(top: 7),
          child: SukoonSeedDot(size: 8),
        ),
        const SizedBox(width: SukoonSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        if (actionLabel != null)
          Semantics(
            button: true,
            label: actionLabel,
            child: GestureDetector(
              onTap: onAction,
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: SukoonSpacing.xs,
                  vertical: SukoonSpacing.xxs,
                ),
                child: Text(
                  actionLabel!,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Plus/minus quantity stepper with a blooming number. عدّاد كمية.
class SukoonLifeQtyStepper extends StatelessWidget {
  const SukoonLifeQtyStepper({
    super.key,
    required this.quantity,
    required this.onChanged,
    this.min = 1,
    this.max = 99,
    this.compact = false,
    this.semanticLabel = 'الكمية',
  });

  final int quantity;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;
  final bool compact;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool reduced = MediaQuery.disableAnimationsOf(context);
    final double button = compact ? 32 : 40;
    Widget stepButton({
      required IconData icon,
      required String label,
      required bool enabled,
      required VoidCallback onTap,
    }) {
      return Semantics(
        button: true,
        enabled: enabled,
        label: label,
        child: GestureDetector(
          onTap: enabled ? onTap : null,
          child: Container(
            width: button,
            height: button,
            decoration: BoxDecoration(
              color: enabled
                  ? scheme.primaryContainer
                  : scheme.surfaceContainerHighest,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: compact ? 16 : 20,
              color: enabled
                  ? scheme.onPrimaryContainer
                  : scheme.onSurfaceVariant.withValues(alpha: 0.5),
            ),
          ),
        ),
      );
    }

    return Semantics(
      label: '$semanticLabel ${SukoonLifeFormat.digits(quantity)}',
      child: Container(
        padding: const EdgeInsetsDirectional.all(4),
        decoration: ShapeDecoration(
          color: scheme.surfaceContainerLow,
          shape: const StadiumBorder(),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            stepButton(
              icon: Icons.remove_rounded,
              label: 'إنقاص $semanticLabel',
              enabled: quantity > min,
              onTap: () => onChanged(math.max(min, quantity - 1)),
            ),
            SizedBox(
              width: compact ? 34 : 44,
              child: AnimatedSwitcher(
                duration: reduced ? Duration.zero : SukoonMotion.quick,
                transitionBuilder: (Widget child, Animation<double> anim) {
                  return ScaleTransition(
                    scale: Tween<double>(begin: 0.7, end: 1).animate(
                      CurvedAnimation(
                        parent: anim,
                        curve: SukoonMotion.bloomCurve,
                      ),
                    ),
                    child: FadeTransition(opacity: anim, child: child),
                  );
                },
                child: Text(
                  SukoonLifeFormat.digits(quantity),
                  key: ValueKey<int>(quantity),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            stepButton(
              icon: Icons.add_rounded,
              label: 'زيادة $semanticLabel',
              enabled: quantity < max,
              onTap: () => onChanged(math.min(max, quantity + 1)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Five-star rating row (supports halves), seed-gold by default.
/// صف نجوم تقييم يدعم الأنصاف.
class SukoonLifeStarRating extends StatelessWidget {
  const SukoonLifeStarRating({
    super.key,
    required this.rating,
    this.size = 16,
    this.onRate,
    this.semanticLabel,
  });

  /// 0..5, halves allowed.
  final double rating;
  final double size;

  /// When set, stars become tappable 1..5. عند تعيينها تصبح النجوم قابلة للمس.
  final ValueChanged<int>? onRate;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool dark = scheme.brightness == Brightness.dark;
    final Color gold = dark ? SukoonColors.darkSeed : SukoonColors.lightSeed;
    final List<Widget> stars = <Widget>[];
    for (int i = 1; i <= 5; i++) {
      final IconData icon = rating >= i
          ? Icons.star_rounded
          : (rating >= i - 0.5
                ? Icons.star_half_rounded
                : Icons.star_border_rounded);
      Widget star = Icon(
        icon,
        size: size,
        color: rating >= i - 0.5 ? gold : scheme.outline.withValues(alpha: 0.7),
      );
      if (onRate != null) {
        star = Semantics(
          button: true,
          label: '${SukoonLifeFormat.digits(i)} نجوم',
          child: GestureDetector(
            onTap: () => onRate!(i),
            child: Padding(
              padding: const EdgeInsetsDirectional.all(2),
              child: star,
            ),
          ),
        );
      }
      stars.add(star);
    }
    return Semantics(
      label:
          semanticLabel ??
          'التقييم ${SukoonLifeFormat.digits(rating.toStringAsFixed(1))} من ٥',
      child: Row(mainAxisSize: MainAxisSize.min, children: stars),
    );
  }
}

/// Painted media placeholder: a calm two-tone gradient with a soft icon
/// and seed dot — lets every kit look finished without image assets.
/// Pass [image] to show a real photo instead.
/// عنصر وسائط مرسوم بتدرّج هادئ، أو صورة حقيقية عند تمريرها.
class SukoonLifeThumb extends StatelessWidget {
  const SukoonLifeThumb({
    super.key,
    this.image,
    this.icon = Icons.image_rounded,
    this.seed = 0,
    this.height,
    this.width,
    this.radius = SukoonRadius.md,
    this.child,
    this.semanticLabel,
  });

  final ImageProvider? image;
  final IconData icon;

  /// Varies the gradient hue deterministically. يغيّر درجة التدرّج.
  final int seed;
  final double? height;
  final double? width;
  final double radius;
  final Widget? child;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final List<Color> palette = <Color>[
      scheme.primaryContainer,
      scheme.secondaryContainer,
      scheme.tertiaryContainer,
      scheme.surfaceContainerHighest,
    ];
    final Color a = palette[seed.abs() % palette.length];
    final Color b = palette[(seed.abs() + 1) % palette.length];
    final BorderRadiusDirectional corners = BorderRadiusDirectional.only(
      topStart: Radius.circular(radius),
      topEnd: Radius.circular(radius),
      bottomEnd: Radius.circular(radius),
      bottomStart: Radius.circular(math.min(10, radius)),
    );
    Widget content;
    if (image != null) {
      content = Image(image: image!, fit: BoxFit.cover);
    } else {
      content = Stack(
        fit: StackFit.expand,
        children: <Widget>[
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: <Color>[a, b],
              ),
            ),
          ),
          CustomPaint(painter: _SukoonLifePetalPainter(color: scheme.surface)),
          Center(
            child: Icon(
              icon,
              size: 40,
              color: scheme.onSurfaceVariant.withValues(alpha: 0.55),
            ),
          ),
        ],
      );
    }
    return Semantics(
      image: true,
      label: semanticLabel,
      child: ClipRRect(
        borderRadius: corners,
        child: SizedBox(
          width: width,
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[content, ?child],
          ),
        ),
      ),
    );
  }
}

class _SukoonLifePetalPainter extends CustomPainter {
  const _SukoonLifePetalPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..color = color.withValues(alpha: 0.16);
    // Two soft petal arcs drifting from the seed corner.
    for (int i = 0; i < 3; i++) {
      final double r = size.shortestSide * (0.35 + i * 0.28);
      canvas.drawCircle(Offset(size.width, size.height), r, paint);
    }
    final Paint seedPaint = Paint()..color = color.withValues(alpha: 0.5);
    canvas.drawCircle(
      Offset(size.width - 14, size.height - 14),
      3.5,
      seedPaint,
    );
  }

  @override
  bool shouldRepaint(_SukoonLifePetalPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Initial-letter avatar with a deterministic tonal wash.
/// صورة رمزية بحرف أول وتدرّج لوني ثابت.
class SukoonLifeAvatar extends StatelessWidget {
  const SukoonLifeAvatar({
    super.key,
    required this.name,
    this.image,
    this.size = 44,
    this.ringColor,
    this.onTap,
  });

  final String name;
  final ImageProvider? image;
  final double size;

  /// Story-ring colour; null hides the ring. لون حلقة القصة.
  final Color? ringColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<Color> palette = <Color>[
      scheme.primaryContainer,
      scheme.secondaryContainer,
      scheme.tertiaryContainer,
    ];
    final int hash = name.codeUnits.fold<int>(0, (int a, int b) => a + b);
    final Color bg = palette[hash % palette.length];
    final String initial = name.trim().isEmpty
        ? '؟'
        : name.trim().characters.first;
    Widget avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        image: image == null
            ? null
            : DecorationImage(image: image!, fit: BoxFit.cover),
      ),
      alignment: Alignment.center,
      child: image == null
          ? Text(
              initial,
              style: theme.textTheme.titleMedium?.copyWith(
                color: scheme.onPrimaryContainer,
                fontWeight: FontWeight.w700,
                fontSize: size * 0.42,
              ),
            )
          : null,
    );
    if (ringColor != null) {
      avatar = Container(
        padding: const EdgeInsetsDirectional.all(2.5),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: ringColor!, width: 2.5),
        ),
        child: avatar,
      );
    }
    if (onTap != null) {
      avatar = GestureDetector(onTap: onTap, child: avatar);
    }
    return Semantics(label: name, button: onTap != null, child: avatar);
  }
}

/// Small tonal chip with optional leading icon. شريحة صغيرة هادئة.
class SukoonLifeChip extends StatelessWidget {
  const SukoonLifeChip({
    super.key,
    required this.label,
    this.icon,
    this.selected = false,
    this.onTap,
    this.filledColor,
  });

  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback? onTap;
  final Color? filledColor;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color bg = selected
        ? (filledColor ?? scheme.primary)
        : scheme.surfaceContainerLow;
    final Color fg = selected ? scheme.onPrimary : scheme.onSurfaceVariant;
    Widget chip = AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : SukoonMotion.quick,
      curve: SukoonMotion.travelCurve,
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: SukoonSpacing.sm,
        vertical: SukoonSpacing.xs,
      ),
      decoration: ShapeDecoration(
        color: bg,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? Colors.transparent : scheme.outlineVariant,
          ),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 15, color: fg),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: fg,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
    if (onTap != null) {
      chip = GestureDetector(onTap: onTap, child: chip);
    }
    return Semantics(
      button: onTap != null,
      selected: selected,
      label: label,
      child: chip,
    );
  }
}

/// Calm determinate progress bar with a seed dot riding the fill edge.
/// شريط تقدّم هادئ مع نقطة بذرة على الحافة.
class SukoonLifeProgressBar extends StatelessWidget {
  const SukoonLifeProgressBar({
    super.key,
    required this.value,
    this.height = 8,
    this.color,
    this.semanticLabel,
  });

  /// 0..1 (clamped). من صفر إلى واحد.
  final double value;
  final double height;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool reduced = MediaQuery.disableAnimationsOf(context);
    final double v = value.clamp(0.0, 1.0);
    return Semantics(
      label: semanticLabel,
      value: '${SukoonLifeFormat.digits((v * 100).round())}٪',
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double w = constraints.maxWidth;
          return Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              Container(
                height: height,
                decoration: ShapeDecoration(
                  color: scheme.surfaceContainerHighest,
                  shape: const StadiumBorder(),
                ),
              ),
              AnimatedContainer(
                duration: reduced ? Duration.zero : SukoonMotion.bloom,
                curve: SukoonMotion.travelCurve,
                height: height,
                width: w * v,
                decoration: ShapeDecoration(
                  color: color ?? scheme.primary,
                  shape: const StadiumBorder(),
                ),
              ),
              if (v > 0 && v < 1)
                PositionedDirectional(
                  start: (w * v - 5).clamp(0.0, w - 10),
                  top: height / 2 - 5,
                  child: const SukoonSeedDot(size: 10),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Price text with optional struck-through original + discount badge.
/// نص سعر مع السعر الأصلي مشطوبًا وشارة خصم.
class SukoonLifePrice extends StatelessWidget {
  const SukoonLifePrice({
    super.key,
    required this.amount,
    this.originalAmount,
    this.currency = 'ج.م',
    this.large = false,
  });

  final double amount;
  final double? originalAmount;
  final String currency;
  final bool large;

  int? get _discountPercent {
    final double? original = originalAmount;
    if (original == null || original <= amount || original <= 0) {
      return null;
    }
    return ((1 - amount / original) * 100).round();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int? discount = _discountPercent;
    return Wrap(
      spacing: SukoonSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        Text(
          SukoonLifeFormat.money(amount, currency: currency),
          style:
              (large ? theme.textTheme.titleLarge : theme.textTheme.titleSmall)
                  ?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w800,
                  ),
        ),
        if (originalAmount != null && originalAmount! > amount)
          Text(
            SukoonLifeFormat.money(originalAmount!, currency: currency),
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              decoration: TextDecoration.lineThrough,
            ),
          ),
        if (discount != null)
          Container(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 7,
              vertical: 2,
            ),
            decoration: ShapeDecoration(
              color: scheme.errorContainer,
              shape: const StadiumBorder(),
            ),
            child: Text(
              'خصم ${SukoonLifeFormat.digits(discount)}٪',
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onErrorContainer,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
      ],
    );
  }
}
