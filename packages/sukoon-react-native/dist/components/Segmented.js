"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.Segmented = Segmented;
const jsx_runtime_1 = require("react/jsx-runtime");
const react_1 = require("react");
const react_native_1 = require("react-native");
const context_1 = require("../theme/context");
const tokens_1 = require("../theme/tokens");
/** Segmented control with a travelling raised pill indicator. */
function Segmented({ options, value, onChange, style, testID }) {
    const { colors, typography, fontFamily, isRTL } = (0, context_1.useSukoonTheme)();
    const [width, setWidth] = (0, react_1.useState)(0);
    const activeIndex = Math.max(0, options.findIndex((o) => o.key === value));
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
    const itemWidth = options.length > 0 ? (width - 8) / options.length : 0;
    const indicatorX = anim.interpolate({
        inputRange: options.map((_, i) => i),
        outputRange: options.map((_, i) => isRTL ? 4 + (options.length - 1 - i) * itemWidth : 4 + i * itemWidth),
    });
    return ((0, jsx_runtime_1.jsxs)(react_native_1.View, { testID: testID, onLayout: onLayout, style: [styles.root, { backgroundColor: colors.surfaceContainer }, style], children: [width > 0 ? ((0, jsx_runtime_1.jsx)(react_native_1.Animated.View, { style: [
                    styles.indicator,
                    (0, tokens_1.sukoonShadow)('card', colors.shadow),
                    {
                        width: itemWidth,
                        backgroundColor: colors.surfaceContainerLowest,
                        transform: [{ translateX: indicatorX }],
                    },
                ] })) : null, options.map((option) => {
                const active = option.key === value;
                return ((0, jsx_runtime_1.jsxs)(react_native_1.Pressable, { accessibilityRole: "tab", accessibilityLabel: option.label, accessibilityState: { selected: active }, onPress: () => onChange(option.key), style: styles.item, children: [option.icon, (0, jsx_runtime_1.jsx)(react_native_1.Text, { numberOfLines: 1, style: [
                                typography.labelLarge,
                                {
                                    color: active ? colors.primary : colors.onSurfaceVariant,
                                    fontFamily,
                                },
                            ], children: option.label })] }, option.key));
            })] }));
}
const styles = react_native_1.StyleSheet.create({
    root: { flexDirection: 'row', borderRadius: 999, padding: 4 },
    indicator: {
        position: 'absolute',
        top: 4,
        bottom: 4,
        left: 0,
        borderRadius: 999,
    },
    item: {
        flex: 1,
        flexDirection: 'row',
        alignItems: 'center',
        justifyContent: 'center',
        gap: 6,
        minHeight: 42,
        paddingHorizontal: 10,
    },
});
