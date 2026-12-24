// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// جزيرة الشعارات — إشعارات جزيرة/نوتش بأيقونات وشعارات مخصصة: شعار
// علامة (Gmail/GitHub/…) من حزمة سكون، أو صورة/أفاتار، أو أي ويدجت
// قيادي — بحافة لامعة وتوهّج بلون العلامة ومورف نابض.
// Sukoon Logo Island (v9): island/notch notifications with custom
// icons and logos — a brand glyph from the Sukoon brand pack, an
// avatar/image, or any leading widget — with a specular edge, a
// brand-tinted glow and a spring compact ↔ expanded morph. Sibling of
// [SukoonIslandPro] (agent states); this one is for app notifications.

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../color_scheme.dart';
import '../../colors.dart';
import '../../icons.dart';
import '../../theme.dart';
import '../foundation/sukoon_brand_icons.dart';
import '../sukoon_shapes.dart';
import '../sukoon_tokens.dart';

const Color _stone = Color(0xF20C1712);
const Color _mint = Color(0xFF7FD1B9);
const Color _gold = Color(0xFFE4B96E);

TextStyle _islandText({
  double size = 14,
  FontWeight weight = FontWeight.w600,
  Color color = Colors.white,
  double height = 1.3,
}) {
  return TextStyle(
    color: color,
    fontSize: size,
    fontWeight: weight,
    height: height,
    fontFamily: SukoonType.arabicFamily,
    fontFamilyFallback: const <String>[SukoonType.latinFamily],
    decoration: TextDecoration.none,
  );
}

// ---------------------------------------------------------------------------
// Config + actions
// ---------------------------------------------------------------------------

/// إجراء في جزيرة الشعار (زر موسّع، أو أيقونة مضغوطة للأول).
class SukoonLogoIslandAction {
  const SukoonLogoIslandAction({
    required this.label,
    required this.onTap,
    this.icon,
    this.primary = false,
  });

  final String label;
  final IconData? icon;
  final VoidCallback onTap;

  /// Filled with the accent color; others are quiet glass.
  final bool primary;
}

/// إعداد إشعار جزيرة بشعار — القيادي: [leading] مخصص، أو [brand]،
/// أو أفاتار ([avatarImage]/[avatarInitials])، وإلا شعار بذرة سكون.
class SukoonLogoIslandConfig {
  const SukoonLogoIslandConfig({
    required this.title,
    this.subtitle,
    this.detail,
    this.brand,
    this.leading,
    this.avatarImage,
    this.avatarInitials,
    this.actions = const <SukoonLogoIslandAction>[],
    this.progress,
    this.accentColor,
    this.autoDismiss,
  });

  final String title;
  final String? subtitle;

  /// Longer body shown only when expanded.
  final String? detail;

  /// Brand shortcut: renders [SukoonBrandIcon] in a petal tile and
  /// tints the island glow with the brand color.
  final SukoonBrand? brand;

  /// Fully custom leading widget (wins over [brand] and avatar).
  final Widget? leading;

  /// Avatar image leading.
  final ImageProvider? avatarImage;

  /// Avatar initials leading (e.g. «أح»).
  final String? avatarInitials;

  final List<SukoonLogoIslandAction> actions;

  /// 0.0–1.0: ring around the logo when compact, bar when expanded.
  final double? progress;

  /// Glow / primary-action accent. Defaults to the brand color,
  /// else Sukoon mint.
  final Color? accentColor;

  /// Auto-dismiss after this duration (controller/overlay mode).
  final Duration? autoDismiss;

  /// Resolved accent color.
  Color get accent => accentColor ?? brand?.color ?? _mint;
}

