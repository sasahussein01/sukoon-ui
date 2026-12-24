import type { CSSProperties, HTMLAttributes, ReactNode } from 'react';
import { Avatar, type AvatarProps } from './surfaces';

/* -------------------------------------------------------------------- Badge */
export interface BadgeProps extends HTMLAttributes<HTMLSpanElement> {
  tone?: 'primary' | 'gold' | 'success' | 'error' | 'outline';
}

export function Badge({ tone = 'primary', className, ...rest }: BadgeProps) {
  return (
    <span
      className={['sk-badge', tone !== 'primary' ? `sk-badge--${tone}` : '', className].filter(Boolean).join(' ')}
      {...rest}
    />
  );
}

/* -------------------------------------------------------------- AvatarStack */
export function AvatarStack({
  people, max = 4, size = 'sm', className,
}: {
  people: AvatarProps[];
  max?: number;
  size?: AvatarProps['size'];
  className?: string;
}) {
  const shown = people.slice(0, max);
  const extra = people.length - shown.length;
  return (
    <span className={['sk-avatar-stack', className].filter(Boolean).join(' ')}>
      {shown.map((person, i) => <Avatar key={i} size={size} {...person} />)}
      {extra > 0 ? <Avatar size={size} name={`+${extra}`} /> : null}
    </span>
  );
}

/* ------------------------------------------------------------ Progress ring */
export interface ProgressRingProps {
  /** 0..100 */
  value: number;
  size?: number;
  strokeWidth?: number;
  label?: ReactNode;
  'aria-label'?: string;
  className?: string;
}

export function ProgressRing({
  value, size = 96, strokeWidth = 9, label, className, ...rest
}: ProgressRingProps) {
  const clamped = Math.max(0, Math.min(100, value));
  const radius = (size - strokeWidth) / 2;
  const circumference = 2 * Math.PI * radius;
  return (
    <span
      role="progressbar"
      aria-valuemin={0}
      aria-valuemax={100}
      aria-valuenow={clamped}
      aria-label={rest['aria-label'] ?? `${clamped}%`}
      className={['sk-ring-progress', className].filter(Boolean).join(' ')}
      style={{ width: size, height: size }}
    >
      <svg width={size} height={size} aria-hidden="true">
        <defs>
          <linearGradient id="sk-gold-grad" x1="0" y1="0" x2="1" y2="1">
            <stop offset="0%" stopColor="var(--sk-primary)" />
            <stop offset="100%" stopColor="var(--sk-tertiary)" />
          </linearGradient>
        </defs>
        <circle
          className="sk-ring-progress__track"
          cx={size / 2} cy={size / 2} r={radius} strokeWidth={strokeWidth}
        />
        <circle
          className="sk-ring-progress__value"
          cx={size / 2} cy={size / 2} r={radius} strokeWidth={strokeWidth}
          strokeDasharray={circumference}
          strokeDashoffset={circumference * (1 - clamped / 100)}
        />
      </svg>
      <span className="sk-ring-progress__label" style={{ fontSize: size * 0.24 }}>
        {label ?? `${Math.round(clamped)}%`}
      </span>
    </span>
  );
}

/* ---------------------------------------------------------------- Stat card */
export interface StatCardProps extends HTMLAttributes<HTMLDivElement> {
  label: ReactNode;
  value: ReactNode;
  delta?: ReactNode;
  deltaTone?: 'up' | 'down';
  icon?: ReactNode;
  children?: ReactNode;
}

export function StatCard({ label, value, delta, deltaTone = 'up', icon, className, children, ...rest }: StatCardProps) {
  return (
    <div className={['sk-stat', className].filter(Boolean).join(' ')} {...rest}>
      <div className="sk-stat__label">{icon ? <span aria-hidden="true">{icon}</span> : null}{label}</div>
      <div className="sk-stat__value sk-numeric">{value}</div>
      {delta ? <div className={`sk-stat__delta sk-stat__delta--${deltaTone}`}>{delta}</div> : null}
      {children}
    </div>
  );
}

