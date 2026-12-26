import { useMemo, useState } from 'react';

/**
 * Sukoon v22 web parity — notification studio + smart notification
 * center + multi live island. Calm frosted glass, black island,
 * petal corners, gold seed, Arabic RTL, NO glow.
 *
 * Studio: edit title/body/channel/importance/kind, see a live glass
 * preview, and copy generated code for Flutter / Android (Kotlin) /
 * iOS (Swift) / Web from the same draft — one notification, four
 * platforms, identical wording.
 *
 * Smart center: notifications auto-group by channel (urgent first),
 * a calm morning summary on top, and per-channel quiet/digest rules.
 * Grouping/summary are pure exported helpers — persist rules wherever
 * you like; nothing leaves the device.
 *
 * Multi live island: media + call + delivery + workout at once in one
 * black island. Order = base kind weight + a learned score (0..1)
 * you feed back from taps/opens; tapping a row here boosts it locally
 * to show the learning loop. Deterministic, no network.
 */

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

/** Double-quoted literal safe for Dart/Kotlin/Swift/JS ($ escaped for Dart/Kotlin). */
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

/* --------------------------------------------------- notification studio */

export interface SukoonNotificationStudioProps {
  /** Controlled draft; omit for internal state seeded by `initial`. */
  value?: SukoonNotificationDraft;
  initial?: SukoonNotificationDraft;
  onChange?: (draft: SukoonNotificationDraft) => void;
  channels?: SukoonNotificationChannel[];
  /** Called after a successful copy (or when clipboard is unavailable). */
  onCopyCode?: (platform: SukoonNotificationCodePlatform, code: string) => void;
  className?: string;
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
  onCopyCode,
  className,
}: SukoonNotificationStudioProps) {
  const [inner, setInner] = useState<SukoonNotificationDraft>(initial);
  const [platform, setPlatform] = useState<SukoonNotificationCodePlatform>('flutter');
  const [copied, setCopied] = useState(false);
  const draft = value ?? inner;
  const code = useMemo(
    () => sukoonNotificationCode(draft, platform),
    [draft, platform],
  );
  const channelLabel =
    channels.find((c) => c.id === draft.channelId)?.labelAr ?? draft.channelId;

  const update = (patch: Partial<SukoonNotificationDraft>) => {
    const next = { ...draft, ...patch };
    if (!value) setInner(next);
    onChange?.(next);
  };

  const copy = async () => {
    try {
      await navigator.clipboard.writeText(code);
      setCopied(true);
    } catch {
      setCopied(false);
    }
    onCopyCode?.(platform, code);
  };

  return (
    <section
      className={['sk-notif-studio', className].filter(Boolean).join(' ')}
      aria-label="استوديو الإشعارات"
    >
      <header className="sk-notif-studio__head">
        <span className="sk-notif-seed" aria-hidden="true" />
        <h3>استوديو الإشعارات</h3>
        <span className="sk-notif-studio__badge">v22</span>
      </header>

      <div className="sk-notif-studio__grid">
        <div className="sk-notif-studio__editor">
          <label className="sk-notif-field">
            <span>العنوان</span>
            <input
              value={draft.title}
              onChange={(e) => update({ title: e.target.value })}
              placeholder="عنوان الإشعار"
            />
          </label>
          <label className="sk-notif-field">
            <span>النص</span>
            <textarea
              value={draft.body}
              rows={3}
              onChange={(e) => update({ body: e.target.value })}
              placeholder="نص الإشعار بهدوء ووضوح…"
            />
          </label>
          <label className="sk-notif-field">
            <span>القناة</span>
            <select
              value={draft.channelId}
              onChange={(e) => update({ channelId: e.target.value })}
            >
              {channels.map((c) => (
                <option key={c.id} value={c.id}>{c.labelAr}</option>
              ))}
            </select>
          </label>
          <div className="sk-notif-field">
            <span>الأهمية</span>
            <div className="sk-notif-chips" role="radiogroup" aria-label="الأهمية">
              {IMPORTANCE_OPTIONS.map((imp) => (
                <button
                  key={imp}
                  type="button"
                  role="radio"
                  aria-checked={draft.importance === imp}
                  className={
                    'sk-notif-chip' +
                    (draft.importance === imp ? ' is-active' : '')
                  }
                  onClick={() => update({ importance: imp })}
                >
                  {SUKOON_IMPORTANCE_LABEL_AR[imp]}
                </button>
              ))}
            </div>
          </div>
          <div className="sk-notif-field">
            <span>النوع</span>
            <div className="sk-notif-chips" role="radiogroup" aria-label="النوع">
              {KIND_OPTIONS.map((kind) => (
                <button
                  key={kind}
                  type="button"
                  role="radio"
                  aria-checked={draft.kind === kind}
                  className={
                    'sk-notif-chip' + (draft.kind === kind ? ' is-active' : '')
                  }
                  onClick={() => update({ kind })}
                >
                  {SUKOON_NOTIFICATION_KIND_LABEL_AR[kind]}
                </button>
              ))}
            </div>
          </div>
        </div>

        <div className="sk-notif-studio__preview" aria-label="معاينة">
          <div className="sk-notif-island" aria-hidden="true">
            <span className="sk-notif-seed" />
            <span>{draft.title || 'إشعار جديد'}</span>
            <span className="sk-notif-island__meta">
              {SUKOON_IMPORTANCE_LABEL_AR[draft.importance]}
            </span>
          </div>
          <article
            className={
              'sk-notif-card' +
              (draft.importance === 'urgent' ? ' is-urgent' : '')
            }
          >
            <header>
              <span className="sk-notif-seed" aria-hidden="true" />
              <span>{channelLabel}</span>
              <span>· {SUKOON_NOTIFICATION_KIND_LABEL_AR[draft.kind]}</span>
              <time>الآن</time>
            </header>
            <strong>{draft.title || 'بدون عنوان'}</strong>
            <p>{draft.body || 'بدون نص'}</p>
          </article>
        </div>
      </div>

      <div className="sk-notif-code">
        <div className="sk-notif-code__tabs" role="tablist" aria-label="منصة الكود">
          {PLATFORMS.map((p) => (
            <button
              key={p}
              type="button"
              role="tab"
              aria-selected={platform === p}
              className={
                'sk-notif-code__tab' + (platform === p ? ' is-active' : '')
              }
              onClick={() => { setPlatform(p); setCopied(false); }}
            >
              {SUKOON_CODE_PLATFORM_LABEL[p]}
            </button>
          ))}
          <button type="button" className="sk-notif-code__copy" onClick={copy}>
            {copied ? 'تم النسخ ✓' : 'نسخ الكود'}
          </button>
        </div>
        <pre dir="ltr"><code>{code}</code></pre>
      </div>
    </section>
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
  /** Display time, e.g. «قبل ساعة». */
  atLabel?: string;
  read?: boolean;
}

export interface SukoonChannelRule {
  channelId: string;
  labelAr: string;
  /** Quiet: deliver silently, no island pop. */
  quiet: boolean;
  /** Digest: hold for the morning summary instead of arriving live. */
  digest: boolean;
}

export interface SukoonNotificationGroup {
  channelId: string;
  labelAr: string;
  items: SukoonSmartNotification[];
  unread: number;
  topImportance: SukoonNotificationImportance;
}

/** Auto-group by channel; groups and items sorted urgent-first. */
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

/** Calm one-line morning summary over the same items + channel rules. */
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
  /** Controlled rules; omit for internal state seeded by `initialRules`. */
  rules?: SukoonChannelRule[];
  initialRules?: SukoonChannelRule[];
  onRuleChange?: (rules: SukoonChannelRule[]) => void;
  onOpenItem?: (item: SukoonSmartNotification) => void;
  className?: string;
}

