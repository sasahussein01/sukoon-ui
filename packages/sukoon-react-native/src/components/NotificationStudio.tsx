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
import React, { useMemo, useState, type ReactNode } from 'react';
import {
  Pressable,
  StyleSheet,
  Text,
  TextInput,
  View,
  type ViewStyle,
} from 'react-native';
import { useSukoonTheme } from '../theme/context';
import { petalRadiusCustom } from '../theme/petal';
import { sukoonGlass, sukoonIsland } from '../theme/tokens';
import { SukoonGlassSurface } from './Glass';
import { SeedDot } from './SeedDot';
import { Toggle } from './Toggle';

/* ------------------------------------------------------------- model */

export type SukoonNotificationKind =
  | 'message' | 'call' | 'media' | 'delivery'
  | 'workout' | 'reminder' | 'system';

export type SukoonNotificationImportance =
  | 'low' | 'default' | 'high' | 'urgent';

export interface SukoonNotificationChannel {
  id: string;
  labelAr: string;
}

export interface SukoonNotificationDraft {
  title: string;
  body: string;
  channelId: string;
  importance: SukoonNotificationImportance;
  kind: SukoonNotificationKind;
}

export const SUKOON_NOTIFICATION_CHANNELS: SukoonNotificationChannel[] = [
  { id: 'messages', labelAr: 'الرسائل' },
  { id: 'calls', labelAr: 'المكالمات' },
  { id: 'media', labelAr: 'الوسائط' },
  { id: 'delivery', labelAr: 'التوصيل' },
  { id: 'health', labelAr: 'الصحة والتمرين' },
  { id: 'system', labelAr: 'النظام' },
];

export const SUKOON_NOTIFICATION_KIND_LABEL_AR: Record<SukoonNotificationKind, string> = {
  message: 'رسالة', call: 'مكالمة', media: 'وسائط', delivery: 'توصيل',
  workout: 'تمرين', reminder: 'تذكير', system: 'نظام',
};

export const SUKOON_IMPORTANCE_LABEL_AR: Record<SukoonNotificationImportance, string> = {
  low: 'منخفضة', default: 'عادية', high: 'عالية', urgent: 'عاجلة',
};

export const SUKOON_IMPORTANCE_WEIGHT: Record<SukoonNotificationImportance, number> = {
  low: 0, default: 1, high: 2, urgent: 3,
};

export const SUKOON_NOTIFICATION_DRAFT_DEFAULT: SukoonNotificationDraft = {
  title: 'طلبك في الطريق',
  body: 'المندوب على بُعد عشر دقائق — جهّز نفسك بهدوء.',
  channelId: 'delivery',
  importance: 'high',
  kind: 'delivery',
};

/* ------------------------------------------------------- code output */

export type SukoonNotificationCodePlatform = 'flutter' | 'kotlin' | 'swift' | 'web';

export const SUKOON_CODE_PLATFORM_LABEL: Record<SukoonNotificationCodePlatform, string> = {
  flutter: 'Flutter', kotlin: 'Android Kotlin', swift: 'iOS Swift', web: 'Web',
};

function lit(value: string, escapeDollar: boolean): string {
  const json = JSON.stringify(value);
  return escapeDollar ? json.replace(/\$/g, '\\$') : json;
}

