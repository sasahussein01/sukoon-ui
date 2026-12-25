import {
  useState,
  type ButtonHTMLAttributes,
  type CSSProperties,
  type HTMLAttributes,
  type InputHTMLAttributes,
  type ReactNode,
} from 'react';

/**
 * Glass Island — web twins of the Flutter SukoonGlass* / SukoonIsland.
 * v16 parity: glass v5 + island v5 tokens (sukoon-tokens glass/island):
 * light-glass blur tier, seed-tinted glass, island compact/expanded/split.
 * Calm frosted matte glass, black island pill, petal + gold seed subtle.
 * No glow, no aurora: depth is blur + tint + hairline edge + soft shadow.
 * Import the stylesheet once: `import '@sukoon/ui-web/css'`.
 */

export type SukoonGlassPresetName =
  | 'ivoryGlass'
  | 'sageGlass'
  | 'onyxOliveGlass'
  | 'midnightGlass';

function cx(...parts: Array<string | false | undefined>): string {
  return parts.filter(Boolean).join(' ');
}

/* ---------------------------------------------------------- Glass surface */
export type SukoonGlassTone = 'default' | 'strong' | 'soft' | 'light' | 'seed' | 'seed-strong';

export interface SukoonGlassSurfaceProps extends HTMLAttributes<HTMLDivElement> {
  /** default = card tint · strong = sheet/dialog · soft = quiet ·
   *  light = light-glass blur tier (10px) · seed/seed-strong = seed-tinted */
  tone?: SukoonGlassTone;
  /** Pill radius instead of the petal radius. */
  pill?: boolean;
  /** Hero padding (26px) instead of card padding (22px). */
  hero?: boolean;
}

export function SukoonGlassSurface({
  tone = 'default',
  pill = false,
  hero = false,
  className,
  ...rest
}: SukoonGlassSurfaceProps) {
  return (
    <div
      className={cx(
        'sk-glass-surface',
        'sk-glass-card',
        tone !== 'default' && `sk-glass-surface--${tone}`,
        pill && 'sk-glass-surface--pill',
        hero && 'sk-glass-card--hero',
        className,
      )}
      {...rest}
    />
  );
}

/** The small gold seed half-dot. Functional only: selection, status, primary. */
export function SukoonGlassSeed({ className, style }: { className?: string; style?: CSSProperties }) {
  return <span className={cx('sk-glass-seed', className)} style={style} aria-hidden="true" />;
}

/** Quiet sage/ivory wash the glass floats over. `fixed` pins it behind the page. */
export type SukoonGlassWash = 'ivory' | 'sage' | 'onyx-olive' | 'midnight';

export function SukoonGlassBackdrop({
  fixed = false,
  wash,
  className,
  ...rest
}: HTMLAttributes<HTMLDivElement> & { fixed?: boolean; wash?: SukoonGlassWash }) {
  return (
    <div
      className={cx(
        'sk-glass-backdrop',
        wash && `sk-glass-backdrop--${wash}`,
        fixed && 'sk-glass-backdrop--fixed',
        className,
      )}
      aria-hidden={fixed || undefined}
      {...rest}
    />
  );
}

/* ----------------------------------------------------------------- Button */
export interface SukoonGlassButtonProps extends ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: 'glass' | 'primary' | 'black';
  size?: 'md' | 'sm';
  block?: boolean;
}

export function SukoonGlassButton({
  variant = 'glass',
  size = 'md',
  block = false,
  type = 'button',
  className,
  ...rest
}: SukoonGlassButtonProps) {
  return (
    <button
      type={type}
      className={cx(
        'sk-glass-btn',
        variant !== 'glass' && `sk-glass-btn--${variant}`,
        size === 'sm' && 'sk-glass-btn--sm',
        block && 'sk-glass-btn--block',
        className,
      )}
      {...rest}
    />
  );
}

/* ----------------------------------------------------------------- Toggle */
export interface SukoonGlassToggleProps {
  checked?: boolean;
  defaultChecked?: boolean;
  onCheckedChange?: (checked: boolean) => void;
  'aria-label'?: string;
  className?: string;
  style?: CSSProperties;
}

