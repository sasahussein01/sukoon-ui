// Sukoon UI — Seed Constellation (كوكبة البذور)
// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Original shader for Sukoon UI: golden seeds scattered like a quiet
// constellation over deep teal night — each seed twinkles on its own
// rhythm, a few bloom with a soft halo, and faint threads connect
// near neighbours. Sukoon's seed motif, written in starlight.
// Uniform contract (shared by all Sukoon shaders, in declaration order):
//   uSize      — viewport size in pixels
//   uTime      — seconds
//   uIntensity — 0..1 effect strength
//   uColorA/B/C— theme colors (primary / seed gold / deep surface)

#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uTime;
uniform float uIntensity;
uniform vec3 uColorA;
uniform vec3 uColorB;
uniform vec3 uColorC;

out vec4 fragColor;

vec2 hash2(vec2 p) {
  return fract(
    sin(vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3))))
      * 43758.5453123
  );
}

float hash1(vec2 p) {
  return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

// One layer of seeds on a jittered grid. Returns accumulated glow;
// checking the 3x3 neighbourhood lets halos cross cell borders.
float seedLayer(vec2 uv, float scale, float t, float twinkleSpeed) {
  vec2 grid = uv * scale;
  vec2 cell = floor(grid);
  float glow = 0.0;

  for (int i = -1; i <= 1; i++) {
    for (int j = -1; j <= 1; j++) {
      vec2 neighbour = cell + vec2(float(i), float(j));
      vec2 seedPoint = neighbour + 0.15 + 0.7 * hash2(neighbour);
      float seed = hash1(neighbour * 1.7);
      // Only some cells hold a seed; the rest stay dark sky.
      float present = step(0.42, seed);
      float distanceToSeed = length(grid - seedPoint);
      float twinkle = 0.55 + 0.45 * sin(t * twinkleSpeed + seed * 43.7);
      float core = exp(-distanceToSeed * distanceToSeed * 260.0);
      float halo = exp(-distanceToSeed * distanceToSeed * 26.0) * 0.35;
      glow += present * twinkle * (core + halo) * (0.45 + seed * 0.75);
    }
  }
  return glow;
}

void main() {
  vec2 uv = FlutterFragCoord().xy / uSize;
  uv.x *= uSize.x / uSize.y;
  float t = uTime;

  // Deep teal night with a soft nebula wash of the primary color.
  vec3 color = mix(uColorC, uColorC * 1.3 + uColorA * 0.10, uv.y);
  float nebula = hash1(floor(uv * 3.0));
  color += uColorA * nebula * 0.045;

  // Three depths of seeds: far dust, mid stars, near golden seeds.
  float farSeeds = seedLayer(uv + vec2(t * 0.002, 0.0), 26.0, t, 0.7);
  float midSeeds = seedLayer(uv + vec2(3.7, 1.3), 15.0, t, 1.1);
  float nearSeeds = seedLayer(uv + vec2(8.1, 5.9) - vec2(t * 0.003, 0.0), 8.0, t, 1.6);

  color += mix(uColorA, vec3(1.0), 0.6) * farSeeds * 0.35;
  color += mix(uColorB, vec3(1.0), 0.35) * midSeeds * 0.55;
  color += uColorB * nearSeeds * 0.85;

  vec2 centered = FlutterFragCoord().xy / uSize - 0.5;
  color *= 1.0 - dot(centered, centered) * 0.5;

  color = mix(uColorC, color, clamp(uIntensity, 0.0, 1.0));

  fragColor = vec4(color, 1.0);
}
