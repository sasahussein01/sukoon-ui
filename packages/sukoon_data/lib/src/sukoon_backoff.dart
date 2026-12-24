// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'dart:math' as math;

/// سياسة التراجع الأسي — exponential-backoff schedule shared by the API
/// client (request retries) and the live stream (reconnects).
///
/// Pure and deterministic: [delayFor] takes an explicit jitter sample so
/// schedules are unit-testable without clocks or randomness.
///
/// ```dart
/// const policy = SukoonBackoffPolicy(
///   initialDelay: Duration(milliseconds: 400),
///   maxDelay: Duration(seconds: 20),
/// );
/// policy.delayFor(0); // 400ms  (first retry waits this long)
/// policy.delayFor(1); // 800ms
/// policy.delayFor(2); // 1600ms
/// policy.schedule(4); // [400ms, 800ms, 1600ms, 3200ms]
/// ```
class SukoonBackoffPolicy {
  const SukoonBackoffPolicy({
    this.initialDelay = const Duration(milliseconds: 500),
    this.multiplier = 2.0,
    this.maxDelay = const Duration(seconds: 30),
    this.jitter = 0.2,
  }) : assert(multiplier >= 1.0, 'multiplier must be >= 1'),
       assert(jitter >= 0 && jitter <= 1, 'jitter must be within 0..1');

  /// A calm default for HTTP retries: 400ms → 800ms → 1.6s, capped at 8s.
  static const SukoonBackoffPolicy api = SukoonBackoffPolicy(
    initialDelay: Duration(milliseconds: 400),
    maxDelay: Duration(seconds: 8),
  );

  /// A patient default for WebSocket reconnects: 1s → 2s → 4s … capped
  /// at 30s, so a dead server is never hammered.
  static const SukoonBackoffPolicy reconnect = SukoonBackoffPolicy(
    initialDelay: Duration(seconds: 1),
    maxDelay: Duration(seconds: 30),
  );

  /// No waiting at all (tests, or callers that pace retries themselves).
  static const SukoonBackoffPolicy none = SukoonBackoffPolicy(
    initialDelay: Duration.zero,
    maxDelay: Duration.zero,
    jitter: 0,
  );

  /// Delay before the first retry (attempt `0`).
  final Duration initialDelay;

  /// Growth factor per attempt. `2.0` doubles every time.
  final double multiplier;

  /// Hard ceiling — the schedule never waits longer than this.
  final Duration maxDelay;

  /// Random spread as a fraction of the delay, `0..1`. With the default
  /// `0.2` the actual wait is within ±20% of the nominal delay, which
  /// keeps many clients from retrying in lock-step. `0` disables jitter.
  final double jitter;

  /// The nominal (pre-jitter) delay before retry number [attempt]
  /// (0-based: `0` is the wait before the first retry).
  Duration nominalDelayFor(int attempt) {
    if (attempt < 0) attempt = 0;
    final double scaled =
        initialDelay.inMicroseconds * math.pow(multiplier, attempt).toDouble();
    final int micros = math.min(scaled.round(), maxDelay.inMicroseconds);
    return Duration(microseconds: micros);
  }

  /// The actual delay before retry number [attempt].
  ///
  /// [jitterSample] is a `0..1` random value; it defaults to a fresh
  /// random draw. Pass a fixed sample in tests for a deterministic
  /// schedule: `0.5` always yields exactly [nominalDelayFor].
  Duration delayFor(int attempt, {double? jitterSample}) {
    final Duration nominal = nominalDelayFor(attempt);
    if (jitter == 0 || nominal == Duration.zero) return nominal;
    final double sample = (jitterSample ?? math.Random().nextDouble()).clamp(
      0.0,
      1.0,
    );
    // Map 0..1 onto (1 - jitter)..(1 + jitter); 0.5 is neutral.
    final double factor = 1 + (sample * 2 - 1) * jitter;
    final int micros = (nominal.inMicroseconds * factor).round();
    return Duration(microseconds: math.min(micros, maxDelay.inMicroseconds));
  }

  /// The first [count] nominal delays, e.g. for logging or tests.
  List<Duration> schedule(int count) =>
      List<Duration>.generate(count, nominalDelayFor);
}
