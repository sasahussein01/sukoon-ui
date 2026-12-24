// Sukoon UI — Grain Gradient (تدرّج حُبيبي)
// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Original shader for Sukoon UI: a soft three-color gradient whose
// color stops slowly breathe and drift, finished with fine film grain
// so large calm surfaces never band. The quietest Sukoon shader —
// made to sit behind text.
// Uniform contract (shared by all Sukoon shaders, in declaration order):
//   uSize      — viewport size in pixels
//   uTime      — seconds
//   uIntensity — 0..1 effect strength
//   uColorA/B/C— theme colors (primary / seed gold / surface)

#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uTime;
uniform float uIntensity;
uniform vec3 uColorA;
uniform vec3 uColorB;
uniform vec3 uColorC;

out vec4 fragColor;

float hash(vec2 p) {
  return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float noise(vec2 p) {
  vec2 i = floor(p);
  vec2 f = fract(p);
  vec2 u = f * f * (3.0 - 2.0 * f);
  float a = hash(i);
  float b = hash(i + vec2(1.0, 0.0));
  float c = hash(i + vec2(0.0, 1.0));
  float d = hash(i + vec2(1.0, 1.0));
  return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

void main() {
  vec2 uv = FlutterFragCoord().xy / uSize;
  float t = uTime;

  // Two wandering light sources: sage-teal and golden seed, drifting
  // on slow independent orbits over the calm surface color.
  vec2 centerA = vec2(
    0.28 + 0.16 * sin(t * 0.10),
    0.78 + 0.12 * cos(t * 0.083)
  );
  vec2 centerB = vec2(
    0.78 + 0.14 * cos(t * 0.071 + 2.0),
    0.22 + 0.16 * sin(t * 0.093 + 1.0)
  );

  float aspect = uSize.x / uSize.y;
  vec2 scaled = vec2(uv.x * aspect, uv.y);
  float glowA = exp(-pow(distance(scaled, vec2(centerA.x * aspect, centerA.y)) * 1.55, 2.0));
  float glowB = exp(-pow(distance(scaled, vec2(centerB.x * aspect, centerB.y)) * 1.75, 2.0));

  // A broad diagonal wash ties the two glows together.
  float wash = smoothstep(0.0, 1.4, uv.x * 0.6 + uv.y * 0.8);

  vec3 color = uColorC;
  color = mix(color, uColorA, glowA * 0.55);
  color = mix(color, uColorB, glowB * 0.38);
  color = mix(color, mix(uColorA, uColorB, 0.5), wash * 0.12);

  // Organic unevenness so the gradient feels like stone, not plastic.
  float mottle = noise(uv * 5.0 + vec2(t * 0.01, 0.0));
  color *= 0.97 + mottle * 0.06;

  // Fine animated grain — the anti-banding finish.
  float grain = hash(FlutterFragCoord().xy + fract(t) * 371.0) - 0.5;
  color += grain * 0.045 * clamp(uIntensity, 0.0, 1.0);

  color = mix(uColorC, color, clamp(uIntensity, 0.0, 1.0));

  fragColor = vec4(color, 1.0);
}
