"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.SUKOON_MULTI_LIVE_LABEL_AR = exports.SUKOON_MULTI_LIVE_BASE = exports.SUKOON_CODE_PLATFORM_LABEL = exports.SUKOON_NOTIFICATION_DRAFT_DEFAULT = exports.SUKOON_IMPORTANCE_WEIGHT = exports.SUKOON_IMPORTANCE_LABEL_AR = exports.SUKOON_NOTIFICATION_KIND_LABEL_AR = exports.SUKOON_NOTIFICATION_CHANNELS = void 0;
exports.sukoonNotificationCode = sukoonNotificationCode;
exports.SukoonNotificationStudio = SukoonNotificationStudio;
exports.groupSukoonNotifications = groupSukoonNotifications;
exports.sukoonMorningSummary = sukoonMorningSummary;
exports.SukoonSmartNotificationCenter = SukoonSmartNotificationCenter;
exports.sukoonMultiLivePriority = sukoonMultiLivePriority;
exports.sortSukoonMultiLive = sortSukoonMultiLive;
exports.SukoonMultiLiveIsland = SukoonMultiLiveIsland;
const jsx_runtime_1 = require("react/jsx-runtime");
/**
 * Sukoon v22 RN parity — notification studio + smart notification
 * center + multi live island. Calm frosted glass, black island,
 * petal/gold seed, Arabic RTL, NO glow. Same model, labels, code
 * generation, grouping and learned-priority math as web `v22.tsx`.
 *
 * Honest RN note: React Native core has no backdrop blur, so the
 * glass here is the translucent tint + hairline edge from the tokens
 * (via SukoonGlassSurface). Pass `renderBlur` (e.g. expo-blur's
 * BlurView) for real frost — zero native dependencies either way.
 * Code generation is text only: it does not request notification
 * permission or schedule anything; wire the pasted code into your
 * own notifications setup (expo-notifications / Notifee / native).
 */
