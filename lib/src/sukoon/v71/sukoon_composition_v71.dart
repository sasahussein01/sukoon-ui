// Sukoon UI v71 — living composition: animated hero scene, complete
// multi-step hero flows, logo sheet dialog v2, composition audit v2.
//
// Builds on the v70 composition system (one hue world, hero scene,
// one human question, one input, ONE primary action, quiet trust
// row) and makes it move and complete: the route arc draws itself,
// a seed parcel travels it, flows continue to a ledger, a blurred
// confirm sheet and an island success; dialogs search, drag between
// detents and multi-select; the audit measures instead of guessing.
// Identity unchanged: calm solid surfaces, functional glass only
// (island / sheets over real content), one sage/hue world, gold as
// a micro seed only, petal corner, Arabic RTL first, no glow, no
// gradients, no emoji icons.
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';

import '../../divider.dart';
import '../../icon_button.dart';
import '../../icons.dart';
import '../../scaffold.dart';
import '../../ink_well.dart';
import '../../input_border.dart';
import '../../input_decorator.dart';
import '../../material.dart';
import '../../text_field.dart';
import '../foundation/sukoon_brand_icons.dart';
import '../island/sukoon_island.dart';
import '../v70/sukoon_composition_v70.dart';

TextStyle _t(double size, FontWeight w, Color c, {double h = 1.35}) =>
    TextStyle(
      fontFamily: 'SukoonArabic',
      fontSize: size,
      fontWeight: w,
      color: c,
      height: h,
      decoration: TextDecoration.none,
    );

const _petal = BorderRadius.only(
  topLeft: Radius.circular(28),
  topRight: Radius.circular(10),
  bottomLeft: Radius.circular(28),
  bottomRight: Radius.circular(28),
);

/// Painted-map style for [SukoonHeroSceneV2]; each style is exactly
/// one v70 hue world, so scene, primary and accents never split
/// into a second hue family.
enum SukoonMapStyle {
  sand(SukoonHueWorld.sand),
  sage(SukoonHueWorld.sage),
  clay(SukoonHueWorld.clay),
  night(SukoonHueWorld.nightSage);

  const SukoonMapStyle(this.world);
  final SukoonHueWorld world;
}

/// Animated hero scene v2: the route arc draws itself over
/// ~1400ms, a seed parcel travels along the arc (position from the
/// path metric), endpoint pulse rings breathe, land masses drift
/// with parallax (progress + pointer), and the status pill morphs
/// when its text changes. Tap the status pill to surface it as a
/// live island ([liveIsland]) and/or [onStatusTap].
///
/// [animationProgress] (0..1) freezes the scene mid-animation —
/// for goldens and previews. Reduced motion
/// (`MediaQuery.disableAnimations`) renders the complete arc
/// statically, no controllers run.
class SukoonHeroSceneV2 extends StatefulWidget {
  const SukoonHeroSceneV2({
    super.key,
    this.world,
    this.mapStyle = SukoonMapStyle.sand,
    required this.appName,
    required this.appTagline,
    required this.statusPill,
    required this.heroTitle,
    required this.heroSub,
    required this.fromLabel,
    required this.toLabel,
    this.objectIcon = Icons.inventory_2_outlined,
    this.stampLabel = 'سكون',
    this.actionLabel,
    this.onAction,
    this.onStatusTap,
    this.liveIsland = false,
    this.animationProgress,
    this.autoAnimate = true,
    this.duration = const Duration(milliseconds: 1400),
    this.height = 348,
  });

  /// Explicit hue world; wins over [mapStyle] when given.
  final SukoonHueWorld? world;
  final SukoonMapStyle mapStyle;
  final String appName;
  final String appTagline;
  final String statusPill;
  final String heroTitle;
  final String heroSub;
  final String fromLabel;
  final String toLabel;
  final IconData objectIcon;
  final String stampLabel;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback? onStatusTap;

  /// Tapping the status pill also shows it in the black live
  /// island (needs a `SukoonIslandHost` above, as usual).
  final bool liveIsland;

  /// Freeze at this progress (0..1); null = animate automatically.
  final double? animationProgress;
  final bool autoAnimate;
  final Duration duration;
  final double height;

  SukoonHueWorld get effectiveWorld => world ?? mapStyle.world;

  /// Point on the route arc for [size] at [progress] — the same
  /// geometry the painter uses; exposed for tests and overlays.
  static Offset routePoint(Size size, double progress) {
    final metric = _arcPath(size).computeMetrics().first;
    final tangent =
        metric.getTangentForOffset(metric.length * progress.clamp(0.0, 1.0));
    return tangent?.position ?? Offset.zero;
  }

  static Path _arcPath(Size size) => Path()
    ..moveTo(size.width * 0.80, size.height * 0.54)
    ..quadraticBezierTo(size.width * 0.52, size.height * 0.22,
        size.width * 0.22, size.height * 0.46);

  @override
  State<SukoonHeroSceneV2> createState() => _SukoonHeroSceneV2State();
}

class _SukoonHeroSceneV2State extends State<SukoonHeroSceneV2>
    with TickerProviderStateMixin {
  late final AnimationController _draw;
  late final AnimationController _pulse;
  double _pointerX = 0;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _draw = AnimationController(vsync: this, duration: widget.duration);
    _pulse = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1600));
  }

  @override
  void dispose() {
    _draw.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.effectiveWorld;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final frozen = widget.animationProgress;
    if (!_started) {
      _started = true;
      if (frozen == null && !reduced) {
        if (widget.autoAnimate) {
          _draw.forward();
        } else {
          _draw.value = 1;
        }
        _pulse.repeat();
      }
    }
    return MouseRegion(
      onHover: (e) {
        final box = context.findRenderObject() as RenderBox?;
        if (box == null || !box.hasSize) return;
        final x = (e.localPosition.dx / box.size.width) * 2 - 1;
        if ((x - _pointerX).abs() > 0.02) setState(() => _pointerX = x);
      },
      onExit: (_) => setState(() => _pointerX = 0),
      child: AnimatedBuilder(
        animation: Listenable.merge([_draw, _pulse]),
        builder: (context, _) {
          final progress = frozen?.clamp(0.0, 1.0) ??
              (reduced
                  ? 1.0
                  : Curves.easeInOutCubic.transform(_draw.value));
          final pulse = (frozen != null || reduced)
              ? (progress * 0.85) % 1.0
              : _pulse.value;
          return Container(
            height: widget.height,
            decoration: BoxDecoration(color: w.tint, borderRadius: _petal),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _ScenePainterV2(
                      w,
                      progress: progress,
                      pulse: pulse,
                      parallax: _pointerX,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: w.primary,
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(12),
                                topRight: Radius.circular(4),
                                bottomLeft: Radius.circular(12),
                                bottomRight: Radius.circular(12),
                              ),
                            ),
                            child:
                                Icon(widget.objectIcon, size: 20, color: w.onPrimary),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(widget.appName,
                                    style: _t(17, FontWeight.w800, w.ink, h: 1.2)),
                                Text(widget.appTagline,
                                    style: _t(12, FontWeight.w500, w.muted, h: 1.3)),
                              ],
                            ),
                          ),
                          if (widget.actionLabel != null)
                            Material(
                              color: w.surface.withValues(alpha: 0.75),
                              borderRadius: BorderRadius.circular(14),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(14),
                                onTap: widget.onAction,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 10),
                                  child: Text(widget.actionLabel!,
                                      style: _t(14, FontWeight.w700, w.ink, h: 1.2)),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Semantics(
                          button: widget.onStatusTap != null || widget.liveIsland,
                          label: widget.statusPill,
                          child: Material(
                            color: w.ink.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(999),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(999),
                              onTap: (widget.onStatusTap == null &&
                                      !widget.liveIsland)
                                  ? null
                                  : () {
                                      widget.onStatusTap?.call();
                                      if (widget.liveIsland) {
                                        SukoonIsland.show(
                                          context,
                                          SukoonIslandContent(
                                            compact: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Container(
                                                  width: 7,
                                                  height: 7,
                                                  decoration: BoxDecoration(
                                                      color: w.seed,
                                                      shape: BoxShape.circle),
                                                ),
                                                const SizedBox(width: 7),
                                                Text(widget.statusPill,
                                                    style: _t(12.5, FontWeight.w700,
                                                        const Color(0xFFF1EEE2),
                                                        h: 1.3)),
                                              ],
                                            ),
                                          ),
                                        );
                                      }
                                    },
                              child: AnimatedSize(
                                duration: const Duration(milliseconds: 320),
                                curve: Curves.easeOutCubic,
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 320),
                                  switchInCurve: Curves.easeOutCubic,
                                  switchOutCurve: Curves.easeInCubic,
                                  transitionBuilder: (child, anim) =>
                                      FadeTransition(
                                    opacity: anim,
                                    child: ScaleTransition(
                                      scale: Tween<double>(begin: 0.92, end: 1)
                                          .animate(anim),
                                      child: child,
                                    ),
                                  ),
                                  child: Padding(
                                    key: ValueKey(widget.statusPill),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 6),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: 7,
                                          height: 7,
                                          decoration: BoxDecoration(
                                              color: w.seed,
                                              shape: BoxShape.circle),
                                        ),
                                        const SizedBox(width: 7),
                                        Flexible(
                                          child: Text(widget.statusPill,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: _t(12.5, FontWeight.w600, w.ink,
                                                  h: 1.3)),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _endpoint(w, widget.fromLabel),
                          _endpoint(w, widget.toLabel),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(widget.heroTitle,
                                    style: _t(25, FontWeight.w800, w.ink, h: 1.25)),
                                const SizedBox(height: 2),
                                Text(widget.heroSub,
                                    style: _t(13.5, FontWeight.w500, w.muted, h: 1.5)),
                              ],
                            ),
                          ),
                          _StampV2(world: w, label: widget.stampLabel),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _endpoint(SukoonHueWorld w, String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: w.surface.withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(label, style: _t(12, FontWeight.w700, w.ink, h: 1.2)),
      );
}

