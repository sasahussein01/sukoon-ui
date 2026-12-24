"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.sukoonBreakpoints = exports.sukoonTypography = exports.sukoonMotion = exports.sukoonRadius = exports.sukoonSpacing = void 0;
exports.sukoonShadow = sukoonShadow;
/**
 * Sukoon design tokens — one coordinated system for shape, spacing, type and
 * motion, mirroring `sukoon_tokens.dart`: calm matte stone, a golden seed,
 * and Seed Bloom motion (anticipation → bloom → settle).
 */
const react_native_1 = require("react-native");
exports.sukoonSpacing = {
    xxs: 4,
    xs: 8,
    sm: 12,
    md: 16,
    lg: 20,
    xl: 24,
    xxl: 32,
    page: 20,
    touch: 48,
};
exports.sukoonRadius = {
    xs: 10,
    sm: 14,
    md: 20,
    lg: 28,
    xl: 36,
    pill: 999,
};
/**
 * Seed Bloom motion: elements contract toward their seed point, unfold like
 * a petal, then settle elastically in shape only — never bouncing position.
 * Curves are the exact cubic-beziers from the Flutter tokens.
 */
exports.sukoonMotion = {
    duration: {
        anticipation: 140,
        bloom: 320,
        settle: 460,
        travel: 380,
        quick: 180,
    },
    easing: {
        /** Signature bloom curve with a gentle overshoot in shape. */
        bloom: react_native_1.Easing.bezier(0.22, 1.36, 0.36, 1.0),
        /** Calm travel curve for elements moving across the screen. */
        travel: react_native_1.Easing.bezier(0.65, 0.0, 0.2, 1.0),
        /** Soft clay press curve. */
        press: react_native_1.Easing.bezier(0.34, 1.4, 0.64, 1.0),
        out: react_native_1.Easing.out(react_native_1.Easing.cubic),
        inOut: react_native_1.Easing.inOut(react_native_1.Easing.cubic),
    },
};
exports.sukoonTypography = {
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
function sukoonShadow(level, shadowColor) {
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
exports.sukoonBreakpoints = {
    compact: 600,
    medium: 1024,
    expanded: 1440,
};