export function SukoonSmartNotificationCenter({
  items,
  channels = SUKOON_NOTIFICATION_CHANNELS,
  rules,
  initialRules,
  onRuleChange,
  onOpenItem,
  className,
}: SukoonSmartNotificationCenterProps) {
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

  const toggleRule = (channelId: string, key: 'quiet' | 'digest') => {
    const next = activeRules.map((r) =>
      r.channelId === channelId ? { ...r, [key]: !r[key] } : r,
    );
    if (!rules) setInnerRules(next);
    onRuleChange?.(next);
  };
  const ruleOf = (channelId: string) =>
    activeRules.find((r) => r.channelId === channelId);

  return (
    <section
      className={['sk-notif-center', className].filter(Boolean).join(' ')}
      aria-label="مركز الإشعارات الذكي"
    >
      <article className="sk-notif-summary">
        <span className="sk-notif-seed" aria-hidden="true" />
        <div>
          <strong>ملخص الصباح</strong>
          <p>{summary.headlineAr}</p>
          <p className="sk-notif-summary__meta">
            {summary.unread} غير مقروء · {summary.heldForDigest} في الملخص
            · {summary.quieted} صامت
          </p>
        </div>
      </article>

      {groups.length === 0 ? (
        <p className="sk-notif-center__empty">لا إشعارات — كل شيء هادئ.</p>
      ) : (
        groups.map((group) => {
          const rule = ruleOf(group.channelId);
          return (
            <div key={group.channelId} className="sk-notif-group">
              <header className="sk-notif-group__head">
                <strong>{group.labelAr}</strong>
                {group.unread > 0 ? (
                  <span className="sk-notif-group__count">{group.unread}</span>
                ) : null}
                <span className="sk-notif-group__rules">
                  <button
                    type="button"
                    role="switch"
                    aria-checked={!!rule?.quiet}
                    aria-label={`وضع هادئ لقناة ${group.labelAr}`}
                    className={
                      'sk-notif-rule' + (rule?.quiet ? ' is-on' : '')
                    }
                    onClick={() => toggleRule(group.channelId, 'quiet')}
                  >
                    هادئ
                  </button>
                  <button
                    type="button"
                    role="switch"
                    aria-checked={!!rule?.digest}
                    aria-label={`ملخص صباحي لقناة ${group.labelAr}`}
                    className={
                      'sk-notif-rule' + (rule?.digest ? ' is-on' : '')
                    }
                    onClick={() => toggleRule(group.channelId, 'digest')}
                  >
                    ملخص
                  </button>
                </span>
              </header>
              <ul className="sk-notif-group__list">
                {group.items.map((item) => (
                  <li key={item.id}>
                    <button
                      type="button"
                      className={
                        'sk-notif-row' +
                        (item.read ? ' is-read' : '') +
                        (item.importance === 'urgent' ? ' is-urgent' : '')
                      }
                      onClick={() => onOpenItem?.(item)}
                    >
                      <span className="sk-notif-seed" aria-hidden="true" />
                      <span className="sk-notif-row__text">
                        <strong>{item.title}</strong>
                        {item.body ? <span>{item.body}</span> : null}
                      </span>
                      {item.atLabel ? <time>{item.atLabel}</time> : null}
                    </button>
                  </li>
                ))}
              </ul>
            </div>
          );
        })
      )}
    </section>
  );
}