class _StampV2 extends StatelessWidget {
  const _StampV2({required this.world, required this.label});
  final SukoonHueWorld world;
  final String label;
  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -0.06,
      child: Container(
        width: 54,
        height: 62,
        decoration: BoxDecoration(
          color: world.surface.withValues(alpha: 0.85),
          border: Border.all(color: world.ink.withValues(alpha: 0.35), width: 1.2),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.public_outlined, size: 22, color: world.ink),
            const SizedBox(height: 3),
            Text(label, style: _t(10, FontWeight.w700, world.ink, h: 1.2)),
            Container(
              margin: const EdgeInsets.only(top: 3),
              width: 7,
              height: 7,
              decoration: BoxDecoration(color: world.seed, shape: BoxShape.circle),
            ),
          ],
        ),
      ),
    );
  }
}

/// Painted map v2: parallax land masses, faint remaining route,
/// dashed arc drawn to [progress], traveling seed parcel on the
/// path metric, breathing endpoint pulse rings. Original drawing.
class _ScenePainterV2 extends CustomPainter {
  _ScenePainterV2(this.w,
      {required this.progress, required this.pulse, required this.parallax});
  final SukoonHueWorld w;
  final double progress;
  final double pulse;
  final double parallax;

  @override
  void paint(Canvas canvas, Size size) {
    final land = Paint()..color = w.tintDeep.withValues(alpha: 0.38);
    final landFar = Paint()..color = w.tintDeep.withValues(alpha: 0.20);
    // Parallax: far layer drifts less than near layer; both also
    // lean with the drawing progress so the scene feels alive.
    final farDx = parallax * 4 + (progress - 0.5) * 6;
    final nearDx = parallax * 9 + (progress - 0.5) * 12;
    Path blob(double x0, double y0, List<Offset> pts) {
      final p = Path()..moveTo(size.width * x0, size.height * y0);
      for (var i = 0; i + 1 < pts.length; i += 2) {
        p.quadraticBezierTo(size.width * pts[i].dx, size.height * pts[i].dy,
            size.width * pts[i + 1].dx, size.height * pts[i + 1].dy);
      }
      return p..close();
    }

    canvas.save();
    canvas.translate(farDx, 0);
    canvas.drawPath(
        blob(0.30, 0.18, const [
          Offset(0.48, 0.08), Offset(0.66, 0.20),
          Offset(0.80, 0.34), Offset(0.62, 0.42),
          Offset(0.44, 0.40), Offset(0.30, 0.18),
        ]),
        landFar);
    canvas.restore();
    canvas.save();
    canvas.translate(nearDx, 0);
    canvas.drawPath(
        blob(0.02, 0.52, const [
          Offset(0.10, 0.30), Offset(0.34, 0.34),
          Offset(0.52, 0.38), Offset(0.46, 0.58),
          Offset(0.40, 0.80), Offset(0.20, 0.82),
          Offset(0.04, 0.80), Offset(0.02, 0.52),
        ]),
        land);
    canvas.drawPath(
        blob(0.58, 0.36, const [
          Offset(0.82, 0.26), Offset(0.98, 0.44),
          Offset(1.0, 0.66), Offset(0.84, 0.74),
          Offset(0.64, 0.78), Offset(0.58, 0.36),
        ]),
        land);
    canvas.restore();

    final arc = SukoonHeroSceneV2._arcPath(size);
    final metric = arc.computeMetrics().first;
    final start = Offset(size.width * 0.80, size.height * 0.54);
    final end = Offset(size.width * 0.22, size.height * 0.46);

    // Remaining route: quiet dotted preview.
    final faint = Paint()
      ..color = w.ink.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    var d = metric.length * progress;
    while (d < metric.length) {
      canvas.drawPath(
          metric.extractPath(d, math.min(d + 2.5, metric.length)), faint);
      d += 11;
    }
    // Drawn route: dashed ink up to progress.
    final route = Paint()
      ..color = w.ink.withValues(alpha: 0.78)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    d = 0;
    final drawn = metric.length * progress;
    while (d < drawn) {
      canvas.drawPath(
          metric.extractPath(d, math.min(d + 7, drawn)), route);
      d += 13;
    }

    // Endpoint pulse rings (destination stronger).
    void rings(Offset pt, double strength) {
      for (var i = 0; i < 2; i++) {
        final phase = (pulse + i * 0.5) % 1.0;
        final r = 8 + phase * 20 * strength;
        canvas.drawCircle(
            pt,
            r,
            Paint()
              ..color = w.ink.withValues(alpha: (1 - phase) * 0.28 * strength)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.6);
      }
    }

    rings(start, 0.6);
    rings(end, 1.0);
    for (final pt in [start, end]) {
      canvas.drawCircle(pt, 6, Paint()..color = w.surface);
      canvas.drawCircle(
          pt,
          6,
          Paint()
            ..color = w.ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2);
      canvas.drawCircle(pt, 2.4, Paint()..color = w.seed);
    }

    // Traveling seed parcel on the path metric, tilted to tangent.
    final tangent = metric.getTangentForOffset(drawn);
    if (tangent != null) {
      final pos = tangent.position;
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate((tangent.angle * 0.22).clamp(-0.32, 0.32));
      final box = Rect.fromCenter(center: Offset.zero, width: 40, height: 34);
      canvas.drawRRect(
          RRect.fromRectAndCorners(box,
              topLeft: const Radius.circular(10),
              topRight: const Radius.circular(3),
              bottomLeft: const Radius.circular(10),
              bottomRight: const Radius.circular(10)),
          Paint()..color = w.ink.withValues(alpha: 0.88));
      final flap = Paint()
        ..color = w.tint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawLine(Offset(box.left + 4, box.top + 11),
          Offset(box.right - 4, box.top + 11), flap);
      canvas.drawCircle(const Offset(0, 6), 3.4, Paint()..color = w.seed);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ScenePainterV2 old) =>
      old.w != w ||
      old.progress != progress ||
      old.pulse != pulse ||
      old.parallax != parallax;
}

// ------------------------------------------------------------------
// Hero flow: home -> detail ledger -> confirm sheet -> island success
// ------------------------------------------------------------------

enum SukoonFlowStep { home, detail, confirm, success }

/// Real states a flow home can be in; all rendered in the hue world.
enum SukoonFlowState { ready, loading, empty, error, offline }

/// One editorial ledger row. Rows are deliberately unequal: mark
/// the row that matters [emphasis] and it gets the big value.
class SukoonLedgerRow {
  const SukoonLedgerRow({
    required this.label,
    required this.value,
    this.note,
    this.icon,
    this.emphasis = false,
  });
  final String label;
  final String value;
  final String? note;
  final IconData? icon;
  final bool emphasis;
}

/// Everything a [SukoonHeroFlow] needs, Arabic strings included.
/// Only the hero/question fields are required; the rest have calm
/// Arabic defaults a caller can override per domain.
class SukoonHeroFlowConfig {
  const SukoonHeroFlowConfig({
    this.world,
    this.mapStyle = SukoonMapStyle.sand,
    required this.appName,
    required this.appTagline,
    required this.statusPill,
    required this.heroTitle,
    required this.heroSub,
    required this.fromLabel,
    required this.toLabel,
    required this.question,
    required this.questionSub,
    required this.hint,
    required this.buttonLabel,
    this.objectIcon = Icons.inventory_2_outlined,
    this.buttonIcon = Icons.content_paste_outlined,
    this.actionLabel,
    this.chips = const <(IconData, String)>[],
    this.chipsCaption,
    this.trustCaption,
    this.trustBrands = const <SukoonBrand>[],
    this.detailTitle = 'التفاصيل',
    this.detailSub = 'راجع كل حاجة قبل ما تكمل.',
    this.ledgerRows = const <SukoonLedgerRow>[],
    this.detailButtonLabel = 'مراجعة وتأكيد',
    this.confirmTitle = 'تأكيد أخير',
    this.confirmSub = 'دي آخر خطوة، وبعدها هنبدأ على طول.',
    this.confirmRows,
    this.confirmLabel = 'أكّد وكمّل',
    this.cancelLabel = 'ارجع عدّل',
    this.successTitle = 'تمام، خلصنا',
    this.successSub = 'هنبعتلك تحديث أول ما يحصل جديد.',
    this.islandLabel = 'تم بنجاح',
    this.doneLabel = 'تم، ارجع للبداية',
    this.loadingLabel = 'بنجهّز لك كل حاجة…',
    this.emptyTitle = 'لسه مفيش حاجة هنا',
    this.emptySub = 'أول ما تضيف حاجة هتظهر هنا على طول.',
    this.errorTitle = 'حصلت مشكلة',
    this.errorSub = 'معرفناش نكمّل دلوقتي. جرّب تاني بعد شوية.',
    this.offlineTitle = 'مفيش اتصال',
    this.offlineSub = 'شكلك غير متصل. هنكمّل أول ما النت يرجع.',
    this.retryLabel = 'حاول تاني',
    this.seedHeroTag = 'sukoon-flow-seed',
  });

