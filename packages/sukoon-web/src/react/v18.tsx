import { useMemo, useState, type CSSProperties, type ReactNode } from 'react';

/**
 * Sukoon v18 web parity — island multi live activities, home/lock widgets,
 * smart photo backdrop with time-of-day wash, photo theme engine exports,
 * and the visual recipe studio model. Calm frosted glass, no glow.
 */

export type SukoonLiveKind =
  | 'music' | 'delivery' | 'timer' | 'call' | 'workout' | 'flight' | 'recording';
export type SukoonLivePriority = 'critical' | 'high' | 'normal' | 'low';

export interface SukoonLiveActivity {
  id: string;
  kind: SukoonLiveKind;
  title: string;
  subtitle?: string;
  /** 0..1 */
  progress?: number;
  priority?: SukoonLivePriority;
  icon?: ReactNode;
  accent?: string;
}

const PRIORITY_RANK: Record<SukoonLivePriority, number> = {
  critical: 0, high: 1, normal: 2, low: 3,
};

export function sortLiveActivities(list: SukoonLiveActivity[]): SukoonLiveActivity[] {
  return [...list].sort(
    (a, b) => PRIORITY_RANK[a.priority ?? 'normal'] - PRIORITY_RANK[b.priority ?? 'normal'],
  );
}

export interface SukoonIslandMultiProps {
  activities: SukoonLiveActivity[];
  /** Show two activities side by side (split island). */
  split?: boolean;
  onSelect?: (activity: SukoonLiveActivity) => void;
  className?: string;
}

/** Black island pill: top-priority activity expanded, others as stacked dots. */
export function SukoonIslandMulti({ activities, split, onSelect, className }: SukoonIslandMultiProps) {
  const sorted = useMemo(() => sortLiveActivities(activities), [activities]);
  const [open, setOpen] = useState(false);
  const [activeId, setActiveId] = useState<string | undefined>(undefined);
  if (sorted.length === 0) return null;
  const active = sorted.find((a) => a.id === activeId) ?? sorted[0];
  const rest = sorted.filter((a) => a.id !== active.id);
  const shown = split ? sorted.slice(0, 2) : [active];
  return (
    <div className={`sk-island-multi${open ? ' sk-island-multi--open' : ''}${className ? ` ${className}` : ''}`} dir="rtl">
      <button
        type="button"
        className="sk-island-multi__pill"
        aria-expanded={open}
        onClick={() => setOpen((v) => !v)}
      >
        {shown.map((a) => (
          <span key={a.id} className="sk-island-multi__slot">
            <span className="sk-island-multi__icon" style={a.accent ? { color: a.accent } : undefined}>
              {a.icon ?? '●'}
            </span>
            <span className="sk-island-multi__text">
              <strong>{a.title}</strong>
              {a.subtitle ? <small>{a.subtitle}</small> : null}
            </span>
            {a.progress != null ? (
              <span className="sk-island-multi__ring" style={{ '--sk-p': a.progress } as CSSProperties} />
            ) : null}
          </span>
        ))}
        {!split && rest.length > 0 ? (
          <span className="sk-island-multi__stack" aria-label={`${rest.length} أنشطة أخرى`}>
            {rest.slice(0, 3).map((a) => (
              <span key={a.id} className="sk-island-multi__dot" style={a.accent ? { background: a.accent } : undefined} />
            ))}
          </span>
        ) : null}
      </button>
      {open ? (
        <ul className="sk-island-multi__list">
          {sorted.map((a) => (
            <li key={a.id}>
              <button
                type="button"
                className={a.id === active.id ? 'is-active' : undefined}
                onClick={() => { setActiveId(a.id); onSelect?.(a); }}
              >
                <span>{a.icon ?? '●'}</span>
                <span className="sk-island-multi__text">
                  <strong>{a.title}</strong>
                  {a.subtitle ? <small>{a.subtitle}</small> : null}
                </span>
                <span className="sk-island-multi__prio">{a.priority ?? 'normal'}</span>
              </button>
            </li>
          ))}
        </ul>
      ) : null}
    </div>
  );
}

