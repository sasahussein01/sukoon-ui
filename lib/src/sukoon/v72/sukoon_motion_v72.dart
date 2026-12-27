// Sukoon UI v72 — CALM MOTION SYSTEM v2.
//
// Every movement in a Sukoon app — navigation, exit, sheets,
// dialogs, dock, island, lists, buttons — speaks one calm
// language: short (120–320ms), one easing family, transform and
// opacity only, and full respect for reduced motion. A beginner
// gets professional motion by default because the defaults are
// the system; there is no parameter that makes it bouncy or loud.
import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';

import '../../colors.dart';
import '../../icons.dart';
import '../v70/sukoon_composition_v70.dart';

/// Motion tokens. Durations are clamped to the calm band.
abstract final class SukoonCalmMotion {
  static const micro = Duration(milliseconds: 120);
  static const small = Duration(milliseconds: 180);
  static const medium = Duration(milliseconds: 240);
  static const large = Duration(milliseconds: 320);

  /// The one Sukoon easing: fast arrival, long calm settle.
  static const calmOut = Cubic(0.22, 1, 0.36, 1);

  /// For elements leaving: gentle departure, no snap.
  static const calmIn = Cubic(0.55, 0, 0.85, 0.36);

  static const calmInOut = Cubic(0.45, 0, 0.2, 1);

  /// Resolve a duration against reduced-motion settings.
  static Duration resolve(BuildContext context, Duration d) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : d;

  /// Clamp any requested duration into the calm 120–320ms band.
  static Duration clamp(Duration d) {
    if (d < micro) return micro;
    if (d > large) return large;
    return d;
  }
}

/// Page transition flavors, all calm.
enum SukoonCalmTransition {
  /// New screen blooms from a seed point: fade + gentle scale/rise.
  seedBloom,

  /// Screens slide along one axis (RTL-aware), old one parallaxes.
  sharedAxis,

  /// Old fades out, new fades in with a breath of scale.
  fadeThrough,
}

/// Builds the transition for [kind] at animation [t] (0..1).
/// Exposed so demos/tests can freeze mid-transition frames.
Widget sukoonPageTransitionFrame({
  required SukoonCalmTransition kind,
  required double t,
  required Widget child,
  required bool rtl,
  bool exiting = false,
}) {
  final e = SukoonCalmMotion.calmOut.transform(t.clamp(0, 1));
  switch (kind) {
    case SukoonCalmTransition.seedBloom:
      return Opacity(
        opacity: e,
        child: Transform.translate(
          offset: Offset(0, 26 * (1 - e)),
          child: Transform.scale(scale: 0.965 + 0.035 * e, child: child),
        ),
      );
    case SukoonCalmTransition.sharedAxis:
      final dir = rtl ? -1.0 : 1.0;
      final dx = exiting ? -34 * e * dir : 56 * (1 - e) * dir;
      return Opacity(
        opacity: exiting ? 1 - 0.35 * e : 0.25 + 0.75 * e,
        child: Transform.translate(offset: Offset(dx, 0), child: child),
      );
    case SukoonCalmTransition.fadeThrough:
      return Opacity(
        opacity: e,
        child: Transform.scale(scale: 0.98 + 0.02 * e, child: child),
      );
  }
}

/// A calm page route. Use instead of MaterialPageRoute and every
/// navigation/exit already feels professional. Supports the
/// Android predictive-back gesture through the theme builder
/// (see SukoonCalmPageTransitionsBuilder) and the manifest flag
/// in templates/android/.
class SukoonPageRoute<T> extends PageRouteBuilder<T> {
  SukoonPageRoute({
    required WidgetBuilder builder,
    this.kind = SukoonCalmTransition.seedBloom,
    super.settings,
  }) : super(
          pageBuilder: (context, animation, secondary) => builder(context),
          transitionDuration: SukoonCalmMotion.large,
          reverseTransitionDuration: SukoonCalmMotion.medium,
          transitionsBuilder: (context, animation, secondary, child) {
            final rtl = Directionality.of(context) == TextDirection.rtl;
            final reduce = MediaQuery.disableAnimationsOf(context);
            if (reduce) return child;
            return Stack(
              children: [
                sukoonPageTransitionFrame(
                  kind: kind,
                  t: animation.value,
                  rtl: rtl,
                  child: child,
                ),
              ],
            );
          },
        );

