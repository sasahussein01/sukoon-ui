// Sukoon UI v71 — DESIGN INTELLIGENCE center.
//
// The point is not templates. Templates only help if you copy the
// right one; intelligence helps even when you don't. These
// primitives make bad composition hard to express:
//
//  * spacing snaps to a locked 4/8/12/16/24/32 rhythm,
//  * radii clamp into the petal range (10..28),
//  * accent colors are saturation/lightness clamped to calm,
//  * ink is auto-chosen for AA contrast on its surface,
//  * type comes from a fixed Arabic-first scale (no letter-spacing),
//  * surfaces come from one hue world (bg/surface/raised/tint),
//  * shelves, artwork tiles, docks and agent-transparency rows have
//    their hierarchy baked in — you supply data, not layout.
//
// A beginner (or a weak AI agent) who merely reads the pattern
// library (skills/sukoon-patterns/) and builds from these parts
// lands on calm, coordinated, no-slop screens by construction.
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/widgets.dart';

import '../../colors.dart';
import '../../divider.dart';
import '../../icons.dart';
import '../../ink_well.dart';
import '../../material.dart';
import '../v70/sukoon_composition_v70.dart';

TextStyle _t(double size, FontWeight w, Color c, {double h = 1.4}) =>
    TextStyle(
      fontFamily: 'SukoonArabic',
      fontSize: size,
      fontWeight: w,
      color: c,
      height: h,
      decoration: TextDecoration.none,
    );

/// Locked spacing rhythm. Every gap in Sukoon intelligence
/// components is one of these; arbitrary values snap to the grid.
abstract final class SukoonRhythmGrid {
  static const scale = <double>[4, 8, 12, 16, 24, 32, 48];
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const section = 32.0;
  static const page = 20.0;
  static const pagePadding = EdgeInsets.symmetric(horizontal: page);

  /// Snap any spacing value to the nearest rhythm step.
  static double snap(double v) {
    var best = scale.first;
    for (final s in scale) {
      if ((s - v).abs() < (best - v).abs()) best = s;
    }
    return best;
  }
}

/// Fixed Arabic-first type scale. No letter-spacing, ever; line
/// heights respect Arabic diacritics and tall glyphs.
abstract final class SukoonTypeTokens {
  static TextStyle display(Color c) => _t(32, FontWeight.w700, c, h: 1.35);
  static TextStyle title(Color c) => _t(20, FontWeight.w700, c, h: 1.4);
  static TextStyle sectionTitle(Color c) =>
      _t(17, FontWeight.w700, c, h: 1.4);
  static TextStyle body(Color c) => _t(15, FontWeight.w500, c, h: 1.65);
  static TextStyle bodyStrong(Color c) =>
      _t(15, FontWeight.w700, c, h: 1.5);
  static TextStyle caption(Color c) => _t(12.5, FontWeight.w500, c, h: 1.55);
  static TextStyle micro(Color c) => _t(11, FontWeight.w600, c, h: 1.45);

  /// The only sizes a screen may use (audit-friendly, <= 5).
  static const sizes = <double>[32, 20, 17, 15, 12.5];
}

/// Surface hierarchy derived from one hue world: background <
/// surface < raised, tint for hero/selected washes. Components pick
/// a level, never a raw color.
class SukoonSurfaces {
  SukoonSurfaces(this.world)
      : background = world.background,
        surface = world.surface,
        tint = world.tint,
        raised = world.dark
            ? Color.lerp(world.surface, const Color(0xFFFFFFFF), 0.07)!
            : world.surface,
        hairline = world.ink.withValues(alpha: world.dark ? 0.12 : 0.08);

  final SukoonHueWorld world;
  final Color background;
  final Color surface;
  final Color raised;
  final Color tint;
  final Color hairline;
}

/// The guard rails. Ugly parameters go in, calm parameters come
/// out. Every intelligence component routes its radius, spacing,
/// accent and ink through here.
abstract final class SukoonAccentGuard {
  static const minRadius = 10.0;
  static const maxRadius = 28.0;

  /// Radius clamp: nothing sharper than 10, nothing blob-ier than 28.
  static double clampRadius(double r) =>
      r.clamp(minRadius, maxRadius).toDouble();

