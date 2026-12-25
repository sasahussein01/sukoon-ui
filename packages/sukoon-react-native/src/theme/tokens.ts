/**
 * Sukoon design tokens — one coordinated system for shape, spacing, type and
 * motion, mirroring `sukoon_tokens.dart`: calm matte stone, a golden seed,
 * and Seed Bloom motion (anticipation → bloom → settle).
 */
import { Easing, type TextStyle, type ViewStyle } from 'react-native';

export const sukoonSpacing = {
  xxs: 4,
  xs: 8,
  sm: 12,
  md: 16,
  lg: 20,
  xl: 24,
  xxl: 32,
  page: 20,
  touch: 48,
} as const;

export const sukoonRadius = {
  xs: 10,
  sm: 14,
  md: 20,
  lg: 28,
  xl: 36,
  pill: 999,
} as const;

/**
 * Seed Bloom motion: elements contract toward their seed point, unfold like
 * a petal, then settle elastically in shape only — never bouncing position.
 * Curves are the exact cubic-beziers from the Flutter tokens.
 */
export const sukoonMotion = {
  duration: {
    anticipation: 140,
    bloom: 320,
    settle: 460,
    travel: 380,
    quick: 180,
  },
  easing: {
    /** Signature bloom curve with a gentle overshoot in shape. */
    bloom: Easing.bezier(0.22, 1.36, 0.36, 1.0),
    /** Calm travel curve for elements moving across the screen. */
    travel: Easing.bezier(0.65, 0.0, 0.2, 1.0),
    /** Soft clay press curve. */
    press: Easing.bezier(0.34, 1.4, 0.64, 1.0),
    out: Easing.out(Easing.cubic),
    inOut: Easing.inOut(Easing.cubic),
  },
} as const;

/**
 * Typography scale. Font families are intentionally unset by default so the
 * platform font (SF Pro / Roboto, with native Arabic shaping) is used; pass
 * `fontFamily` to SukoonProvider after loading IBM Plex Sans Arabic / Inter
 * (e.g. via expo-font) to match the Flutter package exactly.
 */
export interface SukoonTypeStyle {
  fontSize: number;
  lineHeight: number;
  fontWeight: TextStyle['fontWeight'];
  letterSpacing: number;
}

export const sukoonTypography: Record<
  | 'displayLarge'
  | 'displayMedium'
  | 'headlineLarge'
  | 'headlineMedium'
  | 'titleLarge'
  | 'titleMedium'
  | 'titleSmall'
  | 'bodyLarge'
  | 'bodyMedium'
  | 'bodySmall'
  | 'labelLarge'
  | 'labelMedium'
  | 'labelSmall',
  SukoonTypeStyle
> = {
  displayLarge: { fontSize: 40, lineHeight: 48, fontWeight: '700', letterSpacing: -0.8 },
  displayMedium: { fontSize: 32, lineHeight: 40, fontWeight: '700', letterSpacing: -0.6 },
  headlineLarge: { fontSize: 28, lineHeight: 36, fontWeight: '700', letterSpacing: -0.4 },
  headlineMedium: { fontSize: 24, lineHeight: 32, fontWeight: '600', letterSpacing: -0.3 },
  titleLarge: { fontSize: 20, lineHeight: 28, fontWeight: '600', letterSpacing: -0.2 },
  titleMedium: { fontSize: 16, lineHeight: 24, fontWeight: '600', letterSpacing: -0.1 },
  titleSmall: { fontSize: 14, lineHeight: 20, fontWeight: '600', letterSpacing: 0 },
  bodyLarge: { fontSize: 16, lineHeight: 26, fontWeight: '400', letterSpacing: 0 },
  bodyMedium: { fontSize: 14, lineHeight: 22, fontWeight: '400', letterSpacing: 0 },
  bodySmall: { fontSize: 12, lineHeight: 18, fontWeight: '400', letterSpacing: 0.1 },
  labelLarge: { fontSize: 14, lineHeight: 20, fontWeight: '600', letterSpacing: 0.1 },
  labelMedium: { fontSize: 12, lineHeight: 16, fontWeight: '600', letterSpacing: 0.3 },
  labelSmall: { fontSize: 11, lineHeight: 16, fontWeight: '600', letterSpacing: 0.5 },
};