/* --------------------------------------------------- multi live island */

export type SukoonMultiLiveKind = 'media' | 'call' | 'delivery' | 'workout';

export interface SukoonMultiLiveActivity {
  id: string;
  kind: SukoonMultiLiveKind;
  title: string;
  detail?: string;
  /** 0..1 progress (delivery/workout/media); omit for call. */
  progress?: number;
  /**
   * Learned affinity 0..1 from past opens/completions (feed it from
   * your pattern model). Higher = the island promotes it sooner.
   */
  learnedScore?: number;
}

/** Base urgency per kind — a live call always outranks playback. */
export const SUKOON_MULTI_LIVE_BASE: Record<SukoonMultiLiveKind, number> = {
  call: 100, delivery: 70, workout: 50, media: 30,
};

export const SUKOON_MULTI_LIVE_LABEL_AR: Record<SukoonMultiLiveKind, string> = {
  media: 'وسائط', call: 'مكالمة', delivery: 'توصيل', workout: 'تمرين',
};

/** Learned priority: base kind weight + up to +40 from learnedScore. */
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
  /** Fired on tap; the tapped activity also gets a local learned boost. */
  onSelect?: (activity: SukoonMultiLiveActivity) => void;
  className?: string;
}

export function SukoonMultiLiveIsland({
  activities,
  onSelect,
  className,
}: SukoonMultiLiveIslandProps) {
  const [boosts, setBoosts] = useState<Record<string, number>>({});
  const ordered = useMemo(
    () => sortSukoonMultiLive(activities, boosts),
    [activities, boosts],
  );
  if (ordered.length === 0) return null;
  const [primary, ...rest] = ordered as [
    SukoonMultiLiveActivity,
    ...SukoonMultiLiveActivity[],
  ];

  const select = (activity: SukoonMultiLiveActivity) => {
    // Learning loop, locally: each tap teaches +8 priority (cap +40).
    setBoosts((prev) => ({
      ...prev,
      [activity.id]: Math.min(40, (prev[activity.id] ?? 0) + 8),
    }));
    onSelect?.(activity);
  };

  const row = (activity: SukoonMultiLiveActivity, isPrimary: boolean) => (
    <button
      key={activity.id}
      type="button"
      className={
        'sk-multi-island__row' + (isPrimary ? ' is-primary' : '')
      }
      aria-label={`${SUKOON_MULTI_LIVE_LABEL_AR[activity.kind]}: ${activity.title}`}
      onClick={() => select(activity)}
    >
      <span className="sk-notif-seed" aria-hidden="true" />
      <span className="sk-multi-island__text">
        <strong>{activity.title}</strong>
        {activity.detail ? <span>{activity.detail}</span> : null}
      </span>
      <span className="sk-multi-island__kind">
        {SUKOON_MULTI_LIVE_LABEL_AR[activity.kind]}
      </span>
      {activity.progress !== undefined ? (
        <span className="sk-multi-island__track" aria-hidden="true">
          <span
            style={{
              width: `${Math.round(
                Math.min(1, Math.max(0, activity.progress)) * 100,
              )}%`,
            }}
          />
        </span>
      ) : null}
    </button>
  );

  return (
    <div
      className={['sk-multi-island', className].filter(Boolean).join(' ')}
      role="group"
      aria-label="جزيرة حية متعددة"
    >
      {row(primary, true)}
      {rest.map((activity) => row(activity, false))}
      <p className="sk-multi-island__note">
        الأولوية متعلَّمة: اضغط أي نشاط ليتقدّم في المرات الجاية.
      </p>
    </div>
  );
}
