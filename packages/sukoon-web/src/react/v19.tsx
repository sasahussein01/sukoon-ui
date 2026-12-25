import { useMemo, useState, type CSSProperties, type ReactNode } from 'react';

/**
 * Sukoon v19 web parity — island scheduler panel (score bars +
 * reasons), animated calm backdrop, traveling morph
 * (island → widget → lock), and bank / health / learning kit mini
 * cards. Calm frosted glass, petal corners, gold seed, Arabic RTL,
 * no glow anywhere.
 */

/* ------------------------------------------------- island scheduler */
export type SukoonSchedulerStatus = 'showing' | 'queued' | 'held';

export interface SukoonSchedulerEntry {
  id: string;
  title: string;
  subtitle?: string;
  /** Scheduler score, 0..100. Higher wins the island. */
  score: number;
  /** Human-readable reasons behind the score (Arabic-first). */
  reasons: string[];
  status?: SukoonSchedulerStatus;
  icon?: ReactNode;
  accent?: string;
}

export interface SukoonIslandSchedulerPanelProps {
  entries: SukoonSchedulerEntry[];
  title?: string;
  /** Show the winning entry as a black island pill on top. */
  showWinnerIsland?: boolean;
  onSelect?: (entry: SukoonSchedulerEntry) => void;
  className?: string;
}

const STATUS_LABEL: Record<SukoonSchedulerStatus, string> = {
  showing: 'على الجزيرة دلوقتي',
  queued: 'في الانتظار',
  held: 'متوقفة بهدوء',
};

function clampScore(score: number): number {
  return Math.max(0, Math.min(100, Math.round(score)));
}

/**
 * Why the island shows what it shows: every candidate ranked by
 * score, with a calm score bar and the reasons that produced it.
 * The top entry is marked as the current island occupant.
 */
export function SukoonIslandSchedulerPanel({
  entries,
  title = 'جدولة الجزيرة',
  showWinnerIsland = true,
  onSelect,
  className,
}: SukoonIslandSchedulerPanelProps) {
  const ranked = useMemo(
    () => [...entries].sort((a, b) => clampScore(b.score) - clampScore(a.score)),
    [entries],
  );
  const winner = ranked[0];
  return (
    <section
      className={`sk-scheduler${className ? ` ${className}` : ''}`}
      dir="rtl"
      aria-label={title}
    >
      <header className="sk-scheduler__head">
        <span className="sk-scheduler__seed" aria-hidden />
        <h3>{title}</h3>
        <span className="sk-scheduler__count">{ranked.length} نشاط</span>
      </header>
      {showWinnerIsland && winner ? (
        <div className="sk-scheduler__island" aria-live="polite">
          <span
            className="sk-scheduler__island-icon"
            style={winner.accent ? { color: winner.accent } : undefined}
          >
            {winner.icon ?? '●'}
          </span>
          <span className="sk-scheduler__island-text">
            <strong>{winner.title}</strong>
            {winner.subtitle ? <small>{winner.subtitle}</small> : null}
          </span>
          <span className="sk-scheduler__island-score">
            {clampScore(winner.score)}
          </span>
          <span className="sk-scheduler__seed" aria-hidden />
        </div>
      ) : null}
      <ol className="sk-scheduler__list">
        {ranked.map((entry, index) => {
          const score = clampScore(entry.score);
          const status: SukoonSchedulerStatus =
            entry.status ?? (index === 0 ? 'showing' : 'queued');
          const row = (
            <>
              <span className="sk-scheduler__rank">{index + 1}</span>
              <span className="sk-scheduler__main">
                <span className="sk-scheduler__row">
                  <strong>{entry.title}</strong>
                  <span
                    className={`sk-scheduler__status sk-scheduler__status--${status}`}
                  >
                    {STATUS_LABEL[status]}
                  </span>
                  <span className="sk-scheduler__score">{score}</span>
                </span>
                {entry.subtitle ? (
                  <small className="sk-scheduler__sub">{entry.subtitle}</small>
                ) : null}
                <span
                  className="sk-scheduler__bar"
                  role="meter"
                  aria-valuenow={score}
                  aria-valuemin={0}
                  aria-valuemax={100}
                  aria-label={`نتيجة ${entry.title}`}
                >
                  <span
                    style={
                      {
                        width: `${score}%`,
                        ...(entry.accent ? { background: entry.accent } : {}),
                      } as CSSProperties
                    }
                  />
                </span>
                {entry.reasons.length > 0 ? (
                  <span className="sk-scheduler__reasons">
                    {entry.reasons.map((reason) => (
                      <span key={reason} className="sk-scheduler__reason">
                        {reason}
                      </span>
                    ))}
                  </span>
                ) : null}
              </span>
            </>
          );
          return (
            <li
              key={entry.id}
              className={index === 0 ? 'is-winner' : undefined}
            >
              {onSelect ? (
                <button
                  type="button"
                  className="sk-scheduler__entry"
                  onClick={() => onSelect(entry)}
                >
                  {row}
                </button>
              ) : (
                <div className="sk-scheduler__entry">{row}</div>
              )}
            </li>
          );
        })}
      </ol>
      {ranked.length === 0 ? (
        <p className="sk-scheduler__empty">مفيش أنشطة مجدولة — الجزيرة هادية.</p>
      ) : null}
    </section>
  );
}

