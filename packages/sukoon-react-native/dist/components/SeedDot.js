"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.SeedDot = SeedDot;
const jsx_runtime_1 = require("react/jsx-runtime");
const react_1 = require("react");
const react_native_1 = require("react-native");
const context_1 = require("../theme/context");
const tokens_1 = require("../theme/tokens");
/** The golden seed dot — Sukoon's signature mark. */
function SeedDot({ size = 8, color, pulse = false, style }) {
    const { colors } = (0, context_1.useSukoonTheme)();
    const scale = (0, react_1.useRef)(new react_native_1.Animated.Value(1)).current;
    (0, react_1.useEffect)(() => {
        if (!pulse)
            return;
        const loop = react_native_1.Animated.loop(react_native_1.Animated.sequence([
            react_native_1.Animated.timing(scale, {
                toValue: 1.45,
                duration: 900,
                easing: tokens_1.sukoonMotion.easing.inOut,
                useNativeDriver: true,
            }),
            react_native_1.Animated.timing(scale, {
                toValue: 1,
                duration: 900,
                easing: tokens_1.sukoonMotion.easing.inOut,
                useNativeDriver: true,
            }),
        ]));
        loop.start();
        return () => loop.stop();
    }, [pulse, scale]);
    const dot = {
        width: size,
        height: size,
        borderRadius: size / 2,
        backgroundColor: color ?? colors.seedDot,
    };
    if (!pulse)
        return (0, jsx_runtime_1.jsx)(react_native_1.View, { style: [dot, style] });
    return (0, jsx_runtime_1.jsx)(react_native_1.Animated.View, { style: [dot, { transform: [{ scale }] }, style] });
}
