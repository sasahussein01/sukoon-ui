"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.BottomNav = BottomNav;
const jsx_runtime_1 = require("react/jsx-runtime");
const react_1 = require("react");
const react_native_1 = require("react-native");
const context_1 = require("../theme/context");
const tokens_1 = require("../theme/tokens");
const Avatar_1 = require("./Avatar");
const SeedDot_1 = require("./SeedDot");
/**
 * Floating pill bottom navigation. The active tab blooms into a tonal pill
 * with the golden seed dot; the indicator travels with Seed Bloom motion.
 */
function BottomNav({ items, activeKey, onChange, floating = true, style, testID, }) {
    const { colors, typography, fontFamily, isRTL } = (0, context_1.useSukoonTheme)();
    const [width, setWidth] = (0, react_1.useState)(0);
    const activeIndex = Math.max(0, items.findIndex((i) => i.key === activeKey));
    const anim = (0, react_1.useRef)(new react_native_1.Animated.Value(activeIndex)).current;
    (0, react_1.useEffect)(() => {
        react_native_1.Animated.timing(anim, {
            toValue: activeIndex,
            duration: tokens_1.sukoonMotion.duration.travel,
            easing: tokens_1.sukoonMotion.easing.bloom,
            useNativeDriver: true,
        }).start();
    }, [activeIndex, anim]);
    const onLayout = (e) => setWidth(e.nativeEvent.layout.width);
    const itemWidth = items.length > 0 ? (width - 16) / items.length : 0;
    // Indicator x from the physical left; in RTL the first item sits at right.
    const indicatorX = anim.interpolate({
        inputRange: items.map((_, i) => i),
        outputRange: items.map((_, i) => isRTL ? 8 + (items.length - 1 - i) * itemWidth : 8 + i * itemWidth),
    });
    return ((0, jsx_runtime_1.jsxs)(react_native_1.View, { testID: testID, onLayout: onLayout, style: [
            styles.bar,
            floating ? styles.floating : null,
            (0, tokens_1.sukoonShadow)('floating', colors.shadow),
            { backgroundColor: colors.surfaceContainerLowest },
            style,
        ], children: [width > 0 ? ((0, jsx_runtime_1.jsx)(react_native_1.Animated.View, { style: [
                    styles.indicator,
                    {
                        width: itemWidth - 6,
                        backgroundColor: colors.primaryContainer,
                        transform: [{ translateX: react_native_1.Animated.add(indicatorX, 3) }],
                    },
                ] })) : null, items.map((item) => {
                const active = item.key === activeKey;
                return ((0, jsx_runtime_1.jsxs)(react_native_1.Pressable, { accessibilityRole: "tab", accessibilityLabel: item.label, accessibilityState: { selected: active }, onPress: () => onChange(item.key), style: styles.item, children: [(0, jsx_runtime_1.jsxs)(react_native_1.View, { children: [typeof item.icon === 'function' ? item.icon(active) : item.icon, item.badge !== undefined ? ((0, jsx_runtime_1.jsx)(react_native_1.View, { style: styles.badgeWrap, children: (0, jsx_runtime_1.jsx)(Avatar_1.Badge, { count: item.badge }) })) : null] }), (0, jsx_runtime_1.jsx)(react_native_1.Text, { numberOfLines: 1, style: [
                                typography.labelMedium,
                                {
                                    color: active ? colors.onPrimaryContainer : colors.onSurfaceVariant,
                                    fontFamily,
                                },
                            ], children: item.label }), active ? (0, jsx_runtime_1.jsx)(SeedDot_1.SeedDot, { size: 5 }) : (0, jsx_runtime_1.jsx)(react_native_1.View, { style: { height: 5 } })] }, item.key));
            })] }));
}
const styles = react_native_1.StyleSheet.create({
    bar: {
        flexDirection: 'row',
        borderRadius: 999,
        paddingHorizontal: 8,
        paddingVertical: 8,
        alignItems: 'stretch',
    },
    floating: {
        position: 'absolute',
        bottom: 22,
        left: 20,
        right: 20,
        zIndex: 100,
        elevation: 8,
    },
    indicator: {
        position: 'absolute',
        top: 8,
        bottom: 8,
        left: 0,
        borderRadius: 999,
    },
    item: {
        flex: 1,
        alignItems: 'center',
        justifyContent: 'center',
        gap: 3,
        paddingVertical: 6,
        minHeight: 56,
    },
    badgeWrap: { position: 'absolute', top: -6, end: -12 },
});
