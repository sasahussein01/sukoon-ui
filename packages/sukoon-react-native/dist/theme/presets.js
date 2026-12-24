"use strict";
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
Object.defineProperty(exports, "__esModule", { value: true });
exports.sukoonPresetList = exports.sukoonPresets = void 0;
exports.blend = blend;
exports.mix = mix;
exports.sukoonSchemeFromSeed = sukoonSchemeFromSeed;
function hexToRgb(hex) {
    const h = hex.replace('#', '');
    return {
        r: parseInt(h.slice(0, 2), 16),
        g: parseInt(h.slice(2, 4), 16),
        b: parseInt(h.slice(4, 6), 16),
    };
}
function rgbToHex({ r, g, b }) {
    const c = (v) => Math.max(0, Math.min(255, Math.round(v)))
        .toString(16)
        .padStart(2, '0')
        .toUpperCase();
    return `#${c(r)}${c(g)}${c(b)}`;
}
/** Alpha-blend `fg` over `bg` — Dart `Color.alphaBlend(fg.withValues(alpha), bg)`. */
function blend(fg, alpha, bg) {
    const f = hexToRgb(fg);
    const b = hexToRgb(bg);
    return rgbToHex({
        r: f.r * alpha + b.r * (1 - alpha),
        g: f.g * alpha + b.g * (1 - alpha),
        b: f.b * alpha + b.b * (1 - alpha),
    });
}
/** Mix two colors; `t` is the weight of `b`. */
function mix(a, b, t) {
    return blend(b, t, a);
}
function hexToHsl(hex) {
    const { r, g, b } = hexToRgb(hex);
    const rn = r / 255;
    const gn = g / 255;
    const bn = b / 255;
    const max = Math.max(rn, gn, bn);
    const min = Math.min(rn, gn, bn);
    const l = (max + min) / 2;
    if (max === min)
        return { h: 0, s: 0, l };
    const d = max - min;
    const s = l > 0.5 ? d / (2 - max - min) : d / (max + min);
    let h;
    if (max === rn)
        h = ((gn - bn) / d + (gn < bn ? 6 : 0)) * 60;
    else if (max === gn)
        h = ((bn - rn) / d + 2) * 60;
    else
        h = ((rn - gn) / d + 4) * 60;
    return { h, s, l };
}
function hslToHex({ h, s, l }) {
    const c = (1 - Math.abs(2 * l - 1)) * s;
    const x = c * (1 - Math.abs(((h / 60) % 2) - 1));
    const m = l - c / 2;
    let r = 0;
    let g = 0;
    let b = 0;
    if (h < 60)
        [r, g, b] = [c, x, 0];
    else if (h < 120)
        [r, g, b] = [x, c, 0];
    else if (h < 180)
        [r, g, b] = [0, c, x];
    else if (h < 240)
        [r, g, b] = [0, x, c];
    else if (h < 300)
        [r, g, b] = [x, 0, c];
    else
        [r, g, b] = [c, 0, x];
    return rgbToHex({ r: (r + m) * 255, g: (g + m) * 255, b: (b + m) * 255 });
}
/** Same hue, new lightness, saturation scaled — a tonal step of the seed. */
function tone(hex, lightness, satScale = 1) {
    const hsl = hexToHsl(hex);
    return hslToHex({
        h: hsl.h,
        s: Math.max(0, Math.min(1, hsl.s * satScale)),
        l: lightness,
    });
}
function luminance(hex) {
    const { r, g, b } = hexToRgb(hex);
    const f = (v) => {
        const n = v / 255;
        return n <= 0.03928 ? n / 12.92 : Math.pow((n + 0.055) / 1.055, 2.4);
    };
    return 0.2126 * f(r) + 0.7152 * f(g) + 0.0722 * f(b);
}
/** White or deep ink, whichever reads on `bg`. */
function onColor(bg) {
    return luminance(bg) > 0.35 ? '#15211C' : '#FFFFFF';
}
/* ------------------------------------------------------------------ */
/* Hand-tuned schemes — exact values from sukoon_presets.dart          */
/* ------------------------------------------------------------------ */
const flagshipLight = {
    primary: '#0B6552',
    onPrimary: '#FFFFFF',
    primaryContainer: '#C9EAD9',
    onPrimaryContainer: '#06382C',
    secondary: '#4E6E60',
    onSecondary: '#FFFFFF',
    secondaryContainer: '#DDE8DC',
    onSecondaryContainer: '#1C2E26',
    tertiary: '#B57E24',
    onTertiary: '#FFFFFF',
    tertiaryContainer: '#F6E3BC',
    onTertiaryContainer: '#45300A',
    error: '#B3261E',
    onError: '#FFFFFF',
    errorContainer: '#F9DEDC',
    onErrorContainer: '#410E0B',
    surface: '#F6F3EC',
    onSurface: '#15211C',
    surfaceDim: '#ECE6D8',
    surfaceBright: '#FFFEFA',
    surfaceContainerLowest: '#FFFFFF',
    surfaceContainerLow: '#FBF8F1',
    surfaceContainer: '#F0EBDD',
    surfaceContainerHigh: '#E7DFCC',
    surfaceContainerHighest: '#DDD3BA',
    onSurfaceVariant: '#55665C',
    outline: '#B9AF97',
    outlineVariant: '#E3DAC6',
    shadow: '#16302A',
    scrim: '#0C1712',
    inverseSurface: '#1E2E27',
    onInverseSurface: '#F2F5F0',
    inversePrimary: '#7FD1B9',
    seedDot: '#C98A2E',
};
const flagshipDark = {
    primary: '#82D8BC',
    onPrimary: '#06382C',
    primaryContainer: '#14503F',
    onPrimaryContainer: '#C9EAD9',
    secondary: '#B4CDBE',
    onSecondary: '#22362C',
    secondaryContainer: '#2A3D33',
    onSecondaryContainer: '#DDE8DC',
    tertiary: '#E4B96E',
    onTertiary: '#3A2A0E',
    tertiaryContainer: '#4A3A1C',
    onTertiaryContainer: '#F6E3BC',
    error: '#F2B8B5',
    onError: '#601410',
    errorContainer: '#8C1D18',
    onErrorContainer: '#F9DEDC',
    surface: '#0C130F',
    onSurface: '#EDF3EE',
    surfaceDim: '#090F0C',
    surfaceBright: '#1C2921',
    surfaceContainerLowest: '#070C09',
    surfaceContainerLow: '#111A14',
    surfaceContainer: '#1A2820',
    surfaceContainerHigh: '#24352B',
    surfaceContainerHighest: '#2F4438',
    onSurfaceVariant: '#A3B4AA',
    outline: '#42564A',
    outlineVariant: '#2A3830',
    shadow: '#000000',
    scrim: '#000000',
    inverseSurface: '#E6EDE8',
    onInverseSurface: '#1B2821',
    inversePrimary: '#0B6552',
    seedDot: '#E4B96E',
};
const onyxLight = {
    primary: '#3E4A2A',
    onPrimary: '#FFFFFF',
    primaryContainer: '#DCE6C4',
    onPrimaryContainer: '#243012',
    secondary: '#5C6650',
    onSecondary: '#FFFFFF',
    secondaryContainer: '#E3E7D2',
    onSecondaryContainer: '#2A301E',
    tertiary: '#8A6420',
    onTertiary: '#FFFFFF',
    tertiaryContainer: '#F3E2B8',
    onTertiaryContainer: '#45300A',
    error: '#B3261E',
    onError: '#FFFFFF',
    errorContainer: '#F9DEDC',
    onErrorContainer: '#410E0B',
    surface: '#F5F3EA',
    onSurface: '#1C2014',
    surfaceDim: '#E9E7D8',
    surfaceBright: '#FFFEF8',
    surfaceContainerLowest: '#FFFFFF',
    surfaceContainerLow: '#FAF8F0',
    surfaceContainer: '#EFEAD9',
    surfaceContainerHigh: '#E6E0C8',
    surfaceContainerHighest: '#DBD4B8',
    onSurfaceVariant: '#59614E',
    outline: '#A9AE95',
    outlineVariant: '#E0DEC9',
    shadow: '#23281A',
    scrim: '#12140E',
    inverseSurface: '#262B1D',
    onInverseSurface: '#F2F1E6',
    inversePrimary: '#9FE8CB',
    seedDot: '#D9B36A',
};
const onyxDark = {
    primary: '#7FE3C0',
    onPrimary: '#06231A',
    primaryContainer: '#17493A',
    onPrimaryContainer: '#B8F2DC',
    secondary: '#BFC7AC',
    onSecondary: '#272E1C',
    secondaryContainer: '#333A28',
    onSecondaryContainer: '#E2E6D4',
    tertiary: '#D9B36A',
    onTertiary: '#33270C',
    tertiaryContainer: '#4A3B1C',
    onTertiaryContainer: '#F3E2B8',
    error: '#F2B8B5',
    onError: '#601410',
    errorContainer: '#8C1D18',
    onErrorContainer: '#F9DEDC',
    surface: '#12140E',
    onSurface: '#F4F3EC',
    surfaceDim: '#0D0F09',
    surfaceBright: '#2B2F21',
    surfaceContainerLowest: '#0A0C07',
    surfaceContainerLow: '#1A1D13',
    surfaceContainer: '#23261B',
    surfaceContainerHigh: '#2B2F21',
    surfaceContainerHighest: '#353A29',
    onSurfaceVariant: '#A9AE9C',
    outline: '#5C6350',
    outlineVariant: '#333829',
    shadow: '#000000',
    scrim: '#000000',
    inverseSurface: '#EDEBDD',
    onInverseSurface: '#22261A',
    inversePrimary: '#1F6B52',
    seedDot: '#D9B36A',
};
/* ------------------------------------------------------------------ */
/* Generated schemes — mirrors SukoonPresetScheme.fromSeed overrides   */
/* ------------------------------------------------------------------ */
/**
 * Build a Sukoon-flavored scheme from any seed + accent. Surfaces stay calm
 * and warm-tinted, the accent fills the tertiary / seed-dot role.
 */
