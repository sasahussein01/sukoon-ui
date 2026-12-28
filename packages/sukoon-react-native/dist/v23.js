"use strict";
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
Object.defineProperty(exports, "__esModule", { value: true });
exports.SUKOON_LIVE_BASE_V23 = exports.SUKOON_LIVE_LABEL_AR_V23 = exports.SUKOON_SAMPLE_LRC_AR = exports.SUKOON_DELIVERY_ACTION_LABEL_AR = exports.SUKOON_RULE_IMPORTANCE_WEIGHT = void 0;
exports.sukoonMinuteInWindow = sukoonMinuteInWindow;
exports.evaluateSukoonSmartRules = evaluateSukoonSmartRules;
exports.partitionSukoonByDecision = partitionSukoonByDecision;
exports.sukoonDefaultSmartRules = sukoonDefaultSmartRules;
exports.buildSukoonMorningDigest = buildSukoonMorningDigest;
exports.parseSukoonLrc = parseSukoonLrc;
exports.sukoonActiveLyricIndex = sukoonActiveLyricIndex;
exports.sukoonLyricProgress = sukoonLyricProgress;
exports.sukoonLyricWindow = sukoonLyricWindow;
exports.sukoonLivePriorityV23 = sukoonLivePriorityV23;
exports.sortSukoonLiveActivitiesV23 = sortSukoonLiveActivitiesV23;
exports.sukoonPrimaryLiveActivityV23 = sukoonPrimaryLiveActivityV23;
exports.SUKOON_RULE_IMPORTANCE_WEIGHT = {
    low: 0, default: 1, high: 2, urgent: 3,
};
exports.SUKOON_DELIVERY_ACTION_LABEL_AR = {
    deliver: 'يوصلك دلوقتي',
    quiet: 'يوصل بهدوء',
    digest: 'يستنى ملخص الصباح',
    suppress: 'يتكتم خالص',
};
/** Is `minute` (0–1439) inside a possibly midnight-wrapping window? */
function sukoonMinuteInWindow(minute, startMinute, endMinute) {
    const m = ((minute % 1440) + 1440) % 1440;
    const start = ((startMinute % 1440) + 1440) % 1440;
    const end = ((endMinute % 1440) + 1440) % 1440;
    if (start === end)
        return false; // disabled window
    return start < end ? m >= start && m < end : m >= start || m < end;
}
function ruleMatches(rule, item, at) {
    if (rule.enabled === false)
        return false;
    if (rule.channelId !== undefined && rule.channelId !== item.channelId)
        return false;
    if (rule.appName !== undefined && rule.appName !== item.appName)
        return false;
    if (rule.minImportance !== undefined &&
        exports.SUKOON_RULE_IMPORTANCE_WEIGHT[item.importance] <
            exports.SUKOON_RULE_IMPORTANCE_WEIGHT[rule.minImportance]) {
        return false;
    }
    if (rule.maxImportance !== undefined &&
        exports.SUKOON_RULE_IMPORTANCE_WEIGHT[item.importance] >
            exports.SUKOON_RULE_IMPORTANCE_WEIGHT[rule.maxImportance]) {
        return false;
    }
    if (rule.keywords !== undefined && rule.keywords.length > 0) {
        const haystack = `${item.title}\n${item.body ?? ''}`.toLowerCase();
        const hit = rule.keywords.some((k) => k.trim() !== '' && haystack.includes(k.toLowerCase()));
        if (!hit)
            return false;
    }
    if (rule.windowStartMinute !== undefined && rule.windowEndMinute !== undefined) {
        const minute = at.getHours() * 60 + at.getMinutes();
        if (rule.windowStartMinute !== rule.windowEndMinute &&
            !sukoonMinuteInWindow(minute, rule.windowStartMinute, rule.windowEndMinute)) {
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
function evaluateSukoonSmartRules(item, rules, at = new Date(item.receivedAt)) {
    for (const rule of rules) {
        if (!ruleMatches(rule, item, at))
            continue;
        if (rule.action !== 'deliver' &&
            item.importance === 'urgent' &&
            rule.vipBypass !== false) {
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
            reasonAr: `قاعدة «${rule.id}»: ${exports.SUKOON_DELIVERY_ACTION_LABEL_AR[rule.action]}.`,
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
function partitionSukoonByDecision(items, rules) {
    const out = { deliver: [], quiet: [], digest: [], suppress: [] };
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
function sukoonDefaultSmartRules() {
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
/**
 * Build the morning summary over last night's notifications and the
 * same rules that decided them live — counts therefore always agree
 * with what the user actually experienced.
 */
function buildSukoonMorningDigest(items, rules = sukoonDefaultSmartRules(), options = {}) {
    const maxHighlights = Math.max(0, options.maxHighlights ?? 3);
    const byChannel = new Map();
    let unread = 0;
    let urgent = 0;
    let delivered = 0;
    let quieted = 0;
    let heldForDigest = 0;
    let suppressed = 0;
    let vipBypassed = 0;
    for (const item of items) {
        const decision = evaluateSukoonSmartRules(item, rules);
        if (decision.action === 'deliver')
            delivered += 1;
        else if (decision.action === 'quiet')
            quieted += 1;
        else if (decision.action === 'digest')
            heldForDigest += 1;
        else
            suppressed += 1;
        if (decision.vipBypassed)
            vipBypassed += 1;
        if (!item.read) {
            unread += 1;
            if (item.importance === 'urgent')
                urgent += 1;
        }
        const count = byChannel.get(item.channelId) ?? {
            channelId: item.channelId, total: 0, unread: 0, urgent: 0,
        };
        count.total += 1;
        if (!item.read)
            count.unread += 1;
        if (!item.read && item.importance === 'urgent')
            count.urgent += 1;
        byChannel.set(item.channelId, count);
    }
    const channels = [...byChannel.values()].sort((a, b) => b.urgent - a.urgent || b.unread - a.unread || b.total - a.total);
    const ranked = [...items]
        .filter((i) => !i.read)
        .sort((a, b) => exports.SUKOON_RULE_IMPORTANCE_WEIGHT[b.importance] -
        exports.SUKOON_RULE_IMPORTANCE_WEIGHT[a.importance] ||
        b.receivedAt - a.receivedAt);
    const highlights = ranked.slice(0, maxHighlights).map((i) => `${i.appName}: ${i.title}`);
    const calmScore = Math.max(0, Math.min(100, 100 - urgent * 12 - (unread - urgent) * 2 - heldForDigest));
    const headlineAr = items.length === 0
        ? 'صباح هادئ — مفيش إشعارات جديدة.'
        : urgent > 0
            ? `صباحك هادئ، وعندك ${urgent} إشعار عاجل يستحق نظرة أولى.`
            : heldForDigest > 0
                ? `صباحك هادئ — ${heldForDigest} إشعار استنّى الملخص، و${unread} جديد مجمّع بلا إزعاج.`
                : `صباحك هادئ — ${unread} إشعار جديد مجمّع بهدوء، بلا إزعاج.`;
    const headlineEn = items.length === 0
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
function parseSukoonLrc(lrc, durationMs) {
    const raw = [];
    let offsetMs = 0;
    let title;
    let artist;
    for (const row of lrc.split(/\r?\n/)) {
        const meta = LRC_META.exec(row.trim());
        if (meta) {
            const key = (meta[1] ?? '').toLowerCase();
            const value = (meta[2] ?? '').trim();
            if (key === 'ti')
                title = value;
            else if (key === 'ar')
                artist = value;
            else if (key === 'offset') {
                const parsed = Number.parseInt(value, 10);
                if (Number.isFinite(parsed))
                    offsetMs = parsed;
            }
            continue;
        }
        const stamps = [];
        let match;
        LRC_TIME.lastIndex = 0;
        while ((match = LRC_TIME.exec(row)) !== null) {
            const minutes = Number.parseInt(match[1] ?? '0', 10);
            const seconds = Number.parseInt(match[2] ?? '0', 10);
            const fraction = (match[3] ?? '0').padEnd(3, '0');
            stamps.push(minutes * 60000 + seconds * 1000 + Number.parseInt(fraction, 10));
        }
        if (stamps.length === 0)
            continue;
        const text = row.replace(LRC_TIME, '').trim();
        for (const startMs of stamps)
            raw.push({ startMs, text });
    }
    raw.sort((a, b) => a.startMs - b.startMs);
    const lines = raw.map((line, i) => {
        const next = raw[i + 1];
        const endMs = next
            ? next.startMs
            : Math.max(line.startMs + 5000, durationMs ?? 0);
        return { startMs: line.startMs, endMs, text: line.text };
    });
    const parsed = { lines, offsetMs };
    if (title !== undefined)
        parsed.title = title;
    if (artist !== undefined)
        parsed.artist = artist;
    return parsed;
}
/**
 * Index of the line singing at `positionMs` (binary search), or −1
 * before the first line. Pass the file's `offsetMs` so a shifted
 * lyric sheet still lands on the beat.
 */
function sukoonActiveLyricIndex(lines, positionMs, offsetMs = 0) {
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
        }
        else {
            hi = mid - 1;
        }
    }
    return answer;
}
/** 0–1 progress through one line, for a hairline or word fill. */
function sukoonLyricProgress(lines, index, positionMs, offsetMs = 0) {
    const line = lines[index];
    if (line === undefined)
        return 0;
    const span = line.endMs - line.startMs;
    if (span <= 0)
        return 1;
    const done = (positionMs + offsetMs - line.startMs) / span;
    return Math.min(1, Math.max(0, done));
}
/**
 * The lines around the active one (`radius` each side), tagged
 * past/active/upcoming — render the active line large and inked,
 * the rest calm. Before the first line, the window opens at 0.
 */
function sukoonLyricWindow(lines, positionMs, radius = 2, offsetMs = 0) {
    if (lines.length === 0)
        return [];
    const active = sukoonActiveLyricIndex(lines, positionMs, offsetMs);
    const center = Math.max(0, active);
    const from = Math.max(0, center - radius);
    const to = Math.min(lines.length - 1, center + radius);
    const out = [];
    for (let i = from; i <= to; i += 1) {
        const line = lines[i];
        if (line === undefined)
            continue;
        out.push({
            index: i,
            line,
            state: i === active ? 'active' : i < active ? 'past' : 'upcoming',
        });
    }
    return out;
}
/** Original sample lines (demo only — bring your own licensed lyrics). */
exports.SUKOON_SAMPLE_LRC_AR = [
    '[ti:ليلة هادية]',
    '[ar:سكون]',
    '[00:00.00]الليل هادي والبذرة الدهب بتنور',
    '[00:04.50]على جزيرة سودا والدنيا سكون',
    '[00:09.00]كل إشعار يستنى دوره بهدوء',
    '[00:13.50]والصبح ييجي بملخص حنون',
].join('\n');
exports.SUKOON_LIVE_LABEL_AR_V23 = {
    call: 'مكالمة',
    delivery: 'توصيل',
    navigation: 'ملاحة',
    timer: 'مؤقّت',
    workout: 'تمرين',
    media: 'وسائط',
};
/** Base urgency per kind — a live call always outranks playback. */
exports.SUKOON_LIVE_BASE_V23 = {
    call: 100,
    delivery: 70,
    navigation: 65,
    timer: 60,
    workout: 50,
    media: 30,
};
/**
 * Priority score, higher wins the island:
 * base kind weight + learned×40 + pinned 60 + expiring-soon boost
 * (up to +25 inside the last 5 minutes) − staleness (1 point per
 * minute since the last update, capped at −20). Expired activities
 * score −1000 so they sink below everything live.
 */
function sukoonLivePriorityV23(activity, nowMs = Date.now()) {
    if (activity.expiresAtMs !== undefined && activity.expiresAtMs <= nowMs) {
        return -1000;
    }
    const learned = Math.min(1, Math.max(0, activity.learnedScore ?? 0));
    let score = exports.SUKOON_LIVE_BASE_V23[activity.kind] + learned * 40;
    if (activity.pinned)
        score += 60;
    if (activity.expiresAtMs !== undefined) {
        const minutesLeft = (activity.expiresAtMs - nowMs) / 60000;
        if (minutesLeft <= 5)
            score += 25 * (1 - Math.max(0, minutesLeft) / 5);
    }
    if (activity.updatedAtMs !== undefined) {
        const staleMinutes = Math.max(0, (nowMs - activity.updatedAtMs) / 60000);
        score -= Math.min(20, staleMinutes);
    }
    return score;
}
/** Activities ordered for the island, primary first. Stable on ties. */
function sortSukoonLiveActivitiesV23(activities, options = {}) {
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
function sukoonPrimaryLiveActivityV23(activities, options = {}) {
    const sorted = sortSukoonLiveActivitiesV23(activities, {
        ...options,
        dropExpired: true,
    });
    return sorted[0] ?? null;
}
