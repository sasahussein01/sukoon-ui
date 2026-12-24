// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../app.dart' show ThemeMode;
import '../../button_style.dart';
import '../../choice_chip.dart';
import '../../color_scheme.dart';
import '../../colors.dart';
import '../../filled_button.dart';
import '../../icons.dart';
import '../../material.dart';
import '../../theme.dart';
import '../app/sukoon_app.dart';
import '../foundation/sukoon_presets.dart';
import '../sukoon_shapes.dart';
import '../sukoon_tokens.dart';

/// Sukoon Adaptive Intelligence — the interface quietly adapts to the
/// moment, the device, and the hand holding it.
///
/// Four cooperating pieces, all local-first and opt-in:
///
/// * [SukoonCircadian] shifts the color scheme with the time of day —
///   warm ivory at dawn and golden hour, crisp and cool at noon, deep
///   and dim at night.
/// * [SukoonBatteryAwareness] reads the battery (when the host app
///   provides it) and turns it into an effect budget, so glass, motion
///   and shaders step back before the battery begs.
/// * [SukoonOneHandMode] slides content into thumb reach;
///   [SukoonPrecisionTouch] notices frustrated repeated taps and grows
///   touch targets.
/// * [SukoonQuickActionsLearner] reorders quick actions by how *this*
///   user actually uses them. Learning is in-memory / JSON you persist
///   yourself — nothing ever leaves the device.
///
/// [SukoonAdaptiveController] bundles the switches and exposes one
/// `effectIntensity` (0..1) that glass, motion and shader widgets can
/// consume; publish it with [SukoonAdaptiveScope].

/// Time-of-day phase used by [SukoonCircadian].
enum SukoonCircadianPhase {
  /// 05:00–07:00 — first light, warm and soft.
  dawn('الفجر'),

  /// 07:00–11:00 — fresh, gently warm.
  morning('الصباح'),

  /// 11:00–16:00 — bright and slightly cool for clarity.
  noon('الظهيرة'),

  /// 16:00–19:00 — golden hour, the warmest phase.
  golden('الساعة الذهبية'),

  /// 19:00–22:00 — winding down, warm and dimmer.
  evening('المساء'),

  /// 22:00–05:00 — cool, deep and quiet.
  night('الليل');

  const SukoonCircadianPhase(this.arabicLabel);

  /// Arabic display name.
  final String arabicLabel;

  /// Phase containing [time] (local time of day).
  static SukoonCircadianPhase of(DateTime time) {
    final double hour = time.hour + time.minute / 60.0;
    if (hour >= 5 && hour < 7) return dawn;
    if (hour >= 7 && hour < 11) return morning;
    if (hour >= 11 && hour < 16) return noon;
    if (hour >= 16 && hour < 19) return golden;
    if (hour >= 19 && hour < 22) return evening;
    return night;
  }
}

/// Circadian color shifting: a [ColorScheme] that breathes with the day.
///
/// ```dart
/// final circadian = SukoonCircadian(); // real clock
/// final scheme = circadian.applyTo(SukoonTheme.light().colorScheme);
/// // Tests / previews can inject time:
/// final preview = SukoonCircadian.at(DateTime(2026, 1, 1, 18));
/// ```
///
/// The shift is deliberately gentle: surfaces and brand colors are
/// lerped a few percent toward a warm amber (dawn / golden / evening)
/// or a cool blue (noon / night), and surface lightness is scaled by
/// [brightnessFactor]. Text roles move less than surfaces so contrast
/// pairs stay readable. Scale the whole effect with [strength]
/// (0 = identity, 1 = designed shift, up to ~1.5 for previews).
class SukoonCircadian {
  /// Creates a circadian shifter reading [clock] (defaults to
  /// [DateTime.now]) on every access, so a long-lived instance stays
  /// current.
  SukoonCircadian({DateTime Function()? clock, this.strength = 1.0})
    : _clock = clock ?? DateTime.now;

  /// A shifter frozen at [time] — for previews and tests.
  SukoonCircadian.at(DateTime time, {this.strength = 1.0})
    : _clock = (() => time);

  final DateTime Function() _clock;

  /// How strongly to shift (0..1.5, default 1).
  final double strength;

  /// The time this shifter currently sees.
  DateTime get now => _clock();

  /// Current [SukoonCircadianPhase].
  SukoonCircadianPhase get phase => SukoonCircadianPhase.of(now);

  /// Warmth of the current phase: -1 (cool blue) … +1 (warm amber).
  double get warmth => switch (phase) {
    SukoonCircadianPhase.dawn => 0.65,
    SukoonCircadianPhase.morning => 0.3,
    SukoonCircadianPhase.noon => -0.2,
    SukoonCircadianPhase.golden => 0.9,
    SukoonCircadianPhase.evening => 0.55,
    SukoonCircadianPhase.night => -0.45,
  };

