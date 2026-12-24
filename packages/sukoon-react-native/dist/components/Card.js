"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.Card = Card;
const jsx_runtime_1 = require("react/jsx-runtime");
const react_native_1 = require("react-native");
const context_1 = require("../theme/context");
const petal_1 = require("../theme/petal");
const tokens_1 = require("../theme/tokens");
const SeedDot_1 = require("./SeedDot");
/** Petal-cornered Sukoon card with whisper-soft elevation. */
function Card({ children, variant = 'elevated', petal = 'medium', padding = 20, onPress, seedCorner = false, style, accessibilityLabel, testID, }) {
    const { colors, isRTL } = (0, context_1.useSukoonTheme)();
    const bg = variant === 'filled'
        ? colors.surfaceContainer
        : variant === 'tonal'
            ? colors.primaryContainer
            : colors.surfaceContainerLowest;
    const content = ((0, jsx_runtime_1.jsxs)(jsx_runtime_1.Fragment, { children: [children, seedCorner ? ((0, jsx_runtime_1.jsx)(SeedDot_1.SeedDot, { size: 8, style: {
                    position: 'absolute',
                    bottom: 14,
                    ...(isRTL ? { right: 14 } : { left: 14 }),
                } })) : null] }));
    const cardStyle = {
        ...(0, petal_1.petalRadius)(petal, isRTL),
        backgroundColor: bg,
        padding,
        borderWidth: variant === 'outlined' ? 1 : 0,
        borderColor: colors.outlineVariant,
        ...(variant === 'elevated' ? (0, tokens_1.sukoonShadow)('card', colors.shadow) : null),
    };
    if (onPress) {
        return ((0, jsx_runtime_1.jsx)(react_native_1.Pressable, { testID: testID, accessibilityRole: "button", accessibilityLabel: accessibilityLabel, onPress: onPress, style: ({ pressed }) => [cardStyle, { opacity: pressed ? 0.88 : 1 }, style], children: content }));
    }
    return ((0, jsx_runtime_1.jsx)(react_native_1.View, { testID: testID, style: [cardStyle, styles.base, style], children: content }));
}
const styles = react_native_1.StyleSheet.create({ base: {} });
