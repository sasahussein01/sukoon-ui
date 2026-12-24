"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.SettingsRow = SettingsRow;
const jsx_runtime_1 = require("react/jsx-runtime");
const react_native_1 = require("react-native");
const context_1 = require("../theme/context");
const petal_1 = require("../theme/petal");
/** Settings list row: tonal petal icon tile, title/subtitle, trailing slot. */
function SettingsRow({ title, subtitle, icon, trailing, onPress, destructive = false, disabled = false, style, testID, }) {
    const { colors, typography, fontFamily, isRTL } = (0, context_1.useSukoonTheme)();
    const content = ((0, jsx_runtime_1.jsxs)(jsx_runtime_1.Fragment, { children: [icon ? ((0, jsx_runtime_1.jsx)(react_native_1.View, { style: [
                    styles.iconTile,
                    (0, petal_1.petalRadiusCustom)(16, 7, isRTL),
                    {
                        backgroundColor: destructive
                            ? colors.errorContainer
                            : colors.primaryContainer,
                    },
                ], children: icon })) : null, (0, jsx_runtime_1.jsxs)(react_native_1.View, { style: styles.textWrap, children: [(0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [
                            typography.bodyLarge,
                            {
                                color: destructive ? colors.error : colors.onSurface,
                                fontFamily,
                                fontWeight: '500',
                            },
                        ], children: title }), subtitle ? ((0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [typography.bodySmall, { color: colors.onSurfaceVariant, fontFamily }], children: subtitle })) : null] }), trailing ??
                (onPress ? ((0, jsx_runtime_1.jsx)(react_native_1.Text, { style: { color: colors.outline, fontSize: 20 }, children: isRTL ? '‹' : '›' })) : null)] }));
    if (onPress) {
        return ((0, jsx_runtime_1.jsx)(react_native_1.Pressable, { testID: testID, accessibilityRole: "button", accessibilityLabel: title, accessibilityState: { disabled }, disabled: disabled, onPress: onPress, style: ({ pressed }) => [
                styles.row,
                {
                    backgroundColor: pressed ? colors.surfaceContainerLow : 'transparent',
                    opacity: disabled ? 0.5 : 1,
                },
                style,
            ], children: content }));
    }
    return ((0, jsx_runtime_1.jsx)(react_native_1.View, { testID: testID, style: [styles.row, { opacity: disabled ? 0.5 : 1 }, style], children: content }));
}
const styles = react_native_1.StyleSheet.create({
    row: {
        flexDirection: 'row',
        alignItems: 'center',
        gap: 14,
        minHeight: 64,
        paddingHorizontal: 14,
        paddingVertical: 10,
        borderRadius: 20,
    },
    iconTile: {
        width: 44,
        height: 44,
        alignItems: 'center',
        justifyContent: 'center',
    },
    textWrap: { flex: 1, gap: 2 },
});
