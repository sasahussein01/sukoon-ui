import { useMemo, type CSSProperties, type ReactNode } from 'react';
import type { SukoonPhotoPalette } from './v18';

/**
 * Sukoon v20 web parity — learned island (weekly pattern model +
 * heatmap + proactive card) and photo-theme extension (full app icon
 * pack grid + synced lock wallpaper preview). Calm frosted glass,
 * black island, petal corners, gold seed, Arabic RTL, no glow.
 *
 * The model mirrors Flutter/Compose/SwiftUI exactly: kind × weekday ×
 * day-phase cells, signal weights opened +1 / completed +1.6 /
 * dismissed −0.7 / ignored −0.35, 14-day half-life decay,
 * affinity = raw/(raw+2), confidence = samples/(samples+4), quiet
 * hours 23:00 → 07:00 by default. Learning is local and
 * deterministic; persist `pattern.toJSON()` wherever you like.
 */

/* ------------------------------------------------- weekly pattern */

export type SukoonPatternPhase =
  | 'Dawn' | 'Morning' | 'Midday' | 'Afternoon' | 'Evening' | 'Night';

export const SUKOON_DAY_PHASES: SukoonPatternPhase[] = [
  'Dawn', 'Morning', 'Midday', 'Afternoon', 'Evening', 'Night',
];

export const SUKOON_PHASE_START_HOUR: Record<SukoonPatternPhase, number> = {
  Dawn: 4, Morning: 7, Midday: 12, Afternoon: 16, Evening: 19, Night: 23,
};

export const SUKOON_PHASE_LABEL_AR: Record<SukoonPatternPhase, string> = {
  Dawn: 'الفجر', Morning: 'الصبح', Midday: 'الضهر',
  Afternoon: 'العصر', Evening: 'المسا', Night: 'الليل',
};

/** Arabic weekday names indexed by ISO weekday − 1 (Monday = 1). */
export const SUKOON_WEEKDAY_LABELS_AR: string[] = [
  'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد',
];

export function sukoonPatternPhaseOfHour(hour: number): SukoonPatternPhase {
  const h = ((hour % 24) + 24) % 24;
  if (h >= 4 && h <= 6) return 'Dawn';
  if (h >= 7 && h <= 11) return 'Morning';
  if (h >= 12 && h <= 15) return 'Midday';
  if (h >= 16 && h <= 18) return 'Afternoon';
  if (h >= 19 && h <= 22) return 'Evening';
  return 'Night';
}

export type SukoonIslandSignal = 'opened' | 'completed' | 'dismissed' | 'ignored';

export const SUKOON_SIGNAL_WEIGHT: Record<SukoonIslandSignal, number> = {
  opened: 1.0, completed: 1.6, dismissed: -0.7, ignored: -0.35,
};

export interface SukoonQuietHours {
  /** Minutes from midnight. Default 23:00. */
  startMinute: number;
  /** Minutes from midnight. Default 07:00. Wraps when start > end. */
  endMinute: number;
}

export const SUKOON_QUIET_HOURS_DEFAULT: SukoonQuietHours = {
  startMinute: 23 * 60, endMinute: 7 * 60,
};

export function sukoonInQuietHours(
  quiet: SukoonQuietHours, hour: number, minute = 0,
): boolean {
  if (quiet.startMinute === quiet.endMinute) return false;
  const t = (((hour % 24) + 24) % 24) * 60 + (((minute % 60) + 60) % 60);
  return quiet.startMinute < quiet.endMinute
    ? t >= quiet.startMinute && t < quiet.endMinute
    : t >= quiet.startMinute || t < quiet.endMinute;
}

export interface SukoonPatternCell {
  kind: string;
  /** ISO weekday: Monday = 1 … Sunday = 7. */
  weekday: number;
  phase: SukoonPatternPhase;
  rawAffinity: number;
  samples: number;
  lastSeenEpochMs: number;
  /** 0..1 strength of the habit in this slot. */
  affinity: number;
  /** 0..1 trust in the estimate. */
  confidence: number;
}

export interface SukoonProactiveSuggestion {
  kind: string;
  weekday: number;
  phase: SukoonPatternPhase;
  atEpochMs: number;
  score: number;
  affinity: number;
  confidence: number;
  reasonAr: string;
  isNow: boolean;
}

interface StoredCell {
  kind: string;
  weekday: number;
  phase: SukoonPatternPhase;
  raw: number;
  samples: number;
  lastSeen: number;
}

function isoWeekday(date: Date): number {
  // getDay(): Sunday = 0 … Saturday = 6 → ISO Monday = 1 … Sunday = 7.
  return ((date.getDay() + 6) % 7) + 1;
}