/**
 * Elevation — Sukoon prefers tonal layering and hairline outlines over heavy
 * shadows; elevation stays whisper-soft.
 */
export function sukoonShadow(
  level: 'flat' | 'card' | 'raised' | 'floating' | 'overlay',
  shadowColor: string,
): ViewStyle {
  switch (level) {
    case 'flat':
      return {};
    case 'card':
      return {
        shadowColor,
        shadowOffset: { width: 0, height: 1 },
        shadowOpacity: 0.06,
        shadowRadius: 6,
        elevation: 1,
      };
    case 'raised':
      return {
        shadowColor,
        shadowOffset: { width: 0, height: 4 },
        shadowOpacity: 0.1,
        shadowRadius: 14,
        elevation: 3,
      };
    case 'floating':
      return {
        shadowColor,
        shadowOffset: { width: 0, height: 8 },
        shadowOpacity: 0.16,
        shadowRadius: 24,
        elevation: 6,
      };
    case 'overlay':
      return {
        shadowColor,
        shadowOffset: { width: 0, height: 16 },
        shadowOpacity: 0.22,
        shadowRadius: 40,
        elevation: 10,
      };
  }
}

/** Responsive breakpoints (logical pixels), same as Flutter. */
export const sukoonBreakpoints = {
  compact: 600,
  medium: 1024,
  expanded: 1440,
} as const;

/**
 * Glass v5 + Island v5 (v16 parity) — exact values from
 * `packages/sukoon-tokens/tokens.json` (`glass` / `island` groups), shared
 * with web CSS, Compose and SwiftUI. Calm frosted glass + black island,
 * petal/gold-seed, no glow.
 *
 * Honest RN note: React Native core has no backdrop blur. The glass
 * components render the translucent tint + hairline edge from these tokens;
 * `blur` tiers are the intensities to pass to a blur view you supply
 * (e.g. expo-blur's BlurView via SukoonGlassSurface's `renderBlur` slot).
 */
