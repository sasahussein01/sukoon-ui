// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// تدرّجات شبكية بهوية سكون — mesh gradients on the `mesh` package:
// a calm 3×3 color field derived from the active Sukoon scheme or a
// preset, optionally breathing slowly. Pure data builder is exposed
// for tests and custom painters.

import 'dart:math' as math;

import 'package:mesh/mesh.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

/// بناء بيانات الشبكة — pure helpers turning Sukoon colors into an
/// [OMeshRect]. Kept widget-free so it is unit-testable.
abstract final class SukoonMeshData {
  /// يبني شبكة 3×3 من تسعة ألوان (تُكمَّل بالتكرار إن نقصت)، مع إزاحة
  /// اختيارية لنقطة المركز لصنع حركة تنفّس هادئة.
  static OMeshRect build(List<Color> colors, {Offset centerOffset = Offset.zero}) {
    assert(colors.isNotEmpty, 'SukoonMeshData.build needs at least one color');
    Color at(int i) => colors[i % colors.length];
    final double cx = (0.5 + centerOffset.dx).clamp(0.15, 0.85);
    final double cy = (0.5 + centerOffset.dy).clamp(0.15, 0.85);
    return OMeshRect(
      width: 3,
      height: 3,
      vertices: <OVertex>[
        (0.0, 0.0).v, (0.5, 0.0).v, (1.0, 0.0).v,
        (0.0, 0.5).v, (cx, cy).v, (1.0, 0.5).v,
        (0.0, 1.0).v, (0.5, 1.0).v, (1.0, 1.0).v,
      ],
      colors: <Color?>[
        at(0), at(1), at(2),
        at(3), at(4), at(5),
        at(6), at(7), at(8),
      ],
      fallbackColor: at(0),
      backgroundColor: at(0),
    );
  }

  /// ألوان شبكة مشتقة من مخطط ألوان سكون الحالي.
  static List<Color> fromScheme(ColorScheme colors) => <Color>[
        colors.primaryContainer,
        colors.surfaceContainerLow,
        colors.tertiaryContainer,
        colors.surface,
        colors.secondaryContainer,
        colors.surfaceContainer,
        colors.surfaceContainerLow,
        colors.primaryContainer,
        colors.tertiaryContainer,
      ];

  /// ألوان شبكة من إعداد سكون جاهز (بذرة + لمسة ذهبية).
  static List<Color> fromPreset(
    SukoonPreset preset, {
    Brightness brightness = Brightness.light,
  }) {
    final ColorScheme scheme = preset.colorScheme(brightness);
    return fromScheme(scheme);
  }
}

/// تدرّج شبكي سكون — a calm mesh-gradient surface. With no [colors] it
/// follows the active theme; pass preset colors via
/// [SukoonMeshData.fromPreset]. Set [animated] for a slow breathing
/// drift of the center point (respect reduced-motion by leaving it off).
///
/// ```dart
/// SukoonMeshGradient(
///   animated: true,
///   borderRadius: BorderRadius.circular(28),
///   child: const Center(child: Text('صباح هادئ')),
/// )
/// ```
class SukoonMeshGradient extends StatefulWidget {
  const SukoonMeshGradient({
    super.key,
    this.colors,
    this.child,
    this.animated = false,
    this.period = const Duration(seconds: 9),
    this.borderRadius,
    this.tessellation = 12,
  });

  /// تسعة ألوان للشبكة؛ الافتراضي من مخطط السمة الحالي.
  final List<Color>? colors;

  /// محتوى فوق التدرّج.
  final Widget? child;

  /// تنفّس بطيء لنقطة المركز.
  final bool animated;

  /// مدة دورة التنفّس الكاملة.
  final Duration period;

  /// قصّ الحواف (مثلاً شكل بتلة عبر نصف قطر كبير).
  final BorderRadiusGeometry? borderRadius;

  /// دقة تقسيم الشبكة عند الرسم.
  final int tessellation;

  @override
  State<SukoonMeshGradient> createState() => _SukoonMeshGradientState();
}

class _SukoonMeshGradientState extends State<SukoonMeshGradient>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
    _syncController();
  }

  @override
  void didUpdateWidget(SukoonMeshGradient oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animated != widget.animated ||
        oldWidget.period != widget.period) {
      _syncController();
    }
  }

  void _syncController() {
    _controller?.dispose();
    _controller = null;
    if (widget.animated) {
      _controller = AnimationController(vsync: this, duration: widget.period)
        ..repeat();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<Color> colors =
        widget.colors ?? SukoonMeshData.fromScheme(context.colors);
    Widget meshFor(Offset offset) => OMeshGradient(
          mesh: SukoonMeshData.build(colors, centerOffset: offset),
          tessellation: widget.tessellation,
        );
    Widget body;
    final AnimationController? controller = _controller;
    if (controller == null) {
      body = meshFor(Offset.zero);
    } else {
      body = AnimatedBuilder(
        animation: controller,
        builder: (BuildContext context, _) {
          final double angle = controller.value * 2 * math.pi;
          return meshFor(
            Offset(math.cos(angle) * 0.12, math.sin(angle) * 0.12),
          );
        },
      );
    }
    final Widget stacked = Stack(
      fit: StackFit.expand,
      children: <Widget>[body, if (widget.child != null) widget.child!],
    );
    if (widget.borderRadius == null) return stacked;
    return ClipRRect(borderRadius: widget.borderRadius!, child: stacked);
  }
}
