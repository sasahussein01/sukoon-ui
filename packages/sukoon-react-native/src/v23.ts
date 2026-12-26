/**
 * Sukoon v23 React Native parity — smart notification rules engine, morning
 * digest, synced lyrics (LRC) and live-activity priority. Calm
 * frosted glass, black island, petal corners, gold seed, Arabic RTL,
 * NO glow.
 *
 * v22 shipped the studio, grouping and a one-line morning summary.
 * v23 is the decision layer underneath, as pure TypeScript with zero
 * imports — the same math as Flutter v23 and the web twin
 * (`src/react/v23.ts` there), so a rule written on one platform decides
 * identically on the others:
 *
 *  - Rules: ordered first-match rules (channel / app / keyword /
 *    importance floor / time window / weekday) deciding deliver /
 *    quiet / digest / suppress, with urgent VIP bypass.
 *  - Morning digest: counts by decision and channel, a calm score,
 *    Arabic + English headlines, and the highlights worth opening.
 *  - Synced lyrics: LRC parsing (multi-timestamp lines, [offset:],
 *    metadata), binary-search active line, per-line progress and a
 *    past/active/upcoming window for karaoke-style rendering.
 *  - Live priority: base kind weight + learned score + pin +
 *    expiring-soon urgency − staleness, expired activities last.
 *
 * Honest note: this module decides and sorts; it does not request
 * notification permission, schedule anything, or play audio. Wire
 * the decisions into your own notifications / player setup.
 */

/* ------------------------------------------------- smart rules */

export type SukoonRuleImportance = 'low' | 'default' | 'high' | 'urgent';

export const SUKOON_RULE_IMPORTANCE_WEIGHT: Record<SukoonRuleImportance, number> = {
  low: 0, default: 1, high: 2, urgent: 3,
};

/** What the system should do with a notification. */
export type SukoonDeliveryAction = 'deliver' | 'quiet' | 'digest' | 'suppress';

export const SUKOON_DELIVERY_ACTION_LABEL_AR: Record<SukoonDeliveryAction, string> = {
  deliver: 'يوصلك دلوقتي',
  quiet: 'يوصل بهدوء',
  digest: 'يستنى ملخص الصباح',
  suppress: 'يتكتم خالص',
};

export interface SukoonIncomingNotification {
  id: string;
  appName: string;
  channelId: string;
  title: string;
  body?: string;
  importance: SukoonRuleImportance;
  /** Epoch milliseconds when it arrived. */
  receivedAt: number;
  read?: boolean;
}

/**
 * One ordered rule. Every matcher that is set must match; the first
 * matching enabled rule wins, so put specific rules before broad
 * ones. A rule with no matchers matches everything (a catch-all).
 */
export interface SukoonSmartRule {
  id: string;
  action: SukoonDeliveryAction;
  /** Only this channel. */
  channelId?: string;
  /** Only this app (exact name). */
  appName?: string;
  /** Any of these, case-insensitive substring of title + body. */
  keywords?: string[];
  /** Only at or above this importance. */
  minImportance?: SukoonRuleImportance;
  /** Only at or below this importance (e.g. digest the low stuff). */
  maxImportance?: SukoonRuleImportance;
  /**
   * Active window in minutes from midnight, local time. Wraps past
   * midnight when start > end (23:00 → 07:00). Equal start/end
   * disables the window (rule always active), mirroring Flutter.
   */
  windowStartMinute?: number;
  windowEndMinute?: number;
  /** Active weekdays, JS convention: 0 = Sunday … 6 = Saturday. */
  days?: number[];
  /**
   * Urgent notifications bypass quiet/digest/suppress and deliver
   * anyway. Default true — a call should never wait for a digest.
   * Set false only for rules that must hold even against urgent.
   */
  vipBypass?: boolean;
  /** Default true. Disabled rules are skipped, not deleted. */
  enabled?: boolean;
}

