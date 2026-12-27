// Sukoon UI v72 — EDGE-TO-EDGE SYSTEM BARS.
//
// The ugly solid phone bars (status bar with battery/wifi, bottom
// back/home bar) are what break an otherwise calm design. Sukoon
// removes them visually: content flows behind fully transparent
// system bars, icon brightness follows the surface luminance
// automatically, the island merges into the status area, and the
// dock floats above the navigation inset. A soft fade scrim is
// painted only where scrolling content would collide with the
// system icons — never a solid bar.
//
// A beginner who uses SukoonApp / SukoonEdgeScaffold gets all of
// this by default; nothing to configure, nothing to get wrong.
import 'dart:ui' show ImageFilter;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../colors.dart';
import '../../icons.dart';
import '../../material.dart';
import '../v70/sukoon_composition_v70.dart';

/// Screenshot-only switch for simulated system bars.
///
/// NEVER draw fake status/navigation bars inside a running app:
/// the phone already shows the real ones, so a drawn copy appears
/// TWICE (user-reported bug, v72 -> fixed v72.1/v73). Simulated
/// bars exist only so golden screenshots can show the edge-to-edge
/// effect. They render only when a test/screenshot build passes
/// `--dart-define=SUKOON_SIMULATE_SYSTEM_BARS=true`; in every real
/// app build this is false and [SukoonSimulatedSystemBars] is a
/// pass-through (the real island still renders).
const bool sukoonSimulateSystemBarsForScreenshots =
    bool.fromEnvironment('SUKOON_SIMULATE_SYSTEM_BARS');

/// How the phone's bottom navigation presents itself.
enum SukoonNavMode {
  /// Gesture pill (modern Android / iPhone home indicator).
  gesture,

  /// Classic three buttons: back / home / recents.
  threeButton,
}

/// Transparent system bars with luminance-driven icon brightness.
abstract final class SukoonSystemBars {
  /// Icon brightness that stays readable on [surface]:
  /// dark icons on light surfaces, light icons on dark ones.
  static Brightness iconBrightnessFor(Color surface) =>
      surface.computeLuminance() > 0.42 ? Brightness.dark : Brightness.light;

  /// The overlay style: both bars fully transparent, icons chosen
  /// from the surface behind them. [topSurface] is the color behind
  /// the status bar, [bottomSurface] behind the navigation bar
  /// (defaults to [topSurface]).
  static SystemUiOverlayStyle styleFor(
    Color topSurface, {
    Color? bottomSurface,
  }) {
    final top = iconBrightnessFor(topSurface);
    final bottom = iconBrightnessFor(bottomSurface ?? topSurface);
    return SystemUiOverlayStyle(
      statusBarColor: const Color(0x00000000),
      statusBarIconBrightness: top,
      statusBarBrightness:
          top == Brightness.dark ? Brightness.light : Brightness.dark,
      systemNavigationBarColor: const Color(0x00000000),
      systemNavigationBarDividerColor: const Color(0x00000000),
      systemNavigationBarIconBrightness: bottom,
      systemStatusBarContrastEnforced: false,
      systemNavigationBarContrastEnforced: false,
    );
  }

  /// Turn on true edge-to-edge (content behind both bars) and apply
  /// the transparent style for [surface]. Call once at startup —
  /// SukoonApp already does.
  static Future<void> apply(Color surface, {Color? bottomSurface}) async {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setSystemUIOverlayStyle(
      styleFor(surface, bottomSurface: bottomSurface),
    );
  }
}

/// Safe-inset tokens so content never hides under system icons
/// while still flowing behind the transparent bars.
class SukoonInsets {
  const SukoonInsets({
    required this.top,
    required this.bottom,
    required this.navMode,
  });

  /// Status-bar height to clear for interactive content.
  final double top;

  /// Navigation-bar / gesture area height.
  final double bottom;

  final SukoonNavMode navMode;

  /// Where a floating dock sits: above the nav inset, never on it.
  double get dockBottom => bottom + 12;

