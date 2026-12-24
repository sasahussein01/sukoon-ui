"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.TextField = TextField;
const jsx_runtime_1 = require("react/jsx-runtime");
const react_1 = require("react");
const react_native_1 = require("react-native");
const context_1 = require("../theme/context");
const petal_1 = require("../theme/petal");
const SeedDot_1 = require("./SeedDot");
/** Sukoon text field: petal corners, focus ring in primary, seed dot marker. */
function TextField({ label, value, onChangeText, placeholder, helperText, errorText, icon, trailing, secureTextEntry, keyboardType, multiline, editable = true, autoCapitalize, onSubmitEditing, style, testID, }) {
    const { colors, typography, fontFamily, isRTL } = (0, context_1.useSukoonTheme)();
    const [focused, setFocused] = (0, react_1.useState)(false);
    const hasError = !!errorText;
    return ((0, jsx_runtime_1.jsxs)(react_native_1.View, { style: style, children: [label ? ((0, jsx_runtime_1.jsxs)(react_native_1.View, { style: styles.labelRow, children: [focused || hasError ? ((0, jsx_runtime_1.jsx)(SeedDot_1.SeedDot, { size: 6, color: hasError ? colors.error : colors.seedDot })) : null, (0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [
                            typography.labelLarge,
                            {
                                color: hasError ? colors.error : colors.onSurfaceVariant,
                                fontFamily,
                            },
                        ], children: label })] })) : null, (0, jsx_runtime_1.jsxs)(react_native_1.View, { style: [
                    styles.field,
                    (0, petal_1.petalRadius)('small', isRTL),
                    {
                        backgroundColor: colors.surfaceContainerLow,
                        borderColor: hasError
                            ? colors.error
                            : focused
                                ? colors.primary
                                : colors.outlineVariant,
                        borderWidth: focused || hasError ? 1.6 : 1,
                        opacity: editable ? 1 : 0.55,
                        alignItems: multiline ? 'flex-start' : 'center',
                    },
                ], children: [icon, (0, jsx_runtime_1.jsx)(react_native_1.TextInput, { testID: testID, accessibilityLabel: label ?? placeholder, value: value, onChangeText: onChangeText, placeholder: placeholder, placeholderTextColor: colors.onSurfaceVariant, secureTextEntry: secureTextEntry, keyboardType: keyboardType, multiline: multiline, editable: editable, autoCapitalize: autoCapitalize, onSubmitEditing: onSubmitEditing, onFocus: () => setFocused(true), onBlur: () => setFocused(false), style: [
                            typography.bodyLarge,
                            styles.input,
                            {
                                color: colors.onSurface,
                                fontFamily,
                                textAlign: isRTL ? 'right' : 'left',
                                minHeight: multiline ? 96 : undefined,
                                paddingTop: multiline ? 14 : 0,
                            },
                        ] }), trailing] }), errorText || helperText ? ((0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [
                    typography.bodySmall,
                    {
                        color: hasError ? colors.error : colors.onSurfaceVariant,
                        fontFamily,
                        marginTop: 6,
                        marginStart: 6,
                    },
                ], children: errorText ?? helperText })) : null] }));
}
const styles = react_native_1.StyleSheet.create({
    labelRow: { flexDirection: 'row', alignItems: 'center', gap: 6, marginBottom: 8, marginStart: 4 },
    field: {
        flexDirection: 'row',
        gap: 10,
        minHeight: 56,
        paddingHorizontal: 18,
        paddingVertical: 6,
    },
    input: { flex: 1, paddingVertical: 8 },
});
