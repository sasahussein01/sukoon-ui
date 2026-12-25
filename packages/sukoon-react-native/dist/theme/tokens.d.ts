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
export declare const sukoonGlass: {
    readonly version: 5;
    readonly blur: {
        readonly light: 10;
        readonly standard: 18;
        readonly strong: 26;
    };
    readonly saturate: 1.3;
    readonly contrast: {
        readonly light: 1.06;
        readonly dark: 1.08;
    };
    readonly brightness: {
        readonly light: 1.03;
        readonly dark: 1.08;
    };
    readonly alpha: {
        readonly light: {
            readonly tintSoft: 0.44;
            readonly tint: 0.62;
            readonly tintStrong: 0.86;
            readonly edge: 0.95;
            readonly edgeDim: 0.3;
        };
        readonly dark: {
            readonly tintSoft: 0.36;
            readonly tint: 0.52;
            readonly tintStrong: 0.78;
            readonly edge: 0.32;
            readonly edgeDim: 0.45;
        };
    };
    readonly colors: {
        readonly light: {
            readonly tint: "rgba(255,255,251,0.62)";
            readonly tintSoft: "rgba(255,255,251,0.44)";
            readonly tintStrong: "rgba(255,255,251,0.86)";
            readonly ink: "#15231A";
            readonly inkSoft: "#41543F";
            readonly edge: "rgba(255,255,255,0.95)";
            readonly edgeDim: "rgba(52,74,56,0.3)";
            readonly olive: "#39513F";
            readonly oliveDeep: "#2C4032";
            readonly seed: "#C49A52";
            readonly solid: "#FBF9F0";
            readonly solidSoft: "#F4F1E4";
        };
        readonly dark: {
            readonly tint: "rgba(38,48,38,0.52)";
            readonly tintSoft: "rgba(38,48,38,0.36)";
            readonly tintStrong: "rgba(42,54,42,0.78)";
            readonly ink: "#ECEADE";
            readonly inkSoft: "#A9B3A2";
            readonly edge: "rgba(236,234,222,0.32)";
            readonly edgeDim: "rgba(0,0,0,0.45)";
            readonly olive: "#46573F";
            readonly oliveDeep: "#39482F";
            readonly seed: "#CFA75F";
            readonly solid: "#232D21";
            readonly solidSoft: "#1C251B";
        };
        readonly midnight: {
            readonly tint: "rgba(30,38,46,0.52)";
            readonly tintSoft: "rgba(30,38,46,0.36)";
            readonly tintStrong: "rgba(34,43,52,0.78)";
            readonly ink: "#E8E9E2";
            readonly inkSoft: "#9AA39C";
            readonly edge: "rgba(232,233,226,0.32)";
            readonly edgeDim: "rgba(0,0,0,0.45)";
            readonly olive: "#3E5142";
            readonly oliveDeep: "#314134";
            readonly seed: "#CFA75F";
            readonly solid: "#1B222B";
            readonly solidSoft: "#151C24";
        };
    };
    readonly seedTint: {
        readonly light: "rgba(196,154,82,0.14)";
        readonly lightStrong: "rgba(196,154,82,0.22)";
        readonly dark: "rgba(207,167,95,0.14)";
        readonly darkStrong: "rgba(207,167,95,0.22)";
    };
    readonly petal: {
        readonly large: 30;
        readonly seed: 12;
    };
    readonly petalSmall: {
        readonly large: 20;
        readonly seed: 9;
    };
    readonly backdropWash: {
        readonly ivory: {
            readonly top: "#EEF0E2";
            readonly mid: "#F4F1E4";
            readonly bottom: "#E9ECDC";
            readonly sageWash: "rgba(168,190,164,0.5)";
            readonly sandWash: "rgba(226,214,182,0.55)";
        };
        readonly sage: {
            readonly top: "#E8EDDA";
            readonly mid: "#EEF0E0";
            readonly bottom: "#DDE5CF";
            readonly sageWash: "rgba(146,175,145,0.55)";
            readonly sandWash: "rgba(220,211,176,0.5)";
        };
        readonly onyxOlive: {
            readonly top: "#1A2118";
            readonly mid: "#141A13";
            readonly bottom: "#10150F";
            readonly sageWash: "rgba(74,96,66,0.5)";
            readonly sandWash: "rgba(96,84,52,0.34)";
        };
        readonly midnight: {
            readonly top: "#141A20";
            readonly mid: "#0F1319";
            readonly bottom: "#0B0F13";
            readonly sageWash: "rgba(58,76,88,0.48)";
            readonly sandWash: "rgba(70,84,66,0.36)";
        };
    };
};
export type SukoonGlassMode = keyof typeof sukoonGlass.colors;
export type SukoonGlassTone = 'default' | 'strong' | 'soft' | 'light' | 'seed' | 'seed-strong';
export type SukoonGlassWash = keyof typeof sukoonGlass.backdropWash;
/** Island v5 tokens (v16): one black pill, compact/expanded/split, 10 kinds. */
export declare const sukoonIsland: {
    readonly version: 5;
    readonly colors: {
        readonly background: "#0A0D0A";
        readonly ink: "#F4F2E9";
        readonly sub: "rgba(244,242,233,0.66)";
        readonly accept: "#39513F";
        readonly decline: "#7C352E";
        readonly danger: "#E0655A";
        readonly ok: "#8FBF8A";
        readonly warn: "#D9B26A";
        readonly shareMeter: "#A9C4A4";
        readonly meterTrack: "rgba(244,242,233,0.18)";
        readonly action: "rgba(244,242,233,0.14)";
        readonly edge: "rgba(255,255,255,0.1)";
    };
    readonly sizes: {
        readonly compactMinHeight: 48;
        readonly compactPaddingInline: 18;
        readonly compactPaddingBlock: 9;
        readonly gap: 12;
        readonly expandedWidth: 420;
        readonly expandedPaddingInline: 22;
        readonly expandedPaddingBlock: 20;
        readonly expandedGap: 10;
        readonly splitGap: 10;
        readonly splitMinHeight: 40;
        readonly maxWidth: 560;
        readonly avatar: 40;
        readonly action: 42;
        readonly meterHeight: 6;
        readonly recDot: 10;
        readonly check: 34;
        readonly petalLarge: 30;
        readonly petalSeed: 12;
    };
    readonly states: readonly ["compact", "expanded", "split"];
    readonly kinds: readonly ["call", "timer", "charging", "face-unlock", "share", "recording", "navigation", "score", "crypto", "agent"];
    readonly motionMs: 380;
};
export type SukoonIslandStateName = (typeof sukoonIsland.states)[number];
export type SukoonIslandKind = (typeof sukoonIsland.kinds)[number];