/* ---------------------------------------------------------------- DataTable */
export interface DataColumn<T> {
  key: string;
  header: ReactNode;
  /** Right/end-aligned numeric column. */
  numeric?: boolean;
  render: (row: T) => ReactNode;
}

export interface DataTableProps<T> {
  columns: DataColumn<T>[];
  rows: T[];
  rowKey: (row: T, index: number) => string | number;
  caption?: string;
  className?: string;
}

export function DataTable<T>({ columns, rows, rowKey, caption, className }: DataTableProps<T>) {
  return (
    <div className={['sk-table-wrap', className].filter(Boolean).join(' ')}>
      <table className="sk-table">
        {caption ? <caption className="sk-caption" style={{ textAlign: 'start', padding: '14px 18px 0' }}>{caption}</caption> : null}
        <thead>
          <tr>
            {columns.map((col) => (
              <th key={col.key} scope="col" className={col.numeric ? 'sk-num' : undefined}>{col.header}</th>
            ))}
          </tr>
        </thead>
        <tbody>
          {rows.map((row, i) => (
            <tr key={rowKey(row, i)}>
              {columns.map((col) => (
                <td key={col.key} className={col.numeric ? 'sk-num' : undefined}>{col.render(row)}</td>
              ))}
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}

/* ----------------------------------------------------------------- Skeleton */
export interface SkeletonProps extends HTMLAttributes<HTMLDivElement> {
  width?: number | string;
  height?: number | string;
  shape?: 'bar' | 'circle' | 'petal';
}

export function Skeleton({ width, height = 16, shape = 'bar', className, style, ...rest }: SkeletonProps) {
  const shapeClass = shape === 'circle' ? 'sk-skeleton--circle' : shape === 'petal' ? 'sk-skeleton--petal' : '';
  return (
    <div
      aria-hidden="true"
      className={['sk-skeleton', shapeClass, className].filter(Boolean).join(' ')}
      style={{ width, height, ...style } as CSSProperties}
      {...rest}
    />
  );
}

/* --------------------------------------------------------------- EmptyState */
export interface EmptyStateProps extends Omit<HTMLAttributes<HTMLDivElement>, 'title'> {
  icon?: ReactNode;
  title: ReactNode;
  description?: ReactNode;
  action?: ReactNode;
}

export function EmptyState({ icon = '🌿', title, description, action, className, ...rest }: EmptyStateProps) {
  return (
    <div className={['sk-empty', className].filter(Boolean).join(' ')} {...rest}>
      <div className="sk-empty__art" aria-hidden="true">{icon}</div>
      <h3 className="sk-title" style={{ marginBottom: 8 }}>{title}</h3>
      {description ? <p className="sk-muted" style={{ margin: '0 auto 22px', maxWidth: 420, lineHeight: 1.7 }}>{description}</p> : null}
      {action}
    </div>
  );
}

/* ----------------------------------------------------------------- ListTile */
export interface ListTileProps {
  icon?: ReactNode;
  title: ReactNode;
  subtitle?: ReactNode;
  trailing?: ReactNode;
  href?: string;
  onClick?: () => void;
  className?: string;
}

export function ListTile({ icon, title, subtitle, trailing, href, onClick, className }: ListTileProps) {
  const inner = (
    <>
      {icon ? <span className="sk-list-tile__icon" aria-hidden="true">{icon}</span> : null}
      <span className="sk-list-tile__body">
        <span className="sk-list-tile__title" style={{ display: 'block' }}>{title}</span>
        {subtitle ? <span className="sk-list-tile__sub" style={{ display: 'block' }}>{subtitle}</span> : null}
      </span>
      {trailing}
    </>
  );
  const cls = ['sk-list-tile', className].filter(Boolean).join(' ');
  if (href) return <a href={href} className={cls} onClick={onClick}>{inner}</a>;
  if (onClick) return <button type="button" className={cls} onClick={onClick}>{inner}</button>;
  return <div className={cls}>{inner}</div>;
}
