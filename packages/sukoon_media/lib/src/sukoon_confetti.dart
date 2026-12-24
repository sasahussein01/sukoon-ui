// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon Confetti: seed-and-petal celebration particles over the
// `confetti` package. Particles are drawn as Sukoon seeds (a teardrop
// with the golden seed point) and petals, in the active Sukoon palette,
// bursting gently upward — calm celebration, not a party cannon.
//
//   final celebration = SukoonConfettiController();
//   Stack(children: [page, SukoonConfettiOverlay(controller: celebration)])
//   celebration.celebrate(); // e.g. after a successful payment

import 'dart:math' as math;

import 'package:confetti/confetti.dart' as confetti_pkg;
import 'package:sukoon_ui/sukoon_ui.dart';

/// إعدادات الاحتفال — pure, unit-testable celebration configuration.
///
/// All values are validated/clamped into the ranges the underlying
/// `confetti` package asserts on, so a bad config can never crash a
/// celebration.
class SukoonConfettiConfig {
  const SukoonConfettiConfig({
    this.particles = 24,
    this.duration = const Duration(milliseconds: 1600),
    this.emissionFrequency = 0.06,
    this.maxBlastForce = 16,
    this.minBlastForce = 6,
    this.gravity = 0.14,
    this.particleDrag = 0.06,
    this.colors,
    this.explosive = false,
  });

  /// احتفال هادئ — the default calm Sukoon celebration.
  static const SukoonConfettiConfig calm = SukoonConfettiConfig();

  /// احتفال كبير — for milestones (first payment, level up, …).
  static const SukoonConfettiConfig grand = SukoonConfettiConfig(
    particles: 48,
    duration: Duration(milliseconds: 2600),
    emissionFrequency: 0.09,
    maxBlastForce: 24,
    minBlastForce: 9,
    explosive: true,
  );

  /// Particles per emission burst.
  final int particles;

  /// How long particles keep emitting.
  final Duration duration;

  /// Emission probability per frame, 0..1.
  final double emissionFrequency;

  /// Strongest / weakest launch force (max must exceed min).
  final double maxBlastForce;
  final double minBlastForce;

  /// Fall speed, 0..1 (lower = floatier petals).
  final double gravity;

  /// Air drag, 0..1.
  final double particleDrag;

  /// Particle colors; null = derive from the active Sukoon theme.
  final List<Color>? colors;

  /// Burst in every direction instead of a gentle upward fountain.
  final bool explosive;

  /// Clamped copy that always satisfies the plugin's asserts.
  SukoonConfettiConfig sanitized() {
    final double minForce = minBlastForce.clamp(0.5, 60).toDouble();
    double maxForce = maxBlastForce.clamp(0.5, 80).toDouble();
    if (maxForce <= minForce) maxForce = minForce + 1;
    return SukoonConfettiConfig(
      particles: particles.clamp(1, 200),
      duration: duration <= Duration.zero
          ? const Duration(milliseconds: 800)
          : duration,
      emissionFrequency: emissionFrequency.clamp(0.001, 1).toDouble(),
      maxBlastForce: maxForce,
      minBlastForce: minForce,
      gravity: gravity.clamp(0, 1).toDouble(),
      particleDrag: particleDrag.clamp(0, 1).toDouble(),
      colors: colors,
      explosive: explosive,
    );
  }

  /// ألوان سكون الافتراضية — palette derived from a [ColorScheme]:
  /// primary, golden seed, tertiary and their containers.
  List<Color> resolveColors(ColorScheme scheme, {required bool dark}) {
    if (colors != null && colors!.isNotEmpty) return colors!;
    return <Color>[
      scheme.primary,
      dark ? SukoonColors.darkSeed : SukoonColors.lightSeed,
      scheme.tertiary,
      scheme.primaryContainer,
      scheme.secondary,
    ];
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonConfettiConfig &&
      other.particles == particles &&
      other.duration == duration &&
      other.emissionFrequency == emissionFrequency &&
      other.maxBlastForce == maxBlastForce &&
      other.minBlastForce == minBlastForce &&
      other.gravity == gravity &&
      other.particleDrag == particleDrag &&
      other.explosive == explosive;

  @override
  int get hashCode => Object.hash(
    particles,
    duration,
    emissionFrequency,
    maxBlastForce,
    minBlastForce,
    gravity,
    particleDrag,
    explosive,
  );
}

/// شكل البذرة — the Sukoon seed particle path: a teardrop petal with the
/// pointed seed corner, drawn inside [size]. Pure geometry (unit-tested
/// for non-empty bounds).
Path sukoonSeedParticlePath(Size size) {
  final double w = size.width;
  final double h = size.height;
  final Path path = Path()
    ..moveTo(w * 0.5, 0)
    ..quadraticBezierTo(w, h * 0.35, w * 0.82, h * 0.78)
    ..quadraticBezierTo(w * 0.68, h, w * 0.5, h)
    ..quadraticBezierTo(w * 0.32, h, w * 0.18, h * 0.78)
    ..quadraticBezierTo(0, h * 0.35, w * 0.5, 0)
    ..close();
  return path;
}

/// متحكّم الاحتفال — owns the underlying confetti controller; call
/// [celebrate] from anywhere (button, payment success, island action).
///
/// Dispose it with the owning widget. Celebrating after dispose, or
/// before the overlay is mounted, is a safe no-op.
class SukoonConfettiController extends ChangeNotifier {
  SukoonConfettiController({this.config = SukoonConfettiConfig.calm})
    : _inner = confetti_pkg.ConfettiController(
        duration: config.sanitized().duration,
      );