export class SukoonWeeklyPattern {
  readonly quietHours: SukoonQuietHours;
  readonly halfLifeDays: number;
  private cells = new Map<string, StoredCell>();

  constructor(
    quietHours: SukoonQuietHours = SUKOON_QUIET_HOURS_DEFAULT,
    halfLifeDays = 14,
  ) {
    this.quietHours = quietHours;
    this.halfLifeDays = halfLifeDays;
  }

  get cellCount(): number {
    return this.cells.size;
  }

  private key(kind: string, weekday: number, phase: SukoonPatternPhase): string {
    return `${kind}|${weekday}|${phase}`;
  }

  private decayed(cell: StoredCell, nowEpochMs: number): StoredCell {
    if (nowEpochMs <= cell.lastSeen) return cell;
    const ageDays = (nowEpochMs - cell.lastSeen) / 86_400_000;
    const factor = Math.pow(0.5, ageDays / this.halfLifeDays);
    return {
      ...cell,
      raw: cell.raw * factor,
      samples: cell.samples * factor,
      lastSeen: nowEpochMs,
    };
  }

  private present(cell: StoredCell): SukoonPatternCell {
    return {
      kind: cell.kind,
      weekday: cell.weekday,
      phase: cell.phase,
      rawAffinity: cell.raw,
      samples: cell.samples,
      lastSeenEpochMs: cell.lastSeen,
      affinity: cell.raw <= 0 ? 0 : cell.raw / (cell.raw + 2),
      confidence: cell.samples / (cell.samples + 4),
    };
  }

  /** Record one interaction at an explicit slot (testable, no clock). */
  recordAt(
    kind: string, signal: SukoonIslandSignal,
    weekday: number, hour: number, nowEpochMs: number,
  ): void {
    if (weekday < 1 || weekday > 7) {
      throw new RangeError(`weekday must be ISO 1..7, was ${weekday}`);
    }
    const phase = sukoonPatternPhaseOfHour(hour);
    const key = this.key(kind, weekday, phase);
    const existing = this.cells.get(key);
    const base: StoredCell = existing
      ? this.decayed(existing, nowEpochMs)
      : { kind, weekday, phase, raw: 0, samples: 0, lastSeen: nowEpochMs };
    base.raw += SUKOON_SIGNAL_WEIGHT[signal];
    base.samples += 1;
    base.lastSeen = nowEpochMs;
    this.cells.set(key, base);
  }

  /** Record one interaction now, from the device clock. */
  record(kind: string, signal: SukoonIslandSignal, now: Date = new Date()): void {
    this.recordAt(kind, signal, isoWeekday(now), now.getHours(), now.getTime());
  }

  cell(
    kind: string, weekday: number, phase: SukoonPatternPhase, nowEpochMs: number,
  ): SukoonPatternCell | null {
    const stored = this.cells.get(this.key(kind, weekday, phase));
    return stored ? this.present(this.decayed(stored, nowEpochMs)) : null;
  }

  cellsFor(kind: string, nowEpochMs: number): SukoonPatternCell[] {
    return [...this.cells.values()]
      .filter((c) => c.kind === kind)
      .map((c) => this.present(this.decayed(c, nowEpochMs)))
      .sort((a, b) => b.affinity * b.confidence - a.affinity * a.confidence);
  }

  peakCell(kind: string, nowEpochMs: number): SukoonPatternCell | null {
    return this.cellsFor(kind, nowEpochMs).find((c) => c.affinity > 0) ?? null;
  }

  /** 7 rows (ISO weekday 1..7) × 6 phase columns, values 0..1. */
  heatmap(kind: string, nowEpochMs: number): number[][] {
    return Array.from({ length: 7 }, (_, i) =>
      SUKOON_DAY_PHASES.map(
        (phase) => this.cell(kind, i + 1, phase, nowEpochMs)?.affinity ?? 0,
      ),
    );
  }

  shouldSurfaceNow(
    kind: string, weekday: number, hour: number, minute: number,
    nowEpochMs: number, minAffinity = 0.5, minConfidence = 0.3,
  ): boolean {
    if (sukoonInQuietHours(this.quietHours, hour, minute)) return false;
    const cell = this.cell(kind, weekday, sukoonPatternPhaseOfHour(hour), nowEpochMs);
    return !!cell && cell.affinity >= minAffinity && cell.confidence >= minConfidence;
  }