  /// Petal corner at a clamped radius (one tight corner = signature).
  static BorderRadius petal(double r) {
    final c = clampRadius(r);
    return BorderRadius.only(
      topLeft: Radius.circular(c),
      topRight: Radius.circular(math.min(10, c)),
      bottomLeft: Radius.circular(c),
      bottomRight: Radius.circular(c),
    );
  }

  static double snapSpacing(double v) => SukoonRhythmGrid.snap(v);

  /// Calm an accent: saturation capped, lightness kept in the
  /// readable middle. Neon in, sage-grade color out.
  static Color clampAccent(Color c) {
    final hsl = HSLColor.fromColor(c);
    return hsl
        .withSaturation(hsl.saturation.clamp(0.08, 0.55))
        .withLightness(hsl.lightness.clamp(0.24, 0.62))
        .toColor();
  }

  /// Auto ink: whichever of the world's ink / white / near-black
  /// gives the best contrast on [bg]; guarantees the AA choice when
  /// one exists.
  static Color inkFor(Color bg, {SukoonHueWorld? world}) {
    final candidates = <Color>[
      if (world != null) world.ink,
      const Color(0xFF1C241B),
      const Color(0xFFFFFFFF),
      const Color(0xFFF1EEE2),
    ];
    var best = candidates.first;
    var bestRatio = 0.0;
    for (final c in candidates) {
      final r = SukoonHueWorld.contrast(c, bg);
      if (r > bestRatio) {
        bestRatio = r;
        best = c;
      }
    }
    return best;
  }

  /// True when [fg] on [bg] meets AA for normal text.
  static bool passesAA(Color fg, Color bg) =>
      SukoonHueWorld.contrast(fg, bg) >= 4.5;

  /// One-accent enforcement: given candidate accents, keep the
  /// first (clamped) and demote the rest to muted ink tones.
  static List<Color> enforceOneAccent(
      List<Color> accents, SukoonHueWorld world) {
    if (accents.isEmpty) return const [];
    return [
      clampAccent(accents.first),
      for (var i = 1; i < accents.length; i++)
        Color.lerp(world.muted, world.tint, 0.35)!,
    ];
  }
}

/// Scaffold with locked rhythm: page padding 20, section gaps 32,
/// optional floating dock. You bring sections; spacing is decided.
class SukoonRhythmScaffold extends StatelessWidget {
  const SukoonRhythmScaffold({
    super.key,
    this.world = SukoonHueWorld.sage,
    this.header,
    required this.sections,
    this.dock,
    this.sectionGap = SukoonRhythmGrid.section,
  });

  final SukoonHueWorld world;
  final Widget? header;
  final List<Widget> sections;
  final Widget? dock;

  /// Snapped to the rhythm grid — 37 becomes 32, 5 becomes 4.
  final double sectionGap;

  @override
  Widget build(BuildContext context) {
    final gap = SukoonRhythmGrid.snap(sectionGap);
    return ColoredBox(
      color: world.background,
      child: Stack(
        children: [
          ListView(
            padding: EdgeInsets.only(
              top: 56,
              bottom: dock == null ? 32 : 118,
            ),
            children: [
              if (header != null)
                Padding(
                  padding: SukoonRhythmGrid.pagePadding,
                  child: header,
                ),
              for (var i = 0; i < sections.length; i++) ...[
                SizedBox(height: i == 0 && header == null ? 0 : gap),
                sections[i],
              ],
            ],
          ),
          if (dock != null)
            Positioned(
              left: 20,
              right: 20,
              bottom: 22,
              child: dock!,
            ),
        ],
      ),
    );
  }
}

