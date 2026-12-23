// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Bundled Lottie animations and UI sounds are ORIGINAL works generated
// for Sukoon UI (seed / petal / bloom motifs) — free to use in your apps.
// See docs/EFFECTS_AND_SOUND.md for the asset catalog and licensing.

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lottie/lottie.dart';

import '../app/sukoon_app.dart';
import '../sukoon_shapes.dart';

/// Controls a [SukoonLottie] animation: play, pause, reverse, loop.
class SukoonLottieController extends ChangeNotifier {
  AnimationController? _animation;

  /// Whether the animation is currently playing.
  bool get isPlaying => _animation?.isAnimating ?? false;

  /// Play forward (optionally looping).
  void play({bool loop = false}) {
    if (_animation == null) return;
    if (loop) {
      _animation!.repeat();
    } else {
      _animation!.forward(from: 0);
    }
    notifyListeners();
  }

  /// Pause in place.
  void pause() {
    _animation?.stop();
    notifyListeners();
  }

  /// Play in reverse.
  void reverse() {
    _animation?.reverse();
    notifyListeners();
  }

  /// Jump to a normalized position (0..1).
  void seek(double value) {
    _animation?.value = value.clamp(0, 1);
    notifyListeners();
  }

  void _attach(AnimationController controller) => _animation = controller;
}

/// Lottie animation with Sukoon defaults: package assets, reduced-motion
/// fallback (static final frame), and optional [SukoonLottieController].
///
/// Bundled animations (all original, generated for Sukoon):
/// `seed_loader`, `success_bloom`, `heart_burst`, `empty_seed`,
/// `onboarding_bloom`. Any Lottie JSON asset of your own works too:
///
/// ```dart
/// SukoonLottie.asset('assets/my_animation.json', size: 160)
/// SukoonSuccessAnimation(size: 120)
/// ```
class SukoonLottie extends StatefulWidget {
  const SukoonLottie({
    super.key,
    required this.asset,
    this.size = 160,
    this.repeat = false,
    this.autoPlay = true,
    this.controller,
    this.onCompleted,
    this.package,
  });

  /// Bundled Sukoon animation by name, e.g. `SukoonLottie.bundled('success_bloom')`.
  const SukoonLottie.bundled(
    String name, {
    super.key,
    this.size = 160,
    this.repeat = false,
    this.autoPlay = true,
    this.controller,
    this.onCompleted,
  }) : asset = 'assets/lottie/$name.json',
       package = 'sukoon_ui';

  /// Asset path of the Lottie JSON.
  final String asset;

  /// Package the asset belongs to (null for your own app assets).
  final String? package;

  /// Width and height.
  final double size;

  /// Loop forever.
  final bool repeat;

  /// Start playing on build.
  final bool autoPlay;

  /// Optional playback controller.
  final SukoonLottieController? controller;

  /// Called when a non-repeating animation finishes.
  final VoidCallback? onCompleted;

  @override
  State<SukoonLottie> createState() => _SukoonLottieState();
}

