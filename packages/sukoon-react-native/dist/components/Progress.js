"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.ProgressBar = ProgressBar;
exports.ProgressRing = ProgressRing;
const jsx_runtime_1 = require("react/jsx-runtime");
const react_1 = require("react");
const react_native_1 = require("react-native");
const context_1 = require("../theme/context");
const tokens_1 = require("../theme/tokens");
const SeedDot_1 = require("./SeedDot");
function useAnimatedFraction(progress) {
    const clamped = Math.max(0, Math.min(1, progress));
    const anim = (0, react_1.useRef)(new react_native_1.Animated.Value(clamped)).current;
    const [display, setDisplay] = (0, react_1.useState)(clamped);
    (0, react_1.useEffect)(() => {
        const id = anim.addListener(({ value }) => setDisplay(value));
        react_native_1.Animated.timing(anim, {
            toValue: clamped,
            duration: tokens_1.sukoonMotion.duration.settle,
            easing: tokens_1.sukoonMotion.easing.travel,
            useNativeDriver: false,
        }).start();
        return () => anim.removeListener(id);
    }, [anim, clamped]);
    return display;
}
/** Calm progress bar; fill grows from the start side (right in RTL). */
function ProgressBar({ progress, height = 10, color, seedTip = true, style, accessibilityLabel, testID, }) {
    const { colors, isRTL } = (0, context_1.useSukoonTheme)();
    const display = useAnimatedFraction(progress);
    return ((0, jsx_runtime_1.jsxs)(react_native_1.View, { testID: testID, accessibilityRole: "progressbar", accessibilityLabel: accessibilityLabel, accessibilityValue: { min: 0, max: 100, now: Math.round(progress * 100) }, style: [
            styles.track,
            { height, borderRadius: height / 2, backgroundColor: colors.surfaceContainerHighest },
            style,
        ], children: [(0, jsx_runtime_1.jsx)(react_native_1.View, { style: {
                    position: 'absolute',
                    top: 0,
                    bottom: 0,
                    width: `${display * 100}%`,
                    borderRadius: height / 2,
                    backgroundColor: color ?? colors.primary,
                    ...(isRTL ? { right: 0 } : { left: 0 }),
                } }), seedTip && display > 0.02 ? ((0, jsx_runtime_1.jsx)(SeedDot_1.SeedDot, { size: height * 0.62, style: {
                    position: 'absolute',
                    top: height * 0.19,
                    ...(isRTL
                        ? { right: `${display * 100}%`, marginRight: -height * 0.31 }
                        : { left: `${display * 100}%`, marginLeft: -height * 0.31 }),
                } })) : null] }));
}
const SEGMENTS = 60;
/**
 * Progress ring without SVG: 60 small rounded segments arranged by
 * rotate/translate transforms — smooth arc, zero dependencies.
 */
function ProgressRing({ progress, size = 96, strokeWidth = 9, color, children, style, accessibilityLabel, testID, }) {
    const { colors, typography, fontFamily } = (0, context_1.useSukoonTheme)();
    const display = useAnimatedFraction(progress);
    const radius = size / 2 - strokeWidth / 2;
    const segLength = (2 * Math.PI * radius) / SEGMENTS + 1.5;
    const activeCount = Math.round(display * SEGMENTS);
    return ((0, jsx_runtime_1.jsxs)(react_native_1.View, { testID: testID, accessibilityRole: "progressbar", accessibilityLabel: accessibilityLabel, accessibilityValue: { min: 0, max: 100, now: Math.round(progress * 100) }, style: [{ width: size, height: size }, style], children: [Array.from({ length: SEGMENTS }, (_, i) => ((0, jsx_runtime_1.jsx)(react_native_1.View, { style: {
                    position: 'absolute',
                    left: size / 2 - strokeWidth / 2,
                    top: size / 2 - segLength / 2,
                    width: strokeWidth,
                    height: segLength,
                    borderRadius: strokeWidth / 2,
                    backgroundColor: i < activeCount ? (color ?? colors.primary) : colors.surfaceContainerHighest,
                    transform: [
                        { rotate: `${(i / SEGMENTS) * 360}deg` },
                        { translateY: -radius },
                    ],
                } }, i))), (0, jsx_runtime_1.jsx)(react_native_1.View, { style: styles.center, children: children ?? ((0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [typography.titleMedium, { color: colors.onSurface, fontFamily }], children: `${Math.round(display * 100)}٪` })) })] }));
}
const styles = react_native_1.StyleSheet.create({
    track: { overflow: 'hidden', width: '100%' },
    center: {
        position: 'absolute',
        top: 0,
        left: 0,
        right: 0,
        bottom: 0,
        alignItems: 'center',
        justifyContent: 'center',
    },
});