export function SukoonGlassToggle({
  checked: checkedProp,
  defaultChecked = false,
  onCheckedChange,
  className,
  style,
  ...rest
}: SukoonGlassToggleProps) {
  const [state, setState] = useState(defaultChecked);
  const checked = checkedProp ?? state;
  return (
    <button
      type="button"
      role="switch"
      aria-checked={checked}
      className={cx('sk-glass-toggle', className)}
      style={style}
      onClick={() => {
        setState(!checked);
        onCheckedChange?.(!checked);
      }}
      {...rest}
    />
  );
}

/* ----------------------------------------------------------------- Slider */
export interface SukoonGlassSliderProps
  extends Omit<InputHTMLAttributes<HTMLInputElement>, 'type'> {
  /** 0..100 fill shown on the track (kept in sync when uncontrolled). */
  value?: number;
  defaultValue?: number;
}

export function SukoonGlassSlider({
  value: valueProp,
  defaultValue = 50,
  min = 0,
  max = 100,
  onChange,
  className,
  style,
  ...rest
}: SukoonGlassSliderProps) {
  const [state, setState] = useState(defaultValue);
  const value = valueProp ?? state;
  const pct = ((value - Number(min)) / (Number(max) - Number(min) || 1)) * 100;
  return (
    <input
      type="range"
      className={cx('sk-glass-slider', className)}
      min={min}
      max={max}
      value={value}
      style={{ '--sk-glass-slider-value': `${pct}%`, ...style } as CSSProperties}
      onChange={(e) => {
        setState(Number(e.target.value));
        onChange?.(e);
      }}
      {...rest}
    />
  );
}

/* ------------------------------------------------------------ Input / Chip */
export type SukoonGlassInputProps = InputHTMLAttributes<HTMLInputElement>;

export function SukoonGlassInput({ className, ...rest }: SukoonGlassInputProps) {
  return <input className={cx('sk-glass-input', className)} {...rest} />;
}

export interface SukoonGlassChipProps extends ButtonHTMLAttributes<HTMLButtonElement> {
  selected?: boolean;
}

export function SukoonGlassChip({
  selected = false,
  type = 'button',
  className,
  ...rest
}: SukoonGlassChipProps) {
  return (
    <button
      type={type}
      aria-pressed={selected}
      className={cx('sk-glass-chip', selected && 'sk-glass-chip--selected', className)}
      {...rest}
    />
  );
}

/* ------------------------------------------------------- Island (V4 states) */
export type SukoonIslandState = 'compact' | 'expanded' | 'split';

export interface SukoonIslandProps {
  /** compact = black pill · expanded = petal card · split = two mini-pills */
  state?: SukoonIslandState;
  /** Leading icon disc (expanded/compact), e.g. a music glyph. */
  icon?: ReactNode;
  title?: ReactNode;
  subtitle?: ReactNode;
  /** Trailing slot, e.g. equaliser bars or a timer. */
  trailing?: ReactNode;
  /** Second activity for the split state. */
  split?: { title: ReactNode; trailing?: ReactNode };
  /** Expanded body. */
  children?: ReactNode;
  onClick?: () => void;
  className?: string;
  style?: CSSProperties;
}