export const sukoonGlass = {
  version: 5,
  blur: { light: 10, standard: 18, strong: 26 },
  saturate: 1.3,
  contrast: { light: 1.06, dark: 1.08 },
  brightness: { light: 1.03, dark: 1.08 },
  alpha: {
    light: { tintSoft: 0.44, tint: 0.62, tintStrong: 0.86, edge: 0.95, edgeDim: 0.3 },
    dark: { tintSoft: 0.36, tint: 0.52, tintStrong: 0.78, edge: 0.32, edgeDim: 0.45 },
  },
  colors: {
    light: {
      tint: 'rgba(255,255,251,0.62)',
      tintSoft: 'rgba(255,255,251,0.44)',
      tintStrong: 'rgba(255,255,251,0.86)',
      ink: '#15231A',
      inkSoft: '#41543F',
      edge: 'rgba(255,255,255,0.95)',
      edgeDim: 'rgba(52,74,56,0.3)',
      olive: '#39513F',
      oliveDeep: '#2C4032',
      seed: '#C49A52',
      solid: '#FBF9F0',
      solidSoft: '#F4F1E4',
    },
    dark: {
      tint: 'rgba(38,48,38,0.52)',
      tintSoft: 'rgba(38,48,38,0.36)',
      tintStrong: 'rgba(42,54,42,0.78)',
      ink: '#ECEADE',
      inkSoft: '#A9B3A2',
      edge: 'rgba(236,234,222,0.32)',
      edgeDim: 'rgba(0,0,0,0.45)',
      olive: '#46573F',
      oliveDeep: '#39482F',
      seed: '#CFA75F',
      solid: '#232D21',
      solidSoft: '#1C251B',
    },
    midnight: {
      tint: 'rgba(30,38,46,0.52)',
      tintSoft: 'rgba(30,38,46,0.36)',
      tintStrong: 'rgba(34,43,52,0.78)',
      ink: '#E8E9E2',
      inkSoft: '#9AA39C',
      edge: 'rgba(232,233,226,0.32)',
      edgeDim: 'rgba(0,0,0,0.45)',
      olive: '#3E5142',
      oliveDeep: '#314134',
      seed: '#CFA75F',
      solid: '#1B222B',
      solidSoft: '#151C24',
    },
  },
  seedTint: {
    light: 'rgba(196,154,82,0.14)',
    lightStrong: 'rgba(196,154,82,0.22)',
    dark: 'rgba(207,167,95,0.14)',
    darkStrong: 'rgba(207,167,95,0.22)',
  },
  petal: { large: 30, seed: 12 },
  petalSmall: { large: 20, seed: 9 },
  backdropWash: {
    ivory: { top: '#EEF0E2', mid: '#F4F1E4', bottom: '#E9ECDC', sageWash: 'rgba(168,190,164,0.5)', sandWash: 'rgba(226,214,182,0.55)' },
    sage: { top: '#E8EDDA', mid: '#EEF0E0', bottom: '#DDE5CF', sageWash: 'rgba(146,175,145,0.55)', sandWash: 'rgba(220,211,176,0.5)' },
    onyxOlive: { top: '#1A2118', mid: '#141A13', bottom: '#10150F', sageWash: 'rgba(74,96,66,0.5)', sandWash: 'rgba(96,84,52,0.34)' },
    midnight: { top: '#141A20', mid: '#0F1319', bottom: '#0B0F13', sageWash: 'rgba(58,76,88,0.48)', sandWash: 'rgba(70,84,66,0.36)' },
  },
} as const;

export type SukoonGlassMode = keyof typeof sukoonGlass.colors;
export type SukoonGlassTone = 'default' | 'strong' | 'soft' | 'light' | 'seed' | 'seed-strong';
export type SukoonGlassWash = keyof typeof sukoonGlass.backdropWash;

/** Island v5 tokens (v16): one black pill, compact/expanded/split, 10 kinds. */
export const sukoonIsland = {
  version: 5,
  colors: {
    background: '#0A0D0A',
    ink: '#F4F2E9',
    sub: 'rgba(244,242,233,0.66)',
    accept: '#39513F',
    decline: '#7C352E',
    danger: '#E0655A',
    ok: '#8FBF8A',
    warn: '#D9B26A',
    shareMeter: '#A9C4A4',
    meterTrack: 'rgba(244,242,233,0.18)',
    action: 'rgba(244,242,233,0.14)',
    edge: 'rgba(255,255,255,0.1)',
  },
  sizes: {
    compactMinHeight: 48,
    compactPaddingInline: 18,
    compactPaddingBlock: 9,
    gap: 12,
    expandedWidth: 420,
    expandedPaddingInline: 22,
    expandedPaddingBlock: 20,
    expandedGap: 10,
    splitGap: 10,
    splitMinHeight: 40,
    maxWidth: 560,
    avatar: 40,
    action: 42,
    meterHeight: 6,
    recDot: 10,
    check: 34,
    petalLarge: 30,
    petalSeed: 12,
  },
  states: ['compact', 'expanded', 'split'],
  kinds: [
    'call', 'timer', 'charging', 'face-unlock', 'share',
    'recording', 'navigation', 'score', 'crypto', 'agent',
  ],
  motionMs: 380,
} as const;

export type SukoonIslandStateName = (typeof sukoonIsland.states)[number];
export type SukoonIslandKind = (typeof sukoonIsland.kinds)[number];
