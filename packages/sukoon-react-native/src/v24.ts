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

/* --------------------------------------- delivery-time prediction */

export interface SukoonChannelOpenStats {
  channelId: string;
  /** 24 buckets, decayed open counts per local hour. */
  openByHour: number[];
  dismissByHour: number[];
  totalOpens: number;
  totalDismisses: number;
}

export function sukoonEmptyChannelStats(channelId: string): SukoonChannelOpenStats {
  return {
    channelId,
    openByHour: new Array(24).fill(0),
    dismissByHour: new Array(24).fill(0),
    totalOpens: 0,
    totalDismisses: 0,
  };
}

const DECAY_PER_DAY = 0.92;

export function sukoonRecordOpen(
  stats: SukoonChannelOpenStats,
  hour: number,
  daysAgo = 0,
): SukoonChannelOpenStats {
  const w = Math.pow(DECAY_PER_DAY, Math.max(0, daysAgo));
  const openByHour = stats.openByHour.slice();
  const openIdx = ((hour % 24) + 24) % 24;
  openByHour[openIdx] = (openByHour[openIdx] ?? 0) + w;
  return { ...stats, openByHour, totalOpens: stats.totalOpens + w };
}

export function sukoonRecordDismiss(
  stats: SukoonChannelOpenStats,
  hour: number,
  daysAgo = 0,
): SukoonChannelOpenStats {
  const w = Math.pow(DECAY_PER_DAY, Math.max(0, daysAgo));
  const dismissByHour = stats.dismissByHour.slice();
  const dismissIdx = ((hour % 24) + 24) % 24;
  dismissByHour[dismissIdx] = (dismissByHour[dismissIdx] ?? 0) + w;
  return { ...stats, dismissByHour, totalDismisses: stats.totalDismisses + w };
}

export interface SukoonDeliveryWindow {
  startHour: number;
  endHour: number;
  /** 0..1 how sure the prediction is. */
  confidence: number;
  reasonAr: string;
}

/** Best 2-hour window by opens minus dismisses, outside quiet hours. */
export function sukoonPredictBestWindow(
  stats: SukoonChannelOpenStats,
  quietStartHour = 23,
  quietEndHour = 7,
): SukoonDeliveryWindow {
  const inQuiet = (h: number) =>
    quietStartHour <= quietEndHour
      ? h >= quietStartHour && h < quietEndHour
      : h >= quietStartHour || h < quietEndHour;
  let bestHour = 9;
  let bestScore = -Infinity;
  for (let h = 0; h < 24; h++) {
    if (inQuiet(h) || inQuiet((h + 1) % 24)) continue;
    const score =
      (stats.openByHour[h] ?? 0) + (stats.openByHour[(h + 1) % 24] ?? 0) -
      0.7 *
        ((stats.dismissByHour[h] ?? 0) +
          (stats.dismissByHour[(h + 1) % 24] ?? 0));
    if (score > bestScore) {
      bestScore = score;
      bestHour = h;
    }
  }
  const evidence = stats.totalOpens + stats.totalDismisses;
  const confidence = Math.min(0.95, evidence / (evidence + 6));
  return {
    startHour: bestHour,
    endHour: (bestHour + 2) % 24,
    confidence,
    reasonAr:
      evidence < 3
        ? 'لسه بنتعلم عاداتك، فاخترنا وقت هادئ افتراضي'
        : `بتفتح النوع ده غالبًا حوالين الساعة ${bestHour}`,
  };
}

export type SukoonDeliveryTiming = 'now' | 'hold' | 'digest';

export interface SukoonDeliveryDecisionV24 {
  timing: SukoonDeliveryTiming;
  deliverAtHour: number;
  reasonAr: string;
}

export function sukoonDecideDeliveryTiming(
  stats: SukoonChannelOpenStats,
  nowHour: number,
  urgent: boolean,
  quietStartHour = 23,
  quietEndHour = 7,
): SukoonDeliveryDecisionV24 {
  if (urgent) {
    return { timing: 'now', deliverAtHour: nowHour, reasonAr: 'عاجل، يوصل فورًا' };
  }
  const window = sukoonPredictBestWindow(stats, quietStartHour, quietEndHour);
  const inWindow =
    window.startHour <= window.endHour
      ? nowHour >= window.startHour && nowHour < window.endHour
      : nowHour >= window.startHour || nowHour < window.endHour;
  if (inWindow || window.confidence < 0.35) {
    return {
      timing: 'now',
      deliverAtHour: nowHour,
      reasonAr: inWindow ? 'ده وقتك المعتاد لفتح النوع ده' : 'لسه بنتعلم، فهنوصله دلوقتي',
    };
  }
  return {
    timing: 'hold',
    deliverAtHour: window.startHour,
    reasonAr: window.reasonAr,
  };
}

