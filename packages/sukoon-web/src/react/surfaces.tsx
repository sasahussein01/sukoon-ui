import {
  useState,
  type CSSProperties,
  type HTMLAttributes,
  type ReactNode,
} from 'react';

/* -------------------------------------------------------------------- Card */
export interface CardProps extends HTMLAttributes<HTMLDivElement> {
  tone?: 'surface' | 'tonal' | 'gold';
  flat?: boolean;
  interactive?: boolean;
}

export function Card({
  tone = 'surface',
  flat = false,
  interactive = false,
  className,
  ...rest
}: CardProps) {
  const cls = [
    'sk-card',
    tone !== 'surface' ? `sk-card--${tone}` : '',
    flat ? 'sk-card--flat' : '',
    interactive ? 'sk-card--interactive' : '',
    className,
  ]
    .filter(Boolean)
    .join(' ');
  return <div className={cls} {...rest} />;
}

/* ------------------------------------------------------------------ Avatar */
export interface AvatarProps {
  /** Image URL; falls back to initials from `name`. */
  src?: string;
  name?: string;
  size?: 'sm' | 'md' | 'lg';
  /** Golden status dot. */
  status?: boolean;
  className?: string;
  style?: CSSProperties;
}

export function Avatar({ src, name = '', size = 'md', status, className, style }: AvatarProps) {
  const initials = name
    .trim()
    .split(/\s+/)
    .slice(0, 2)
    .map((part) => part[0])
    .join('');
  return (
    <span
      className={['sk-avatar', size !== 'md' ? `sk-avatar--${size}` : '', className]
        .filter(Boolean)
        .join(' ')}
      style={style}
      role="img"
      aria-label={name || undefined}
    >
      {src ? <img src={src} alt={name} /> : initials}
      {status ? <span className="sk-avatar__status" /> : null}
    </span>
  );
}

/* ---------------------------------------------------------------- Progress */
export interface ProgressProps {
  /** 0..100. Omit for indeterminate. */
  value?: number;
  'aria-label'?: string;
  className?: string;
  style?: CSSProperties;
}

export function Progress({ value, className, style, ...rest }: ProgressProps) {
  const indeterminate = value === undefined;
  const clamped = Math.max(0, Math.min(100, value ?? 0));
  return (
    <div
      role="progressbar"
      aria-valuemin={0}
      aria-valuemax={100}
      aria-valuenow={indeterminate ? undefined : clamped}
      className={[
        'sk-progress',
        indeterminate ? 'sk-progress--indeterminate' : '',
        className,
      ]
        .filter(Boolean)
        .join(' ')}
      style={style}
      {...rest}
    >
      <div
        className="sk-progress__bar"
        style={
          indeterminate
            ? undefined
            : ({ '--sk-progress-value': `${clamped}%` } as CSSProperties)
        }
      />
    </div>
  );
}

/* ------------------------------------------------------------------ Island */
/** Floating pill that blooms open on tap (Dynamic-Island style). */
export interface IslandProps {
  /** Compact content shown while collapsed. */
  compact: ReactNode;
  /** Brand logo slot (e.g. <BrandIcon brand="whatsapp" />) shown in a disc. */
  logo?: ReactNode;
  /** Expanded content; enables tap-to-expand. */
  children?: ReactNode;
  expanded?: boolean;
  defaultExpanded?: boolean;
  onExpandedChange?: (expanded: boolean) => void;
  className?: string;
}

export function Island({
  compact,
  logo,
  children,
  expanded: expandedProp,
  defaultExpanded = false,
  onExpandedChange,
  className,
}: IslandProps) {
  const [state, setState] = useState(defaultExpanded);
  const expanded = expandedProp ?? state;
  const toggle = () => {
    if (!children) return;
    setState(!expanded);
    onExpandedChange?.(!expanded);
  };
  return (
    <div
      role={children ? 'button' : 'status'}
      tabIndex={children ? 0 : undefined}
      aria-expanded={children ? expanded : undefined}
      className={['sk-island', expanded ? 'sk-island--expanded' : '', className]
        .filter(Boolean)
        .join(' ')}
      onClick={toggle}
      onKeyDown={(e) => {
        if (e.key === 'Enter' || e.key === ' ') {
          e.preventDefault();
          toggle();
        }
      }}
    >
      {logo ? <span className="sk-island__logo">{logo}</span> : <span className="sk-island__dot" />}
      <span className="sk-island__compact">{compact}</span>
      {children ? <div className="sk-island__expanded">{children}</div> : null}
    </div>
  );
}

/* --------------------------------------------------------------- BottomNav */
export interface BottomNavItem<T extends string = string> {
  value: T;
  label: ReactNode;
  icon?: ReactNode;
}

export interface BottomNavProps<T extends string = string> {
  items: BottomNavItem<T>[];
  value?: T;
  defaultValue?: T;
  onChange?: (value: T) => void;
  floating?: boolean;
  'aria-label'?: string;
  className?: string;
}

export function BottomNav<T extends string = string>({
  items,
  value: valueProp,
  defaultValue,
  onChange,
  floating = false,
  className,
  ...rest
}: BottomNavProps<T>) {
  const [state, setState] = useState<T | undefined>(defaultValue ?? items[0]?.value);
  const value = valueProp ?? state;
  return (
    <nav
      className={['sk-bottom-nav', floating ? 'sk-bottom-nav--floating' : '', className]
        .filter(Boolean)
        .join(' ')}
      {...rest}
    >
      {items.map((item) => (
        <button
          key={item.value}
          type="button"
          aria-current={item.value === value ? 'page' : undefined}
          className={`sk-bottom-nav__item${
            item.value === value ? ' sk-bottom-nav__item--active' : ''
          }`}
          onClick={() => {
            setState(item.value);
            onChange?.(item.value);
          }}
        >
          {item.icon ? <span className="sk-bottom-nav__icon">{item.icon}</span> : null}
          <span className="sk-bottom-nav__label">{item.label}</span>
        </button>
      ))}
    </nav>
  );
}
