// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v51 — controls, generation twelve.
///
/// Each v50 editor grows one dimension: the live scene island now
/// carries TWO rooms at once ([sukoonDualRoomTransitionV51] computes
/// both rooms' transitions at the same moment; one black island
/// stacks both progress bars and says whether the rooms are
/// transitioning together); the four-period range compare exports a
/// BUNDLE — CSV and Markdown files together
/// ([sukoonCompareBundleV51]) through one host-adapter callback, the
/// library itself writing no files; the room schedule copy becomes a
/// MERGE ([sukoonScheduleMergeV51]: union of slots, enabled if either
/// side enables it, never deleting or disabling a target slot) with
/// the same diff-preview sheet before anything is applied; and the
/// undo island previews one, two, three or four steps past
/// ٦٤ / ١٢٨ / ١٩٢ / ٢٥٦px, committing exactly the previewed steps.
///
/// Anti-slop, unchanged: calm solid surfaces (functional glass only on
/// the islands and the sheets), one sage accent, the gold seed as a
/// micro shape only, no glow, no gradient, no gradient text, no emoji
/// icons, petal corner (three generous corners, one tight bottom-end
/// notch trailing the reading direction), Arabic RTL first, body
/// line-height 1.8, no letter-spacing on Arabic, every tap target at
/// least 48 logical px. [SukoonControlAuditV51] re-verifies the
/// composition through `SukoonSlopAudit.check`.
library;

import 'dart:math' as math;

import '../../bottom_sheet.dart' show showModalBottomSheet;
import '../../range_slider_parts.dart' show RangeValues;
import '../../selectable_text.dart' show SelectableText;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../v26/sukoon_anti_slop_v26.dart';
import '../v28/sukoon_legacy_subscreens_v28.dart';
import '../v41/sukoon_controls_v41.dart';
import '../v49/sukoon_controls_v49.dart';
import '../v50/sukoon_controls_v50.dart';

/// Version stamp for v51 controls.
const String sukoonControlsV51Version = '51.0.0';

/// Petal corner: three generous corners, one tight bottom-end notch.
BorderRadiusDirectional _petal(double r) => BorderRadiusDirectional.only(
  topStart: Radius.circular(r),
  topEnd: Radius.circular(r),
  bottomStart: Radius.circular(r),
  bottomEnd: Radius.circular(r * 0.3),
);

/// Latin digits to Arabic-Indic (٠١٢٣), decimal point to «٫».
String _arDigits(Object input) {
  const List<String> digits = <String>[
    '٠',
    '١',
    '٢',
    '٣',
    '٤',
    '٥',
    '٦',
    '٧',
    '٨',
    '٩',
  ];
  final StringBuffer out = StringBuffer();
  for (final int rune in input.toString().runes) {
    if (rune >= 0x30 && rune <= 0x39) {
      out.write(digits[rune - 0x30]);
    } else if (rune == 0x2E) {
      out.write('٫');
    } else {
      out.writeCharCode(rune);
    }
  }
  return out.toString();
}

double _clamp01(double v) => v < 0 ? 0 : (v > 1 ? 1 : v);

bool _isWhole(double v) => v == v.roundToDouble();

/// «٢٠» / «٢٠٫٥» — Arabic-Indic, trailing zeros trimmed.
String _fmtNumber(double v) => _isWhole(v)
    ? _arDigits(v.round())
    : _arDigits(v.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), ''));

/// «٢٤٫٥» — always one decimal, for temperatures.
String _fmtTemp(double v) => _arDigits(v.toStringAsFixed(1));

/// «١٤:٣٠» from a fractional hour; minutes rounded, ٦٠ rolls over.
String _fmtClock(double hour) {
  final int totalMinutes = (hour.clamp(0, 23.999) * 60).round() % (24 * 60);
  final int h = totalMinutes ~/ 60;
  final int m = totalMinutes % 60;
  return '${_arDigits(h)}:${_arDigits(m.toString().padLeft(2, '0'))}';
}

/// Basis points as a percent with two decimals: ٣٣٣٣ → «٣٣٫٣٣٪».
String _fmtBasisPoints(int bp) {
  final int whole = bp ~/ 100;
  final int frac = bp % 100;
  return '${_arDigits(whole)}٫${_arDigits(frac.toString().padLeft(2, '0'))}٪';
}

/// «دقيقة واحدة» / «دقيقتين» / «٥ دقائق» / «٤٥ دقيقة».
String _minutesText(int minutes) {
  if (minutes <= 0) return 'الآن';
  if (minutes == 1) return 'دقيقة واحدة';
  if (minutes == 2) return 'دقيقتين';
  if (minutes <= 10) return '${_arDigits(minutes)} دقائق';
  return '${_arDigits(minutes)} دقيقة';
}

/// Snap to [step] and clean binary dust.
double _snap(double v, double step) =>
    ((v / step).round() * step * 100).round() / 100;

/// A calm solid button: petal surface, 48px minimum target, Arabic
/// semantics, keyboard focus with Enter/Space activation.
class _SeedButton extends StatefulWidget {
  const _SeedButton({
    this.buttonKey,
    required this.label,
    required this.semanticLabel,
    required this.onTap,
    required this.background,
    required this.foreground,
    this.borderColor,
    this.dark = false,
    this.minWidth = 72,
  });

  final Key? buttonKey;
  final String label;
  final String semanticLabel;
  final VoidCallback? onTap;
  final Color background;
  final Color foreground;
  final Color? borderColor;
  final bool dark;
  final double minWidth;

  @override
  State<_SeedButton> createState() => _SeedButtonState();
}