function sukoonSchemeFromSeed(seed, scheme, accent = '#B57E24') {
    const tint = (alpha, over) => blend(seed, alpha, over);
    if (scheme === 'light') {
        const primary = seed;
        const tertiary = blend('#000000', 0.08, accent); // Dart fromSeed formula
        return {
            primary,
            onPrimary: onColor(primary),
            primaryContainer: tone(seed, 0.88, 0.85),
            onPrimaryContainer: tone(seed, 0.14, 0.9),
            secondary: tone(seed, 0.38, 0.42),
            onSecondary: '#FFFFFF',
            secondaryContainer: tone(seed, 0.9, 0.35),
            onSecondaryContainer: tone(seed, 0.16, 0.4),
            tertiary,
            onTertiary: '#FFFFFF',
            tertiaryContainer: tint(0.1, '#F6E3BC'),
            onTertiaryContainer: '#45300A',
            error: '#B3261E',
            onError: '#FFFFFF',
            errorContainer: '#F9DEDC',
            onErrorContainer: '#410E0B',
            surface: tint(0.035, '#F7F4EE'),
            onSurface: '#181D1B',
            surfaceDim: tint(0.07, '#ECE6D8'),
            surfaceBright: '#FFFEFA',
            surfaceContainerLowest: '#FFFFFF',
            surfaceContainerLow: tint(0.025, '#FBF8F1'),
            surfaceContainer: tint(0.055, '#F0EBDD'),
            surfaceContainerHigh: tint(0.08, '#E7DFCC'),
            surfaceContainerHighest: tint(0.1, '#DDD3BA'),
            onSurfaceVariant: '#59625D',
            outline: tone(seed, 0.55, 0.22),
            outlineVariant: tint(0.06, '#E3DAC6'),
            shadow: tone(seed, 0.12, 0.5),
            scrim: '#0C1712',
            inverseSurface: tone(seed, 0.16, 0.45),
            onInverseSurface: '#F2F5F0',
            inversePrimary: tone(seed, 0.78, 0.8),
            seedDot: accent,
        };
    }
    const primary = tone(seed, 0.78, 0.85);
    return {
        primary,
        onPrimary: tone(seed, 0.13, 0.9),
        primaryContainer: tone(seed, 0.28, 0.85),
        onPrimaryContainer: tone(seed, 0.88, 0.8),
        secondary: tone(seed, 0.8, 0.35),
        onSecondary: tone(seed, 0.18, 0.4),
        secondaryContainer: tone(seed, 0.26, 0.35),
        onSecondaryContainer: tone(seed, 0.9, 0.3),
        tertiary: accent,
        onTertiary: '#33260C',
        tertiaryContainer: '#4A3A1C',
        onTertiaryContainer: '#F6E3BC',
        error: '#F2B8B5',
        onError: '#601410',
        errorContainer: '#8C1D18',
        onErrorContainer: '#F9DEDC',
        surface: tint(0.1, '#0C1114'),
        onSurface: '#EDF1F0',
        surfaceDim: tint(0.06, '#090D0F'),
        surfaceBright: tint(0.16, '#1A2226'),
        surfaceContainerLowest: '#070A0C',
        surfaceContainerLow: tint(0.1, '#10161A'),
        surfaceContainer: tint(0.14, '#182126'),
        surfaceContainerHigh: tint(0.18, '#212D33'),
        surfaceContainerHighest: tint(0.22, '#2B3A41'),
        onSurfaceVariant: '#A7B2AE',
        outline: tone(seed, 0.42, 0.3),
        outlineVariant: tint(0.14, '#28333A'),
        shadow: '#000000',
        scrim: '#000000',
        inverseSurface: '#E6EDE8',
        onInverseSurface: tone(seed, 0.16, 0.45),
        inversePrimary: seed,
        seedDot: accent,
    };
}
/* ------------------------------------------------------------------ */
/* The 10 presets                                                      */
/* ------------------------------------------------------------------ */
function generated(name, label, arabicLabel, seed, accent) {
    return {
        name,
        label,
        arabicLabel,
        seed,
        accent,
        light: sukoonSchemeFromSeed(seed, 'light', accent),
        dark: sukoonSchemeFromSeed(seed, 'dark', accent),
    };
}
exports.sukoonPresets = {
    /** Flagship: jewel sage-teal, luminous mint, golden seed, warm ivory. */
    sukoon: {
        name: 'sukoon',
        label: 'Sukoon',
        arabicLabel: 'سكون',
        seed: '#0B6552',
        accent: '#C98A2E',
        light: flagshipLight,
        dark: flagshipDark,
    },
    ocean: generated('ocean', 'Ocean', 'محيط', '#0A6484', '#E3A653'),
    sunset: generated('sunset', 'Sunset', 'غروب', '#C8562B', '#ECB84E'),
    violet: generated('violet', 'Violet', 'بنفسجي', '#6842B4', '#DFA845'),
    rose: generated('rose', 'Rose', 'وردي', '#B8365F', '#7FA98C'),
    mono: generated('mono', 'Mono', 'أحادي', '#363E47', '#C98A2E'),
    aurora: generated('aurora', 'Aurora', 'أورورا', '#0E7C86', '#7C5CD6'),
    pearl: generated('pearl', 'Pearl', 'لؤلؤي', '#8A7B5C', '#C9A86A'),
    midnight: generated('midnight', 'Midnight', 'منتصف الليل', '#1B3A6B', '#D9A441'),
    /** Premium dark-fintech olive, hand-tuned both ways. */
    onyxOlive: {
        name: 'onyxOlive',
        label: 'Onyx Olive',
        arabicLabel: 'زيتوني ليلي',
        seed: '#7FE3C0',
        accent: '#D9B36A',
        light: onyxLight,
        dark: onyxDark,
    },
};
exports.sukoonPresetList = Object.values(exports.sukoonPresets);
