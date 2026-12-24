"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.Chip = Chip;
const jsx_runtime_1 = require("react/jsx-runtime");
const react_native_1 = require("react-native");
const context_1 = require("../theme/context");
const petal_1 = require("../theme/petal");
const SeedDot_1 = require("./SeedDot");
/** Filter/assist chip; selection blooms into the primary container + seed. */
function Chip({ label, selected = false, onPress, icon, disabled, style, testID }) {
    const { colors, typography, fontFamily, isRTL } = (0, context_1.useSukoonTheme)();
    return ((0, jsx_runtime_1.jsxs)(react_native_1.Pressable, { testID: testID, accessibilityRole: "button", accessibilityLabel: label, accessibilityState: { selected, disabled: !!disabled }, disabled: disabled, onPress: onPress, style: ({ pressed }) => [
            styles.chip,
            (0, petal_1.petalRadiusCustom)(999, 12, isRTL),
            {
                backgroundColor: selected ? colors.primaryContainer : colors.surfaceContainerLow,
                borderColor: selected ? 'transparent' : colors.outlineVariant,
                opacity: disabled ? 0.45 : pressed ? 0.85 : 1,
            },
            style,
        ], children: [selected ? (0, jsx_runtime_1.jsx)(SeedDot_1.SeedDot, { size: 7 }) : icon, (0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [
                    typography.labelLarge,
                    {
                        color: selected ? colors.onPrimaryContainer : colors.onSurfaceVariant,
                        fontFamily,
                    },
                ], children: label })] }));
}
const styles = react_native_1.StyleSheet.create({
    chip: {
        flexDirection: 'row',
        alignItems: 'center',
        alignSelf: 'flex-start',
        gap: 7,
        minHeight: 38,
        paddingHorizontal: 16,
        paddingVertical: 8,
        borderWidth: 1,
    },
});
