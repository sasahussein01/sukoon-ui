// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// SukoonTilt (sensor parallax) and SukoonShakePrivacy (shake to blur
// private content). Both degrade to static, un-blurred content on
// devices without sensors — desktop and tests included.

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:sensors_plus/sensors_plus.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

import 'device_common.dart';

/// Pure tilt mapping: accelerometer (x, y) in m/s² → normalised
/// (-1..1, -1..1) lean, clamped. Unit-tested.
({double x, double y}) sukoonTiltNormalize(
  double accelX,
  double accelY, {
  double sensitivity = 4.5,
}) {
  double norm(double v) =>
      sensitivity <= 0 ? 0 : (v / sensitivity).clamp(-1.0, 1.0);
  // Screen-space: tilting the top away (positive accelY when held)
  // should lean the card back, hence the sign flip on Y.
  return (x: norm(accelX), y: -norm(accelY - 9.8) * 0.6);
}

/// Wraps [child] in a gentle 3D lean + parallax shift that follows
/// how the phone is held — Sukoon glass cards feel alive in the hand.
///
/// ```dart
/// SukoonTilt(child: SukoonGlassCard(child: WalletSummary()))
/// ```
///
/// Honours reduced-motion (static), and stays perfectly still when
/// no accelerometer answers.
class SukoonTilt extends StatefulWidget {
  const SukoonTilt({
    super.key,
    required this.child,
    this.maxDegrees = 6,
    this.parallax = 10,
    this.enabled = true,
    this.smoothing = 0.12,
  });

  /// The card / hero being tilted.
  final Widget child;

  /// Maximum lean in degrees on each axis.
  final double maxDegrees;

  /// Maximum parallax translation in logical pixels.
  final double parallax;

  /// Master switch (e.g. tie to adaptive effect intensity).
  final bool enabled;

  /// Low-pass filter factor 0..1 (smaller = calmer).
  final double smoothing;

  @override
  State<SukoonTilt> createState() => _SukoonTiltState();
}

class _SukoonTiltState extends State<SukoonTilt> {
  StreamSubscription<AccelerometerEvent>? _sub;
  double _x = 0;
  double _y = 0;

  @override
  void initState() {
    super.initState();
    _subscribe();
  }

  @override
  void didUpdateWidget(SukoonTilt oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled != widget.enabled) {
      if (widget.enabled) {
        _subscribe();
      } else {
        unawaited(_sub?.cancel());
        _sub = null;
        setState(() {
          _x = 0;
          _y = 0;
        });
      }
    }
  }

  void _subscribe() {
    if (!widget.enabled || _sub != null) return;
    _sub = sukoonDeviceGuardSync<StreamSubscription<AccelerometerEvent>?>(
      () =>
          accelerometerEventStream(samplingPeriod: SensorInterval.uiInterval)
              .listen(_onEvent, onError: (Object _) {}),
      null,
    );
  }

  void _onEvent(AccelerometerEvent event) {
    if (!mounted) return;
    final ({double x, double y}) lean = sukoonTiltNormalize(event.x, event.y);
    final double k = widget.smoothing.clamp(0.01, 1.0);
    final double nx = _x + (lean.x - _x) * k;
    final double ny = _y + (lean.y - _y) * k;
    // Skip rebuilds for sub-pixel changes (battery kindness).
    if ((nx - _x).abs() < 0.002 && (ny - _y).abs() < 0.002) return;
    setState(() {
      _x = nx;
      _y = ny;
    });
  }

  @override
  void dispose() {
    unawaited(_sub?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (!widget.enabled || reduceMotion || (_x == 0 && _y == 0)) {
      return widget.child;
    }
    final double rad = widget.maxDegrees * math.pi / 180;
    final Matrix4 transform = Matrix4.identity()
      ..setEntry(3, 2, 0.0012) // gentle perspective
      ..rotateX(_y * rad)
      ..rotateY(-_x * rad)
      ..translateByDouble(_x * widget.parallax, _y * widget.parallax, 0, 1);
    return Transform(
      transform: transform,
      alignment: Alignment.center,
      child: widget.child,
    );
  }
}

/// Pure shake detector: feed user-accelerometer samples (gravity
/// removed, m/s²); returns true once per shake, honouring a cooldown.
/// Unit-tested.
class SukoonShakeDetector {
  SukoonShakeDetector({
    this.threshold = 16,
    this.cooldown = const Duration(milliseconds: 1200),
  });

  /// Combined magnitude (m/s²) that counts as a shake.
  final double threshold;

  /// Minimum gap between two reported shakes.
  final Duration cooldown;

  DateTime? _lastShake;

