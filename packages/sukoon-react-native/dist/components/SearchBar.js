"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.SearchBar = SearchBar;
const jsx_runtime_1 = require("react/jsx-runtime");
const react_native_1 = require("react-native");
const context_1 = require("../theme/context");
const petal_1 = require("../theme/petal");
const tokens_1 = require("../theme/tokens");
/** Floating pill search bar with a petal seed corner and clear action. */
function SearchBar({ value, onChangeText, placeholder = 'ابحث…', icon, onSubmitEditing, autoFocus, style, testID, }) {
    const { colors, typography, fontFamily, isRTL } = (0, context_1.useSukoonTheme)();
    return ((0, jsx_runtime_1.jsxs)(react_native_1.View, { style: [
            styles.bar,
            (0, petal_1.petalRadiusCustom)(999, 16, isRTL),
            (0, tokens_1.sukoonShadow)('card', colors.shadow),
            { backgroundColor: colors.surfaceContainerLowest },
            style,
        ], children: [icon ?? ((0, jsx_runtime_1.jsx)(react_native_1.Text, { style: { fontSize: 20, color: colors.onSurfaceVariant }, children: '⌕' })), (0, jsx_runtime_1.jsx)(react_native_1.TextInput, { testID: testID, accessibilityLabel: placeholder, value: value, onChangeText: onChangeText, placeholder: placeholder, placeholderTextColor: colors.onSurfaceVariant, returnKeyType: "search", onSubmitEditing: onSubmitEditing, autoFocus: autoFocus, style: [
                    typography.bodyLarge,
                    {
                        flex: 1,
                        color: colors.onSurface,
                        fontFamily,
                        textAlign: isRTL ? 'right' : 'left',
                        paddingVertical: 10,
                    },
                ] }), value.length > 0 ? ((0, jsx_runtime_1.jsx)(react_native_1.Pressable, { accessibilityRole: "button", accessibilityLabel: "\u0645\u0633\u062D \u0627\u0644\u0628\u062D\u062B", hitSlop: 10, onPress: () => onChangeText(''), style: [styles.clear, { backgroundColor: colors.surfaceContainer }], children: (0, jsx_runtime_1.jsx)(react_native_1.Text, { style: { color: colors.onSurfaceVariant, fontSize: 14, lineHeight: 16 }, children: '✕' }) })) : null] }));
}
const styles = react_native_1.StyleSheet.create({
    bar: {
        flexDirection: 'row',
        alignItems: 'center',
        gap: 10,
        minHeight: 54,
        paddingHorizontal: 18,
    },
    clear: {
        width: 26,
        height: 26,
        borderRadius: 13,
        alignItems: 'center',
        justifyContent: 'center',
    },
});