/* ------------------------------------------------ evening summary */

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

export function sukoonBuildEveningSummary(
  input: SukoonEveningSummaryInput,
): SukoonEveningSummary {
  const unreadTotal = Object.values(input.unreadByChannel).reduce((a, b) => a + b, 0);
  const calmScore = Math.max(
    0,
    Math.min(100, 70 + input.doneToday.length * 6 - unreadTotal * 2),
  );
  const headlineAr =
    input.doneToday.length > 0
      ? `خلصت ${input.doneToday.length} حاجات النهاردة، يوم هادئ`
      : 'يومك خلص بهدوء';
  const parts = [headlineAr];
  if (input.tomorrow.length > 0) {
    parts.push(`بكرة عندك: ${input.tomorrow.join('، ')}`);
  }
  if (unreadTotal > 0) {
    parts.push(`وفيه ${unreadTotal} إشعار مستني ملخص الصباح`);
  }
  parts.push(input.windDownAr ?? 'اقفل اليوم على مهل، وتصبح على خير');
  return { headlineAr, spokenAr: parts.join('. '), unreadTotal, calmScore };
}

/* -------------------------------------------------- quick replies */

export interface SukoonQuickReplyStats {
  text: string;
  chosen: number;
  shown: number;
}

export function sukoonRankQuickReplies(
  candidates: string[],
  stats: SukoonQuickReplyStats[],
): string[] {
  const byText = new Map(stats.map((s) => [s.text, s]));
  return candidates
    .map((text, index) => {
      const s = byText.get(text);
      const score = s ? (s.chosen + 1) / (s.shown + 2) : 0.5;
      return { text, index, score };
    })
    .sort((a, b) => b.score - a.score || a.index - b.index)
    .map((e) => e.text);
}

export const SUKOON_QUICK_REPLIES_AR = [
  'تمام، شكرًا 🌿',
  'هرد عليك كمان شوية',
  'ماشي، اتفقنا',
  'وصلت، في الطريق',
  'ممكن نتكلم بعدين؟',
];

/* -------------------------------------------------- skip learning */

export interface SukoonSkipStats {
  trackId: string;
  skips: number;
  completes: number;
  likes: number;
}

export function sukoonSkipPenalty(stats: SukoonSkipStats): number {
  const total = stats.skips + stats.completes + stats.likes;
  if (total === 0) return 0;
  const skipRate = stats.skips / total;
  const likeBoost = stats.likes / total;
  return Math.max(-0.5, Math.min(1, skipRate * 1.4 - likeBoost * 0.8));
}

export function sukoonRerankBySkips<T extends { id: string }>(
  tracks: T[],
  stats: SukoonSkipStats[],
): T[] {
  const byId = new Map(stats.map((s) => [s.trackId, s]));
  return tracks
    .map((track, index) => ({
      track,
      index,
      penalty: byId.has(track.id) ? sukoonSkipPenalty(byId.get(track.id)!) : 0,
    }))
    .sort((a, b) => a.penalty - b.penalty || a.index - b.index)
    .map((e) => e.track);
}

/* ---------------------------------------------- live share links */

export type SukoonLiveKindV24 = 'delivery' | 'workout' | 'cooking';

export interface SukoonLiveSharePayload {
  kind: SukoonLiveKindV24;
  titleAr: string;
  progress: number;
  etaMinutes?: number;
  expiresAt: number;
}

export function sukoonEncodeLiveShareLink(
  payload: SukoonLiveSharePayload,
  base = 'https://sukoon.app/live',
): string {
  const q = new URLSearchParams({
    k: payload.kind,
    t: payload.titleAr,
    p: payload.progress.toFixed(2),
    exp: String(payload.expiresAt),
  });
  if (payload.etaMinutes !== undefined) q.set('eta', String(payload.etaMinutes));
  return `${base}?${q.toString()}`;
}

export function sukoonParseLiveShareLink(
  url: string,
  now = Date.now(),
): SukoonLiveSharePayload | null {
  try {
    const u = new URL(url);
    const kind = u.searchParams.get('k');
    if (kind !== 'delivery' && kind !== 'workout' && kind !== 'cooking') return null;
    const expiresAt = Number(u.searchParams.get('exp') ?? 0);
    if (!expiresAt || expiresAt < now) return null;
    const eta = u.searchParams.get('eta');
    return {
      kind,
      titleAr: u.searchParams.get('t') ?? '',
      progress: Math.max(0, Math.min(1, Number(u.searchParams.get('p') ?? 0))),
      etaMinutes: eta === null ? undefined : Number(eta),
      expiresAt,
    };
  } catch {
    return null;
  }
}
