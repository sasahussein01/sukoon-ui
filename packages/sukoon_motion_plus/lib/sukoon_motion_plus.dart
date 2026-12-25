// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon Motion Plus — optional motion adapters for Sukoon UI.
///
/// One import brings every adapter, each wearing Sukoon identity
/// (Seed Bloom timing, petal shapes, golden seed, Arabic RTL first,
/// graceful Arabic failure states):
///
/// * [SukoonPageRoute] / [SukoonTransitionSwitcher] /
///   [SukoonContainerTransform] — Material motion transitions
///   (shared axis, fade through, container transform) via `animations`
/// * [SukoonStaggeredList] / [SukoonStaggeredGrid] /
///   [SukoonBloomEntrance] — staggered entrances via `auto_animated`
/// * [SukoonTimeline] / [SukoonLoop] / [SukoonMirror] /
///   [SukoonSeedBloom] — timeline scenes via `simple_animations`
/// * [SukoonMeshGradient] — calm mesh gradients via `mesh`
/// * [SukoonShaderBox] / [SukoonShaderSampler] — fragment-shader
///   effects via `flutter_shaders`, always with a calm fallback
/// * [SukoonVectorGraphic] — compiled SVG vectors via `vector_graphics`
///
/// The core `sukoon_ui` package stays dependency-light; add this
/// package only when an app wants these motion plugins.
library;

export 'package:flutter_shaders/flutter_shaders.dart'
    show SetUniforms, FloatUniformsSetter;
export 'package:simple_animations/simple_animations.dart'
    show Movie, MovieTween, MovieScene;

export 'src/sukoon_mesh.dart';
export 'src/sukoon_shader.dart';
export 'src/sukoon_stagger.dart';
export 'src/sukoon_timeline.dart';
export 'src/sukoon_transitions.dart';
export 'src/sukoon_vector.dart';