  /// Adds one sample; true when this sample completes a shake.
  bool addSample(double x, double y, double z, {DateTime? now}) {
    final double magnitude = math.sqrt(x * x + y * y + z * z);
    if (magnitude < threshold) return false;
    final DateTime at = now ?? DateTime.now();
    final DateTime? last = _lastShake;
    if (last != null && at.difference(last) < cooldown) return false;
    _lastShake = at;
    return true;
  }

  /// Forgets the last shake (next strong sample fires immediately).
  void reset() => _lastShake = null;
}

/// Shake-to-hide privacy shield: wraps sensitive content (balances,
/// PINs, chats); a shake blurs it behind a frosted Sukoon veil with
/// «محتوى خاص», tapping (or shaking again) reveals it.
///
/// ```dart
/// SukoonShakePrivacy(child: BalanceCard())
/// ```
///
/// [onShake] / [onVisibilityChanged] let the app react (lock the
/// session, log, …). Without sensors the content simply stays
/// visible and tappable — never stuck blurred.
class SukoonShakePrivacy extends StatefulWidget {
  const SukoonShakePrivacy({
    super.key,
    required this.child,
    this.onShake,
    this.onVisibilityChanged,
    this.initiallyHidden = false,
    this.blurSigma = 18,
    this.threshold = 16,
    this.cooldown = const Duration(milliseconds: 1200),
    this.hiddenLabel = 'محتوى خاص — اضغط للإظهار',
    this.revealOnTap = true,
    this.enabled = true,
  });

  /// The private content.
  final Widget child;

  /// Called on every detected shake (hide and reveal shakes alike).
  final VoidCallback? onShake;

  /// Called with `true` when content becomes visible, `false` when
  /// the veil drops.
  final ValueChanged<bool>? onVisibilityChanged;

  /// Start veiled.
  final bool initiallyHidden;

  /// Frost strength of the veil.
  final double blurSigma;

  /// Shake magnitude threshold (m/s², gravity removed).
  final double threshold;

  /// Minimum gap between shakes.
  final Duration cooldown;

  /// Veil label.
  final String hiddenLabel;

  /// Tap the veil to reveal.
  final bool revealOnTap;

  /// Master switch for shake listening.
  final bool enabled;

  @override
  State<SukoonShakePrivacy> createState() => _SukoonShakePrivacyState();
}

class _SukoonShakePrivacyState extends State<SukoonShakePrivacy> {
  late final SukoonShakeDetector _detector = SukoonShakeDetector(
    threshold: widget.threshold,
    cooldown: widget.cooldown,
  );
  StreamSubscription<UserAccelerometerEvent>? _sub;
  late bool _hidden = widget.initiallyHidden;

  @override
  void initState() {
    super.initState();
    if (widget.enabled) _subscribe();
  }

  @override
  void didUpdateWidget(SukoonShakePrivacy oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled != widget.enabled) {
      if (widget.enabled) {
        _subscribe();
      } else {
        unawaited(_sub?.cancel());
        _sub = null;
      }
    }
  }

  void _subscribe() {
    _sub ??= sukoonDeviceGuardSync<StreamSubscription<UserAccelerometerEvent>?>(
      () => userAccelerometerEventStream(
        samplingPeriod: SensorInterval.gameInterval,
      ).listen(_onEvent, onError: (Object _) {}),
      null,
    );
  }

  void _onEvent(UserAccelerometerEvent event) {
    if (!mounted) return;
    if (_detector.addSample(event.x, event.y, event.z)) {
      widget.onShake?.call();
      _setHidden(!_hidden);
    }
  }

  void _setHidden(bool hidden) {
    if (_hidden == hidden || !mounted) return;
    setState(() => _hidden = hidden);
    widget.onVisibilityChanged?.call(!hidden);
  }

  @override
  void dispose() {
    unawaited(_sub?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Stack(
      children: <Widget>[
        // Keep layout stable; block touches + semantics while veiled.
        IgnorePointer(
          ignoring: _hidden,
          child: ExcludeSemantics(excluding: _hidden, child: widget.child),
        ),
        Positioned.fill(
          child: AnimatedOpacity(
            opacity: _hidden ? 1 : 0,
            duration: SukoonMotion.bloom,
            curve: SukoonMotion.bloomCurve,
            child: IgnorePointer(
              ignoring: !_hidden,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: widget.revealOnTap ? () => _setHidden(false) : null,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(SukoonRadius.lg),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(
                      sigmaX: widget.blurSigma,
                      sigmaY: widget.blurSigma,
                    ),
                    child: Container(
                      color: theme.colorScheme.surface.withValues(alpha: 0.35),
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.lock_rounded,
                            size: 28,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: SukoonSpacing.xs),
                          Text(
                            widget.hiddenLabel,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: SukoonSpacing.xs),
                          const SukoonSeedDot(size: 7),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
