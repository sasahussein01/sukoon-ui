// Sukoon UI — Glass Refraction (انكسار الزجاج)
// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Original shader for Sukoon UI v17: the calm wash behind a glass
// surface bends softly near the petal edge, like light through thick
// frosted glass. Matte and quiet — no glow, no neon, no aurora.
// Uniform contract (shared by all Sukoon shaders, in declaration order):
//   uSize      — viewport size in pixels
//   uTime      — seconds
//   uIntensity — 0..1 refraction strength
//   uColorA/B/C— theme colors (sage / seed gold / surface)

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

// Calm three-stop wash the glass refracts.
vec3 wash(vec2 uv) {
  float diag = clamp(uv.x * 0.45 + uv.y * 0.75, 0.0, 1.0);
  vec3 c = mix(uColorC, uColorA, smoothstep(0.15, 0.95, diag) * 0.55);
  c = mix(c, uColorB, smoothstep(0.75, 1.15, diag) * 0.28);
  return c;
}

void main() {
  vec2 uv = FlutterFragCoord().xy / uSize;
  float strength = clamp(uIntensity, 0.0, 1.0);

  // Slow, tiny drift so the surface feels alive but never busy.
  float drift = noise(uv * 3.0 + vec2(uTime * 0.015, uTime * 0.01));

  // Refraction: sample the wash at a position bent by a soft lens
  // field — strongest near the edges, calm in the middle where text
  // usually sits.
  vec2 centred = uv - 0.5;
  float edge = smoothstep(0.18, 0.72, length(centred));
  vec2 bent = uv + centred * edge * 0.16 * strength
      + vec2(drift - 0.5) * 0.012 * strength;

  vec3 color = wash(bent);

  // Hairline of light where the bend is strongest (the bevel), kept
  // matte: a whisper, not a glow.
  float bevel = smoothstep(0.55, 0.72, length(centred))
      * (1.0 - smoothstep(0.72, 0.9, length(centred)));
  color += bevel * 0.05 * strength;

  // Fine grain so large calm areas never band.
  float grain = hash(FlutterFragCoord().xy + fract(uTime) * 271.0) - 0.5;
  color += grain * 0.03;

  fragColor = vec4(color, 1.0);
}
