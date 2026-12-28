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
export type SukoonRuleImportance = 'low' | 'default' | 'high' | 'urgent';
export declare const SUKOON_RULE_IMPORTANCE_WEIGHT: Record<SukoonRuleImportance, number>;
/** What the system should do with a notification. */
export type SukoonDeliveryAction = 'deliver' | 'quiet' | 'digest' | 'suppress';
export declare const SUKOON_DELIVERY_ACTION_LABEL_AR: Record<SukoonDeliveryAction, string>;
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
export declare function sukoonMinuteInWindow(minute: number, startMinute: number, endMinute: number): boolean;
/**
 * Decide one notification against ordered rules. `at` defaults to
 * the notification's own arrival time, so replaying history gives
 * the same decisions it gave live.
 */
export declare function evaluateSukoonSmartRules(item: SukoonIncomingNotification, rules: SukoonSmartRule[], at?: Date): SukoonRuleDecision;
/** Split a batch by decision, keeping each item's reason attached. */
export declare function partitionSukoonByDecision(items: SukoonIncomingNotification[], rules: SukoonSmartRule[]): Record<SukoonDeliveryAction, {
    item: SukoonIncomingNotification;
    decision: SukoonRuleDecision;
}[]>;
/**
 * The calm defaults: offers wait for the morning, messages go quiet
 * at night, calls always ring. Copy and edit — order matters.
 */
export declare function sukoonDefaultSmartRules(): SukoonSmartRule[];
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
export declare function buildSukoonMorningDigest(items: SukoonIncomingNotification[], rules?: SukoonSmartRule[], options?: SukoonMorningDigestOptions): SukoonMorningDigest;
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
/**
 * Parse LRC synced lyrics. Handles multi-timestamp lines
 * (`[00:10.00][01:20.00]chorus`), `[offset:±ms]`, `[ti:]`/`[ar:]`
 * metadata, unsorted input and blank-text lines (kept as
 * instrumental gaps). Lines come back sorted with `endMs` filled
 * from the next line; the last line ends 5s after it starts unless
 * `durationMs` says otherwise.
 */
export declare function parseSukoonLrc(lrc: string, durationMs?: number): SukoonParsedLyrics;
/**
 * Index of the line singing at `positionMs` (binary search), or −1
 * before the first line. Pass the file's `offsetMs` so a shifted
 * lyric sheet still lands on the beat.
 */
export declare function sukoonActiveLyricIndex(lines: SukoonLyricLineV23[], positionMs: number, offsetMs?: number): number;
/** 0–1 progress through one line, for a hairline or word fill. */
export declare function sukoonLyricProgress(lines: SukoonLyricLineV23[], index: number, positionMs: number, offsetMs?: number): number;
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
export declare function sukoonLyricWindow(lines: SukoonLyricLineV23[], positionMs: number, radius?: number, offsetMs?: number): SukoonLyricWindowEntry[];
/** Original sample lines (demo only — bring your own licensed lyrics). */
export declare const SUKOON_SAMPLE_LRC_AR: string;
export type SukoonLiveKindV23 = 'call' | 'delivery' | 'navigation' | 'timer' | 'workout' | 'media';
export declare const SUKOON_LIVE_LABEL_AR_V23: Record<SukoonLiveKindV23, string>;
/** Base urgency per kind — a live call always outranks playback. */
export declare const SUKOON_LIVE_BASE_V23: Record<SukoonLiveKindV23, number>;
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
export declare function sukoonLivePriorityV23(activity: SukoonLiveActivityV23, nowMs?: number): number;
export interface SukoonLiveSortOptions {
    nowMs?: number;
    /** Drop expired activities instead of sinking them to the end. */
    dropExpired?: boolean;
}
/** Activities ordered for the island, primary first. Stable on ties. */
export declare function sortSukoonLiveActivitiesV23(activities: SukoonLiveActivityV23[], options?: SukoonLiveSortOptions): SukoonLiveActivityV23[];
/** The one activity that owns the island right now, or null. */
export declare function sukoonPrimaryLiveActivityV23(activities: SukoonLiveActivityV23[], options?: SukoonLiveSortOptions): SukoonLiveActivityV23 | null;