  final SukoonHueWorld? world;
  final SukoonMapStyle mapStyle;
  final String appName;
  final String appTagline;
  final String statusPill;
  final String heroTitle;
  final String heroSub;
  final String fromLabel;
  final String toLabel;
  final String question;
  final String questionSub;
  final String hint;
  final String buttonLabel;
  final IconData objectIcon;
  final IconData buttonIcon;
  final String? actionLabel;
  final List<(IconData, String)> chips;
  final String? chipsCaption;
  final String? trustCaption;
  final List<SukoonBrand> trustBrands;
  final String detailTitle;
  final String detailSub;
  final List<SukoonLedgerRow> ledgerRows;
  final String detailButtonLabel;
  final String confirmTitle;
  final String confirmSub;

  /// Defaults to [ledgerRows] when null.
  final List<SukoonLedgerRow>? confirmRows;
  final String confirmLabel;
  final String cancelLabel;
  final String successTitle;
  final String successSub;
  final String islandLabel;
  final String doneLabel;
  final String loadingLabel;
  final String emptyTitle;
  final String emptySub;
  final String errorTitle;
  final String errorSub;
  final String offlineTitle;
  final String offlineSub;
  final String retryLabel;
  final String seedHeroTag;

  SukoonHueWorld get effectiveWorld => world ?? mapStyle.world;
}

/// Complete navigable flow: animated hero home -> editorial detail
/// ledger (unequal rows, hairlines, no equal cards) -> blurred
/// confirm sheet -> success with a black island pill, the gold
/// seed flying from the confirm button into the island via [Hero].
/// Loading / empty / error / offline states render in the same
/// hue world. One-liner presets: [SukoonParcelFlowApp],
/// [SukoonFinanceFlowApp], [SukoonHealthFlowApp],
/// [SukoonTravelFlowApp].
class SukoonHeroFlow extends StatefulWidget {
  const SukoonHeroFlow({
    super.key,
    required this.config,
    this.initialStep = SukoonFlowStep.home,
    this.state = SukoonFlowState.ready,
    this.animationProgress,
    this.onSubmit,
    this.onStepChanged,
    this.onComplete,
    this.onRetry,
  });

  final SukoonHeroFlowConfig config;
  final SukoonFlowStep initialStep;
  final SukoonFlowState state;

  /// Freeze the hero scene mid-animation (goldens/previews).
  final double? animationProgress;
  final ValueChanged<String>? onSubmit;
  final ValueChanged<SukoonFlowStep>? onStepChanged;
  final VoidCallback? onComplete;
  final VoidCallback? onRetry;

  @override
  State<SukoonHeroFlow> createState() => _SukoonHeroFlowState();
}

class _SukoonHeroFlowState extends State<SukoonHeroFlow> {
  late SukoonFlowStep _step = widget.initialStep;

  SukoonHeroFlowConfig get c => widget.config;
  SukoonHueWorld get w => c.effectiveWorld;

  void _go(SukoonFlowStep step) {
    setState(() => _step = step);
    widget.onStepChanged?.call(step);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.state != SukoonFlowState.ready &&
        _step == SukoonFlowStep.home) {
      return SukoonFlowStateView(
        config: c,
        state: widget.state,
        onRetry: widget.onRetry,
      );
    }
    return switch (_step) {
      SukoonFlowStep.home => _home(),
      SukoonFlowStep.detail => _detail(confirm: false),
      SukoonFlowStep.confirm => _detail(confirm: true),
      SukoonFlowStep.success => _SukoonFlowSuccess(
          config: c,
          onDone: () {
            widget.onComplete?.call();
            _go(SukoonFlowStep.home);
          },
        ),
    };
  }

