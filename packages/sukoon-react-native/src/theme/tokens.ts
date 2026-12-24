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
