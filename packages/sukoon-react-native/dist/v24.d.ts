/**
 * Sukoon v24 React Native parity — delivery-time prediction, evening summary,
 * island quick replies, skip learning and live-activity share links.
 * Calm frosted glass, black island, petal corners, gold seed,
 * Arabic RTL, NO glow.
 *
 * Pure TypeScript, zero imports — the same decision math as Flutter
 * v24 and the web twin (`src/react/v24.ts` there):
 *  - Delivery prediction: per-channel open-hour histograms with
 *    decay predict the calmest window to deliver; urgent is never
 *    held, quiet hours always respected.
 *  - Evening summary: done today / tomorrow preview / unread digest
 *    with an Arabic headline and spoken text.
 *  - Quick replies: learned ranking of suggested island replies.
 *  - Skip learning: skip/complete/like penalties re-rank playlists.
 *  - Live share links: encode/parse delivery, workout and cooking
 *    live activities with expiry.
 *
 * Honest note: this module decides and formats; it does not request
 * notification permission, schedule anything, or play audio.
 */
export interface SukoonChannelOpenStats {
    channelId: string;
    /** 24 buckets, decayed open counts per local hour. */
    openByHour: number[];
    dismissByHour: number[];
    totalOpens: number;
    totalDismisses: number;
}
export declare function sukoonEmptyChannelStats(channelId: string): SukoonChannelOpenStats;
export declare function sukoonRecordOpen(stats: SukoonChannelOpenStats, hour: number, daysAgo?: number): SukoonChannelOpenStats;
export declare function sukoonRecordDismiss(stats: SukoonChannelOpenStats, hour: number, daysAgo?: number): SukoonChannelOpenStats;
export interface SukoonDeliveryWindow {
    startHour: number;
    endHour: number;
    /** 0..1 how sure the prediction is. */
    confidence: number;
    reasonAr: string;
}
/** Best 2-hour window by opens minus dismisses, outside quiet hours. */
export declare function sukoonPredictBestWindow(stats: SukoonChannelOpenStats, quietStartHour?: number, quietEndHour?: number): SukoonDeliveryWindow;
export type SukoonDeliveryTiming = 'now' | 'hold' | 'digest';
export interface SukoonDeliveryDecisionV24 {
    timing: SukoonDeliveryTiming;
    deliverAtHour: number;
    reasonAr: string;
}
export declare function sukoonDecideDeliveryTiming(stats: SukoonChannelOpenStats, nowHour: number, urgent: boolean, quietStartHour?: number, quietEndHour?: number): SukoonDeliveryDecisionV24;
export interface SukoonEveningSummaryInput {
    doneToday: string[];
    tomorrow: string[];
    unreadByChannel: Record<string, number>;
    windDownAr?: string;
}
export interface SukoonEveningSummary {
    headlineAr: string;
    spokenAr: string;
    unreadTotal: number;
    calmScore: number;
}
export declare function sukoonBuildEveningSummary(input: SukoonEveningSummaryInput): SukoonEveningSummary;
export interface SukoonQuickReplyStats {
    text: string;
    chosen: number;
    shown: number;
}
export declare function sukoonRankQuickReplies(candidates: string[], stats: SukoonQuickReplyStats[]): string[];
export declare const SUKOON_QUICK_REPLIES_AR: string[];
export interface SukoonSkipStats {
    trackId: string;
    skips: number;
    completes: number;
    likes: number;
}
export declare function sukoonSkipPenalty(stats: SukoonSkipStats): number;
export declare function sukoonRerankBySkips<T extends {
    id: string;
}>(tracks: T[], stats: SukoonSkipStats[]): T[];
export type SukoonLiveKindV24 = 'delivery' | 'workout' | 'cooking';
export interface SukoonLiveSharePayload {
    kind: SukoonLiveKindV24;
    titleAr: string;
    progress: number;
    etaMinutes?: number;
    expiresAt: number;
}
export declare function sukoonEncodeLiveShareLink(payload: SukoonLiveSharePayload, base?: string): string;
export declare function sukoonParseLiveShareLink(url: string, now?: number): SukoonLiveSharePayload | null;
