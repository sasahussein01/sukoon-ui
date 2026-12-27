// Sukoon UI v70 — composition system (Hero Composer).
//
// Learned from studying Peek (plhery/peek-delivery-tracker, reference
// inspiration only; no assets, code, branding or layout copied):
// one warm hue world, a tinted hero scene with a real spatial
// illustration and route arc, a status pill, one big human question,
// one input, ONE saturated primary button, a quiet trust row, and
// hierarchy by size and whitespace instead of equal card stacks.
// Re-expressed in Sukoon identity: sage/ivory, gold seed micro,
// petal corner, Arabic RTL first, solid calm surfaces, no glow,
// no gradients, no emoji icons.
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';

import '../../icons.dart';
import '../../ink_well.dart';
import '../../input_border.dart';
import '../../input_decorator.dart';
import '../../material.dart';
import '../../text_field.dart';
import '../foundation/sukoon_brand_icons.dart';

/// A one-hue world: tinted hero surface + saturated primary from the
/// same hue family, black/ink text on the tint, quiet background.
class SukoonHueWorld {
  const SukoonHueWorld({
    required this.name,
    required this.background,
    required this.tint,
    required this.tintDeep,
    required this.primary,
    required this.onPrimary,
    required this.ink,
    required this.muted,
    required this.surface,
    this.seed = const Color(0xFFC9A227),
    this.dark = false,
  });

  final String name;
  final Color background;
  final Color tint;
  final Color tintDeep;
  final Color primary;
  final Color onPrimary;
  final Color ink;
  final Color muted;
  final Color surface;
  final Color seed;
  final bool dark;

  /// Warm sand/amber world (the Peek-grade warmth, Sukoon seed).
  static const sand = SukoonHueWorld(
    name: 'sand',
    background: Color(0xFFFBF7EE),
    tint: Color(0xFFF6E2A4),
    tintDeep: Color(0xFFE8CD7E),
    primary: Color(0xFFF0C33C),
    onPrimary: Color(0xFF1D1A10),
    ink: Color(0xFF201D12),
    muted: Color(0xFF6E6752),
    surface: Color(0xFFFFFFFF),
  );

  /// Sage world — Sukoon's home hue.
  static const sage = SukoonHueWorld(
    name: 'sage',
    background: Color(0xFFF7F5EE),
    tint: Color(0xFFDDE8D6),
    tintDeep: Color(0xFFB9CFA9),
    primary: Color(0xFF4F6B4C),
    onPrimary: Color(0xFFFFFFFF),
    ink: Color(0xFF1C241B),
    muted: Color(0xFF5F6B5C),
    surface: Color(0xFFFFFFFF),
  );

  /// Clay world — warm terracotta, still calm.
  static const clay = SukoonHueWorld(
    name: 'clay',
    background: Color(0xFFFBF4EE),
    tint: Color(0xFFF3D8C4),
    tintDeep: Color(0xFFE3B894),
    primary: Color(0xFFB85C33),
    onPrimary: Color(0xFFFFFFFF),
    ink: Color(0xFF271A12),
    muted: Color(0xFF7A6355),
    surface: Color(0xFFFFFFFF),
  );

  /// Deep sage night world.
  static const nightSage = SukoonHueWorld(
    name: 'nightSage',
    background: Color(0xFF121713),
    tint: Color(0xFF22301F),
    tintDeep: Color(0xFF31452C),
    primary: Color(0xFFA9C49B),
    onPrimary: Color(0xFF14200F),
    ink: Color(0xFFF1EEE2),
    muted: Color(0xFFA9B3A2),
    surface: Color(0xFF1C231C),
    dark: true,
  );

  static const all = <SukoonHueWorld>[sand, sage, clay, nightSage];

  /// WCAG contrast ratio between two colors.
  static double contrast(Color a, Color b) {
    double lum(Color c) {
      double ch(double v) =>
          v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4) as double;
      return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
    }

    final la = lum(a), lb = lum(b);
    final hi = math.max(la, lb), lo = math.min(la, lb);
    return (hi + 0.05) / (lo + 0.05);
  }

  bool get inkOnTintAA => contrast(ink, tint) >= 4.5;
  bool get onPrimaryAA => contrast(onPrimary, primary) >= 4.5;
}

TextStyle _t(double size, FontWeight w, Color c, {double h = 1.35}) =>
    TextStyle(
      fontFamily: 'SukoonArabic',
      fontSize: size,
      fontWeight: w,
      color: c,
      height: h,
      decoration: TextDecoration.none,
    );

