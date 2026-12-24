"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.Rating = Rating;
const jsx_runtime_1 = require("react/jsx-runtime");
const react_native_1 = require("react-native");
const context_1 = require("../theme/context");
/** Golden-star rating. Tapping the current value again clears it. */
function Rating({ value, onChange, max = 5, size = 30, style, accessibilityLabel, testID, }) {
    const { colors } = (0, context_1.useSukoonTheme)();
    const stars = Array.from({ length: max }, (_, i) => i + 1);
    return ((0, jsx_runtime_1.jsx)(react_native_1.View, { testID: testID, accessibilityRole: onChange ? 'adjustable' : 'text', accessibilityLabel: accessibilityLabel ?? `التقييم ${value} من ${max}`, accessibilityValue: { min: 0, max, now: value }, style: [styles.row, style], children: stars.map((star) => {
            const filled = star <= Math.round(value);
            const glyph = ((0, jsx_runtime_1.jsx)(react_native_1.Text, { style: {
                    fontSize: size,
                    lineHeight: size + 6,
                    color: filled ? colors.seedDot : colors.outlineVariant,
                }, children: '★' }));
            if (!onChange)
                return (0, jsx_runtime_1.jsx)(react_native_1.View, { children: glyph }, star);
            return ((0, jsx_runtime_1.jsx)(react_native_1.Pressable, { accessibilityRole: "button", accessibilityLabel: `${star} نجوم`, hitSlop: 4, onPress: () => onChange(star === value ? 0 : star), style: ({ pressed }) => ({ transform: [{ scale: pressed ? 1.25 : 1 }] }), children: glyph }, star));
        }) }));
}
const styles = react_native_1.StyleSheet.create({
    row: { flexDirection: 'row', alignItems: 'center', gap: 4 },
});
