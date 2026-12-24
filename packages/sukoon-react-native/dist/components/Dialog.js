"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.Dialog = Dialog;
const jsx_runtime_1 = require("react/jsx-runtime");
const react_1 = require("react");
const react_native_1 = require("react-native");
const context_1 = require("../theme/context");
const petal_1 = require("../theme/petal");
const tokens_1 = require("../theme/tokens");
const Button_1 = require("./Button");
const SeedDot_1 = require("./SeedDot");
/** Petal dialog with Seed Bloom entrance (contract → bloom → settle). */
function Dialog({ visible, title, message, children, confirmLabel = 'تأكيد', cancelLabel, destructive = false, onConfirm, onCancel, dismissible = true, testID, }) {
    const { colors, typography, fontFamily, isRTL } = (0, context_1.useSukoonTheme)();
    const anim = (0, react_1.useRef)(new react_native_1.Animated.Value(0)).current;
    (0, react_1.useEffect)(() => {
        if (visible) {
            anim.setValue(0);
            react_native_1.Animated.timing(anim, {
                toValue: 1,
                duration: tokens_1.sukoonMotion.duration.settle,
                easing: tokens_1.sukoonMotion.easing.bloom,
                useNativeDriver: true,
            }).start();
        }
    }, [anim, visible]);
    return ((0, jsx_runtime_1.jsx)(react_native_1.Modal, { visible: visible, transparent: true, animationType: "fade", onRequestClose: onCancel, statusBarTranslucent: true, children: (0, jsx_runtime_1.jsx)(react_native_1.Pressable, { style: [styles.backdrop, { backgroundColor: `${colors.scrim}99` }], onPress: dismissible ? onCancel : undefined, accessibilityLabel: "\u0625\u063A\u0644\u0627\u0642", children: (0, jsx_runtime_1.jsx)(react_native_1.Animated.View, { testID: testID, style: [
                    styles.card,
                    (0, petal_1.petalRadius)('large', isRTL),
                    (0, tokens_1.sukoonShadow)('overlay', colors.shadow),
                    {
                        backgroundColor: colors.surfaceContainerLowest,
                        opacity: anim,
                        transform: [
                            {
                                scale: anim.interpolate({
                                    inputRange: [0, 1],
                                    outputRange: [0.88, 1],
                                }),
                            },
                            {
                                translateY: anim.interpolate({
                                    inputRange: [0, 1],
                                    outputRange: [18, 0],
                                }),
                            },
                        ],
                    },
                ], children: (0, jsx_runtime_1.jsxs)(react_native_1.Pressable, { onPress: () => undefined, children: [(0, jsx_runtime_1.jsxs)(react_native_1.View, { style: styles.titleRow, children: [(0, jsx_runtime_1.jsx)(SeedDot_1.SeedDot, { size: 9, color: destructive ? colors.error : colors.seedDot }), (0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [typography.titleLarge, { color: colors.onSurface, fontFamily, flex: 1 }], children: title })] }), message ? ((0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [
                                typography.bodyLarge,
                                { color: colors.onSurfaceVariant, fontFamily, marginTop: 10 },
                            ], children: message })) : null, children, (0, jsx_runtime_1.jsxs)(react_native_1.View, { style: styles.actions, children: [cancelLabel ? ((0, jsx_runtime_1.jsx)(Button_1.Button, { label: cancelLabel, variant: "text", onPress: onCancel })) : null, (0, jsx_runtime_1.jsx)(Button_1.Button, { label: confirmLabel, variant: destructive ? 'gold' : 'filled', onPress: onConfirm })] })] }) }) }) }));
}
const styles = react_native_1.StyleSheet.create({
    backdrop: {
        flex: 1,
        alignItems: 'center',
        justifyContent: 'center',
        padding: 24,
    },
    card: { width: '100%', maxWidth: 440, padding: 26 },
    titleRow: { flexDirection: 'row', alignItems: 'center', gap: 10 },
    actions: {
        flexDirection: 'row',
        justifyContent: 'flex-end',
        alignItems: 'center',
        gap: 10,
        marginTop: 24,
    },
});