/** Web twin of SukoonIslandV4: one black pill, three calm states. */
export function SukoonIsland({
  state = 'compact',
  icon,
  title,
  subtitle,
  trailing,
  split,
  children,
  onClick,
  className,
  style,
}: SukoonIslandProps) {
  if (state === 'split') {
    return (
      <span className={cx('sk-glass-island-split', className)} style={style} role="status">
        <span className="sk-glass-island sk-glass-island--compact">
          {icon ? <span className="sk-glass-island__icon">{icon}</span> : <SukoonGlassSeed />}
          <span className="sk-glass-island__title">{title}</span>
          {trailing}
        </span>
        <span className="sk-glass-island sk-glass-island--compact">
          <span className="sk-glass-island__title">{split?.title}</span>
          {split?.trailing}
        </span>
      </span>
    );
  }
  const Tag = onClick ? 'button' : 'div';
  return (
    <Tag
      type={onClick ? 'button' : undefined}
      role={onClick ? undefined : 'status'}
      aria-expanded={state === 'expanded' ? true : onClick ? false : undefined}
      data-state={state}
      onClick={onClick}
      className={cx(
        'sk-glass-island',
        state === 'expanded' ? 'sk-glass-island--expanded' : 'sk-glass-island--compact',
        className,
      )}
      style={style}
    >
      <span className="sk-glass-island__row">
        {icon ? <span className="sk-glass-island__icon">{icon}</span> : <SukoonGlassSeed />}
        <span>
          <span className="sk-glass-island__title">{title}</span>
          {subtitle ? <span className="sk-glass-island__sub"> · {subtitle}</span> : null}
        </span>
        <span className="sk-glass-island__spacer" />
        {trailing}
      </span>
      {state === 'expanded' ? children : null}
    </Tag>
  );
}

/** Calm equaliser bars for the island trailing slot. */
export function SukoonIslandBars() {
  return (
    <span className="sk-glass-island__bars" aria-hidden="true">
      <i />
      <i />
      <i />
      <i />
    </span>
  );
}

/* ------------------------------------------------------------------- Dock */
export interface SukoonGlassDockItem<T extends string = string> {
  value: T;
  label: ReactNode;
  icon?: ReactNode;
}

export interface SukoonGlassDockProps<T extends string = string> {
  items: SukoonGlassDockItem<T>[];
  value?: T;
  defaultValue?: T;
  onChange?: (value: T) => void;
  /** Pin to the bottom of the viewport (safe-area aware). */
  fixed?: boolean;
  /** Gold seed dot under the active item (v16 seed dock). */
  seedTint?: boolean;
  'aria-label'?: string;
  className?: string;
}

export function SukoonGlassDock<T extends string = string>({
  items,
  value: valueProp,
  defaultValue,
  onChange,
  fixed = false,
  seedTint = false,
  className,
  ...rest
}: SukoonGlassDockProps<T>) {
  const [state, setState] = useState<T | undefined>(defaultValue ?? items[0]?.value);
  const value = valueProp ?? state;
  return (
    <nav
      className={cx(
        'sk-glass-dock',
        fixed && 'sk-glass-dock--fixed',
        seedTint && 'sk-glass-dock--seed',
        className,
      )}
      {...rest}
    >
      {items.map((item) => (
        <button
          key={item.value}
          type="button"
          aria-current={item.value === value ? 'page' : undefined}
          className={cx(
            'sk-glass-dock__item',
            item.value === value && 'sk-glass-dock__item--active',
          )}
          onClick={() => {
            setState(item.value);
            onChange?.(item.value);
          }}
        >
          {item.icon ? <span className="sk-glass-dock__icon">{item.icon}</span> : null}
          <span>{item.label}</span>
        </button>
      ))}
    </nav>
  );
}

/* --------------------------------------------------------- Sheet / Toast */
export interface SukoonGlassSheetProps extends HTMLAttributes<HTMLDivElement> {
  open: boolean;
  onClose?: () => void;
}

export function SukoonGlassSheet({
  open,
  onClose,
  className,
  children,
  ...rest
}: SukoonGlassSheetProps) {
  if (!open) return null;
  return (
    <>
      <div className="sk-glass-scrim" onClick={onClose} aria-hidden="true" />
      <div role="dialog" aria-modal="true" className={cx('sk-glass-sheet', className)} {...rest}>
        <div className="sk-glass-sheet__grabber" aria-hidden="true" />
        {children}
      </div>
    </>
  );
}

export function SukoonGlassToast({
  className,
  ...rest
}: HTMLAttributes<HTMLDivElement>) {
  return <div role="status" className={cx('sk-glass-toast', className)} {...rest} />;
}