  /// The celebration configuration (sanitized before use).
  final SukoonConfettiConfig config;

  final confetti_pkg.ConfettiController _inner;
  bool _disposed = false;

  /// The raw plugin controller, for advanced use.
  confetti_pkg.ConfettiController get raw => _inner;

  /// Whether particles are currently emitting.
  bool get isCelebrating =>
      !_disposed &&
      _inner.state == confetti_pkg.ConfettiControllerState.playing;

  /// احتفل — burst seed-and-petal particles. Safe to call repeatedly;
  /// each call restarts the emission window.
  void celebrate() {
    if (_disposed) return;
    try {
      _inner
        ..duration = config.sanitized().duration
        ..play();
    } catch (_) {
      // Graceful failure: a celebration must never break the flow.
    }
    notifyListeners();
  }

  /// أوقف الاحتفال — stop emitting (particles already out keep falling,
  /// unless [clear] removes them immediately).
  void stop({bool clear = false}) {
    if (_disposed) return;
    try {
      _inner.stop(clearAllParticles: clear);
    } catch (_) {
      // See celebrate().
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _inner.dispose();
    super.dispose();
  }
}

/// طبقة الاحتفال — full-screen, touch-transparent celebration overlay.
///
/// Place it as the top child of a [Stack] (or use
/// [SukoonCelebration.celebrate] for a one-shot overlay with no setup).
/// Honours reduced-motion: with animations disabled it renders nothing.
class SukoonConfettiOverlay extends StatelessWidget {
  const SukoonConfettiOverlay({
    super.key,
    required this.controller,
    this.alignment = Alignment.topCenter,
  });

  final SukoonConfettiController controller;

  /// Where particles fountain from (top-center by default, so seeds rain
  /// down over the content like petals).
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return const SizedBox.shrink();
    }
    final SukoonConfettiConfig config = controller.config.sanitized();
    final ColorScheme scheme = context.colors;
    return IgnorePointer(
      child: Align(
        alignment: alignment,
        child: confetti_pkg.ConfettiWidget(
          confettiController: controller.raw,
          blastDirectionality: config.explosive
              ? confetti_pkg.BlastDirectionality.explosive
              : confetti_pkg.BlastDirectionality.directional,
          // Fountain upward (-90°) then let gravity rain the seeds down.
          blastDirection: -math.pi / 2,
          emissionFrequency: config.emissionFrequency,
          numberOfParticles: config.particles,
          maxBlastForce: config.maxBlastForce,
          minBlastForce: config.minBlastForce,
          gravity: config.gravity,
          particleDrag: config.particleDrag,
          shouldLoop: false,
          colors: config.resolveColors(scheme, dark: context.isDark),
          createParticlePath: sukoonSeedParticlePath,
        ),
      ),
    );
  }
}

/// احتفال بخطوة واحدة — one-shot celebration with no controller setup:
/// inserts a temporary overlay, bursts, and cleans itself up.
///
/// (Named SukoonCelebration, not SukoonConfetti, because sukoon_ui core
/// already ships a lightweight built-in `SukoonConfetti.burst`; this is
/// the plugin-backed, configurable celebration.)
///
/// ```dart
/// SukoonCelebration.celebrate(context);                       // calm
/// SukoonCelebration.celebrate(context, config: SukoonConfettiConfig.grand);
/// ```
abstract final class SukoonCelebration {
  static void celebrate(
    BuildContext context, {
    SukoonConfettiConfig config = SukoonConfettiConfig.calm,
    Alignment alignment = Alignment.topCenter,
  }) {
    if (MediaQuery.disableAnimationsOf(context)) return;
    final OverlayState? overlay = Overlay.maybeOf(context);
    if (overlay == null) return;
    final SukoonConfettiController controller = SukoonConfettiController(
      config: config,
    );
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (BuildContext context) => Positioned.fill(
        child: SukoonConfettiOverlay(
          controller: controller,
          alignment: alignment,
        ),
      ),
    );
    overlay.insert(entry);
    controller.celebrate();
    // Emission window + fall time, then remove and dispose.
    Future<void>.delayed(
      config.sanitized().duration + const Duration(seconds: 3),
      () {
        entry.remove();
        controller.dispose();
      },
    );
  }
}