/// Opinionated primary button: accent is clamped calm, ink is
/// auto-contrast, radius is petal-clamped, height is locked.
/// There is no parameter that can make it glow or gradient.
class SukoonSmartButton extends StatelessWidget {
  const SukoonSmartButton({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.world = SukoonHueWorld.sage,
    this.accent,
    this.radius = 20,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final SukoonHueWorld world;
  final Color? accent;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final bg = SukoonAccentGuard.clampAccent(accent ?? world.primary);
    final fg = SukoonAccentGuard.inkFor(bg, world: world);
    return Material(
      color: bg,
      borderRadius: SukoonAccentGuard.petal(radius),
      child: InkWell(
        onTap: onTap,
        borderRadius: SukoonAccentGuard.petal(radius),
        child: SizedBox(
          height: 56,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20, color: fg),
                const SizedBox(width: 8),
              ],
              Text(label, style: _t(16, FontWeight.w700, fg)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Calm card: surface level + petal radius + hairline. No gradient
/// parameter, no shadow-color parameter, no border-width games.
class SukoonSmartCard extends StatelessWidget {
  const SukoonSmartCard({
    super.key,
    required this.child,
    this.world = SukoonHueWorld.sage,
    this.radius = 24,
    this.padding = 20,
    this.tinted = false,
  });

  final Widget child;
  final SukoonHueWorld world;
  final double radius;
  final double padding;
  final bool tinted;

  @override
  Widget build(BuildContext context) {
    final s = SukoonSurfaces(world);
    return Container(
      padding: EdgeInsets.all(SukoonRhythmGrid.snap(padding)),
      decoration: BoxDecoration(
        color: tinted ? s.tint : s.surface,
        borderRadius: SukoonAccentGuard.petal(radius),
        border: Border.all(color: s.hairline),
      ),
      child: child,
    );
  }
}

/// Generic section shelf for ANY app type: title + quiet see-all +
/// content. The header rhythm (title 17, see-all caption accent,
/// 12 gap to content) is locked.
class SukoonSectionShelf extends StatelessWidget {
  const SukoonSectionShelf({
    super.key,
    required this.title,
    required this.child,
    this.world = SukoonHueWorld.sage,
    this.seeAllLabel = 'عرض الكل',
    this.onSeeAll,
    this.padded = true,
  });

  final String title;
  final Widget child;
  final SukoonHueWorld world;
  final String? seeAllLabel;
  final VoidCallback? onSeeAll;

  /// False for horizontal shelves whose scroll bleeds to the edge.
  final bool padded;

  @override
  Widget build(BuildContext context) {
    final header = Row(
      children: [
        Expanded(
          child: Text(title, style: SukoonTypeTokens.sectionTitle(world.ink)),
        ),
        if (seeAllLabel != null)
          GestureDetector(
            onTap: onSeeAll,
            child: Text(
              seeAllLabel!,
              style: _t(
                12.5,
                FontWeight.w700,
                SukoonAccentGuard.clampAccent(world.primary),
              ),
            ),
          ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(padding: SukoonRhythmGrid.pagePadding, child: header),
        const SizedBox(height: SukoonRhythmGrid.md),
        if (padded)
          Padding(padding: SukoonRhythmGrid.pagePadding, child: child)
        else
          child,
      ],
    );
  }
}

/// Music-shelf naming of the same locked section.
typedef SukoonShelfSection = SukoonSectionShelf;

/// One artwork's data. [seed] picks a calm hue + motif — never a
/// random neon, never a stock gradient.
class SukoonArtworkData {
  const SukoonArtworkData({
    required this.title,
    required this.artist,
    this.seed = 0,
  });

  final String title;
  final String artist;
  final int seed;
}

/// Calm solid artwork hues (muted, matte, one family per tile).
const _artworkHues = <Color>[
  Color(0xFF7A8B6F), // sage
  Color(0xFFC4A35A), // sand gold
  Color(0xFFB07A5B), // clay
  Color(0xFF5F7263), // deep sage
  Color(0xFFA08B6D), // taupe
  Color(0xFF6D7F8B), // slate
  Color(0xFF8B6D7A), // plum taupe
  Color(0xFF4F6B4C), // forest
];

/// Artwork tile: generated calm artwork (solid hue + painted
/// petal/seed motif), title + artist under it, play overlay.
/// Size clamps to 120..180 so shelves stay coordinated.
class SukoonArtworkTile extends StatelessWidget {
  const SukoonArtworkTile({
    super.key,
    required this.data,
    this.world = SukoonHueWorld.sage,
    this.size = 148,
    this.playing = false,
    this.onTap,
  });

  final SukoonArtworkData data;
  final SukoonHueWorld world;
  final double size;
  final bool playing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = size.clamp(120.0, 180.0).toDouble();
    final hue = _artworkHues[data.seed.abs() % _artworkHues.length];
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: s,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: SukoonAccentGuard.petal(20),
              child: SizedBox(
                width: s,
                height: s,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _ArtworkPainter(hue, data.seed),
                      ),
                    ),
                    PositionedDirectional(
                      end: 10,
                      bottom: 10,
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: world.dark
                              ? const Color(0xFFF1EEE2)
                              : const Color(0xFF1C241B),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          playing ? Icons.pause : Icons.play_arrow,
                          size: 20,
                          color: world.dark
                              ? const Color(0xFF1C241B)
                              : const Color(0xFFF1EEE2),
                        ),
                      ),
                    ),
                    if (playing)
                      PositionedDirectional(
                        start: 12,
                        top: 12,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: world.seed,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              data.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _t(14.5, FontWeight.w700, world.ink),
            ),
            const SizedBox(height: 2),
            Text(
              data.artist,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SukoonTypeTokens.caption(world.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArtworkPainter extends CustomPainter {
  _ArtworkPainter(this.hue, this.seed);
  final Color hue;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = hue);
    final light = Color.lerp(hue, const Color(0xFFF7F5EE), 0.35)!;
    final deep = Color.lerp(hue, const Color(0xFF14200F), 0.30)!;
    final variant = seed.abs() % 3;
    if (variant == 0) {
      // Petal bloom: rotated ellipses around a gold seed.
      final c = Offset(size.width * 0.5, size.height * 0.46);
      for (var i = 0; i < 6; i++) {
        canvas.save();
        canvas.translate(c.dx, c.dy);
        canvas.rotate(i * math.pi / 3);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(0, -size.height * 0.20),
            width: size.width * 0.30,
            height: size.height * 0.44,
          ),
          Paint()..color = light.withValues(alpha: 0.75),
        );
        canvas.restore();
      }
      canvas.drawCircle(
          c, size.width * 0.055, Paint()..color = const Color(0xFFC9A227));
    } else if (variant == 1) {
      // Horizon arcs: quiet concentric quarter arcs from a corner.
      for (var i = 1; i <= 4; i++) {
        canvas.drawCircle(
          Offset(size.width, size.height),
          size.width * 0.24 * i,
          Paint()
            ..color = (i.isOdd ? light : deep).withValues(alpha: 0.55)
            ..style = PaintingStyle.stroke
            ..strokeWidth = size.width * 0.09,
        );
      }
      canvas.drawCircle(Offset(size.width * 0.30, size.height * 0.30),
          size.width * 0.06, Paint()..color = const Color(0xFFC9A227));
    } else {
      // Seed rows: dotted ledger of seeds, one gold.
      for (var r = 0; r < 4; r++) {
        for (var col = 0; col < 4; col++) {
          final gold = r == 1 && col == 2;
          canvas.drawCircle(
            Offset(size.width * (0.22 + col * 0.19),
                size.height * (0.22 + r * 0.19)),
            size.width * (gold ? 0.055 : 0.038),
            Paint()
              ..color = gold
                  ? const Color(0xFFC9A227)
                  : light.withValues(alpha: 0.8),
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_ArtworkPainter old) =>
      old.hue != hue || old.seed != seed;
}

/// Horizontal mix shelf: locked tile size, 16 gap, edge bleed with
/// page-padding inset at both ends.
class SukoonMixShelf extends StatelessWidget {
  const SukoonMixShelf({
    super.key,
    required this.title,
    required this.items,
    this.world = SukoonHueWorld.sage,
    this.seeAllLabel = 'عرض الكل',
    this.onSeeAll,
    this.playingIndex,
    this.tileSize = 148,
  });

  final String title;
  final List<SukoonArtworkData> items;
  final SukoonHueWorld world;
  final String? seeAllLabel;
  final VoidCallback? onSeeAll;
  final int? playingIndex;
  final double tileSize;

  @override
  Widget build(BuildContext context) {
    return SukoonSectionShelf(
      title: title,
      world: world,
      seeAllLabel: seeAllLabel,
      onSeeAll: onSeeAll,
      padded: false,
      child: SizedBox(
        height: tileSize.clamp(120.0, 180.0) + 56,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: SukoonRhythmGrid.pagePadding,
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(width: 16),
          itemBuilder: (_, i) => SukoonArtworkTile(
            data: items[i],
            world: world,
            size: tileSize,
            playing: i == playingIndex,
          ),
        ),
      ),
    );
  }
}

/// Greeting header: avatar seed + greeting/name + one quiet action,
/// then a search pill. Hierarchy locked; no stat cards can sneak in.
class SukoonGreetingHeader extends StatelessWidget {
  const SukoonGreetingHeader({
    super.key,
    required this.greeting,
    required this.name,
    this.world = SukoonHueWorld.sage,
    this.searchHint,
    this.onSearchTap,
    this.actionIcon = Icons.notifications_none_outlined,
    this.onAction,
  });

  final String greeting;
  final String name;
  final SukoonHueWorld world;
  final String? searchHint;
  final VoidCallback? onSearchTap;
  final IconData actionIcon;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final s = SukoonSurfaces(world);
    final accent = SukoonAccentGuard.clampAccent(world.primary);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: accent,
                borderRadius: SukoonAccentGuard.petal(16),
              ),
              alignment: Alignment.center,
              child: Text(
                name.characters.first,
                style: _t(20, FontWeight.w700,
                    SukoonAccentGuard.inkFor(accent, world: world)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(greeting, style: SukoonTypeTokens.caption(world.muted)),
                  Text(name, style: SukoonTypeTokens.sectionTitle(world.ink)),
                ],
              ),
            ),
            GestureDetector(
              onTap: onAction,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: s.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: s.hairline),
                ),
                child: Icon(actionIcon, size: 21, color: world.ink),
              ),
            ),
          ],
        ),
        if (searchHint != null) ...[
          const SizedBox(height: 20),
          GestureDetector(
            onTap: onSearchTap,
            child: Container(
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                color: s.surface,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: s.hairline),
              ),
              child: Row(
                children: [
                  Icon(Icons.search, size: 20, color: world.muted),
                  const SizedBox(width: 10),
                  Text(searchHint!, style: SukoonTypeTokens.body(world.muted)),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class SukoonFloatingDockItem {
  const SukoonFloatingDockItem({required this.icon, required this.label});
  final IconData icon;
  final String label;
}

/// Floating dock: functional glass (blur over real content),
/// icon+label, selected = tint pill + gold seed dot. The only
/// glass allowed on a shelf screen.
class SukoonFloatingDock extends StatelessWidget {
  const SukoonFloatingDock({
    super.key,
    required this.items,
    this.selectedIndex = 0,
    this.onTap,
    this.world = SukoonHueWorld.sage,
  });

  final List<SukoonFloatingDockItem> items;
  final int selectedIndex;
  final ValueChanged<int>? onTap;
  final SukoonHueWorld world;

  @override
  Widget build(BuildContext context) {
    final sel = items.isEmpty
        ? 0
        : selectedIndex.clamp(0, items.length - 1).toInt();
    final s = SukoonSurfaces(world);
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          height: 68,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: s.surface.withValues(alpha: world.dark ? 0.82 : 0.88),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: s.hairline),
          ),
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: GestureDetector(
                    onTap: () => onTap?.call(i),
                    child: Container(
                      decoration: BoxDecoration(
                        color: i == sel ? s.tint : null,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            items[i].icon,
                            size: 22,
                            color: i == sel
                                ? SukoonAccentGuard.clampAccent(
                                    world.primary)
                                : world.muted,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            items[i].label,
                            style: _t(
                              11,
                              i == sel ? FontWeight.w700 : FontWeight.w500,
                              i == sel ? world.ink : world.muted,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              color: i == sel
                                  ? world.seed
                                  : Colors.transparent,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------
// Agent transparency — sage, calm, honest. What the agent thought,
// which tools ran, what changed. No neon green terminal cosplay.
// ---------------------------------------------------------------------

enum SukoonToolRunStatus { done, running, queued, failed }

class SukoonToolStep {
  const SukoonToolStep({
    required this.icon,
    required this.name,
    this.status = SukoonToolRunStatus.done,
    this.added = 0,
    this.removed = 0,
    this.files = const [],
    this.detail,
  });

  final IconData icon;
  final String name;
  final SukoonToolRunStatus status;
  final int added;
  final int removed;
  final List<String> files;
  final String? detail;
}

/// Collapsible thought summary: sage tint wash, duration, chevron.
/// Collapsed by default in spirit — transparency without noise.
class SukoonThoughtSummary extends StatefulWidget {
  const SukoonThoughtSummary({
    super.key,
    required this.summary,
    this.title = 'ملخص التفكير',
    this.durationLabel,
    this.world = SukoonHueWorld.sage,
    this.initiallyExpanded = true,
  });

  final String summary;
  final String title;
  final String? durationLabel;
  final SukoonHueWorld world;
  final bool initiallyExpanded;

  @override
  State<SukoonThoughtSummary> createState() => _ThoughtState();
}

class _ThoughtState extends State<SukoonThoughtSummary> {
  late bool _open = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final w = widget.world;
    final s = SukoonSurfaces(w);
    final accent = SukoonAccentGuard.clampAccent(w.primary);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color.lerp(s.tint, s.surface, w.dark ? 0.25 : 0.45),
        borderRadius: SukoonAccentGuard.petal(20),
        border: Border.all(color: s.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => setState(() => _open = !_open),
            child: Row(
              children: [
                Icon(Icons.psychology_outlined, size: 20, color: accent),
                const SizedBox(width: 8),
                Text(widget.title, style: SukoonTypeTokens.bodyStrong(w.ink)),
                if (widget.durationLabel != null) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: s.surface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(widget.durationLabel!,
                        style: SukoonTypeTokens.micro(w.muted)),
                  ),
                ],
                const Spacer(),
                Icon(
                  _open
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  size: 20,
                  color: w.muted,
                ),
              ],
            ),
          ),
          if (_open) ...[
            const SizedBox(height: 10),
            Text(widget.summary, style: SukoonTypeTokens.body(w.ink)),
          ],
        ],
      ),
    );
  }
}

/// Tool tree: one row per tool — icon, name, status, muted diff
/// bars (+added sage / -removed soft red), file chips with ext.
class SukoonToolTree extends StatelessWidget {
  const SukoonToolTree({
    super.key,
    required this.steps,
    this.world = SukoonHueWorld.sage,
  });

  final List<SukoonToolStep> steps;
  final SukoonHueWorld world;

  @override
  Widget build(BuildContext context) {
    final s = SukoonSurfaces(world);
    final maxDiff = steps.fold<int>(
        1, (m, e) => math.max(m, e.added + e.removed));
    return Container(
      decoration: BoxDecoration(
        color: s.surface,
        borderRadius: SukoonAccentGuard.petal(24),
        border: Border.all(color: s.hairline),
      ),
      child: Column(
        children: [
          for (var i = 0; i < steps.length; i++) ...[
            if (i > 0)
              Divider(height: 1, indent: 56, color: s.hairline),
            _row(steps[i], maxDiff, s),
          ],
        ],
      ),
    );
  }

  Widget _row(SukoonToolStep step, int maxDiff, SukoonSurfaces s) {
    final accent = SukoonAccentGuard.clampAccent(world.primary);
    final (statusIcon, statusColor) = switch (step.status) {
      SukoonToolRunStatus.done => (Icons.check_circle, accent),
      SukoonToolRunStatus.running => (Icons.hourglass_top, world.seed),
      SukoonToolRunStatus.queued => (Icons.schedule, world.muted),
      SukoonToolRunStatus.failed => (
          Icons.error_outline,
          const Color(0xFFB0564A)
        ),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: s.tint,
                  borderRadius: SukoonAccentGuard.petal(12),
                ),
                child: Icon(step.icon, size: 19, color: accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(step.name, style: SukoonTypeTokens.bodyStrong(world.ink)),
                    if (step.detail != null)
                      Text(step.detail!,
                          style: SukoonTypeTokens.caption(world.muted)),
                  ],
                ),
              ),
              Icon(statusIcon, size: 19, color: statusColor),
            ],
          ),
          if (step.added > 0 || step.removed > 0) ...[
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 48),
              child: Row(
                children: [
                  Text('+${step.added}',
                      style: _t(12, FontWeight.w700,
                          const Color(0xFF4F6B4C))),
                  const SizedBox(width: 6),
                  _diffBar(step.added / maxDiff, const Color(0xFF7A9B76)),
                  const SizedBox(width: 12),
                  Text('−${step.removed}',
                      style: _t(12, FontWeight.w700,
                          const Color(0xFFB0564A))),
                  const SizedBox(width: 6),
                  _diffBar(step.removed / maxDiff, const Color(0xFFC98A7E)),
                ],
              ),
            ),
          ],
          if (step.files.isNotEmpty) ...[
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 48),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [for (final f in step.files) _fileChip(f, s)],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _diffBar(double fraction, Color color) {
    final w = 12 + 52 * fraction.clamp(0.0, 1.0);
    return Container(
      width: w,
      height: 7,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  Widget _fileChip(String file, SukoonSurfaces s) {
    final ext = file.contains('.') ? file.split('.').last : '';
    final dot = switch (ext) {
      'dart' => const Color(0xFF5F7F8B),
      'md' => const Color(0xFF8B7A5F),
      'py' => const Color(0xFF7A8B6F),
      'json' => const Color(0xFFC4A35A),
      _ => world.muted,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Color.lerp(s.tint, s.surface, 0.55),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: s.hairline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(file, style: _t(12, FontWeight.w600, world.ink)),
        ],
      ),
    );
  }
}