/* ==========================================================================
   v15 — Island v5 live states + glass completeness (search, segmented,
   progress ring, avatar, list tile, badge, fab, dialog). RTL/Arabic first:
   logical properties in CSS mirror petal/seed/chevron/turn-arrow for free.
   ========================================================================== */
export type SukoonIslandKind =
  | 'call' | 'timer' | 'charging' | 'face-unlock' | 'share'
  | 'recording' | 'navigation' | 'score' | 'crypto' | 'agent';

export type SukoonIslandV5State = 'compact' | 'expanded' | 'split';

export interface SukoonIslandV5Props {
  kind: SukoonIslandKind;
  /** v16 explicit state; supersedes `expanded` when set. Split renders a
   *  second mini-pill (splitTitle) beside the main pill. */
  state?: SukoonIslandV5State;
  splitTitle?: ReactNode;
  expanded?: boolean;
  /** Petal avatar: initials text or an <img>. Defaults per kind (seed/check). */
  avatar?: ReactNode;
  title?: ReactNode;
  subtitle?: ReactNode;
  /** Trailing value: timer, %, score, price… (tabular numerals). */
  value?: ReactNode;
  /** 0..100 meter (charging / share / timer progress). */
  meter?: number;
  /** Crypto/score delta, e.g. "+٢٫٤٪"; sign picks the calm up/down colour. */
  delta?: ReactNode;
  deltaDirection?: 'up' | 'down';
  onAccept?: () => void;
  onDecline?: () => void;
  acceptLabel?: string;
  declineLabel?: string;
  onClick?: () => void;
  children?: ReactNode;
  className?: string;
  style?: CSSProperties;
}

/** Island v5: one black pill, ten live kinds. Calm settle, no glow. */
export function SukoonIslandV5({
  kind, state, splitTitle, expanded: expandedProp = false, avatar, title, subtitle, value, meter,
  delta, deltaDirection = 'up', onAccept, onDecline,
  acceptLabel = 'قبول', declineLabel = 'رفض',
  onClick, children, className, style,
}: SukoonIslandV5Props) {
  const expanded = state ? state === 'expanded' : expandedProp;
  const leading =
    avatar != null ? <span className="sk-island5__avatar">{avatar}</span>
    : kind === 'recording' ? <span className="sk-island5__rec-dot" aria-hidden="true" />
    : kind === 'face-unlock' ? <span className="sk-island5__check" aria-hidden="true">✓</span>
    : kind === 'navigation' ? <span className="sk-island5__arrow sk-island5__arrow--turn" aria-hidden="true">➤</span>
    : <SukoonGlassSeed />;
  const trailing =
    kind === 'call' && (onAccept || onDecline) ? (
      <>
        {onDecline ? <button type="button" className="sk-island5__action sk-island5__action--decline" aria-label={declineLabel} onClick={onDecline}>✕</button> : null}
        {onAccept ? <button type="button" className="sk-island5__action sk-island5__action--accept" aria-label={acceptLabel} onClick={onAccept}>✓</button> : null}
      </>
    ) : kind === 'recording' ? <span className="sk-island5__wave" aria-hidden="true"><i /><i /><i /><i /><i /></span>
    : kind === 'agent' && value == null ? <span className="sk-island5__dots" aria-hidden="true"><i /><i /><i /></span>
    : delta != null ? <span className={`sk-island5__delta sk-island5__delta--${deltaDirection}`}>{delta}</span>
    : value != null ? <span className="sk-island5__value">{value}</span>
    : null;
  const Tag = onClick ? 'button' : 'div';
  const pill = (
    <Tag
      type={onClick ? 'button' : undefined}
      role={onClick ? undefined : 'status'}
      aria-expanded={onClick ? expanded : undefined}
      data-kind={kind}
      data-state={state ?? (expanded ? 'expanded' : 'compact')}
      onClick={onClick}
      className={cx('sk-island5', `sk-island5--${kind}`, expanded && 'sk-island5--expanded', className)}
      style={style}
    >
      <span className="sk-island5__row">
        {leading}
        <span>
          {title != null ? <span className="sk-island5__title">{title}</span> : null}
          {subtitle != null ? <span className="sk-island5__sub"> · {subtitle}</span> : null}
        </span>
        {trailing}
      </span>
      {meter != null ? (
        <span className="sk-island5__meter" role="progressbar"
          aria-valuenow={Math.round(Math.min(100, Math.max(0, meter)))} aria-valuemin={0} aria-valuemax={100}>
          <span className="sk-island5__meter-fill"
            style={{ '--sk-island-meter': `${Math.min(100, Math.max(0, meter))}%` } as CSSProperties} />
        </span>
      ) : null}
      {expanded ? children : null}
    </Tag>
  );
  if (state === 'split') {
    return (
      <span className="sk-island5-split" role="status">
        {pill}
        <span className="sk-island5" data-state="compact">
          <SukoonGlassSeed />
          <span className="sk-island5__title">{splitTitle}</span>
        </span>
      </span>
    );
  }
  return pill;
}

