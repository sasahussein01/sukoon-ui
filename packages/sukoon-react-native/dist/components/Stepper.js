"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.Stepper = Stepper;
const jsx_runtime_1 = require("react/jsx-runtime");
const react_native_1 = require("react-native");
const context_1 = require("../theme/context");
const SeedDot_1 = require("./SeedDot");
/** Quantity stepper in a floating pill; seed dot marks the value. */
function Stepper({ value, onChange, minimumValue = 0, maximumValue = Number.MAX_SAFE_INTEGER, step = 1, formatValue, disabled = false, style, accessibilityLabel, testID, }) {
    const { colors, typography, fontFamily } = (0, context_1.useSukoonTheme)();
    const canDecrement = !disabled && value > minimumValue;
    const canIncrement = !disabled && value < maximumValue;
    const button = (glyph, enabled, onPress, label) => ((0, jsx_runtime_1.jsx)(react_native_1.Pressable, { accessibilityRole: "button", accessibilityLabel: label, accessibilityState: { disabled: !enabled }, disabled: !enabled, onPress: onPress, style: ({ pressed }) => [
            styles.button,
            {
                backgroundColor: enabled ? colors.primaryContainer : colors.surfaceContainer,
                opacity: enabled ? (pressed ? 0.8 : 1) : 0.45,
                transform: [{ scale: pressed && enabled ? 0.92 : 1 }],
            },
        ], children: (0, jsx_runtime_1.jsx)(react_native_1.Text, { style: {
                color: colors.onPrimaryContainer,
                fontFamily,
                fontSize: 20,
                fontWeight: '600',
                lineHeight: 24,
            }, children: glyph }) }));
    return ((0, jsx_runtime_1.jsxs)(react_native_1.View, { testID: testID, accessibilityLabel: accessibilityLabel, style: [
            styles.root,
            { backgroundColor: colors.surfaceContainerLow, opacity: disabled ? 0.55 : 1 },
            style,
        ], children: [button('−', canDecrement, () => onChange(Math.max(minimumValue, value - step)), 'إنقاص'), (0, jsx_runtime_1.jsxs)(react_native_1.View, { style: styles.valueWrap, children: [(0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [typography.titleMedium, { color: colors.onSurface, fontFamily }], accessibilityLiveRegion: "polite", children: formatValue ? formatValue(value) : String(value) }), (0, jsx_runtime_1.jsx)(SeedDot_1.SeedDot, { size: 5 })] }), button('+', canIncrement, () => onChange(Math.min(maximumValue, value + step)), 'زيادة')] }));
}
const styles = react_native_1.StyleSheet.create({
    root: {
        flexDirection: 'row',
        alignItems: 'center',
        alignSelf: 'flex-start',
        gap: 6,
        borderRadius: 999,
        padding: 5,
    },
    button: {
        width: 40,
        height: 40,
        borderRadius: 999,
        alignItems: 'center',
        justifyContent: 'center',
    },
    valueWrap: { minWidth: 52, alignItems: 'center', gap: 2 },
});
