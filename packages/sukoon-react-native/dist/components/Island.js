"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.Island = exports.useIsland = void 0;
exports.SukoonIslandHost = SukoonIslandHost;
const jsx_runtime_1 = require("react/jsx-runtime");
const react_1 = require("react");
const react_native_1 = require("react-native");
const context_1 = require("../theme/context");
const tokens_1 = require("../theme/tokens");
const SeedDot_1 = require("./SeedDot");
var context_2 = require("../theme/context");
Object.defineProperty(exports, "useIsland", { enumerable: true, get: function () { return context_2.useIsland; } });
function IslandPill({ options, leaving, onDismiss, }) {
    const { colors, typography, fontFamily } = (0, context_1.useSukoonTheme)();
    const { width: windowWidth } = (0, react_native_1.useWindowDimensions)();
    const [expanded, setExpanded] = (0, react_1.useState)(!!options.expanded);
    const enter = (0, react_1.useRef)(new react_native_1.Animated.Value(0)).current;
    const expandAnim = (0, react_1.useRef)(new react_native_1.Animated.Value(options.expanded ? 1 : 0)).current;
    const hasDetail = !!(options.message || options.expandedContent);
    const expandedWidth = Math.min(windowWidth - 32, 430);
    const collapsedWidth = Math.min(expandedWidth, 200);
    const expandedHeight = 58 + (options.message ? 38 : 0) + (options.expandedContent ? 72 : 0);
    (0, react_1.useEffect)(() => {
        react_native_1.Animated.timing(enter, {
            toValue: leaving ? 0 : 1,
            duration: leaving ? 200 : tokens_1.sukoonMotion.duration.bloom,
            easing: leaving ? tokens_1.sukoonMotion.easing.travel : tokens_1.sukoonMotion.easing.bloom,
            useNativeDriver: false,
        }).start();
    }, [enter, leaving]);
    (0, react_1.useEffect)(() => {
        react_native_1.Animated.timing(expandAnim, {
            toValue: expanded ? 1 : 0,
            duration: tokens_1.sukoonMotion.duration.settle,
            easing: tokens_1.sukoonMotion.easing.bloom,
            useNativeDriver: false,
        }).start();
    }, [expandAnim, expanded]);
    (0, react_1.useEffect)(() => {
        const duration = options.duration ?? 3600;
        if (duration <= 0)
            return;
        const t = setTimeout(onDismiss, duration);
        return () => clearTimeout(t);
    }, [onDismiss, options.duration]);
    const width = expandAnim.interpolate({
        inputRange: [0, 1],
        outputRange: [collapsedWidth, expandedWidth],
    });
    const height = expandAnim.interpolate({
        inputRange: [0, 1],
        outputRange: [48, expandedHeight],
    });
    const borderRadius = expandAnim.interpolate({
        inputRange: [0, 1],
        outputRange: [999, 32],
    });
    return ((0, jsx_runtime_1.jsx)(react_native_1.Animated.View, { style: [
            styles.wrap,
            {
                opacity: enter,
                transform: [
                    {
                        translateY: enter.interpolate({
                            inputRange: [0, 1],
                            outputRange: [-24, 0],
                        }),
                    },
                    {
                        scale: enter.interpolate({
                            inputRange: [0, 1],
                            outputRange: [0.86, 1],
                        }),
                    },
                ],
            },
        ], pointerEvents: leaving ? 'none' : 'auto', children: (0, jsx_runtime_1.jsx)(react_native_1.Pressable, { accessibilityRole: "button", accessibilityLabel: options.title, onPress: () => {
                if (hasDetail && !expanded)
                    setExpanded(true);
                else if (options.onPress)
                    options.onPress();
                else if (hasDetail)
                    setExpanded(false);
            }, onLongPress: onDismiss, children: (0, jsx_runtime_1.jsxs)(react_native_1.Animated.View, { style: [
                    styles.pill,
                    (0, tokens_1.sukoonShadow)('floating', colors.shadow),
                    {
                        width,
                        height,
                        borderRadius,
                        backgroundColor: colors.inverseSurface,
                    },
                ], children: [(0, jsx_runtime_1.jsxs)(react_native_1.View, { style: styles.row, children: [options.icon ?? (0, jsx_runtime_1.jsx)(SeedDot_1.SeedDot, { size: 10, pulse: true }), (0, jsx_runtime_1.jsx)(react_native_1.Text, { numberOfLines: 1, style: [
                                    typography.titleSmall,
                                    { color: colors.onInverseSurface, fontFamily, flexShrink: 1 },
                                ], children: options.title }), (0, jsx_runtime_1.jsx)(react_native_1.View, { style: { flex: 1 } }), options.trailing] }), hasDetail ? ((0, jsx_runtime_1.jsxs)(react_native_1.Animated.View, { style: {
                            opacity: expandAnim,
                            marginTop: 6,
                            transform: [
                                {
                                    translateY: expandAnim.interpolate({
                                        inputRange: [0, 1],
                                        outputRange: [8, 0],
                                    }),
                                },
                            ],
                        }, children: [options.message ? ((0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [
                                    typography.bodyMedium,
                                    { color: colors.onInverseSurface, fontFamily, opacity: 0.85 },
                                ], children: options.message })) : null, options.expandedContent] })) : null] }) }) }));
}
/**
 * Overlay host rendered automatically by SukoonProvider — you normally don't
 * render this yourself; call `useIsland().show({...})` from anywhere.
 */
