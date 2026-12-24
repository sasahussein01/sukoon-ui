// Sukoon UI — Aurora Silk (شفق حريري)
// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Original shader for Sukoon UI: slow silk ribbons of sage-teal light
// drifting over a deep calm field, with a whisper of golden seed glow.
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

float fbm(vec2 p) {
  float value = 0.0;
  float amplitude = 0.5;
  for (int i = 0; i < 4; i++) {
    value += amplitude * noise(p);
    p = p * 2.03 + vec2(11.7, 5.3);
    amplitude *= 0.5;
  }
  return value;
}

// One flowing silk ribbon: a soft band whose center line wanders with
// layered noise, brightest at its spine and dissolving at the edges.
float ribbon(vec2 uv, float seed, float t) {
  float wander = fbm(vec2(uv.x * 1.6 + seed * 7.0, t * 0.05 + seed));
  float center = 0.30 + seed * 0.20 + (wander - 0.5) * 0.55;
  float distanceToBand = abs(uv.y - center);
  float band = exp(-distanceToBand * distanceToBand * 22.0);
  float shimmer = 0.75 + 0.45 * noise(vec2(uv.x * 6.0 - t * 0.12, seed * 9.0));
  return band * shimmer;
}

void main() {
  vec2 uv = FlutterFragCoord().xy / uSize;
  uv.x *= uSize.x / uSize.y;
  float t = uTime;

  // Deep calm field, slightly lighter toward the top.
  vec3 color = mix(uColorC, uColorC * 1.35 + uColorA * 0.08, uv.y);

  float silkA = ribbon(uv, 0.0, t);
  float silkB = ribbon(uv, 1.0, t * 0.8 + 4.0);
  float silkC = ribbon(uv, 2.0, t * 0.6 + 9.0);

  color += uColorA * silkA * 0.55;
  color += mix(uColorA, uColorB, 0.45) * silkB * 0.38;
  color += uColorB * silkC * 0.22;

  // Fine vertical light threads inside the ribbons, like woven silk.
  float threads = noise(vec2(uv.x * 90.0, uv.y * 3.0 - t * 0.25));
  color += uColorA * threads * (silkA + silkB) * 0.10;

  // Gentle vignette keeps the edges quiet for text.
  vec2 centered = FlutterFragCoord().xy / uSize - 0.5;
  float vignette = 1.0 - dot(centered, centered) * 0.55;
  color *= vignette;

  // Intensity blends toward the plain deep field, never to black.
  color = mix(uColorC, color, clamp(uIntensity, 0.0, 1.0));

  fragColor = vec4(color, 1.0);
}
