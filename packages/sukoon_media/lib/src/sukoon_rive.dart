// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon Rive: asset/URL wrapper over rive 0.14 (the new runtime —
// FileLoader + RiveWidgetBuilder + RiveWidgetController, state-machine
// inputs via controller.stateMachine). Loading shows the seed loader,
// failure shows the error seed; nothing throws into the host app.
//
//   final rive = SukoonRiveController();
//   SukoonRive.asset('assets/animations/bloom.riv', controller: rive,
//       boolInputs: {'isOpen': true})
//   rive.fire('tap'); rive.setNumber('level', 2); rive.pause();

import 'package:rive/rive.dart' as rive;
import 'package:sukoon_ui/sukoon_ui.dart';

import 'sukoon_media_common.dart';

/// متحكّم Rive بهوية سكون — play/pause and state-machine inputs
/// (bool / number / trigger) with safe no-ops before load or after
/// dispose. Values set before the file loads are queued and applied
/// the moment it is ready.
class SukoonRiveController extends ChangeNotifier {
  rive.RiveWidgetController? _inner;
  final Map<String, bool> _pendingBools = <String, bool>{};
  final Map<String, double> _pendingNumbers = <String, double>{};
  final List<String> _pendingTriggers = <String>[];
  bool _playing = true;
  bool _disposed = false;

  /// The raw rive controller once loaded (null before), for advanced use
  /// such as data binding (`raw?.dataBind(DataBind.auto())`).
  rive.RiveWidgetController? get raw => _inner;

  /// Whether the file has loaded and inputs are live.
  bool get isReady => _inner != null;

  /// Whether playback is running (state machine advancing).
  bool get isPlaying => _playing;

  void _attach(rive.RiveWidgetController controller) {
    _inner = controller;
    controller.active = _playing;
    _pendingBools.forEach(_applyBool);
    _pendingNumbers.forEach(_applyNumber);
    for (final String name in _pendingTriggers) {
      _applyTrigger(name);
    }
    _pendingBools.clear();
    _pendingNumbers.clear();
    _pendingTriggers.clear();
    if (!_disposed) notifyListeners();
  }

  void _detach() {
    _inner = null;
  }

  /// تشغيل — resume advancing the state machine.
  void play() {
    _playing = true;
    _inner?.active = true;
    if (!_disposed) notifyListeners();
  }

  /// إيقاف مؤقت — freeze the state machine on the current frame.
  void pause() {
    _playing = false;
    _inner?.active = false;
    if (!_disposed) notifyListeners();
  }

  /// تبديل التشغيل/الإيقاف.
  void toggle() => _playing ? pause() : play();

  /// ضبط مدخل منطقي — set a boolean state-machine input by name.
  /// Unknown input names are ignored (never throw).
  void setBool(String name, bool value) {
    if (_inner == null) {
      _pendingBools[name] = value;
      return;
    }
    _applyBool(name, value);
  }

  /// ضبط مدخل رقمي — set a number state-machine input by name.
  void setNumber(String name, double value) {
    if (_inner == null) {
      _pendingNumbers[name] = value;
      return;
    }
    _applyNumber(name, value);
  }

  /// إطلاق مُشغّل — fire a trigger state-machine input by name.
  void fire(String name) {
    if (_inner == null) {
      _pendingTriggers.add(name);
      return;
    }
    _applyTrigger(name);
  }

  void _applyBool(String name, bool value) {
    try {
      final rive.BooleanInput? input = _inner?.stateMachine.boolean(name);
      input?.value = value;
      input?.dispose();
    } catch (_) {
      // Graceful: a renamed input in the .riv must not crash the app.
    }
  }

  void _applyNumber(String name, double value) {
    try {
      final rive.NumberInput? input = _inner?.stateMachine.number(name);
      input?.value = value;
      input?.dispose();
    } catch (_) {
      // See _applyBool.
    }
  }