  /**
   * Best proactive suggestion across `kinds` within `horizonHours`:
   * scans current + upcoming phase slots (today + tomorrow), skipping
   * quiet hours. At most one suggestion, always explained in Arabic.
   */
  proactiveSuggestion(
    kinds: string[], now: Date = new Date(),
    horizonHours = 30, minAffinity = 0.5, minConfidence = 0.3,
  ): SukoonProactiveSuggestion | null {
    const nowEpochMs = now.getTime();
    const nowWeekday = isoWeekday(now);
    const nowHour = now.getHours();
    const nowMinute = now.getMinutes();
    const currentPhase = sukoonPatternPhaseOfHour(nowHour);
    let best: SukoonProactiveSuggestion | null = null;
    for (const kind of kinds) {
      for (let dayOffset = 0; dayOffset <= 1; dayOffset++) {
        const weekday = ((nowWeekday - 1 + dayOffset) % 7) + 1;
        for (const phase of SUKOON_DAY_PHASES) {
          const isCurrent = dayOffset === 0 && phase === currentPhase;
          const leadHours = isCurrent
            ? 0
            : dayOffset * 24 + (SUKOON_PHASE_START_HOUR[phase] - nowHour)
              - nowMinute / 60;
          if (leadHours < 0 || leadHours > horizonHours) continue;
          if (sukoonInQuietHours(this.quietHours, SUKOON_PHASE_START_HOUR[phase])) continue;
          if (isCurrent && sukoonInQuietHours(this.quietHours, nowHour, nowMinute)) continue;
          const cell = this.cell(kind, weekday, phase, nowEpochMs);
          if (!cell || cell.affinity < minAffinity || cell.confidence < minConfidence) continue;
          const score = cell.affinity * 0.65 + cell.confidence * 0.35 - leadHours * 0.004;
          if (!best || score > best.score) {
            best = {
              kind,
              weekday,
              phase,
              atEpochMs: nowEpochMs + leadHours * 3_600_000,
              score: Math.min(1, Math.max(0, score)),
              affinity: cell.affinity,
              confidence: cell.confidence,
              reasonAr: `عادةً بتتعامل معاها ${SUKOON_PHASE_LABEL_AR[phase]} ${SUKOON_WEEKDAY_LABELS_AR[weekday - 1]}`,
              isNow: isCurrent,
            };
          }
        }
      }
    }
    return best;
  }

  clear(): void {
    this.cells.clear();
  }

  /** Same `{"version":20,"cells":[…]}` shape as Compose/SwiftUI. */
  toJSON(nowEpochMs: number = Date.now()): string {
    const cells = [...this.cells.values()]
      .map((c) => this.decayed(c, nowEpochMs))
      .filter((c) => c.samples >= 0.01);
    return JSON.stringify({ version: 20, cells });
  }

  static fromJSON(
    json: string,
    quietHours: SukoonQuietHours = SUKOON_QUIET_HOURS_DEFAULT,
    halfLifeDays = 14,
  ): SukoonWeeklyPattern {
    const pattern = new SukoonWeeklyPattern(quietHours, halfLifeDays);
    const parsed = JSON.parse(json) as { cells?: StoredCell[] };
    for (const cell of parsed.cells ?? []) {
      if (cell.weekday < 1 || cell.weekday > 7) continue;
      if (!SUKOON_DAY_PHASES.includes(cell.phase)) continue;
      pattern.cells.set(pattern.key(cell.kind, cell.weekday, cell.phase), cell);
    }
    return pattern;
  }
}

/* ------------------------------------------------- heatmap + proactive */

export interface SukoonWeeklyHeatmapProps {
  pattern: SukoonWeeklyPattern;
  kind: string;
  title?: string;
  nowEpochMs?: number;
  className?: string;
}

/**
 * Weekly affinity heatmap: 7 weekday rows × 6 day-phase columns, olive
 * intensity = learned affinity, gold seed on the peak slot.
 */