  /// Surface-lightness multiplier for the current phase. Noon is the
  /// brightest; night surfaces sink so the screen glows less.
  double get brightnessFactor => switch (phase) {
    SukoonCircadianPhase.dawn => 0.97,
    SukoonCircadianPhase.morning => 1.0,
    SukoonCircadianPhase.noon => 1.04,
    SukoonCircadianPhase.golden => 0.98,
    SukoonCircadianPhase.evening => 0.93,
    SukoonCircadianPhase.night => 0.85,
  };

  static const Color _warmTint = Color(0xFFFFD9A0);
  static const Color _coolTint = Color(0xFFBFD9FF);

  Color _shift(Color color, double amount) {
    if (strength == 0 || amount == 0) return color;
    final Color tint = warmth >= 0 ? _warmTint : _coolTint;
    final double t = (warmth.abs() * amount * strength).clamp(0.0, 0.6);
    Color shifted = Color.lerp(color, tint, t)!;
    // Lightness scaling keeps the ivory/forest surfaces breathing with
    // the day; brand colors pass amount < 1 so they barely move.
    final double factor = 1 + (brightnessFactor - 1) * amount * strength;
    if (factor != 1) {
      final HSLColor hsl = HSLColor.fromColor(shifted);
      shifted = hsl
          .withLightness((hsl.lightness * factor).clamp(0.0, 1.0))
          .toColor()
          .withValues(alpha: color.a);
    }
    return shifted;
  }

  /// Returns [scheme] shifted for the current phase. Pure: the input
  /// scheme is never mutated, and `strength: 0` returns it unchanged.
  ColorScheme applyTo(ColorScheme scheme) {
    if (strength == 0) return scheme;
    return scheme.copyWith(
      primary: _shift(scheme.primary, 0.35),
      secondary: _shift(scheme.secondary, 0.4),
      tertiary: _shift(scheme.tertiary, 0.45),
      surface: _shift(scheme.surface, 1),
      surfaceDim: _shift(scheme.surfaceDim, 1),
      surfaceBright: _shift(scheme.surfaceBright, 1),
      surfaceContainerLowest: _shift(scheme.surfaceContainerLowest, 1),
      surfaceContainerLow: _shift(scheme.surfaceContainerLow, 1),
      surfaceContainer: _shift(scheme.surfaceContainer, 1),
      surfaceContainerHigh: _shift(scheme.surfaceContainerHigh, 1),
      surfaceContainerHighest: _shift(scheme.surfaceContainerHighest, 1),
      onSurface: _shift(scheme.onSurface, 0.25),
      onSurfaceVariant: _shift(scheme.onSurfaceVariant, 0.3),
      outline: _shift(scheme.outline, 0.6),
      outlineVariant: _shift(scheme.outlineVariant, 0.7),
      inverseSurface: _shift(scheme.inverseSurface, 0.5),
    );
  }
}

/// Convenience: `scheme.circadian()` shifts for the current time.
extension SukoonCircadianScheme on ColorScheme {
  /// This scheme shifted by [SukoonCircadian] at [time] (default: now).
  ColorScheme circadian([DateTime? time, double strength = 1.0]) {
    final SukoonCircadian shifter = time == null
        ? SukoonCircadian(strength: strength)
        : SukoonCircadian.at(time, strength: strength);
    return shifter.applyTo(this);
  }
}

/// Applies [SukoonCircadian] to the ambient theme and rebuilds as the
/// day moves, so an app left open drifts from morning to golden hour
/// on its own.
///
/// ```dart
/// SukoonCircadianTheme(child: HomePage())
/// ```
///
/// The ambient [ThemeData] keeps everything except its color scheme,
/// which is replaced by the circadian-shifted scheme. Pass [builder]
/// instead of [child] to also read the current [SukoonCircadian]
/// (phase label, warmth…) while building. Set [enabled] to false or
/// [interval] to [Duration.zero] to freeze the shift (no timer runs).
class SukoonCircadianTheme extends StatefulWidget {
  const SukoonCircadianTheme({
    super.key,
    this.child,
    this.builder,
    this.enabled = true,
    this.interval = const Duration(minutes: 5),
    this.strength = 1.0,
    this.clock,
  }) : assert(child != null || builder != null, 'Provide child or builder.');

  /// Subtree rendered inside the shifted theme.
  final Widget? child;

  /// Alternative to [child]: builds with the live [SukoonCircadian]
  /// and the shifted [ColorScheme] (already applied to the ambient
  /// theme above the returned widget).
  final Widget Function(
    BuildContext context,
    SukoonCircadian circadian,
    ColorScheme scheme,
  )?
  builder;

  /// When false, the ambient theme passes through untouched.
  final bool enabled;

  /// How often to re-evaluate the phase. [Duration.zero] disables the
  /// timer (shift is computed once per build).
  final Duration interval;

  /// Shift strength forwarded to [SukoonCircadian].
  final double strength;

  /// Injectable clock for tests and previews.
  final DateTime Function()? clock;

  @override
  State<SukoonCircadianTheme> createState() => _SukoonCircadianThemeState();
}