function SukoonIslandHost() {
    const { island, hideIsland } = (0, context_1.useSukoonOverlay)();
    const [rendered, setRendered] = (0, react_1.useState)(null);
    const [leaving, setLeaving] = (0, react_1.useState)(false);
    (0, react_1.useEffect)(() => {
        if (island) {
            setRendered(island);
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
    }, [island]);
    const dismiss = (0, react_1.useCallback)(() => hideIsland(), [hideIsland]);
    if (!rendered)
        return null;
    return ((0, jsx_runtime_1.jsx)(react_native_1.View, { style: styles.host, pointerEvents: "box-none", children: (0, jsx_runtime_1.jsx)(IslandPill, { options: rendered, leaving: leaving, onDismiss: dismiss }, rendered.id) }));
}
/**
 * Standalone Sukoon Island pill with an imperative ref API:
 *
 * ```tsx
 * const island = useRef<IslandHandle>(null);
 * <Island ref={island} />
 * island.current?.show({ title: 'تم الحفظ', message: '...' });
 * ```
 *
 * For app-wide use prefer `useIsland()` — SukoonProvider hosts the island.
 */
exports.Island = (0, react_1.forwardRef)(function Island({ visible, options, onDismiss, top = 12 }, ref) {
    const [local, setLocal] = (0, react_1.useState)(null);
    const [key, setKey] = (0, react_1.useState)(0);
    (0, react_1.useImperativeHandle)(ref, () => ({
        show: (opts) => {
            setLocal(opts);
            setKey((k) => k + 1);
        },
        hide: () => setLocal(null),
        expand: () => setLocal((o) => (o ? { ...o, expanded: true } : o)),
        collapse: () => setLocal((o) => (o ? { ...o, expanded: false } : o)),
    }));
    const active = visible === undefined ? local : visible ? (options ?? local) : null;
    if (!active)
        return null;
    return ((0, jsx_runtime_1.jsx)(react_native_1.View, { style: [styles.host, { top }], pointerEvents: "box-none", children: (0, jsx_runtime_1.jsx)(IslandPill, { options: active, leaving: false, onDismiss: () => {
                setLocal(null);
                onDismiss?.();
            } }, key) }));
});
const styles = react_native_1.StyleSheet.create({
    host: {
        position: 'absolute',
        top: 12,
        left: 0,
        right: 0,
        alignItems: 'center',
        zIndex: 1000,
        elevation: 10,
    },
    wrap: { alignItems: 'center' },
    pill: {
        paddingHorizontal: 18,
        paddingVertical: 13,
        overflow: 'hidden',
        justifyContent: 'flex-start',
    },
    row: { flexDirection: 'row', alignItems: 'center', gap: 10 },
});