/* ------------------------------------------------ animated backdrop */
export type SukoonBackdropVariant = 'meadow' | 'dawn' | 'ivory' | 'olive-night';

export interface SukoonAnimatedBackdropProps {
  variant?: SukoonBackdropVariant;
  /** Photo URL washed under the calm layers; omit for pure gradient. */
  src?: string;
  /** Slow sage/gold drift. Off (or reduced-motion) = still wash. */
  animated?: boolean;
  /** Wash strength 0..1.5. */
  intensity?: number;
  children?: ReactNode;
  className?: string;
}

/**
 * The v19 calm backdrop: layered sage / ivory / gold washes drifting
 * very slowly over an optional photo. Glass sits on top; the
 * backdrop itself never blurs and never glows.
 */
export function SukoonAnimatedBackdrop({
  variant = 'meadow',
  src,
  animated = true,
  intensity = 1,
  children,
  className,
}: SukoonAnimatedBackdropProps) {
  const style = {
    '--sk-backdrop-intensity': Math.max(0, Math.min(1.5, intensity)),
    ...(src ? { backgroundImage: `url(${src})` } : {}),
  } as CSSProperties;
  return (
    <div
      className={
        `sk-animated-backdrop sk-animated-backdrop--${variant}` +
        `${src ? ' sk-animated-backdrop--photo' : ''}` +
        `${animated ? ' is-animated' : ''}` +
        `${className ? ` ${className}` : ''}`
      }
      style={style}
    >
      <div className="sk-animated-backdrop__wash sk-animated-backdrop__wash--sage" aria-hidden />
      <div className="sk-animated-backdrop__wash sk-animated-backdrop__wash--gold" aria-hidden />
      <div className="sk-animated-backdrop__wash sk-animated-backdrop__wash--veil" aria-hidden />
      <div className="sk-animated-backdrop__content">{children}</div>
    </div>
  );
}

/* ------------------------------------------------- traveling morph */
export type SukoonTravelingStage = 'island' | 'widget' | 'lock';

export interface SukoonTravelingMorphProps {
  title: string;
  subtitle?: string;
  icon?: ReactNode;
  /** 0..1 progress shown in every stage. */
  progress?: number;
  valueText?: string;
  stage?: SukoonTravelingStage;
  defaultStage?: SukoonTravelingStage;
  onStageChange?: (stage: SukoonTravelingStage) => void;
  /** Show the stage switcher chips under the morph. */
  showSwitcher?: boolean;
  className?: string;
}