/* ------------------------------------------------------------ widgets */
export type SukoonWidgetSize = 'small' | 'medium' | 'large';

export interface SukoonHomeWidgetProps {
  size?: SukoonWidgetSize;
  title: string;
  value?: string;
  subtitle?: string;
  icon?: ReactNode;
  /** 0..1 ring progress */
  progress?: number;
  children?: ReactNode;
  className?: string;
}

export function SukoonHomeWidget({ size = 'small', title, value, subtitle, icon, progress, children, className }: SukoonHomeWidgetProps) {
  return (
    <section className={`sk-widget sk-widget--${size}${className ? ` ${className}` : ''}`} dir="rtl">
      <header>
        <span className="sk-widget__icon">{icon ?? '●'}</span>
        <span className="sk-widget__title">{title}</span>
        <span className="sk-widget__seed" aria-hidden />
      </header>
      {value ? <p className="sk-widget__value">{value}</p> : null}
      {subtitle ? <p className="sk-widget__sub">{subtitle}</p> : null}
      {progress != null ? (
        <div className="sk-widget__bar"><span style={{ width: `${Math.round(progress * 100)}%` }} /></div>
      ) : null}
      {children}
    </section>
  );
}

export interface SukoonLockLiveActivityProps {
  activity: SukoonLiveActivity;
  actions?: Array<{ label: string; onClick?: () => void }>;
  className?: string;
}

export function SukoonLockLiveActivity({ activity, actions, className }: SukoonLockLiveActivityProps) {
  return (
    <section className={`sk-lock-activity${className ? ` ${className}` : ''}`} dir="rtl">
      <div className="sk-lock-activity__head">
        <span className="sk-island-multi__icon">{activity.icon ?? '●'}</span>
        <span className="sk-island-multi__text">
          <strong>{activity.title}</strong>
          {activity.subtitle ? <small>{activity.subtitle}</small> : null}
        </span>
      </div>
      {activity.progress != null ? (
        <div className="sk-widget__bar"><span style={{ width: `${Math.round(activity.progress * 100)}%` }} /></div>
      ) : null}
      {actions?.length ? (
        <div className="sk-lock-activity__actions">
          {actions.map((a) => (
            <button key={a.label} type="button" onClick={a.onClick}>{a.label}</button>
          ))}
        </div>
      ) : null}
    </section>
  );
}

/* ------------------------------------------- smart backdrop + day wash */
export type SukoonDayPhase = 'dawn' | 'morning' | 'noon' | 'golden' | 'dusk' | 'night';

export function sukoonDayPhase(date: Date): SukoonDayPhase {
  const h = date.getHours();
  if (h < 5) return 'night';
  if (h < 7) return 'dawn';
  if (h < 11) return 'morning';
  if (h < 16) return 'noon';
  if (h < 19) return 'golden';
  if (h < 21) return 'dusk';
  return 'night';
}

export const SUKOON_DAY_WASH: Record<SukoonDayPhase, { color: string; opacity: number }> = {
  dawn: { color: '#e8c9a8', opacity: 0.18 },
  morning: { color: '#f2ead8', opacity: 0.10 },
  noon: { color: '#eef2e4', opacity: 0.06 },
  golden: { color: '#e3b978', opacity: 0.20 },
  dusk: { color: '#8a7a68', opacity: 0.24 },
  night: { color: '#1c2420', opacity: 0.34 },
};

export interface SukoonSmartBackdropProps {
  /** Photo URL; omit for the procedural calm gradient. */
  src?: string;
  /** Calm crop focus 0..1 (from SukoonPhotoAnalyzer calm region center). */
  focusX?: number;
  focusY?: number;
  phase?: SukoonDayPhase;
  children?: ReactNode;
  className?: string;
}