export function SukoonWeeklyHeatmap({
  pattern, kind, title = 'نمط الأسبوع', nowEpochMs, className,
}: SukoonWeeklyHeatmapProps) {
  const now = nowEpochMs ?? Date.now();
  const grid = useMemo(() => pattern.heatmap(kind, now), [pattern, kind, now]);
  const peak = useMemo(() => pattern.peakCell(kind, now), [pattern, kind, now]);
  const label = peak
    ? `${title}: أقوى وقت ${SUKOON_PHASE_LABEL_AR[peak.phase]} ${SUKOON_WEEKDAY_LABELS_AR[peak.weekday - 1]} بنسبة ${Math.round(peak.affinity * 100)}٪`
    : `${title}: لسه مفيش نمط متعلّم`;
  return (
    <section
      className={`sk-weekly-heatmap${className ? ` ${className}` : ''}`}
      dir="rtl"
      aria-label={label}
    >
      <header className="sk-weekly-heatmap__head">
        <span className="sk-seed-dot" aria-hidden />
        <h3>{title}</h3>
        <span className="sk-weekly-heatmap__peak">
          {peak
            ? `الأقوى: ${SUKOON_PHASE_LABEL_AR[peak.phase]} ${SUKOON_WEEKDAY_LABELS_AR[peak.weekday - 1]}`
            : 'بيتعلّم بهدوء'}
        </span>
      </header>
      <div className="sk-weekly-heatmap__grid" role="img" aria-label={label}>
        <span aria-hidden />
        {SUKOON_DAY_PHASES.map((phase) => (
          <span key={phase} className="sk-weekly-heatmap__phase">
            {SUKOON_PHASE_LABEL_AR[phase]}
          </span>
        ))}
        {grid.map((row, rowIndex) => [
          <span key={`day-${rowIndex}`} className="sk-weekly-heatmap__day">
            {SUKOON_WEEKDAY_LABELS_AR[rowIndex]}
          </span>,
          ...row.map((affinity, colIndex) => {
            const isPeak = !!peak
              && peak.weekday === rowIndex + 1
              && peak.phase === SUKOON_DAY_PHASES[colIndex];
            const style: CSSProperties = affinity > 0
              ? { backgroundColor: `rgb(84 112 95 / ${0.14 + 0.72 * affinity})` }
              : {};
            return (
              <span
                key={`cell-${rowIndex}-${colIndex}`}
                className="sk-weekly-heatmap__cell"
                style={style}
                title={`${SUKOON_WEEKDAY_LABELS_AR[rowIndex]} ${SUKOON_PHASE_LABEL_AR[SUKOON_DAY_PHASES[colIndex]]}: ${Math.round(affinity * 100)}٪`}
              >
                {isPeak ? <span className="sk-weekly-heatmap__seed" aria-hidden /> : null}
              </span>
            );
          }),
        ])}
      </div>
      <p className="sk-weekly-heatmap__note">
        كل خلية = قد إيه الجزيرة اتعلمت إن النشاط ده يهمك في الوقت ده.
        التعلّم محلي وبيضعف بعد أسبوعين من غير استخدام.
      </p>
    </section>
  );
}

export interface SukoonProactiveIslandCardProps {
  suggestion: SukoonProactiveSuggestion;
  title: string;
  acceptLabel?: string;
  dismissLabel?: string;
  onAccept?: () => void;
  onDismiss?: () => void;
  className?: string;
}

/**
 * Calm proactive offer on the black island: one suggestion, explained
 * in Arabic, two quiet choices. No glow, no nagging.
 */
export function SukoonProactiveIslandCard({
  suggestion, title,
  acceptLabel = 'افتحها دلوقتي', dismissLabel = 'مش دلوقتي',
  onAccept, onDismiss, className,
}: SukoonProactiveIslandCardProps) {
  return (
    <section
      className={`sk-proactive-card${className ? ` ${className}` : ''}`}
      dir="rtl"
      aria-label={`${title}. ${suggestion.reasonAr}`}
    >
      <header className="sk-proactive-card__head">
        <span className="sk-seed-dot" aria-hidden />
        <strong>{title}</strong>
        <span className="sk-proactive-card__score">
          {Math.round(suggestion.score * 100)}٪
        </span>
      </header>
      <p className="sk-proactive-card__reason">
        {suggestion.reasonAr}
        {suggestion.isNow ? ' — وده وقتها دلوقتي.' : ' — هنفكّرك بهدوء وقتها.'}
      </p>
      <div className="sk-proactive-card__actions">
        <button type="button" className="sk-proactive-card__accept" onClick={onAccept}>
          {acceptLabel}
        </button>
        <button type="button" className="sk-proactive-card__dismiss" onClick={onDismiss}>
          {dismissLabel}
        </button>
      </div>
    </section>
  );
}

/* ------------------------------------------------- icon pack + lock */

export interface SukoonIconPackApp {
  id: string;
  label: string;
  /** Glyph/emoji/SVG node drawn on the tile. */
  glyph: ReactNode;
}

export interface SukoonIconTileSpec {
  id: string;
  label: string;
  /** Duotone tile background (CSS background value). */
  background: string;
  foreground: string;
  seed: string;
}

/**
 * Derive a full duotone icon-pack spec from a photo palette: tiles
 * rotate through primary/secondary/tertiary washes over the surface,
 * glyphs stay on the light surface ink, every tile carries the gold
 * seed. Same derivation as the Flutter v20 icon pack.
 */