  void _applyTrigger(String name) {
    try {
      final rive.TriggerInput? input = _inner?.stateMachine.trigger(name);
      input?.fire();
      input?.dispose();
    } catch (_) {
      // See _applyBool.
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _inner = null;
    super.dispose();
  }
}

/// رسم Rive بهوية سكون — a Rive animation from an asset or URL with
/// Sukoon loading/error states, optional initial state-machine inputs,
/// and tap-to-fire support.
///
/// ```dart
/// SukoonRive.asset('assets/animations/seed.riv', height: 200)
/// SukoonRive.network('https://cdn.example.com/bloom.riv',
///     stateMachine: 'Main', onTapTrigger: 'tap')
/// ```
class SukoonRive extends StatefulWidget {
  const SukoonRive.asset(
    String asset, {
    super.key,
    this.controller,
    this.artboard,
    this.stateMachine,
    this.boolInputs = const <String, bool>{},
    this.numberInputs = const <String, double>{},
    this.onTapTrigger,
    this.autoPlay = true,
    this.width,
    this.height,
    this.fit = rive.Fit.contain,
    this.alignment = Alignment.center,
    this.placeholder,
    this.errorMessage = 'تعذّرت الحركة',
    this.semanticsLabel = 'رسم متحرك',
  }) : _asset = asset,
       _url = null;

  const SukoonRive.network(
    String url, {
    super.key,
    this.controller,
    this.artboard,
    this.stateMachine,
    this.boolInputs = const <String, bool>{},
    this.numberInputs = const <String, double>{},
    this.onTapTrigger,
    this.autoPlay = true,
    this.width,
    this.height,
    this.fit = rive.Fit.contain,
    this.alignment = Alignment.center,
    this.placeholder,
    this.errorMessage = 'تعذّرت الحركة',
    this.semanticsLabel = 'رسم متحرك',
  }) : _asset = null,
       _url = url;

  final String? _asset;
  final String? _url;

  /// Optional external controller (play/pause/inputs). When omitted an
  /// internal one is created and disposed with the widget.
  final SukoonRiveController? controller;

  /// Artboard / state-machine names; null = the file defaults.
  final String? artboard;
  final String? stateMachine;

  /// Initial state-machine input values, applied on load.
  final Map<String, bool> boolInputs;
  final Map<String, double> numberInputs;

  /// Trigger fired when the animation is tapped (e.g. a like button).
  final String? onTapTrigger;

  final bool autoPlay;
  final double? width;
  final double? height;
  final rive.Fit fit;
  final Alignment alignment;

  /// Custom loading placeholder; defaults to the Sukoon seed loader.
  final WidgetBuilder? placeholder;

  final String errorMessage;
  final String semanticsLabel;

  @override
  State<SukoonRive> createState() => _SukoonRiveState();
}

class _SukoonRiveState extends State<SukoonRive> {
  late final SukoonRiveController _controller =
      widget.controller ?? SukoonRiveController();
  late final rive.FileLoader _loader = widget._asset != null
      ? rive.FileLoader.fromAsset(
          widget._asset!,
          riveFactory: rive.Factory.rive,
        )
      : rive.FileLoader.fromUrl(widget._url!, riveFactory: rive.Factory.rive);
  int _attempt = 0;

  @override
  void initState() {
    super.initState();
    widget.boolInputs.forEach(_controller.setBool);
    widget.numberInputs.forEach(_controller.setNumber);
    if (!widget.autoPlay) _controller.pause();
  }

  @override
  void dispose() {
    _controller._detach();
    if (widget.controller == null) _controller.dispose();
    _loader.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Widget child = rive.RiveWidgetBuilder(
      key: ValueKey<int>(_attempt),
      fileLoader: _loader,
      artboardSelector: widget.artboard == null
          ? const rive.ArtboardDefault()
          : rive.ArtboardNamed(widget.artboard!),
      stateMachineSelector: widget.stateMachine == null
          ? const rive.StateMachineDefault()
          : rive.StateMachineNamed(widget.stateMachine!),
      onLoaded: (rive.RiveLoaded state) =>
          _controller._attach(state.controller),
      builder: (BuildContext context, rive.RiveState state) {
        return switch (state) {
          rive.RiveLoading() =>
            widget.placeholder?.call(context) ??
                const Center(child: SukoonSeedLoader()),
          rive.RiveLoaded(:final rive.RiveWidgetController controller) =>
            rive.RiveWidget(
              controller: controller,
              fit: widget.fit,
              alignment: widget.alignment,
            ),
          rive.RiveFailed() => SukoonMediaErrorSeed(
            message: widget.errorMessage,
            icon: Icons.animation_rounded,
            onRetry: () => setState(() => _attempt++),
          ),
        };
      },
    );
    return Semantics(
      label: widget.semanticsLabel,
      child: GestureDetector(
        onTap: widget.onTapTrigger == null
            ? null
            : () => _controller.fire(widget.onTapTrigger!),
        child: SizedBox(
          width: widget.width,
          height: widget.height,
          child: child,
        ),
      ),
    );
  }
}
