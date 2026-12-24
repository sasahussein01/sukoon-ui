"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.OtpInput = OtpInput;
const jsx_runtime_1 = require("react/jsx-runtime");
const react_1 = require("react");
const react_native_1 = require("react-native");
const context_1 = require("../theme/context");
const petal_1 = require("../theme/petal");
const SeedDot_1 = require("./SeedDot");
/** Convert Arabic-Indic digits (٠١٢٣…) to ASCII so pasted codes just work. */
function normalizeDigits(text) {
    return text
        .replace(/[٠-٩]/g, (d) => String('٠١٢٣٤٥٦٧٨٩'.indexOf(d)))
        .replace(/[^0-9]/g, '');
}
/** One-time-code input: petal cells, seed dot marks the active cell. */
function OtpInput({ value, onChange, length = 6, onComplete, error = false, autoFocus, style, testID, }) {
    const { colors, typography, fontFamily, isRTL } = (0, context_1.useSukoonTheme)();
    const inputRef = (0, react_1.useRef)(null);
    const activeIndex = Math.min(value.length, length - 1);
    const handleChange = (text) => {
        const code = normalizeDigits(text).slice(0, length);
        onChange(code);
        if (code.length === length)
            onComplete?.(code);
    };
    return ((0, jsx_runtime_1.jsxs)(react_native_1.Pressable, { testID: testID, accessibilityLabel: "\u0631\u0645\u0632 \u0627\u0644\u062A\u062D\u0642\u0642", onPress: () => inputRef.current?.focus(), style: [styles.row, style], children: [Array.from({ length }, (_, i) => {
                const digit = value[i];
                const active = i === activeIndex && value.length < length;
                return ((0, jsx_runtime_1.jsx)(react_native_1.View, { style: [
                        styles.cell,
                        (0, petal_1.petalRadius)('small', isRTL),
                        {
                            backgroundColor: colors.surfaceContainerLow,
                            borderColor: error
                                ? colors.error
                                : active
                                    ? colors.primary
                                    : colors.outlineVariant,
                            borderWidth: active || error ? 1.8 : 1,
                        },
                    ], children: digit ? ((0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [
                            typography.headlineMedium,
                            { color: colors.onSurface, fontFamily },
                        ], children: digit })) : active ? ((0, jsx_runtime_1.jsx)(SeedDot_1.SeedDot, { size: 8, pulse: true })) : ((0, jsx_runtime_1.jsx)(react_native_1.View, { style: {
                            width: 8,
                            height: 8,
                            borderRadius: 4,
                            backgroundColor: colors.outlineVariant,
                        } })) }, i));
            }), (0, jsx_runtime_1.jsx)(react_native_1.TextInput, { ref: inputRef, value: value, onChangeText: handleChange, keyboardType: "number-pad", textContentType: "oneTimeCode", autoComplete: "sms-otp", autoFocus: autoFocus, caretHidden: true, style: styles.hidden, accessibilityLabel: "\u0631\u0645\u0632 \u0627\u0644\u062A\u062D\u0642\u0642" })] }));
}
const styles = react_native_1.StyleSheet.create({
    row: { flexDirection: 'row', gap: 10, justifyContent: 'center' },
    cell: {
        width: 52,
        height: 62,
        alignItems: 'center',
        justifyContent: 'center',
    },
    hidden: { position: 'absolute', width: 1, height: 1, opacity: 0 },
});