  final SukoonCalmTransition kind;
}

/// Theme-level transitions builder: every route in the app —
/// including routes a beginner creates with MaterialPageRoute —
/// inherits calm motion, and Android predictive back previews the
/// exit (screen shrinks with rounded corners over the previous).
class SukoonCalmPageTransitionsBuilder extends PageTransitionsBuilder {
  const SukoonCalmPageTransitionsBuilder({
    this.kind = SukoonCalmTransition.seedBloom,
  });

  final SukoonCalmTransition kind;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) => sukoonPageTransitionFrame(
        kind: kind,
        t: animation.value,
        rtl: rtl,
        child: child,
      ),
    );
  }
}

/// Predictive-back preview frame: while the user swipes back, the
/// current screen shrinks, rounds its corners and slides toward
/// the edge, revealing the previous screen calmly underneath.
/// [progress] 0 = at rest, 1 = fully committed exit.
class SukoonPredictiveBackFrame extends StatelessWidget {
  const SukoonPredictiveBackFrame({
    super.key,
    required this.progress,
    required this.child,
    required this.previous,
  });

  final double progress;
  final Widget child;
  final Widget previous;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final e = SukoonCalmMotion.calmOut.transform(progress.clamp(0, 1));
    final dir = rtl ? -1.0 : 1.0;
    return Stack(
      children: [
        Positioned.fill(
          child: Transform.scale(
            scale: 0.94 + 0.06 * e,
            child: Opacity(opacity: 0.55 + 0.45 * e, child: previous),
          ),
        ),
        Positioned.fill(
          child: Transform.translate(
            offset: Offset(72 * e * dir, 0),
            child: Transform.scale(
              scale: 1 - 0.08 * e,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6 + 26 * e),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.28 * e),
                        blurRadius: 14 * e,
                        offset: Offset(-12 * e * dir, 0),
                      ),
                    ],
                  ),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Sheet frame at a frozen [t]: rises with calm easing over a
/// blurred dim. t=1 fully open; mid values are enter/exit frames.
class SukoonSheetFrame extends StatelessWidget {
  const SukoonSheetFrame({
    super.key,
    required this.t,
    required this.child,
    required this.background,
    this.world,
  });

  final double t;
  final Widget child;
  final Widget background;
  final SukoonHueWorld? world;

  @override
  Widget build(BuildContext context) {
    final e = SukoonCalmMotion.calmOut.transform(t.clamp(0, 1));
    return Stack(
      children: [
        Positioned.fill(
          child: Transform.scale(scale: 1 - 0.04 * e, child: background),
        ),
        Positioned.fill(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 14 * e, sigmaY: 14 * e),
            child: ColoredBox(color: Colors.black.withValues(alpha: 0.32 * e)),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Transform.translate(
            offset: Offset(0, 340 * (1 - e)),
            child: Opacity(opacity: 0.4 + 0.6 * e, child: child),
          ),
        ),
      ],
    );
  }
}

/// Show a calm bottom sheet: blurred backdrop, rise with settle,
/// exit mirrors enter. Returns the popped value.
Future<T?> showSukoonCalmSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  final reduce = MediaQuery.disableAnimationsOf(context);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'إغلاق',
    barrierColor: const Color(0x00000000),
    transitionDuration: reduce ? Duration.zero : SukoonCalmMotion.large,
    pageBuilder: (context, animation, secondary) => const SizedBox.shrink(),
    transitionBuilder: (context, animation, secondary, _) {
      return SukoonSheetFrame(
        t: animation.value,
        background: const SizedBox.expand(),
        child: Builder(builder: builder),
      );
    },
  );
}