/// شعار بذرة سكون: بلاطة بتلة حجرية بنقطة ذهبية وشرارة — القيادي
/// الافتراضي، وشعار الوكيل في الإعدادات الجاهزة.
class SukoonSeedLogo extends StatelessWidget {
  const SukoonSeedLogo({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: ShapeDecoration(
        gradient: const LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: <Color>[Color(0xFF1E4A3C), Color(0xFF0C1712)],
        ),
        shape: SukoonPetalBorder(
          radius: size * 0.36,
          seedRadius: size * 0.16,
          side: BorderSide(color: _gold.withValues(alpha: 0.45)),
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Icon(Icons.auto_awesome_rounded, size: size * 0.52, color: _mint),
          PositionedDirectional(
            end: size * 0.14,
            bottom: size * 0.14,
            child: SukoonSeedDot(size: size * 0.18, color: _gold),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Controller + scope
// ---------------------------------------------------------------------------

/// متحكم جزيرة الشعارات.
///
/// ```dart
/// final logos = SukoonLogoIslandController();
/// logos.show(SukoonLogoIslandPresets.gmailNewMail(onOpen: openInbox));
/// logos.expand();
/// logos.dismiss();
/// ```
class SukoonLogoIslandController extends ChangeNotifier {
  SukoonLogoIslandConfig? _config;
  bool _visible = false;
  bool _expanded = false;
  Timer? _autoDismissTimer;

  SukoonLogoIslandConfig? get config => _config;
  bool get isVisible => _visible && _config != null;
  bool get isExpanded => _expanded;

  /// Shows [config]; auto-dismisses per [SukoonLogoIslandConfig.autoDismiss]
  /// or the [autoDismiss] override.
  void show(
    SukoonLogoIslandConfig config, {
    bool expanded = false,
    Duration? autoDismiss,
  }) {
    _config = config;
    _visible = true;
    _expanded = expanded;
    _autoDismissTimer?.cancel();
    final Duration? timeout = autoDismiss ?? config.autoDismiss;
    if (timeout != null) {
      _autoDismissTimer = Timer(timeout, dismiss);
    }
    notifyListeners();
  }

  /// Updates content in place (progress, track, …), keeping mode.
  void update(SukoonLogoIslandConfig config) {
    _config = config;
    _visible = true;
    notifyListeners();
  }

  void expand() {
    if (!isVisible || _expanded) return;
    _expanded = true;
    notifyListeners();
  }

  void collapse() {
    if (!isVisible || !_expanded) return;
    _expanded = false;
    notifyListeners();
  }

  void toggle() => _expanded ? collapse() : expand();

  void dismiss() {
    _autoDismissTimer?.cancel();
    if (!_visible) return;
    _visible = false;
    _expanded = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _autoDismissTimer?.cancel();
    super.dispose();
  }
}

/// يمرّر المتحكم عبر الشجرة ليعمل [SukoonLogoNotify.show] من أي مكان.
class SukoonLogoIslandScope
    extends InheritedNotifier<SukoonLogoIslandController> {
  const SukoonLogoIslandScope({
    super.key,
    required SukoonLogoIslandController controller,
    required super.child,
  }) : super(notifier: controller);

  static SukoonLogoIslandController? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<SukoonLogoIslandScope>()
        ?.notifier;
  }
}

// ---------------------------------------------------------------------------
// Notify bridge
// ---------------------------------------------------------------------------

/// جسر إشعارات بسطرين — بأسلوب SukoonNotify لكن بشعار:
///
/// ```dart
/// SukoonLogoNotify.show(context,
///   brand: SukoonBrand.gmail, title: 'رسالة جديدة', subtitle: 'من سارة');
/// ```
///
/// Uses the nearest [SukoonLogoIslandScope] controller when present;
/// otherwise inserts its own overlay island and removes it on dismiss.
/// Returns the controller so callers can update/dismiss.
abstract final class SukoonLogoNotify {
  static OverlayEntry? _entry;
  static SukoonLogoIslandController? _overlayController;

  static SukoonLogoIslandController show(
    BuildContext context, {
    SukoonBrand? brand,
    Widget? leading,
    ImageProvider? avatarImage,
    String? avatarInitials,
    required String title,
    String? subtitle,
    String? detail,
    List<SukoonLogoIslandAction> actions = const <SukoonLogoIslandAction>[],
    double? progress,
    bool expanded = false,
    Duration? autoDismiss = const Duration(seconds: 6),
  }) {
    final SukoonLogoIslandConfig config = SukoonLogoIslandConfig(
      title: title,
      subtitle: subtitle,
      detail: detail,
      brand: brand,
      leading: leading,
      avatarImage: avatarImage,
      avatarInitials: avatarInitials,
      actions: actions,
      progress: progress,
      autoDismiss: autoDismiss,
    );

    final SukoonLogoIslandController? scoped = SukoonLogoIslandScope.maybeOf(
      context,
    );
    if (scoped != null) {
      scoped.show(config, expanded: expanded);
      return scoped;
    }

    // Overlay fallback: own controller + entry, cleaned up on dismiss.
    _entry?.remove();
    _overlayController?.dispose();
    final SukoonLogoIslandController controller = SukoonLogoIslandController();
    _overlayController = controller;
    final OverlayState overlay = Overlay.of(context);
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (BuildContext context) {
        final double top = MediaQuery.paddingOf(context).top + SukoonSpacing.xs;
        return Positioned(
          top: top,
          left: 0,
          right: 0,
          child: Center(child: SukoonLogoIsland(controller: controller)),
        );
      },
    );
    _entry = entry;
    controller.addListener(() {
      if (!controller.isVisible && _entry == entry) {
        // Let the exit morph play, then remove.
        Future<void>.delayed(SukoonMotion.bloom, () {
          if (_entry == entry) {
            entry.remove();
            _entry = null;
          }
        });
      }
    });
    overlay.insert(entry);
    controller.show(config, expanded: expanded);
    return controller;
  }

  /// Dismisses the overlay-fallback island, if any.
  static void dismiss() => _overlayController?.dismiss();
}

// ---------------------------------------------------------------------------
// Island widget
// ---------------------------------------------------------------------------

/// جزيرة شعار: مضغوطة حبّة بالشعار والعنوان، وموسّعة بطاقة بترويسة
/// شعار وتفاصيل وإجراءات. اضغط للتوسيع، اسحب لأعلى للإخفاء.
///
/// Two modes:
/// - Overlay: `SukoonLogoIsland(controller: c, child: app)` — floats
///   over [child] at the notch.
/// - Standalone: `SukoonLogoIsland(config: preset, initiallyExpanded: true)`
///   — renders in place (galleries, previews, tests).
class SukoonLogoIsland extends StatefulWidget {
  const SukoonLogoIsland({
    super.key,
    this.controller,
    this.config,
    this.child,
    this.initiallyExpanded = false,
    this.onDismiss,
    this.topOffset,
  }) : assert(
         controller != null || config != null,
         'مرّر controller أو config',
       );

  final SukoonLogoIslandController? controller;
  final SukoonLogoIslandConfig? config;
  final Widget? child;
  final bool initiallyExpanded;
  final VoidCallback? onDismiss;
  final double? topOffset;

  @override
  State<SukoonLogoIsland> createState() => _SukoonLogoIslandState();
}

class _SukoonLogoIslandState extends State<SukoonLogoIsland> {
  bool _expanded = false;
  bool _visible = true;
  double _dragDy = 0;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
  }

  void _dismiss() {
    HapticFeedback.selectionClick();
    if (widget.controller != null) {
      widget.controller!.dismiss();
    } else {
      setState(() {
        _visible = false;
        _dragDy = 0;
      });
    }
    widget.onDismiss?.call();
  }

  void _toggle() {
    HapticFeedback.selectionClick();
    if (widget.controller != null) {
      widget.controller!.toggle();
    } else {
      setState(() => _expanded = !_expanded);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Widget island;
    if (widget.controller != null) {
      island = ListenableBuilder(
        listenable: widget.controller!,
        builder: (BuildContext context, Widget? _) {
          final SukoonLogoIslandController c = widget.controller!;
          return _surface(
            context,
            config: c.config,
            visible: c.isVisible,
            expanded: c.isExpanded,
          );
        },
      );
    } else {
      island = _surface(
        context,
        config: widget.config,
        visible: _visible,
        expanded: _expanded,
      );
    }

    if (widget.child == null) return island;
    final double top =
        MediaQuery.paddingOf(context).top +
        (widget.topOffset ?? SukoonSpacing.xs);
    return Stack(
      children: <Widget>[
        widget.child!,
        Positioned(
          top: top,
          left: 0,
          right: 0,
          child: Center(child: island),
        ),
      ],
    );
  }

  Widget _surface(
    BuildContext context, {
    required SukoonLogoIslandConfig? config,
    required bool visible,
    required bool expanded,
  }) {
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final bool hasActions = (config?.actions.isNotEmpty ?? false);
    final bool hasDetail = config?.detail != null;
    final double width = !visible
        ? 140
        : expanded
        ? math.min(356, screenWidth - SukoonSpacing.xl)
        : math.min(308, screenWidth - SukoonSpacing.xl);
    final double height = !visible
        ? 40
        : expanded
        ? 132 + (hasDetail ? 30 : 0) + (hasActions ? 58 : 0)
        : 58;
    final double radius = expanded ? 36 : 999;
    final Color accent = config?.accent ?? _mint;

    return Semantics(
      container: true,
      liveRegion: true,
      button: visible,
      label: visible && config != null
          ? 'إشعار جزيرة: ${config.title}'
                '${config.subtitle == null ? '' : ' — ${config.subtitle}'}'
          : 'جزيرة الشعارات مخفية',
      hint: visible ? (expanded ? 'اضغط للتصغير' : 'اضغط للتوسيع') : null,
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 220),
        child: Transform.translate(
          offset: Offset(0, _dragDy),
          child: AnimatedScale(
            scale: visible ? 1 : 0.7,
            duration: reduceMotion ? Duration.zero : SukoonMotion.bloom,
            curve: SukoonMotion.bloomCurve,
            child: GestureDetector(
              onTap: visible ? _toggle : null,
              onVerticalDragUpdate: visible
                  ? (DragUpdateDetails details) {
                      setState(() {
                        _dragDy = math.min(0, _dragDy + details.delta.dy);
                      });
                    }
                  : null,
              onVerticalDragEnd: visible
                  ? (DragEndDetails details) {
                      final double velocity = details.primaryVelocity ?? 0;
                      if (_dragDy < -36 || velocity < -420) {
                        _dismiss();
                      } else {
                        setState(() => _dragDy = 0);
                      }
                    }
                  : null,
              child: AnimatedContainer(
                duration: reduceMotion ? Duration.zero : SukoonMotion.settle,
                curve: SukoonMotion.bloomCurve,
                width: width,
                height: height,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(radius),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: accent.withValues(alpha: 0.28),
                      blurRadius: 30,
                      offset: const Offset(0, 10),
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.35),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(radius),
                  child: BackdropFilter(
                    filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                    child: CustomPaint(
                      painter: _LogoSpecularPainter(
                        radius: radius,
                        accent: accent,
                      ),
                      child: DecoratedBox(
                        decoration: const BoxDecoration(color: _stone),
                        child: visible && config != null
                            ? AnimatedSwitcher(
                                duration: reduceMotion
                                    ? Duration.zero
                                    : SukoonMotion.bloom,
                                switchInCurve: SukoonMotion.travelCurve,
                                switchOutCurve: Curves.easeOut,
                                child: expanded
                                    ? _ExpandedLogoContent(
                                        key: const ValueKey<String>(
                                          'logo-expanded',
                                        ),
                                        config: config,
                                        onDismiss: _dismiss,
                                      )
                                    : _CompactLogoContent(
                                        key: const ValueKey<String>(
                                          'logo-compact',
                                        ),
                                        config: config,
                                      ),
                              )
                            : const SizedBox.expand(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Specular rim tinted with the brand accent + top gloss streak.
class _LogoSpecularPainter extends CustomPainter {
  const _LogoSpecularPainter({required this.radius, required this.accent});

  final double radius;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final RRect rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(math.min(radius, size.height / 2)),
    );
    canvas.drawRRect(
      rrect.deflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..shader = ui.Gradient.linear(
          Offset(size.width / 2, 0),
          Offset(size.width / 2, size.height),
          <Color>[
            Colors.white.withValues(alpha: 0.55),
            Colors.white.withValues(alpha: 0.10),
            accent.withValues(alpha: 0.35),
          ],
          <double>[0, 0.45, 1],
        ),
    );
    canvas.save();
    canvas.clipRRect(rrect);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height * 0.5),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, size.height * 0.5),
          <Color>[Colors.white.withValues(alpha: 0.10), Colors.transparent],
        ),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LogoSpecularPainter oldDelegate) =>
      oldDelegate.radius != radius || oldDelegate.accent != accent;
}

/// Leading logo with an optional progress ring around it.
class _LogoLeading extends StatelessWidget {
  const _LogoLeading({required this.config, required this.size});

  final SukoonLogoIslandConfig config;
  final double size;

  @override
  Widget build(BuildContext context) {
    final Widget logo;
    if (config.leading != null) {
      logo = SizedBox(width: size, height: size, child: config.leading);
    } else if (config.brand != null) {
      logo = SukoonBrandIcon(
        config.brand!,
        size: size,
        variant: SukoonBrandVariant.tile,
        semanticLabel: config.brand!.label,
      );
    } else if (config.avatarImage != null) {
      logo = ClipOval(
        child: Image(
          image: config.avatarImage!,
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      );
    } else if (config.avatarInitials != null) {
      logo = Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: ShapeDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: <Color>[
              config.accent.withValues(alpha: 0.85),
              config.accent,
            ],
          ),
          shape: SukoonPetalBorder(
            radius: size * 0.36,
            seedRadius: size * 0.16,
          ),
        ),
        child: Text(
          config.avatarInitials!,
          style: _islandText(size: size * 0.36, weight: FontWeight.w700),
        ),
      );
    } else {
      logo = SukoonSeedLogo(size: size);
    }

    if (config.progress == null) return logo;
    return SizedBox(
      width: size + 8,
      height: size + 8,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          CustomPaint(
            size: Size.square(size + 8),
            painter: _ProgressRingPainter(
              progress: config.progress!.clamp(0.0, 1.0),
              color: config.accent,
            ),
          ),
          logo,
        ],
      ),
    );
  }
}

class _ProgressRingPainter extends CustomPainter {
  const _ProgressRingPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = (Offset.zero & size).deflate(2);
    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = Colors.white.withValues(alpha: 0.14),
    );
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * progress,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_ProgressRingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

class _CompactLogoContent extends StatelessWidget {
  const _CompactLogoContent({super.key, required this.config});

  final SukoonLogoIslandConfig config;

  @override
  Widget build(BuildContext context) {
    final SukoonLogoIslandAction? firstAction = config.actions.isEmpty
        ? null
        : config.actions.first;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: <Widget>[
          _LogoLeading(config: config, size: 38),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  config.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _islandText(size: 14, weight: FontWeight.w700),
                ),
                if (config.subtitle != null)
                  Text(
                    config.subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _islandText(
                      size: 12,
                      weight: FontWeight.w400,
                      color: Colors.white.withValues(alpha: 0.68),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (firstAction?.icon != null)
            Semantics(
              button: true,
              label: firstAction!.label,
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  firstAction.onTap();
                },
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: config.accent.withValues(alpha: 0.22),
                    border: Border.all(
                      color: config.accent.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Icon(firstAction.icon, size: 19, color: Colors.white),
                ),
              ),
            )
          else if (config.progress != null)
            Text(
              '${(config.progress!.clamp(0.0, 1.0) * 100).round()}٪',
              style: _islandText(size: 12.5, color: config.accent),
            )
          else
            Icon(
              Icons.expand_more_rounded,
              size: 19,
              color: Colors.white.withValues(alpha: 0.55),
            ),
        ],
      ),
    );
  }
}