class _SeedButtonState extends State<_SeedButton> {
  final FocusNode _focus = FocusNode(debugLabel: 'SukoonSeedButtonV51');
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocus);
    _focus.dispose();
    super.dispose();
  }

  void _onFocus() {
    if (mounted) setState(() => _focused = _focus.hasFocus);
  }

  void _activate() {
    if (widget.onTap == null) return;
    _focus.requestFocus();
    HapticFeedback.selectionClick();
    widget.onTap!();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || widget.onTap == null) {
      return KeyEventResult.ignored;
    }
    if (event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.space ||
        event.logicalKey == LogicalKeyboardKey.numpadEnter) {
      _activate();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final bool enabled = widget.onTap != null;
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      onTap: enabled ? _activate : null,
      child: ExcludeSemantics(
        child: Focus(
          focusNode: _focus,
          onKeyEvent: _onKey,
          child: GestureDetector(
            key: widget.buttonKey,
            behavior: HitTestBehavior.opaque,
            onTap: enabled ? _activate : null,
            child: Opacity(
              opacity: enabled ? 1 : 0.4,
              child: Container(
                constraints: BoxConstraints(
                  minHeight: 48,
                  minWidth: widget.minWidth,
                ),
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: widget.background,
                  borderRadius: _petal(14),
                  border: Border.all(
                    color: _focused
                        ? p.accent
                        : (widget.borderColor ?? widget.background),
                    width: _focused ? 2 : 1,
                  ),
                ),
                child: Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SukoonTypeScaleV26.body(widget.foreground)
                      .copyWith(fontWeight: FontWeight.w700, height: 1.5),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Sheet shell shared by the export and diff sheets: solid surface,
/// petal top corners, drag handle, scrollable body.
Widget _sheetShell({
  required Key bodyKey,
  required SukoonV28Palette p,
  required List<Widget> children,
}) {
  return Container(
    key: bodyKey,
    decoration: BoxDecoration(
      color: p.surface,
      borderRadius: const BorderRadiusDirectional.only(
        topStart: Radius.circular(24),
        topEnd: Radius.circular(24),
        bottomEnd: Radius.circular(8),
      ),
      border: Border.all(color: p.hairline),
    ),
    child: SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: p.hairline,
                    borderRadius: _petal(3),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ...children,
            ],
          ),
        ),
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// 1. Dual-room live scene island — two rooms transitioning together
// ---------------------------------------------------------------------------

/// One room's day scenes for [SukoonDualRoomLiveIslandV51]: a stable
/// [id], an Arabic [name], and its own [points] (each room keeps its
/// own curve, so one room's «عمل» never moves the other's).
class SukoonRoomSceneV51 {
  const SukoonRoomSceneV51({
    required this.id,
    required this.name,
    required this.points,
  });

  final String id;
  final String name;
  final List<SukoonScenePointV49> points;

  SukoonRoomSceneV51 copyWith({
    String? id,
    String? name,
    List<SukoonScenePointV49>? points,
  }) => SukoonRoomSceneV51(
    id: id ?? this.id,
    name: name ?? this.name,
    points: points ?? this.points,
  );

  @override
  bool operator ==(Object other) {
    if (other is! SukoonRoomSceneV51 ||
        other.id != id ||
        other.name != name ||
        other.points.length != points.length) {
      return false;
    }
    for (int i = 0; i < points.length; i++) {
      if (other.points[i] != points[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(id, name, Object.hashAll(points));

  @override
  String toString() =>
      'SukoonRoomSceneV51($id, $name, ${points.length} points)';
}

/// Both rooms' live transition state at one moment, from
/// [sukoonDualRoomTransitionV51]: each room's own
/// [SukoonSceneTransitionV50], plus whether the two transitions
/// overlap right now and which room changes soonest.
class SukoonDualRoomTransitionV51 {
  const SukoonDualRoomTransitionV51({
    required this.firstRoom,
    required this.secondRoom,
    required this.first,
    required this.second,
  });

  final SukoonRoomSceneV51 firstRoom;
  final SukoonRoomSceneV51 secondRoom;

  /// [firstRoom]'s live state (current/next scene, progress, temp).
  final SukoonSceneTransitionV50 first;

  /// [secondRoom]'s live state, computed at the same moment.
  final SukoonSceneTransitionV50 second;

  /// True when both rooms are inside their transition windows at
  /// once — the two ramps really are happening simultaneously.
  bool get bothTransitioning => first.transitioning && second.transitioning;

  /// True when at least one room is transitioning now.
  bool get anyTransitioning => first.transitioning || second.transitioning;

  /// Whole minutes until the sooner of the two next scenes.
  int get soonestMinutes => math.min(first.minutesToNext, second.minutesToNext);

  /// The room whose next scene lands first (the first room on a tie).
  SukoonRoomSceneV51 get soonestRoom =>
      first.minutesToNext <= second.minutesToNext ? firstRoom : secondRoom;

  /// The sooner transition itself (the first room's on a tie).
  SukoonSceneTransitionV50 get soonest =>
      first.minutesToNext <= second.minutesToNext ? first : second;

  @override
  bool operator ==(Object other) =>
      other is SukoonDualRoomTransitionV51 &&
      other.firstRoom == firstRoom &&
      other.secondRoom == secondRoom &&
      other.first == first &&
      other.second == second;

  @override
  int get hashCode => Object.hash(firstRoom, secondRoom, first, second);

  @override
  String toString() =>
      'SukoonDualRoomTransitionV51(first: $first, second: $second, '
      'bothTransitioning: $bothTransitioning, '
      'soonestMinutes: $soonestMinutes)';
}

/// The simultaneous live state of two rooms at [nowHour] (fractional,
/// wrapped into ٠–٢٤), each through [sukoonSceneTransitionV50] with
/// the same [transitionMinutes] window.
///
/// Throws [ArgumentError] when either room has no scene points —
/// a room with no curve has no live state to show beside the other.
SukoonDualRoomTransitionV51 sukoonDualRoomTransitionV51({
  required SukoonRoomSceneV51 first,
  required SukoonRoomSceneV51 second,
  required double nowHour,
  int transitionMinutes = 30,
}) {
  if (first.points.isEmpty) {
    throw ArgumentError.value(first, 'first', 'room must have scene points');
  }
  if (second.points.isEmpty) {
    throw ArgumentError.value(second, 'second', 'room must have scene points');
  }
  return SukoonDualRoomTransitionV51(
    firstRoom: first,
    secondRoom: second,
    first: sukoonSceneTransitionV50(
      first.points,
      nowHour,
      transitionMinutes: transitionMinutes,
    ),
    second: sukoonSceneTransitionV50(
      second.points,
      nowHour,
      transitionMinutes: transitionMinutes,
    ),
  );
}

/// Two rooms' live transitions inside ONE black island.
///
/// Each room keeps its own day curve; the island (٩٢٪ width, centred,
/// never clipped) stacks both rooms under one header — name,
/// «الآن: صباح ← عمل · ٢٣٫٠°» (or «التالي عمل — ١٤:٠٠» outside the
/// window), its own sage progress bar, and the minutes left — with a
/// summary naming whether both rooms are transitioning together,
/// one is, or neither (and which changes soonest). A room with no
/// points says so honestly instead of inventing a scene.
///
/// Above the island, each room is a ٥٦px selectable row (tap,
/// Enter/Space; semantics button + selected). Dragging a row
/// vertically, pressing ↑/↓ on it, or the ±٠٫٥° buttons adjust that
/// room's NEXT scene temperature (snap ٠٫٥, clamp ١٦–٣٠) and fire
/// [onRoomChanged] with (roomId, points sorted by hour) — the other
/// room is never touched.
class SukoonDualRoomLiveIslandV51 extends StatefulWidget {
  const SukoonDualRoomLiveIslandV51({
    super.key,
    required this.firstRoom,
    required this.secondRoom,
    required this.currentHour,
    required this.onRoomChanged,
    this.onSelectRoom,
    this.transitionMinutes = 30,
    this.dark = false,
  });

  final SukoonRoomSceneV51 firstRoom;
  final SukoonRoomSceneV51 secondRoom;

  /// Fractional hour carrying both rooms' live island.
  final double currentHour;

  /// Fires with (roomId, that room's points sorted by hour) after a
  /// next-scene temperature edit in either room.
  final void Function(String roomId, List<SukoonScenePointV49> points)
  onRoomChanged;

  /// Fires with the room id when a room row is selected.
  final ValueChanged<String>? onSelectRoom;

  /// Length of the ramp into each scene, in minutes (both rooms).
  final int transitionMinutes;
  final bool dark;

  @override
  State<SukoonDualRoomLiveIslandV51> createState() =>
      _SukoonDualRoomLiveIslandV51State();
}

class _SukoonDualRoomLiveIslandV51State
    extends State<SukoonDualRoomLiveIslandV51> {
  static const double _minTemp = 16;
  static const double _maxTemp = 30;
  static const double _dragRangePx = 120;

  late SukoonRoomSceneV51 _first = _sortedRoom(widget.firstRoom);
  late SukoonRoomSceneV51 _second = _sortedRoom(widget.secondRoom);
  late String _selectedId = widget.firstRoom.id;
  final Map<String, FocusNode> _focusNodes = <String, FocusNode>{};

  Offset? _dragStart;
  String _dragRoomId = '';
  double _dragStartTemp = 0;

  static SukoonRoomSceneV51 _sortedRoom(SukoonRoomSceneV51 room) =>
      room.copyWith(
        points: List<SukoonScenePointV49>.of(room.points)
          ..sort((a, b) => a.hour.compareTo(b.hour)),
      );

  @override
  void didUpdateWidget(SukoonDualRoomLiveIslandV51 old) {
    super.didUpdateWidget(old);
    if (widget.firstRoom != old.firstRoom) {
      _first = _sortedRoom(widget.firstRoom);
    }
    if (widget.secondRoom != old.secondRoom) {
      _second = _sortedRoom(widget.secondRoom);
    }
    if (_selectedId != _first.id && _selectedId != _second.id) {
      _selectedId = _first.id;
    }
  }

  @override
  void dispose() {
    for (final FocusNode node in _focusNodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  FocusNode _focusFor(String id) => _focusNodes.putIfAbsent(
    id,
    () => FocusNode(debugLabel: 'SukoonDualRoomLiveIslandV51-$id'),
  );

  List<SukoonRoomSceneV51> get _rooms => <SukoonRoomSceneV51>[_first, _second];

  SukoonRoomSceneV51 get _selected =>
      _selectedId == _second.id ? _second : _first;

  SukoonSceneTransitionV50? _transitionOf(SukoonRoomSceneV51 room) =>
      room.points.isEmpty
      ? null
      : sukoonSceneTransitionV50(
          room.points,
          widget.currentHour,
          transitionMinutes: widget.transitionMinutes,
        );

  void _select(SukoonRoomSceneV51 room) {
    _focusFor(room.id).requestFocus();
    if (room.id == _selectedId) return;
    setState(() => _selectedId = room.id);
    HapticFeedback.selectionClick();
    widget.onSelectRoom?.call(room.id);
  }

  /// Set [room]'s next-scene temperature: snap ٠٫٥, clamp ١٦–٣٠,
  /// emit that room only, sorted by hour.
  void _setNextTemp(SukoonRoomSceneV51 room, double raw) {
    final SukoonSceneTransitionV50? t = _transitionOf(room);
    if (t == null) return;
    final double next = _snap(
      raw.clamp(_minTemp, _maxTemp),
      0.5,
    ).clamp(_minTemp, _maxTemp);
    final int index = room.points.indexWhere(
      (SukoonScenePointV49 p) =>
          p.label == t.next.label && p.hour == t.next.hour,
    );
    if (index < 0 || room.points[index].temp == next) return;
    final List<SukoonScenePointV49> points = List<SukoonScenePointV49>.of(
      room.points,
    );
    points[index] = points[index].copyWith(temp: next);
    points.sort((a, b) => a.hour.compareTo(b.hour));
    setState(() {
      if (room.id == _first.id) {
        _first = _first.copyWith(points: points);
      } else {
        _second = _second.copyWith(points: points);
      }
    });
    HapticFeedback.selectionClick();
    widget.onRoomChanged(
      room.id,
      List<SukoonScenePointV49>.unmodifiable(points),
    );
  }

  void _stepNextTemp(SukoonRoomSceneV51 room, double delta) {
    final SukoonSceneTransitionV50? t = _transitionOf(room);
    if (t == null) return;
    _setNextTemp(room, t.next.temp + delta);
  }

  KeyEventResult _onRoomKey(
    SukoonRoomSceneV51 room,
    FocusNode node,
    KeyEvent event,
  ) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.space ||
        key == LogicalKeyboardKey.numpadEnter) {
      _select(room);
    } else if (key == LogicalKeyboardKey.arrowUp) {
      _select(room);
      _stepNextTemp(room, 0.5);
    } else if (key == LogicalKeyboardKey.arrowDown) {
      _select(room);
      _stepNextTemp(room, -0.5);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  String _line1(SukoonRoomSceneV51 room, SukoonSceneTransitionV50? t) {
    if (t == null) return '${room.name}: لا مشهد في اليوم بعد';
    if (t.transitioning) {
      return '${room.name}: الآن ${t.current.label} ← ${t.next.label} · '
          '${_fmtTemp(t.currentTemp)}°';
    }
    return '${room.name}: التالي ${t.next.label} — '
        '${_fmtClock(t.next.hour)} · ${_fmtTemp(t.next.temp)}°';
  }

  String _line2(SukoonSceneTransitionV50? t) {
    if (t == null) return 'أضف نقطة مشهد';
    if (t.transitioning) {
      return '${_minutesText(t.minutesToNext)} حتى ${t.next.label}';
    }
    return t.nextIsTomorrow
        ? 'غدًا بعد ${_minutesText(t.minutesToNext)}'
        : 'بعد ${_minutesText(t.minutesToNext)}';
  }

  String get _summary {
    final SukoonSceneTransitionV50? a = _transitionOf(_first);
    final SukoonSceneTransitionV50? b = _transitionOf(_second);
    if (a == null || b == null) {
      return 'غرفة بلا مشاهد — أضف نقاطها لترى الانتقالين معًا';
    }
    final SukoonDualRoomTransitionV51 dual = SukoonDualRoomTransitionV51(
      firstRoom: _first,
      secondRoom: _second,
      first: a,
      second: b,
    );
    if (dual.bothTransitioning) return 'الغرفتان تنتقلان الآن معًا';
    if (dual.anyTransitioning) {
      final SukoonRoomSceneV51 moving = a.transitioning ? _first : _second;
      return 'غرفة واحدة تنتقل الآن — ${moving.name}';
    }
    return 'لا انتقال الآن — الأقرب ${dual.soonestRoom.name} '
        'بعد ${_minutesText(dual.soonestMinutes)}';
  }

  Widget _roomRow(SukoonV28Palette p, SukoonRoomSceneV51 room) {
    final bool selected = room.id == _selectedId;
    final SukoonSceneTransitionV50? t = _transitionOf(room);
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label:
          '${_line1(room, t)}، ${_line2(t)}'
          '${selected ? '، محددة' : ''}، اسحب عموديًا أو استخدم الأسهم '
          'لتعديل حرارة المشهد التالي',
      onTap: () => _select(room),
      onIncrease: t == null ? null : () => _stepNextTemp(room, 0.5),
      onDecrease: t == null ? null : () => _stepNextTemp(room, -0.5),
      child: ExcludeSemantics(
        child: Focus(
          focusNode: _focusFor(room.id),
          onKeyEvent: (FocusNode node, KeyEvent event) =>
              _onRoomKey(room, node, event),
          child: GestureDetector(
            key: ValueKey<String>('dual-room-row-v51-${room.id}'),
            behavior: HitTestBehavior.opaque,
            onTap: () => _select(room),
            onPanDown: (DragDownDetails d) {
              _dragStart = d.localPosition;
              _dragRoomId = room.id;
              _dragStartTemp = t?.next.temp ?? 0;
            },
            onPanStart: (DragStartDetails d) => _select(room),
            onPanUpdate: (DragUpdateDetails d) {
              final Offset? start = _dragStart;
              if (start == null || _dragRoomId != room.id || t == null) {
                return;
              }
              final double dy = d.localPosition.dy - start.dy;
              if (dy.abs() < 8) return;
              _setNextTemp(
                room,
                _dragStartTemp - dy / _dragRangePx * (_maxTemp - _minTemp),
              );
            },
            onPanEnd: (DragEndDetails d) => _dragStart = null,
            onPanCancel: () => _dragStart = null,
            child: Container(
              constraints: const BoxConstraints(minHeight: 56),
              padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 12, 8),
              decoration: BoxDecoration(
                color: selected
                    ? Color.lerp(p.accent, p.surface, 0.86)!
                    : p.surface,
                borderRadius: _petal(16),
                border: Border.all(
                  color: selected ? p.accent : p.hairline,
                  width: selected ? 2 : 1,
                ),
              ),
              child: Row(
                children: <Widget>[
                  if (selected)
                    SukoonSeedMarkV26(size: 9, color: p.seed)
                  else
                    SukoonSeedMarkV26(size: 9, color: p.muted),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          room.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SukoonTypeScaleV26.body(
                            p.ink,
                          ).copyWith(fontWeight: FontWeight.w800, height: 1.5),
                        ),
                        Text(
                          t == null
                              ? 'لا مشهد في اليوم بعد'
                              : t.transitioning
                              ? '${t.current.label} ← ${t.next.label} · '
                                    '${_fmtTemp(t.currentTemp)}°'
                              : 'التالي ${t.next.label} — '
                                    '${_fmtClock(t.next.hour)} · '
                                    '${_fmtTemp(t.next.temp)}°',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SukoonTypeScaleV26.caption(p.muted)
                              .copyWith(height: 1.5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    t == null ? '—' : '${_fmtTemp(t.currentTemp)}°',
                    maxLines: 1,
                    style: SukoonTypeScaleV26.body(p.accent)
                        .copyWith(fontWeight: FontWeight.w800, height: 1.5),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _islandRoom(SukoonV28Palette p, SukoonRoomSceneV51 room) {
    final SukoonSceneTransitionV50? t = _transitionOf(room);
    final Color mutedOnIsland = Color.lerp(p.onIsland, p.island, 0.28)!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          key: ValueKey<String>('dual-room-line1-v51-${room.id}'),
          _line1(room, t),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: SukoonTypeScaleV26.body(p.onIsland)
              .copyWith(fontWeight: FontWeight.w800, height: 1.5),
        ),
        const SizedBox(height: 6),
        Row(
          children: <Widget>[
            Expanded(
              child: Container(
                key: ValueKey<String>('dual-room-progress-v51-${room.id}'),
                height: 8,
                decoration: BoxDecoration(
                  color: Color.lerp(p.island, p.onIsland, 0.18)!,
                  borderRadius: _petal(4),
                ),
                child: FractionallySizedBox(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: _clamp01(t?.progress ?? 0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: p.accent,
                      borderRadius: _petal(4),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                key: ValueKey<String>('dual-room-line2-v51-${room.id}'),
                _line2(t),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SukoonTypeScaleV26.caption(mutedOnIsland)
                    .copyWith(height: 1.5),
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final SukoonRoomSceneV51 selected = _selected;
    final SukoonSceneTransitionV50? selectedT = _transitionOf(selected);
    final String summary = _summary;
    final String islandLabel =
        '${_line1(_first, _transitionOf(_first))}، '
        '${_line2(_transitionOf(_first))}، '
        '${_line1(_second, _transitionOf(_second))}، '
        '${_line2(_transitionOf(_second))}، $summary';

    return Container(
      key: const ValueKey<String>('dual-room-live-v51'),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 12),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: _petal(20),
        border: Border.all(color: p.hairline),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              SukoonSeedMarkV26(size: 9, color: p.seed),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'غرفتين في جزيرة واحدة',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SukoonTypeScaleV26.title(p.ink),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                key: const ValueKey<String>('dual-room-readout-v51'),
                'الآن ${_fmtClock(widget.currentHour)}',
                maxLines: 1,
                style: SukoonTypeScaleV26.caption(p.accent)
                    .copyWith(fontWeight: FontWeight.w800, height: 1.5),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (int i = 0; i < _rooms.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(height: 8),
            _roomRow(p, _rooms[i]),
          ],
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  selectedT == null
                      ? 'لا مشهد تالٍ في ${selected.name}'
                      : '${selectedT.next.label} في ${selected.name}: '
                            '${_fmtTemp(selectedT.next.temp)}°',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SukoonTypeScaleV26.caption(p.muted)
                      .copyWith(fontWeight: FontWeight.w700, height: 1.5),
                ),
              ),
              const SizedBox(width: 8),
              _SeedButton(
                buttonKey: const ValueKey<String>('dual-room-temp-down-v51'),
                label: '− ٠٫٥°',
                semanticLabel:
                    'خفض حرارة المشهد التالي في ${selected.name} نصف درجة',
                background: p.surface,
                foreground: p.accent,
                borderColor: p.hairline,
                dark: widget.dark,
                minWidth: 64,
                onTap: selectedT == null
                    ? null
                    : () => _stepNextTemp(selected, -0.5),
              ),
              const SizedBox(width: 8),
              _SeedButton(
                buttonKey: const ValueKey<String>('dual-room-temp-up-v51'),
                label: '+ ٠٫٥°',
                semanticLabel:
                    'رفع حرارة المشهد التالي في ${selected.name} نصف درجة',
                background: p.buttonBackground,
                foreground: p.buttonForeground,
                dark: widget.dark,
                minWidth: 64,
                onTap: selectedT == null
                    ? null
                    : () => _stepNextTemp(selected, 0.5),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // ONE black island, both rooms: ٩٢٪ width, centred, never
          // clipped — two simultaneous transitions, one surface.
          Align(
            alignment: Alignment.center,
            child: FractionallySizedBox(
              widthFactor: 0.92,
              child: Semantics(
                container: true,
                liveRegion: true,
                label: islandLabel,
                child: ExcludeSemantics(
                  child: Container(
                    key: const ValueKey<String>('dual-room-island-v51'),
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      16,
                      12,
                      16,
                      12,
                    ),
                    decoration: BoxDecoration(
                      color: p.island,
                      borderRadius: _petal(20),
                      border: Border.all(
                        color: Color.lerp(p.island, p.onIsland, 0.32)!,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            SukoonSeedMarkV26(size: 9, color: p.seed),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                key: const ValueKey<String>(
                                  'dual-room-summary-v51',
                                ),
                                summary,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style:
                                    SukoonTypeScaleV26.caption(
                                      Color.lerp(p.onIsland, p.island, 0.2)!,
                                    ).copyWith(
                                      fontWeight: FontWeight.w800,
                                      height: 1.5,
                                    ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        _islandRoom(p, _first),
                        const SizedBox(height: 10),
                        Container(
                          height: 1,
                          color: Color.lerp(p.island, p.onIsland, 0.32)!,
                        ),
                        const SizedBox(height: 10),
                        _islandRoom(p, _second),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 2. Range compare export bundle — CSV + Markdown, one host call
// ---------------------------------------------------------------------------

/// An export bundle: the same comparison as two named files at once
/// — CSV for machines, Markdown for people — handed to the host
/// adapter in ONE callback. The library only describes the files;
/// the host app decides where they go (share sheet, download,
/// documents folder) — the library writes no files itself.
class SukoonExportBundleV51 {
  const SukoonExportBundleV51({required this.files});

  /// Exactly two files from [sukoonCompareBundleV51]: CSV first,
  /// then Markdown.
  final List<SukoonExportFileV50> files;

  /// The CSV file (`text/csv`).
  SukoonExportFileV50 get csv =>
      files.firstWhere((SukoonExportFileV50 f) => f.mimeType == 'text/csv');

  /// The Markdown file (`text/markdown`).
  SukoonExportFileV50 get markdown => files.firstWhere(
    (SukoonExportFileV50 f) => f.mimeType == 'text/markdown',
  );

  /// Both filenames, in bundle order.
  List<String> get filenames => <String>[
    for (final SukoonExportFileV50 file in files) file.filename,
  ];

  /// «sukoon-compare.csv + sukoon-compare.md» — for status lines.
  String get joinedNames => filenames.join(' + ');

  /// Total content length across both files, in characters.
  int get totalChars =>
      files.fold(0, (int sum, SukoonExportFileV50 f) => sum + f.content.length);

  @override
  bool operator ==(Object other) {
    if (other is! SukoonExportBundleV51 || other.files.length != files.length) {
      return false;
    }
    for (int i = 0; i < files.length; i++) {
      if (other.files[i] != files[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(files);

  @override
  String toString() => 'SukoonExportBundleV51($joinedNames, $totalChars chars)';
}

/// The period comparison over [range] as a two-file bundle.
///
/// Both files come from [sukoonCompareFileV50] over the same range —
/// `[baseName].csv` (`text/csv`, machine headers, Latin digits) then
/// `[baseName].md` (`text/markdown`, Arabic table) — so their counts
/// and basis-point shares (summing to ١٠٠٠٠ whenever anything is in
/// range) always agree. [baseName] is trimmed, a trailing `.csv` /
/// `.md` is stripped so extensions never double, and path-hostile
/// characters (`/ \ : * ? " < > |`) become `-`. Throws
/// [ArgumentError] when nothing usable remains of [baseName].
/// Same input, same bundle, always.
SukoonExportBundleV51 sukoonCompareBundleV51({
  required List<SukoonPeriodDataV49> periods,
  required RangeValues range,
  required String unit,
  String baseName = 'sukoon-compare',
}) {
  String base = baseName.trim();
  final String lower = base.toLowerCase();
  if (lower.endsWith('.csv')) {
    base = base.substring(0, base.length - 4).trim();
  } else if (lower.endsWith('.md')) {
    base = base.substring(0, base.length - 3).trim();
  }
  base = base.replaceAll(RegExp(r'[/\\:*?"<>|]'), '-').trim();
  if (base.isEmpty) {
    throw ArgumentError.value(baseName, 'baseName', 'must name the files');
  }
  return SukoonExportBundleV51(
    files: List<SukoonExportFileV50>.unmodifiable(<SukoonExportFileV50>[
      sukoonCompareFileV50(
        periods: periods,
        range: range,
        unit: unit,
        format: SukoonCompareExportFormatV49.csv,
        baseName: base,
      ),
      sukoonCompareFileV50(
        periods: periods,
        range: range,
        unit: unit,
        format: SukoonCompareExportFormatV49.markdown,
        baseName: base,
      ),
    ]),
  );
}

/// Each count's share of the total in basis points (١٠٠٠٠ =
/// ١٠٠٫٠٠٪), largest-remainder method: shares sum to exactly ١٠٠٠٠
/// whenever the total is positive; a zero total gives all zeros.
List<int> _sharesBasisPoints(List<int> counts) {
  final int total = counts.fold(0, (int sum, int c) => sum + c);
  if (total <= 0) return List<int>.filled(counts.length, 0);
  final List<int> shares = <int>[
    for (final int c in counts) (c * 10000) ~/ total,
  ];
  int leftover = 10000 - shares.fold(0, (int sum, int s) => sum + s);
  final List<int> order = List<int>.generate(counts.length, (int i) => i)
    ..sort((int a, int b) {
      final int remA = (counts[a] * 10000) % total;
      final int remB = (counts[b] * 10000) % total;
      return remA != remB ? remB.compareTo(remA) : a.compareTo(b);
    });
  for (final int i in order) {
    if (leftover <= 0) break;
    shares[i]++;
    leftover--;
  }
  return shares;
}

int _countInRange(List<double> values, double start, double end) =>
    values.where((double v) => v >= start && v <= end).length;

/// Dual-seed range compare (up to four periods) exporting a bundle.
///
/// Surface as v50: period ٠ solid sage fill, ١ solid outline, ٢
/// dashed, ٣ dotted; seeds never cross (one step of daylight, the
/// stationary twin never dragged); RTL honoured in curves, fill,
/// gestures and keyboard. The button opens the sheet: a draft range,
/// the counts/shares table (summing to ١٠٠٠٠), and ONE bundle button
/// that builds [sukoonCompareBundleV51] from the draft — CSV and
/// Markdown files together — and hands both to the host adapter
/// [onExportBundle] in a single call; both filenames (and contents)
/// are shown in the sheet and, after closing, under the button.
/// «تأكيد» applies the draft range to the surface, «إلغاء» discards
/// it. The library writes no files.
class SukoonRangeCompareBundleV51 extends StatefulWidget {
  const SukoonRangeCompareBundleV51({
    super.key,
    required this.periods,
    required this.min,
    required this.max,
    required this.unit,
    required this.onExportBundle,
    this.dark = false,
  }) : assert(max > min, 'max must exceed min');

  final List<SukoonPeriodDataV49> periods;
  final double min;
  final double max;

  /// Unit label carried into the range text and the exported file.
  final String unit;

  /// Host adapter receiving each exported bundle — CSV and Markdown
  /// files together, in one call. Saving/sharing them is the host's
  /// job.
  final ValueChanged<SukoonExportBundleV51> onExportBundle;
  final bool dark;

  /// Basis-point shares, largest remainder — see [sukoonCompareBundleV51].
  static List<int> sharesBasisPoints(List<int> counts) =>
      _sharesBasisPoints(counts);

  @override
  State<SukoonRangeCompareBundleV51> createState() =>
      _SukoonRangeCompareBundleV51State();
}

class _SukoonRangeCompareBundleV51State
    extends State<SukoonRangeCompareBundleV51> {
  late double _start;
  late double _end;
  SukoonExportBundleV51? _lastBundle;

  List<SukoonPeriodDataV49> get _periods => widget.periods.length <= 4
      ? widget.periods
      : widget.periods.sublist(0, 4);

  double get _span => widget.max - widget.min;
  double get _step => _span >= 20 ? 1 : _span / 20;

  @override
  void initState() {
    super.initState();
    // Start on the middle three-fifths so counts read immediately.
    _start = _snap(widget.min + _span * 0.2, _step);
    _end = _snap(widget.max - _span * 0.2, _step);
    final (double start, double end) = _separated(_start, _end);
    _start = start;
    _end = end;
  }

  @override
  void didUpdateWidget(SukoonRangeCompareBundleV51 old) {
    super.didUpdateWidget(old);
    if (widget.min != old.min || widget.max != old.max) {
      _start = _start.clamp(widget.min, widget.max);
      _end = _end.clamp(widget.min, widget.max);
      final (double start, double end) = _separated(_start, _end);
      _start = start;
      _end = end;
    }
  }

  (double, double) _separated(double start, double end) {
    if (end - start >= _step) return (start, end);
    final double nextEnd = math.min(widget.max, start + _step);
    return (math.min(start, nextEnd - _step), nextEnd);
  }

  String _rangeText(double start, double end) {
    final String base = '${_fmtNumber(start)} – ${_fmtNumber(end)}';
    return widget.unit.isEmpty ? base : '$base ${widget.unit}';
  }

  double _fractionOf(double v) => _clamp01((v - widget.min) / _span);

  String _countText(SukoonPeriodDataV49 period, double start, double end) =>
      'داخل النطاق ${_arDigits(_countInRange(period.values, start, end))} '
      'من ${_arDigits(period.values.length)}';

  (double, double) _clampedSpan(double start, double end, {int? seed}) {
    double nextStart = start.clamp(widget.min, widget.max);
    double nextEnd = end.clamp(widget.min, widget.max);
    if (nextEnd - nextStart < _step) {
      if (seed == 0) {
        nextStart = nextEnd - _step;
      } else if (seed == 1) {
        nextEnd = nextStart + _step;
      } else {
        (nextStart, nextEnd) = _separated(nextStart, nextEnd);
      }
    }
    return (nextStart, nextEnd);
  }

  void _applyRange(double start, double end, {int? seed}) {
    final (double nextStart, double nextEnd) = _clampedSpan(
      start,
      end,
      seed: seed,
    );
    if (nextStart == _start && nextEnd == _end) return;
    setState(() {
      _start = nextStart;
      _end = nextEnd;
    });
    HapticFeedback.selectionClick();
  }

  void _moveSeed(int seed, double raw) {
    if (seed == 0) {
      _applyRange(raw, _end, seed: 0);
    } else {
      _applyRange(_start, raw, seed: 1);
    }
  }

  List<int> _buckets(List<double> values) {
    const int count = 24;
    final List<int> buckets = List<int>.filled(count, 0);
    for (final double v in values) {
      final int i = (_fractionOf(v) * count).floor().clamp(0, count - 1);
      buckets[i]++;
    }
    return buckets;
  }

  Future<void> _openSheet() async {
    HapticFeedback.selectionClick();
    final RangeValues? confirmed = await showModalBottomSheet<RangeValues>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0x00000000),
      builder: (BuildContext sheetContext) => _RangeBundleSheetBody(
        initial: RangeValues(_start, _end),
        periods: _periods,
        min: widget.min,
        max: widget.max,
        step: _step,
        unit: widget.unit,
        dark: widget.dark,
        clampSpan: _clampedSpan,
        onExportBundle: (SukoonExportBundleV51 bundle) {
          if (mounted) setState(() => _lastBundle = bundle);
          widget.onExportBundle(bundle);
        },
      ),
    );
    if (confirmed != null && mounted) {
      _applyRange(confirmed.start, confirmed.end);
    }
  }

  Widget _legendSwatch(SukoonV28Palette p, int index) {
    if (index == 2 || index == 3) {
      return CustomPaint(
        size: const Size(22, 14),
        painter: _PatternSwatchPainter(
          color: Color.lerp(p.accent, p.surface, index == 2 ? 0.3 : 0.45)!,
          dotted: index == 3,
        ),
      );
    }
    final bool filled = index == 0;
    return Container(
      width: 22,
      height: 14,
      decoration: BoxDecoration(
        color: filled ? Color.lerp(p.accent, p.surface, 0.38)! : p.surface,
        borderRadius: _petal(4),
        border: Border.all(
          color: filled ? p.accent : Color.lerp(p.accent, p.surface, 0.15)!,
          width: filled ? 1.5 : 2,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final List<SukoonPeriodDataV49> periods = _periods;
    final String rangeText = _rangeText(_start, _end);
    final String countsSummary = <String>[
      for (final SukoonPeriodDataV49 period in periods)
        '${period.label}: ${_countText(period, _start, _end)}',
    ].join(' · ');

    return Column(
      key: const ValueKey<String>('range-compare-file-v51'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            SukoonSeedMarkV26(size: 9, color: p.seed),
            const SizedBox(width: 10),
            Expanded(
              child: Semantics(
                label: 'النطاق المحدد: $rangeText',
                child: ExcludeSemantics(
                  child: Text(
                    rangeText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SukoonTypeScaleV26.title(p.ink),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Semantics(
          container: true,
          label:
              'مقارنة ${_arDigits(periods.length)} فترات من '
              '${_fmtNumber(widget.min)} إلى ${_fmtNumber(widget.max)}، '
              'المحدد $rangeText، $countsSummary',
          child: ExcludeSemantics(
            child: Container(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 12, 4),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: _petal(18),
                border: Border.all(color: p.hairline),
              ),
              child: CustomPaint(
                key: const ValueKey<String>('range-compare-curve-v51'),
                size: const Size(double.infinity, 104),
                painter: _ComparePainter(
                  periods: <List<int>>[
                    for (final SukoonPeriodDataV49 period in periods)
                      _buckets(period.values),
                  ],
                  startFraction: _fractionOf(_start),
                  endFraction: _fractionOf(_end),
                  rtl: rtl,
                  paleFill: Color.lerp(p.accent, p.surface, 0.78)!,
                  selectedFill: Color.lerp(p.accent, p.surface, 0.38)!,
                  line: p.accent,
                  secondLine: Color.lerp(p.accent, p.surface, 0.15)!,
                  thirdLine: Color.lerp(p.accent, p.surface, 0.3)!,
                  fourthLine: Color.lerp(p.accent, p.surface, 0.45)!,
                  hairline: p.hairline,
                ),
              ),
            ),
          ),
        ),
        _RangeTrackV51(
          trackKey: const ValueKey<String>('range-compare-track-v51'),
          start: _start,
          end: _end,
          min: widget.min,
          max: widget.max,
          step: _step,
          dark: widget.dark,
          onMoveSeed: _moveSeed,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              _fmtNumber(widget.min),
              style: SukoonTypeScaleV26.caption(p.muted),
            ),
            Text(
              _fmtNumber(widget.max),
              style: SukoonTypeScaleV26.caption(p.muted),
            ),
          ],
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < periods.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(height: 4),
          Semantics(
            liveRegion: true,
            label:
                '${periods[i].label}: ${_countText(periods[i], _start, _end)}',
            child: ExcludeSemantics(
              child: Row(
                children: <Widget>[
                  _legendSwatch(p, i),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      periods[i].label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SukoonTypeScaleV26.body(i == 0 ? p.ink : p.muted)
                          .copyWith(fontWeight: FontWeight.w700, height: 1.5),
                    ),
                  ),
                  Text(
                    key: ValueKey<String>('range-compare-count-v51-$i'),
                    _countText(periods[i], _start, _end),
                    maxLines: 1,
                    style: SukoonTypeScaleV26.body(p.muted),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 10),
        _SeedButton(
          buttonKey: const ValueKey<String>('range-compare-sheet-button-v51'),
          label: 'قارن وصدّر حزمة',
          semanticLabel: 'فتح ورقة مقارنة الفترات وتصدير حزمة CSV وMarkdown',
          background: p.buttonBackground,
          foreground: p.buttonForeground,
          dark: widget.dark,
          onTap: _openSheet,
        ),
        if (_lastBundle != null) ...<Widget>[
          const SizedBox(height: 8),
          Semantics(
            liveRegion: true,
            label: 'آخر حزمة مُصدَّرة: ${_lastBundle!.joinedNames}',
            child: ExcludeSemantics(
              child: Text(
                key: const ValueKey<String>(
                  'range-compare-bundle-filenames-v51',
                ),
                'تم تصدير الحزمة: ${_lastBundle!.joinedNames}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SukoonTypeScaleV26.body(p.accent)
                    .copyWith(fontWeight: FontWeight.w700, height: 1.5),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Dual-seed track shared by surface and sheet: 56px strip, seeds
/// stop one step short of each other, each its own semantics slider
/// with keyboard arrows (left increases in RTL).
class _RangeTrackV51 extends StatefulWidget {
  const _RangeTrackV51({
    required this.trackKey,
    required this.start,
    required this.end,
    required this.min,
    required this.max,
    required this.step,
    required this.dark,
    required this.onMoveSeed,
  });

  final Key trackKey;
  final double start;
  final double end;
  final double min;
  final double max;
  final double step;
  final bool dark;
  final void Function(int seed, double raw) onMoveSeed;

  @override
  State<_RangeTrackV51> createState() => _RangeTrackV51State();
}

class _RangeTrackV51State extends State<_RangeTrackV51> {
  int _active = 0;
  final FocusNode _focusStart = FocusNode(debugLabel: 'SukoonRangeStartV51');
  final FocusNode _focusEnd = FocusNode(debugLabel: 'SukoonRangeEndV51');

  @override
  void initState() {
    super.initState();
    _focusStart.addListener(_onFocusChange);
    _focusEnd.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _focusStart.removeListener(_onFocusChange);
    _focusEnd.removeListener(_onFocusChange);
    _focusStart.dispose();
    _focusEnd.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (_focusStart.hasFocus) _active = 0;
    if (_focusEnd.hasFocus) _active = 1;
    if (mounted) setState(() {});
  }

  double get _span => widget.max - widget.min;
  double _fractionOf(double v) => _clamp01((v - widget.min) / _span);

  void _stepSeed(int seed, int direction) {
    final double cur = seed == 0 ? widget.start : widget.end;
    widget.onMoveSeed(seed, cur + direction * widget.step);
  }

  int _nearestSeed(double fraction) {
    final double dStart = (fraction - _fractionOf(widget.start)).abs();
    final double dEnd = (fraction - _fractionOf(widget.end)).abs();
    return dStart <= dEnd ? 0 : 1;
  }

  void _fromLocal(double dx, double width, bool rtl) {
    if (width <= 0) return;
    final double f = _clamp01(rtl ? 1 - dx / width : dx / width);
    widget.onMoveSeed(_active, widget.min + f * _span);
  }

  KeyEventResult _onKey(int seed, FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowUp ||
        key ==
            (rtl
                ? LogicalKeyboardKey.arrowLeft
                : LogicalKeyboardKey.arrowRight)) {
      _active = seed;
      _stepSeed(seed, 1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown ||
        key ==
            (rtl
                ? LogicalKeyboardKey.arrowRight
                : LogicalKeyboardKey.arrowLeft)) {
      _active = seed;
      _stepSeed(seed, -1);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  Widget _seed(
    SukoonV28Palette p, {
    required int seed,
    required double center,
  }) {
    final bool active =
        _active == seed &&
        (seed == 0 ? _focusStart.hasFocus : _focusEnd.hasFocus);
    final double size = active ? 34 : 28;
    final double value = seed == 0 ? widget.start : widget.end;
    final String name = seed == 0 ? 'البداية' : 'النهاية';
    return PositionedDirectional(
      start: center - size / 2,
      top: 28 - size / 2,
      child: Semantics(
        container: true,
        slider: true,
        label: 'النطاق — $name',
        value: _fmtNumber(value),
        increasedValue: _fmtNumber(
          seed == 0
              ? math.min(value + widget.step, widget.end - widget.step)
              : math.min(value + widget.step, widget.max),
        ),
        decreasedValue: _fmtNumber(
          seed == 0
              ? math.max(value - widget.step, widget.min)
              : math.max(value - widget.step, widget.start + widget.step),
        ),
        onIncrease: () => _stepSeed(seed, 1),
        onDecrease: () => _stepSeed(seed, -1),
        child: ExcludeSemantics(
          child: Focus(
            focusNode: seed == 0 ? _focusStart : _focusEnd,
            onKeyEvent: (FocusNode node, KeyEvent event) =>
                _onKey(seed, node, event),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              curve: SukoonSeedMotionV41.sinkCurve,
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: _petal(size / 2),
                border: Border.all(color: p.accent, width: 2),
              ),
              child: Center(
                child: SukoonSeedMarkV26(size: active ? 11 : 9, color: p.seed),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final double startF = _fractionOf(widget.start);
    final double endF = _fractionOf(widget.end);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final double w = c.maxWidth;
        final double startCenter = startF * w;
        final double endCenter = endF * w;
        return Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: (PointerDownEvent e) {
            final double f = _clamp01(
              rtl ? 1 - e.localPosition.dx / w : e.localPosition.dx / w,
            );
            _active = _nearestSeed(f);
            (_active == 0 ? _focusStart : _focusEnd).requestFocus();
          },
          child: GestureDetector(
            key: widget.trackKey,
            behavior: HitTestBehavior.opaque,
            onTapDown: (TapDownDetails d) =>
                _fromLocal(d.localPosition.dx, w, rtl),
            onHorizontalDragStart: (DragStartDetails d) =>
                _fromLocal(d.localPosition.dx, w, rtl),
            onHorizontalDragUpdate: (DragUpdateDetails d) =>
                _fromLocal(d.localPosition.dx, w, rtl),
            child: SizedBox(
              height: 56,
              width: w,
              child: Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  PositionedDirectional(
                    start: 0,
                    end: 0,
                    top: 23,
                    child: Container(
                      height: 10,
                      decoration: BoxDecoration(
                        color: p.surface,
                        borderRadius: _petal(5),
                        border: Border.all(color: p.hairline),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    start: startCenter,
                    top: 23,
                    width: math.max(0, endCenter - startCenter),
                    child: Container(
                      height: 10,
                      decoration: BoxDecoration(
                        color: p.accent,
                        borderRadius: _petal(5),
                      ),
                    ),
                  ),
                  _seed(p, seed: 0, center: startCenter),
                  _seed(p, seed: 1, center: endCenter),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Sheet body: draft range, live table, one bundle button handing
/// BOTH files (CSV + Markdown) to the host adapter in a single call
/// (both filenames and contents shown after export), confirm applies
/// the draft, cancel discards it.
class _RangeBundleSheetBody extends StatefulWidget {
  const _RangeBundleSheetBody({
    required this.initial,
    required this.periods,
    required this.min,
    required this.max,
    required this.step,
    required this.unit,
    required this.dark,
    required this.clampSpan,
    required this.onExportBundle,
  });

  final RangeValues initial;
  final List<SukoonPeriodDataV49> periods;
  final double min;
  final double max;
  final double step;
  final String unit;
  final bool dark;
  final (double, double) Function(double start, double end, {int? seed})
  clampSpan;
  final ValueChanged<SukoonExportBundleV51> onExportBundle;

  @override
  State<_RangeBundleSheetBody> createState() => _RangeBundleSheetBodyState();
}

class _RangeBundleSheetBodyState extends State<_RangeBundleSheetBody> {
  late double _draftStart = widget.initial.start;
  late double _draftEnd = widget.initial.end;
  SukoonExportBundleV51? _exportedBundle;

  void _moveDraftSeed(int seed, double raw) {
    final (double start, double end) = seed == 0
        ? widget.clampSpan(raw, _draftEnd, seed: 0)
        : widget.clampSpan(_draftStart, raw, seed: 1);
    if (start == _draftStart && end == _draftEnd) return;
    setState(() {
      _draftStart = start;
      _draftEnd = end;
      // The shown bundle no longer matches the draft.
      _exportedBundle = null;
    });
    HapticFeedback.selectionClick();
  }

  void _exportBundle() {
    final SukoonExportBundleV51 bundle = sukoonCompareBundleV51(
      periods: widget.periods,
      range: RangeValues(_draftStart, _draftEnd),
      unit: widget.unit,
    );
    setState(() => _exportedBundle = bundle);
    // Host adapter: saving/sharing both files is the app's job; the
    // library writes no files itself.
    widget.onExportBundle(bundle);
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final List<int> counts = <int>[
      for (final SukoonPeriodDataV49 period in widget.periods)
        _countInRange(period.values, _draftStart, _draftEnd),
    ];
    final List<int> shares = _sharesBasisPoints(counts);
    final int totalCount = counts.fold(0, (int sum, int c) => sum + c);
    final int totalShare = shares.fold(0, (int sum, int s) => sum + s);
    final String draftText =
        '${_fmtNumber(_draftStart)} – ${_fmtNumber(_draftEnd)}'
        '${widget.unit.isEmpty ? '' : ' ${widget.unit}'}';

    Widget tableCell(
      String text, {
      Key? cellKey,
      bool strong = false,
      TextAlign align = TextAlign.start,
    }) {
      return Text(
        key: cellKey,
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: align,
        style: SukoonTypeScaleV26.body(strong ? p.ink : p.muted)
            .copyWith(fontWeight: strong ? FontWeight.w800 : FontWeight.w600),
      );
    }

    Widget filePreview(SukoonExportFileV50 file, String keyName) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            file.filename,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textDirection: TextDirection.ltr,
            style: SukoonTypeScaleV26.caption(p.accent)
                .copyWith(fontWeight: FontWeight.w800, height: 1.5),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 12, 10),
            decoration: BoxDecoration(
              color: Color.lerp(p.accent, p.surface, 0.88)!,
              borderRadius: _petal(14),
              border: Border.all(color: p.hairline),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 120),
              child: SingleChildScrollView(
                child: SelectableText(
                  file.content,
                  key: ValueKey<String>(keyName),
                  textDirection: file.mimeType == 'text/csv'
                      ? TextDirection.ltr
                      : TextDirection.rtl,
                  style: SukoonTypeScaleV26.caption(p.ink)
                      .copyWith(height: 1.8),
                ),
              ),
            ),
          ),
        ],
      );
    }

    return _sheetShell(
      bodyKey: const ValueKey<String>('range-compare-sheet-body-v51'),
      p: p,
      children: <Widget>[
        Row(
          children: <Widget>[
            SukoonSeedMarkV26(size: 9, color: p.seed),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'مقارنة الفترات وتصدير حزمة',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SukoonTypeScaleV26.title(p.ink),
              ),
            ),
            Text(
              key: const ValueKey<String>('range-compare-sheet-draft-v51'),
              draftText,
              maxLines: 1,
              style: SukoonTypeScaleV26.caption(p.accent)
                  .copyWith(fontWeight: FontWeight.w800, height: 1.5),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'حرّك النطاق المسودة، صدّر الحزمة (CSV وMarkdown معًا)، '
          'ثم أكّد للتطبيق أو ألغِ للتجاهل',
          style: SukoonTypeScaleV26.body(p.muted),
        ),
        _RangeTrackV51(
          trackKey: const ValueKey<String>('range-compare-sheet-track-v51'),
          start: _draftStart,
          end: _draftEnd,
          min: widget.min,
          max: widget.max,
          step: widget.step,
          dark: widget.dark,
          onMoveSeed: _moveDraftSeed,
        ),
        Row(
          children: <Widget>[
            Expanded(child: tableCell('الفترة', strong: true)),
            SizedBox(width: 92, child: tableCell('داخل النطاق', strong: true)),
            SizedBox(
              width: 84,
              child: tableCell('الحصة', strong: true, align: TextAlign.end),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(height: 1, color: p.hairline),
        for (int i = 0; i < widget.periods.length; i++) ...<Widget>[
          const SizedBox(height: 8),
          Semantics(
            liveRegion: true,
            label:
                '${widget.periods[i].label}: داخل النطاق '
                '${_arDigits(counts[i])} من '
                '${_arDigits(widget.periods[i].values.length)}، '
                'الحصة ${_fmtBasisPoints(shares[i])}',
            child: ExcludeSemantics(
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: tableCell(widget.periods[i].label, strong: i == 0),
                  ),
                  SizedBox(
                    width: 92,
                    child: tableCell(
                      '${_arDigits(counts[i])} من '
                      '${_arDigits(widget.periods[i].values.length)}',
                      cellKey: ValueKey<String>(
                        'range-compare-sheet-count-v51-$i',
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 84,
                    child: tableCell(
                      _fmtBasisPoints(shares[i]),
                      cellKey: ValueKey<String>('range-compare-share-v51-$i'),
                      strong: true,
                      align: TextAlign.end,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 8),
        Container(height: 1, color: p.hairline),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            Expanded(child: tableCell('المجموع', strong: true)),
            SizedBox(
              width: 92,
              child: tableCell(
                _arDigits(totalCount),
                cellKey: const ValueKey<String>(
                  'range-compare-sheet-total-count-v51',
                ),
                strong: true,
              ),
            ),
            SizedBox(
              width: 84,
              child: tableCell(
                _fmtBasisPoints(totalShare),
                cellKey: const ValueKey<String>(
                  'range-compare-sheet-total-share-v51',
                ),
                strong: true,
                align: TextAlign.end,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          'تصدير حزمة من ملفين',
          maxLines: 1,
          style: SukoonTypeScaleV26.caption(p.muted)
              .copyWith(fontWeight: FontWeight.w700, height: 1.5),
        ),
        const SizedBox(height: 6),
        _SeedButton(
          buttonKey: const ValueKey<String>('range-export-bundle-v51'),
          label: 'تصدير الحزمة CSV + Markdown',
          semanticLabel:
              'تصدير حزمة المقارنة: ملف CSV وملف Markdown معًا '
              'إلى التطبيق المضيف',
          background: _exportedBundle != null ? p.buttonBackground : p.surface,
          foreground: _exportedBundle != null ? p.buttonForeground : p.accent,
          borderColor: _exportedBundle != null
              ? p.buttonBackground
              : p.hairline,
          dark: widget.dark,
          onTap: _exportBundle,
        ),
        if (_exportedBundle != null) ...<Widget>[
          const SizedBox(height: 10),
          Semantics(
            liveRegion: true,
            label:
                'تم تصدير الحزمة: ${_exportedBundle!.joinedNames}، '
                'ملفان في نداء واحد',
            child: ExcludeSemantics(
              child: Text(
                key: const ValueKey<String>(
                  'range-export-bundle-filenames-v51',
                ),
                'تم تصدير الحزمة: ${_exportedBundle!.joinedNames}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SukoonTypeScaleV26.body(p.accent)
                    .copyWith(fontWeight: FontWeight.w800, height: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 8),
          filePreview(_exportedBundle!.csv, 'range-export-csv-content-v51'),
          const SizedBox(height: 8),
          filePreview(_exportedBundle!.markdown, 'range-export-md-content-v51'),
        ],
        const SizedBox(height: 14),
        Row(
          children: <Widget>[
            Expanded(
              child: _SeedButton(
                buttonKey: const ValueKey<String>(
                  'range-compare-sheet-confirm-v51',
                ),
                label: 'تأكيد',
                semanticLabel: 'تأكيد النطاق المسودة وتطبيقه',
                background: p.buttonBackground,
                foreground: p.buttonForeground,
                dark: widget.dark,
                onTap: () =>
                    Navigator.of(context)
                        .pop(RangeValues(_draftStart, _draftEnd)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SeedButton(
                buttonKey: const ValueKey<String>(
                  'range-compare-sheet-cancel-v51',
                ),
                label: 'إلغاء',
                semanticLabel: 'إلغاء النطاق المسودة وتجاهله',
                background: p.surface,
                foreground: p.accent,
                borderColor: p.hairline,
                dark: widget.dark,
                onTap: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Dashed or dotted petal outline for a legend swatch.
class _PatternSwatchPainter extends CustomPainter {
  const _PatternSwatchPainter({required this.color, required this.dotted});

  final Color color;
  final bool dotted;

  @override
  void paint(Canvas canvas, Size size) {
    final RRect rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(4),
    );
    final Path path = Path()..addRRect(rrect);
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (final metric in path.computeMetrics()) {
      final double step = dotted ? 5 : 8;
      final double dash = dotted ? 0.1 : 4.5;
      for (double d = 0; d < metric.length; d += step) {
        canvas.drawPath(
          metric.extractPath(d, math.min(d + dash, metric.length)),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_PatternSwatchPainter old) =>
      old.color != color || old.dotted != dotted;
}

/// Four distribution curves in one sage: fill, solid, dashed, dotted.
class _ComparePainter extends CustomPainter {
  const _ComparePainter({
    required this.periods,
    required this.startFraction,
    required this.endFraction,
    required this.rtl,
    required this.paleFill,
    required this.selectedFill,
    required this.line,
    required this.secondLine,
    required this.thirdLine,
    required this.fourthLine,
    required this.hairline,
  });

  final List<List<int>> periods;
  final double startFraction;
  final double endFraction;
  final bool rtl;
  final Color paleFill;
  final Color selectedFill;
  final Color line;
  final Color secondLine;
  final Color thirdLine;
  final Color fourthLine;
  final Color hairline;

  double _x(double fraction, double width) =>
      rtl ? width * (1 - fraction) : width * fraction;

  @override
  void paint(Canvas canvas, Size size) {
    final double baseline = size.height - 6;
    canvas.drawLine(
      Offset(0, baseline),
      Offset(size.width, baseline),
      Paint()
        ..color = hairline
        ..strokeWidth = 1,
    );
    if (periods.isEmpty) return;
    int peak = 1;
    for (final List<int> buckets in periods) {
      for (final int v in buckets) {
        if (v > peak) peak = v;
      }
    }

    List<Offset> pointsOf(List<int> buckets) => <Offset>[
      for (int i = 0; i < buckets.length; i++)
        Offset(
          _x((i + 0.5) / buckets.length, size.width),
          baseline - (buckets[i] / peak) * (baseline - 10),
        ),
    ];

    Path pathOf(List<Offset> points) {
      final Path path = Path()..moveTo(points.first.dx, points.first.dy);
      for (int i = 1; i < points.length; i++) {
        final Offset prev = points[i - 1];
        final Offset cur = points[i];
        final Offset mid = Offset(
          (prev.dx + cur.dx) / 2,
          (prev.dy + cur.dy) / 2,
        );
        if (i == 1) {
          path.lineTo(mid.dx, mid.dy);
        } else {
          path.quadraticBezierTo(prev.dx, prev.dy, mid.dx, mid.dy);
        }
        if (i == points.length - 1) {
          path.quadraticBezierTo(cur.dx, cur.dy, cur.dx, cur.dy);
        }
      }
      return path;
    }

    final List<Offset> first = pointsOf(periods.first);
    final Path fillPath = pathOf(first)
      ..lineTo(first.last.dx, baseline)
      ..lineTo(first.first.dx, baseline)
      ..close();
    canvas.drawPath(fillPath, Paint()..color = paleFill);
    final double spanLeft = _x(endFraction, size.width);
    final double spanRight = _x(startFraction, size.width);
    canvas.save();
    canvas.clipRect(
      Rect.fromLTRB(
        math.min(spanLeft, spanRight),
        0,
        math.max(spanLeft, spanRight),
        size.height,
      ),
    );
    canvas.drawPath(fillPath, Paint()..color = selectedFill);
    canvas.restore();
    canvas.drawPath(
      pathOf(first),
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    const List<double> dashSteps = <double>[0, 9, 6];
    const List<double> dashLengths = <double>[0, 5, 0.1];
    final List<Color> outlineColors = <Color>[
      secondLine,
      thirdLine,
      fourthLine,
    ];
    for (int i = 1; i < periods.length && i <= 3; i++) {
      final Path path = pathOf(pointsOf(periods[i]));
      final Paint paint = Paint()
        ..color = outlineColors[i - 1]
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      if (i == 1) {
        canvas.drawPath(path, paint);
      } else {
        for (final metric in path.computeMetrics()) {
          for (double d = 0; d < metric.length; d += dashSteps[i - 1]) {
            canvas.drawPath(
              metric.extractPath(
                d,
                math.min(d + dashLengths[i - 1], metric.length),
              ),
              paint,
            );
          }
        }
      }
    }
  }

  @override
  bool shouldRepaint(_ComparePainter old) {
    if (old.startFraction != startFraction ||
        old.endFraction != endFraction ||
        old.rtl != rtl ||
        old.paleFill != paleFill ||
        old.selectedFill != selectedFill ||
        old.line != line ||
        old.secondLine != secondLine ||
        old.thirdLine != thirdLine ||
        old.fourthLine != fourthLine ||
        old.hairline != hairline ||
        old.periods.length != periods.length) {
      return true;
    }
    for (int i = 0; i < periods.length; i++) {
      if (old.periods[i].length != periods[i].length) return true;
      for (int j = 0; j < periods[i].length; j++) {
        if (old.periods[i][j] != periods[i][j]) return true;
      }
    }
    return false;
  }
}

// ---------------------------------------------------------------------------
// 3. Room schedule merge — union of slots, diff preview first
// ---------------------------------------------------------------------------

/// The result of merging one room's schedule into another's, from
/// [sukoonScheduleMergeV51]: the union schedule, what it adds, what
/// it newly enables, what it keeps untouched, and the exact diff
/// preview ([diff], target → merged).
class SukoonScheduleMergeV51 {
  const SukoonScheduleMergeV51({
    required this.mergedRoom,
    required this.addedSlots,
    required this.newlyEnabledSlots,
    required this.keptSlots,
    required this.diff,
  });

  /// The target room carrying the merged (union) schedule. Its light
  /// and warmth are the target's own — merging moves slots only.
  final SukoonRoomScheduleV49 mergedRoom;

  /// Slots only the source had, appended in source order (enabled or
  /// not — an added disabled slot is still an addition).
  final List<SukoonScheduleSlotV49> addedSlots;

  /// Slots both rooms had where only the source enabled them; the
  /// merge enables them in the target (stored enabled here).
  final List<SukoonScheduleSlotV49> newlyEnabledSlots;

  /// Target slots the merge leaves exactly as they were.
  final List<SukoonScheduleSlotV49> keptSlots;

  /// Enabled-state diff, target → merged ([sukoonScheduleDiffV50]):
  /// the newly enabled slots plus any added enabled slot.
  final List<SukoonScheduleDiffV50> diff;

  /// The union schedule itself: target order first, then additions.
  List<SukoonScheduleSlotV49> get mergedSchedule => mergedRoom.schedule;

  /// How many slots the merge changes (added + newly enabled).
  int get changedCount => addedSlots.length + newlyEnabledSlots.length;

  /// True when the target already covers the source: nothing to do.
  bool get isNoop => changedCount == 0;

  @override
  bool operator ==(Object other) {
    bool sameSlots(
      List<SukoonScheduleSlotV49> a,
      List<SukoonScheduleSlotV49> b,
    ) {
      if (a.length != b.length) return false;
      for (int i = 0; i < a.length; i++) {
        if (a[i] != b[i]) return false;
      }
      return true;
    }

    if (other is! SukoonScheduleMergeV51 ||
        other.mergedRoom != mergedRoom ||
        !sameSlots(other.addedSlots, addedSlots) ||
        !sameSlots(other.newlyEnabledSlots, newlyEnabledSlots) ||
        !sameSlots(other.keptSlots, keptSlots) ||
        other.diff.length != diff.length) {
      return false;
    }
    for (int i = 0; i < diff.length; i++) {
      if (other.diff[i] != diff[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
    mergedRoom,
    Object.hashAll(addedSlots),
    Object.hashAll(newlyEnabledSlots),
    Object.hashAll(keptSlots),
    Object.hashAll(diff),
  );

  @override
  String toString() =>
      'SukoonScheduleMergeV51(added: ${addedSlots.length}, '
      'newlyEnabled: ${newlyEnabledSlots.length}, '
      'kept: ${keptSlots.length}, isNoop: $isNoop)';
}

/// Merge [source]'s schedule INTO [target]'s — a union, never a
/// replacement.
///
/// Slots match by label + hour + minute. The merged schedule holds
/// every slot either room had: target slots keep their order and
/// state, source-only slots are appended in source order, and a
/// slot enabled on either side ends enabled (logical OR). Merging
/// therefore never deletes a target slot and never disables one —
/// the opposite of the v51 copy, which replaced the target schedule
/// wholesale. Duplicate keys inside one schedule collapse to one
/// slot (enabled if any copy was). [SukoonScheduleMergeV51.diff] is
/// the exact preview of the enabled-state changes, and
/// [SukoonScheduleMergeV51.isNoop] is true when the target already
/// covers everything the source would bring.
SukoonScheduleMergeV51 sukoonScheduleMergeV51(
  SukoonRoomScheduleV49 source,
  SukoonRoomScheduleV49 target,
) {
  String keyOf(SukoonScheduleSlotV49 slot) =>
      '${slot.label}|${slot.hour}|${slot.minute}';

  final List<SukoonScheduleSlotV49> merged = <SukoonScheduleSlotV49>[];
  final Map<String, int> indexByKey = <String, int>{};
  void put(SukoonScheduleSlotV49 slot) {
    final String key = keyOf(slot);
    final int? at = indexByKey[key];
    if (at == null) {
      indexByKey[key] = merged.length;
      merged.add(slot);
    } else if (slot.enabled && !merged[at].enabled) {
      merged[at] = merged[at].copyWith(enabled: true);
    }
  }

  for (final SukoonScheduleSlotV49 slot in target.schedule) {
    put(slot);
  }
  final List<SukoonScheduleSlotV49> targetOnly = List<SukoonScheduleSlotV49>.of(
    merged,
  );
  final Set<String> targetKeys = <String>{
    for (final SukoonScheduleSlotV49 slot in targetOnly) keyOf(slot),
  };

  final List<SukoonScheduleSlotV49> added = <SukoonScheduleSlotV49>[];
  final List<SukoonScheduleSlotV49> newlyEnabled = <SukoonScheduleSlotV49>[];
  final Set<String> addedKeys = <String>{};
  final Set<String> reportedKeys = <String>{};
  for (final SukoonScheduleSlotV49 slot in source.schedule) {
    final String key = keyOf(slot);
    final int? at = indexByKey[key];
    if (at == null) {
      put(slot);
      if (addedKeys.add(key)) added.add(merged[indexByKey[key]!]);
    } else {
      final bool wasEnabled = merged[at].enabled;
      put(slot);
      // Only a slot the TARGET already had counts as newly enabled;
      // an added slot is reported as added, once, however many
      // duplicates of it the source carried.
      if (!wasEnabled &&
          merged[at].enabled &&
          targetKeys.contains(key) &&
          reportedKeys.add(key)) {
        newlyEnabled.add(merged[at]);
      }
    }
  }
  // An added slot first seen disabled, then enabled by a duplicate,
  // must read enabled in the report too.
  for (int i = 0; i < added.length; i++) {
    added[i] = merged[indexByKey[keyOf(added[i])]!];
  }

  final Set<String> changedKeys = <String>{
    for (final SukoonScheduleSlotV49 slot in newlyEnabled) keyOf(slot),
  };
  final List<SukoonScheduleSlotV49> kept = <SukoonScheduleSlotV49>[
    for (final SukoonScheduleSlotV49 slot in targetOnly)
      if (!changedKeys.contains(keyOf(slot))) slot,
  ];

  final SukoonRoomScheduleV49 mergedRoom = target.copyWith(
    schedule: List<SukoonScheduleSlotV49>.unmodifiable(merged),
  );
  return SukoonScheduleMergeV51(
    mergedRoom: mergedRoom,
    addedSlots: List<SukoonScheduleSlotV49>.unmodifiable(added),
    newlyEnabledSlots: List<SukoonScheduleSlotV49>.unmodifiable(newlyEnabled),
    keptSlots: List<SukoonScheduleSlotV49>.unmodifiable(kept),
    diff: sukoonScheduleDiffV50(target, mergedRoom),
  );
}

/// Room map + schedule editor + merge with a diff preview sheet.
///
/// Petal cells in a two-column plan (reading-start room first);
/// tapping selects. Dragging inside a room adjusts it — vertical
/// light (up brighter), horizontal warmth (toward the reading end
/// warmer), clamp ٠–١ snap ٠٫٠٥. Keyboard on a focused room:
/// Enter/Space select, arrows adjust. The selected room's schedule
/// chips toggle that room's slots only. Every change fires
/// [onChanged] with the whole updated rooms list.
///
/// Merging is preview-first and union-only: pick a target room, and
/// «معاينة الدمج» opens a sheet listing exactly what the union
/// ([sukoonScheduleMergeV51] selected → target) would do — slots
/// added to the target, slots newly enabled there, and how many stay
/// untouched; merging never deletes or disables a target slot, so
/// unlike the v50 copy nothing the target had can be lost.
/// «تأكيد الدمج» applies the merged schedule to the target and fires
/// [onChanged]; «إلغاء» discards and nothing changes. The button is
/// disabled explicitly — with the reason shown — when no target is
/// chosen, when there is no other room, or when the target already
/// covers the source (merge would be a no-op).
class SukoonRoomScheduleMergeV51 extends StatefulWidget {
  const SukoonRoomScheduleMergeV51({
    super.key,
    required this.rooms,
    required this.onChanged,
    this.dark = false,
  });

  final List<SukoonRoomScheduleV49> rooms;

  /// Fires with the whole rooms list after a toggle, a light/warmth
  /// adjustment, or a confirmed schedule merge.
  final ValueChanged<List<SukoonRoomScheduleV49>> onChanged;
  final bool dark;

  @override
  State<SukoonRoomScheduleMergeV51> createState() =>
      _SukoonRoomScheduleMergeV51State();
}

class _SukoonRoomScheduleMergeV51State
    extends State<SukoonRoomScheduleMergeV51> {
  static const double _step = 0.05;
  static const double _dragRangePx = 120;

  late List<SukoonRoomScheduleV49> _rooms = List<SukoonRoomScheduleV49>.of(
    widget.rooms,
  );
  late String? _selectedId = widget.rooms.isEmpty
      ? null
      : widget.rooms.first.id;
  String? _targetId;
  final Map<String, FocusNode> _focusNodes = <String, FocusNode>{};

  Offset? _dragStart;
  String _dragRoomId = '';
  double _dragStartLight = 0;
  double _dragStartWarmth = 0;
  int _dragMode = 0; // 0 undecided, 1 vertical (light), 2 horizontal (warmth)

  static bool _sameRooms(
    List<SukoonRoomScheduleV49> a,
    List<SukoonRoomScheduleV49> b,
  ) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  void didUpdateWidget(SukoonRoomScheduleMergeV51 old) {
    super.didUpdateWidget(old);
    if (!_sameRooms(widget.rooms, old.rooms)) {
      _rooms = List<SukoonRoomScheduleV49>.of(widget.rooms);
      if (!_rooms.any((room) => room.id == _selectedId)) {
        _selectedId = _rooms.isEmpty ? null : _rooms.first.id;
      }
      if (_targetId == _selectedId ||
          !_rooms.any((room) => room.id == _targetId)) {
        _targetId = null;
      }
    }
  }

  @override
  void dispose() {
    for (final FocusNode node in _focusNodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  FocusNode _focusFor(String id) => _focusNodes.putIfAbsent(
    id,
    () => FocusNode(debugLabel: 'SukoonRoomScheduleMergeV51-$id'),
  );

  SukoonRoomScheduleV49? get _selected {
    for (final SukoonRoomScheduleV49 room in _rooms) {
      if (room.id == _selectedId) return room;
    }
    return _rooms.isEmpty ? null : _rooms.first;
  }

  SukoonRoomScheduleV49? get _target {
    for (final SukoonRoomScheduleV49 room in _rooms) {
      if (room.id == _targetId) return room;
    }
    return null;
  }

  /// What merging the selected schedule into the target would do,
  /// or null without a distinct target.
  SukoonScheduleMergeV51? get _merge {
    final SukoonRoomScheduleV49? source = _selected;
    final SukoonRoomScheduleV49? target = _target;
    if (source == null || target == null || target.id == source.id) {
      return null;
    }
    return sukoonScheduleMergeV51(source, target);
  }

  int get _enabledTotal => _rooms.fold(
    0,
    (int sum, SukoonRoomScheduleV49 room) => sum + room.enabledSlots,
  );

  int get _slotsTotal => _rooms.fold(
    0,
    (int sum, SukoonRoomScheduleV49 room) => sum + room.schedule.length,
  );

  String _pct(double v) => '${_arDigits((_clamp01(v) * 100).round())}٪';

  void _emitRooms() {
    widget.onChanged(List<SukoonRoomScheduleV49>.unmodifiable(_rooms));
  }

  void _pick(SukoonRoomScheduleV49 room) {
    _focusFor(room.id).requestFocus();
    if (room.id == _selectedId) return;
    setState(() {
      _selectedId = room.id;
      if (_targetId == room.id) _targetId = null;
    });
    HapticFeedback.selectionClick();
  }

  void _apply(SukoonRoomScheduleV49 raw) {
    final SukoonRoomScheduleV49 next = raw.copyWith(
      light: _snap(_clamp01(raw.light), _step),
      warmth: _snap(_clamp01(raw.warmth), _step),
    );
    final int index = _rooms.indexWhere((room) => room.id == next.id);
    if (index < 0 || _rooms[index] == next) return;
    setState(() {
      _rooms = List<SukoonRoomScheduleV49>.of(_rooms);
      _rooms[index] = next;
    });
    HapticFeedback.selectionClick();
    _emitRooms();
  }

  void _toggleSlot(int slotIndex) {
    final SukoonRoomScheduleV49? room = _selected;
    if (room == null || slotIndex >= room.schedule.length) return;
    _apply(
      room.copyWith(
        schedule: <SukoonScheduleSlotV49>[
          for (int i = 0; i < room.schedule.length; i++)
            i == slotIndex
                ? room.schedule[i].copyWith(enabled: !room.schedule[i].enabled)
                : room.schedule[i],
        ],
      ),
    );
  }

  Future<void> _openMergeSheet() async {
    final SukoonRoomScheduleV49? source = _selected;
    final SukoonRoomScheduleV49? target = _target;
    if (source == null || target == null) return;
    final SukoonScheduleMergeV51? merge = _merge;
    if (merge == null || merge.isNoop) return;
    HapticFeedback.selectionClick();
    final bool? confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0x00000000),
      builder: (BuildContext sheetContext) => _ScheduleMergeSheetBody(
        sourceName: source.name,
        targetName: target.name,
        merge: merge,
        dark: widget.dark,
      ),
    );
    if (confirmed != true || !mounted) return;
    final int index = _rooms.indexWhere((room) => room.id == target.id);
    if (index < 0) return;
    setState(() {
      _rooms = List<SukoonRoomScheduleV49>.of(_rooms);
      _rooms[index] = merge.mergedRoom;
    });
    HapticFeedback.selectionClick();
    _emitRooms();
  }

  KeyEventResult _onRoomKey(
    SukoonRoomScheduleV49 room,
    FocusNode node,
    KeyEvent event,
  ) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.space ||
        key == LogicalKeyboardKey.numpadEnter) {
      _pick(room);
    } else if (key == LogicalKeyboardKey.arrowUp) {
      _apply(room.copyWith(light: room.light + _step));
    } else if (key == LogicalKeyboardKey.arrowDown) {
      _apply(room.copyWith(light: room.light - _step));
    } else if (key == LogicalKeyboardKey.arrowLeft) {
      _apply(room.copyWith(warmth: room.warmth + (rtl ? _step : -_step)));
    } else if (key == LogicalKeyboardKey.arrowRight) {
      _apply(room.copyWith(warmth: room.warmth + (rtl ? -_step : _step)));
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  Widget _roomCell(SukoonV28Palette p, SukoonRoomScheduleV49 room, bool rtl) {
    final bool selected = room.id == _selected?.id;
    final double dotSize = 10 + _clamp01(room.light) * 14;
    final Color dotColor = Color.lerp(p.accent, p.seed, _clamp01(room.warmth))!;
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label:
          '${room.name}، نور ${_pct(room.light)}، دفء ${_pct(room.warmth)}، '
          'الجداول المفعّلة ${_arDigits(room.enabledSlots)} من '
          '${_arDigits(room.schedule.length)}'
          '${selected ? '، محددة' : ''}',
      onTap: () => _pick(room),
      child: ExcludeSemantics(
        child: Focus(
          focusNode: _focusFor(room.id),
          onKeyEvent: (FocusNode node, KeyEvent event) =>
              _onRoomKey(room, node, event),
          child: GestureDetector(
            key: ValueKey<String>('room-merge-cell-v51-${room.id}'),
            behavior: HitTestBehavior.opaque,
            onTap: () => _pick(room),
            onPanDown: (DragDownDetails d) {
              _dragStart = d.localPosition;
              _dragMode = 0;
              _dragRoomId = room.id;
              _dragStartLight = room.light;
              _dragStartWarmth = room.warmth;
            },
            onPanStart: (DragStartDetails d) => _pick(room),
            onPanUpdate: (DragUpdateDetails d) {
              final Offset? start = _dragStart;
              if (start == null || _dragRoomId != room.id) return;
              final Offset delta = d.localPosition - start;
              if (_dragMode == 0) {
                if (delta.distance < 8) return;
                _dragMode = delta.dy.abs() >= delta.dx.abs() ? 1 : 2;
              }
              if (_dragMode == 1) {
                _apply(
                  room.copyWith(
                    light: _dragStartLight - delta.dy / _dragRangePx,
                  ),
                );
              } else {
                final double moved = (rtl ? -delta.dx : delta.dx);
                _apply(
                  room.copyWith(
                    warmth: _dragStartWarmth + moved / _dragRangePx,
                  ),
                );
              }
            },
            onPanEnd: (DragEndDetails d) => _dragStart = null,
            onPanCancel: () => _dragStart = null,
            child: Container(
              height: 104,
              padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 12, 10),
              decoration: BoxDecoration(
                color: selected
                    ? Color.lerp(p.accent, p.surface, 0.86)!
                    : p.surface,
                borderRadius: _petal(16),
                border: Border.all(
                  color: selected ? p.accent : p.hairline,
                  width: selected ? 2 : 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          room.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SukoonTypeScaleV26.body(
                            p.ink,
                          ).copyWith(fontWeight: FontWeight.w800, height: 1.5),
                        ),
                      ),
                      if (selected) SukoonSeedMarkV26(size: 9, color: p.seed),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: <Widget>[
                      Container(
                        width: dotSize,
                        height: dotSize,
                        decoration: BoxDecoration(
                          color: dotColor,
                          borderRadius: _petal(dotSize / 2),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'نور ${_pct(room.light)} · دفء ${_pct(room.warmth)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SukoonTypeScaleV26.caption(p.muted)
                              .copyWith(height: 1.5),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'مفعّل ${_arDigits(room.enabledSlots)} من '
                    '${_arDigits(room.schedule.length)}',
                    maxLines: 1,
                    style: SukoonTypeScaleV26.caption(p.accent)
                        .copyWith(fontWeight: FontWeight.w700, height: 1.5),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final SukoonRoomScheduleV49? selected = _selected;
    final SukoonRoomScheduleV49? target = _target;
    final List<SukoonRoomScheduleV49> targets = <SukoonRoomScheduleV49>[
      for (final SukoonRoomScheduleV49 room in _rooms)
        if (selected == null || room.id != selected.id) room,
    ];
    final SukoonScheduleMergeV51? merge = _merge;
    final bool canPreview =
        selected != null &&
        target != null &&
        target.id != selected.id &&
        merge != null &&
        !merge.isNoop;
    final String? disabledReason = selected == null
        ? null
        : targets.isEmpty
        ? 'لا غرفة أخرى لدمج الجدول فيها'
        : target == null
        ? 'اختر غرفة هدفًا أولًا لتفعيل معاينة الدمج'
        : merge == null || merge.isNoop
        ? 'جدول ${target.name} يغطي جدول ${selected.name} أصلًا — الدمج غير لازم'
        : null;
    final String summary = selected == null
        ? 'لا غرف في المخطط بعد'
        : 'الجداول المفعّلة: ${_arDigits(_enabledTotal)} من '
              '${_arDigits(_slotsTotal)} · ${selected.name}: '
              '${_arDigits(selected.enabledSlots)} من '
              '${_arDigits(selected.schedule.length)}';

    return Column(
      key: const ValueKey<String>('room-schedule-copy-diff-v51'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            SukoonSeedMarkV26(size: 9, color: p.seed),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'جداول الغرف ودمجها بمعاينة',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SukoonTypeScaleV26.title(p.ink),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (_rooms.isEmpty)
          Container(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 20, 16, 20),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: _petal(16),
              border: Border.all(color: p.hairline),
            ),
            child: Text(
              'لا غرف في المخطط بعد',
              style: SukoonTypeScaleV26.body(p.muted),
            ),
          )
        else
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints c) {
              final double cellWidth = (c.maxWidth - 10) / 2;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: <Widget>[
                  for (final SukoonRoomScheduleV49 room in _rooms)
                    SizedBox(width: cellWidth, child: _roomCell(p, room, rtl)),
                ],
              );
            },
          ),
        if (selected != null) ...<Widget>[
          const SizedBox(height: 12),
          Text(
            'جدول ${selected.name} — نور ${_pct(selected.light)} · '
            'دفء ${_pct(selected.warmth)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SukoonTypeScaleV26.body(p.accent)
                .copyWith(fontWeight: FontWeight.w800, height: 1.5),
          ),
          const SizedBox(height: 8),
          if (selected.schedule.isEmpty)
            Text(
              'لا مواعيد في جدول هذه الغرفة بعد',
              style: SukoonTypeScaleV26.body(p.muted),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (int i = 0; i < selected.schedule.length; i++)
                  _SeedButton(
                    buttonKey: ValueKey<String>(
                      'room-merge-chip-v51-${selected.id}-$i',
                    ),
                    label:
                        '${selected.schedule[i].timeLabel} '
                        '${selected.schedule[i].label} · '
                        '${selected.schedule[i].enabled ? 'مفعّل' : 'معطّل'}',
                    semanticLabel:
                        '${selected.schedule[i].label} '
                        '${selected.schedule[i].timeLabel} في ${selected.name}، '
                        '${selected.schedule[i].enabled ? 'مفعّل، اضغط للتعطيل' : 'معطّل، اضغط للتفعيل'}',
                    background: selected.schedule[i].enabled
                        ? p.buttonBackground
                        : p.surface,
                    foreground: selected.schedule[i].enabled
                        ? p.buttonForeground
                        : p.accent,
                    borderColor: selected.schedule[i].enabled
                        ? p.buttonBackground
                        : p.hairline,
                    dark: widget.dark,
                    minWidth: 104,
                    onTap: () => _toggleSlot(i),
                  ),
              ],
            ),
          const SizedBox(height: 14),
          Text(
            'دمج جدول ${selected.name} في غرفة أخرى — اتحاد بمعاينة أولًا',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SukoonTypeScaleV26.caption(p.muted)
                .copyWith(fontWeight: FontWeight.w700, height: 1.5),
          ),
          const SizedBox(height: 8),
          if (targets.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final SukoonRoomScheduleV49 room in targets)
                  _SeedButton(
                    buttonKey: ValueKey<String>(
                      'room-merge-target-v51-${room.id}',
                    ),
                    label: room.name,
                    semanticLabel: 'دمج الجدول في ${room.name}',
                    background: _targetId == room.id
                        ? p.buttonBackground
                        : p.surface,
                    foreground: _targetId == room.id
                        ? p.buttonForeground
                        : p.accent,
                    borderColor: _targetId == room.id
                        ? p.buttonBackground
                        : p.hairline,
                    dark: widget.dark,
                    minWidth: 88,
                    onTap: () => setState(() => _targetId = room.id),
                  ),
              ],
            ),
          if (disabledReason != null) ...<Widget>[
            const SizedBox(height: 6),
            Text(
              key: const ValueKey<String>('room-merge-hint-v51'),
              disabledReason,
              style: SukoonTypeScaleV26.caption(p.muted).copyWith(height: 1.5),
            ),
          ],
          const SizedBox(height: 10),
          _SeedButton(
            buttonKey: const ValueKey<String>('room-merge-button-v51'),
            label: 'معاينة الدمج',
            semanticLabel: canPreview
                ? 'معاينة دمج جدول ${selected.name} في ${target.name}'
                : 'معاينة الدمج، غير متاحة: ${disabledReason ?? ''}',
            background: p.buttonBackground,
            foreground: p.buttonForeground,
            dark: widget.dark,
            onTap: canPreview ? _openMergeSheet : null,
          ),
        ],
        const SizedBox(height: 10),
        Semantics(
          liveRegion: true,
          label: summary,
          child: ExcludeSemantics(
            child: Text(
              key: const ValueKey<String>('room-merge-summary-v51'),
              summary,
              style: SukoonTypeScaleV26.body(p.muted),
            ),
          ),
        ),
      ],
    );
  }
}

/// Merge preview sheet: added slots, newly enabled slots, and the
/// kept count in Arabic — confirm applies the union, cancel
/// discards it. The sheet says plainly that merging never deletes
/// or disables a target slot.
class _ScheduleMergeSheetBody extends StatelessWidget {
  const _ScheduleMergeSheetBody({
    required this.sourceName,
    required this.targetName,
    required this.merge,
    required this.dark,
  });

  final String sourceName;
  final String targetName;
  final SukoonScheduleMergeV51 merge;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(dark);

    Widget row(String keyName, String text, bool seedMark) {
      return Semantics(
        label: text,
        child: ExcludeSemantics(
          child: Container(
            key: ValueKey<String>(keyName),
            padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 12, 10),
            decoration: BoxDecoration(
              color: Color.lerp(p.accent, p.surface, 0.88)!,
              borderRadius: _petal(14),
              border: Border.all(color: p.hairline),
            ),
            child: Row(
              children: <Widget>[
                SukoonSeedMarkV26(size: 8, color: seedMark ? p.seed : p.muted),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SukoonTypeScaleV26.body(p.ink)
                        .copyWith(fontWeight: FontWeight.w700, height: 1.5),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return _sheetShell(
      bodyKey: const ValueKey<String>('room-merge-sheet-body-v51'),
      p: p,
      children: <Widget>[
        Row(
          children: <Widget>[
            SukoonSeedMarkV26(size: 9, color: p.seed),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'معاينة دمج الجدول',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SukoonTypeScaleV26.title(p.ink),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'سيُدمج جدول $sourceName في $targetName اتحادًا: '
          'يُضاف ${_arDigits(merge.addedSlots.length)}، '
          'ويُفعَّل ${_arDigits(merge.newlyEnabledSlots.length)}، '
          'ويبقى ${_arDigits(merge.keptSlots.length)} كما هو — '
          'الدمج لا يحذف ولا يعطّل أي موعد في $targetName',
          style: SukoonTypeScaleV26.body(p.muted),
        ),
        const SizedBox(height: 10),
        for (int i = 0; i < merge.addedSlots.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(height: 8),
          row(
            'room-merge-added-row-v51-$i',
            'يُضاف إلى $targetName: ${merge.addedSlots[i].label} '
                '${merge.addedSlots[i].timeLabel} · '
                '${merge.addedSlots[i].enabled ? 'مفعّل' : 'معطّل'}',
            merge.addedSlots[i].enabled,
          ),
        ],
        for (int i = 0; i < merge.newlyEnabledSlots.length; i++) ...<Widget>[
          if (i > 0 || merge.addedSlots.isNotEmpty) const SizedBox(height: 8),
          row(
            'room-merge-enabled-row-v51-$i',
            'يُفعَّل في $targetName: ${merge.newlyEnabledSlots[i].label} '
                '${merge.newlyEnabledSlots[i].timeLabel}: معطّل ← مفعّل',
            true,
          ),
        ],
        const SizedBox(height: 10),
        Semantics(
          liveRegion: true,
          label:
              'يبقى ${_arDigits(merge.keptSlots.length)} موعدًا في '
              '$targetName دون تغيير',
          child: ExcludeSemantics(
            child: Text(
              key: const ValueKey<String>('room-merge-kept-v51'),
              'يبقى ${_arDigits(merge.keptSlots.length)} موعدًا دون تغيير',
              style: SukoonTypeScaleV26.caption(p.muted)
                  .copyWith(fontWeight: FontWeight.w700, height: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: <Widget>[
            Expanded(
              child: _SeedButton(
                buttonKey: const ValueKey<String>('room-merge-confirm-v51'),
                label: 'تأكيد الدمج',
                semanticLabel:
                    'تأكيد دمج جدول $sourceName في $targetName وتطبيقه',
                background: p.buttonBackground,
                foreground: p.buttonForeground,
                dark: dark,
                onTap: () => Navigator.of(context).pop(true),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SeedButton(
                buttonKey: const ValueKey<String>('room-merge-cancel-v51'),
                label: 'إلغاء',
                semanticLabel: 'إلغاء الدمج وتجاهل المعاينة',
                background: p.surface,
                foreground: p.accent,
                borderColor: p.hairline,
                dark: dark,
                onTap: () => Navigator.of(context).pop(false),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 4. Undo swipe preview, four steps — past ٦٤ / ١٢٨ / ١٩٢ / ٢٥٦
// ---------------------------------------------------------------------------

/// The undo island that previews one, two, three or four steps.
///
/// ٩٢٪ width black island, mini history of the last four entries
/// (undone struck through), «تراجع» / «إعادة» buttons for one step.
/// Swiping toward the reading end (leftward in RTL, rightward in
/// LTR) previews undo; toward the reading start previews redo.
/// Past ٦٤px the preview names one step («سيتراجع عن: أ»); past
/// ١٢٨px two («سيتراجع عن خطوتين: أ ثم ب»); past ١٩٢px three
/// («سيتراجع عن ثلاث خطوات: أ ثم ب ثم ج»); past ٢٥٦px four
/// («سيتراجع عن أربع خطوات: أ ثم ب ثم ج ثم د», most recent first) —
/// always capped by what actually exists. Releasing past ٦٤px
/// commits exactly the previewed steps through [onUndoSteps] /
/// [onRedoSteps], once, with the count. Releasing at or below ٦٤px
/// cancels and nothing fires. Keyboard arrows commit one step in
/// their reading direction. The island holds no history state;
/// [entries] (chronological, last = most recent) is the parent's
/// truth.
class SukoonUndoSwipePreview4V51 extends StatefulWidget {
  const SukoonUndoSwipePreview4V51({
    super.key,
    required this.entries,
    required this.onUndoSteps,
    required this.onRedoSteps,
    this.dark = false,
  });

  final List<SukoonUndoEntryV49> entries;

  /// Committed undo steps (swipe count, or ١ from the button/keys).
  final ValueChanged<int> onUndoSteps;

  /// Committed redo steps (swipe count, or ١ from the button/keys).
  final ValueChanged<int> onRedoSteps;
  final bool dark;

  /// Past this drag distance, releasing commits one previewed step.
  static const double commitThreshold = 64;

  /// Past this drag distance, the preview grows to two steps.
  static const double twoStepThreshold = 128;

  /// Past this drag distance, the preview grows to three steps.
  static const double threeStepThreshold = 192;

  /// Past this drag distance, the preview grows to four steps.
  static const double fourStepThreshold = 256;

  /// Drag distance at which the preview strip appears.
  static const double previewThreshold = 12;

  @override
  State<SukoonUndoSwipePreview4V51> createState() =>
      _SukoonUndoSwipePreview4V51State();
}

class _SukoonUndoSwipePreview4V51State
    extends State<SukoonUndoSwipePreview4V51> {
  double _dragDx = 0;
  bool _dragging = false;
  Offset? _dragStartGlobal;
  final FocusNode _focus = FocusNode(debugLabel: 'SukoonUndoSwipePreview4V51');

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  /// Undo targets, most recent active first.
  List<SukoonUndoEntryV49> get _undoTargets => <SukoonUndoEntryV49>[
    for (final SukoonUndoEntryV49 entry in widget.entries.reversed)
      if (!entry.undone) entry,
  ];

  /// Redo targets, most recent undone first.
  List<SukoonUndoEntryV49> get _redoTargets => <SukoonUndoEntryV49>[
    for (final SukoonUndoEntryV49 entry in widget.entries.reversed)
      if (entry.undone) entry,
  ];

  /// Steps previewed at [absDx]: four past ٢٥٦, three past ١٩٢, two
  /// past ١٢٨, one past ٦٤ (and one named while approaching, so the
  /// finger sees what is coming), capped by what actually exists.
  int _previewSteps(double absDx, int available) {
    if (available <= 0) return 0;
    final int wanted = absDx > SukoonUndoSwipePreview4V51.fourStepThreshold
        ? 4
        : absDx > SukoonUndoSwipePreview4V51.threeStepThreshold
        ? 3
        : absDx > SukoonUndoSwipePreview4V51.twoStepThreshold
        ? 2
        : 1;
    return math.min(wanted, available);
  }

  void _commit({required bool undo, required int steps}) {
    if (steps <= 0) return;
    HapticFeedback.selectionClick();
    if (undo) {
      widget.onUndoSteps(steps);
    } else {
      widget.onRedoSteps(steps);
    }
  }

  double _dxFrom(Offset global) {
    final Offset? start = _dragStartGlobal;
    if (start == null) return _dragDx;
    return (global.dx - start.dx).clamp(-340, 340);
  }

  void _onDragEnd(bool rtl) {
    final double dx = _dragDx;
    setState(() {
      _dragDx = 0;
      _dragging = false;
    });
    if (dx.abs() <= SukoonUndoSwipePreview4V51.commitThreshold) return;
    final bool towardEnd = rtl ? dx < 0 : dx > 0;
    if (towardEnd) {
      _commit(undo: true, steps: _previewSteps(dx.abs(), _undoTargets.length));
    } else {
      _commit(undo: false, steps: _previewSteps(dx.abs(), _redoTargets.length));
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowLeft) {
      // Left is toward the reading end in RTL: undo there, redo in LTR.
      if (rtl) {
        if (_undoTargets.isNotEmpty) _commit(undo: true, steps: 1);
      } else {
        if (_redoTargets.isNotEmpty) _commit(undo: false, steps: 1);
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowRight) {
      if (rtl) {
        if (_redoTargets.isNotEmpty) _commit(undo: false, steps: 1);
      } else {
        if (_undoTargets.isNotEmpty) _commit(undo: true, steps: 1);
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  String _previewText(bool towardEnd, int steps) {
    final List<SukoonUndoEntryV49> targets = towardEnd
        ? _undoTargets
        : _redoTargets;
    if (targets.isEmpty) {
      return towardEnd ? 'لا إجراء للتراجع' : 'لا إجراء للإعادة';
    }
    final String names = <String>[
      for (int i = 0; i < steps && i < targets.length; i++) targets[i].label,
    ].join(' ثم ');
    if (steps >= 4) {
      return towardEnd
          ? 'سيتراجع عن أربع خطوات: $names'
          : 'سيعيد أربع خطوات: $names';
    }
    if (steps == 3) {
      return towardEnd
          ? 'سيتراجع عن ثلاث خطوات: $names'
          : 'سيعيد ثلاث خطوات: $names';
    }
    if (steps == 2) {
      return towardEnd ? 'سيتراجع عن خطوتين: $names' : 'سيعيد خطوتين: $names';
    }
    return towardEnd ? 'سيتراجع عن: $names' : 'سيعيد: $names';
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final List<SukoonUndoEntryV49> undoTargets = _undoTargets;
    final List<SukoonUndoEntryV49> redoTargets = _redoTargets;

    final String headline;
    final String subline;
    if (widget.entries.isEmpty) {
      headline = 'لا إجراءات للتراجع';
      subline = 'سجل الإجراءات فارغ بعد';
    } else if (undoTargets.isEmpty) {
      headline = 'لا إجراء نشط';
      subline = 'كل الإجراءات متراجع عنها — المتبقي ٠';
    } else {
      headline = 'آخر إجراء: ${undoTargets.first.label}';
      subline = 'المتبقي للتراجع: ${_arDigits(undoTargets.length)}';
    }

    final List<SukoonUndoEntryV49> mini = widget.entries.length <= 4
        ? widget.entries.reversed.toList()
        : widget.entries.sublist(widget.entries.length - 4).reversed.toList();

    final Color quietButton = Color.lerp(p.island, p.onIsland, 0.14)!;
    final Color quietBorder = Color.lerp(p.island, p.onIsland, 0.32)!;
    final Color mutedOnIsland = Color.lerp(p.onIsland, p.island, 0.38)!;
    final Color previewFill = Color.lerp(p.island, p.accent, 0.45)!;

    final bool showPreview =
        _dragging &&
        _dragDx.abs() >= SukoonUndoSwipePreview4V51.previewThreshold;
    final bool towardEnd = rtl ? _dragDx < 0 : _dragDx > 0;
    final bool pastThreshold =
        _dragDx.abs() > SukoonUndoSwipePreview4V51.commitThreshold;
    final int steps = _previewSteps(
      _dragDx.abs(),
      towardEnd ? undoTargets.length : redoTargets.length,
    );
    final String previewText = showPreview
        ? _previewText(towardEnd, steps)
        : '';
    final String previewHint = !showPreview
        ? ''
        : (pastThreshold ? 'اترك للتأكيد' : 'اسحب أكثر للتأكيد');

    return Align(
      alignment: Alignment.center,
      child: FractionallySizedBox(
        widthFactor: 0.92,
        child: Semantics(
          container: true,
          liveRegion: true,
          label:
              'جزيرة التراجع، $headline، $subline، اسحب لمعاينة التراجع '
              'أو الإعادة قبل التأكيد'
              '${showPreview ? '، $previewText، $previewHint' : ''}',
          child: Focus(
            focusNode: _focus,
            onKeyEvent: _onKey,
            child: GestureDetector(
              key: const ValueKey<String>('undo-swipe-preview4-v51'),
              behavior: HitTestBehavior.opaque,
              onTap: () => _focus.requestFocus(),
              // Measure from pointer-down so one large move counts in
              // full, not just the post-slop remainder.
              onHorizontalDragDown: (DragDownDetails details) {
                _dragStartGlobal = details.globalPosition;
              },
              onHorizontalDragStart: (DragStartDetails details) {
                _focus.requestFocus();
                setState(() {
                  _dragging = true;
                  _dragDx = _dxFrom(details.globalPosition);
                });
              },
              onHorizontalDragUpdate: (DragUpdateDetails details) {
                setState(() {
                  _dragging = true;
                  _dragDx = _dxFrom(details.globalPosition);
                });
              },
              onHorizontalDragEnd: (DragEndDetails details) {
                _dragDx = _dxFrom(details.globalPosition);
                _dragStartGlobal = null;
                _onDragEnd(rtl);
              },
              onHorizontalDragCancel: () {
                _dragStartGlobal = null;
                setState(() {
                  _dragDx = 0;
                  _dragging = false;
                });
              },
              child: Transform.translate(
                offset: Offset(_dragDx.clamp(-256, 256) * 0.08, 0),
                child: Container(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 14),
                  decoration: BoxDecoration(
                    color: p.island,
                    borderRadius: _petal(24),
                    border: Border.all(
                      color: showPreview && pastThreshold
                          ? p.seed
                          : quietBorder,
                      width: showPreview && pastThreshold ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsetsDirectional.only(top: 6),
                            child: SukoonSeedMarkV26(size: 9, color: p.seed),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  key: const ValueKey<String>(
                                    'undo-swipe4-headline-v51',
                                  ),
                                  headline,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: SukoonTypeScaleV26.body(p.onIsland)
                                      .copyWith(
                                        fontWeight: FontWeight.w800,
                                        height: 1.5,
                                      ),
                                ),
                                Text(
                                  key: const ValueKey<String>(
                                    'undo-swipe4-subline-v51',
                                  ),
                                  subline,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: SukoonTypeScaleV26.caption(
                                    Color.lerp(p.onIsland, p.island, 0.28)!,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (mini.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 10),
                        Container(height: 1, color: quietBorder),
                        const SizedBox(height: 8),
                        for (int i = 0; i < mini.length; i++)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(
                              bottom: 4,
                            ),
                            child: Row(
                              children: <Widget>[
                                SukoonSeedMarkV26(
                                  size: 6,
                                  color: mini[i].undone
                                      ? mutedOnIsland
                                      : p.seed,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    key: ValueKey<String>(
                                      'undo-swipe4-row-v51-$i',
                                    ),
                                    mini[i].label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        SukoonTypeScaleV26.caption(
                                          mini[i].undone
                                              ? mutedOnIsland
                                              : p.onIsland,
                                        ).copyWith(
                                          fontWeight: FontWeight.w600,
                                          height: 1.5,
                                          decoration: mini[i].undone
                                              ? TextDecoration.lineThrough
                                              : TextDecoration.none,
                                          decorationColor: mutedOnIsland,
                                        ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  mini[i].undone ? 'متراجع' : 'نشط',
                                  maxLines: 1,
                                  style: SukoonTypeScaleV26.caption(
                                    mutedOnIsland,
                                  ).copyWith(height: 1.5),
                                ),
                              ],
                            ),
                          ),
                      ],
                      const SizedBox(height: 8),
                      if (showPreview)
                        Container(
                          key: const ValueKey<String>(
                            'undo-swipe4-preview-strip-v51',
                          ),
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            12,
                            8,
                            12,
                            8,
                          ),
                          decoration: BoxDecoration(
                            color: previewFill,
                            borderRadius: _petal(14),
                            border: Border.all(
                              color: pastThreshold ? p.seed : quietBorder,
                            ),
                          ),
                          child: Row(
                            children: <Widget>[
                              SukoonSeedMarkV26(size: 8, color: p.seed),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  key: const ValueKey<String>(
                                    'undo-swipe4-preview-text-v51',
                                  ),
                                  previewText,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: SukoonTypeScaleV26.body(p.onIsland)
                                      .copyWith(
                                        fontWeight: FontWeight.w800,
                                        height: 1.5,
                                      ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                key: const ValueKey<String>(
                                  'undo-swipe4-preview-hint-v51',
                                ),
                                previewHint,
                                maxLines: 1,
                                style: SukoonTypeScaleV26.caption(mutedOnIsland)
                                    .copyWith(height: 1.5),
                              ),
                            ],
                          ),
                        )
                      else
                        Text(
                          'اسحب لمعاينة التراجع أو الإعادة — أبعد لأربع خطوات',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SukoonTypeScaleV26.caption(mutedOnIsland)
                              .copyWith(height: 1.5),
                        ),
                      const SizedBox(height: 10),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: _SeedButton(
                              buttonKey: const ValueKey<String>(
                                'undo-swipe4-undo-v51',
                              ),
                              label: 'تراجع',
                              semanticLabel: undoTargets.isEmpty
                                  ? 'تراجع، لا إجراء نشط'
                                  : 'تراجع عن ${undoTargets.first.label}',
                              background: p.buttonBackground,
                              foreground: p.buttonForeground,
                              dark: widget.dark,
                              onTap: undoTargets.isEmpty
                                  ? null
                                  : () => _commit(undo: true, steps: 1),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _SeedButton(
                              buttonKey: const ValueKey<String>(
                                'undo-swipe4-redo-v51',
                              ),
                              label: 'إعادة',
                              semanticLabel: redoTargets.isEmpty
                                  ? 'إعادة، لا إجراء متراجع عنه'
                                  : 'إعادة ${redoTargets.first.label}',
                              background: quietButton,
                              foreground: p.onIsland,
                              borderColor: quietBorder,
                              dark: widget.dark,
                              onTap: redoTargets.isEmpty
                                  ? null
                                  : () => _commit(undo: false, steps: 1),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Audit — the gen-12 controls composition, re-verified in code
// ---------------------------------------------------------------------------

/// The v51 controls described for `SukoonSlopAudit.check`: four named
/// pieces, varied spacing and radii, the v26 type scale, zero
/// gradients/shadows/decorative glass (the dual-room island, the
/// undo island and the two sheets are the functional-glass
/// surfaces), one sage accent (gold
/// seed is a micro shape), every state present, smallest target 48,
/// body line-height 1.8. [passes] is the ship gate.
abstract final class SukoonControlAuditV51 {
  /// Every control in the library, Arabic names for docs and demo.
  static const List<String> controlNames = <String>[
    'جزيرة انتقال حي لغرفتين معًا بشريطي تقدم',
    'نطاق مقارنة أربع فترات بتصدير حزمة CSV وMarkdown',
    'خريطة غرف بدمج جدول اتحادًا بمعاينة الفروق',
    'جزيرة تراجع بمعاينة حتى أربع خطوات',
  ];

  /// The composition as audit numbers + specific copy.
  static const SukoonSlopAuditInput auditInput = SukoonSlopAuditInput(
    copyLines: <String>[
      'المعيشة: الآن صباح ← عمل · ٢٣٫٠° — الغرفتان تنتقلان معًا',
      'تم تصدير الحزمة: sukoon-compare.csv + sukoon-compare.md',
      'يُضاف إلى النوم: صباحًا ٧:٠٠ مفعّل — الدمج لا يحذف ولا يعطّل',
      'سيتراجع عن أربع خطوات: حذف ثم نقل ثم إعادة تسمية ثم إنشاء',
    ],
    spacings: <double>[6, 8, 10, 12, 14, 20],
    cardHeights: <double>[48, 56, 104, 124, 196, 288],
    radii: <double>[4, 14, 16, 18, 20, 24],
    typeSizes: <double>[11, 12.5, 15, 18, 24, 32],
    centeredBlocks: 1,
    totalBlocks: 5,
    gradientCount: 0,
    shadowCount: 0,
    purpleGradientCount: 0,
    gradientTextCount: 0,
    decorativeGlassCount: 0,
    functionalGlassCount: 4,
    accentCount: 1,
    nestedCardDepth: 1,
    hasTypePairing: true,
    missingStatesCount: 0,
    decorativeImageCount: 0,
    contrastFailures: 0,
    minTapTarget: 48,
    hasHorizontalOverflow: false,
    arabicLetterSpaced: false,
    bodyLineHeight: 1.8,
  );

  /// Live audit verdict for the gen-12 controls composition.
  static SukoonSlopAuditResult check() => SukoonSlopAudit.check(auditInput);

  /// True when a composition clears the identity gate.
  static bool passes({
    required int accentCount,
    required bool glow,
    required bool gradientText,
    required bool emojiIcons,
    required double minTouchTarget,
  }) =>
      accentCount == 1 &&
      !glow &&
      !gradientText &&
      !emojiIcons &&
      minTouchTarget >= 48 &&
      check().passed;
}