class _SukoonCircadianThemeState extends State<SukoonCircadianTheme> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _armTimer();
  }

  @override
  void didUpdateWidget(SukoonCircadianTheme oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled != widget.enabled ||
        oldWidget.interval != widget.interval) {
      _armTimer();
    }
  }

  void _armTimer() {
    _timer?.cancel();
    _timer = null;
    if (!widget.enabled || widget.interval <= Duration.zero) return;
    _timer = Timer.periodic(widget.interval, (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    if (!widget.enabled) {
      return widget.builder?.call(
            context,
            SukoonCircadian(clock: widget.clock, strength: 0),
            theme.colorScheme,
          ) ??
          widget.child!;
    }
    final SukoonCircadian circadian = SukoonCircadian(
      clock: widget.clock,
      strength: widget.strength,
    );
    final ColorScheme shifted = circadian.applyTo(theme.colorScheme);
    return Theme(
      data: theme.copyWith(colorScheme: shifted),
      child: Builder(
        builder: (BuildContext inner) =>
            widget.builder?.call(inner, circadian, shifted) ?? widget.child!,
      ),
    );
  }
}

/// How much visual effect the device can currently afford.
enum SukoonEffectBudget {
  /// Everything on: glass, motion, shaders at full intensity.
  full('كامل'),

  /// Glass and shaders soften; motion stays.
  reduced('مخفّض'),

  /// Static surfaces, minimal motion — protect the battery.
  minimal('أدنى');

  const SukoonEffectBudget(this.arabicLabel);

  /// Arabic display name.
  final String arabicLabel;

  /// Overall effect intensity for this budget (0..1).
  double get intensity => switch (this) {
    SukoonEffectBudget.full => 1.0,
    SukoonEffectBudget.reduced => 0.55,
    SukoonEffectBudget.minimal => 0.2,
  };
}

/// Battery-aware effect budgeting.
///
/// Reads the charge level through the platform channel
/// `sukoon_ui/battery` (method `getLevel`, returning an int percent).
/// The host app implements that channel natively; when nobody answers
/// — desktop, tests, a host that skipped it — [refresh] simply leaves
/// [level] null and the budget stays [SukoonEffectBudget.full], so
/// this is always safe to wire up.
///
/// Thresholds: ≥35% full, 15–34% reduced, <15% minimal. A manual
/// [overrideLevel] (settings toggle, demo, tests) always wins over
/// the platform reading.
class SukoonBatteryAwareness extends ChangeNotifier {
  SukoonBatteryAwareness({int? overrideLevel, MethodChannel? channel})
    : _overrideLevel = overrideLevel?.clamp(0, 100),
      _channel = channel ?? const MethodChannel(channelName);

  /// Platform channel the host app implements (`getLevel` → int %).
  static const String channelName = 'sukoon_ui/battery';

  final MethodChannel _channel;
  int? _platformLevel;
  int? _overrideLevel;

  /// Effective charge percent (override first), or null when unknown.
  int? get level => _overrideLevel ?? _platformLevel;

  /// Manual override percent, when set.
  int? get overrideLevel => _overrideLevel;

  /// Last level reported by the platform, when any.
  int? get platformLevel => _platformLevel;

  /// Sets (or clears, with null) the manual override.
  void setOverride(int? percent) {
    final int? next = percent?.clamp(0, 100);
    if (next == _overrideLevel) return;
    _overrideLevel = next;
    notifyListeners();
  }

  /// Budget for a charge [percent]; unknown (null) means full.
  static SukoonEffectBudget budgetForLevel(int? percent) {
    if (percent == null || percent >= 35) return SukoonEffectBudget.full;
    if (percent >= 15) return SukoonEffectBudget.reduced;
    return SukoonEffectBudget.minimal;
  }

  /// Current effect budget from the effective [level].
  SukoonEffectBudget get effectBudget => budgetForLevel(level);

  /// Overall effect intensity (0..1) implied by the budget.
  double get effectIntensity => effectBudget.intensity;

  /// Glass blur/translucency should step back (reduced or minimal).
  bool get shouldReduceGlass => effectBudget != SukoonEffectBudget.full;

  /// Motion should step back (minimal only — motion is cheap until
  /// the battery is truly low).
  bool get shouldReduceMotion => effectBudget == SukoonEffectBudget.minimal;

  /// Asks the platform for the current level. Never throws: a missing
  /// or failing channel resolves to null and keeps the last reading.
  Future<int?> refresh() async {
    try {
      final int? result = await _channel.invokeMethod<int>('getLevel');
      if (result != null) {
        final int clamped = result.clamp(0, 100);
        if (clamped != _platformLevel) {
          _platformLevel = clamped;
          notifyListeners();
        }
      }
      return level;
    } on MissingPluginException {
      return level;
    } on PlatformException {
      return level;
    }
  }
}

/// Bundles every adaptive switch into one listenable controller.
///
/// ```dart
/// final adaptive = SukoonAdaptiveController();
/// SukoonAdaptiveScope(
///   controller: adaptive,
///   child: SukoonShaderBackground(
///     effectIntensity: adaptive.effectIntensity, // via scope below
///     child: HomePage(),
///   ),
/// )
/// ```
///
/// Widgets read it through [SukoonAdaptiveScope.of]; effect widgets
/// consume [effectIntensity] (battery-driven today, the single knob
/// future signals will also feed).
class SukoonAdaptiveController extends ChangeNotifier {
  SukoonAdaptiveController({
    SukoonBatteryAwareness? battery,
    bool circadianEnabled = true,
    bool oneHandMode = false,
    bool precisionTouchEnabled = true,
  }) : _battery = battery ?? SukoonBatteryAwareness(),
       _ownsBattery = battery == null,
       _circadianEnabled = circadianEnabled,
       _oneHandMode = oneHandMode,
       _precisionTouchEnabled = precisionTouchEnabled {
    _battery.addListener(notifyListeners);
  }

  final SukoonBatteryAwareness _battery;
  final bool _ownsBattery;
  bool _circadianEnabled;
  bool _oneHandMode;
  bool _precisionTouchEnabled;

  /// Battery awareness feeding the effect budget.
  SukoonBatteryAwareness get battery => _battery;

  /// Whether circadian color shifting is on.
  bool get circadianEnabled => _circadianEnabled;
  set circadianEnabled(bool value) {
    if (value == _circadianEnabled) return;
    _circadianEnabled = value;
    notifyListeners();
  }

  /// Whether one-hand reach mode is on.
  bool get oneHandMode => _oneHandMode;
  set oneHandMode(bool value) {
    if (value == _oneHandMode) return;
    _oneHandMode = value;
    notifyListeners();
  }

  /// Whether frustration-aware touch-target growth is on.
  bool get precisionTouchEnabled => _precisionTouchEnabled;
  set precisionTouchEnabled(bool value) {
    if (value == _precisionTouchEnabled) return;
    _precisionTouchEnabled = value;
    notifyListeners();
  }

  /// Manual battery override percent (null = trust the platform).
  int? get batteryOverride => _battery.overrideLevel;
  set batteryOverride(int? percent) => _battery.setOverride(percent);

  /// Current effect budget (battery-driven).
  SukoonEffectBudget get effectBudget => _battery.effectBudget;

  /// Single 0..1 intensity for glass, shaders and decorative motion.
  double get effectIntensity => _battery.effectIntensity;

  /// Whether glass should step back right now.
  bool get shouldReduceGlass => _battery.shouldReduceGlass;

  /// Whether motion should step back right now.
  bool get shouldReduceMotion => _battery.shouldReduceMotion;

  /// Extra top offset for the Sukoon Island dock while one-hand mode
  /// slides content down — pass to your island host padding so the
  /// island travels with the content instead of floating alone.
  double get islandDockOffset =>
      SukoonOneHandMode.islandDockOffset(_oneHandMode);

  /// Re-reads the platform battery level. Never throws.
  Future<int?> refreshBattery() => _battery.refresh();

  @override
  void dispose() {
    _battery.removeListener(notifyListeners);
    if (_ownsBattery) _battery.dispose();
    super.dispose();
  }
}

/// Publishes a [SukoonAdaptiveController] to the subtree and rebuilds
/// dependents when any adaptive switch changes.
class SukoonAdaptiveScope extends InheritedNotifier<SukoonAdaptiveController> {
  const SukoonAdaptiveScope({
    super.key,
    required SukoonAdaptiveController controller,
    required super.child,
  }) : super(notifier: controller);

  /// The controller above [context]; throws when there is none.
  static SukoonAdaptiveController of(BuildContext context) {
    final SukoonAdaptiveController? controller = maybeOf(context);
    assert(controller != null, 'No SukoonAdaptiveScope above this context.');
    return controller!;
  }

  /// The controller above [context], or null when there is none.
  static SukoonAdaptiveController? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<SukoonAdaptiveScope>()
        ?.notifier;
  }
}

