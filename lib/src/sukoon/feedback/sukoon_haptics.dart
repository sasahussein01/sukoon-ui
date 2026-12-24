// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon Haptics + Sound Pack v2 (v5): named haptic *patterns* (little
// rhythms, not single buzzes) and a second pack of original synthesized
// UI sounds with a tiny sequencer for chaining cues.
//
// The new sounds ride the same `sukoon_ui/sounds` platform channel and
// the same master switch / volume as [SukoonSounds], so one settings
// toggle governs every Sukoon sound. The host side loads
// `flutter_assets/packages/sukoon_ui/assets/sounds/<name>.wav` — the
// bundled WAVs are original synthesized works, free to use in your apps.

import 'dart:async';

import 'package:flutter/services.dart';

import '../media/sukoon_media.dart';

/// One haptic beat: which [HapticFeedback] flavour fires, and how long
/// to wait *before* it (relative to the previous beat).
class SukoonHapticBeat {
  const SukoonHapticBeat(this.kind, [this.delayBefore = Duration.zero]);

  /// Beat flavour.
  final SukoonHapticKind kind;

  /// Pause before this beat fires.
  final Duration delayBefore;

  @override
  bool operator ==(Object other) =>
      other is SukoonHapticBeat &&
      other.kind == kind &&
      other.delayBefore == delayBefore;

  @override
  int get hashCode => Object.hash(kind, delayBefore);

  @override
  String toString() => 'SukoonHapticBeat($kind, $delayBefore)';
}

/// The flavours a [SukoonHapticBeat] can take, mapped onto
/// [HapticFeedback] by the default executor.
enum SukoonHapticKind { selection, light, medium, heavy, vibrate }

/// Named haptic rhythms. Each pattern is a short sequence of beats —
/// calm and legible, never a long buzz.
enum SukoonHapticPattern {
  /// Two rising taps: something completed well.
  success(<SukoonHapticBeat>[
    SukoonHapticBeat(SukoonHapticKind.light),
    SukoonHapticBeat(SukoonHapticKind.medium, Duration(milliseconds: 90)),
  ]),

  /// A firm double-knock: check this before continuing.
  warning(<SukoonHapticBeat>[
    SukoonHapticBeat(SukoonHapticKind.medium),
    SukoonHapticBeat(SukoonHapticKind.medium, Duration(milliseconds: 140)),
  ]),

  /// Heavy thud then a settling tap: it did not work.
  error(<SukoonHapticBeat>[
    SukoonHapticBeat(SukoonHapticKind.heavy),
    SukoonHapticBeat(SukoonHapticKind.light, Duration(milliseconds: 160)),
  ]),

  /// Lub-dub, lub-dub — pairs with [SukoonSoundPackV2.heartbeat].
  heartbeat(<SukoonHapticBeat>[
    SukoonHapticBeat(SukoonHapticKind.heavy),
    SukoonHapticBeat(SukoonHapticKind.medium, Duration(milliseconds: 240)),
    SukoonHapticBeat(SukoonHapticKind.heavy, Duration(milliseconds: 520)),
    SukoonHapticBeat(SukoonHapticKind.medium, Duration(milliseconds: 240)),
  ]),

  /// The Seed Bloom signature: anticipation tick, bloom, settle.
  seedBloom(<SukoonHapticBeat>[
    SukoonHapticBeat(SukoonHapticKind.selection),
    SukoonHapticBeat(SukoonHapticKind.light, Duration(milliseconds: 140)),
    SukoonHapticBeat(SukoonHapticKind.medium, Duration(milliseconds: 180)),
    SukoonHapticBeat(SukoonHapticKind.selection, Duration(milliseconds: 240)),
  ]),

  /// A single soft pop as the island morphs open.
  islandPop(<SukoonHapticBeat>[
    SukoonHapticBeat(SukoonHapticKind.light),
    SukoonHapticBeat(SukoonHapticKind.selection, Duration(milliseconds: 70)),
  ]),

  /// The faintest detent tick (sliders, pickers, scrubbing).
  tick(<SukoonHapticBeat>[SukoonHapticBeat(SukoonHapticKind.selection)]);

  const SukoonHapticPattern(this.beats);

  /// The beats of this pattern, in firing order.
  final List<SukoonHapticBeat> beats;

  /// Total span from first beat to last.
  Duration get duration => beats.fold(
    Duration.zero,
    (Duration sum, SukoonHapticBeat b) => sum + b.delayBefore,
  );
}

/// Executes one haptic beat. Injectable so tests (and hosts with their
/// own haptic engine) can observe or replace the platform calls.
typedef SukoonHapticExecutor = Future<void> Function(SukoonHapticKind kind);

/// Plays [SukoonHapticPattern]s.
///
/// ```dart
/// SukoonHaptics.play(SukoonHapticPattern.success);
/// SukoonHaptics.enabled = false; // one switch for the whole app
/// ```
abstract final class SukoonHaptics {
  /// Master switch. On by default — haptics are silent and expected;
  /// still, give users a settings toggle and wire it here.
  static bool enabled = true;

  /// Test/host override for the beat executor. When null the beats go
  /// through [HapticFeedback]. Set back to null to restore.
  static SukoonHapticExecutor? executorOverride;

  /// Delay implementation, injectable so tests can run patterns
  /// instantly while still asserting the requested rhythm.
  static Future<void> Function(Duration delay) delayOverride = (Duration d) =>
      Future<void>.delayed(d);