class _SukoonLottieState extends State<SukoonLottie>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);

  @override
  void initState() {
    super.initState();
    widget.controller?._attach(_controller);
    _controller.addStatusListener((AnimationStatus status) {
      if (status == AnimationStatus.completed) widget.onCompleted?.call();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool reduce = context.reduceMotion;
    return Lottie.asset(
      widget.asset,
      package: widget.package,
      width: widget.size,
      height: widget.size,
      controller: _controller,
      onLoaded: (LottieComposition composition) {
        _controller.duration = composition.duration;
        if (reduce) {
          _controller.value = 1; // Static final frame.
        } else if (widget.autoPlay) {
          if (widget.repeat) {
            _controller.repeat();
          } else {
            _controller.forward(from: 0);
          }
        }
      },
      errorBuilder: (BuildContext context, Object error, StackTrace? stack) =>
          SukoonSeedLoader(size: widget.size * 0.5),
    );
  }
}

/// Success check that blooms open — for confirmations and completions.
class SukoonSuccessAnimation extends StatelessWidget {
  const SukoonSuccessAnimation({
    super.key,
    this.size = 120,
    this.onCompleted,
    this.controller,
  });

  /// Size.
  final double size;

  /// Called when the bloom finishes.
  final VoidCallback? onCompleted;

  /// Playback controller.
  final SukoonLottieController? controller;

  @override
  Widget build(BuildContext context) => SukoonLottie.bundled(
    'success_bloom',
    size: size,
    onCompleted: onCompleted,
    controller: controller,
  );
}

/// Sprouting-seed loading animation (loops).
class SukoonLoadingAnimation extends StatelessWidget {
  const SukoonLoadingAnimation({super.key, this.size = 96});

  /// Size.
  final double size;

  @override
  Widget build(BuildContext context) =>
      SukoonLottie.bundled('seed_loader', size: size, repeat: true);
}

/// Gentle seed-and-sprout illustration for empty states.
class SukoonEmptyAnimation extends StatelessWidget {
  const SukoonEmptyAnimation({super.key, this.size = 150});

  /// Size.
  final double size;

  @override
  Widget build(BuildContext context) =>
      SukoonLottie.bundled('empty_seed', size: size, repeat: true);
}

/// Heart burst — play on like/favorite.
class SukoonHeartBurst extends StatelessWidget {
  const SukoonHeartBurst({
    super.key,
    this.size = 110,
    this.controller,
    this.onCompleted,
  });

  /// Size.
  final double size;

  /// Playback controller (replay with `controller.play()`).
  final SukoonLottieController? controller;

  /// Called when the burst finishes.
  final VoidCallback? onCompleted;

  @override
  Widget build(BuildContext context) => SukoonLottie.bundled(
    'heart_burst',
    size: size,
    controller: controller,
    onCompleted: onCompleted,
  );
}

/// Concentric bloom for onboarding / welcome screens.
class SukoonOnboardingAnimation extends StatelessWidget {
  const SukoonOnboardingAnimation({super.key, this.size = 200});

  /// Size.
  final double size;

  @override
  Widget build(BuildContext context) =>
      SukoonLottie.bundled('onboarding_bloom', size: size);
}

/// The built-in Sukoon UI sounds (original synthesized WAVs).
enum SukoonSound {
  tap('tap'),
  toggleOn('toggle_on'),
  toggleOff('toggle_off'),
  success('success'),
  error('error'),
  bloom('bloom'),
  tick('tick');

  const SukoonSound(this.assetName);

  /// Bundled asset base name.
  final String assetName;
}

/// Subtle UI sound design for Sukoon apps.
///
/// Sounds are **off by default** — opt in after asking the user, and give
/// them a toggle in settings:
///
/// ```dart
/// SukoonSounds.instance.enabled = true;
/// SukoonSounds.instance.play(SukoonSound.success);
/// ```
///
/// Playback goes through the `sukoon_ui/sounds` platform channel
/// (Android SoundPool — see docs/EFFECTS_AND_SOUND.md for the 20-line
/// host snippet; the example app includes it). On platforms without a
/// host implementation this is a graceful no-op.
class SukoonSounds {
  SukoonSounds._();

  /// Shared instance.
  static final SukoonSounds instance = SukoonSounds._();

  static const MethodChannel _channel = MethodChannel('sukoon_ui/sounds');

  /// Master switch. Off by default.
  bool enabled = false;

  /// Volume 0..1 (kept subtle by default).
  double volume = 0.55;

  /// Play a sound if enabled.
  Future<void> play(SukoonSound sound) async {
    if (!enabled) return;
    try {
      await _channel.invokeMethod<void>('play', <String, Object>{
        'name': sound.assetName,
        'volume': volume.clamp(0, 1),
      });
    } on MissingPluginException {
      // No host implementation — stay silent.
    } on PlatformException {
      // Host refused (e.g. silent mode) — stay silent.
    }
  }

  /// Convenience helpers.
  Future<void> tap() => play(SukoonSound.tap);

  /// Toggle on/off chirp.
  Future<void> toggle(bool on) =>
      play(on ? SukoonSound.toggleOn : SukoonSound.toggleOff);

  /// Success chime.
  Future<void> success() => play(SukoonSound.success);

  /// Error thud.
  Future<void> error() => play(SukoonSound.error);

  /// Bloom whoosh.
  Future<void> bloom() => play(SukoonSound.bloom);

  /// Slider tick.
  Future<void> tick() => play(SukoonSound.tick);
}
