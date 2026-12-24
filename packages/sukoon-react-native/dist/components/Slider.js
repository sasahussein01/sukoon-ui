"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.Slider = Slider;
const jsx_runtime_1 = require("react/jsx-runtime");
const react_1 = require("react");
const react_native_1 = require("react-native");
const context_1 = require("../theme/context");
const tokens_1 = require("../theme/tokens");
const SeedDot_1 = require("./SeedDot");
const THUMB = 30;
/**
 * Sukoon slider — custom PanResponder implementation (no native deps).
 * Sculpted thumb with a golden seed heart; in RTL the value grows from the
 * right (start) side, matching Arabic reading direction.
 */
function Slider({ value, onValueChange, minimumValue = 0, maximumValue = 1, step, disabled = false, showValue = false, formatValue, style, accessibilityLabel, testID, }) {
    const { colors, typography, fontFamily, isRTL } = (0, context_1.useSukoonTheme)();
    const [width, setWidth] = (0, react_1.useState)(0);
    const [dragging, setDragging] = (0, react_1.useState)(false);
    const range = maximumValue - minimumValue || 1;
    const fraction = Math.max(0, Math.min(1, (value - minimumValue) / range));
    // Latest props for the gesture handler without recreating it.
    const latest = (0, react_1.useRef)({ minimumValue, maximumValue, step, disabled, isRTL, onValueChange });
    latest.current = { minimumValue, maximumValue, step, disabled, isRTL, onValueChange };
    const widthRef = (0, react_1.useRef)(0);
    const panResponder = (0, react_1.useMemo)(() => react_native_1.PanResponder.create({
        onStartShouldSetPanResponder: () => !latest.current.disabled,
        onMoveShouldSetPanResponder: () => !latest.current.disabled,
        onPanResponderGrant: (e) => {
            setDragging(true);
            updateFromX(e.nativeEvent.locationX);
        },
        onPanResponderMove: (e) => updateFromX(e.nativeEvent.locationX),
        onPanResponderRelease: () => setDragging(false),
        onPanResponderTerminate: () => setDragging(false),
    }), []);
    function updateFromX(x) {
        const w = widthRef.current;
        if (w <= 0)
            return;
        const { minimumValue: min, maximumValue: max, step: st, isRTL: rtl, onValueChange: cb } = latest.current;
        let f = Math.max(0, Math.min(1, x / w));
        if (rtl)
            f = 1 - f;
        let next = min + f * (max - min);
        if (st && st > 0)
            next = Math.round(next / st) * st;
        next = Math.max(min, Math.min(max, next));
        cb(next);
    }
    const onLayout = (e) => {
        const w = e.nativeEvent.layout.width;
        widthRef.current = w;
        setWidth(w);
    };
    const usable = Math.max(0, width - THUMB);
    const thumbStart = fraction * usable; // distance from the start edge
    const thumbLeft = isRTL ? usable - thumbStart : thumbStart;
    const fillWidth = fraction * width;
    const adjust = (dir) => {
        const delta = step && step > 0 ? step : range / 20;
        onValueChange(Math.max(minimumValue, Math.min(maximumValue, value + dir * delta)));
    };
    return ((0, jsx_runtime_1.jsxs)(react_native_1.View, { testID: testID, accessibilityRole: "adjustable", accessibilityLabel: accessibilityLabel, accessibilityValue: { min: minimumValue, max: maximumValue, now: value }, accessibilityState: { disabled }, accessibilityActions: [{ name: 'increment' }, { name: 'decrement' }], onAccessibilityAction: (e) => {
            if (e.nativeEvent.actionName === 'increment')
                adjust(1);
            if (e.nativeEvent.actionName === 'decrement')
                adjust(-1);
        }, style: [styles.root, { opacity: disabled ? 0.45 : 1 }, style], onLayout: onLayout, ...panResponder.panHandlers, children: [showValue ? ((0, jsx_runtime_1.jsx)(react_native_1.View, { style: [
                    styles.bubble,
                    {
                        left: Math.max(0, Math.min(width - 52, thumbLeft + THUMB / 2 - 26)),
                        backgroundColor: colors.inverseSurface,
                        opacity: dragging ? 1 : 0.92,
                    },
                ], children: (0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [typography.labelMedium, { color: colors.onInverseSurface, fontFamily }], children: formatValue ? formatValue(value) : String(Math.round(value * 100) / 100) }) })) : null, (0, jsx_runtime_1.jsx)(react_native_1.View, { style: [styles.track, { backgroundColor: colors.surfaceContainerHighest }], children: (0, jsx_runtime_1.jsx)(react_native_1.View, { style: [
                        styles.fill,
                        {
                            width: fillWidth,
                            backgroundColor: colors.primary,
                            ...(isRTL ? { right: 0 } : { left: 0 }),
                        },
                    ] }) }), (0, jsx_runtime_1.jsx)(react_native_1.View, { style: [
                    styles.thumb,
                    (0, tokens_1.sukoonShadow)('raised', colors.shadow),
                    {
                        left: thumbLeft,
                        backgroundColor: colors.surfaceContainerLowest,
                        borderColor: colors.primary,
                        transform: [{ scale: dragging ? 1.18 : 1 }],
                    },
                ], children: (0, jsx_runtime_1.jsx)(SeedDot_1.SeedDot, { size: 10 }) })] }));
}
const styles = react_native_1.StyleSheet.create({
    root: { height: 56, justifyContent: 'center' },
    track: { height: 10, borderRadius: 999, overflow: 'hidden' },
    fill: { position: 'absolute', top: 0, bottom: 0, borderRadius: 999 },
    thumb: {
        position: 'absolute',
        width: THUMB,
        height: THUMB,
        borderRadius: THUMB / 2,
        borderWidth: 2.5,
        alignItems: 'center',
        justifyContent: 'center',
    },
    bubble: {
        position: 'absolute',
        top: -6,
        width: 52,
        paddingVertical: 4,
        borderRadius: 999,
        alignItems: 'center',
    },
});
