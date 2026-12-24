"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.Toggle = Toggle;
const jsx_runtime_1 = require("react/jsx-runtime");
const react_1 = require("react");
const react_native_1 = require("react-native");
const context_1 = require("../theme/context");
const tokens_1 = require("../theme/tokens");
const SeedDot_1 = require("./SeedDot");
const TRACK_W = 58;
const TRACK_H = 34;
const THUMB = 26;
const TRAVEL = TRACK_W - THUMB - 8;
/** Sukoon toggle: sculpted thumb carrying the golden seed when on. */
function Toggle({ value, onValueChange, label, disabled = false, style, accessibilityLabel, testID, }) {
    const { colors, typography, fontFamily, isRTL } = (0, context_1.useSukoonTheme)();
    const anim = (0, react_1.useRef)(new react_native_1.Animated.Value(value ? 1 : 0)).current;
    (0, react_1.useEffect)(() => {
        react_native_1.Animated.timing(anim, {
            toValue: value ? 1 : 0,
            duration: tokens_1.sukoonMotion.duration.bloom,
            easing: tokens_1.sukoonMotion.easing.bloom,
            useNativeDriver: false,
        }).start();
    }, [anim, value]);
    // Thumb rests at the start side when off, travels to the end side when on.
    const startX = isRTL ? TRAVEL + 4 : 4;
    const endX = isRTL ? 4 : TRAVEL + 4;
    const translateX = anim.interpolate({
        inputRange: [0, 1],
        outputRange: [startX, endX],
    });
    const trackColor = anim.interpolate({
        inputRange: [0, 1],
        outputRange: [colors.surfaceContainerHighest, colors.primary],
    });
    return ((0, jsx_runtime_1.jsxs)(react_native_1.Pressable, { testID: testID, accessibilityRole: "switch", accessibilityLabel: accessibilityLabel ?? label, accessibilityState: { checked: value, disabled }, disabled: disabled, onPress: () => onValueChange(!value), style: [styles.row, { opacity: disabled ? 0.45 : 1 }, style], children: [label ? ((0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [typography.bodyLarge, { color: colors.onSurface, fontFamily, flex: 1 }], children: label })) : null, (0, jsx_runtime_1.jsx)(react_native_1.Animated.View, { style: [
                    styles.track,
                    {
                        backgroundColor: trackColor,
                        borderColor: value ? 'transparent' : colors.outlineVariant,
                    },
                ], children: (0, jsx_runtime_1.jsx)(react_native_1.Animated.View, { style: [
                        styles.thumb,
                        (0, tokens_1.sukoonShadow)('card', colors.shadow),
                        {
                            transform: [
                                { translateX },
                                {
                                    scale: anim.interpolate({
                                        inputRange: [0, 0.5, 1],
                                        outputRange: [1, 1.12, 1],
                                    }),
                                },
                            ],
                            backgroundColor: value ? colors.onPrimary : colors.surfaceContainerLowest,
                        },
                    ], children: value ? (0, jsx_runtime_1.jsx)(SeedDot_1.SeedDot, { size: 8 }) : null }) }), !label ? (0, jsx_runtime_1.jsx)(react_native_1.View, {}) : null] }));
}
const styles = react_native_1.StyleSheet.create({
    row: { flexDirection: 'row', alignItems: 'center', gap: 14, minHeight: 48 },
    track: {
        width: TRACK_W,
        height: TRACK_H,
        borderRadius: 999,
        borderWidth: 1,
        justifyContent: 'center',
    },
    thumb: {
        position: 'absolute',
        width: THUMB,
        height: THUMB,
        borderRadius: THUMB / 2,
        alignItems: 'center',
        justifyContent: 'center',
    },
});
