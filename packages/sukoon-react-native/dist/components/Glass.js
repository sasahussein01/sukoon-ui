"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.SukoonGlassSurface = SukoonGlassSurface;
exports.SukoonGlassBackdrop = SukoonGlassBackdrop;
exports.SukoonGlassDock = SukoonGlassDock;
exports.SukoonIslandV5 = SukoonIslandV5;
const jsx_runtime_1 = require("react/jsx-runtime");
const react_native_1 = require("react-native");
const context_1 = require("../theme/context");
const petal_1 = require("../theme/petal");
const tokens_1 = require("../theme/tokens");
const SeedDot_1 = require("./SeedDot");
function glassPalette(isDark, mode) {
    return tokens_1.sukoonGlass.colors[mode ?? (isDark ? 'dark' : 'light')];
}
function SukoonGlassSurface({ tone = 'default', mode, pill = false, reducedTransparency = false, renderBlur, style, testID, children, }) {
    const { isDark, isRTL, colors } = (0, context_1.useSukoonTheme)();
    const g = glassPalette(isDark, mode);
    const seedTint = isDark ? tokens_1.sukoonGlass.seedTint.dark : tokens_1.sukoonGlass.seedTint.light;
    const seedTintStrong = isDark
        ? tokens_1.sukoonGlass.seedTint.darkStrong
        : tokens_1.sukoonGlass.seedTint.lightStrong;
    const backgroundColor = reducedTransparency
        ? tone === 'soft' || tone === 'light'
            ? g.solidSoft
            : g.solid
        : tone === 'strong' || tone === 'seed-strong'
            ? g.tintStrong
            : tone === 'soft' || tone === 'light'
                ? g.tintSoft
                : g.tint;
    const blurIntensity = tone === 'light'
        ? tokens_1.sukoonGlass.blur.light
        : tone === 'strong' || tone === 'seed-strong'
            ? tokens_1.sukoonGlass.blur.strong
            : tokens_1.sukoonGlass.blur.standard;
    return ((0, jsx_runtime_1.jsxs)(react_native_1.View, { testID: testID, style: [
            styles.surface,
            pill
                ? { borderRadius: 999 }
                : (0, petal_1.petalRadiusCustom)(tokens_1.sukoonGlass.petal.large, tokens_1.sukoonGlass.petal.seed, isRTL),
            (0, tokens_1.sukoonShadow)(tone === 'soft' || tone === 'light' ? 'card' : 'raised', colors.shadow),
            { backgroundColor, borderColor: g.edge },
            style,
        ], children: [renderBlur && !reducedTransparency ? ((0, jsx_runtime_1.jsx)(react_native_1.View, { style: react_native_1.StyleSheet.absoluteFill, pointerEvents: "none", children: renderBlur(blurIntensity) })) : null, tone === 'seed' || tone === 'seed-strong' ? ((0, jsx_runtime_1.jsx)(react_native_1.View, { pointerEvents: "none", style: [
                    react_native_1.StyleSheet.absoluteFill,
                    { backgroundColor: tone === 'seed' ? seedTint : seedTintStrong },
                ] })) : null, children] }));
}
/** Quiet sage/ivory wash the glass floats over (token backdropWash). */
function SukoonGlassBackdrop({ wash = 'ivory', style, children, }) {
    const w = tokens_1.sukoonGlass.backdropWash[wash];
    return ((0, jsx_runtime_1.jsxs)(react_native_1.View, { style: [{ flex: 1, backgroundColor: w.mid, overflow: 'hidden' }, style], children: [(0, jsx_runtime_1.jsx)(react_native_1.View, { pointerEvents: "none", style: [styles.washSage, { backgroundColor: w.sageWash }] }), (0, jsx_runtime_1.jsx)(react_native_1.View, { pointerEvents: "none", style: [styles.washSand, { backgroundColor: w.sandWash }] }), children] }));
}
/** Floating glass dock: active item is the olive pill + gold seed dot. */
function SukoonGlassDock({ items, value, onChange, mode, seedTint = true, reducedTransparency = false, style, testID, }) {
    const { isDark, fontFamily, colors } = (0, context_1.useSukoonTheme)();
    const g = glassPalette(isDark, mode);
    return ((0, jsx_runtime_1.jsx)(react_native_1.View, { testID: testID, accessibilityRole: "tablist", style: [
            styles.dock,
            (0, tokens_1.sukoonShadow)('floating', colors.shadow),
            {
                backgroundColor: reducedTransparency ? g.solid : g.tint,
                borderColor: g.edge,
            },
            style,
        ], children: items.map((item) => {
            const active = item.value === value;
            return ((0, jsx_runtime_1.jsxs)(react_native_1.Pressable, { accessibilityRole: "tab", accessibilityLabel: item.label, accessibilityState: { selected: active }, onPress: () => onChange(item.value), style: [
                    styles.dockItem,
                    active ? { backgroundColor: g.olive } : null,
                ], children: [item.icon, (0, jsx_runtime_1.jsx)(react_native_1.Text, { style: {
                            color: active ? '#F7F5EC' : g.inkSoft,
                            fontFamily,
                            fontSize: 11.5,
                            fontWeight: '600',
                        }, children: item.label }), seedTint && active ? ((0, jsx_runtime_1.jsx)(react_native_1.View, { style: [styles.dockSeed, { backgroundColor: g.seed }] })) : null] }, item.value));
        }) }));
}
/** Island v5: one black pill, ten live kinds, compact/expanded/split. */
function SukoonIslandV5({ kind, state = 'compact', title, subtitle, value, meter, delta, deltaDirection = 'up', onAccept, onDecline, acceptLabel = 'قبول', declineLabel = 'رفض', splitTitle, onPress, style, testID, children, }) {
    const { fontFamily, isRTL, colors } = (0, context_1.useSukoonTheme)();
    const c = tokens_1.sukoonIsland.colors;
    const sz = tokens_1.sukoonIsland.sizes;
    const expanded = state === 'expanded';
    const meterValue = meter == null ? null : Math.min(100, Math.max(0, meter));
    const leading = kind === 'recording' ? ((0, jsx_runtime_1.jsx)(react_native_1.View, { style: [styles.recDot, { backgroundColor: c.danger }] })) : kind === 'face-unlock' ? ((0, jsx_runtime_1.jsx)(react_native_1.View, { style: [styles.check, { backgroundColor: tokens_1.sukoonGlass.colors.light.olive }], children: (0, jsx_runtime_1.jsx)(react_native_1.Text, { style: { color: '#F4F2E9', fontWeight: '800' }, children: "\u2713" }) })) : kind === 'navigation' ? ((0, jsx_runtime_1.jsx)(react_native_1.Text, { style: {
            color: c.ok,
            fontSize: 20,
            transform: isRTL ? [{ scaleX: -1 }] : undefined,
        }, children: "\u27A4" })) : ((0, jsx_runtime_1.jsx)(SeedDot_1.SeedDot, { size: 9, color: tokens_1.sukoonGlass.colors.light.seed }));
    const trailing = kind === 'call' && (onAccept || onDecline) ? ((0, jsx_runtime_1.jsxs)(react_native_1.View, { style: styles.row, children: [onDecline ? ((0, jsx_runtime_1.jsx)(react_native_1.Pressable, { accessibilityRole: "button", accessibilityLabel: declineLabel, onPress: onDecline, style: [styles.action, { backgroundColor: c.decline }], children: (0, jsx_runtime_1.jsx)(react_native_1.Text, { style: { color: c.ink }, children: "\u2715" }) })) : null, onAccept ? ((0, jsx_runtime_1.jsx)(react_native_1.Pressable, { accessibilityRole: "button", accessibilityLabel: acceptLabel, onPress: onAccept, style: [styles.action, { backgroundColor: c.accept }], children: (0, jsx_runtime_1.jsx)(react_native_1.Text, { style: { color: c.ink }, children: "\u2713" }) })) : null] })) : delta != null ? ((0, jsx_runtime_1.jsx)(react_native_1.Text, { style: {
            color: deltaDirection === 'up' ? c.ok : c.danger,
            fontFamily,
            fontWeight: '700',
        }, children: delta })) : value != null ? ((0, jsx_runtime_1.jsx)(react_native_1.Text, { style: { color: c.ink, fontFamily, fontWeight: '700' }, children: value })) : null;
    const pill = ((0, jsx_runtime_1.jsxs)(react_native_1.Pressable, { testID: testID, accessibilityRole: onPress ? 'button' : undefined, accessibilityLabel: [title, subtitle, value].filter(Boolean).join('، '), accessibilityState: onPress ? { expanded } : undefined, onPress: onPress, style: [
            styles.island,
            (0, tokens_1.sukoonShadow)('floating', colors.shadow),
            expanded
                ? {
                    width: sz.expandedWidth,
                    maxWidth: '100%',
                    paddingHorizontal: sz.expandedPaddingInline,
                    paddingVertical: sz.expandedPaddingBlock,
                    ...(0, petal_1.petalRadiusCustom)(sz.petalLarge, sz.petalSeed, isRTL),
                }
                : {
                    minHeight: state === 'split' ? sz.splitMinHeight : sz.compactMinHeight,
                    paddingHorizontal: sz.compactPaddingInline,
                    paddingVertical: sz.compactPaddingBlock,
                    borderRadius: 999,
                },
            { backgroundColor: c.background, borderColor: c.edge },
            style,
        ], children: [(0, jsx_runtime_1.jsxs)(react_native_1.View, { style: styles.row, children: [leading, (0, jsx_runtime_1.jsxs)(react_native_1.View, { style: { flexShrink: 1 }, children: [title ? ((0, jsx_runtime_1.jsx)(react_native_1.Text, { numberOfLines: 1, style: { color: c.ink, fontFamily, fontWeight: '600' }, children: title })) : null, subtitle ? ((0, jsx_runtime_1.jsx)(react_native_1.Text, { numberOfLines: 1, style: { color: c.sub, fontFamily, fontSize: 13 }, children: subtitle })) : null] }), (0, jsx_runtime_1.jsx)(react_native_1.View, { style: { flex: 1 } }), trailing] }), meterValue != null ? ((0, jsx_runtime_1.jsx)(react_native_1.View, { style: [styles.meter, { backgroundColor: c.meterTrack }], children: (0, jsx_runtime_1.jsx)(react_native_1.View, { accessibilityRole: "progressbar", accessibilityValue: { min: 0, max: 100, now: Math.round(meterValue) }, style: {
                        height: '100%',
                        width: `${meterValue}%`,
                        borderRadius: 3,
                        backgroundColor: kind === 'charging'
                            ? c.ok
                            : kind === 'share'
                                ? c.shareMeter
                                : tokens_1.sukoonGlass.colors.light.seed,
                    } }) })) : null, expanded ? children : null] }));
    if (state === 'split') {
        return ((0, jsx_runtime_1.jsxs)(react_native_1.View, { style: [styles.row, { gap: sz.splitGap, alignSelf: 'center' }], children: [pill, (0, jsx_runtime_1.jsxs)(react_native_1.View, { style: [
                        styles.island,
                        styles.row,
                        {
                            minHeight: sz.splitMinHeight,
                            paddingHorizontal: 16,
                            paddingVertical: 7,
                            borderRadius: 999,
                            backgroundColor: c.background,
                            borderColor: c.edge,
                        },
                    ], children: [(0, jsx_runtime_1.jsx)(SeedDot_1.SeedDot, { size: 9, color: tokens_1.sukoonGlass.colors.light.seed }), (0, jsx_runtime_1.jsx)(react_native_1.Text, { style: { color: c.ink, fontFamily, fontWeight: '600' }, children: splitTitle })] })] }));
    }
    return pill;
}
const styles = react_native_1.StyleSheet.create({
    surface: {
        borderWidth: 1,
        padding: 22,
        overflow: 'hidden',
    },
    washSage: {
        position: 'absolute',
        top: -160,
        end: -80,
        width: 360,
        height: 360,
        borderRadius: 180,
    },
    washSand: {
        position: 'absolute',
        bottom: -180,
        start: -90,
        width: 380,
        height: 380,
        borderRadius: 190,
    },
    dock: {
        flexDirection: 'row',
        alignSelf: 'center',
        gap: 4,
        padding: 6,
        borderRadius: 999,
        borderWidth: 1,
    },
    dockItem: {
        alignItems: 'center',
        justifyContent: 'center',
        gap: 2,
        minHeight: 52,
        paddingHorizontal: 18,
        paddingVertical: 8,
        borderRadius: 999,
    },
    dockSeed: {
        width: 6,
        height: 6,
        borderRadius: 3,
        marginTop: 2,
    },
    island: {
        alignSelf: 'center',
        borderWidth: 1,
        gap: 10,
        maxWidth: tokens_1.sukoonIsland.sizes.maxWidth,
    },
    row: { flexDirection: 'row', alignItems: 'center', gap: 12 },
    action: {
        width: tokens_1.sukoonIsland.sizes.action,
        height: tokens_1.sukoonIsland.sizes.action,
        borderRadius: 999,
        alignItems: 'center',
        justifyContent: 'center',
    },
    meter: {
        height: tokens_1.sukoonIsland.sizes.meterHeight,
        borderRadius: 3,
        overflow: 'hidden',
    },
    recDot: {
        width: tokens_1.sukoonIsland.sizes.recDot,
        height: tokens_1.sukoonIsland.sizes.recDot,
        borderRadius: 999,
    },
    check: {
        width: tokens_1.sukoonIsland.sizes.check,
        height: tokens_1.sukoonIsland.sizes.check,
        borderRadius: 999,
        alignItems: 'center',
        justifyContent: 'center',
    },
});
