"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.Button = Button;
const jsx_runtime_1 = require("react/jsx-runtime");
const react_1 = require("react");
const react_native_1 = require("react-native");
const context_1 = require("../theme/context");
const petal_1 = require("../theme/petal");
const tokens_1 = require("../theme/tokens");
const SeedDot_1 = require("./SeedDot");
const HEIGHT = { small: 40, medium: 52, large: 60 };
const PADDING = { small: 16, medium: 22, large: 28 };
/**
 * Sukoon button: petal corners, golden seed dot, soft-clay press scale
 * (anticipation contract → bloom settle, Seed Bloom motion).
 */
function Button({ label, onPress, variant = 'filled', size = 'medium', icon, trailingIcon, seedDot, loading = false, disabled = false, fullWidth = false, style, accessibilityLabel, testID, }) {
    const { colors, typography, fontFamily, isRTL } = (0, context_1.useSukoonTheme)();
    const scale = (0, react_1.useRef)(new react_native_1.Animated.Value(1)).current;
    const isDisabled = disabled || loading;
    const palette = {
        filled: { bg: colors.primary, fg: colors.onPrimary },
        tonal: { bg: colors.primaryContainer, fg: colors.onPrimaryContainer },
        outlined: { bg: 'transparent', fg: colors.primary, border: colors.outline },
        text: { bg: 'transparent', fg: colors.primary },
        gold: { bg: colors.tertiary, fg: colors.onTertiary },
    };
    const { bg, fg, border } = palette[variant];
    const showDot = seedDot ?? (variant === 'filled' || variant === 'gold');
    const press = (to, duration) => react_native_1.Animated.timing(scale, {
        toValue: to,
        duration,
        easing: to < 1 ? tokens_1.sukoonMotion.easing.press : tokens_1.sukoonMotion.easing.bloom,
        useNativeDriver: true,
    }).start();
    return ((0, jsx_runtime_1.jsx)(react_native_1.Animated.View, { style: [
            { transform: [{ scale }], alignSelf: fullWidth ? 'stretch' : 'flex-start' },
            style,
        ], children: (0, jsx_runtime_1.jsx)(react_native_1.Pressable, { testID: testID, accessibilityRole: "button", accessibilityLabel: accessibilityLabel ?? label, accessibilityState: { disabled: isDisabled, busy: loading }, disabled: isDisabled, onPress: onPress, onPressIn: () => press(0.965, tokens_1.sukoonMotion.duration.anticipation), onPressOut: () => press(1, tokens_1.sukoonMotion.duration.bloom), style: [
                styles.base,
                (0, petal_1.petalRadius)('small', isRTL),
                variant === 'filled' || variant === 'gold'
                    ? (0, tokens_1.sukoonShadow)('raised', colors.shadow)
                    : null,
                {
                    height: HEIGHT[size],
                    paddingHorizontal: PADDING[size],
                    backgroundColor: bg,
                    borderWidth: border ? 1.2 : 0,
                    borderColor: border,
                    opacity: isDisabled ? 0.45 : 1,
                },
            ], children: loading ? ((0, jsx_runtime_1.jsx)(react_native_1.ActivityIndicator, { color: fg, size: "small" })) : ((0, jsx_runtime_1.jsxs)(jsx_runtime_1.Fragment, { children: [showDot ? (0, jsx_runtime_1.jsx)(SeedDot_1.SeedDot, { size: 7, color: colors.seedDot }) : null, icon, (0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [
                            size === 'large' ? typography.titleMedium : typography.labelLarge,
                            { color: fg, fontFamily },
                        ], children: label }), trailingIcon] })) }) }));
}
const styles = react_native_1.StyleSheet.create({
    base: {
        flexDirection: 'row',
        alignItems: 'center',
        justifyContent: 'center',
        gap: 9,
    },
});
