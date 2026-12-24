// Sukoon UI — Liquid Metal (معدن سائل)
// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Original shader for Sukoon UI: domain-warped fbm folds that read as
// slow liquid metal — silvery highlights over sage-teal depths, with
// the golden seed glinting along the sharpest ridges.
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
  mat2 turn = mat2(0.80, 0.60, -0.60, 0.80);
  for (int i = 0; i < 5; i++) {
    value += amplitude * noise(p);
    p = turn * p * 2.02 + vec2(3.1, 7.7);
    amplitude *= 0.5;
  }
  return value;
}

void main() {
  vec2 uv = FlutterFragCoord().xy / uSize;
  uv.x *= uSize.x / uSize.y;
  float t = uTime * 0.07;

  vec2 p = uv * 2.6;

  // Two rounds of domain warping fold the field into liquid ridges.
  vec2 warpA = vec2(
    fbm(p + vec2(0.0, t)),
    fbm(p + vec2(5.2, 1.3) - vec2(t, 0.0))
  );
  vec2 warpB = vec2(
    fbm(p + 2.4 * warpA + vec2(1.7, 9.2) + vec2(t * 0.6, 0.0)),
    fbm(p + 2.4 * warpA + vec2(8.3, 2.8) - vec2(0.0, t * 0.5))
  );
  float field = fbm(p + 2.2 * warpB);

  // Metallic ramp: deep teal valleys, sage midtones, silver crests.
  vec3 silver = vec3(0.92, 0.96, 0.94);
  vec3 color = mix(uColorC, uColorA, smoothstep(0.18, 0.55, field));
  color = mix(color, mix(uColorA, silver, 0.55), smoothstep(0.55, 0.78, field));
  color = mix(color, silver, smoothstep(0.78, 0.95, field));

  // Golden glints where the warp stretches hardest.
  float glint = pow(clamp(length(warpB - warpA) * 1.15, 0.0, 1.0), 3.0);
  color += uColorB * glint * 0.35;

  // A slow sheen sweeping diagonally, like light across brushed metal.
  float sheen = exp(-pow((uv.x + uv.y - 1.0 - 0.35 * sin(uTime * 0.11)) * 2.4, 2.0));
  color += silver * sheen * 0.10;

  vec2 centered = FlutterFragCoord().xy / uSize - 0.5;
  color *= 1.0 - dot(centered, centered) * 0.45;

  color = mix(uColorC, color, clamp(uIntensity, 0.0, 1.0));

  fragColor = vec4(color, 1.0);
}