const react_1 = require("react");
const react_native_1 = require("react-native");
const context_1 = require("../theme/context");
const petal_1 = require("../theme/petal");
const tokens_1 = require("../theme/tokens");
const Glass_1 = require("./Glass");
const SeedDot_1 = require("./SeedDot");
const Toggle_1 = require("./Toggle");
exports.SUKOON_NOTIFICATION_CHANNELS = [
    { id: 'messages', labelAr: 'الرسائل' },
    { id: 'calls', labelAr: 'المكالمات' },
    { id: 'media', labelAr: 'الوسائط' },
    { id: 'delivery', labelAr: 'التوصيل' },
    { id: 'health', labelAr: 'الصحة والتمرين' },
    { id: 'system', labelAr: 'النظام' },
];
exports.SUKOON_NOTIFICATION_KIND_LABEL_AR = {
    message: 'رسالة', call: 'مكالمة', media: 'وسائط', delivery: 'توصيل',
    workout: 'تمرين', reminder: 'تذكير', system: 'نظام',
};
exports.SUKOON_IMPORTANCE_LABEL_AR = {
    low: 'منخفضة', default: 'عادية', high: 'عالية', urgent: 'عاجلة',
};
exports.SUKOON_IMPORTANCE_WEIGHT = {
    low: 0, default: 1, high: 2, urgent: 3,
};
exports.SUKOON_NOTIFICATION_DRAFT_DEFAULT = {
    title: 'طلبك في الطريق',
    body: 'المندوب على بُعد عشر دقائق — جهّز نفسك بهدوء.',
    channelId: 'delivery',
    importance: 'high',
    kind: 'delivery',
};
exports.SUKOON_CODE_PLATFORM_LABEL = {
    flutter: 'Flutter', kotlin: 'Android Kotlin', swift: 'iOS Swift', web: 'Web',
};
function lit(value, escapeDollar) {
    const json = JSON.stringify(value);
    return escapeDollar ? json.replace(/\$/g, '\\$') : json;
}
/** Generated, ready-to-paste notification code for one draft. */
function sukoonNotificationCode(draft, platform) {
    const { title, body, channelId, importance, kind } = draft;
    switch (platform) {
        case 'flutter': {
            const imp = { low: 'low', default: 'defaultImportance', high: 'high', urgent: 'max' }[importance];
            const pri = { low: 'low', default: 'defaultPriority', high: 'high', urgent: 'max' }[importance];
            return [
                `// Sukoon v22 · قناة ${channelId} · ${exports.SUKOON_NOTIFICATION_KIND_LABEL_AR[kind]}`,
                `await notifications.show(`,
                `  1,`,
                `  ${lit(title, true)},`,
                `  ${lit(body, true)},`,
                `  NotificationDetails(`,
                `    android: AndroidNotificationDetails(`,
                `      ${lit(channelId, true)}, ${lit(channelId, true)},`,
                `      importance: Importance.${imp},`,
                `      priority: Priority.${pri},`,
                `    ),`,
                `    iOS: DarwinNotificationDetails(`,
                `      interruptionLevel: InterruptionLevel.${importance === 'urgent' ? 'timeSensitive' : importance === 'low' ? 'passive' : 'active'},`,
                `    ),`,
                `  ),`,
                `);`,
            ].join('\n');
        }
        case 'kotlin': {
            const imp = {
                low: 'IMPORTANCE_LOW', default: 'IMPORTANCE_DEFAULT',
                high: 'IMPORTANCE_HIGH', urgent: 'IMPORTANCE_HIGH',
            }[importance];
            return [
                `// Sukoon v22 · قناة ${channelId} · ${exports.SUKOON_NOTIFICATION_KIND_LABEL_AR[kind]}`,
                `val channel = NotificationChannel(`,
                `    ${lit(channelId, true)}, ${lit(channelId, true)},`,
                `    NotificationManager.${imp},`,
                `)`,
                `manager.createNotificationChannel(channel)`,
                ``,
                `val notification = NotificationCompat.Builder(context, ${lit(channelId, true)})`,
                `    .setSmallIcon(R.drawable.ic_sukoon_seed)`,
                `    .setContentTitle(${lit(title, true)})`,
                `    .setContentText(${lit(body, true)})`,
                `    .setPriority(NotificationCompat.PRIORITY_${{ low: 'LOW', default: 'DEFAULT', high: 'HIGH', urgent: 'MAX' }[importance]})`,
                `    .setAutoCancel(true)`,
                `    .build()`,
                `NotificationManagerCompat.from(context).notify(1, notification)`,
            ].join('\n');
        }
        case 'swift': {
            const level = importance === 'urgent'
                ? 'timeSensitive' : importance === 'low' ? 'passive' : 'active';
            return [
                `// Sukoon v22 · قناة ${channelId} · ${exports.SUKOON_NOTIFICATION_KIND_LABEL_AR[kind]}`,
                `let content = UNMutableNotificationContent()`,
                `content.title = ${lit(title, false)}`,
                `content.body = ${lit(body, false)}`,
                `content.sound = .default`,
                `content.interruptionLevel = .${level}`,
                `content.threadIdentifier = ${lit(channelId, false)}`,
                ``,
                `let request = UNNotificationRequest(`,
                `    identifier: ${lit(`${channelId}-1`, false)},`,
                `    content: content, trigger: nil)`,
                `UNUserNotificationCenter.current().add(request)`,
            ].join('\n');
        }
        case 'web':
            return [
                `// Sukoon v22 · قناة ${channelId} · ${exports.SUKOON_NOTIFICATION_KIND_LABEL_AR[kind]}`,
                `const registration = await navigator.serviceWorker.ready;`,
                `await registration.showNotification(${lit(title, false)}, {`,
                `  body: ${lit(body, false)},`,
                `  tag: ${lit(channelId, false)},`,
                `  lang: 'ar', dir: 'rtl',`,
                `  silent: ${importance === 'low'},`,
                `  requireInteraction: ${importance === 'urgent' || importance === 'high'},`,
                `});`,
            ].join('\n');
    }
}
function Chip({ label, active, onPress, }) {
    const { colors, typography, fontFamily } = (0, context_1.useSukoonTheme)();
    return ((0, jsx_runtime_1.jsx)(react_native_1.Pressable, { accessibilityRole: "radio", accessibilityState: { checked: active }, accessibilityLabel: label, onPress: onPress, style: [
            styles.chip,
            {
                backgroundColor: active ? colors.primary : 'transparent',
                borderColor: active ? 'transparent' : colors.outlineVariant,
            },
        ], children: (0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [
                typography.labelMedium,
                { color: active ? colors.onPrimary : colors.onSurface, fontFamily },
            ], children: label }) }));
}
function FieldLabel({ children }) {
    const { colors, typography, fontFamily } = (0, context_1.useSukoonTheme)();
    return ((0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [
            typography.labelLarge,
            { color: colors.onSurfaceVariant, fontFamily },
        ], children: children }));
}
const KIND_OPTIONS = Object.keys(exports.SUKOON_NOTIFICATION_KIND_LABEL_AR);
const IMPORTANCE_OPTIONS = Object.keys(exports.SUKOON_IMPORTANCE_LABEL_AR);
const PLATFORMS = Object.keys(exports.SUKOON_CODE_PLATFORM_LABEL);
function SukoonNotificationStudio({ value, initial = exports.SUKOON_NOTIFICATION_DRAFT_DEFAULT, onChange, channels = exports.SUKOON_NOTIFICATION_CHANNELS, renderBlur, style, testID, }) {
    const { colors, typography, fontFamily, isDark, isRTL } = (0, context_1.useSukoonTheme)();
    const [inner, setInner] = (0, react_1.useState)(initial);
    const [platform, setPlatform] = (0, react_1.useState)('flutter');
    const draft = value ?? inner;
    const code = (0, react_1.useMemo)(() => sukoonNotificationCode(draft, platform), [draft, platform]);
    const channelLabel = channels.find((c) => c.id === draft.channelId)?.labelAr ?? draft.channelId;
    const g = tokens_1.sukoonGlass.colors[isDark ? 'dark' : 'light'];
    const update = (patch) => {
        const next = { ...draft, ...patch };
        if (!value)
            setInner(next);
        onChange?.(next);
    };
    const inputStyle = [
        styles.input,
        (0, petal_1.petalRadiusCustom)(16, 7, isRTL),
        {
            backgroundColor: g.tintSoft,
            borderColor: colors.outlineVariant,
            color: colors.onSurface,
            fontFamily,
        },
    ];
    return ((0, jsx_runtime_1.jsx)(Glass_1.SukoonGlassSurface, { renderBlur: renderBlur, style: style, testID: testID, children: (0, jsx_runtime_1.jsxs)(react_native_1.View, { style: styles.pad, children: [(0, jsx_runtime_1.jsxs)(react_native_1.View, { style: styles.headRow, children: [(0, jsx_runtime_1.jsx)(SeedDot_1.SeedDot, { size: 8 }), (0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [
                                typography.titleMedium,
                                { color: colors.onSurface, fontFamily, flex: 1 },
                            ], children: "\u0627\u0633\u062A\u0648\u062F\u064A\u0648 \u0627\u0644\u0625\u0634\u0639\u0627\u0631\u0627\u062A" }), (0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [typography.labelSmall, { color: colors.seedDot, fontFamily }], children: "v22" })] }), (0, jsx_runtime_1.jsx)(FieldLabel, { children: "\u0627\u0644\u0639\u0646\u0648\u0627\u0646" }), (0, jsx_runtime_1.jsx)(react_native_1.TextInput, { value: draft.title, onChangeText: (title) => update({ title }), placeholder: "\u0639\u0646\u0648\u0627\u0646 \u0627\u0644\u0625\u0634\u0639\u0627\u0631", placeholderTextColor: colors.onSurfaceVariant, accessibilityLabel: "\u0639\u0646\u0648\u0627\u0646 \u0627\u0644\u0625\u0634\u0639\u0627\u0631", style: inputStyle }), (0, jsx_runtime_1.jsx)(FieldLabel, { children: "\u0627\u0644\u0646\u0635" }), (0, jsx_runtime_1.jsx)(react_native_1.TextInput, { value: draft.body, onChangeText: (body) => update({ body }), placeholder: "\u0646\u0635 \u0627\u0644\u0625\u0634\u0639\u0627\u0631 \u0628\u0647\u062F\u0648\u0621 \u0648\u0648\u0636\u0648\u062D\u2026", placeholderTextColor: colors.onSurfaceVariant, accessibilityLabel: "\u0646\u0635 \u0627\u0644\u0625\u0634\u0639\u0627\u0631", multiline: true, style: [inputStyle, styles.textarea] }), (0, jsx_runtime_1.jsx)(FieldLabel, { children: "\u0627\u0644\u0642\u0646\u0627\u0629" }), (0, jsx_runtime_1.jsx)(react_native_1.View, { style: styles.chips, children: channels.map((c) => ((0, jsx_runtime_1.jsx)(Chip, { label: c.labelAr, active: draft.channelId === c.id, onPress: () => update({ channelId: c.id }) }, c.id))) }), (0, jsx_runtime_1.jsx)(FieldLabel, { children: "\u0627\u0644\u0623\u0647\u0645\u064A\u0629" }), (0, jsx_runtime_1.jsx)(react_native_1.View, { style: styles.chips, children: IMPORTANCE_OPTIONS.map((imp) => ((0, jsx_runtime_1.jsx)(Chip, { label: exports.SUKOON_IMPORTANCE_LABEL_AR[imp], active: draft.importance === imp, onPress: () => update({ importance: imp }) }, imp))) }), (0, jsx_runtime_1.jsx)(FieldLabel, { children: "\u0627\u0644\u0646\u0648\u0639" }), (0, jsx_runtime_1.jsx)(react_native_1.View, { style: styles.chips, children: KIND_OPTIONS.map((kind) => ((0, jsx_runtime_1.jsx)(Chip, { label: exports.SUKOON_NOTIFICATION_KIND_LABEL_AR[kind], active: draft.kind === kind, onPress: () => update({ kind }) }, kind))) }), (0, jsx_runtime_1.jsxs)(react_native_1.View, { style: styles.preview, children: [(0, jsx_runtime_1.jsxs)(react_native_1.View, { style: styles.islandPill, children: [(0, jsx_runtime_1.jsx)(SeedDot_1.SeedDot, { size: 8 }), (0, jsx_runtime_1.jsx)(react_native_1.Text, { numberOfLines: 1, style: [typography.labelLarge, styles.islandInk, { fontFamily, flexShrink: 1 }], children: draft.title || 'إشعار جديد' }), (0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [typography.labelSmall, { color: g.seed, fontFamily }], children: exports.SUKOON_IMPORTANCE_LABEL_AR[draft.importance] })] }), (0, jsx_runtime_1.jsxs)(react_native_1.View, { style: [
                                styles.previewCard,
                                (0, petal_1.petalRadiusCustom)(24, 9, isRTL),
                                draft.importance === 'urgent'
                                    ? { borderColor: g.seed }
                                    : null,
                            ], children: [(0, jsx_runtime_1.jsxs)(react_native_1.View, { style: styles.headRow, children: [(0, jsx_runtime_1.jsx)(SeedDot_1.SeedDot, { size: 7 }), (0, jsx_runtime_1.jsxs)(react_native_1.Text, { style: [typography.labelSmall, styles.islandSub, { fontFamily, flex: 1 }], children: [channelLabel, " \u00B7 ", exports.SUKOON_NOTIFICATION_KIND_LABEL_AR[draft.kind]] }), (0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [typography.labelSmall, styles.islandSub, { fontFamily }], children: "\u0627\u0644\u0622\u0646" })] }), (0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [typography.titleSmall, styles.islandInk, { fontFamily }], children: draft.title || 'بدون عنوان' }), (0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [typography.bodySmall, styles.islandSub, { fontFamily }], children: draft.body || 'بدون نص' })] })] }), (0, jsx_runtime_1.jsx)(react_native_1.View, { style: styles.chips, children: PLATFORMS.map((p) => ((0, jsx_runtime_1.jsx)(Chip, { label: exports.SUKOON_CODE_PLATFORM_LABEL[p], active: platform === p, onPress: () => setPlatform(p) }, p))) }), (0, jsx_runtime_1.jsx)(react_native_1.View, { style: [styles.codeBox, (0, petal_1.petalRadiusCustom)(20, 9, isRTL)], children: (0, jsx_runtime_1.jsx)(react_native_1.Text, { selectable: true, style: styles.codeText, children: code }) })] }) }));
}
function groupSukoonNotifications(items, channels = exports.SUKOON_NOTIFICATION_CHANNELS) {
    const byChannel = new Map();
    for (const item of items) {
        const list = byChannel.get(item.channelId) ?? [];
        list.push(item);
        byChannel.set(item.channelId, list);
    }
    const groups = [];
    for (const [channelId, list] of byChannel) {
        const sorted = [...list].sort((a, b) => exports.SUKOON_IMPORTANCE_WEIGHT[b.importance] -
            exports.SUKOON_IMPORTANCE_WEIGHT[a.importance]);
        groups.push({
            channelId,
            labelAr: channels.find((c) => c.id === channelId)?.labelAr ?? channelId,
            items: sorted,
            unread: sorted.filter((i) => !i.read).length,
            topImportance: sorted[0]?.importance ?? 'low',
        });
    }
    return groups.sort((a, b) => exports.SUKOON_IMPORTANCE_WEIGHT[b.topImportance] -
        exports.SUKOON_IMPORTANCE_WEIGHT[a.topImportance] ||
        b.unread - a.unread);
}
function sukoonMorningSummary(items, rules = []) {
    const ruleOf = new Map(rules.map((r) => [r.channelId, r]));
    const unread = items.filter((i) => !i.read).length;
    const urgent = items.filter((i) => i.importance === 'urgent' && !i.read).length;
    const heldForDigest = items.filter((i) => ruleOf.get(i.channelId)?.digest).length;
    const quieted = items.filter((i) => ruleOf.get(i.channelId)?.quiet).length;
    const headlineAr = items.length === 0
        ? 'صباح هادئ — لا إشعارات جديدة.'
        : urgent > 0
            ? `صباحك هادئ، وعندك ${urgent} إشعار عاجل يستحق نظرة أولى.`
            : `صباحك هادئ — ${unread} إشعار جديد مجمّع بهدوء، بلا إزعاج.`;
    return { total: items.length, unread, urgent, heldForDigest, quieted, headlineAr };
}
function SukoonSmartNotificationCenter({ items, channels = exports.SUKOON_NOTIFICATION_CHANNELS, rules, initialRules, onRuleChange, onOpenItem, renderBlur, style, testID, }) {
    const { colors, typography, fontFamily, isRTL } = (0, context_1.useSukoonTheme)();
    const seed = (0, react_1.useMemo)(() => initialRules ??
        channels.map((c) => ({
            channelId: c.id, labelAr: c.labelAr, quiet: false, digest: false,
        })), [channels, initialRules]);
    const [innerRules, setInnerRules] = (0, react_1.useState)(seed);
    const activeRules = rules ?? innerRules;
    const groups = (0, react_1.useMemo)(() => groupSukoonNotifications(items, channels), [items, channels]);
    const summary = (0, react_1.useMemo)(() => sukoonMorningSummary(items, activeRules), [items, activeRules]);
    const setRule = (channelId, key, next) => {
        const updated = activeRules.map((r) => r.channelId === channelId ? { ...r, [key]: next } : r);
        if (!rules)
            setInnerRules(updated);
        onRuleChange?.(updated);
    };
    return ((0, jsx_runtime_1.jsx)(Glass_1.SukoonGlassSurface, { renderBlur: renderBlur, style: style, testID: testID, children: (0, jsx_runtime_1.jsxs)(react_native_1.View, { style: styles.pad, children: [(0, jsx_runtime_1.jsxs)(react_native_1.View, { style: [styles.summary, (0, petal_1.petalRadiusCustom)(24, 10, isRTL)], children: [(0, jsx_runtime_1.jsxs)(react_native_1.View, { style: styles.headRow, children: [(0, jsx_runtime_1.jsx)(SeedDot_1.SeedDot, { size: 8 }), (0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [typography.titleSmall, styles.islandInk, { fontFamily }], children: "\u0645\u0644\u062E\u0635 \u0627\u0644\u0635\u0628\u0627\u062D" })] }), (0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [typography.bodyMedium, styles.islandInk, { fontFamily }], children: summary.headlineAr }), (0, jsx_runtime_1.jsxs)(react_native_1.Text, { style: [
                                typography.labelMedium,
                                { color: tokens_1.sukoonGlass.colors.dark.seed, fontFamily },
                            ], children: [summary.unread, " \u063A\u064A\u0631 \u0645\u0642\u0631\u0648\u0621 \u00B7 ", summary.heldForDigest, " \u0641\u064A \u0627\u0644\u0645\u0644\u062E\u0635 \u00B7 ", summary.quieted, " \u0635\u0627\u0645\u062A"] })] }), groups.length === 0 ? ((0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [
                        typography.bodyMedium,
                        styles.centerText,
                        { color: colors.onSurfaceVariant, fontFamily },
                    ], children: "\u0644\u0627 \u0625\u0634\u0639\u0627\u0631\u0627\u062A \u2014 \u0643\u0644 \u0634\u064A\u0621 \u0647\u0627\u062F\u0626." })) : (groups.map((group) => {
                    const rule = activeRules.find((r) => r.channelId === group.channelId);
                    return ((0, jsx_runtime_1.jsxs)(react_native_1.View, { style: styles.group, children: [(0, jsx_runtime_1.jsxs)(react_native_1.View, { style: styles.headRow, children: [(0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [
                                            typography.titleSmall,
                                            { color: colors.onSurface, fontFamily },
                                        ], children: group.labelAr }), group.unread > 0 ? ((0, jsx_runtime_1.jsx)(react_native_1.View, { style: [styles.count, { backgroundColor: colors.primary }], children: (0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [
                                                typography.labelSmall,
                                                { color: colors.onPrimary, fontFamily },
                                            ], children: group.unread }) })) : null] }), (0, jsx_runtime_1.jsx)(Toggle_1.Toggle, { label: "\u0648\u0636\u0639 \u0647\u0627\u062F\u0626", value: !!rule?.quiet, onValueChange: (next) => setRule(group.channelId, 'quiet', next), accessibilityLabel: `وضع هادئ لقناة ${group.labelAr}` }), (0, jsx_runtime_1.jsx)(Toggle_1.Toggle, { label: "\u0645\u0644\u062E\u0635 \u0635\u0628\u0627\u062D\u064A", value: !!rule?.digest, onValueChange: (next) => setRule(group.channelId, 'digest', next), accessibilityLabel: `ملخص صباحي لقناة ${group.labelAr}` }), group.items.map((item) => ((0, jsx_runtime_1.jsxs)(react_native_1.Pressable, { accessibilityRole: "button", accessibilityLabel: item.title, onPress: () => onOpenItem?.(item), style: [
                                    styles.row,
                                    (0, petal_1.petalRadiusCustom)(18, 8, isRTL),
                                    {
                                        borderColor: item.importance === 'urgent'
                                            ? colors.seedDot
                                            : colors.outlineVariant,
                                        opacity: item.read ? 0.58 : 1,
                                    },
                                ], children: [(0, jsx_runtime_1.jsx)(SeedDot_1.SeedDot, { size: 7 }), (0, jsx_runtime_1.jsxs)(react_native_1.View, { style: styles.rowText, children: [(0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [
                                                    typography.labelLarge,
                                                    { color: colors.onSurface, fontFamily },
                                                ], children: item.title }), item.body ? ((0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [
                                                    typography.bodySmall,
                                                    { color: colors.onSurfaceVariant, fontFamily },
                                                ], children: item.body })) : null] }), item.atLabel ? ((0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [
                                            typography.labelSmall,
                                            { color: colors.onSurfaceVariant, fontFamily },
                                        ], children: item.atLabel })) : null] }, item.id)))] }, group.channelId));
                }))] }) }));
}
exports.SUKOON_MULTI_LIVE_BASE = {
    call: 100, delivery: 70, workout: 50, media: 30,
};
exports.SUKOON_MULTI_LIVE_LABEL_AR = {
    media: 'وسائط', call: 'مكالمة', delivery: 'توصيل', workout: 'تمرين',
};
function sukoonMultiLivePriority(activity, boost = 0) {
    const learned = Math.min(1, Math.max(0, activity.learnedScore ?? 0));
    return exports.SUKOON_MULTI_LIVE_BASE[activity.kind] + learned * 40 + boost;
}
function sortSukoonMultiLive(activities, boosts = {}) {
    return [...activities].sort((a, b) => sukoonMultiLivePriority(b, boosts[b.id] ?? 0) -
        sukoonMultiLivePriority(a, boosts[a.id] ?? 0));
}
function SukoonMultiLiveIsland({ activities, onSelect, style, testID, }) {
    const { typography, fontFamily, isRTL } = (0, context_1.useSukoonTheme)();
    const [boosts, setBoosts] = (0, react_1.useState)({});
    const ordered = (0, react_1.useMemo)(() => sortSukoonMultiLive(activities, boosts), [activities, boosts]);
    if (ordered.length === 0)
        return null;
    const select = (activity) => {
        setBoosts((prev) => ({
            ...prev,
            [activity.id]: Math.min(40, (prev[activity.id] ?? 0) + 8),
        }));
        onSelect?.(activity);
    };
    return ((0, jsx_runtime_1.jsxs)(react_native_1.View, { testID: testID, accessibilityLabel: "\u062C\u0632\u064A\u0631\u0629 \u062D\u064A\u0629 \u0645\u062A\u0639\u062F\u062F\u0629", style: [styles.multiIsland, (0, petal_1.petalRadiusCustom)(32, 14, isRTL), style], children: [ordered.map((activity, index) => {
                const isPrimary = index === 0;
                return ((0, jsx_runtime_1.jsxs)(react_native_1.Pressable, { accessibilityRole: "button", accessibilityLabel: `${exports.SUKOON_MULTI_LIVE_LABEL_AR[activity.kind]}: ${activity.title}`, onPress: () => select(activity), style: [
                        styles.multiRow,
                        (0, petal_1.petalRadiusCustom)(20, 9, isRTL),
                        isPrimary ? styles.multiRowPrimary : null,
                    ], children: [(0, jsx_runtime_1.jsxs)(react_native_1.View, { style: styles.headRow, children: [(0, jsx_runtime_1.jsx)(SeedDot_1.SeedDot, { size: 8 }), (0, jsx_runtime_1.jsxs)(react_native_1.View, { style: styles.rowText, children: [(0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [
                                                isPrimary ? typography.titleSmall : typography.labelLarge,
                                                styles.islandInk,
                                                { fontFamily },
                                            ], children: activity.title }), activity.detail ? ((0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [typography.bodySmall, styles.islandSub, { fontFamily }], children: activity.detail })) : null] }), (0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [
                                        typography.labelSmall,
                                        { color: tokens_1.sukoonGlass.colors.dark.seed, fontFamily },
                                    ], children: exports.SUKOON_MULTI_LIVE_LABEL_AR[activity.kind] })] }), activity.progress !== undefined ? ((0, jsx_runtime_1.jsx)(react_native_1.View, { style: styles.track, children: (0, jsx_runtime_1.jsx)(react_native_1.View, { style: [
                                    styles.trackFill,
                                    {
                                        width: `${Math.round(Math.min(1, Math.max(0, activity.progress)) * 100)}%`,
                                    },
                                ] }) })) : null] }, activity.id));
            }), (0, jsx_runtime_1.jsx)(react_native_1.Text, { style: [typography.labelSmall, styles.islandSub, { fontFamily }], children: "\u0627\u0644\u0623\u0648\u0644\u0648\u064A\u0629 \u0645\u062A\u0639\u0644\u064E\u0651\u0645\u0629: \u0627\u0636\u063A\u0637 \u0623\u064A \u0646\u0634\u0627\u0637 \u0644\u064A\u062A\u0642\u062F\u0651\u0645 \u0641\u064A \u0627\u0644\u0645\u0631\u0627\u062A \u0627\u0644\u062C\u0627\u064A\u0629." })] }));
}
const styles = react_native_1.StyleSheet.create({
    pad: { padding: 20, gap: 12 },
    headRow: { flexDirection: 'row', alignItems: 'center', gap: 9 },
    chips: { flexDirection: 'row', flexWrap: 'wrap', gap: 7 },
    chip: {
        borderRadius: 999,
        borderWidth: 1,
        paddingHorizontal: 14,
        paddingVertical: 7,
        minHeight: 36,
        justifyContent: 'center',
    },
    input: {
        borderWidth: 1,
        paddingHorizontal: 14,
        paddingVertical: 11,
        fontSize: 15,
        minHeight: 48,
    },
    textarea: { minHeight: 76, textAlignVertical: 'top' },
    preview: { gap: 12, alignItems: 'center', paddingVertical: 6 },
    islandPill: {
        flexDirection: 'row',
        alignItems: 'center',
        gap: 8,
        backgroundColor: tokens_1.sukoonIsland.colors.background,
        borderRadius: 999,
        paddingHorizontal: 16,
        paddingVertical: 9,
        maxWidth: '100%',
    },
    previewCard: {
        alignSelf: 'stretch',
        gap: 4,
        padding: 14,
        backgroundColor: 'rgba(22,27,23,0.72)',
        borderWidth: 1,
        borderColor: 'rgba(255,255,255,0.16)',
    },
    islandInk: { color: tokens_1.sukoonIsland.colors.ink },
    islandSub: { color: tokens_1.sukoonIsland.colors.sub },
    codeBox: { backgroundColor: '#141a15', padding: 14 },
    codeText: {
        color: '#d8e2d4',
        fontSize: 12,
        lineHeight: 18,
        fontFamily: 'monospace',
        writingDirection: 'ltr',
        textAlign: 'left',
    },
    summary: {
        gap: 5,
        padding: 15,
        backgroundColor: '#101410',
    },
    centerText: { textAlign: 'center', paddingVertical: 8 },
    group: { gap: 8 },
    count: {
        minWidth: 21,
        height: 21,
        borderRadius: 999,
        paddingHorizontal: 6,
        alignItems: 'center',
        justifyContent: 'center',
    },
    row: {
        flexDirection: 'row',
        alignItems: 'center',
        gap: 10,
        padding: 12,
        borderWidth: 1,
        minHeight: 48,
    },
    rowText: { flex: 1, gap: 1 },
    multiIsland: {
        gap: 7,
        padding: 13,
        backgroundColor: tokens_1.sukoonIsland.colors.background,
        borderWidth: 1,
        borderColor: tokens_1.sukoonIsland.colors.edge,
    },
    multiRow: {
        gap: 8,
        padding: 11,
        backgroundColor: 'rgba(244,241,230,0.07)',
        borderWidth: 1,
        borderColor: 'rgba(255,255,255,0.08)',
    },
    multiRowPrimary: { padding: 14, backgroundColor: 'rgba(244,241,230,0.12)' },
    track: {
        height: 5,
        borderRadius: 999,
        overflow: 'hidden',
        backgroundColor: 'rgba(244,241,230,0.18)',
    },
    trackFill: {
        height: '100%',
        borderRadius: 999,
        backgroundColor: tokens_1.sukoonGlass.colors.dark.seed,
    },
});
