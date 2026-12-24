/**
 * Sukoon design tokens — one coordinated system for shape, spacing, type and
 * motion, mirroring `sukoon_tokens.dart`: calm matte stone, a golden seed,
 * and Seed Bloom motion (anticipation → bloom → settle).
 */
import { type TextStyle, type ViewStyle } from 'react-native';
export declare const sukoonSpacing: {
    readonly xxs: 4;
    readonly xs: 8;
    readonly sm: 12;
    readonly md: 16;
    readonly lg: 20;
    readonly xl: 24;
    readonly xxl: 32;
    readonly page: 20;
    readonly touch: 48;
};
export declare const sukoonRadius: {
    readonly xs: 10;
    readonly sm: 14;
    readonly md: 20;
    readonly lg: 28;
    readonly xl: 36;
    readonly pill: 999;
};
/**
 * Seed Bloom motion: elements contract toward their seed point, unfold like
 * a petal, then settle elastically in shape only — never bouncing position.
 * Curves are the exact cubic-beziers from the Flutter tokens.
 */
export declare const sukoonMotion: {
    readonly duration: {
        readonly anticipation: 140;
        readonly bloom: 320;
        readonly settle: 460;
        readonly travel: 380;
        readonly quick: 180;
    };
    readonly easing: {
        /** Signature bloom curve with a gentle overshoot in shape. */
        readonly bloom: import("react-native").EasingFunction;
        /** Calm travel curve for elements moving across the screen. */
        readonly travel: import("react-native").EasingFunction;
        /** Soft clay press curve. */
        readonly press: import("react-native").EasingFunction;
        readonly out: import("react-native").EasingFunction;
        readonly inOut: import("react-native").EasingFunction;
    };
};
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
export declare const sukoonTypography: Record<'displayLarge' | 'displayMedium' | 'headlineLarge' | 'headlineMedium' | 'titleLarge' | 'titleMedium' | 'titleSmall' | 'bodyLarge' | 'bodyMedium' | 'bodySmall' | 'labelLarge' | 'labelMedium' | 'labelSmall', SukoonTypeStyle>;
/**
 * Elevation — Sukoon prefers tonal layering and hairline outlines over heavy
 * shadows; elevation stays whisper-soft.
 */
export declare function sukoonShadow(level: 'flat' | 'card' | 'raised' | 'floating' | 'overlay', shadowColor: string): ViewStyle;
/** Responsive breakpoints (logical pixels), same as Flutter. */
export declare const sukoonBreakpoints: {
    readonly compact: 600;
    readonly medium: 1024;
    readonly expanded: 1440;
};
