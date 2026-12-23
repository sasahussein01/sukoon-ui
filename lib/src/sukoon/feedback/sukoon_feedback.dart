// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../bottom_sheet.dart';
import '../../color_scheme.dart';
import '../../dialog.dart';
import '../../filled_button.dart';
import '../../icons.dart';
import '../../list_tile.dart';
import '../../scaffold.dart';
import '../../snack_bar.dart';
import '../../text_button.dart';
import '../app/sukoon_app.dart';
import '../sukoon_shapes.dart';
import '../sukoon_tokens.dart';

/// Shimmering skeleton placeholder with a soft seed-light sweep.
/// Honors reduced-motion (static block).
class SukoonSkeleton extends StatefulWidget {
  const SukoonSkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.radius = SukoonRadius.sm,
  });

  /// Block width (full width by default).
  final double? width;

  /// Block height.
  final double height;

  /// Corner radius.
  final double radius;

  @override
  State<SukoonSkeleton> createState() => _SukoonSkeletonState();
}

class _SukoonSkeletonState extends State<SukoonSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final Color base = scheme.surfaceContainerHighest.withValues(alpha: 0.55);
    if (context.reduceMotion) {
      return Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: base,
          borderRadius: BorderRadius.circular(widget.radius),
        ),
      );
    }
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, _) {
        final double t = _controller.value;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            gradient: LinearGradient(
              begin: AlignmentDirectional(-1.5 + 3 * t, 0),
              end: AlignmentDirectional(-0.5 + 3 * t, 0),
              colors: <Color>[
                base,
                scheme.surfaceBright.withValues(alpha: 0.9),
                base,
              ],
            ),
          ),
        );
      },
    );
  }
}

/// A ready-made skeleton list (avatar + two lines) for loading screens.
class SukoonSkeletonList extends StatelessWidget {
  const SukoonSkeletonList({super.key, this.count = 4});

  /// Number of placeholder rows.
  final int count;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        for (int i = 0; i < count; i++) ...<Widget>[
          if (i > 0) const SizedBox(height: SukoonSpacing.lg),
          const Row(
            children: <Widget>[
              SukoonSkeleton(width: 52, height: 52, radius: 18),
              SizedBox(width: SukoonSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    SukoonSkeleton(width: 150, height: 15),
                    SizedBox(height: 8),
                    SukoonSkeleton(height: 13),
                  ],
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Calm empty state: seed motif, title, message and optional action.
/// Pair with `SukoonEmptyAnimation` (Lottie) for the illustrated variant.
class SukoonEmptyState extends StatelessWidget {
  const SukoonEmptyState({
    super.key,
    required this.title,
    this.message,
    this.icon = Icons.spa_outlined,
    this.actionLabel,
    this.onAction,
    this.illustration,
  });

  /// Headline.
  final String title;

  /// Supporting message.
  final String? message;

  /// Icon shown in the petal medallion (ignored if [illustration] set).
  final IconData icon;

  /// Optional action button label.
  final String? actionLabel;

  /// Action handler.
  final VoidCallback? onAction;

  /// Optional illustration widget (e.g. a Lottie animation).
  final Widget? illustration;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(SukoonSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            illustration ??
                Container(
                  width: 92,
                  height: 92,
                  decoration: ShapeDecoration(
                    color: scheme.primaryContainer.withValues(alpha: 0.6),
                    shape: const SukoonPetalBorder(radius: 34, seedRadius: 14),
                  ),
                  child: Icon(icon, size: 42, color: scheme.onPrimaryContainer),
                ),
            const SizedBox(height: SukoonSpacing.lg),
            Text(
              title,
              style: context.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            if (message != null) ...<Widget>[
              const SizedBox(height: SukoonSpacing.xs),
              Text(
                message!,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (actionLabel != null && onAction != null) ...<Widget>[
              const SizedBox(height: SukoonSpacing.lg),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Circular progress ring with a golden seed head and center label.
class SukoonProgressRing extends StatelessWidget {
  const SukoonProgressRing({
    super.key,
    required this.value,
    this.size = 92,
    this.strokeWidth = 9,
    this.center,
  });

  /// Progress 0..1.
  final double value;

  /// Ring diameter.
  final double size;

  /// Stroke width.
  final double strokeWidth;

  /// Optional center widget (defaults to a percentage label).
  final Widget? center;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: value.clamp(0, 1)),
        duration: SukoonMotion.settle,
        curve: SukoonMotion.bloomCurve,
        builder: (BuildContext context, double v, _) {
          return Stack(
            alignment: Alignment.center,
            children: <Widget>[
              CustomPaint(
                size: Size.square(size),
                painter: _RingPainter(
                  value: v,
                  track: scheme.surfaceContainerHighest,
                  color: scheme.primary,
                  seed: scheme.tertiary,
                  strokeWidth: strokeWidth,
                ),
              ),
              center ??
                  Text(
                    '${(v * 100).round()}%',
                    style: context.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.value,
    required this.track,
    required this.color,
    required this.seed,
    required this.strokeWidth,
  });

  final double value;
  final Color track;
  final Color color;
  final Color seed;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double radius = (size.shortestSide - strokeWidth) / 2;
    final Paint trackPaint = Paint()
      ..color = track
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, trackPaint);
    if (value <= 0) return;
    final Paint arc = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    const double start = -math.pi / 2;
    final double sweep = math.pi * 2 * value;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      start,
      sweep,
      false,
      arc,
    );
    final Offset head = Offset(
      center.dx + radius * math.cos(start + sweep),
      center.dy + radius * math.sin(start + sweep),
    );
    canvas.drawCircle(head, strokeWidth * 0.62, Paint()..color = seed);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.color != color;
}

/// Toast helpers — one call, Sukoon-styled floating snackbar.
abstract final class SukoonToast {
  /// Show a toast with an optional icon and action.
  static void show(
    BuildContext context,
    String message, {
    IconData? icon,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = const Duration(seconds: 3),
  }) {
    HapticFeedback.selectionClick();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: duration,
        content: Row(
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(icon, size: 20),
              const SizedBox(width: SukoonSpacing.sm),
            ],
            Expanded(child: Text(message)),
          ],
        ),
        action: actionLabel == null
            ? null
            : SnackBarAction(label: actionLabel, onPressed: onAction ?? () {}),
      ),
    );
  }

  /// Success toast with a check mark.
  static void success(BuildContext context, String message) =>
      show(context, message, icon: Icons.check_circle_rounded);

  /// Error toast.
  static void error(BuildContext context, String message) =>
      show(context, message, icon: Icons.error_rounded);
}

/// Dialog helpers with Seed Bloom entrance.
abstract final class SukoonDialogs {
  /// Confirmation dialog. Returns true when confirmed.
  static Future<bool> confirm(
    BuildContext context, {
    required String title,
    String? message,
    String confirmLabel = 'تأكيد',
    String cancelLabel = 'إلغاء',
    bool destructive = false,
  }) async {
    final bool? result = await showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: title,
      barrierColor: context.colors.scrim.withValues(alpha: 0.38),
      transitionDuration: SukoonMotion.settle,
      pageBuilder: (BuildContext context, _, __) {
        return AlertDialog(
          title: Row(
            children: <Widget>[
              const SukoonSeedDot(),
              const SizedBox(width: SukoonSpacing.sm),
              Expanded(child: Text(title)),
            ],
          ),
          content: message == null ? null : Text(message),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(cancelLabel),
            ),
            FilledButton(
              style: destructive
                  ? FilledButton.styleFrom(
                      backgroundColor: context.colors.error,
                      foregroundColor: context.colors.onError,
                    )
                  : null,
              onPressed: () => Navigator.pop(context, true),
              child: Text(confirmLabel),
            ),
          ],
        );
      },
      transitionBuilder: _bloomTransition,
    );
    return result ?? false;
  }

  /// Simple info dialog with one button.
  static Future<void> info(
    BuildContext context, {
    required String title,
    required String message,
    String buttonLabel = 'حسنًا',
  }) {
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: title,
      barrierColor: context.colors.scrim.withValues(alpha: 0.38),
      transitionDuration: SukoonMotion.settle,
      pageBuilder: (BuildContext context, _, __) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: <Widget>[
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: Text(buttonLabel),
          ),
        ],
      ),
      transitionBuilder: _bloomTransition,
    );
  }

  static Widget _bloomTransition(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondary,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final Animation<double> curved = CurvedAnimation(
      parent: animation,
      curve: SukoonMotion.bloomCurve,
      reverseCurve: SukoonMotion.travelCurve,
    );
    return FadeTransition(
      opacity: animation,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.88, end: 1).animate(curved),
        alignment: const Alignment(-0.85, 1),
        child: child,
      ),
    );
  }
}