export interface SukoonRuleDecision {
  action: SukoonDeliveryAction;
  /** Winning rule id, or null when no rule matched (deliver). */
  ruleId: string | null;
  /** True when an urgent item bypassed a holding rule. */
  vipBypassed: boolean;
  reasonAr: string;
  reasonEn: string;
}

/** Is `minute` (0–1439) inside a possibly midnight-wrapping window? */
export function sukoonMinuteInWindow(
  minute: number,
  startMinute: number,
  endMinute: number,
): boolean {
  const m = ((minute % 1440) + 1440) % 1440;
  const start = ((startMinute % 1440) + 1440) % 1440;
  const end = ((endMinute % 1440) + 1440) % 1440;
  if (start === end) return false; // disabled window
  return start < end ? m >= start && m < end : m >= start || m < end;
}

function ruleMatches(
  rule: SukoonSmartRule,
  item: SukoonIncomingNotification,
  at: Date,
): boolean {
  if (rule.enabled === false) return false;
  if (rule.channelId !== undefined && rule.channelId !== item.channelId) return false;
  if (rule.appName !== undefined && rule.appName !== item.appName) return false;
  if (
    rule.minImportance !== undefined &&
    SUKOON_RULE_IMPORTANCE_WEIGHT[item.importance] <
      SUKOON_RULE_IMPORTANCE_WEIGHT[rule.minImportance]
  ) {
    return false;
  }
  if (
    rule.maxImportance !== undefined &&
    SUKOON_RULE_IMPORTANCE_WEIGHT[item.importance] >
      SUKOON_RULE_IMPORTANCE_WEIGHT[rule.maxImportance]
  ) {
    return false;
  }
  if (rule.keywords !== undefined && rule.keywords.length > 0) {
    const haystack = `${item.title}\n${item.body ?? ''}`.toLowerCase();
    const hit = rule.keywords.some((k) => k.trim() !== '' && haystack.includes(k.toLowerCase()));
    if (!hit) return false;
  }
  if (rule.windowStartMinute !== undefined && rule.windowEndMinute !== undefined) {
    const minute = at.getHours() * 60 + at.getMinutes();
    if (
      rule.windowStartMinute !== rule.windowEndMinute &&
      !sukoonMinuteInWindow(minute, rule.windowStartMinute, rule.windowEndMinute)
    ) {
      return false;
    }
  }
  if (rule.days !== undefined && rule.days.length > 0 && !rule.days.includes(at.getDay())) {
    return false;
  }
  return true;
}

/**
 * Decide one notification against ordered rules. `at` defaults to
 * the notification's own arrival time, so replaying history gives
 * the same decisions it gave live.
 */
export function evaluateSukoonSmartRules(
  item: SukoonIncomingNotification,
  rules: SukoonSmartRule[],
  at: Date = new Date(item.receivedAt),
): SukoonRuleDecision {
  for (const rule of rules) {
    if (!ruleMatches(rule, item, at)) continue;
    if (
      rule.action !== 'deliver' &&
      item.importance === 'urgent' &&
      rule.vipBypass !== false
    ) {
      return {
        action: 'deliver',
        ruleId: rule.id,
        vipBypassed: true,
        reasonAr: 'عاجل — عدّى قاعدة الهدوء ووصل دلوقتي.',
        reasonEn: 'Urgent — bypassed the holding rule and delivered now.',
      };
    }
    return {
      action: rule.action,
      ruleId: rule.id,
      vipBypassed: false,
      reasonAr: `قاعدة «${rule.id}»: ${SUKOON_DELIVERY_ACTION_LABEL_AR[rule.action]}.`,
      reasonEn: `Rule "${rule.id}": ${rule.action}.`,
    };
  }
  return {
    action: 'deliver',
    ruleId: null,
    vipBypassed: false,
    reasonAr: 'مفيش قاعدة منطبقة — يوصل عادي.',
    reasonEn: 'No rule matched — delivered normally.',
  };
}

