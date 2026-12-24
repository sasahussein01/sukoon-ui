"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.SeedLoader = SeedLoader;
const jsx_runtime_1 = require("react/jsx-runtime");
const react_1 = require("react");
const react_native_1 = require("react-native");
const context_1 = require("../theme/context");
const SeedDot_1 = require("./SeedDot");
const PETALS = 6;
/**
 * Seed Bloom loader: a breathing golden seed with petals orbiting it —
 * Sukoon's calm alternative to a spinner.
 */
function SeedLoader({ size = 56, label, style, testID }) {
    const { colors, typography, fontFamily } = (0, context_1.useSukoonTheme)();
    const rotate = (0, react_1.useRef)(new react_native_1.Animated.Value(0)).current;
    (0, react_1.useEffect)(() => {
        const loop = react_native_1.Animated.loop(react_native_1.Animated.timing(rotate, {
            toValue: 1,
            duration: 2400,
            easing: react_native_1.Easing.linear,
            useNativeDriver: true,
        }));
        loop.start();
        return () => loop.stop();
    }, [rotate]);
    const orbit = size / 2 - 7;
    return ((0, jsx_runtime_1.jsxs)(react_native_1.View, { testID: testID, accessibilityRole: "progressbar", accessibilityLabel: label ?? 'جارٍ التحميل', style: [styles.root, style], children: [(0, jsx_runtime_1.jsxs)(react_native_1.View, { style: { width: size, height: size }, children: [(0, jsx_runtime_1.jsx)(react_native_1.Animated.View, { style: {
                            width: size,
                            height: size,
                            transform: [
                                {
                                    rotate: rotate.interpolate({
                                        inputRange: [0, 1],
                                        outputRange: ['0deg', '360deg'],
                                    }),
                                },
                            ],
                        }, children: Array.from({ length: PETALS }, (_, i) => {
                            const angle = (i / PETALS) * Math.PI * 2;
                            const dotSize = 7 - (i % 3);
                            return ((0, jsx_runtime_1.jsx)(react_native_1.View, { style: {
                                    position: 'absolute',
                                    left: size / 2 + Math.cos(angle) * orbit - dotSize / 2,
                                    top: size / 2 + Math.sin(angle) * orbit - dotSize / 2,
                                    width: dotSize,
                                    height: dotSize,
                                    borderRadius: dotSize / 2,
                                    backgroundColor: i % 2 === 0 ? colors.primary : colors.seedDot,
                                    opacity: 0.45 + (i / PETALS) * 0.55,
                                } }, i));
                        }) }), (0, jsx_runtime_1.jsx)(react_native_1.View, { style: styles.center, children: (0, jsx_runtime_1.jsx)(SeedDot_1.SeedDot, { size: size * 0.2, pulse: true }) })] }), label ? ((0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [typography.bodyMedium, { color: colors.onSurfaceVariant, fontFamily }], children: label })) : null] }));
}
const styles = react_native_1.StyleSheet.create({
    root: { alignItems: 'center', gap: 12 },
    center: {
        position: 'absolute',
        top: 0,
        left: 0,
        right: 0,
        bottom: 0,
        alignItems: 'center',
        justifyContent: 'center',
    },
});
