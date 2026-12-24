"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.SectionHeader = SectionHeader;
const jsx_runtime_1 = require("react/jsx-runtime");
const react_native_1 = require("react-native");
const context_1 = require("../theme/context");
const SeedDot_1 = require("./SeedDot");
/** Section title with the golden seed marker and an optional action. */
function SectionHeader({ title, subtitle, actionLabel, onAction, style, testID, }) {
    const { colors, typography, fontFamily } = (0, context_1.useSukoonTheme)();
    return ((0, jsx_runtime_1.jsxs)(react_native_1.View, { testID: testID, style: [styles.root, style], children: [(0, jsx_runtime_1.jsxs)(react_native_1.View, { style: styles.textWrap, children: [(0, jsx_runtime_1.jsxs)(react_native_1.View, { style: styles.titleRow, children: [(0, jsx_runtime_1.jsx)(SeedDot_1.SeedDot, { size: 8 }), (0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [typography.titleLarge, { color: colors.onSurface, fontFamily }], children: title })] }), subtitle ? ((0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [
                            typography.bodyMedium,
                            { color: colors.onSurfaceVariant, fontFamily, marginStart: 18 },
                        ], children: subtitle })) : null] }), actionLabel ? ((0, jsx_runtime_1.jsx)(react_native_1.Pressable, { accessibilityRole: "button", accessibilityLabel: actionLabel, onPress: onAction, hitSlop: 8, children: (0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [typography.labelLarge, { color: colors.primary, fontFamily }], children: actionLabel }) })) : null] }));
}
const styles = react_native_1.StyleSheet.create({
    root: { flexDirection: 'row', alignItems: 'center', gap: 12 },
    textWrap: { flex: 1, gap: 3 },
    titleRow: { flexDirection: 'row', alignItems: 'center', gap: 10 },
});