/** Split a batch by decision, keeping each item's reason attached. */
export function partitionSukoonByDecision(
  items: SukoonIncomingNotification[],
  rules: SukoonSmartRule[],
): Record<SukoonDeliveryAction, { item: SukoonIncomingNotification; decision: SukoonRuleDecision }[]> {
  const out: Record<
    SukoonDeliveryAction,
    { item: SukoonIncomingNotification; decision: SukoonRuleDecision }[]
  > = { deliver: [], quiet: [], digest: [], suppress: [] };
  for (const item of items) {
    const decision = evaluateSukoonSmartRules(item, rules);
    out[decision.action].push({ item, decision });
  }
  return out;
}

/**
 * The calm defaults: offers wait for the morning, messages go quiet
 * at night, calls always ring. Copy and edit — order matters.
 */
export function sukoonDefaultSmartRules(): SukoonSmartRule[] {
  return [
    { id: 'calls-always', channelId: 'calls', action: 'deliver' },
    { id: 'promo-to-digest', channelId: 'promo', action: 'digest' },
    {
      id: 'night-quiet-messages',
      channelId: 'messages',
      action: 'quiet',
      windowStartMinute: 23 * 60,
      windowEndMinute: 7 * 60,
    },
    {
      id: 'night-quiet-health',
      channelId: 'health',
      action: 'quiet',
      windowStartMinute: 23 * 60,
      windowEndMinute: 7 * 60,
    },
  ];
}

/* ------------------------------------------------ morning digest */

export interface SukoonDigestChannelCount {
  channelId: string;
  total: number;
  unread: number;
  urgent: number;
}

export interface SukoonMorningDigest {
  total: number;
  unread: number;
  urgent: number;
  delivered: number;
  quieted: number;
  heldForDigest: number;
  suppressed: number;
  vipBypassed: number;
  /**
   * 0–100, higher is calmer: starts at 100, −12 per unread urgent,
   * −2 per other unread, −1 per digest-held item, clamped.
   */
  calmScore: number;
  headlineAr: string;
  headlineEn: string;
  channels: SukoonDigestChannelCount[];
  /** Up to `maxHighlights` titles: unread urgent first, then unread. */
  highlights: string[];
}

export interface SukoonMorningDigestOptions {
  maxHighlights?: number;
}

/**
 * Build the morning summary over last night's notifications and the
 * same rules that decided them live — counts therefore always agree
 * with what the user actually experienced.
 */