/// One-hand reach mode: slides content down into thumb range.
///
/// When enabled, [child] is pushed down by [shift] with a calm
/// animated padding, and a small drag handle appears at the top —
/// tap it, or drag it up/down, to toggle. Works controlled (pass
/// [enabled] + [onChanged], e.g. bound to
/// [SukoonAdaptiveController.oneHandMode]) or standalone (the handle
/// flips internal state and reports through [onChanged]).
class SukoonOneHandMode extends StatefulWidget {
  const SukoonOneHandMode({
    super.key,
    required this.child,
    this.enabled = false,
    this.onChanged,
    this.shift = 128,
    this.showHandle = true,
    this.duration = SukoonMotion.travel,
  });

  /// Content that slides into reach.
  final Widget child;

  /// Whether reach mode starts / is currently on.
  final bool enabled;

  /// Called whenever the handle toggles the mode.
  final ValueChanged<bool>? onChanged;

  /// How far content slides down, in logical pixels.
  final double shift;

  /// Show the toggle handle while enabled (and a faint one while off,
  /// so the gesture stays discoverable).
  final bool showHandle;

  /// Slide animation duration.
  final Duration duration;

  /// Top offset an island dock should add while [enabled], so the
  /// Sukoon Island travels with the shifted content.
  static double islandDockOffset(bool enabled, {double shift = 128}) =>
      enabled ? shift * 0.55 : 0;