/// Show a calm dialog: fade + seed-bloom scale over blur.
Future<T?> showSukoonCalmDialog<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  final reduce = MediaQuery.disableAnimationsOf(context);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'إغلاق',
    barrierColor: const Color(0x00000000),
    transitionDuration: reduce ? Duration.zero : SukoonCalmMotion.medium,
    pageBuilder: (context, animation, secondary) => const SizedBox.shrink(),
    transitionBuilder: (context, animation, secondary, _) {
      final e = SukoonCalmMotion.calmOut.transform(animation.value);
      return Stack(
        children: [
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 14 * e, sigmaY: 14 * e),
              child:
                  ColoredBox(color: Colors.black.withValues(alpha: 0.32 * e)),
            ),
          ),
          Center(
            child: Opacity(
              opacity: e,
              child: Transform.scale(
                scale: 0.94 + 0.06 * e,
                child: Builder(builder: builder),
              ),
            ),
          ),
        ],
      );
    },
  );
}

/// Staggered calm entrance for list rows: each row fades and
/// rises 14px, 36ms after the previous, capped so long lists
/// never feel slow. [progress] freezes the whole stagger.
class SukoonStagger extends StatelessWidget {
  const SukoonStagger({
    super.key,
    required this.index,
    required this.child,
    this.progress,
  });

  final int index;
  final Widget child;

  /// Global stagger progress 0..1 (freeze for screenshots).
  final double? progress;

  @override
  Widget build(BuildContext context) {
    if (progress != null) {
      final local = ((progress! * 1.6) - index * 0.09).clamp(0.0, 1.0);
      final e = SukoonCalmMotion.calmOut.transform(local);
      return Opacity(
        opacity: e,
        child: Transform.translate(
          offset: Offset(0, 14 * (1 - e)),
          child: child,
        ),
      );
    }
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: SukoonCalmMotion.medium,
      curve: Interval(
        (index * 0.06).clamp(0, 0.5),
        (0.55 + index * 0.06).clamp(0, 1),
        curve: SukoonCalmMotion.calmOut,
      ),
      builder: (context, e, child) => Opacity(
        opacity: e,
        child: Transform.translate(
          offset: Offset(0, 14 * (1 - e)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// Micro press: gentle clay sink (scale 0.97) with calm release.
/// [pressed] freezes the mid-press frame.
class SukoonCalmPress extends StatefulWidget {
  const SukoonCalmPress({
    super.key,
    required this.child,
    this.onTap,
    this.pressed,
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool? pressed;

  @override
  State<SukoonCalmPress> createState() => _SukoonCalmPressState();
}

class _SukoonCalmPressState extends State<SukoonCalmPress> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final down = widget.pressed ?? _down;
    final reduce = MediaQuery.disableAnimationsOf(context);
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      child: AnimatedScale(
        scale: down ? 0.97 : 1,
        duration: reduce ? Duration.zero : SukoonCalmMotion.micro,
        curve: SukoonCalmMotion.calmOut,
        child: widget.child,
      ),
    );
  }
}

/// Calm toggle: droplet thumb travels with settle, track color
/// cross-fades in the same 180ms. [value] + [travel] freeze the
/// mid-travel frame.
class SukoonCalmToggle extends StatelessWidget {
  const SukoonCalmToggle({
    super.key,
    required this.value,
    required this.onChanged,
    required this.world,
    this.travel,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final SukoonHueWorld world;

  /// 0 = off position, 1 = on position (freeze mid-travel).
  final double? travel;

  @override
  Widget build(BuildContext context) {
    final t = travel ?? (value ? 1.0 : 0.0);
    final e = SukoonCalmMotion.calmOut.transform(t.clamp(0, 1));
    return Semantics(
      toggled: value,
      button: true,
      child: GestureDetector(
        onTap: () => onChanged(!value),
        child: Container(
          width: 56,
          height: 34,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: Color.lerp(world.tintDeep, world.primary, e),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Align(
            alignment: AlignmentDirectional(
              -1 + 2 * e,
              0,
            ),
            child: Container(
              width: 28 - 4 * (e * (1 - e) * 4) * 0.25,
              height: 28,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(999),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.16),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                e > 0.5 ? Icons.check : Icons.remove,
                size: 15,
                color: Color.lerp(world.muted, world.primary, e),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