const STAGE_LABEL: Record<SukoonTravelingStage, string> = {
  island: 'الجزيرة',
  widget: 'الودجت',
  lock: 'شاشة القفل',
};

const STAGES: SukoonTravelingStage[] = ['island', 'widget', 'lock'];

/**
 * One live activity traveling between surfaces: black island pill →
 * home-screen glass widget → lock-screen card. A single element
 * morphs (size, petal radius, fill) with a calm CSS transition;
 * content layers cross-fade. No glow, no bounce.
 */
export function SukoonTravelingMorph({
  title,
  subtitle,
  icon,
  progress,
  valueText,
  stage: stageProp,
  defaultStage = 'island',
  onStageChange,
  showSwitcher = true,
  className,
}: SukoonTravelingMorphProps) {
  const [ownStage, setOwnStage] = useState<SukoonTravelingStage>(defaultStage);
  const stage = stageProp ?? ownStage;
  const pick = (next: SukoonTravelingStage) => {
    setOwnStage(next);
    onStageChange?.(next);
  };
  const pct =
    progress == null ? null : Math.max(0, Math.min(100, Math.round(progress * 100)));
  return (
    <div
      className={`sk-traveling-morph${className ? ` ${className}` : ''}`}
      dir="rtl"
    >
      <div
        className={`sk-traveling-morph__surface sk-traveling-morph__surface--${stage}`}
        aria-live="polite"
        aria-label={`${STAGE_LABEL[stage]}: ${title}`}
      >
        <span className="sk-traveling-morph__icon">{icon ?? '●'}</span>
        <span className="sk-traveling-morph__text">
          <strong>{title}</strong>
          {subtitle ? <small>{subtitle}</small> : null}
          {stage !== 'island' && pct != null ? (
            <span className="sk-traveling-morph__bar" aria-hidden>
              <span style={{ width: `${pct}%` }} />
            </span>
          ) : null}
        </span>
        {valueText ? (
          <span className="sk-traveling-morph__value">{valueText}</span>
        ) : pct != null ? (
          <span className="sk-traveling-morph__value">{pct}٪</span>
        ) : null}
        <span className="sk-traveling-morph__seed" aria-hidden />
      </div>
      {showSwitcher ? (
        <div className="sk-traveling-morph__switcher" role="group" aria-label="سطح العرض">
          {STAGES.map((s) => (
            <button
              key={s}
              type="button"
              aria-pressed={s === stage}
              className={s === stage ? 'is-active' : undefined}
              onClick={() => pick(s)}
            >
              {STAGE_LABEL[s]}
            </button>
          ))}
        </div>
      ) : null}
    </div>
  );
}

/* ------------------------------------------------------ kit minis */
export interface SukoonBankMiniCardProps {
  balance?: string;
  currency?: string;
  holder?: string;
  last4?: string;
  /** e.g. '+٢٫٤٪ الأسبوع ده' */
  delta?: string;
  onClick?: () => void;
  className?: string;
}

/** Bank kit mini card: quiet olive glass, balance first. */
export function SukoonBankMiniCard({
  balance = '١٢٬٤٨٠',
  currency = 'ج.م',
  holder = 'حساب سكون',
  last4 = '٤٢١٠',
  delta,
  onClick,
  className,
}: SukoonBankMiniCardProps) {
  const body = (
    <>
      <span className="sk-kit-mini__head">
        <span className="sk-kit-mini__icon" aria-hidden>◍</span>
        <span>{holder}</span>
        <span className="sk-kit-mini__seed" aria-hidden />
      </span>
      <span className="sk-kit-mini__value">
        {balance} <small>{currency}</small>
      </span>
      <span className="sk-kit-mini__foot">
        <span dir="ltr">•••• {last4}</span>
        {delta ? <span className="sk-kit-mini__delta">{delta}</span> : null}
      </span>
    </>
  );
  const cls = `sk-kit-mini sk-kit-mini--bank${className ? ` ${className}` : ''}`;
  return onClick ? (
    <button type="button" className={cls} dir="rtl" onClick={onClick}>
      {body}
    </button>
  ) : (
    <section className={cls} dir="rtl" aria-label={holder}>
      {body}
    </section>
  );
}

