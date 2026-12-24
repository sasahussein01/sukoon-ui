/**
 * Sukoon color presets — the same 10 identities as the Flutter package
 * (`lib/src/sukoon/foundation/sukoon_presets.dart`).
 *
 * `sukoon` (flagship) and `onyxOlive` are hand-tuned and copied value-for-value
 * from the Dart schemes. The other eight are generated in Dart with Material's
 * HCT `ColorScheme.fromSeed(..., DynamicSchemeVariant.fidelity)` plus Sukoon's
 * warm-surface overrides; with zero dependencies there is no HCT engine here, so
 * they are derived with an HSL tonal approximation that reproduces the same
 * override formulas (warm ivory / deep tinted surfaces, golden-seed tertiary)
 * and keeps the exact seed as the light primary and the exact accent as the
 * dark tertiary. Expect close, not pixel-identical, tonal steps vs Flutter.
 */
export type SukoonPresetName = 'sukoon' | 'ocean' | 'sunset' | 'violet' | 'rose' | 'mono' | 'aurora' | 'pearl' | 'midnight' | 'onyxOlive';
export type SukoonColorSchemeName = 'light' | 'dark';
/** Full Sukoon color roles (mirrors the Flutter ColorScheme roles we use). */
export interface SukoonColors {
    primary: string;
    onPrimary: string;
    primaryContainer: string;
    onPrimaryContainer: string;
    secondary: string;
    onSecondary: string;
    secondaryContainer: string;
    onSecondaryContainer: string;
    tertiary: string;
    onTertiary: string;
    tertiaryContainer: string;
    onTertiaryContainer: string;
    error: string;
    onError: string;
    errorContainer: string;
    onErrorContainer: string;
    surface: string;
    onSurface: string;
    surfaceDim: string;
    surfaceBright: string;
    surfaceContainerLowest: string;
    surfaceContainerLow: string;
    surfaceContainer: string;
    surfaceContainerHigh: string;
    surfaceContainerHighest: string;
    onSurfaceVariant: string;
    outline: string;
    outlineVariant: string;
    shadow: string;
    scrim: string;
    inverseSurface: string;
    onInverseSurface: string;
    inversePrimary: string;
    /** The golden seed dot — Sukoon's signature accent mark. */
    seedDot: string;
}
export interface SukoonPreset {
    name: SukoonPresetName;
    label: string;
    arabicLabel: string;
    /** Primary seed color. */
    seed: string;
    /** Accent (seed-dot / tertiary) color. */
    accent: string;
    light: SukoonColors;
    dark: SukoonColors;
}
/** Alpha-blend `fg` over `bg` — Dart `Color.alphaBlend(fg.withValues(alpha), bg)`. */
export declare function blend(fg: string, alpha: number, bg: string): string;
/** Mix two colors; `t` is the weight of `b`. */
export declare function mix(a: string, b: string, t: number): string;
/**
 * Build a Sukoon-flavored scheme from any seed + accent. Surfaces stay calm
 * and warm-tinted, the accent fills the tertiary / seed-dot role.
 */
export declare function sukoonSchemeFromSeed(seed: string, scheme: SukoonColorSchemeName, accent?: string): SukoonColors;
export declare const sukoonPresets: Record<SukoonPresetName, SukoonPreset>;
export declare const sukoonPresetList: SukoonPreset[];