/// Tinted hero scene: app row, status pill, painted calm map with a
/// route arc between two labeled endpoints and a seed object, hero
/// title block, and an original stamp-like corner mark.
class SukoonHeroScene extends StatelessWidget {
  const SukoonHeroScene({
    super.key,
    required this.world,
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
    this.height = 348,
  });

  final SukoonHueWorld world;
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
  final double height;

  @override
  Widget build(BuildContext context) {
    final w = world;
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: w.tint,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
          topLeft: Radius.circular(28),
          topRight: Radius.circular(10),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _ScenePainter(w)),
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
                          topRight: Radius.circular(12),
                          bottomLeft: Radius.circular(12),
                          bottomRight: Radius.circular(4),
                        ),
                      ),
                      child: Icon(objectIcon, size: 20, color: w.onPrimary),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(appName, style: _t(17, FontWeight.w800, w.ink, h: 1.2)),
                          Text(appTagline, style: _t(12, FontWeight.w500, w.muted, h: 1.3)),
                        ],
                      ),
                    ),
                    if (actionLabel != null)
                      Material(
                        color: w.surface.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: onAction,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                            child: Text(actionLabel!,
                                style: _t(14, FontWeight.w700, w.ink, h: 1.2)),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: w.ink.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                              color: w.seed, shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 7),
                        Flexible(
                          child: Text(statusPill,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: _t(12.5, FontWeight.w600, w.ink, h: 1.3)),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                // Endpoint labels sit over the painted arc ends.
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _endpoint(w, fromLabel),
                    _endpoint(w, toLabel),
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
                          Text(heroTitle,
                              style: _t(25, FontWeight.w800, w.ink, h: 1.25)),
                          const SizedBox(height: 2),
                          Text(heroSub,
                              style: _t(13.5, FontWeight.w500, w.muted, h: 1.5)),
                        ],
                      ),
                    ),
                    _Stamp(world: w, label: stampLabel),
                  ],
                ),
              ],
            ),
          ),
        ],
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

class _Stamp extends StatelessWidget {
  const _Stamp({required this.world, required this.label});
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
              decoration:
                  BoxDecoration(color: world.seed, shape: BoxShape.circle),
            ),
          ],
        ),
      ),
    );
  }
}

/// Calm painted map: soft land masses, a dotted route arc, endpoint
/// rings and a seed object. Original drawing, no copied artwork.
class _ScenePainter extends CustomPainter {
  _ScenePainter(this.w);
  final SukoonHueWorld w;

  @override
  void paint(Canvas canvas, Size size) {
    final land = Paint()..color = w.tintDeep.withValues(alpha: 0.38);
    // Two soft land masses (abstract continents).
    final p1 = Path()
      ..moveTo(size.width * 0.02, size.height * 0.52)
      ..quadraticBezierTo(size.width * 0.10, size.height * 0.30,
          size.width * 0.34, size.height * 0.34)
      ..quadraticBezierTo(size.width * 0.52, size.height * 0.38,
          size.width * 0.46, size.height * 0.58)
      ..quadraticBezierTo(size.width * 0.40, size.height * 0.80,
          size.width * 0.20, size.height * 0.82)
      ..quadraticBezierTo(size.width * 0.04, size.height * 0.80,
          size.width * 0.02, size.height * 0.52)
      ..close();
    final p2 = Path()
      ..moveTo(size.width * 0.58, size.height * 0.36)
      ..quadraticBezierTo(size.width * 0.82, size.height * 0.26,
          size.width * 0.98, size.height * 0.44)
      ..quadraticBezierTo(size.width * 1.0, size.height * 0.66,
          size.width * 0.84, size.height * 0.74)
      ..quadraticBezierTo(size.width * 0.64, size.height * 0.78,
          size.width * 0.58, size.height * 0.36)
      ..close();
    canvas.drawPath(p1, land);
    canvas.drawPath(p2, land);

    // Route arc (RTL: starts right, ends left visually is fine either
    // way; endpoints are labeled by the widget row below).
    final start = Offset(size.width * 0.80, size.height * 0.52);
    final end = Offset(size.width * 0.22, size.height * 0.46);
    final ctrl = Offset(size.width * 0.52, size.height * 0.24);
    final arc = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(ctrl.dx, ctrl.dy, end.dx, end.dy);
    final route = Paint()
      ..color = w.ink.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    // Dashed arc.
    for (final m in arc.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        final seg = m.extractPath(d, math.min(d + 7, m.length));
        canvas.drawPath(seg, route);
        d += 13;
      }
    }
    // Endpoint rings.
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
    // Seed object near the destination: a small petal parcel.
    final box = Rect.fromCenter(
        center: Offset(size.width * 0.13, size.height * 0.42),
        width: 44,
        height: 38);
    final parcel = Paint()..color = w.ink.withValues(alpha: 0.82);
    canvas.drawRRect(
        RRect.fromRectAndCorners(box,
            topLeft: const Radius.circular(10),
            topRight: const Radius.circular(10),
            bottomLeft: const Radius.circular(10),
            bottomRight: const Radius.circular(3)),
        parcel);
    final flap = Paint()
      ..color = w.tint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawLine(Offset(box.left + 4, box.top + 12),
        Offset(box.right - 4, box.top + 12), flap);
    canvas.drawCircle(box.center + const Offset(0, 6), 3.4,
        Paint()..color = w.seed);
  }

  @override
  bool shouldRepaint(_ScenePainter old) => old.w != w;
}