export interface SukoonHealthMiniCardProps {
  steps?: number;
  stepGoal?: number;
  heartRate?: number;
  sleepHours?: string;
  onClick?: () => void;
  className?: string;
}

/** Health kit mini card: steps ring-bar, heart, sleep. */
export function SukoonHealthMiniCard({
  steps = 6420,
  stepGoal = 8000,
  heartRate = 68,
  sleepHours = '٧:٢٠',
  onClick,
  className,
}: SukoonHealthMiniCardProps) {
  const pct = Math.max(0, Math.min(100, Math.round((steps / stepGoal) * 100)));
  const body = (
    <>
      <span className="sk-kit-mini__head">
        <span className="sk-kit-mini__icon" aria-hidden>♥</span>
        <span>صحتك النهاردة</span>
        <span className="sk-kit-mini__seed" aria-hidden />
      </span>
      <span className="sk-kit-mini__value">
        {steps.toLocaleString('ar-EG')} <small>خطوة</small>
      </span>
      <span
        className="sk-kit-mini__bar"
        role="meter"
        aria-valuenow={pct}
        aria-valuemin={0}
        aria-valuemax={100}
        aria-label="تقدّم هدف الخطوات"
      >
        <span style={{ width: `${pct}%` }} />
      </span>
      <span className="sk-kit-mini__foot">
        <span>نبض {heartRate.toLocaleString('ar-EG')}</span>
        <span>نوم {sleepHours}</span>
      </span>
    </>
  );
  const cls = `sk-kit-mini sk-kit-mini--health${className ? ` ${className}` : ''}`;
  return onClick ? (
    <button type="button" className={cls} dir="rtl" onClick={onClick}>
      {body}
    </button>
  ) : (
    <section className={cls} dir="rtl" aria-label="صحتك النهاردة">
      {body}
    </section>
  );
}

export interface SukoonLearningMiniCardProps {
  course?: string;
  lesson?: string;
  /** 0..1 course progress. */
  progress?: number;
  streakDays?: number;
  onClick?: () => void;
  className?: string;
}

/** Learning kit mini card: course progress + calm streak. */
export function SukoonLearningMiniCard({
  course = 'أساسيات التصميم الهادئ',
  lesson = 'الدرس الجاي: التباين والمساحة',
  progress = 0.62,
  streakDays = 6,
  onClick,
  className,
}: SukoonLearningMiniCardProps) {
  const pct = Math.max(0, Math.min(100, Math.round(progress * 100)));
  const body = (
    <>
      <span className="sk-kit-mini__head">
        <span className="sk-kit-mini__icon" aria-hidden>✦</span>
        <span>{course}</span>
        <span className="sk-kit-mini__seed" aria-hidden />
      </span>
      <span className="sk-kit-mini__value">
        {pct.toLocaleString('ar-EG')}٪ <small>من الكورس</small>
      </span>
      <span
        className="sk-kit-mini__bar"
        role="meter"
        aria-valuenow={pct}
        aria-valuemin={0}
        aria-valuemax={100}
        aria-label="تقدّم الكورس"
      >
        <span style={{ width: `${pct}%` }} />
      </span>
      <span className="sk-kit-mini__foot">
        <span>{lesson}</span>
        <span className="sk-kit-mini__delta">
          {streakDays.toLocaleString('ar-EG')} أيام متتالية
        </span>
      </span>
    </>
  );
  const cls = `sk-kit-mini sk-kit-mini--learning${className ? ` ${className}` : ''}`;
  return onClick ? (
    <button type="button" className={cls} dir="rtl" onClick={onClick}>
      {body}
    </button>
  ) : (
    <section className={cls} dir="rtl" aria-label={course}>
      {body}
    </section>
  );
}