export function buildSukoonMorningDigest(
  items: SukoonIncomingNotification[],
  rules: SukoonSmartRule[] = sukoonDefaultSmartRules(),
  options: SukoonMorningDigestOptions = {},
): SukoonMorningDigest {
  const maxHighlights = Math.max(0, options.maxHighlights ?? 3);
  const byChannel = new Map<string, SukoonDigestChannelCount>();
  let unread = 0;
  let urgent = 0;
  let delivered = 0;
  let quieted = 0;
  let heldForDigest = 0;
  let suppressed = 0;
  let vipBypassed = 0;

  for (const item of items) {
    const decision = evaluateSukoonSmartRules(item, rules);
    if (decision.action === 'deliver') delivered += 1;
    else if (decision.action === 'quiet') quieted += 1;
    else if (decision.action === 'digest') heldForDigest += 1;
    else suppressed += 1;
    if (decision.vipBypassed) vipBypassed += 1;
    if (!item.read) {
      unread += 1;
      if (item.importance === 'urgent') urgent += 1;
    }
    const count = byChannel.get(item.channelId) ?? {
      channelId: item.channelId, total: 0, unread: 0, urgent: 0,
    };
    count.total += 1;
    if (!item.read) count.unread += 1;
    if (!item.read && item.importance === 'urgent') count.urgent += 1;
    byChannel.set(item.channelId, count);
  }

  const channels = [...byChannel.values()].sort(
    (a, b) => b.urgent - a.urgent || b.unread - a.unread || b.total - a.total,
  );

  const ranked = [...items]
    .filter((i) => !i.read)
    .sort(
      (a, b) =>
        SUKOON_RULE_IMPORTANCE_WEIGHT[b.importance] -
          SUKOON_RULE_IMPORTANCE_WEIGHT[a.importance] ||
        b.receivedAt - a.receivedAt,
    );
  const highlights = ranked.slice(0, maxHighlights).map((i) => `${i.appName}: ${i.title}`);

  const calmScore = Math.max(
    0,
    Math.min(100, 100 - urgent * 12 - (unread - urgent) * 2 - heldForDigest),
  );

  const headlineAr =
    items.length === 0
      ? 'صباح هادئ — مفيش إشعارات جديدة.'
      : urgent > 0
        ? `صباحك هادئ، وعندك ${urgent} إشعار عاجل يستحق نظرة أولى.`
        : heldForDigest > 0
          ? `صباحك هادئ — ${heldForDigest} إشعار استنّى الملخص، و${unread} جديد مجمّع بلا إزعاج.`
          : `صباحك هادئ — ${unread} إشعار جديد مجمّع بهدوء، بلا إزعاج.`;
  const headlineEn =
    items.length === 0
      ? 'A calm morning — no new notifications.'
      : urgent > 0
        ? `A calm morning, with ${urgent} urgent item${urgent === 1 ? '' : 's'} worth a first look.`
        : heldForDigest > 0
          ? `A calm morning — ${heldForDigest} held for this summary, ${unread} new, grouped quietly.`
          : `A calm morning — ${unread} new, grouped quietly.`;

  return {
    total: items.length,
    unread,
    urgent,
    delivered,
    quieted,
    heldForDigest,
    suppressed,
    vipBypassed,
    calmScore,
    headlineAr,
    headlineEn,
    channels,
    highlights,
  };
}

/* ------------------------------------------------- synced lyrics */

export interface SukoonLyricLineV23 {
  startMs: number;
  /** Next line's start, or the track end for the last line. */
  endMs: number;
  text: string;
}

export interface SukoonParsedLyrics {
  lines: SukoonLyricLineV23[];
  /** From `[offset:]` in the file; add to playback position. */
  offsetMs: number;
  title?: string;
  artist?: string;
}

const LRC_TIME = /\[(\d{1,3}):(\d{1,2})(?:[.:](\d{1,3}))?\]/g;
const LRC_META = /^\[(ti|ar|offset):([^\]]*)\]\s*$/i;

/**
 * Parse LRC synced lyrics. Handles multi-timestamp lines
 * (`[00:10.00][01:20.00]chorus`), `[offset:±ms]`, `[ti:]`/`[ar:]`
 * metadata, unsorted input and blank-text lines (kept as
 * instrumental gaps). Lines come back sorted with `endMs` filled
 * from the next line; the last line ends 5s after it starts unless
 * `durationMs` says otherwise.
 */