  Widget _home() {
    return ColoredBox(
      color: w.background,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
          children: [
            SukoonHeroMarker(
              child: SukoonHeroSceneV2(
                world: w,
                appName: c.appName,
                appTagline: c.appTagline,
                statusPill: c.statusPill,
                heroTitle: c.heroTitle,
                heroSub: c.heroSub,
                fromLabel: c.fromLabel,
                toLabel: c.toLabel,
                objectIcon: c.objectIcon,
                actionLabel: c.actionLabel,
                liveIsland: true,
                animationProgress: widget.animationProgress,
              ),
            ),
            const SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: SukoonPrimaryMarker(
                child: SukoonQuestionComposer(
                  world: w,
                  question: c.question,
                  sub: c.questionSub,
                  hint: c.hint,
                  buttonLabel: c.buttonLabel,
                  buttonIcon: c.buttonIcon,
                  chips: c.chips,
                  chipsCaption: c.chipsCaption,
                  onSubmit: (v) {
                    widget.onSubmit?.call(v);
                    _go(SukoonFlowStep.detail);
                  },
                ),
              ),
            ),
            if (c.trustCaption != null && c.trustBrands.isNotEmpty) ...[
              const SizedBox(height: 34),
              SukoonTrustRow(
                  world: w, caption: c.trustCaption!, brands: c.trustBrands),
            ],
          ],
        ),
      ),
    );
  }

  Widget _detail({required bool confirm}) {
    return ColoredBox(
      color: w.background,
      child: Stack(
        children: [
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
              children: [
                Row(
                  children: [
                    _quietIconButton(
                      icon: Icons.arrow_back_ios_new,
                      label: 'رجوع',
                      onTap: () => _go(SukoonFlowStep.home),
                    ),
                    const SizedBox(width: 10),
                    Text(c.appName,
                        style: _t(15, FontWeight.w800, w.muted, h: 1.2)),
                    const Spacer(),
                    Container(
                      width: 8,
                      height: 8,
                      decoration:
                          BoxDecoration(color: w.seed, shape: BoxShape.circle),
                    ),
                  ],
                ),
                const SizedBox(height: 26),
                Text(c.detailTitle,
                    style: _t(32, FontWeight.w800, w.ink, h: 1.3)),
                const SizedBox(height: 6),
                Text(c.detailSub,
                    style: _t(14.5, FontWeight.w500, w.muted, h: 1.7)),
                const SizedBox(height: 24),
                _Ledger(world: w, rows: c.ledgerRows),
                const SizedBox(height: 22),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                  decoration: BoxDecoration(
                    color: w.tint,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(18),
                      topRight: Radius.circular(6),
                      bottomLeft: Radius.circular(18),
                      bottomRight: Radius.circular(18),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                            color: w.seed, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(c.statusPill,
                            style: _t(13.5, FontWeight.w700, w.ink, h: 1.45)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 26),
                SukoonPrimaryMarker(
                  child: _PrimaryButton(
                    world: w,
                    label: c.detailButtonLabel,
                    icon: Icons.arrow_forward_ios,
                    onTap: () => _go(SukoonFlowStep.confirm),
                  ),
                ),
              ],
            ),
          ),
          if (confirm) _confirmSheet(),
        ],
      ),
    );
  }

  Widget _confirmSheet() {
    return Positioned.fill(
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: () => _go(SukoonFlowStep.detail),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: ColoredBox(
                  color: const Color(0xFF101410).withValues(alpha: 0.32),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Container(
                padding: const EdgeInsets.fromLTRB(22, 14, 22, 20),
                decoration: BoxDecoration(
                  color: w.surface,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(28),
                    topRight: Radius.circular(10),
                    bottomLeft: Radius.circular(28),
                    bottomRight: Radius.circular(28),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF000000).withValues(alpha: 0.25),
                      blurRadius: 44,
                      offset: const Offset(0, 20),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 44,
                        height: 5,
                        decoration: BoxDecoration(
                          color: w.muted.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(c.confirmTitle,
                        style: _t(24, FontWeight.w800, w.ink, h: 1.3)),
                    const SizedBox(height: 4),
                    Text(c.confirmSub,
                        style: _t(13.5, FontWeight.w500, w.muted, h: 1.6)),
                    const SizedBox(height: 14),
                    _Ledger(
                        world: w,
                        rows: c.confirmRows ?? c.ledgerRows,
                        compact: true),
                    const SizedBox(height: 20),
                    SukoonPrimaryMarker(
                      child: _PrimaryButton(
                        world: w,
                        label: c.confirmLabel,
                        seedHeroTag: c.seedHeroTag,
                        onTap: _confirm,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Semantics(
                      button: true,
                      label: c.cancelLabel,
                      child: Material(
                        type: MaterialType.transparency,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => _go(SukoonFlowStep.detail),
                          child: SizedBox(
                            height: 48,
                            child: Center(
                              child: Text(c.cancelLabel,
                                  style: _t(15, FontWeight.w700, w.muted, h: 1.2)),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirm() {
    // Push success as a route so the seed Hero flies from the
    // confirm button into the island pill.
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 520),
        reverseTransitionDuration: const Duration(milliseconds: 320),
        pageBuilder: (context, animation, secondary) => Scaffold(
          extendBody: true,
          body: FadeTransition(
            opacity: animation,
            child: _SukoonFlowSuccess(
              config: c,
              onDone: () {
                Navigator.of(context).pop();
                widget.onComplete?.call();
                _go(SukoonFlowStep.home);
              },
            ),
          ),
        ),
      ),
    );
    widget.onStepChanged?.call(SukoonFlowStep.success);
  }

  Widget _quietIconButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: w.surface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(icon, size: 18, color: w.ink),
          ),
        ),
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    required this.world,
    required this.label,
    this.icon,
    this.seedHeroTag,
    required this.onTap,
  });
  final SukoonHueWorld world;
  final String label;
  final IconData? icon;
  final String? seedHeroTag;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final w = world;
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: w.primary,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: SizedBox(
            height: 58,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (seedHeroTag != null) ...[
                  Hero(
                    tag: seedHeroTag!,
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: const Color(0xFF101410),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration:
                            BoxDecoration(color: w.seed, shape: BoxShape.circle),
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
                ] else if (icon != null) ...[
                  Icon(icon, size: 19, color: w.onPrimary),
                  const SizedBox(width: 9),
                ],
                Text(label, style: _t(16.5, FontWeight.w800, w.onPrimary, h: 1.2)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Editorial ledger: hairline rows, one emphasized value, no cards.
class _Ledger extends StatelessWidget {
  const _Ledger({required this.world, required this.rows, this.compact = false});
  final SukoonHueWorld world;
  final List<SukoonLedgerRow> rows;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final w = world;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0)
            Divider(
                height: 1, color: w.ink.withValues(alpha: w.dark ? 0.16 : 0.10)),
          Padding(
            padding: EdgeInsets.symmetric(vertical: compact ? 11 : 15),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (rows[i].icon != null) ...[
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: w.tint,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(12),
                        topRight: Radius.circular(4),
                        bottomLeft: Radius.circular(12),
                        bottomRight: Radius.circular(12),
                      ),
                    ),
                    child: Icon(rows[i].icon, size: 19, color: w.ink),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  flex: 5,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(rows[i].label,
                          style: _t(13, FontWeight.w600, w.muted, h: 1.4)),
                      if (rows[i].note != null)
                        Text(rows[i].note!,
                            style: _t(12.5, FontWeight.w500, w.muted, h: 1.5)),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 4,
                  child: Text(
                    rows[i].value,
                    textAlign: TextAlign.end,
                    style: rows[i].emphasis
                        ? _t(compact ? 19 : 23, FontWeight.w800, w.ink, h: 1.3)
                        : _t(15.5, FontWeight.w800, w.ink, h: 1.35),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Success: black island pill (seed Hero lands here), big calm
/// title, recap ledger, one primary to finish.
class _SukoonFlowSuccess extends StatelessWidget {
  const _SukoonFlowSuccess({required this.config, required this.onDone});
  final SukoonHeroFlowConfig config;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final c = config;
    final w = c.effectiveWorld;
    return ColoredBox(
      color: w.background,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
          children: [
            Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                decoration: BoxDecoration(
                  color: const Color(0xFF101410),
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF000000).withValues(alpha: 0.28),
                      blurRadius: 28,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Hero(
                      tag: c.seedHeroTag,
                      child: Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFFFF).withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: const Icon(Icons.check,
                            size: 15, color: Color(0xFFC9A227)),
                      ),
                    ),
                    const SizedBox(width: 9),
                    Text(c.islandLabel,
                        style: _t(14, FontWeight.w800,
                            const Color(0xFFF1EEE2), h: 1.25)),
                    const SizedBox(width: 9),
                    Container(
                      width: 7,
                      height: 7,
                      decoration:
                          BoxDecoration(color: w.seed, shape: BoxShape.circle),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 44),
            Text(c.successTitle,
                textAlign: TextAlign.center,
                style: _t(34, FontWeight.w800, w.ink, h: 1.3)),
            const SizedBox(height: 8),
            Text(c.successSub,
                textAlign: TextAlign.center,
                style: _t(14.5, FontWeight.w500, w.muted, h: 1.7)),
            const SizedBox(height: 30),
            _Ledger(world: w, rows: c.confirmRows ?? c.ledgerRows, compact: true),
            const SizedBox(height: 30),
            SukoonPrimaryMarker(
              child: _PrimaryButton(
                world: w,
                label: c.doneLabel,
                icon: Icons.check,
                onTap: onDone,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Loading / empty / error / offline, in the hue world. Loading is
/// a breathing seed over quiet skeleton bars — no spinner slop.
class SukoonFlowStateView extends StatefulWidget {
  const SukoonFlowStateView({
    super.key,
    required this.config,
    required this.state,
    this.onRetry,
  });
  final SukoonHeroFlowConfig config;
  final SukoonFlowState state;
  final VoidCallback? onRetry;

  @override
  State<SukoonFlowStateView> createState() => _SukoonFlowStateViewState();
}

class _SukoonFlowStateViewState extends State<SukoonFlowStateView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breath = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void initState() {
    super.initState();
    _breath.repeat(reverse: true);
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.config;
    final w = c.effectiveWorld;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final (icon, title, sub) = switch (widget.state) {
      SukoonFlowState.loading => (Icons.hourglass_empty, c.loadingLabel, ''),
      SukoonFlowState.empty => (Icons.inbox_outlined, c.emptyTitle, c.emptySub),
      SukoonFlowState.error =>
        (Icons.error_outline, c.errorTitle, c.errorSub),
      SukoonFlowState.offline =>
        (Icons.wifi_off_outlined, c.offlineTitle, c.offlineSub),
      SukoonFlowState.ready => (Icons.check, '', ''),
    };
    return ColoredBox(
      color: w.background,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
          children: [
            SukoonHeroSceneV2(
              world: w,
              appName: c.appName,
              appTagline: c.appTagline,
              statusPill: title,
              heroTitle: c.heroTitle,
              heroSub: c.heroSub,
              fromLabel: c.fromLabel,
              toLabel: c.toLabel,
              objectIcon: c.objectIcon,
              animationProgress:
                  widget.state == SukoonFlowState.loading ? 0.45 : 1,
              height: 300,
            ),
            const SizedBox(height: 36),
            if (widget.state == SukoonFlowState.loading) ...[
              Center(
                child: AnimatedBuilder(
                  animation: _breath,
                  builder: (context, _) {
                    final s = reduced ? 1.0 : 0.82 + _breath.value * 0.36;
                    return Transform.scale(
                      scale: s,
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration:
                            BoxDecoration(color: w.seed, shape: BoxShape.circle),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 18),
              Text(c.loadingLabel,
                  textAlign: TextAlign.center,
                  style: _t(17, FontWeight.w800, w.ink, h: 1.4)),
              const SizedBox(height: 26),
              for (final width in [1.0, 0.72, 0.86])
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: FractionallySizedBox(
                    widthFactor: width,
                    alignment: AlignmentDirectional.centerStart,
                    child: Container(
                      height: 16,
                      decoration: BoxDecoration(
                        color: w.tint.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
            ] else ...[
              Center(
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(color: w.tint, borderRadius: _petal),
                  child: Icon(icon, size: 32, color: w.ink),
                ),
              ),
              const SizedBox(height: 20),
              Text(title,
                  textAlign: TextAlign.center,
                  style: _t(27, FontWeight.w800, w.ink, h: 1.3)),
              const SizedBox(height: 8),
              Text(sub,
                  textAlign: TextAlign.center,
                  style: _t(14.5, FontWeight.w500, w.muted, h: 1.7)),
              const SizedBox(height: 28),
              SukoonPrimaryMarker(
                child: _PrimaryButton(
                  world: w,
                  label: c.retryLabel,
                  icon: Icons.refresh,
                  onTap: () => widget.onRetry?.call(),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// One-liner: a complete flow app from a config.
class SukoonHeroFlowApp extends StatelessWidget {
  const SukoonHeroFlowApp({
    super.key,
    required this.config,
    this.initialStep = SukoonFlowStep.home,
    this.state = SukoonFlowState.ready,
    this.animationProgress,
    this.onComplete,
  });
  final SukoonHeroFlowConfig config;
  final SukoonFlowStep initialStep;
  final SukoonFlowState state;
  final double? animationProgress;
  final VoidCallback? onComplete;

  @override
  Widget build(BuildContext context) => SukoonHeroFlow(
        config: config,
        initialStep: initialStep,
        state: state,
        animationProgress: animationProgress,
        onComplete: onComplete,
      );
}

/// Preset flow configs. Copy is generic product copy; ledger data
/// in demos must be labeled simulated by the demo, as always.
abstract final class SukoonFlowPresets {
  static const parcel = SukoonHeroFlowConfig(
    mapStyle: SukoonMapStyle.sand,
    appName: 'واصل',
    appTagline: 'تتبّع أي شحنة',
    statusPill: 'في الطريق · خرجت من مركز الفرز',
    heroTitle: 'حذاء جديد',
    heroSub: 'يوصل بكرة قبل الظهر',
    fromLabel: 'القاهرة',
    toLabel: 'شنتشن',
    question: 'فين شحنتي؟',
    questionSub: 'الصق رقمًا أو رابطًا أو رسالة كاملة.',
    hint: 'الصق رقمًا أو رابطًا أو رسالة',
    buttonLabel: 'الصق وتتبّع',
    actionLabel: 'دخول',
    chipsCaption: 'أو خلّي واصل يضيفها بنفسه',
    chips: [
      (Icons.storefront_outlined, 'المتاجر'),
      (Icons.mail_outline, 'البريد'),
      (Icons.chat_bubble_outline, 'المحادثات'),
    ],
    trustCaption: 'نعرف شركة الشحن من الرقم وحده، من البريد المصري إلى شركات العالم',
    trustBrands: [
      SukoonBrand.amazon,
      SukoonBrand.paypal,
      SukoonBrand.visa,
      SukoonBrand.mastercard,
    ],
    detailTitle: 'رحلة الشحنة',
    detailSub: 'كل محطة عدّت عليها، واللي جاي بعدها.',
    ledgerRows: [
      SukoonLedgerRow(
          label: 'الوصول المتوقع',
          value: 'بكرة ١١:٣٠ صباحًا',
          note: 'قبل الظهر، عند باب البيت',
          icon: Icons.schedule_outlined,
          emphasis: true),
      SukoonLedgerRow(
          label: 'آخر محطة',
          value: 'مركز فرز الجيزة',
          note: 'خرجت من ساعة',
          icon: Icons.warehouse_outlined),
      SukoonLedgerRow(
          label: 'المحطة الجاية',
          value: 'مندوب التوصيل',
          icon: Icons.delivery_dining_outlined),
      SukoonLedgerRow(
          label: 'رقم التتبع', value: 'WSL-4821', icon: Icons.qr_code_2_outlined),
    ],
    detailButtonLabel: 'فعّل تنبيه الوصول',
    confirmTitle: 'ننبّهك عند الوصول؟',
    confirmSub: 'هنبعت تنبيه واحد بس لما الشحنة توصل بابك.',
    confirmLabel: 'أيوه، نبّهني',
    successTitle: 'تمام، هننبّهك',
    successSub: 'أول ما الشحنة توصل هتلاقي تنبيه في الجزيرة.',
    islandLabel: 'تنبيه الوصول مفعّل',
    seedHeroTag: 'sukoon-parcel-seed',
  );

  static const finance = SukoonHeroFlowConfig(
    mapStyle: SukoonMapStyle.sage,
    appName: 'سكون باي',
    appTagline: 'تحويل هادئ وآمن',
    statusPill: 'وصل تحويلك · أمس ٩:٤٠ مساءً',
    heroTitle: 'إيجار الشقة',
    heroSub: 'اكتمل التحويل بلا رسوم',
    fromLabel: 'الجيزة',
    toLabel: 'الإسكندرية',
    objectIcon: Icons.account_balance_wallet_outlined,
    question: 'تبعت لمين؟',
    questionSub: 'الصق رقم هاتف أو اسمًا أو رابط دفع.',
    hint: 'رقم الهاتف أو الاسم',
    buttonLabel: 'الصق وحوّل',
    buttonIcon: Icons.send_outlined,
    actionLabel: 'حسابي',
    chipsCaption: 'أو اختر من المعتاد',
    chips: [
      (Icons.people_outline, 'العائلة'),
      (Icons.home_outlined, 'الإيجار'),
      (Icons.receipt_long_outlined, 'الفواتير'),
    ],
    trustCaption: 'مدفوعاتك محمية ومشفرة، وتقدر تراجع كل تحويل قبل تأكيده',
    trustBrands: [
      SukoonBrand.visa,
      SukoonBrand.mastercard,
      SukoonBrand.paypal,
      SukoonBrand.apple,
    ],
    detailTitle: 'تفاصيل التحويل',
    detailSub: 'راجع المبلغ والمستلم قبل ما يتحرك أي جنيه.',
    ledgerRows: [
      SukoonLedgerRow(
          label: 'المبلغ',
          value: '٤٬٥٠٠ ج.م',
          note: 'بلا رسوم تحويل',
          icon: Icons.payments_outlined,
          emphasis: true),
      SukoonLedgerRow(
          label: 'إلى', value: 'أحمد سامي', icon: Icons.person_outline),
      SukoonLedgerRow(
          label: 'يصل', value: 'في ثوانٍ', icon: Icons.bolt_outlined),
      SukoonLedgerRow(
          label: 'من حساب', value: 'الحساب الرئيسي', icon: Icons.account_balance_outlined),
    ],
    detailButtonLabel: 'مراجعة وتأكيد',
    confirmTitle: 'تأكيد التحويل',
    confirmSub: 'بعد التأكيد التحويل بيتحرك فورًا ومش بيتلغي.',
    confirmLabel: 'أكّد التحويل',
    successTitle: 'وصل التحويل',
    successSub: 'بعتنا إيصال للمستلم، ونسخة ليك في سجل التحويلات.',
    islandLabel: 'تم التحويل بنجاح',
    seedHeroTag: 'sukoon-finance-seed',
  );

  static const health = SukoonHeroFlowConfig(
    mapStyle: SukoonMapStyle.clay,
    appName: 'عافية',
    appTagline: 'مواعيدك الطبية في مكان واحد',
    statusPill: 'موعدك القادم · غدًا ١٠ صباحًا',
    heroTitle: 'كشف أسنان',
    heroSub: 'عيادة النيل · الدور الثالث',
    fromLabel: 'البيت',
    toLabel: 'العيادة',
    objectIcon: Icons.medical_services_outlined,
    question: 'محتاج دكتور إيه؟',
    questionSub: 'اكتب التخصص أو اسم الطبيب أو العرض.',
    hint: 'مثال: طبيب أسنان قريب مني',
    buttonLabel: 'ابحث واحجز',
    buttonIcon: Icons.search_outlined,
    actionLabel: 'مواعيدي',
    chipsCaption: 'تخصصات يكثر حجزها',
    chips: [
      (Icons.favorite_border, 'قلب'),
      (Icons.visibility_outlined, 'عيون'),
      (Icons.child_care_outlined, 'أطفال'),
    ],
    trustCaption: 'أطباء موثّقون، وتقييمات من مرضى حقيقيين بعد كل زيارة',
    trustBrands: [
      SukoonBrand.google,
      SukoonBrand.apple,
      SukoonBrand.whatsapp,
      SukoonBrand.telegram,
    ],
    detailTitle: 'تفاصيل الموعد',
    detailSub: 'كل اللي محتاج تعرفه قبل ما تروح.',
    ledgerRows: [
      SukoonLedgerRow(
          label: 'الموعد',
          value: 'غدًا ١٠ صباحًا',
          note: 'وصل قبلها بعشر دقائق',
          icon: Icons.schedule_outlined,
          emphasis: true),
      SukoonLedgerRow(
          label: 'الطبيب', value: 'د. سارة محمود', icon: Icons.person_outline),
      SukoonLedgerRow(
          label: 'المكان',
          value: 'عيادة النيل · الدور الثالث',
          icon: Icons.place_outlined),
      SukoonLedgerRow(
          label: 'الكشف', value: '٣٠٠ ج.م', icon: Icons.payments_outlined),
    ],
    detailButtonLabel: 'تأكيد الحجز',
    confirmTitle: 'نحجز الموعد؟',
    confirmSub: 'تقدر تلغي أو تأجل مجانًا قبل الموعد بساعتين.',
    confirmLabel: 'أيوه، احجز',
    successTitle: 'اتحجز موعدك',
    successSub: 'هنفكّرك قبل الموعد بيوم، وقبلها بساعة كمان.',
    islandLabel: 'تم حجز الموعد',
    seedHeroTag: 'sukoon-health-seed',
  );

  static const travel = SukoonHeroFlowConfig(
    mapStyle: SukoonMapStyle.night,
    appName: 'رحّال',
    appTagline: 'رحلتك من أول خطوة',
    statusPill: 'إقلاعك بعد ٣ أيام · بوابة ١٢',
    heroTitle: 'ليلة في الأقصر',
    heroSub: 'فندق على النيل · إفطار مشمول',
    fromLabel: 'القاهرة',
    toLabel: 'الأقصر',
    objectIcon: Icons.flight_outlined,
    question: 'رايح فين؟',
    questionSub: 'الصق حجزك أو اكتب مدينة وتاريخًا.',
    hint: 'مدينة أو رابط حجز',
    buttonLabel: 'الصق وخطّط',
    buttonIcon: Icons.map_outlined,
    actionLabel: 'رحلاتي',
    chipsCaption: 'أو ابدأ من وجهة جاهزة',
    chips: [
      (Icons.flight_takeoff_outlined, 'طيران'),
      (Icons.hotel_outlined, 'فنادق'),
      (Icons.directions_car_outlined, 'سيارات'),
    ],
    trustCaption: 'أسعار نهائية بلا مفاجآت، وإلغاء مجاني على أغلب الحجوزات',
    trustBrands: [
      SukoonBrand.google,
      SukoonBrand.visa,
      SukoonBrand.mastercard,
      SukoonBrand.amazon,
    ],
    detailTitle: 'خطة الرحلة',
    detailSub: 'من باب البيت لحد باب الفندق، خطوة خطوة.',
    ledgerRows: [
      SukoonLedgerRow(
          label: 'الإقلاع',
          value: 'الخميس ٧:١٥ صباحًا',
          note: 'بوابة ١٢ · مقعد ١٤أ',
          icon: Icons.flight_takeoff_outlined,
          emphasis: true),
      SukoonLedgerRow(
          label: 'الوصول', value: 'الأقصر ٨:٢٠ صباحًا', icon: Icons.flight_land_outlined),
      SukoonLedgerRow(
          label: 'الإقامة',
          value: 'فندق على النيل · ليلتان',
          icon: Icons.hotel_outlined),
      SukoonLedgerRow(
          label: 'الإجمالي', value: '٦٬٢٠٠ ج.م', icon: Icons.payments_outlined),
    ],
    detailButtonLabel: 'مراجعة وتأكيد',
    confirmTitle: 'نثبّت الرحلة؟',
    confirmSub: 'السعر النهائي شامل كل حاجة، والإلغاء مجاني يومين.',
    confirmLabel: 'ثبّت الرحلة',
    successTitle: 'رحلتك جاهزة',
    successSub: 'بطاقة الصعود والفندق في مكان واحد، وهننبّهك بأي تغيير.',
    islandLabel: 'تم تثبيت الرحلة',
    seedHeroTag: 'sukoon-travel-seed',
  );
}

class SukoonParcelFlowApp extends StatelessWidget {
  const SukoonParcelFlowApp(
      {super.key, this.initialStep = SukoonFlowStep.home, this.state = SukoonFlowState.ready, this.animationProgress});
  final SukoonFlowStep initialStep;
  final SukoonFlowState state;
  final double? animationProgress;
  @override
  Widget build(BuildContext context) => SukoonHeroFlow(
      config: SukoonFlowPresets.parcel,
      initialStep: initialStep,
      state: state,
      animationProgress: animationProgress);
}

class SukoonFinanceFlowApp extends StatelessWidget {
  const SukoonFinanceFlowApp(
      {super.key, this.initialStep = SukoonFlowStep.home, this.state = SukoonFlowState.ready, this.animationProgress});
  final SukoonFlowStep initialStep;
  final SukoonFlowState state;
  final double? animationProgress;
  @override
  Widget build(BuildContext context) => SukoonHeroFlow(
      config: SukoonFlowPresets.finance,
      initialStep: initialStep,
      state: state,
      animationProgress: animationProgress);
}

class SukoonHealthFlowApp extends StatelessWidget {
  const SukoonHealthFlowApp(
      {super.key, this.initialStep = SukoonFlowStep.home, this.state = SukoonFlowState.ready, this.animationProgress});
  final SukoonFlowStep initialStep;
  final SukoonFlowState state;
  final double? animationProgress;
  @override
  Widget build(BuildContext context) => SukoonHeroFlow(
      config: SukoonFlowPresets.health,
      initialStep: initialStep,
      state: state,
      animationProgress: animationProgress);
}

class SukoonTravelFlowApp extends StatelessWidget {
  const SukoonTravelFlowApp(
      {super.key, this.initialStep = SukoonFlowStep.home, this.state = SukoonFlowState.ready, this.animationProgress});
  final SukoonFlowStep initialStep;
  final SukoonFlowState state;
  final double? animationProgress;
  @override
  Widget build(BuildContext context) => SukoonHeroFlow(
      config: SukoonFlowPresets.travel,
      initialStep: initialStep,
      state: state,
      animationProgress: animationProgress);
}

// ------------------------------------------------------------------
// Logo sheet dialog v2: search, detents, morph, multi-select, menu
// ------------------------------------------------------------------

/// Floating logo sheet v2: search filtering, drag between three
/// detents with snap, grid/list morph, multi-select with check
/// seeds, long-press context menu (فتح/تثبيت/حذف), page dots, real
/// brand logos. Show with [showSukoonLogoSheetDialogV2] over the
/// blurred backdrop. [initialDetent] + [dragOffset] freeze a
/// mid-drag pose for goldens.
class SukoonLogoSheetDialogV2 extends StatefulWidget {
  const SukoonLogoSheetDialogV2({
    super.key,
    required this.world,
    required this.title,
    required this.subtitle,
    required this.items,
    this.initialGrid = false,
    this.multiSelect = false,
    this.initialSelected = const <int>{},
    this.initialQuery = '',
    this.initialDetent = 1,
    this.dragOffset = 0,
    this.searchHint = 'دوّر في مساحاتك',
    this.onAdd,
    this.onSelect,
    this.onSelectionChanged,
    this.onConfirmSelection,
    this.onOpen,
    this.onPin,
    this.onDelete,
    this.pageCount = 3,
    this.page = 0,
  });

  final SukoonHueWorld world;
  final String title;
  final String subtitle;
  final List<SukoonWorkspaceItem> items;
  final bool initialGrid;
  final bool multiSelect;
  final Set<int> initialSelected;
  final String initialQuery;

  /// 0 = peek, 1 = half, 2 = full.
  final int initialDetent;

  /// Extra pixels beyond the detent height (mid-drag freeze).
  final double dragOffset;
  final String searchHint;
  final VoidCallback? onAdd;
  final ValueChanged<int>? onSelect;
  final ValueChanged<Set<int>>? onSelectionChanged;
  final ValueChanged<Set<int>>? onConfirmSelection;
  final ValueChanged<int>? onOpen;
  final ValueChanged<int>? onPin;
  final ValueChanged<int>? onDelete;
  final int pageCount;
  final int page;

  /// Detent heights as fractions of screen height.
  static const detentFractions = <double>[0.46, 0.68, 0.88];

  /// Nearest detent index for a height [fraction] — the snap rule.
  static int nearestDetent(double fraction) {
    var best = 0;
    var bestDist = double.infinity;
    for (var i = 0; i < detentFractions.length; i++) {
      final d = (detentFractions[i] - fraction).abs();
      if (d < bestDist) {
        bestDist = d;
        best = i;
      }
    }
    return best;
  }

  /// Pure search filter (name, subtitle, brand labels).
  static List<int> filterIndexes(List<SukoonWorkspaceItem> items, String q) {
    final query = q.trim().toLowerCase();
    if (query.isEmpty) return [for (var i = 0; i < items.length; i++) i];
    return [
      for (var i = 0; i < items.length; i++)
        if (items[i].name.toLowerCase().contains(query) ||
            items[i].subtitle.toLowerCase().contains(query) ||
            items[i].brand.label.toLowerCase().contains(query) ||
            items[i].brand.arabicLabel.contains(query))
          i,
    ];
  }

  @override
  State<SukoonLogoSheetDialogV2> createState() =>
      _SukoonLogoSheetDialogV2State();
}

class _SukoonLogoSheetDialogV2State extends State<SukoonLogoSheetDialogV2> {
  late bool _grid = widget.initialGrid;
  late int _detent = widget.initialDetent.clamp(0, 2);
  late double _dragPx = widget.dragOffset;
  late final Set<int> _selected = {...widget.initialSelected};
  late final TextEditingController _search =
      TextEditingController(text: widget.initialQuery);
  int? _menuIndex;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _tapItem(int i) {
    if (widget.multiSelect) {
      setState(() {
        if (!_selected.remove(i)) _selected.add(i);
      });
      widget.onSelectionChanged?.call({..._selected});
    } else {
      setState(() => _selected
        ..clear()
        ..add(i));
      widget.onSelect?.call(i);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.world;
    final screenH = MediaQuery.sizeOf(context).height;
    final height = (screenH * SukoonLogoSheetDialogV2.detentFractions[_detent] +
            _dragPx)
        .clamp(screenH * 0.34, screenH * 0.94);
    final visible =
        SukoonLogoSheetDialogV2.filterIndexes(widget.items, _search.text);
    return Semantics(
      container: true,
      label: widget.title,
      child: AnimatedContainer(
        duration: _dragPx == 0
            ? const Duration(milliseconds: 280)
            : Duration.zero,
        curve: Curves.easeOutCubic,
        width: 356,
        height: height,
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
        decoration: BoxDecoration(
          color: w.surface,
          borderRadius: _petal,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF000000).withValues(alpha: 0.28),
              blurRadius: 48,
              offset: const Offset(0, 24),
            ),
            BoxShadow(
              color: const Color(0xFF000000).withValues(alpha: 0.12),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Drag handle: three detents with snap.
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onVerticalDragUpdate: (d) =>
                      setState(() => _dragPx -= d.delta.dy),
                  onVerticalDragEnd: (_) {
                    final fraction =
                        (screenH *
                                    SukoonLogoSheetDialogV2
                                        .detentFractions[_detent] +
                                _dragPx) /
                            screenH;
                    setState(() {
                      _detent =
                          SukoonLogoSheetDialogV2.nearestDetent(fraction);
                      _dragPx = 0;
                    });
                  },
                  child: SizedBox(
                    height: 30,
                    child: Center(
                      child: Container(
                        width: 46,
                        height: 5,
                        decoration: BoxDecoration(
                          color: w.muted.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(widget.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: _t(20, FontWeight.w800, w.ink, h: 1.25)),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: w.tint,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text('${visible.length}',
                                    style: _t(12, FontWeight.w800, w.ink, h: 1.2)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(widget.subtitle,
                              style: _t(13, FontWeight.w500, w.muted, h: 1.5)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    _segmented(w),
                    const SizedBox(width: 8),
                    Semantics(
                      button: true,
                      label: 'إضافة',
                      child: Material(
                        color: w.primary,
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: widget.onAdd,
                          child: SizedBox(
                            width: 42,
                            height: 42,
                            child: Icon(Icons.add, size: 22, color: w.onPrimary),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Material(
                  type: MaterialType.transparency,
                  child: TextField(
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                    style: _t(14.5, FontWeight.w500, w.ink, h: 1.5),
                    decoration: InputDecoration(
                      hintText: widget.searchHint,
                      hintStyle: _t(14.5, FontWeight.w400, w.muted, h: 1.5),
                      prefixIcon: Icon(Icons.search, size: 20, color: w.muted),
                      suffixIcon: _search.text.isEmpty
                          ? null
                          : IconButton(
                              icon: Icon(Icons.close, size: 18, color: w.muted),
                              onPressed: () => setState(() => _search.clear()),
                            ),
                      filled: true,
                      fillColor: w.tint.withValues(alpha: 0.55),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 13),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: w.primary, width: 2),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: visible.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.search_off_outlined,
                                  size: 34, color: w.muted),
                              const SizedBox(height: 10),
                              Text('مفيش نتائج لـ«${_search.text}»',
                                  style: _t(15, FontWeight.w700, w.ink, h: 1.4)),
                              Text('جرّب كلمة تانية أو امسح البحث',
                                  style: _t(12.5, FontWeight.w500, w.muted, h: 1.5)),
                            ],
                          ),
                        )
                      : AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          layoutBuilder: (current, previous) => Stack(
                            alignment: Alignment.topCenter,
                            children: [...previous, if (current != null) current],
                          ),
                          transitionBuilder: (child, anim) => FadeTransition(
                            opacity: anim,
                            child: ScaleTransition(
                              scale: Tween<double>(begin: 0.97, end: 1)
                                  .animate(anim),
                              child: child,
                            ),
                          ),
                          child: KeyedSubtree(
                            key: ValueKey(_grid),
                            child: SingleChildScrollView(
                              child: AnimatedSize(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeOutCubic,
                                alignment: Alignment.topCenter,
                                child: _grid
                                    ? _gridView(w, visible)
                                    : _listView(w, visible),
                              ),
                            ),
                          ),
                        ),
                ),
                if (widget.multiSelect) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _selected.isEmpty
                              ? 'اختار مساحة أو أكتر'
                              : 'تم اختيار ${_selected.length}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _t(13.5, FontWeight.w700, w.muted, h: 1.3),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Semantics(
                        button: true,
                        label: 'تأكيد الاختيار',
                        child: Material(
                          color: _selected.isEmpty
                              ? w.muted.withValues(alpha: 0.35)
                              : w.primary,
                          borderRadius: BorderRadius.circular(14),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: _selected.isEmpty
                                ? null
                                : () => widget.onConfirmSelection
                                    ?.call({..._selected}),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 18, vertical: 12),
                              child: Text('تأكيد الاختيار',
                                  style: _t(14.5, FontWeight.w800, w.onPrimary,
                                      h: 1.2)),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < widget.pageCount; i++)
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: i == widget.page ? 18 : 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: i == widget.page
                              ? w.seed
                              : w.muted.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            if (_menuIndex != null) _contextMenu(w, _menuIndex!),
          ],
        ),
      ),
    );
  }

  Widget _contextMenu(SukoonHueWorld w, int i) {
    Widget row(IconData icon, String label, ValueChanged<int>? cb,
        {bool danger = false}) {
      final color = danger ? const Color(0xFFB3261E) : w.ink;
      return Semantics(
        button: true,
        label: label,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              setState(() => _menuIndex = null);
              cb?.call(i);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Icon(icon, size: 19, color: color),
                  const SizedBox(width: 10),
                  Text(label, style: _t(14.5, FontWeight.w700, color, h: 1.25)),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Positioned.fill(
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: () => setState(() => _menuIndex = null),
              child: ColoredBox(
                  color: const Color(0xFF101410).withValues(alpha: 0.18)),
            ),
          ),
          Center(
            child: Container(
              width: 230,
              padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
              decoration: BoxDecoration(
                color: w.surface,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(22),
                  topRight: Radius.circular(8),
                  bottomLeft: Radius.circular(22),
                  bottomRight: Radius.circular(22),
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF000000).withValues(alpha: 0.25),
                    blurRadius: 36,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Text(widget.items[i].name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _t(14, FontWeight.w800, w.muted, h: 1.3)),
                  ),
                  const SizedBox(height: 6),
                  row(Icons.open_in_new_outlined, 'فتح', widget.onOpen),
                  row(Icons.push_pin_outlined, 'تثبيت', widget.onPin),
                  row(Icons.delete_outline, 'حذف', widget.onDelete,
                      danger: true),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _segmented(SukoonHueWorld w) {
    Widget seg(IconData icon, bool grid, String label) {
      final active = _grid == grid;
      return Semantics(
        button: true,
        selected: active,
        label: label,
        child: Material(
          color: active ? w.surface : const Color(0x00000000),
          borderRadius: BorderRadius.circular(999),
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: () => setState(() => _grid = grid),
            child: SizedBox(
              width: 40,
              height: 34,
              child: Icon(icon, size: 18, color: active ? w.ink : w.muted),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: w.tint.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          seg(Icons.grid_view_rounded, true, 'عرض شبكي'),
          seg(Icons.view_list_rounded, false, 'عرض قائمة'),
        ],
      ),
    );
  }

  Widget _tile(SukoonHueWorld w, SukoonBrand brand, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        border: Border.all(color: w.ink.withValues(alpha: 0.08)),
        borderRadius: BorderRadius.circular(14),
      ),
      alignment: Alignment.center,
      child: SukoonBrandIcon(brand, size: size * 0.58),
    );
  }

  Widget _checkSeed(SukoonHueWorld w) => Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(color: w.seed, shape: BoxShape.circle),
        alignment: Alignment.center,
        child: const Icon(Icons.check, size: 14, color: Color(0xFF1D1A10)),
      );

  Widget _listView(SukoonHueWorld w, List<int> visible) {
    return Column(
      children: [
        for (final i in visible)
          Semantics(
            button: true,
            selected: _selected.contains(i),
            label: widget.items[i].name,
            child: Material(
              color: _selected.contains(i)
                  ? w.tint.withValues(alpha: 0.55)
                  : const Color(0x00000000),
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => _tapItem(i),
                onLongPress: () => setState(() => _menuIndex = i),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                  child: Row(
                    children: [
                      _tile(w, widget.items[i].brand, 46),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(widget.items[i].name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: _t(15.5, FontWeight.w800, w.ink, h: 1.25)),
                            Text(widget.items[i].subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: _t(12.5, FontWeight.w500, w.muted, h: 1.4)),
                          ],
                        ),
                      ),
                      if (_selected.contains(i)) _checkSeed(w),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _gridView(SukoonHueWorld w, List<int> visible) {
    return Wrap(
      spacing: 10,
      runSpacing: 14,
      children: [
        for (final i in visible)
          Semantics(
            button: true,
            selected: _selected.contains(i),
            label: widget.items[i].name,
            child: Material(
              color: _selected.contains(i)
                  ? w.tint.withValues(alpha: 0.55)
                  : const Color(0x00000000),
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => _tapItem(i),
                onLongPress: () => setState(() => _menuIndex = i),
                child: SizedBox(
                  width: 92,
                  child: Column(
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          _tile(w, widget.items[i].brand, 54),
                          if (_selected.contains(i))
                            PositionedDirectional(
                              top: -6,
                              end: -6,
                              child: _checkSeed(w),
                            ),
                        ],
                      ),
                      const SizedBox(height: 7),
                      Text(widget.items[i].name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: _t(13, FontWeight.w800, w.ink, h: 1.25)),
                      Text(widget.items[i].subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: _t(11, FontWeight.w500, w.muted, h: 1.35)),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Show [SukoonLogoSheetDialogV2] over a blurred, dimmed backdrop.
/// Returns the confirmed multi-select set, or null if dismissed.
Future<Set<int>?> showSukoonLogoSheetDialogV2(
  BuildContext context, {
  required SukoonHueWorld world,
  required String title,
  required String subtitle,
  required List<SukoonWorkspaceItem> items,
  bool initialGrid = false,
  bool multiSelect = false,
  Set<int> initialSelected = const <int>{},
  String initialQuery = '',
  int initialDetent = 1,
  VoidCallback? onAdd,
  ValueChanged<int>? onSelect,
  ValueChanged<int>? onOpen,
  ValueChanged<int>? onPin,
  ValueChanged<int>? onDelete,
}) {
  return Navigator.of(context).push<Set<int>>(
    PageRouteBuilder<Set<int>>(
      opaque: false,
      barrierDismissible: true,
      barrierColor: const Color(0x00000000),
      transitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (context, animation, secondary) {
        return SukoonBlurredDialogBackdrop(
          onDismiss: () => Navigator.of(context).maybePop(),
          child: FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.96, end: 1).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
              ),
              child: SukoonLogoSheetDialogV2(
                world: world,
                title: title,
                subtitle: subtitle,
                items: items,
                initialGrid: initialGrid,
                multiSelect: multiSelect,
                initialSelected: initialSelected,
                initialQuery: initialQuery,
                initialDetent: initialDetent,
                onAdd: onAdd,
                onSelect: onSelect,
                onOpen: onOpen,
                onPin: onPin,
                onDelete: onDelete,
                onConfirmSelection: (s) => Navigator.of(context).pop(s),
              ),
            ),
          ),
        );
      },
    ),
  );
}

// ------------------------------------------------------------------
// Composition audit v2: measured, stricter, CI-ready
// ------------------------------------------------------------------

/// Marker convention: wrap the ONE primary action in
/// [SukoonPrimaryMarker] and the hero scene in [SukoonHeroMarker];
/// [SukoonCompositionAuditV2.auditTree] then counts/measures them
/// from the real widget tree instead of trusting declarations.
class SukoonPrimaryMarker extends StatelessWidget {
  const SukoonPrimaryMarker({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => child;
}

class SukoonHeroMarker extends StatelessWidget {
  const SukoonHeroMarker({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => child;
}

/// Measured input for audit v2. Pass dominant [colors] only —
/// exclude the micro gold seed and real brand logos, which are
/// allowed accents, not hue families.
class SukoonCompositionInputV2 {
  const SukoonCompositionInputV2({
    this.heroHeight = 348,
    this.screenHeight = 844,
    this.primaryCount = 1,
    this.colors = const <Color>[],
    this.whitespaceRatio = 0.38,
    this.typeSizes = const <double>[32, 25, 16.5, 14.5, 12.5],
    this.inputCount = 1,
    this.chipsCount = 3,
    this.equalCardStack = 0,
    this.hasGradient = false,
    this.hasGlow = false,
    this.emojiIcons = 0,
    this.questionHeadline = true,
    this.trustRowRealLogos = true,
    this.minTapTarget = 48,
  });

  final double heroHeight;
  final double screenHeight;
  final int primaryCount;
  final List<Color> colors;

  /// Fraction of the screen that is breathing room (0..1).
  final double whitespaceRatio;
  final List<double> typeSizes;
  final int inputCount;
  final int chipsCount;
  final int equalCardStack;
  final bool hasGradient;
  final bool hasGlow;
  final int emojiIcons;
  final bool questionHeadline;
  final bool trustRowRealLogos;
  final double minTapTarget;

  double get heroRatio => screenHeight == 0 ? 0 : heroHeight / screenHeight;

  SukoonCompositionInputV2 copyWith({
    double? heroHeight,
    double? screenHeight,
    int? primaryCount,
  }) =>
      SukoonCompositionInputV2(
        heroHeight: heroHeight ?? this.heroHeight,
        screenHeight: screenHeight ?? this.screenHeight,
        primaryCount: primaryCount ?? this.primaryCount,
        colors: colors,
        whitespaceRatio: whitespaceRatio,
        typeSizes: typeSizes,
        inputCount: inputCount,
        chipsCount: chipsCount,
        equalCardStack: equalCardStack,
        hasGradient: hasGradient,
        hasGlow: hasGlow,
        emojiIcons: emojiIcons,
        questionHeadline: questionHeadline,
        trustRowRealLogos: trustRowRealLogos,
        minTapTarget: minTapTarget,
      );

  Map<String, Object?> toJson() => {
        'heroHeight': heroHeight,
        'screenHeight': screenHeight,
        'heroRatio': double.parse(heroRatio.toStringAsFixed(4)),
        'primaryCount': primaryCount,
        'hueFamilies': SukoonCompositionAuditV2.hueFamilies(colors),
        'hueVariance':
            double.parse(SukoonCompositionAuditV2.hueVariance(colors)
                .toStringAsFixed(2)),
        'whitespaceRatio': whitespaceRatio,
        'typeSizes': typeSizes,
        'inputCount': inputCount,
        'chipsCount': chipsCount,
        'equalCardStack': equalCardStack,
        'hasGradient': hasGradient,
        'hasGlow': hasGlow,
        'emojiIcons': emojiIcons,
        'questionHeadline': questionHeadline,
        'trustRowRealLogos': trustRowRealLogos,
        'minTapTarget': minTapTarget,
      };
}

class SukoonCompositionResultV2 {
  const SukoonCompositionResultV2({
    required this.score,
    required this.findings,
    required this.metrics,
  });
  final int score;
  final List<String> findings;
  final Map<String, Object?> metrics;

  /// Stricter than v70 (<=5): v71 gate is <=3.
  bool get passes => score <= 3;

  Map<String, Object?> toJson() => {
        'score': score,
        'passes': passes,
        'findings': findings,
        'metrics': metrics,
      };

  String toJsonString() => jsonEncode(toJson());
}

/// Measured composition guard. Pure [audit] for CI, plus
/// [auditTree] that counts [SukoonPrimaryMarker]s and measures the
/// [SukoonHeroMarker] RenderBox in a live tree.
abstract final class SukoonCompositionAuditV2 {
  /// Hues (degrees) of saturated, non-neutral colors.
  static List<double> _hues(List<Color> colors) {
    final hues = <double>[];
    for (final c in colors) {
      final hsv = HSVColor.fromColor(c);
      if (hsv.saturation >= 0.22 && hsv.value >= 0.12 && hsv.value <= 0.98) {
        hues.add(hsv.hue);
      }
    }
    return hues;
  }

  /// Hue families: clusters separated by more than 35 degrees.
  static int hueFamilies(List<Color> colors) {
    final hues = _hues(colors)..sort();
    if (hues.isEmpty) return 0;
    var families = 1;
    for (var i = 1; i < hues.length; i++) {
      if (hues[i] - hues[i - 1] > 35) families++;
    }
    // Wrap-around: first/last may be the same family (reds).
    if (families > 1 && (hues.first + 360 - hues.last) <= 35) families--;
    return families;
  }

  /// Circular hue variance (degrees^2) of saturated colors.
  static double hueVariance(List<Color> colors) {
    final hues = _hues(colors);
    if (hues.length < 2) return 0;
    var sx = 0.0, sy = 0.0;
    for (final h in hues) {
      final r = h * math.pi / 180;
      sx += math.cos(r);
      sy += math.sin(r);
    }
    final meanResultant = math.sqrt(sx * sx + sy * sy) / hues.length;
    if (meanResultant <= 0) return 180 * 180;
    final sd = math.sqrt(-2 * math.log(meanResultant)) * 180 / math.pi;
    return sd * sd;
  }

  /// Largest/smallest type size — hierarchy must be visible.
  static double typeScaleRatio(List<double> sizes) {
    if (sizes.length < 2) return 1;
    final sorted = [...sizes]..sort();
    return sorted.last / sorted.first;
  }

  /// Build an input from measured sizes (e.g. from RenderBoxes).
  static SukoonCompositionInputV2 measureFromSizes({
    required Size heroSize,
    required Size screenSize,
    int primaryCount = 1,
    List<Color> colors = const <Color>[],
    double whitespaceRatio = 0.38,
    List<double> typeSizes = const <double>[32, 25, 16.5, 14.5, 12.5],
    int inputCount = 1,
    int chipsCount = 3,
    int equalCardStack = 0,
    bool hasGradient = false,
    bool hasGlow = false,
    int emojiIcons = 0,
    bool questionHeadline = true,
    bool trustRowRealLogos = true,
    double minTapTarget = 48,
  }) =>
      SukoonCompositionInputV2(
        heroHeight: heroSize.height,
        screenHeight: screenSize.height,
        primaryCount: primaryCount,
        colors: colors,
        whitespaceRatio: whitespaceRatio,
        typeSizes: typeSizes,
        inputCount: inputCount,
        chipsCount: chipsCount,
        equalCardStack: equalCardStack,
        hasGradient: hasGradient,
        hasGlow: hasGlow,
        emojiIcons: emojiIcons,
        questionHeadline: questionHeadline,
        trustRowRealLogos: trustRowRealLogos,
        minTapTarget: minTapTarget,
      );

  /// Count [SukoonPrimaryMarker]s under [root] in the element tree.
  static int countPrimaryActionsInTree(Element root) {
    var count = 0;
    void visit(Element e) {
      if (e.widget is SukoonPrimaryMarker) count++;
      e.visitChildren(visit);
    }

    visit(root);
    return count;
  }

  /// Height of the first [SukoonHeroMarker] RenderBox, if laid out.
  static double? heroHeightInTree(Element root) {
    double? height;
    void visit(Element e) {
      if (height != null) return;
      if (e.widget is SukoonHeroMarker) {
        final ro = e.renderObject;
        if (ro is RenderBox && ro.hasSize) height = ro.size.height;
        return;
      }
      e.visitChildren(visit);
    }

    visit(root);
    return height;
  }

  /// Audit a live tree: primary count and hero height are measured
  /// from markers; the rest comes from [base].
  static SukoonCompositionResultV2 auditTree(
    BuildContext context, {
    SukoonCompositionInputV2 base = const SukoonCompositionInputV2(),
  }) {
    final element = context as Element;
    final primaries = countPrimaryActionsInTree(element);
    final heroH = heroHeightInTree(element);
    final screenH = MediaQuery.sizeOf(context).height;
    return audit(base.copyWith(
      primaryCount: primaries,
      heroHeight: heroH ?? base.heroHeight,
      screenHeight: screenH,
    ));
  }

  static SukoonCompositionResultV2 audit(SukoonCompositionInputV2 i) {
    var score = 0;
    final findings = <String>[];
    void hit(int pts, String msg) {
      score += pts;
      findings.add(msg);
    }

    if (i.primaryCount != 1) {
      hit(4, 'إجراء أساسي واحد فقط، وجدنا ${i.primaryCount}');
    }
    if (i.heroRatio < 0.32 || i.heroRatio > 0.52) {
      hit(3,
          'نسبة البطل ${(i.heroRatio * 100).round()}٪ خارج ٣٢–٥٢٪ من الشاشة');
    }
    final families = hueFamilies(i.colors);
    if (families > 1) {
      hit(4, 'أكثر من عائلة لونية واحدة ($families عائلات)');
    }
    if (i.whitespaceRatio < 0.18) {
      hit(2, 'مساحة تنفس قليلة (${(i.whitespaceRatio * 100).round()}٪)');
    } else if (i.whitespaceRatio > 0.70) {
      hit(1, 'فراغ زائد بلا محتوى (${(i.whitespaceRatio * 100).round()}٪)');
    }
    final ratio = typeScaleRatio(i.typeSizes);
    if (ratio < 1.6) {
      hit(2, 'تسلسل خطي مسطح (نسبة ${ratio.toStringAsFixed(2)})');
    } else if (ratio > 4.2) {
      hit(1, 'قفزة خطية مبالغ فيها (نسبة ${ratio.toStringAsFixed(2)})');
    }
    if (i.inputCount > 1) hit(2, 'أكثر من حقل إدخال واحد (${i.inputCount})');
    if (i.chipsCount > 4) hit(1, 'شرائح ثانوية كتير (${i.chipsCount})');
    if (i.equalCardStack >= 3) hit(3, 'كومة بطاقات متساوية');
    if (i.hasGradient) hit(3, 'تدرّج لوني');
    if (i.hasGlow) hit(3, 'توهّج');
    if (i.emojiIcons > 0) hit(2, 'إيموجي كأيقونات');
    if (!i.questionHeadline) hit(2, 'لا عنوان سؤال بشري كبير');
    if (!i.trustRowRealLogos) hit(1, 'صف ثقة بلا شعارات حقيقية');
    if (i.minTapTarget < 44) {
      hit(2, 'هدف لمس أصغر من ٤٤ (${i.minTapTarget.round()})');
    }
    return SukoonCompositionResultV2(
      score: score,
      findings: findings,
      metrics: i.toJson(),
    );
  }
}
