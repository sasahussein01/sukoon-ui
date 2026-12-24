"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.Avatar = Avatar;
exports.Badge = Badge;
const jsx_runtime_1 = require("react/jsx-runtime");
const react_native_1 = require("react-native");
const context_1 = require("../theme/context");
const petal_1 = require("../theme/petal");
function initials(name) {
    if (!name)
        return '؟';
    const parts = name.trim().split(/\s+/).filter(Boolean);
    if (parts.length === 0)
        return '؟';
    if (parts.length === 1)
        return parts[0].slice(0, 2);
    return `${parts[0][0] ?? ''}${parts[1][0] ?? ''}`;
}
/** Petal-cornered avatar with initials fallback and presence seed dot. */
function Avatar({ uri, name, size = 48, presence, style, testID }) {
    const { colors, fontFamily, isRTL } = (0, context_1.useSukoonTheme)();
    const presenceColor = presence === 'online'
        ? colors.primary
        : presence === 'away'
            ? colors.seedDot
            : colors.outline;
    return ((0, jsx_runtime_1.jsxs)(react_native_1.View, { testID: testID, style: [{ width: size, height: size }, style], children: [(0, jsx_runtime_1.jsx)(react_native_1.View, { style: [
                    styles.face,
                    (0, petal_1.petalRadiusCustom)(size / 2, size / 5, isRTL),
                    { width: size, height: size, backgroundColor: colors.primaryContainer },
                ], children: uri ? ((0, jsx_runtime_1.jsx)(react_native_1.Image, { source: { uri }, accessibilityLabel: name, style: { width: size, height: size }, resizeMode: "cover" })) : ((0, jsx_runtime_1.jsx)(react_native_1.Text, { style: {
                        color: colors.onPrimaryContainer,
                        fontFamily,
                        fontSize: size * 0.36,
                        fontWeight: '600',
                    }, children: initials(name) })) }), presence ? ((0, jsx_runtime_1.jsx)(react_native_1.View, { style: [
                    styles.presence,
                    {
                        width: size * 0.28,
                        height: size * 0.28,
                        borderRadius: size * 0.14,
                        backgroundColor: presenceColor,
                        borderColor: colors.surface,
                    },
                ] })) : null] }));
}
/** Small count/dot badge in the seed gold (or error) role. */
function Badge({ count, dot = false, color, style }) {
    const { colors, fontFamily } = (0, context_1.useSukoonTheme)();
    const label = typeof count === 'number' && count > 99 ? '99+' : count !== undefined ? String(count) : '';
    if (dot || label === '') {
        return ((0, jsx_runtime_1.jsx)(react_native_1.View, { style: [
                { width: 10, height: 10, borderRadius: 5, backgroundColor: color ?? colors.seedDot },
                style,
            ] }));
    }
    return ((0, jsx_runtime_1.jsx)(react_native_1.View, { style: [styles.badge, { backgroundColor: color ?? colors.error }, style], children: (0, jsx_runtime_1.jsx)(react_native_1.Text, { style: { color: colors.onError, fontFamily, fontSize: 11, fontWeight: '700' }, children: label }) }));
}
const styles = react_native_1.StyleSheet.create({
    face: { alignItems: 'center', justifyContent: 'center', overflow: 'hidden' },
    presence: {
        position: 'absolute',
        bottom: 0,
        end: 0,
        borderWidth: 2,
    },
    badge: {
        minWidth: 20,
        height: 20,
        borderRadius: 999,
        paddingHorizontal: 6,
        alignItems: 'center',
        justifyContent: 'center',
    },
});