class _ExpandedLogoContent extends StatelessWidget {
  const _ExpandedLogoContent({
    super.key,
    required this.config,
    required this.onDismiss,
  });

  final SukoonLogoIslandConfig config;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              _LogoLeading(config: config, size: 52),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    if (config.brand != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          SukoonSeedDot(size: 6, color: _gold),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              config.brand!.arabicLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: _islandText(
                                size: 11.5,
                                color: config.accent,
                              ),
                            ),
                          ),
                        ],
                      ),
                    Text(
                      config.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _islandText(size: 16.5, weight: FontWeight.w700),
                    ),
                    if (config.subtitle != null)
                      Text(
                        config.subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _islandText(
                          size: 12.5,
                          weight: FontWeight.w400,
                          color: Colors.white.withValues(alpha: 0.68),
                        ),
                      ),
                  ],
                ),
              ),
              Semantics(
                button: true,
                label: 'إخفاء الإشعار',
                child: GestureDetector(
                  onTap: onDismiss,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.10),
                    ),
                    child: Icon(
                      Icons.close_rounded,
                      size: 17,
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (config.detail != null) ...<Widget>[
            const SizedBox(height: 12),
            Text(
              config.detail!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: _islandText(
                size: 13,
                weight: FontWeight.w400,
                height: 1.5,
                color: Colors.white.withValues(alpha: 0.78),
              ),
            ),
          ],
          const Spacer(),
          if (config.progress != null) ...<Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(SukoonRadius.pill),
              child: Container(
                height: 6,
                color: Colors.white.withValues(alpha: 0.12),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FractionallySizedBox(
                    widthFactor: config.progress!.clamp(0.0, 1.0),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: config.accent,
                        borderRadius: BorderRadius.circular(SukoonRadius.pill),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (config.actions.isNotEmpty) const SizedBox(height: 14),
          ],
          if (config.actions.isNotEmpty)
            Row(
              children: <Widget>[
                for (int i = 0; i < config.actions.length; i++) ...<Widget>[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(child: _actionButton(config.actions[i])),
                ],
              ],
            ),
        ],
      ),
    );
  }

  Widget _actionButton(SukoonLogoIslandAction action) {
    final Color background = action.primary
        ? config.accent
        : Colors.white.withValues(alpha: 0.10);
    final Color foreground = action.primary
        ? (config.brand?.onColor ?? const Color(0xFF0C1712))
        : Colors.white;
    return Semantics(
      button: true,
      label: action.label,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          action.onTap();
        },
        child: Container(
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(SukoonRadius.pill),
            border: action.primary
                ? null
                : Border.all(color: Colors.white.withValues(alpha: 0.16)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (action.icon != null) ...<Widget>[
                Icon(action.icon, size: 18, color: foreground),
                const SizedBox(width: 7),
              ],
              Flexible(
                child: Text(
                  action.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _islandText(size: 13.5, color: foreground),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Presets
// ---------------------------------------------------------------------------

/// إعدادات جاهزة لأشهر الإشعارات — كلٌّ يعيد [SukoonLogoIslandConfig]
/// جاهزًا للإظهار أو التخصيص.
abstract final class SukoonLogoIslandPresets {
  /// رسالة Gmail جديدة.
  static SukoonLogoIslandConfig gmailNewMail({
    String sender = 'سارة أحمد',
    String subject = 'تصميم الشاشة الجديدة جاهز للمراجعة',
    VoidCallback? onOpen,
    VoidCallback? onArchive,
  }) {
    return SukoonLogoIslandConfig(
      brand: SukoonBrand.gmail,
      title: 'رسالة جديدة من $sender',
      subtitle: subject,
      detail:
          'وصلتك رسالة جديدة في بريدك. اضغط «فتح» لقراءتها الآن، '
          'أو أرشفها وابقَ في تدفقك.',
      actions: <SukoonLogoIslandAction>[
        SukoonLogoIslandAction(
          label: 'فتح البريد',
          icon: Icons.mail_outline_rounded,
          primary: true,
          onTap: onOpen ?? () {},
        ),
        SukoonLogoIslandAction(
          label: 'أرشفة',
          icon: Icons.archive_outlined,
          onTap: onArchive ?? () {},
        ),
      ],
    );
  }

  /// دمج طلب سحب في GitHub.
  static SukoonLogoIslandConfig githubPrMerged({
    String repo = 'sukoon-ui',
    String prTitle = 'feat: جزيرة الشعارات والاكتشاف',
    VoidCallback? onView,
  }) {
    return SukoonLogoIslandConfig(
      brand: SukoonBrand.github,
      title: 'تم دمج طلب السحب',
      subtitle: '$repo · $prTitle',
      detail:
          'دُمج طلبك بنجاح في الفرع الرئيسي وكل الفحوصات خضراء. '
          'أحسنت — البذرة نمت.',
      accentColor: const Color(0xFF9AD3BE),
      actions: <SukoonLogoIslandAction>[
        SukoonLogoIslandAction(
          label: 'عرض الطلب',
          icon: Icons.merge_rounded,
          primary: true,
          onTap: onView ?? () {},
        ),
      ],
    );
  }

  /// رسالة واتساب.
  static SukoonLogoIslandConfig whatsappMessage({
    String sender = 'أحمد',
    String message = 'شفت التصميم الجديد؟ خرافي جدًا 🔥',
    VoidCallback? onReply,
    VoidCallback? onMarkRead,
  }) {
    return SukoonLogoIslandConfig(
      brand: SukoonBrand.whatsapp,
      title: sender,
      subtitle: message,
      detail: message,
      actions: <SukoonLogoIslandAction>[
        SukoonLogoIslandAction(
          label: 'رد',
          icon: Icons.reply_rounded,
          primary: true,
          onTap: onReply ?? () {},
        ),
        SukoonLogoIslandAction(
          label: 'تمت القراءة',
          icon: Icons.done_all_rounded,
          onTap: onMarkRead ?? () {},
        ),
      ],
    );
  }

  /// تشغيل Spotify مع تقدم وأزرار تحكم.
  static SukoonLogoIslandConfig spotifyPlaying({
    String track = 'ليالي هادئة',
    String artist = 'فرقة سكون',
    double progress = 0.42,
    bool playing = true,
    VoidCallback? onPlayPause,
    VoidCallback? onNext,
    VoidCallback? onPrevious,
  }) {
    return SukoonLogoIslandConfig(
      brand: SukoonBrand.spotify,
      title: track,
      subtitle: artist,
      progress: progress,
      actions: <SukoonLogoIslandAction>[
        SukoonLogoIslandAction(
          label: 'السابق',
          icon: Icons.skip_previous_rounded,
          onTap: onPrevious ?? () {},
        ),
        SukoonLogoIslandAction(
          label: playing ? 'إيقاف مؤقت' : 'تشغيل',
          icon: playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
          primary: true,
          onTap: onPlayPause ?? () {},
        ),
        SukoonLogoIslandAction(
          label: 'التالي',
          icon: Icons.skip_next_rounded,
          onTap: onNext ?? () {},
        ),
      ],
    );
  }

  /// اكتملت مهمة الوكيل — بشعار بذرة سكون.
  static SukoonLogoIslandConfig agentDone({
    String title = 'اكتملت مهمة الوكيل',
    String detail = 'بُنيت الشاشة واجتازت كل الفحوصات. جاهزة لمراجعتك.',
    VoidCallback? onOpen,
  }) {
    return SukoonLogoIslandConfig(
      leading: const SukoonSeedLogo(size: 52),
      title: title,
      subtitle: 'وكيل سكون · الآن',
      detail: detail,
      progress: 1,
      accentColor: _gold,
      actions: <SukoonLogoIslandAction>[
        SukoonLogoIslandAction(
          label: 'عرض النتيجة',
          icon: Icons.check_rounded,
          primary: true,
          onTap: onOpen ?? () {},
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Gallery
// ---------------------------------------------------------------------------

/// معرض جزر الشعارات: كل الإعدادات الجاهزة مكدّسة للعرض ولقطة الشاشة
/// (island-logos). اضغط أي جزيرة لتوسيعها/تصغيرها.
class SukoonIslandLogoGallery extends StatelessWidget {
  const SukoonIslandLogoGallery({super.key, this.onAction});

  /// Called with the preset name when any gallery action is tapped.
  final ValueChanged<String>? onAction;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    Widget section(
      String label,
      SukoonLogoIslandConfig config, {
      bool expanded = false,
    }) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SukoonSeedDot(size: 7, color: scheme.tertiary),
              const SizedBox(width: 7),
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.sm),
          SukoonLogoIsland(config: config, initiallyExpanded: expanded),
        ],
      );
    }

    void act(String name) => onAction?.call(name);

    return ColoredBox(
      color: theme.scaffoldBackgroundColor,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          SukoonSpacing.md,
          SukoonSpacing.xl,
          SukoonSpacing.md,
          SukoonSpacing.xxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Text(
              'جزيرة الشعارات',
              style: theme.textTheme.headlineSmall?.copyWith(
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: SukoonSpacing.xs),
            Text(
              'إشعارات بشعارات العلامات — اضغط أي جزيرة لتوسيعها',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: SukoonSpacing.xl),
            section(
              'Gmail — موسّعة',
              SukoonLogoIslandPresets.gmailNewMail(
                onOpen: () => act('gmail-open'),
                onArchive: () => act('gmail-archive'),
              ),
              expanded: true,
            ),
            const SizedBox(height: SukoonSpacing.xl),
            section(
              'GitHub — مضغوطة',
              SukoonLogoIslandPresets.githubPrMerged(
                onView: () => act('github-view'),
              ),
            ),
            const SizedBox(height: SukoonSpacing.xl),
            section(
              'WhatsApp — موسّعة',
              SukoonLogoIslandPresets.whatsappMessage(
                onReply: () => act('whatsapp-reply'),
                onMarkRead: () => act('whatsapp-read'),
              ),
              expanded: true,
            ),
            const SizedBox(height: SukoonSpacing.xl),
            section(
              'Spotify — تشغيل وتقدم',
              SukoonLogoIslandPresets.spotifyPlaying(
                onPlayPause: () => act('spotify-play-pause'),
                onNext: () => act('spotify-next'),
                onPrevious: () => act('spotify-previous'),
              ),
              expanded: true,
            ),
            const SizedBox(height: SukoonSpacing.xl),
            section(
              'وكيل سكون — اكتمل',
              SukoonLogoIslandPresets.agentDone(
                onOpen: () => act('agent-open'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