  /// Bottom padding for scrollable content so the last row can
  /// scroll clear of the dock and the nav area.
  double get scrollBottomPadding => bottom + 104;

  /// Top padding for the first content row under the status area.
  double get contentTop => top + 8;

  static SukoonInsets of(BuildContext context) {
    final mq = MediaQuery.of(context);
    final bottom = mq.viewPadding.bottom;
    return SukoonInsets(
      top: mq.viewPadding.top,
      bottom: bottom,
      // A tall bottom inset means classic three-button navigation;
      // a short one is the gesture pill.
      navMode: bottom > 40 ? SukoonNavMode.threeButton : SukoonNavMode.gesture,
    );
  }
}

/// Wraps a screen: transparent bars, auto icon brightness, optional
/// fade scrims where scrolling content meets the system icons.
class SukoonEdgeToEdge extends StatelessWidget {
  const SukoonEdgeToEdge({
    super.key,
    required this.child,
    required this.surface,
    this.bottomSurface,
    this.topScrim = true,
    this.bottomScrim = false,
  });

  final Widget child;

  /// Color behind the status bar (drives icon brightness + scrim).
  final Color surface;
  final Color? bottomSurface;
  final bool topScrim;
  final bool bottomScrim;

  @override
  Widget build(BuildContext context) {
    final insets = SukoonInsets.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SukoonSystemBars.styleFor(surface, bottomSurface: bottomSurface),
      child: Stack(
        children: [
          Positioned.fill(child: child),
          if (topScrim)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: insets.top + 28,
              child: IgnorePointer(child: _FadeScrim(color: surface)),
            ),
          if (bottomScrim)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              height: insets.bottom + 36,
              child: IgnorePointer(
                child: _FadeScrim(
                  color: bottomSurface ?? surface,
                  fromBottom: true,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Functional fade so scrolling text dissolves before it reaches
/// the system icons. This is a scrim, not decoration: solid color
/// at the bar, transparent toward content.
class _FadeScrim extends StatelessWidget {
  const _FadeScrim({required this.color, this.fromBottom = false});
  final Color color;
  final bool fromBottom;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: fromBottom ? Alignment.bottomCenter : Alignment.topCenter,
          end: fromBottom ? Alignment.topCenter : Alignment.bottomCenter,
          colors: [
            color.withValues(alpha: 0.92),
            color.withValues(alpha: 0.55),
            color.withValues(alpha: 0),
          ],
          stops: const [0, 0.55, 1],
        ),
      ),
    );
  }
}

/// One dock destination.
class SukoonEdgeDockItem {
  const SukoonEdgeDockItem({required this.icon, required this.label});
  final IconData icon;
  final String label;
}

/// Floating dock that hovers above the navigation inset with a
/// calm morphing selection pill. Functional glass over real
/// content — the only glass Sukoon allows.
class SukoonEdgeDock extends StatelessWidget {
  const SukoonEdgeDock({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    required this.world,
    this.morphProgress,
    this.previousIndex,
    this.bottomInsetOverride,
  });

  final List<SukoonEdgeDockItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final SukoonHueWorld world;

  /// Freeze the selection morph mid-flight (0..1) for screenshots.
  final double? morphProgress;

  /// Previously selected index shrinking during a frozen morph.
  final int? previousIndex;

  /// Simulated nav inset for demos/goldens (real devices report it).
  final double? bottomInsetOverride;

