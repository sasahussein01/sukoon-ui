"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.useToast = void 0;
exports.SukoonToastHost = SukoonToastHost;
exports.Toast = Toast;
const jsx_runtime_1 = require("react/jsx-runtime");
const react_1 = require("react");
const react_native_1 = require("react-native");
const context_1 = require("../theme/context");
const tokens_1 = require("../theme/tokens");
const SeedDot_1 = require("./SeedDot");
var context_2 = require("../theme/context");
Object.defineProperty(exports, "useToast", { enumerable: true, get: function () { return context_2.useToast; } });
function ToastPill({ options, leaving, onDismiss, }) {
    const { colors, typography, fontFamily } = (0, context_1.useSukoonTheme)();
    const enter = (0, react_1.useRef)(new react_native_1.Animated.Value(0)).current;
    (0, react_1.useEffect)(() => {
        react_native_1.Animated.timing(enter, {
            toValue: leaving ? 0 : 1,
            duration: leaving ? 200 : tokens_1.sukoonMotion.duration.bloom,
            easing: leaving ? tokens_1.sukoonMotion.easing.travel : tokens_1.sukoonMotion.easing.bloom,
            useNativeDriver: true,
        }).start();
    }, [enter, leaving]);
    (0, react_1.useEffect)(() => {
        const t = setTimeout(onDismiss, options.duration ?? 3200);
        return () => clearTimeout(t);
    }, [onDismiss, options.duration]);
    const dotColor = options.variant === 'success'
        ? colors.inversePrimary
        : options.variant === 'error'
            ? colors.error
            : colors.seedDot;
    return ((0, jsx_runtime_1.jsx)(react_native_1.Animated.View, { style: {
            opacity: enter,
            transform: [
                {
                    translateY: enter.interpolate({
                        inputRange: [0, 1],
                        outputRange: [32, 0],
                    }),
                },
                {
                    scale: enter.interpolate({ inputRange: [0, 1], outputRange: [0.92, 1] }),
                },
            ],
        }, pointerEvents: leaving ? 'none' : 'auto', children: (0, jsx_runtime_1.jsxs)(react_native_1.Pressable, { accessibilityRole: "alert", accessibilityLabel: options.message, onPress: onDismiss, style: [
                styles.pill,
                (0, tokens_1.sukoonShadow)('floating', colors.shadow),
                { backgroundColor: colors.inverseSurface },
            ], children: [options.icon ?? (0, jsx_runtime_1.jsx)(SeedDot_1.SeedDot, { size: 9, color: dotColor }), (0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [
                        typography.bodyMedium,
                        { color: colors.onInverseSurface, fontFamily, flexShrink: 1 },
                    ], children: options.message }), options.actionLabel ? ((0, jsx_runtime_1.jsx)(react_native_1.Pressable, { accessibilityRole: "button", onPress: () => {
                        options.onAction?.();
                        onDismiss();
                    }, hitSlop: 8, children: (0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [
                            typography.labelLarge,
                            { color: colors.inversePrimary, fontFamily },
                        ], children: options.actionLabel }) })) : null] }) }));
}
/** Rendered automatically by SukoonProvider; use `useToast().show(...)`. */
function SukoonToastHost() {
    const { toast, hideToast } = (0, context_1.useSukoonOverlay)();
    const [rendered, setRendered] = (0, react_1.useState)(null);
    const [leaving, setLeaving] = (0, react_1.useState)(false);
    (0, react_1.useEffect)(() => {
        if (toast) {
            setRendered(toast);
            setLeaving(false);
        }
        else if (rendered) {
            setLeaving(true);
            const t = setTimeout(() => {
                setRendered(null);
                setLeaving(false);
            }, 220);
            return () => clearTimeout(t);
        }
        return undefined;
        // eslint-disable-next-line react-hooks/exhaustive-deps
    }, [toast]);
    const dismiss = (0, react_1.useCallback)(() => hideToast(), [hideToast]);
    if (!rendered)
        return null;
    return ((0, jsx_runtime_1.jsx)(react_native_1.View, { style: styles.host, pointerEvents: "box-none", children: (0, jsx_runtime_1.jsx)(ToastPill, { options: rendered, leaving: leaving, onDismiss: dismiss }, rendered.id) }));
}
/** Declarative toast pill (for app-wide use prefer `useToast()`). */
function Toast({ visible, onDismiss, bottom = 28, ...options }) {
    if (!visible)
        return null;
    return ((0, jsx_runtime_1.jsx)(react_native_1.View, { style: [styles.host, { bottom }], pointerEvents: "box-none", children: (0, jsx_runtime_1.jsx)(ToastPill, { options: options, leaving: false, onDismiss: () => onDismiss?.() }) }));
}
const styles = react_native_1.StyleSheet.create({
    host: {
        position: 'absolute',
        bottom: 28,
        left: 16,
        right: 16,
        alignItems: 'center',
        zIndex: 1000,
        elevation: 10,
    },
    pill: {
        flexDirection: 'row',
        alignItems: 'center',
        gap: 10,
        borderRadius: 999,
        paddingHorizontal: 18,
        paddingVertical: 13,
        maxWidth: 480,
    },
});