/// One big human question + one-line sub + single input + ONE
/// saturated primary button + quiet secondary chips.
class SukoonQuestionComposer extends StatefulWidget {
  const SukoonQuestionComposer({
    super.key,
    required this.world,
    required this.question,
    required this.sub,
    required this.hint,
    required this.buttonLabel,
    this.buttonIcon = Icons.content_paste_outlined,
    this.onSubmit,
    this.chips = const <(IconData, String)>[],
    this.chipsCaption,
  });

  final SukoonHueWorld world;
  final String question;
  final String sub;
  final String hint;
  final String buttonLabel;
  final IconData buttonIcon;
  final ValueChanged<String>? onSubmit;
  final List<(IconData, String)> chips;
  final String? chipsCaption;

  @override
  State<SukoonQuestionComposer> createState() =>
      _SukoonQuestionComposerState();
}

class _SukoonQuestionComposerState extends State<SukoonQuestionComposer> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.world;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.question,
            textAlign: TextAlign.center,
            style: _t(32, FontWeight.w800, w.ink, h: 1.3)),
        const SizedBox(height: 6),
        Text(widget.sub,
            textAlign: TextAlign.center,
            style: _t(14.5, FontWeight.w500, w.muted, h: 1.6)),
        const SizedBox(height: 22),
        Material(
          type: MaterialType.transparency,
          child: TextField(
          controller: _controller,
          style: _t(15, FontWeight.w500, w.ink, h: 1.5),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: _t(15, FontWeight.w400, w.muted, h: 1.5),
            filled: true,
            fillColor: w.surface,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(color: w.primary, width: 2),
            ),
          ),
            onSubmitted: (v) => widget.onSubmit?.call(v),
          ),
        ),
        const SizedBox(height: 12),
        Semantics(
          button: true,
          label: widget.buttonLabel,
          child: Material(
            color: w.primary,
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => widget.onSubmit?.call(_controller.text),
              child: SizedBox(
                height: 58,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(widget.buttonIcon, size: 20, color: w.onPrimary),
                    const SizedBox(width: 9),
                    Text(widget.buttonLabel,
                        style: _t(16.5, FontWeight.w800, w.onPrimary, h: 1.2)),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (widget.chips.isNotEmpty) ...[
          const SizedBox(height: 18),
          if (widget.chipsCaption != null)
            Text(widget.chipsCaption!,
                textAlign: TextAlign.center,
                style: _t(12.5, FontWeight.w500, w.muted, h: 1.5)),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (icon, label) in widget.chips)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(
                    color: w.surface,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 16, color: w.ink),
                      const SizedBox(width: 7),
                      Text(label, style: _t(13.5, FontWeight.w700, w.ink, h: 1.2)),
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

/// Quiet trust row: one honest caption + real brand logos.
class SukoonTrustRow extends StatelessWidget {
  const SukoonTrustRow({
    super.key,
    required this.world,
    required this.caption,
    required this.brands,
  });

  final SukoonHueWorld world;
  final String caption;
  final List<SukoonBrand> brands;

  @override
  Widget build(BuildContext context) {
    final w = world;
    return Column(
      children: [
        Text(caption,
            textAlign: TextAlign.center,
            style: _t(12.5, FontWeight.w500, w.muted, h: 1.6)),
        const SizedBox(height: 14),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 22,
          runSpacing: 10,
          children: [
            for (final b in brands)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SukoonBrandIcon(b, size: 20),
                  const SizedBox(width: 6),
                  Text(b.label, style: _t(13, FontWeight.w700, w.ink, h: 1.2)),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

/// One-liner flagship home: hero scene + question composer + trust
/// row. This is the composition an agent should reach for first.
class SukoonHeroApp extends StatelessWidget {
  const SukoonHeroApp({
    super.key,
    required this.world,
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
    this.stampLabel = 'سكون',
    this.actionLabel,
    this.onAction,
    this.onSubmit,
    this.chips = const <(IconData, String)>[],
    this.chipsCaption,
    this.trustCaption,
    this.trustBrands = const <SukoonBrand>[],
  });

  final SukoonHueWorld world;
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
  final String stampLabel;
  final String? actionLabel;
  final VoidCallback? onAction;
  final ValueChanged<String>? onSubmit;
  final List<(IconData, String)> chips;
  final String? chipsCaption;
  final String? trustCaption;
  final List<SukoonBrand> trustBrands;

  @override
  Widget build(BuildContext context) {
    final w = world;
    return ColoredBox(
      color: w.background,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
          children: [
            SukoonHeroScene(
              world: w,
              appName: appName,
              appTagline: appTagline,
              statusPill: statusPill,
              heroTitle: heroTitle,
              heroSub: heroSub,
              fromLabel: fromLabel,
              toLabel: toLabel,
              objectIcon: objectIcon,
              stampLabel: stampLabel,
              actionLabel: actionLabel,
              onAction: onAction,
            ),
            const SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: SukoonQuestionComposer(
                world: w,
                question: question,
                sub: questionSub,
                hint: hint,
                buttonLabel: buttonLabel,
                buttonIcon: buttonIcon,
                onSubmit: onSubmit,
                chips: chips,
                chipsCaption: chipsCaption,
              ),
            ),
            if (trustCaption != null && trustBrands.isNotEmpty) ...[
              const SizedBox(height: 34),
              SukoonTrustRow(
                  world: w, caption: trustCaption!, brands: trustBrands),
            ],
          ],
        ),
      ),
    );
  }
}

/// Composition guard: the measurable half of "not slop".
class SukoonCompositionInput {
  const SukoonCompositionInput({
    this.primaryActions = 1,
    this.heroRatio = 0.42,
    this.hueFamilies = 1,
    this.equalCardStack = 0,
    this.hasGradient = false,
    this.hasGlow = false,
    this.emojiIcons = 0,
    this.questionHeadline = true,
    this.trustRowRealLogos = true,
  });

  final int primaryActions;
  final double heroRatio;
  final int hueFamilies;
  final int equalCardStack;
  final bool hasGradient;
  final bool hasGlow;
  final int emojiIcons;
  final bool questionHeadline;
  final bool trustRowRealLogos;
}

class SukoonCompositionResult {
  const SukoonCompositionResult(this.score, this.findings);
  final int score;
  final List<String> findings;
  bool get passes => score <= 5;
}

abstract final class SukoonCompositionAudit {
  static SukoonCompositionResult audit(SukoonCompositionInput i) {
    var score = 0;
    final findings = <String>[];
    void hit(int pts, String msg) {
      score += pts;
      findings.add(msg);
    }

    if (i.primaryActions != 1) {
      hit(3, 'إجراء أساسي واحد فقط، وجدنا ${i.primaryActions}');
    }
    if (i.heroRatio < 0.3 || i.heroRatio > 0.55) {
      hit(2, 'نسبة البطل خارج ٣٠–٥٥٪ من الشاشة');
    }
    if (i.hueFamilies > 1) hit(3, 'أكثر من عائلة لونية واحدة');
    if (i.equalCardStack >= 3) hit(3, 'كومة بطاقات متساوية');
    if (i.hasGradient) hit(2, 'تدرّج لوني');
    if (i.hasGlow) hit(2, 'توهّج');
    if (i.emojiIcons > 0) hit(2, 'إيموجي كأيقونات');
    if (!i.questionHeadline) hit(1, 'لا عنوان سؤال بشري كبير');
    if (!i.trustRowRealLogos) hit(1, 'صف ثقة بلا شعارات حقيقية');
    return SukoonCompositionResult(score, findings);
  }
}

/// One workspace/logo row in [SukoonLogoSheetDialog].
class SukoonWorkspaceItem {
  const SukoonWorkspaceItem({
    required this.brand,
    required this.name,
    required this.subtitle,
  });
  final SukoonBrand brand;
  final String name;
  final String subtitle;
}

/// Floating logo sheet dialog: soft deep shadow, petal corners,
/// title + subtitle, segmented grid/list toggle, add button, count
/// badge, real brand logos in rounded tiles, page dots. Show it with
/// [showSukoonLogoSheetDialog] over a blurred, dimmed background
/// (functional glass: blur only because it floats over real content).
class SukoonLogoSheetDialog extends StatefulWidget {
  const SukoonLogoSheetDialog({
    super.key,
    required this.world,
    required this.title,
    required this.subtitle,
    required this.items,
    this.initialGrid = false,
    this.onAdd,
    this.onSelect,
    this.pageCount = 3,
    this.page = 0,
  });

  final SukoonHueWorld world;
  final String title;
  final String subtitle;
  final List<SukoonWorkspaceItem> items;
  final bool initialGrid;
  final VoidCallback? onAdd;
  final ValueChanged<int>? onSelect;
  final int pageCount;
  final int page;

  @override
  State<SukoonLogoSheetDialog> createState() => _SukoonLogoSheetDialogState();
}

class _SukoonLogoSheetDialogState extends State<SukoonLogoSheetDialog> {
  late bool _grid = widget.initialGrid;
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final w = widget.world;
    return Semantics(
      container: true,
      label: widget.title,
      child: Container(
        width: 342,
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        decoration: BoxDecoration(
          color: w.surface,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
            bottomLeft: Radius.circular(28),
            bottomRight: Radius.circular(10),
          ),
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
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
                            child: Text('${widget.items.length}',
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
            const SizedBox(height: 16),
            if (_grid) _gridView(w) else _listView(w),
            const SizedBox(height: 16),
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
              child: Icon(icon,
                  size: 18, color: active ? w.ink : w.muted),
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

  Widget _listView(SukoonHueWorld w) {
    return Column(
      children: [
        for (var i = 0; i < widget.items.length; i++)
          Semantics(
            button: true,
            selected: _selected == i,
            label: widget.items[i].name,
            child: Material(
              color: _selected == i
                  ? w.tint.withValues(alpha: 0.55)
                  : const Color(0x00000000),
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () {
                  setState(() => _selected = i);
                  widget.onSelect?.call(i);
                },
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
                      if (_selected == i)
                        Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                              color: w.seed, shape: BoxShape.circle),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _gridView(SukoonHueWorld w) {
    return Wrap(
      spacing: 10,
      runSpacing: 14,
      children: [
        for (var i = 0; i < widget.items.length; i++)
          Semantics(
            button: true,
            selected: _selected == i,
            label: widget.items[i].name,
            child: Material(
              color: _selected == i
                  ? w.tint.withValues(alpha: 0.55)
                  : const Color(0x00000000),
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () {
                  setState(() => _selected = i);
                  widget.onSelect?.call(i);
                },
                child: SizedBox(
                  width: 92,
                  child: Column(
                    children: [
                      _tile(w, widget.items[i].brand, 54),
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

/// Blurred, dimmed backdrop + floating dialog. Blur is functional
/// glass: it exists only because the dialog floats over real content.
class SukoonBlurredDialogBackdrop extends StatelessWidget {
  const SukoonBlurredDialogBackdrop({
    super.key,
    required this.child,
    this.onDismiss,
    this.blur = 18,
    this.dim = 0.32,
  });

  final Widget child;
  final VoidCallback? onDismiss;
  final double blur;
  final double dim;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: onDismiss,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
              child: ColoredBox(
                color: const Color(0xFF101410).withValues(alpha: dim),
              ),
            ),
          ),
        ),
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: child,
          ),
        ),
      ],
    );
  }
}

/// Show [SukoonLogoSheetDialog] over the current screen with real
/// backdrop blur and a calm scale/fade entrance. Tap outside or
/// press back to dismiss.
Future<void> showSukoonLogoSheetDialog(
  BuildContext context, {
  required SukoonHueWorld world,
  required String title,
  required String subtitle,
  required List<SukoonWorkspaceItem> items,
  bool initialGrid = false,
  VoidCallback? onAdd,
  ValueChanged<int>? onSelect,
}) {
  return Navigator.of(context).push(
    PageRouteBuilder<void>(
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
              child: SukoonLogoSheetDialog(
                world: world,
                title: title,
                subtitle: subtitle,
                items: items,
                initialGrid: initialGrid,
                onAdd: onAdd,
                onSelect: onSelect,
              ),
            ),
          ),
        );
      },
    ),
  );
}