export function parseSukoonLrc(lrc: string, durationMs?: number): SukoonParsedLyrics {
  const raw: { startMs: number; text: string }[] = [];
  let offsetMs = 0;
  let title: string | undefined;
  let artist: string | undefined;

  for (const row of lrc.split(/\r?\n/)) {
    const meta = LRC_META.exec(row.trim());
    if (meta) {
      const key = (meta[1] ?? '').toLowerCase();
      const value = (meta[2] ?? '').trim();
      if (key === 'ti') title = value;
      else if (key === 'ar') artist = value;
      else if (key === 'offset') {
        const parsed = Number.parseInt(value, 10);
        if (Number.isFinite(parsed)) offsetMs = parsed;
      }
      continue;
    }
    const stamps: number[] = [];
    let match: RegExpExecArray | null;
    LRC_TIME.lastIndex = 0;
    while ((match = LRC_TIME.exec(row)) !== null) {
      const minutes = Number.parseInt(match[1] ?? '0', 10);
      const seconds = Number.parseInt(match[2] ?? '0', 10);
      const fraction = (match[3] ?? '0').padEnd(3, '0');
      stamps.push(minutes * 60000 + seconds * 1000 + Number.parseInt(fraction, 10));
    }
    if (stamps.length === 0) continue;
    const text = row.replace(LRC_TIME, '').trim();
    for (const startMs of stamps) raw.push({ startMs, text });
  }

  raw.sort((a, b) => a.startMs - b.startMs);
  const lines: SukoonLyricLineV23[] = raw.map((line, i) => {
    const next = raw[i + 1];
    const endMs = next
      ? next.startMs
      : Math.max(line.startMs + 5000, durationMs ?? 0);
    return { startMs: line.startMs, endMs, text: line.text };
  });

  const parsed: SukoonParsedLyrics = { lines, offsetMs };
  if (title !== undefined) parsed.title = title;
  if (artist !== undefined) parsed.artist = artist;
  return parsed;
}

/**
 * Index of the line singing at `positionMs` (binary search), or −1
 * before the first line. Pass the file's `offsetMs` so a shifted
 * lyric sheet still lands on the beat.
 */
export function sukoonActiveLyricIndex(
  lines: SukoonLyricLineV23[],
  positionMs: number,
  offsetMs = 0,
): number {
  const at = positionMs + offsetMs;
  let lo = 0;
  let hi = lines.length - 1;
  let answer = -1;
  while (lo <= hi) {
    const mid = (lo + hi) >> 1;
    const line = lines[mid];
    if (line !== undefined && line.startMs <= at) {
      answer = mid;
      lo = mid + 1;
    } else {
      hi = mid - 1;
    }
  }
  return answer;
}

/** 0–1 progress through one line, for a hairline or word fill. */
export function sukoonLyricProgress(
  lines: SukoonLyricLineV23[],
  index: number,
  positionMs: number,
  offsetMs = 0,
): number {
  const line = lines[index];
  if (line === undefined) return 0;
  const span = line.endMs - line.startMs;
  if (span <= 0) return 1;
  const done = (positionMs + offsetMs - line.startMs) / span;
  return Math.min(1, Math.max(0, done));
}

export type SukoonLyricLineState = 'past' | 'active' | 'upcoming';

export interface SukoonLyricWindowEntry {
  index: number;
  line: SukoonLyricLineV23;
  state: SukoonLyricLineState;
}

/**
 * The lines around the active one (`radius` each side), tagged
 * past/active/upcoming — render the active line large and inked,
 * the rest calm. Before the first line, the window opens at 0.
 */
export function sukoonLyricWindow(
  lines: SukoonLyricLineV23[],
  positionMs: number,
  radius = 2,
  offsetMs = 0,
): SukoonLyricWindowEntry[] {
  if (lines.length === 0) return [];
  const active = sukoonActiveLyricIndex(lines, positionMs, offsetMs);
  const center = Math.max(0, active);
  const from = Math.max(0, center - radius);
  const to = Math.min(lines.length - 1, center + radius);
  const out: SukoonLyricWindowEntry[] = [];
  for (let i = from; i <= to; i += 1) {
    const line = lines[i];
    if (line === undefined) continue;
    out.push({
      index: i,
      line,
      state: i === active ? 'active' : i < active ? 'past' : 'upcoming',
    });
  }
  return out;
}

/** Original sample lines (demo only — bring your own licensed lyrics). */
export const SUKOON_SAMPLE_LRC_AR = [
  '[ti:ليلة هادية]',
  '[ar:سكون]',
  '[00:00.00]الليل هادي والبذرة الدهب بتنور',
  '[00:04.50]على جزيرة سودا والدنيا سكون',
  '[00:09.00]كل إشعار يستنى دوره بهدوء',
  '[00:13.50]والصبح ييجي بملخص حنون',
].join('\n');