/* ------------------------------------------------------------- Glass search */
export interface SukoonGlassSearchProps extends Omit<InputHTMLAttributes<HTMLInputElement>, 'type'> {
  onClear?: () => void;
  clearLabel?: string;
}
export function SukoonGlassSearch({ onClear, clearLabel = 'مسح البحث', className, ...rest }: SukoonGlassSearchProps) {
  return (
    <label className={cx('sk-glass-search', className)}>
      <span className="sk-glass-search__icon" aria-hidden="true">⌕</span>
      <input type="search" {...rest} />
      {onClear ? (
        <button type="button" className="sk-glass-search__clear" aria-label={clearLabel}
          onClick={(e) => { e.preventDefault(); onClear(); }}>✕</button>
      ) : null}
    </label>
  );
}

/* ---------------------------------------------------------- Glass segmented */
export interface SukoonGlassSegmentedProps<T extends string = string> {
  options: Array<{ value: T; label: ReactNode }>;
  value?: T;
  defaultValue?: T;
  onChange?: (value: T) => void;
  'aria-label'?: string;
  className?: string;
}
export function SukoonGlassSegmented<T extends string = string>({
  options, value: valueProp, defaultValue, onChange, className, ...rest
}: SukoonGlassSegmentedProps<T>) {
  const [state, setState] = useState<T | undefined>(defaultValue ?? options[0]?.value);
  const value = valueProp ?? state;
  return (
    <div role="tablist" className={cx('sk-glass-segmented', className)} {...rest}>
      {options.map((o) => (
        <button key={o.value} type="button" role="tab"
          aria-selected={o.value === value}
          className={cx('sk-glass-segmented__item', o.value === value && 'sk-glass-segmented__item--selected')}
          onClick={() => { setState(o.value); onChange?.(o.value); }}>
          {o.label}
        </button>
      ))}
    </div>
  );
}

/* ------------------------------------------------------- Glass progress ring */
export interface SukoonGlassProgressRingProps {
  /** 0..100 */
  value: number;
  size?: number;
  label?: ReactNode;
  'aria-label'?: string;
  className?: string;
}
export function SukoonGlassProgressRing({ value, size = 76, label, className, ...rest }: SukoonGlassProgressRingProps) {
  const v = Math.min(100, Math.max(0, value));
  return (
    <span className={cx('sk-glass-ring-wrap', className)} role="progressbar"
      aria-valuenow={Math.round(v)} aria-valuemin={0} aria-valuemax={100} {...rest}>
      <span className="sk-glass-ring" aria-hidden="true"
        style={{ '--sk-ring-size': `${size}px`, '--sk-ring-value': v } as CSSProperties} />
      <span className="sk-glass-ring__label">{label ?? `${Math.round(v)}٪`}</span>
    </span>
  );
}