export function sukoonIconPack(
  palette: SukoonPhotoPalette, apps: SukoonIconPackApp[],
): SukoonIconTileSpec[] {
  const washes = [palette.primary, palette.secondary, palette.tertiary, palette.seed];
  return apps.map((app, i) => {
    const wash = washes[i % washes.length];
    const next = washes[(i + 1) % washes.length];
    return {
      id: app.id,
      label: app.label,
      background: `linear-gradient(150deg, ${wash}, ${next})`,
      foreground: palette.surfaceLight,
      seed: palette.accent,
    };
  });
}

export interface SukoonIconPackGridProps {
  palette: SukoonPhotoPalette;
  apps: SukoonIconPackApp[];
  title?: string;
  onSelect?: (app: SukoonIconPackApp) => void;
  className?: string;
}

/** The photo theme as a full app icon pack: petal tiles + gold seed. */
export function SukoonIconPackGrid({
  palette, apps, title = 'حزمة الأيقونات', onSelect, className,
}: SukoonIconPackGridProps) {
  const tiles = useMemo(() => sukoonIconPack(palette, apps), [palette, apps]);
  return (
    <section
      className={`sk-icon-pack${className ? ` ${className}` : ''}`}
      dir="rtl"
      aria-label={title}
      style={{ background: palette.surfaceLight } as CSSProperties}
    >
      <header className="sk-icon-pack__head">
        <span className="sk-seed-dot" aria-hidden />
        <h3>{title}</h3>
        <span className="sk-icon-pack__count">{apps.length} تطبيق</span>
      </header>
      <div className="sk-icon-pack__grid">
        {apps.map((app, i) => {
          const tile = tiles[i];
          const inner = (
            <>
              <span
                className="sk-icon-pack__tile"
                style={{ background: tile.background, color: tile.foreground }}
                aria-hidden
              >
                <span className="sk-icon-pack__glyph">{app.glyph}</span>
                <span
                  className="sk-icon-pack__seed"
                  style={{ background: tile.seed }}
                />
              </span>
              <span className="sk-icon-pack__label">{app.label}</span>
            </>
          );
          return onSelect ? (
            <button
              key={app.id} type="button" className="sk-icon-pack__app"
              onClick={() => onSelect(app)} aria-label={app.label}
            >
              {inner}
            </button>
          ) : (
            <div key={app.id} className="sk-icon-pack__app">{inner}</div>
          );
        })}
      </div>
    </section>
  );
}

export interface SukoonLockNotification {
  id: string;
  app: string;
  title: string;
  body?: string;
  timeLabel?: string;
}

export interface SukoonLockWallpaperPreviewProps {
  palette: SukoonPhotoPalette;
  timeLabel?: string;
  dateLabel?: string;
  /** Learned-island line shown in the black pill, e.g. the proactive reason. */
  islandLabel?: string;
  notifications?: SukoonLockNotification[];
  className?: string;
}

/**
 * Synced lock wallpaper preview: the same photo palette drives the
 * wallpaper wash, the black island pill and frosted lock cards, so
 * home icons and lock screen read as one calm set.
 */
export function SukoonLockWallpaperPreview({
  palette,
  timeLabel = '٩:٤١',
  dateLabel = 'الاثنين ٢١ ديسمبر',
  islandLabel,
  notifications = [],
  className,
}: SukoonLockWallpaperPreviewProps) {
  const wallpaper = `linear-gradient(165deg, ${palette.surfaceDark} 0%, ${palette.primary} 55%, ${palette.seed} 100%)`;
  return (
    <div
      className={`sk-lock-preview${className ? ` ${className}` : ''}`}
      dir="rtl"
      role="img"
      aria-label={`معاينة خلفية القفل — ${dateLabel}، الساعة ${timeLabel}`}
      style={{ background: wallpaper } as CSSProperties}
    >
      <div className="sk-lock-preview__island" aria-hidden>
        <span className="sk-seed-dot" />
        <span>{islandLabel ?? 'سكون'}</span>
      </div>
      <div className="sk-lock-preview__clock">
        <span className="sk-lock-preview__date">{dateLabel}</span>
        <strong className="sk-lock-preview__time">{timeLabel}</strong>
      </div>
      <div className="sk-lock-preview__stack">
        {notifications.map((n) => (
          <article key={n.id} className="sk-lock-preview__card">
            <header>
              <span className="sk-seed-dot" aria-hidden />
              <span>{n.app}</span>
              {n.timeLabel ? <time>{n.timeLabel}</time> : null}
            </header>
            <strong>{n.title}</strong>
            {n.body ? <p>{n.body}</p> : null}
          </article>
        ))}
      </div>
      <div className="sk-lock-preview__bar" aria-hidden />
    </div>
  );
}