  @override
  State<SukoonOneHandMode> createState() => _SukoonOneHandModeState();
}

class _SukoonOneHandModeState extends State<SukoonOneHandMode> {
  late bool _enabled = widget.enabled;
  double _dragDistance = 0;

  @override
  void didUpdateWidget(SukoonOneHandMode oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled != widget.enabled) _enabled = widget.enabled;
  }

  void _toggle() {
    setState(() => _enabled = !_enabled);
    widget.onChanged?.call(_enabled);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Stack(
      children: <Widget>[
        AnimatedPadding(
          duration: reduceMotion ? Duration.zero : widget.duration,
          curve: SukoonMotion.travelCurve,
          padding: EdgeInsets.only(top: _enabled ? widget.shift : 0),
          child: widget.child,
        ),
        if (widget.showHandle)
          PositionedDirectional(
            top: 6,
            start: 0,
            end: 0,
            child: Center(
              child: Semantics(
                button: true,
                toggled: _enabled,
                label: 'وضع اليد الواحدة',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _toggle,
                  onVerticalDragStart: (_) => _dragDistance = 0,
                  onVerticalDragUpdate: (DragUpdateDetails details) =>
                      _dragDistance += details.delta.dy,
                  onVerticalDragEnd: (DragEndDetails details) {
                    final double velocity = details.primaryVelocity ?? 0;
                    final bool wantOn = _dragDistance > 24 || velocity > 240;
                    final bool wantOff = _dragDistance < -24 || velocity < -240;
                    if ((wantOn && !_enabled) || (wantOff && _enabled)) {
                      _toggle();
                    }
                  },
                  child: AnimatedContainer(
                    duration: SukoonMotion.quick,
                    width: _enabled ? 72 : 52,
                    height: 26,
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHigh.withValues(
                        alpha: _enabled ? 0.95 : 0.55,
                      ),
                      borderRadius: BorderRadius.circular(SukoonRadius.pill),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        SukoonSeedDot(
                          size: 6,
                          color: _enabled
                              ? scheme.tertiary
                              : scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          _enabled
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          size: 16,
                          color: scheme.onSurfaceVariant,
                        ),
                      ],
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

/// The current precision-touch target scale (1.0 … 1.25) for the
/// subtree. Read it with [SukoonTouchScale.of] and multiply minimum
/// touch sizes / padding by it — [SukoonAdaptiveButton] and
/// [SukoonTouchPadding] already do.
class SukoonTouchScale extends InheritedWidget {
  const SukoonTouchScale({
    super.key,
    required this.scale,
    required super.child,
  });

  /// Touch-target multiplier, 1.0 (normal) to 1.25 (grown).
  final double scale;

  /// Scale above [context], defaulting to 1.0 with no
  /// [SukoonPrecisionTouch] ancestor.
  static double of(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<SukoonTouchScale>()
            ?.scale ??
        1.0;
  }

  @override
  bool updateShouldNotify(SukoonTouchScale oldWidget) =>
      scale != oldWidget.scale;
}

/// Frustration-aware touch targets.
///
/// Honest, simple signal: three or more rapid taps landing in the
/// same small area usually means "I keep missing this" — so targets
/// in the subtree grow a step (1.0 → 1.12 → 1.25, read via
/// [SukoonTouchScale.of]) and stay grown until [decayAfter] of calm
/// passes (null = stay grown for the session; call
/// [SukoonPrecisionTouchState.reset] to restore manually).
///
/// Wrap a screen (or the whole app) once; taps pass through untouched
/// — this only observes, it never intercepts.
class SukoonPrecisionTouch extends StatefulWidget {
  const SukoonPrecisionTouch({
    super.key,
    required this.child,
    this.enabled = true,
    this.initialScale = 1.0,
    this.maxScale = 1.25,
    this.tapsToGrow = 3,
    this.clusterRadius = 48,
    this.clusterWindow = const Duration(milliseconds: 900),
    this.decayAfter,
    this.onScaleChanged,
  });

  /// Subtree whose touch targets may grow.
  final Widget child;

  /// When false, taps are ignored and the scale stays at 1.0.
  final bool enabled;

  /// Starting scale (accessibility presets may begin grown).
  final double initialScale;

  /// Largest scale frustration can grow targets to.
  final double maxScale;

  /// Rapid clustered taps that count as one frustration signal.
  final int tapsToGrow;

  /// Radius (logical px) taps must share to count as one cluster.
  final double clusterRadius;

  /// Time window the clustered taps must fall inside.
  final Duration clusterWindow;

  /// Calm period after which the scale relaxes back to
  /// [initialScale]. Null keeps the grown scale.
  final Duration? decayAfter;

  /// Called whenever the scale changes.
  final ValueChanged<double>? onScaleChanged;

  @override
  State<SukoonPrecisionTouch> createState() => SukoonPrecisionTouchState();
}

/// State of [SukoonPrecisionTouch]; reachable via a [GlobalKey] to
/// [reset] the grown targets.
class SukoonPrecisionTouchState extends State<SukoonPrecisionTouch> {
  late double _scale = widget.initialScale;
  final List<({Offset position, DateTime at})> _taps =
      <({Offset position, DateTime at})>[];
  Timer? _decayTimer;

  /// Current touch-target scale.
  double get scale => _scale;

  /// Restores the scale to [SukoonPrecisionTouch.initialScale].
  void reset() {
    _decayTimer?.cancel();
    _taps.clear();
    _setScale(widget.initialScale);
  }

  void _setScale(double next) {
    final double clamped = next.clamp(1.0, widget.maxScale);
    if (clamped == _scale) return;
    setState(() => _scale = clamped);
    widget.onScaleChanged?.call(clamped);
  }

  void _onPointerDown(PointerDownEvent event) {
    if (!widget.enabled) return;
    final DateTime now = DateTime.now();
    _taps.removeWhere(
      (({Offset position, DateTime at}) tap) =>
          now.difference(tap.at) > widget.clusterWindow,
    );
    _taps.add((position: event.position, at: now));
    final int clustered = _taps
        .where(
          (({Offset position, DateTime at}) tap) =>
              (tap.position - event.position).distance <= widget.clusterRadius,
        )
        .length;
    if (clustered >= widget.tapsToGrow) {
      _taps.clear();
      // Grow in two calm steps rather than jumping to maximum.
      _setScale(_scale < 1.12 ? 1.12 : widget.maxScale);
      _decayTimer?.cancel();
      final Duration? decay = widget.decayAfter;
      if (decay != null) {
        _decayTimer = Timer(decay, () {
          if (mounted) _setScale(widget.initialScale);
        });
      }
    }
  }

  @override
  void dispose() {
    _decayTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _onPointerDown,
      child: SukoonTouchScale(
        scale: widget.enabled ? _scale : 1.0,
        child: widget.child,
      ),
    );
  }
}

/// A [FilledButton] whose minimum size and padding grow with
/// [SukoonTouchScale] — the drop-in way to honor precision touch.
class SukoonAdaptiveButton extends StatelessWidget {
  const SukoonAdaptiveButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  /// Button label (Arabic first, like the rest of Sukoon).
  final String label;

  /// Tap handler; null disables the button.
  final VoidCallback? onPressed;

  /// Optional leading icon.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final double scale = SukoonTouchScale.of(context);
    final ButtonStyle style = FilledButton.styleFrom(
      minimumSize: Size(64 * scale, SukoonSpacing.touch * scale),
      padding: EdgeInsets.symmetric(
        horizontal: SukoonSpacing.lg * scale,
        vertical: SukoonSpacing.sm * scale,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SukoonRadius.md),
      ),
    );
    return icon == null
        ? FilledButton(style: style, onPressed: onPressed, child: Text(label))
        : FilledButton.icon(
            style: style,
            onPressed: onPressed,
            icon: Icon(icon, size: 19),
            label: Text(label),
          );
  }
}

/// Padding that grows with [SukoonTouchScale] — wrap small custom
/// targets so their comfortable area expands under frustration.
class SukoonTouchPadding extends StatelessWidget {
  const SukoonTouchPadding({
    super.key,
    required this.child,
    this.base = SukoonSpacing.xs,
  });

  /// The target being padded.
  final Widget child;

  /// Padding at scale 1.0; multiplied by the current scale.
  final double base;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(base * SukoonTouchScale.of(context)),
      child: child,
    );
  }
}

/// One quick action that [SukoonLearnedQuickActions] can render and
/// [SukoonQuickActionsLearner] can rank.
@immutable
class SukoonQuickAction {
  const SukoonQuickAction({required this.id, required this.label, this.icon});

  /// Stable identifier recorded by the learner (never shown).
  final String id;

  /// Arabic-first display label.
  final String label;

  /// Optional leading icon.
  final IconData? icon;
}

/// Learns which quick actions *this* user reaches for, so the row can
/// reorder itself around their habits.
///
/// Score is frequency × recency: every recorded use contributes
/// `0.5 ^ (age / halfLife)`, so a daily action stays on top while a
/// burst from last month quietly fades.
///
/// Privacy: learning is purely local. Events live in memory; persist
/// them yourself with [toJson] (e.g. shared_preferences) and restore
/// with [SukoonQuickActionsLearner.fromJson]. Nothing is sent
/// anywhere, and [reset] forgets everything instantly.
class SukoonQuickActionsLearner extends ChangeNotifier {
  SukoonQuickActionsLearner({
    DateTime Function()? clock,
    this.halfLife = const Duration(days: 7),
  }) : _clock = clock ?? DateTime.now;

  /// Restores a learner from [toJson] output. Unknown or malformed
  /// entries are skipped rather than throwing, so an old persisted
  /// payload can never crash startup.
  factory SukoonQuickActionsLearner.fromJson(
    Map<String, dynamic> json, {
    DateTime Function()? clock,
    Duration halfLife = const Duration(days: 7),
  }) {
    final SukoonQuickActionsLearner learner = SukoonQuickActionsLearner(
      clock: clock,
      halfLife: halfLife,
    );
    final Object? events = json['events'];
    if (events is Map) {
      events.forEach((Object? id, Object? stamps) {
        if (id is! String || stamps is! List) return;
        final List<DateTime> parsed = <DateTime>[
          for (final Object? stamp in stamps)
            if (stamp is String && DateTime.tryParse(stamp) != null)
              DateTime.parse(stamp),
        ]..sort();
        if (parsed.isNotEmpty) learner._events[id] = parsed;
      });
    }
    return learner;
  }

  final DateTime Function() _clock;
  final Map<String, List<DateTime>> _events = <String, List<DateTime>>{};

  /// Age at which a single use counts half as much.
  final Duration halfLife;

  /// Most events kept per action (oldest pruned first).
  static const int maxEventsPerAction = 200;

  /// Records one use of [actionId] at [at] (default: the clock).
  void record(String actionId, [DateTime? at]) {
    final List<DateTime> stamps = _events.putIfAbsent(
      actionId,
      () => <DateTime>[],
    );
    stamps.add(at ?? _clock());
    stamps.sort();
    if (stamps.length > maxEventsPerAction) {
      stamps.removeRange(0, stamps.length - maxEventsPerAction);
    }
    notifyListeners();
  }

  /// How many times [actionId] has been used (within kept history).
  int countOf(String actionId) => _events[actionId]?.length ?? 0;

  /// Most recent use of [actionId], or null when never used.
  DateTime? lastUsed(String actionId) {
    final List<DateTime>? stamps = _events[actionId];
    return (stamps == null || stamps.isEmpty) ? null : stamps.last;
  }

  /// Frequency × recency-decay score of [actionId] at [now]
  /// (default: the clock). Higher is more habitual.
  double score(String actionId, [DateTime? now]) {
    final List<DateTime>? stamps = _events[actionId];
    if (stamps == null || stamps.isEmpty) return 0;
    final DateTime reference = now ?? _clock();
    final double halfLifeMs = halfLife.inMilliseconds.toDouble();
    double total = 0;
    for (final DateTime stamp in stamps) {
      final double ageMs = reference
          .difference(stamp)
          .inMilliseconds
          .toDouble();
      // Future stamps (clock skew) count as "just now", never > 1.
      total += math.pow(0.5, math.max(0.0, ageMs) / halfLifeMs).toDouble();
    }
    return total;
  }

  /// [actionIds] reordered by learned score, most habitual first.
  /// Ties (including never-used actions) keep their input order, so
  /// the designer's intended order is the cold-start order.
  List<String> sortedActions(List<String> actionIds, [DateTime? now]) {
    final DateTime reference = now ?? _clock();
    final List<({String id, int index, double score})> ranked =
        <({String id, int index, double score})>[
          for (int i = 0; i < actionIds.length; i++)
            (id: actionIds[i], index: i, score: score(actionIds[i], reference)),
        ];
    ranked.sort((a, b) {
      final int byScore = b.score.compareTo(a.score);
      return byScore != 0 ? byScore : a.index.compareTo(b.index);
    });
    return <String>[for (final entry in ranked) entry.id];
  }

  /// Forgets every recorded use.
  void reset() {
    if (_events.isEmpty) return;
    _events.clear();
    notifyListeners();
  }

  /// Deterministic JSON (sorted action ids, ISO-8601 stamps) for
  /// local persistence. Contains only action ids and timestamps.
  Map<String, dynamic> toJson() {
    final List<String> ids = _events.keys.toList()..sort();
    return <String, dynamic>{
      'version': 1,
      'events': <String, dynamic>{
        for (final String id in ids)
          id: <String>[
            for (final DateTime stamp in _events[id]!) stamp.toIso8601String(),
          ],
      },
    };
  }
}

/// A row of quick-action chips in learned order.
///
/// Tapping a chip records the use in [learner] (which reorders the
/// row live, calmly) and reports through [onSelected]. Cold start —
/// nothing learned yet — shows [actions] in the order given.
class SukoonLearnedQuickActions extends StatelessWidget {
  const SukoonLearnedQuickActions({
    super.key,
    required this.actions,
    required this.learner,
    this.onSelected,
    this.maxVisible,
  });

  /// All candidate actions, in designer-intended cold-start order.
  final List<SukoonQuickAction> actions;

  /// Learner ranking (and recording) the actions.
  final SukoonQuickActionsLearner learner;

  /// Called with the tapped action's id, after recording it.
  final ValueChanged<String>? onSelected;

  /// Cap on rendered chips (the most habitual ones win).
  final int? maxVisible;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: learner,
      builder: (BuildContext context, Widget? _) {
        final Map<String, SukoonQuickAction> byId = <String, SukoonQuickAction>{
          for (final SukoonQuickAction action in actions) action.id: action,
        };
        List<String> order = learner.sortedActions(byId.keys.toList());
        final int? cap = maxVisible;
        if (cap != null && order.length > cap) {
          order = order.sublist(0, cap);
        }
        return Material(
          color: Colors.transparent,
          child: Wrap(
            spacing: SukoonSpacing.xs,
            runSpacing: SukoonSpacing.xs,
            children: <Widget>[
              for (final String id in order)
                ChoiceChip(
                  avatar: byId[id]!.icon == null
                      ? const SukoonSeedDot(size: 7)
                      : Icon(byId[id]!.icon, size: 17),
                  label: Text(byId[id]!.label),
                  selected:
                      learner.countOf(id) > 0 &&
                      id == order.first &&
                      learner.score(id) > 0,
                  onSelected: (_) {
                    learner.record(id);
                    onSelected?.call(id);
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}

/// What the screen is mostly showing, for [SukoonAutoTheme.pick].
enum SukoonAutoContent {
  /// Everyday screens: follows the time of day.
  general,

  /// Money / wallet screens: flagship trust by day, Onyx Olive
  /// dark-fintech at night.
  wallet,

  /// Photos, video, music: Aurora through the evening and night.
  media,

  /// Reading, writing, deep work: always calm Mono.
  focus,
}

/// Picks a [SukoonPreset] (and [ThemeMode]) from the moment, the
/// battery, and what is on screen — the "auto" position of the theme
/// switch.
///
/// ```dart
/// final now = DateTime.now();
/// SukoonApp(
///   preset: SukoonAutoTheme.pick(
///     now: now,
///     batteryPercent: battery.level,
///     content: SukoonAutoContent.wallet,
///   ),
///   themeMode: SukoonAutoTheme.modeFor(now),
///   home: HomePage(),
/// )
/// ```
///
/// Pure and deterministic: the clock is injected, nothing is read
/// from the platform, so every rule is unit-testable.
abstract final class SukoonAutoTheme {
  /// The preset for [now] (local time), optionally given the battery
  /// charge [batteryPercent] (0–100; null = unknown, ignored) and the
  /// [content] kind. Rules, in priority order:
  ///
  /// 1. [SukoonAutoContent.focus] → [SukoonPreset.mono], always.
  /// 2. Low battery (< 20%) → [SukoonPreset.mono] (calm, low
  ///    saturation), except wallet content at night (18:00–06:00),
  ///    which keeps [SukoonPreset.onyxOlive] — its near-black olive
  ///    surfaces are already the battery-friendly choice there.
  /// 3. Wallet → [SukoonPreset.onyxOlive] at night (18:00–06:00),
  ///    flagship [SukoonPreset.sukoon] by day.
  /// 4. Otherwise by time of day:
  ///    * night 22:00–06:00 → [SukoonPreset.midnight]
  ///      ([SukoonAutoContent.media] → [SukoonPreset.aurora]),
  ///    * dawn 06:00–09:00 → [SukoonPreset.pearl],
  ///    * day 09:00–17:00 → [SukoonPreset.sukoon],
  ///    * evening 17:00–22:00 → [SukoonPreset.sunset]
  ///      ([SukoonAutoContent.media] → [SukoonPreset.aurora]).
  static SukoonPreset pick({
    required DateTime now,
    int? batteryPercent,
    SukoonAutoContent content = SukoonAutoContent.general,
  }) {
    final int hour = now.hour;
    final bool walletNight = hour >= 18 || hour < 6;
    if (content == SukoonAutoContent.focus) return SukoonPreset.mono;
    if (batteryPercent != null && batteryPercent < 20) {
      return content == SukoonAutoContent.wallet && walletNight
          ? SukoonPreset.onyxOlive
          : SukoonPreset.mono;
    }
    if (content == SukoonAutoContent.wallet) {
      return walletNight ? SukoonPreset.onyxOlive : SukoonPreset.sukoon;
    }
    final bool media = content == SukoonAutoContent.media;
    if (hour >= 22 || hour < 6) {
      return media ? SukoonPreset.aurora : SukoonPreset.midnight;
    }
    if (hour < 9) return SukoonPreset.pearl;
    if (hour < 17) return SukoonPreset.sukoon;
    return media ? SukoonPreset.aurora : SukoonPreset.sunset;
  }

  /// [ThemeMode.dark] from 18:00 to 06:00, [ThemeMode.light]
  /// otherwise — pair with [pick] so preset and brightness move
  /// together.
  static ThemeMode modeFor(DateTime now) =>
      now.hour >= 18 || now.hour < 6 ? ThemeMode.dark : ThemeMode.light;
}