/** Generated, ready-to-paste notification code for one draft. */
export function sukoonNotificationCode(
  draft: SukoonNotificationDraft,
  platform: SukoonNotificationCodePlatform,
): string {
  const { title, body, channelId, importance, kind } = draft;
  switch (platform) {
    case 'flutter': {
      const imp = { low: 'low', default: 'defaultImportance', high: 'high', urgent: 'max' }[importance];
      const pri = { low: 'low', default: 'defaultPriority', high: 'high', urgent: 'max' }[importance];
      return [
        `// Sukoon v22 · قناة ${channelId} · ${SUKOON_NOTIFICATION_KIND_LABEL_AR[kind]}`,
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
        `      interruptionLevel: InterruptionLevel.${
          importance === 'urgent' ? 'timeSensitive' : importance === 'low' ? 'passive' : 'active'
        },`,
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
        `// Sukoon v22 · قناة ${channelId} · ${SUKOON_NOTIFICATION_KIND_LABEL_AR[kind]}`,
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
        `    .setPriority(NotificationCompat.PRIORITY_${
          { low: 'LOW', default: 'DEFAULT', high: 'HIGH', urgent: 'MAX' }[importance]
        })`,
        `    .setAutoCancel(true)`,
        `    .build()`,
        `NotificationManagerCompat.from(context).notify(1, notification)`,
      ].join('\n');
    }
    case 'swift': {
      const level = importance === 'urgent'
        ? 'timeSensitive' : importance === 'low' ? 'passive' : 'active';
      return [
        `// Sukoon v22 · قناة ${channelId} · ${SUKOON_NOTIFICATION_KIND_LABEL_AR[kind]}`,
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
        `// Sukoon v22 · قناة ${channelId} · ${SUKOON_NOTIFICATION_KIND_LABEL_AR[kind]}`,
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

/* --------------------------------------------------------- shared UI */

type RenderBlur = (intensity: number) => ReactNode;

function Chip({
  label, active, onPress,
}: { label: string; active: boolean; onPress: () => void }) {
  const { colors, typography, fontFamily } = useSukoonTheme();
  return (
    <Pressable
      accessibilityRole="radio"
      accessibilityState={{ checked: active }}
      accessibilityLabel={label}
      onPress={onPress}
      style={[
        styles.chip,
        {
          backgroundColor: active ? colors.primary : 'transparent',
          borderColor: active ? 'transparent' : colors.outlineVariant,
        },
      ]}
    >
      <Text
        style={[
          typography.labelMedium,
          { color: active ? colors.onPrimary : colors.onSurface, fontFamily },
        ]}
      >
        {label}
      </Text>
    </Pressable>
  );
}

function FieldLabel({ children }: { children: string }) {
  const { colors, typography, fontFamily } = useSukoonTheme();
  return (
    <Text
      style={[
        typography.labelLarge,
        { color: colors.onSurfaceVariant, fontFamily },
      ]}
    >
      {children}
    </Text>
  );
}

/* --------------------------------------------------- notification studio */

export interface SukoonNotificationStudioProps {
  value?: SukoonNotificationDraft;
  initial?: SukoonNotificationDraft;
  onChange?: (draft: SukoonNotificationDraft) => void;
  channels?: SukoonNotificationChannel[];
  /** Optional real-blur slot forwarded to the glass surface. */
  renderBlur?: RenderBlur;
  style?: ViewStyle;
  testID?: string;
}

const KIND_OPTIONS = Object.keys(
  SUKOON_NOTIFICATION_KIND_LABEL_AR,
) as SukoonNotificationKind[];
const IMPORTANCE_OPTIONS = Object.keys(
  SUKOON_IMPORTANCE_LABEL_AR,
) as SukoonNotificationImportance[];
const PLATFORMS = Object.keys(
  SUKOON_CODE_PLATFORM_LABEL,
) as SukoonNotificationCodePlatform[];

export function SukoonNotificationStudio({
  value,
  initial = SUKOON_NOTIFICATION_DRAFT_DEFAULT,
  onChange,
  channels = SUKOON_NOTIFICATION_CHANNELS,
  renderBlur,
  style,
  testID,
}: SukoonNotificationStudioProps) {
  const { colors, typography, fontFamily, isDark, isRTL } = useSukoonTheme();
  const [inner, setInner] = useState<SukoonNotificationDraft>(initial);
  const [platform, setPlatform] = useState<SukoonNotificationCodePlatform>('flutter');
  const draft = value ?? inner;
  const code = useMemo(
    () => sukoonNotificationCode(draft, platform),
    [draft, platform],
  );
  const channelLabel =
    channels.find((c) => c.id === draft.channelId)?.labelAr ?? draft.channelId;
  const g = sukoonGlass.colors[isDark ? 'dark' : 'light'];

  const update = (patch: Partial<SukoonNotificationDraft>) => {
    const next = { ...draft, ...patch };
    if (!value) setInner(next);
    onChange?.(next);
  };

  const inputStyle = [
    styles.input,
    petalRadiusCustom(16, 7, isRTL),
    {
      backgroundColor: g.tintSoft,
      borderColor: colors.outlineVariant,
      color: colors.onSurface,
      fontFamily,
    },
  ];

  return (
    <SukoonGlassSurface renderBlur={renderBlur} style={style} testID={testID}>
      <View style={styles.pad}>
        <View style={styles.headRow}>
          <SeedDot size={8} />
          <Text
            style={[
              typography.titleMedium,
              { color: colors.onSurface, fontFamily, flex: 1 },
            ]}
          >
            استوديو الإشعارات
          </Text>
          <Text style={[typography.labelSmall, { color: colors.seedDot, fontFamily }]}>
            v22
          </Text>
        </View>

        <FieldLabel>العنوان</FieldLabel>
        <TextInput
          value={draft.title}
          onChangeText={(title) => update({ title })}
          placeholder="عنوان الإشعار"
          placeholderTextColor={colors.onSurfaceVariant}
          accessibilityLabel="عنوان الإشعار"
          style={inputStyle}
        />
        <FieldLabel>النص</FieldLabel>
        <TextInput
          value={draft.body}
          onChangeText={(body) => update({ body })}
          placeholder="نص الإشعار بهدوء ووضوح…"
          placeholderTextColor={colors.onSurfaceVariant}
          accessibilityLabel="نص الإشعار"
          multiline
          style={[inputStyle, styles.textarea]}
        />
        <FieldLabel>القناة</FieldLabel>
        <View style={styles.chips}>
          {channels.map((c) => (
            <Chip
              key={c.id}
              label={c.labelAr}
              active={draft.channelId === c.id}
              onPress={() => update({ channelId: c.id })}
            />
          ))}
        </View>
        <FieldLabel>الأهمية</FieldLabel>
        <View style={styles.chips}>
          {IMPORTANCE_OPTIONS.map((imp) => (
            <Chip
              key={imp}
              label={SUKOON_IMPORTANCE_LABEL_AR[imp]}
              active={draft.importance === imp}
              onPress={() => update({ importance: imp })}
            />
          ))}
        </View>
        <FieldLabel>النوع</FieldLabel>
        <View style={styles.chips}>
          {KIND_OPTIONS.map((kind) => (
            <Chip
              key={kind}
              label={SUKOON_NOTIFICATION_KIND_LABEL_AR[kind]}
              active={draft.kind === kind}
              onPress={() => update({ kind })}
            />
          ))}
        </View>

        {/* Preview: black island + frosted card */}
        <View style={styles.preview}>
          <View style={styles.islandPill}>
            <SeedDot size={8} />
            <Text
              numberOfLines={1}
              style={[typography.labelLarge, styles.islandInk, { fontFamily, flexShrink: 1 }]}
            >
              {draft.title || 'إشعار جديد'}
            </Text>
            <Text style={[typography.labelSmall, { color: g.seed, fontFamily }]}>
              {SUKOON_IMPORTANCE_LABEL_AR[draft.importance]}
            </Text>
          </View>
          <View
            style={[
              styles.previewCard,
              petalRadiusCustom(24, 9, isRTL),
              draft.importance === 'urgent'
                ? { borderColor: g.seed }
                : null,
            ]}
          >
            <View style={styles.headRow}>
              <SeedDot size={7} />
              <Text style={[typography.labelSmall, styles.islandSub, { fontFamily, flex: 1 }]}>
                {channelLabel} · {SUKOON_NOTIFICATION_KIND_LABEL_AR[draft.kind]}
              </Text>
              <Text style={[typography.labelSmall, styles.islandSub, { fontFamily }]}>
                الآن
              </Text>
            </View>
            <Text style={[typography.titleSmall, styles.islandInk, { fontFamily }]}>
              {draft.title || 'بدون عنوان'}
            </Text>
            <Text style={[typography.bodySmall, styles.islandSub, { fontFamily }]}>
              {draft.body || 'بدون نص'}
            </Text>
          </View>
        </View>

        <View style={styles.chips}>
          {PLATFORMS.map((p) => (
            <Chip
              key={p}
              label={SUKOON_CODE_PLATFORM_LABEL[p]}
              active={platform === p}
              onPress={() => setPlatform(p)}
            />
          ))}
        </View>
        <View style={[styles.codeBox, petalRadiusCustom(20, 9, isRTL)]}>
          <Text selectable style={styles.codeText}>{code}</Text>
        </View>
      </View>
    </SukoonGlassSurface>
  );
}

/* ---------------------------------------------- smart notification center */

export interface SukoonSmartNotification {
  id: string;
  title: string;
  body?: string;
  channelId: string;
  kind: SukoonNotificationKind;
  importance: SukoonNotificationImportance;
  atLabel?: string;
  read?: boolean;
}

export interface SukoonChannelRule {
  channelId: string;
  labelAr: string;
  quiet: boolean;
  digest: boolean;
}

export interface SukoonNotificationGroup {
  channelId: string;
  labelAr: string;
  items: SukoonSmartNotification[];
  unread: number;
  topImportance: SukoonNotificationImportance;
}

export function groupSukoonNotifications(
  items: SukoonSmartNotification[],
  channels: SukoonNotificationChannel[] = SUKOON_NOTIFICATION_CHANNELS,
): SukoonNotificationGroup[] {
  const byChannel = new Map<string, SukoonSmartNotification[]>();
  for (const item of items) {
    const list = byChannel.get(item.channelId) ?? [];
    list.push(item);
    byChannel.set(item.channelId, list);
  }
  const groups: SukoonNotificationGroup[] = [];
  for (const [channelId, list] of byChannel) {
    const sorted = [...list].sort(
      (a, b) =>
        SUKOON_IMPORTANCE_WEIGHT[b.importance] -
        SUKOON_IMPORTANCE_WEIGHT[a.importance],
    );
    groups.push({
      channelId,
      labelAr: channels.find((c) => c.id === channelId)?.labelAr ?? channelId,
      items: sorted,
      unread: sorted.filter((i) => !i.read).length,
      topImportance: sorted[0]?.importance ?? 'low',
    });
  }
  return groups.sort(
    (a, b) =>
      SUKOON_IMPORTANCE_WEIGHT[b.topImportance] -
        SUKOON_IMPORTANCE_WEIGHT[a.topImportance] ||
      b.unread - a.unread,
  );
}

export interface SukoonMorningSummary {
  total: number;
  unread: number;
  urgent: number;
  heldForDigest: number;
  quieted: number;
  headlineAr: string;
}

export function sukoonMorningSummary(
  items: SukoonSmartNotification[],
  rules: SukoonChannelRule[] = [],
): SukoonMorningSummary {
  const ruleOf = new Map(rules.map((r) => [r.channelId, r]));
  const unread = items.filter((i) => !i.read).length;
  const urgent = items.filter((i) => i.importance === 'urgent' && !i.read).length;
  const heldForDigest = items.filter((i) => ruleOf.get(i.channelId)?.digest).length;
  const quieted = items.filter((i) => ruleOf.get(i.channelId)?.quiet).length;
  const headlineAr =
    items.length === 0
      ? 'صباح هادئ — لا إشعارات جديدة.'
      : urgent > 0
        ? `صباحك هادئ، وعندك ${urgent} إشعار عاجل يستحق نظرة أولى.`
        : `صباحك هادئ — ${unread} إشعار جديد مجمّع بهدوء، بلا إزعاج.`;
  return { total: items.length, unread, urgent, heldForDigest, quieted, headlineAr };
}

export interface SukoonSmartNotificationCenterProps {
  items: SukoonSmartNotification[];
  channels?: SukoonNotificationChannel[];
  rules?: SukoonChannelRule[];
  initialRules?: SukoonChannelRule[];
  onRuleChange?: (rules: SukoonChannelRule[]) => void;
  onOpenItem?: (item: SukoonSmartNotification) => void;
  renderBlur?: RenderBlur;
  style?: ViewStyle;
  testID?: string;
}

export function SukoonSmartNotificationCenter({
  items,
  channels = SUKOON_NOTIFICATION_CHANNELS,
  rules,
  initialRules,
  onRuleChange,
  onOpenItem,
  renderBlur,
  style,
  testID,
}: SukoonSmartNotificationCenterProps) {
  const { colors, typography, fontFamily, isRTL } = useSukoonTheme();
  const seed = useMemo<SukoonChannelRule[]>(
    () =>
      initialRules ??
      channels.map((c) => ({
        channelId: c.id, labelAr: c.labelAr, quiet: false, digest: false,
      })),
    [channels, initialRules],
  );
  const [innerRules, setInnerRules] = useState<SukoonChannelRule[]>(seed);
  const activeRules = rules ?? innerRules;
  const groups = useMemo(
    () => groupSukoonNotifications(items, channels),
    [items, channels],
  );
  const summary = useMemo(
    () => sukoonMorningSummary(items, activeRules),
    [items, activeRules],
  );

  const setRule = (channelId: string, key: 'quiet' | 'digest', next: boolean) => {
    const updated = activeRules.map((r) =>
      r.channelId === channelId ? { ...r, [key]: next } : r,
    );
    if (!rules) setInnerRules(updated);
    onRuleChange?.(updated);
  };

  return (
    <SukoonGlassSurface renderBlur={renderBlur} style={style} testID={testID}>
      <View style={styles.pad}>
        <View style={[styles.summary, petalRadiusCustom(24, 10, isRTL)]}>
          <View style={styles.headRow}>
            <SeedDot size={8} />
            <Text style={[typography.titleSmall, styles.islandInk, { fontFamily }]}>
              ملخص الصباح
            </Text>
          </View>
          <Text style={[typography.bodyMedium, styles.islandInk, { fontFamily }]}>
            {summary.headlineAr}
          </Text>
          <Text
            style={[
              typography.labelMedium,
              { color: sukoonGlass.colors.dark.seed, fontFamily },
            ]}
          >
            {summary.unread} غير مقروء · {summary.heldForDigest} في الملخص
            · {summary.quieted} صامت
          </Text>
        </View>

        {groups.length === 0 ? (
          <Text
            style={[
              typography.bodyMedium,
              styles.centerText,
              { color: colors.onSurfaceVariant, fontFamily },
            ]}
          >
            لا إشعارات — كل شيء هادئ.
          </Text>
        ) : (
          groups.map((group) => {
            const rule = activeRules.find((r) => r.channelId === group.channelId);
            return (
              <View key={group.channelId} style={styles.group}>
                <View style={styles.headRow}>
                  <Text
                    style={[
                      typography.titleSmall,
                      { color: colors.onSurface, fontFamily },
                    ]}
                  >
                    {group.labelAr}
                  </Text>
                  {group.unread > 0 ? (
                    <View
                      style={[styles.count, { backgroundColor: colors.primary }]}
                    >
                      <Text
                        style={[
                          typography.labelSmall,
                          { color: colors.onPrimary, fontFamily },
                        ]}
                      >
                        {group.unread}
                      </Text>
                    </View>
                  ) : null}
                </View>
                <Toggle
                  label="وضع هادئ"
                  value={!!rule?.quiet}
                  onValueChange={(next) => setRule(group.channelId, 'quiet', next)}
                  accessibilityLabel={`وضع هادئ لقناة ${group.labelAr}`}
                />
                <Toggle
                  label="ملخص صباحي"
                  value={!!rule?.digest}
                  onValueChange={(next) => setRule(group.channelId, 'digest', next)}
                  accessibilityLabel={`ملخص صباحي لقناة ${group.labelAr}`}
                />
                {group.items.map((item) => (
                  <Pressable
                    key={item.id}
                    accessibilityRole="button"
                    accessibilityLabel={item.title}
                    onPress={() => onOpenItem?.(item)}
                    style={[
                      styles.row,
                      petalRadiusCustom(18, 8, isRTL),
                      {
                        borderColor:
                          item.importance === 'urgent'
                            ? colors.seedDot
                            : colors.outlineVariant,
                        opacity: item.read ? 0.58 : 1,
                      },
                    ]}
                  >
                    <SeedDot size={7} />
                    <View style={styles.rowText}>
                      <Text
                        style={[
                          typography.labelLarge,
                          { color: colors.onSurface, fontFamily },
                        ]}
                      >
                        {item.title}
                      </Text>
                      {item.body ? (
                        <Text
                          style={[
                            typography.bodySmall,
                            { color: colors.onSurfaceVariant, fontFamily },
                          ]}
                        >
                          {item.body}
                        </Text>
                      ) : null}
                    </View>
                    {item.atLabel ? (
                      <Text
                        style={[
                          typography.labelSmall,
                          { color: colors.onSurfaceVariant, fontFamily },
                        ]}
                      >
                        {item.atLabel}
                      </Text>
                    ) : null}
                  </Pressable>
                ))}
              </View>
            );
          })
        )}
      </View>
    </SukoonGlassSurface>
  );
}

/* --------------------------------------------------- multi live island */

export type SukoonMultiLiveKind = 'media' | 'call' | 'delivery' | 'workout';

export interface SukoonMultiLiveActivity {
  id: string;
  kind: SukoonMultiLiveKind;
  title: string;
  detail?: string;
  progress?: number;
  learnedScore?: number;
}

export const SUKOON_MULTI_LIVE_BASE: Record<SukoonMultiLiveKind, number> = {
  call: 100, delivery: 70, workout: 50, media: 30,
};

export const SUKOON_MULTI_LIVE_LABEL_AR: Record<SukoonMultiLiveKind, string> = {
  media: 'وسائط', call: 'مكالمة', delivery: 'توصيل', workout: 'تمرين',
};

export function sukoonMultiLivePriority(
  activity: SukoonMultiLiveActivity,
  boost = 0,
): number {
  const learned = Math.min(1, Math.max(0, activity.learnedScore ?? 0));
  return SUKOON_MULTI_LIVE_BASE[activity.kind] + learned * 40 + boost;
}

export function sortSukoonMultiLive(
  activities: SukoonMultiLiveActivity[],
  boosts: Record<string, number> = {},
): SukoonMultiLiveActivity[] {
  return [...activities].sort(
    (a, b) =>
      sukoonMultiLivePriority(b, boosts[b.id] ?? 0) -
      sukoonMultiLivePriority(a, boosts[a.id] ?? 0),
  );
}

export interface SukoonMultiLiveIslandProps {
  activities: SukoonMultiLiveActivity[];
  onSelect?: (activity: SukoonMultiLiveActivity) => void;
  style?: ViewStyle;
  testID?: string;
}

export function SukoonMultiLiveIsland({
  activities,
  onSelect,
  style,
  testID,
}: SukoonMultiLiveIslandProps) {
  const { typography, fontFamily, isRTL } = useSukoonTheme();
  const [boosts, setBoosts] = useState<Record<string, number>>({});
  const ordered = useMemo(
    () => sortSukoonMultiLive(activities, boosts),
    [activities, boosts],
  );
  if (ordered.length === 0) return null;

  const select = (activity: SukoonMultiLiveActivity) => {
    setBoosts((prev) => ({
      ...prev,
      [activity.id]: Math.min(40, (prev[activity.id] ?? 0) + 8),
    }));
    onSelect?.(activity);
  };

  return (
    <View
      testID={testID}
      accessibilityLabel="جزيرة حية متعددة"
      style={[styles.multiIsland, petalRadiusCustom(32, 14, isRTL), style]}
    >
      {ordered.map((activity, index) => {
        const isPrimary = index === 0;
        return (
          <Pressable
            key={activity.id}
            accessibilityRole="button"
            accessibilityLabel={`${SUKOON_MULTI_LIVE_LABEL_AR[activity.kind]}: ${activity.title}`}
            onPress={() => select(activity)}
            style={[
              styles.multiRow,
              petalRadiusCustom(20, 9, isRTL),
              isPrimary ? styles.multiRowPrimary : null,
            ]}
          >
            <View style={styles.headRow}>
              <SeedDot size={8} />
              <View style={styles.rowText}>
                <Text
                  style={[
                    isPrimary ? typography.titleSmall : typography.labelLarge,
                    styles.islandInk,
                    { fontFamily },
                  ]}
                >
                  {activity.title}
                </Text>
                {activity.detail ? (
                  <Text
                    style={[typography.bodySmall, styles.islandSub, { fontFamily }]}
                  >
                    {activity.detail}
                  </Text>
                ) : null}
              </View>
              <Text
                style={[
                  typography.labelSmall,
                  { color: sukoonGlass.colors.dark.seed, fontFamily },
                ]}
              >
                {SUKOON_MULTI_LIVE_LABEL_AR[activity.kind]}
              </Text>
            </View>
            {activity.progress !== undefined ? (
              <View style={styles.track}>
                <View
                  style={[
                    styles.trackFill,
                    {
                      width: `${Math.round(
                        Math.min(1, Math.max(0, activity.progress)) * 100,
                      )}%`,
                    },
                  ]}
                />
              </View>
            ) : null}
          </Pressable>
        );
      })}
      <Text style={[typography.labelSmall, styles.islandSub, { fontFamily }]}>
        الأولوية متعلَّمة: اضغط أي نشاط ليتقدّم في المرات الجاية.
      </Text>
    </View>
  );
}

const styles = StyleSheet.create({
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
    backgroundColor: sukoonIsland.colors.background,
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
  islandInk: { color: sukoonIsland.colors.ink },
  islandSub: { color: sukoonIsland.colors.sub },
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
    backgroundColor: sukoonIsland.colors.background,
    borderWidth: 1,
    borderColor: sukoonIsland.colors.edge,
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
    backgroundColor: sukoonGlass.colors.dark.seed,
  },
});