  @override
  Widget build(BuildContext context) {
    final insets = SukoonInsets.of(context);
    final dark = world.dark;
    return Padding(
      padding: EdgeInsets.only(
        bottom: (bottomInsetOverride ?? insets.bottom) + 12),
      child: Center(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: (dark ? const Color(0xFF101410) : Colors.white)
                    .withValues(alpha: dark ? 0.72 : 0.78),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: (dark ? Colors.white : Colors.black)
                      .withValues(alpha: 0.08),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: dark ? 0.45 : 0.14),
                    blurRadius: 14,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < items.length; i++)
                    _DockCell(
                      item: items[i],
                      selected: i == selectedIndex,
                      world: world,
                      morphProgress: morphProgress == null
                          ? null
                          : i == selectedIndex
                              ? morphProgress
                              : i == previousIndex
                                  ? 1 - morphProgress!
                                  : 0,
                      onTap: () => onSelected(i),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DockCell extends StatelessWidget {
  const _DockCell({
    required this.item,
    required this.selected,
    required this.world,
    required this.onTap,
    this.morphProgress,
  });

  final SukoonEdgeDockItem item;
  final bool selected;
  final SukoonHueWorld world;
  final VoidCallback onTap;
  final double? morphProgress;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    final t = morphProgress ?? (selected ? 1.0 : 0.0);
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: reduce || morphProgress != null
              ? Duration.zero
              : const Duration(milliseconds: 240),
          curve: const Cubic(0.22, 1, 0.36, 1),
          padding: EdgeInsets.symmetric(
            horizontal: 14 + 6 * t,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: Color.lerp(
              const Color(0x00000000),
              world.primary,
              t,
            ),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                item.icon,
                size: 21,
                color: Color.lerp(world.muted, world.onPrimary, t),
              ),
              if (t > 0.05) ...[
                SizedBox(width: 7 * t),
                Opacity(
                  opacity: t.clamp(0, 1),
                  child: Text(
                    item.label,
                    style: TextStyle(
                      fontFamily: 'SukoonArabic',
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: world.onPrimary,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Edge-to-edge scaffold: body scrolls behind transparent bars,
/// island merges with the status area, dock floats above the nav
/// inset. This is the default shape of a Sukoon screen.
class SukoonEdgeScaffold extends StatelessWidget {
  const SukoonEdgeScaffold({
    super.key,
    required this.world,
    required this.body,
    this.dock,
    this.islandLabel,
    this.bottomScrim = true,
  });

  final SukoonHueWorld world;
  final Widget body;
  final Widget? dock;

  /// When set, a black island pill sits inside the status area,
  /// merging with it instead of fighting it.
  final String? islandLabel;
  final bool bottomScrim;

  @override
  Widget build(BuildContext context) {
    final insets = SukoonInsets.of(context);
    return SukoonEdgeToEdge(
      surface: world.background,
      bottomScrim: bottomScrim,
      child: Material(
        color: world.background,
        child: Stack(
          children: [
            Positioned.fill(child: body),
            if (islandLabel != null)
              Positioned(
                top: (insets.top > 0 ? insets.top : 47) - 38,
                left: 0,
                right: 0,
                child: Center(child: SukoonStatusIsland(label: islandLabel!)),
              ),
            if (dock != null)
              Positioned(left: 0, right: 0, bottom: 0, child: dock!),
          ],
        ),
      ),
    );
  }
}

/// Black island pill designed to live inside the status area,
/// between the clock and the battery — one merged shape.
class SukoonStatusIsland extends StatelessWidget {
  const SukoonStatusIsland({
    super.key,
    required this.label,
    this.expanded = false,
    this.morphProgress,
  });

  final String label;
  final bool expanded;

  /// Freeze the expand morph mid-flight (0..1) for screenshots.
  final double? morphProgress;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    final t = morphProgress ?? (expanded ? 1.0 : 0.0);
    return AnimatedContainer(
      duration: reduce || morphProgress != null
          ? Duration.zero
          : const Duration(milliseconds: 320),
      curve: const Cubic(0.22, 1, 0.36, 1),
      width: 134 + 134 * t,
      height: 34 + 44 * t,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF0B0D0B),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: const BoxDecoration(
              color: Color(0xFFC9A227),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              maxLines: t > 0.6 ? 2 : 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'SukoonArabic',
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Simulated phone system bars for GOLDEN SCREENSHOTS ONLY.
///
/// STOP — Never enable this in a running app: the phone draws the real
/// status/navigation bars itself, so a simulated copy duplicates
/// them on screen. [enabled] defaults to
/// [sukoonSimulateSystemBarsForScreenshots] (false in real builds);
/// screenshot tests opt in with
/// `--dart-define=SUKOON_SIMULATE_SYSTEM_BARS=true`. The one
/// legitimate in-app use is a clearly framed miniature phone
/// illustration inside content (before/after comparison), never
/// at the screen edges. [solid] renders the old ugly opaque bars
/// for that comparison. When disabled, only [child] and the real
/// island (if [islandLabel] is set) render.
class SukoonSimulatedSystemBars extends StatelessWidget {
  const SukoonSimulatedSystemBars({
    super.key,
    required this.child,
    this.enabled = sukoonSimulateSystemBarsForScreenshots,
    this.dark = false,
    this.navMode = SukoonNavMode.gesture,
    this.solid = false,
    this.time = '9:41',
    this.battery = 82,
    this.islandLabel,
  });

  final Widget child;

  /// Draw the fake bars. Screenshot builds only; see class docs.
  final bool enabled;

  /// True when the content behind the bars is dark (white icons).
  final bool dark;
  final SukoonNavMode navMode;

  /// Old-style opaque bars (before picture).
  final bool solid;
  final String time;
  final int battery;
  final String? islandLabel;

  @override
  Widget build(BuildContext context) {
    if (!enabled) {
      // Real app: the phone owns the bars. Render content plus the
      // real island only — no fake clock/battery/nav, ever.
      if (islandLabel == null) return child;
      return Stack(
        children: [
          Positioned.fill(child: child),
          Positioned(
            top: 8,
            left: 0,
            right: 0,
            child: Center(child: SukoonStatusIsland(label: islandLabel!)),
          ),
        ],
      );
    }
    final ink = solid
        ? Colors.white
        : (dark ? Colors.white : const Color(0xFF1C241B));
    return Stack(
      children: [
        Positioned.fill(child: child),
        // Status bar
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 47,
          child: ColoredBox(
            color: solid ? const Color(0xFF111111) : const Color(0x00000000),
            child: LayoutBuilder(
              builder: (context, constraints) => Padding(
              padding: EdgeInsets.fromLTRB(
                  constraints.maxWidth < 300 ? 14 : 26, 14,
                  constraints.maxWidth < 300 ? 12 : 22, 0),
              child: Row(
                children: [
                  Text(
                    time,
                    style: TextStyle(
                      fontFamily: 'SukoonSans',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                  const Spacer(),
                  if (islandLabel != null)
                    SukoonStatusIsland(label: islandLabel!),
                  const Spacer(),
                  if (constraints.maxWidth >= 300) ...[
                    Icon(Icons.signal_cellular_alt, size: 16, color: ink),
                    const SizedBox(width: 6),
                  ],
                  Icon(Icons.wifi, size: 16, color: ink),
                  const SizedBox(width: 7),
                  _Battery(level: battery, color: ink),
                ],
              ),
              ),
            ),
          ),
        ),
        // Navigation bar
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          height: navMode == SukoonNavMode.gesture ? 34 : 48,
          child: ColoredBox(
            color: solid ? const Color(0xFF111111) : const Color(0x00000000),
            child: Center(
              child: navMode == SukoonNavMode.gesture
                  ? Container(
                      width: 134,
                      height: 5,
                      margin: const EdgeInsets.only(top: 12),
                      decoration: BoxDecoration(
                        color: ink.withValues(alpha: solid ? 0.9 : 0.55),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Icon(Icons.change_history, size: 20, color: ink),
                        Icon(Icons.circle_outlined, size: 19, color: ink),
                        Icon(Icons.crop_square, size: 18, color: ink),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Battery extends StatelessWidget {
  const _Battery({required this.level, required this.color});
  final int level;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$level',
          style: TextStyle(
            fontFamily: 'SukoonSans',
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        const SizedBox(width: 4),
        Container(
          width: 25,
          height: 12,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            border: Border.all(color: color.withValues(alpha: 0.55)),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: FractionallySizedBox(
              widthFactor: level / 100,
              child: ColoredBox(color: color),
            ),
          ),
        ),
      ],
    );
  }
}