export function SukoonSmartBackdrop({ src, focusX = 0.5, focusY = 0.5, phase, children, className }: SukoonSmartBackdropProps) {
  const wash = SUKOON_DAY_WASH[phase ?? sukoonDayPhase(new Date())];
  const style = {
    '--sk-focus-x': `${Math.round(focusX * 100)}%`,
    '--sk-focus-y': `${Math.round(focusY * 100)}%`,
    '--sk-wash': wash.color,
    '--sk-wash-o': wash.opacity,
    ...(src ? { backgroundImage: `url(${src})` } : {}),
  } as CSSProperties;
  return (
    <div className={`sk-smart-backdrop${src ? ' sk-smart-backdrop--photo' : ''}${className ? ` ${className}` : ''}`} style={style}>
      <div className="sk-smart-backdrop__wash" aria-hidden />
      <div className="sk-smart-backdrop__content">{children}</div>
    </div>
  );
}

/* ------------------------------------------------- photo theme engine */
export interface SukoonPhotoPalette {
  seed: string;
  primary: string;
  secondary: string;
  tertiary: string;
  accent: string;
  surfaceLight: string;
  surfaceDark: string;
  glassTint: string;
}

export const SUKOON_PHOTO_PALETTES: Record<string, SukoonPhotoPalette> = {
  oliveCoast: {
    seed: '#5c6b4c', primary: '#4c5c3e', secondary: '#8a9a72', tertiary: '#c2a15c',
    accent: '#c9a45c', surfaceLight: '#f4f1e6', surfaceDark: '#20261c', glassTint: '#e9e4d2',
  },
  desertDusk: {
    seed: '#a8763e', primary: '#8a5c2e', secondary: '#c49a68', tertiary: '#6b7a5c',
    accent: '#d4a24e', surfaceLight: '#f7efe2', surfaceDark: '#2a2118', glassTint: '#efe0c8',
  },
  sageGarden: {
    seed: '#6d8577', primary: '#54705f', secondary: '#9db3a4', tertiary: '#cbb26a',
    accent: '#c2a15c', surfaceLight: '#f0f3ec', surfaceDark: '#1e2822', glassTint: '#e2ead9',
  },
};

export function sukoonPhotoThemeCss(p: SukoonPhotoPalette): string {
  return [
    ':root {',
    `  --sk-seed: ${p.seed};`,
    `  --sk-primary: ${p.primary};`,
    `  --sk-secondary: ${p.secondary};`,
    `  --sk-tertiary: ${p.tertiary};`,
    `  --sk-accent: ${p.accent};`,
    `  --sk-surface: ${p.surfaceLight};`,
    `  --sk-glass-tint: ${p.glassTint};`,
    '}',
    '[data-theme="dark"] {',
    `  --sk-surface: ${p.surfaceDark};`,
    '}',
  ].join('\n');
}

export function sukoonPhotoThemeJson(p: SukoonPhotoPalette): string {
  return JSON.stringify({ sukoonPhotoTheme: p }, null, 2);
}

/* ---------------------------------------------------- recipe studio */
export type SukoonRecipeBlockType =
  | 'hero' | 'button' | 'toggle' | 'slider' | 'card' | 'island' | 'nav' | 'list' | 'chart';

export interface SukoonRecipeBlock {
  id: string;
  type: SukoonRecipeBlockType;
  label: string;
  props?: Record<string, string | number | boolean>;
}

export interface SukoonCommunityRecipe {
  format: 'sukoon-recipe';
  version: 1;
  name: string;
  author?: string;
  tags?: string[];
  blocks: SukoonRecipeBlock[];
}

export function encodeCommunityRecipe(recipe: SukoonCommunityRecipe): string {
  return JSON.stringify(recipe, null, 2);
}

export function decodeCommunityRecipe(json: string): SukoonCommunityRecipe {
  const data = JSON.parse(json) as Partial<SukoonCommunityRecipe>;
  if (data.format !== 'sukoon-recipe' || !Array.isArray(data.blocks) || typeof data.name !== 'string') {
    throw new Error('Invalid sukoon-recipe file');
  }
  return {
    format: 'sukoon-recipe',
    version: 1,
    name: data.name,
    author: data.author,
    tags: data.tags ?? [],
    blocks: data.blocks,
  };
}