/* -------------------------------------------------------------- Glass avatar */
export interface SukoonGlassAvatarProps extends HTMLAttributes<HTMLSpanElement> {
  src?: string;
  alt?: string;
  initials?: ReactNode;
  size?: 'sm' | 'md' | 'lg';
  status?: 'online' | 'away' | 'off';
}
export function SukoonGlassAvatar({ src, alt = '', initials, size = 'md', status, className, ...rest }: SukoonGlassAvatarProps) {
  return (
    <span className={cx('sk-glass-avatar', size !== 'md' && `sk-glass-avatar--${size}`, className)} {...rest}>
      {src ? <img src={src} alt={alt} /> : initials}
      {status ? <span className={cx('sk-glass-avatar__status', status !== 'online' && `sk-glass-avatar__status--${status}`)} aria-hidden="true" /> : null}
    </span>
  );
}

/* ------------------------------------------------------------ Glass list tile */
export interface SukoonGlassListTileProps extends Omit<HTMLAttributes<HTMLDivElement>, 'title' | 'onClick'> {
  icon?: ReactNode;
  title: ReactNode;
  subtitle?: ReactNode;
  trailing?: ReactNode;
  chevron?: boolean;
  onClick?: () => void;
}
export function SukoonGlassListTile({ icon, title, subtitle, trailing, chevron = false, onClick, className, ...rest }: SukoonGlassListTileProps) {
  const body = (
    <>
      {icon != null ? <span className="sk-glass-tile__icon" aria-hidden="true">{icon}</span> : null}
      <span className="sk-glass-tile__body">
        <span className="sk-glass-tile__title">{title}</span>
        {subtitle != null ? <span className="sk-glass-tile__sub" style={{ display: 'block' }}>{subtitle}</span> : null}
      </span>
      {trailing != null ? <span className="sk-glass-tile__trailing">{trailing}</span> : null}
      {chevron ? <span className="sk-glass-tile__chevron" aria-hidden="true">›</span> : null}
    </>
  );
  return onClick ? (
    <button type="button" className={cx('sk-glass-tile', className)} onClick={onClick}>{body}</button>
  ) : (
    <div className={cx('sk-glass-tile', className)} {...rest}>{body}</div>
  );
}

/* --------------------------------------------------------------- Glass badge */
export interface SukoonGlassBadgeProps extends HTMLAttributes<HTMLSpanElement> {
  tone?: 'glass' | 'seed' | 'olive' | 'count';
}
export function SukoonGlassBadge({ tone = 'glass', className, ...rest }: SukoonGlassBadgeProps) {
  return <span className={cx('sk-glass-badge', tone !== 'glass' && `sk-glass-badge--${tone}`, className)} {...rest} />;
}

/* ----------------------------------------------------------------- Glass fab */
export interface SukoonGlassFabProps extends ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: 'olive' | 'glass';
  extended?: boolean;
  fixed?: boolean;
}
export function SukoonGlassFab({ variant = 'olive', extended = false, fixed = false, type = 'button', className, ...rest }: SukoonGlassFabProps) {
  return (
    <button type={type} className={cx('sk-glass-fab',
      variant === 'glass' && 'sk-glass-fab--glass',
      extended && 'sk-glass-fab--extended', fixed && 'sk-glass-fab--fixed', className)} {...rest} />
  );
}

/* -------------------------------------------------------------- Glass dialog */
export interface SukoonGlassDialogProps extends Omit<HTMLAttributes<HTMLDivElement>, 'title'> {
  open: boolean;
  title?: ReactNode;
  actions?: ReactNode;
  onClose?: () => void;
}
export function SukoonGlassDialog({ open, title, actions, onClose, className, children, ...rest }: SukoonGlassDialogProps) {
  if (!open) return null;
  return (
    <>
      <div className="sk-glass-scrim" onClick={onClose} aria-hidden="true" />
      <div role="dialog" aria-modal="true"
        className={cx('sk-glass-dialog', className)}
        style={{ position: 'fixed', zIndex: 81, insetInline: 0, top: '50%', translate: '0 -50%', marginInline: 'auto' }}
        {...rest}>
        {title != null ? <h2 className="sk-glass-dialog__title">{title}</h2> : null}
        <div className="sk-glass-dialog__body">{children}</div>
        {actions != null ? <div className="sk-glass-dialog__actions">{actions}</div> : null}
      </div>
    </>
  );
}