/* -------------------------------------------- live priority v23 */

export type SukoonLiveKindV23 =
  | 'call' | 'delivery' | 'navigation' | 'timer' | 'workout' | 'media';

export const SUKOON_LIVE_LABEL_AR_V23: Record<SukoonLiveKindV23, string> = {
  call: 'مكالمة',
  delivery: 'توصيل',
  navigation: 'ملاحة',
  timer: 'مؤقّت',
  workout: 'تمرين',
  media: 'وسائط',
};

/** Base urgency per kind — a live call always outranks playback. */
export const SUKOON_LIVE_BASE_V23: Record<SukoonLiveKindV23, number> = {
  call: 100,
  delivery: 70,
  navigation: 65,
  timer: 60,
  workout: 50,
  media: 30,
};

export interface SukoonLiveActivityV23 {
  id: string;
  kind: SukoonLiveKindV23;
  title: string;
  detail?: string;
  /** 0–1 progress (delivery/workout/media); omit for call. */
  progress?: number;
  /** Learned affinity 0–1 from past opens/completions. */
  learnedScore?: number;
  /** User pinned it to the island: +60, still below a live call. */
  pinned?: boolean;
  /** Epoch ms of the last state update; staleness decays priority. */
  updatedAtMs?: number;
  /** Epoch ms when it stops being true (ETA, timer end). */
  expiresAtMs?: number;
}

/**
 * Priority score, higher wins the island:
 * base kind weight + learned×40 + pinned 60 + expiring-soon boost
 * (up to +25 inside the last 5 minutes) − staleness (1 point per
 * minute since the last update, capped at −20). Expired activities
 * score −1000 so they sink below everything live.
 */
export function sukoonLivePriorityV23(
  activity: SukoonLiveActivityV23,
  nowMs: number = Date.now(),
): number {
  if (activity.expiresAtMs !== undefined && activity.expiresAtMs <= nowMs) {
    return -1000;
  }
  const learned = Math.min(1, Math.max(0, activity.learnedScore ?? 0));
  let score = SUKOON_LIVE_BASE_V23[activity.kind] + learned * 40;
  if (activity.pinned) score += 60;
  if (activity.expiresAtMs !== undefined) {
    const minutesLeft = (activity.expiresAtMs - nowMs) / 60000;
    if (minutesLeft <= 5) score += 25 * (1 - Math.max(0, minutesLeft) / 5);
  }
  if (activity.updatedAtMs !== undefined) {
    const staleMinutes = Math.max(0, (nowMs - activity.updatedAtMs) / 60000);
    score -= Math.min(20, staleMinutes);
  }
  return score;
}

export interface SukoonLiveSortOptions {
  nowMs?: number;
  /** Drop expired activities instead of sinking them to the end. */
  dropExpired?: boolean;
}

/** Activities ordered for the island, primary first. Stable on ties. */
export function sortSukoonLiveActivitiesV23(
  activities: SukoonLiveActivityV23[],
  options: SukoonLiveSortOptions = {},
): SukoonLiveActivityV23[] {
  const nowMs = options.nowMs ?? Date.now();
  const kept = options.dropExpired
    ? activities.filter((a) => a.expiresAtMs === undefined || a.expiresAtMs > nowMs)
    : [...activities];
  return kept
    .map((activity, index) => ({
      activity,
      index,
      score: sukoonLivePriorityV23(activity, nowMs),
    }))
    .sort((a, b) => b.score - a.score || a.index - b.index)
    .map((entry) => entry.activity);
}

/** The one activity that owns the island right now, or null. */
export function sukoonPrimaryLiveActivityV23(
  activities: SukoonLiveActivityV23[],
  options: SukoonLiveSortOptions = {},
): SukoonLiveActivityV23 | null {
  const sorted = sortSukoonLiveActivitiesV23(activities, {
    ...options,
    dropExpired: true,
  });
  return sorted[0] ?? null;
}
