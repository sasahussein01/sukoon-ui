"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.Sheet = Sheet;
const jsx_runtime_1 = require("react/jsx-runtime");
const react_1 = require("react");
const react_native_1 = require("react-native");
const context_1 = require("../theme/context");
const tokens_1 = require("../theme/tokens");
const SeedDot_1 = require("./SeedDot");
/**
 * Bottom sheet: petal top corners, drag handle with seed dot, drag-down to
 * dismiss, Seed Bloom entrance. Built on Modal + Animated (no native deps).
 */
function Sheet({ visible, onClose, title, children, maxHeightRatio = 0.85, testID, }) {
    const { colors, typography, fontFamily } = (0, context_1.useSukoonTheme)();
    const { height } = (0, react_native_1.useWindowDimensions)();
    const translateY = (0, react_1.useRef)(new react_native_1.Animated.Value(height)).current;
    const onCloseRef = (0, react_1.useRef)(onClose);
    onCloseRef.current = onClose;
    (0, react_1.useEffect)(() => {
        if (visible) {
            translateY.setValue(height * 0.6);
            react_native_1.Animated.timing(translateY, {
                toValue: 0,
                duration: tokens_1.sukoonMotion.duration.settle,
                easing: tokens_1.sukoonMotion.easing.bloom,
                useNativeDriver: true,
            }).start();
        }
    }, [height, translateY, visible]);
    const panResponder = (0, react_1.useMemo)(() => react_native_1.PanResponder.create({
        onMoveShouldSetPanResponder: (_, g) => Math.abs(g.dy) > 6,
        onPanResponderMove: (_, g) => {
            if (g.dy > 0)
                translateY.setValue(g.dy);
        },
        onPanResponderRelease: (_, g) => {
            if (g.dy > 110 || g.vy > 0.6) {
                react_native_1.Animated.timing(translateY, {
                    toValue: height,
                    duration: 220,
                    easing: tokens_1.sukoonMotion.easing.travel,
                    useNativeDriver: true,
                }).start(() => onCloseRef.current());
            }
            else {
                react_native_1.Animated.timing(translateY, {
                    toValue: 0,
                    duration: tokens_1.sukoonMotion.duration.bloom,
                    easing: tokens_1.sukoonMotion.easing.bloom,
                    useNativeDriver: true,
                }).start();
            }
        },
    }), [height, translateY]);
    return ((0, jsx_runtime_1.jsx)(react_native_1.Modal, { visible: visible, transparent: true, animationType: "fade", onRequestClose: onClose, statusBarTranslucent: true, children: (0, jsx_runtime_1.jsxs)(react_native_1.View, { style: styles.root, children: [(0, jsx_runtime_1.jsx)(react_native_1.Pressable, { style: [react_native_1.StyleSheet.absoluteFill, { backgroundColor: `${colors.scrim}99` }], onPress: onClose, accessibilityLabel: "\u0625\u063A\u0644\u0627\u0642" }), (0, jsx_runtime_1.jsxs)(react_native_1.Animated.View, { testID: testID, style: [
                        styles.sheet,
                        (0, tokens_1.sukoonShadow)('overlay', colors.shadow),
                        {
                            backgroundColor: colors.surfaceContainerLowest,
                            maxHeight: height * maxHeightRatio,
                            transform: [{ translateY }],
                        },
                    ], children: [(0, jsx_runtime_1.jsxs)(react_native_1.View, { ...panResponder.panHandlers, style: styles.handleZone, children: [(0, jsx_runtime_1.jsx)(react_native_1.View, { style: [styles.handle, { backgroundColor: colors.outlineVariant }] }), title ? ((0, jsx_runtime_1.jsxs)(react_native_1.View, { style: styles.titleRow, children: [(0, jsx_runtime_1.jsx)(SeedDot_1.SeedDot, { size: 8 }), (0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [typography.titleLarge, { color: colors.onSurface, fontFamily }], children: title })] })) : null] }), (0, jsx_runtime_1.jsx)(react_native_1.View, { style: styles.body, children: children })] })] }) }));
}
const styles = react_native_1.StyleSheet.create({
    root: { flex: 1, justifyContent: 'flex-end' },
    sheet: {
        borderTopLeftRadius: 36,
        borderTopRightRadius: 36,
        paddingHorizontal: 22,
        paddingBottom: 30,
    },
    handleZone: { paddingTop: 12, paddingBottom: 8, alignItems: 'center' },
    handle: { width: 44, height: 5, borderRadius: 999 },
    titleRow: {
        flexDirection: 'row',
        alignItems: 'center',
        alignSelf: 'stretch',
        gap: 9,
        marginTop: 14,
    },
    body: { paddingTop: 8 },
});