/// Bottom-sheet helper with Sukoon shape, drag handle and safe padding.
abstract final class SukoonSheets {
  /// Show a modal bottom sheet.
  static Future<T?> show<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    bool isScrollControlled = true,
  }) {
    HapticFeedback.selectionClick();
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      useSafeArea: true,
      builder: (BuildContext context) => Padding(
        padding: EdgeInsets.only(
          left: SukoonSpacing.page,
          right: SukoonSpacing.page,
          bottom: MediaQuery.viewInsetsOf(context).bottom + SukoonSpacing.xl,
        ),
        child: builder(context),
      ),
    );
  }

  /// Action sheet: a list of choices with icons.
  static Future<int?> actions(
    BuildContext context, {
    required String title,
    required List<({IconData icon, String label})> actions,
  }) {
    return show<int>(
      context,
      builder: (BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: context.textTheme.titleLarge),
          const SizedBox(height: SukoonSpacing.md),
          for (int i = 0; i < actions.length; i++)
            ListTile(
              leading: Icon(actions[i].icon),
              title: Text(actions[i].label),
              onTap: () => Navigator.pop(context, i),
            ),
        ],
      ),
    );
  }
}

/// Animated number counter with tabular-feel easing.
class SukoonAnimatedCounter extends StatelessWidget {
  const SukoonAnimatedCounter({
    super.key,
    required this.value,
    this.style,
    this.suffix = '',
    this.decimals = 0,
    this.duration = const Duration(milliseconds: 900),
  });

  /// Target value.
  final double value;

  /// Text style.
  final TextStyle? style;

  /// Suffix appended after the number (e.g. ' ر.س').
  final String suffix;

  /// Decimal places.
  final int decimals;

  /// Count duration.
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value),
      duration: context.reduceMotion ? Duration.zero : duration,
      curve: SukoonMotion.travelCurve,
      builder: (BuildContext context, double v, _) => Text(
        '${v.toStringAsFixed(decimals)}$suffix',
        style: style ?? context.textTheme.headlineMedium,
      ),
    );
  }
}
