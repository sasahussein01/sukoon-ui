// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v17 — the island listens: audio/music level API.
///
/// Feed the island a level stream (0–1) from any source — a music
/// player's analyser, a voice recorder's amplitude, a call's speaking
/// level — and it reacts calmly: level bars breathe, the gold seed
/// swells a touch on peaks, and the island widens only as much as the
/// sound asks. No strobing, no glow: attack is quick, release is slow,
/// and reduced-motion freezes the bars at a quiet resting level.
///
/// The library does not record audio itself; adapters (sukoon_media /
/// sukoon_plus) or the app supply levels. [SukoonAudioLevelSmoother]
/// is pure logic and unit-tested; [SukoonIslandAudio] is the widget;
/// [SukoonSimulatedLevelSource] drives demos and tests.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../glass/sukoon_glass_tokens.dart';

/// A source of normalised audio levels (0 = silence, 1 = peak).
abstract interface class SukoonAudioLevelSource {
  Stream<double> get levels;
}

/// Level source backed by any stream the app already has.
class SukoonStreamLevelSource implements SukoonAudioLevelSource {
  const SukoonStreamLevelSource(this.levels);

  @override
  final Stream<double> levels;
}

/// Gentle simulated music level for demos, previews and tests.
/// Deterministic when [seed] is fixed.
class SukoonSimulatedLevelSource implements SukoonAudioLevelSource {
  SukoonSimulatedLevelSource({
    this.seed = 7,
    this.interval = const Duration(milliseconds: 90),
    this.energy = 0.62,
  });

  final int seed;
  final Duration interval;

  /// Overall loudness of the simulation (0–1).
  final double energy;

  @override
  Stream<double> get levels {
    final math.Random rng = math.Random(seed);
    double phase = 0;
    Timer? timer;
    late final StreamController<double> controller;
    controller = StreamController<double>(
      onListen: () {
        timer = Timer.periodic(interval, (_) {
          phase += 0.55;
          // A slow musical swell plus small human jitter, never a strobe.
          final double swell = 0.5 + 0.5 * math.sin(phase);
          final double beat =
              math.pow(math.max(0, math.sin(phase * 2)), 3) * 0.35;
          controller.add(
            ((swell * 0.55 + beat) * energy + rng.nextDouble() * 0.08).clamp(
              0.0,
              1.0,
            ),
          );
        });
      },
      onCancel: () async {
        timer?.cancel();
        timer = null;
      },
    );
    return controller.stream;
  }
}

/// Attack/release smoothing so the island breathes instead of jittering.
class SukoonAudioLevelSmoother {
  SukoonAudioLevelSmoother({
    this.attack = 0.55,
    this.release = 0.12,
    double initial = 0,
  }) : _value = initial.clamp(0.0, 1.0);

  /// How fast the level rises toward a louder sample (0–1 per sample).
  final double attack;

  /// How slowly it falls back (smaller = calmer).
  final double release;

  double _value;
  double get value => _value;

  /// Feed one raw sample; returns the smoothed level.
  double add(double raw) {
    final double target = raw.clamp(0.0, 1.0);
    final double k = target > _value ? attack : release;
    _value += (target - _value) * k;
    return _value;
  }

  void reset([double value = 0]) => _value = value.clamp(0.0, 1.0);
}

/// Bar heights for [count] bars at smoothed [level] and animation
/// [phase] (0–1 loop). Pure function — the island's visual rhythm.
List<double> sukoonIslandBarHeights({
  required double level,
  required double phase,
  int count = 5,
}) {
  final double l = level.clamp(0.0, 1.0);
  return List<double>.generate(count, (int i) {
    final double centre = 1 - (i - (count - 1) / 2).abs() / count;
    final double wave = 0.72 + 0.28 * math.sin(phase * math.pi * 2 + i * 1.15);
    return (0.16 + l * 0.84 * centre * wave).clamp(0.10, 1.0);
  });
}

/// The black island reacting to an audio level source.
///
/// Compact by default; pass [expanded] for the wide music state with
/// title/artist. Tapping calls [onTap] (apps usually open the player).
class SukoonIslandAudio extends StatefulWidget {
  const SukoonIslandAudio({
    super.key,
    required this.source,
    this.title,
    this.subtitle,
    this.expanded = false,
    this.playing = true,
    this.onTap,
    this.accent = SukoonGlassColors.goldSoft,
  });

  final SukoonAudioLevelSource source;
  final String? title;
  final String? subtitle;
  final bool expanded;
  final bool playing;
  final VoidCallback? onTap;
  final Color accent;

  @override
  State<SukoonIslandAudio> createState() => _SukoonIslandAudioState();
}

class _SukoonIslandAudioState extends State<SukoonIslandAudio>
    with SingleTickerProviderStateMixin {
  final SukoonAudioLevelSmoother _smoother = SukoonAudioLevelSmoother();
  StreamSubscription<double>? _sub;
  late final AnimationController _phase;
  double _level = 0;

  @override
  void initState() {
    super.initState();
    _phase = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    _listen();
  }

  void _listen() {
    _sub?.cancel();
    _sub = widget.source.levels.listen((double raw) {
      if (!mounted) return;
      setState(() => _level = _smoother.add(widget.playing ? raw : 0));
    });
  }

  @override
  void didUpdateWidget(SukoonIslandAudio old) {
    super.didUpdateWidget(old);
    if (old.source != widget.source) _listen();
  }

  @override
  void dispose() {
    _sub?.cancel();
    _phase.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (widget.playing && !reduceMotion && !_phase.isAnimating) {
      _phase.repeat();
    } else if ((!widget.playing || reduceMotion) && _phase.isAnimating) {
      _phase.stop();
    }
    final double level = reduceMotion ? 0.3 : _level;
    // The island widens a little with the sound — calm, bounded.
    final double width = widget.expanded ? 330 : 168 + level * 26;
    final double height = widget.expanded ? 76 : 40;

    return Semantics(
      button: widget.onTap != null,
      label: widget.title == null
          ? 'جزيرة الصوت'
          : 'يُشغَّل الآن: ${widget.title}',
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          width: width,
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: SukoonGlassColors.island,
            borderRadius: BorderRadius.circular(height / 2),
          ),
          child: Row(
            children: <Widget>[
              // Seed swells gently on peaks.
              Transform.scale(
                scale: 1 + level * 0.35,
                child: SukoonGlassSeed(size: 8, color: widget.accent),
              ),
              const SizedBox(width: 10),
              if (widget.expanded && widget.title != null) ...<Widget>[
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        widget.title!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: SukoonGlassColors.inkDark,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                        ),
                      ),
                      if (widget.subtitle != null)
                        Text(
                          widget.subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: SukoonGlassColors.inkDark.withValues(
                              alpha: 0.62,
                            ),
                            fontSize: 12.5,
                            height: 1.25,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
              ] else
                const Spacer(),
              AnimatedBuilder(
                animation: _phase,
                builder: (BuildContext context, Widget? _) {
                  final List<double> bars = sukoonIslandBarHeights(
                    level: level,
                    phase: reduceMotion ? 0.25 : _phase.value,
                  );
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      for (final double h in bars)
                        Container(
                          width: 3.4,
                          height: 6 + h * 16,
                          margin: const EdgeInsetsDirectional.only(start: 3),
                          decoration: BoxDecoration(
                            color: widget.accent,
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