/// Agent composer: one calm pill + one sage send. No toolbar soup.
class SukoonAgentComposer extends StatelessWidget {
  const SukoonAgentComposer({
    super.key,
    this.hint = 'اطلب تعديلًا أو اسأل عن الكود…',
    this.world = SukoonHueWorld.sage,
    this.onSend,
  });

  final String hint;
  final SukoonHueWorld world;
  final VoidCallback? onSend;

  @override
  Widget build(BuildContext context) {
    final s = SukoonSurfaces(world);
    final accent = SukoonAccentGuard.clampAccent(world.primary);
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: s.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: s.hairline),
      ),
      child: Row(
        children: [
          const SizedBox(width: 10),
          Expanded(
            child: Text(hint, style: SukoonTypeTokens.body(world.muted)),
          ),
          GestureDetector(
            onTap: onSend,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: accent,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.arrow_upward,
                size: 20,
                color: SukoonAccentGuard.inkFor(accent, world: world),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Debug-only guard overlay: banner + audit score chip over the
/// screen. In release it renders the child untouched. [forceShow]
/// exists for tests/goldens; never ship it true.
class SukoonGuardOverlay extends StatelessWidget {
  const SukoonGuardOverlay({
    super.key,
    required this.child,
    this.score = 3,
    this.maxScore = 30,
    this.world = SukoonHueWorld.sage,
    this.forceShow = false,
  });

  final Widget child;

  /// Anti-slop audit score; gate is <= 5 of 30.
  final int score;
  final int maxScore;
  final SukoonHueWorld world;
  final bool forceShow;

  bool get _visible => kDebugMode || forceShow;
  bool get _passing => score <= 5;

  @override
  Widget build(BuildContext context) {
    if (!_visible) return child;
    final accent = SukoonAccentGuard.clampAccent(world.primary);
    return Stack(
      children: [
        child,
        PositionedDirectional(
          top: 14,
          start: 16,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: const Color(0xFF1C241B).withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _passing ? Icons.verified_outlined : Icons.warning_amber,
                  size: 16,
                  color: _passing ? accent : const Color(0xFFC98A7E),
                ),
                const SizedBox(width: 7),
                Text(
                  'حارس السلوب · $score/$maxScore',
                  style: _t(12, FontWeight.w700, const Color(0xFFF1EEE2)),
                ),
                const SizedBox(width: 7),
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: world.seed,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