  static Future<void> _defaultExecutor(SukoonHapticKind kind) {
    switch (kind) {
      case SukoonHapticKind.selection:
        return HapticFeedback.selectionClick();
      case SukoonHapticKind.light:
        return HapticFeedback.lightImpact();
      case SukoonHapticKind.medium:
        return HapticFeedback.mediumImpact();
      case SukoonHapticKind.heavy:
        return HapticFeedback.heavyImpact();
      case SukoonHapticKind.vibrate:
        return HapticFeedback.vibrate();
    }
  }

  /// Play [pattern] beat by beat. No-op when [enabled] is false.
  /// Platform failures are swallowed — haptics must never crash UI.
  static Future<void> play(SukoonHapticPattern pattern) async {
    if (!enabled) return;
    final SukoonHapticExecutor exec = executorOverride ?? _defaultExecutor;
    for (final SukoonHapticBeat beat in pattern.beats) {
      if (beat.delayBefore > Duration.zero) {
        await delayOverride(beat.delayBefore);
      }
      try {
        await exec(beat.kind);
      } on MissingPluginException {
        // No haptic engine on this platform — stay silent.
      } on PlatformException {
        // Host refused — stay silent.
      }
    }
  }

  /// Convenience helpers mirroring the pattern names.
  static Future<void> success() => play(SukoonHapticPattern.success);

  /// Warning double-knock.
  static Future<void> warning() => play(SukoonHapticPattern.warning);

  /// Error thud.
  static Future<void> error() => play(SukoonHapticPattern.error);

  /// Lub-dub heartbeat.
  static Future<void> heartbeat() => play(SukoonHapticPattern.heartbeat);

  /// Seed Bloom signature rhythm.
  static Future<void> seedBloom() => play(SukoonHapticPattern.seedBloom);

  /// Island pop.
  static Future<void> islandPop() => play(SukoonHapticPattern.islandPop);

  /// Detent tick.
  static Future<void> tick() => play(SukoonHapticPattern.tick);
}

/// Sound Pack v2: five more original synthesized WAVs, bundled under
/// `assets/sounds/` and played over the same channel as [SukoonSound].
enum SukoonSoundPackV2 {
  /// Soft upward chirp as the island morphs open (`island_pop.wav`).
  islandPop('island_pop'),

  /// Camera shutter double-click (`shutter.wav`).
  shutter('shutter'),

  /// Bright two-note coin chime (`coin.wav`).
  coin('coin'),

  /// Rising C-major arpeggio (`level_up.wav`).
  levelUp('level_up'),

  /// Low lub-dub thumps (`heartbeat.wav`).
  heartbeat('heartbeat');

  const SukoonSoundPackV2(this.assetName);

  /// Bundled asset base name (host appends `.wav`).
  final String assetName;
}

/// One scheduled sound in a [SukoonSoundComposer] chain.
class SukoonSoundCue {
  const SukoonSoundCue(this.sound, {this.delayBefore = Duration.zero});

  /// Which sound fires.
  final SukoonSoundPackV2 sound;

  /// Pause before this cue, relative to the previous cue.
  final Duration delayBefore;

  @override
  bool operator ==(Object other) =>
      other is SukoonSoundCue &&
      other.sound == sound &&
      other.delayBefore == delayBefore;

  @override
  int get hashCode => Object.hash(sound, delayBefore);

  @override
  String toString() => 'SukoonSoundCue($sound, $delayBefore)';
}

/// Plays [SukoonSoundPackV2] sounds and chains them into little
/// sequences, respecting [SukoonSounds.instance] `enabled` / `volume`
/// so the whole library shares one sound switch.
///
/// ```dart
/// SukoonSounds.instance.enabled = true;
/// await SukoonSoundComposer.chain(SukoonSoundComposer.levelUpSequence);
/// ```
abstract final class SukoonSoundComposer {
  static const MethodChannel _channel = MethodChannel('sukoon_ui/sounds');

  /// Delay implementation, injectable for tests.
  static Future<void> Function(Duration delay) delayOverride = (Duration d) =>
      Future<void>.delayed(d);

  /// Coin, then the level-up arpeggio — a reward moment.
  static const List<SukoonSoundCue> levelUpSequence = <SukoonSoundCue>[
    SukoonSoundCue(SukoonSoundPackV2.coin),
    SukoonSoundCue(
      SukoonSoundPackV2.levelUp,
      delayBefore: Duration(milliseconds: 260),
    ),
  ];

  /// Island pop with a soft coin sparkle behind it.
  static const List<SukoonSoundCue> islandSequence = <SukoonSoundCue>[
    SukoonSoundCue(SukoonSoundPackV2.islandPop),
    SukoonSoundCue(
      SukoonSoundPackV2.coin,
      delayBefore: Duration(milliseconds: 180),
    ),
  ];

  /// Play a single pack-v2 sound if sounds are enabled.
  static Future<void> play(SukoonSoundPackV2 sound) async {
    final SukoonSounds master = SukoonSounds.instance;
    if (!master.enabled) return;
    try {
      await _channel.invokeMethod<void>('play', <String, Object>{
        'name': sound.assetName,
        'volume': master.volume.clamp(0, 1),
      });
    } on MissingPluginException {
      // No host implementation — stay silent.
    } on PlatformException {
      // Host refused (e.g. silent mode) — stay silent.
    }
  }

  /// Play [cues] in order, honouring each cue's delay. Stops early
  /// (silently) if sounds get disabled mid-chain.
  static Future<void> chain(List<SukoonSoundCue> cues) async {
    for (final SukoonSoundCue cue in cues) {
      if (!SukoonSounds.instance.enabled) return;
      if (cue.delayBefore > Duration.zero) {
        await delayOverride(cue.delayBefore);
      }
      await play(cue.sound);
    }
  }
}
