import type { ReactNode } from 'react';

/**
 * Dependency-free SVG charts in the Sukoon palette — web twins of the
 * Flutter SukoonSparkline / SukoonBarChart / SukoonDonutChart.
 */
const PALETTE = [
  'var(--sk-chart-1)', 'var(--sk-chart-2)', 'var(--sk-chart-3)',
  'var(--sk-chart-4)', 'var(--sk-chart-5)', 'var(--sk-chart-6)',
];

/* ---------------------------------------------------------------- Sparkline */
export interface SparklineProps {
  data: number[];
  height?: number;
  /** Fill under the line with a soft primary→gold wash. Default true. */
  area?: boolean;
  stroke?: string;
  'aria-label'?: string;
  className?: string;
}

export function Sparkline({
  data, height = 64, area = true, stroke = 'var(--sk-primary)', className, ...rest
}: SparklineProps) {
  const width = 320;
  const pad = 6;
  const min = Math.min(...data);
  const max = Math.max(...data);
  const span = max - min || 1;
  const points = data.map((value, i) => {
    const x = pad + (i / Math.max(1, data.length - 1)) * (width - pad * 2);
    const y = pad + (1 - (value - min) / span) * (height - pad * 2);
    return [x, y] as const;
  });
  // Smooth path through midpoints (calm curve, no sharp corners).
  let d = `M ${points[0][0]} ${points[0][1]}`;
  for (let i = 1; i < points.length; i++) {
    const [x, y] = points[i];
    const [px, py] = points[i - 1];
    const mx = (px + x) / 2;
    d += ` Q ${px} ${py} ${mx} ${(py + y) / 2} T ${x} ${y}`;
  }
  const last = points[points.length - 1];
  return (
    <svg
      className={['sk-sparkline', className].filter(Boolean).join(' ')}
      viewBox={`0 0 ${width} ${height}`}
      role="img"
      aria-label={rest['aria-label'] ?? 'رسم بياني مصغر'}
      preserveAspectRatio="none"
      style={{ height }}
    >
      <defs>
        <linearGradient id="sk-spark-fill" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0%" stopColor="var(--sk-primary)" stopOpacity="0.32" />
          <stop offset="100%" stopColor="var(--sk-tertiary)" stopOpacity="0.02" />
        </linearGradient>
      </defs>
      {area ? <path d={`${d} L ${last[0]} ${height} L ${points[0][0]} ${height} Z`} fill="url(#sk-spark-fill)" /> : null}
      <path d={d} fill="none" stroke={stroke} strokeWidth="2.6" strokeLinecap="round" />
      <circle cx={last[0]} cy={last[1]} r="4.5" fill="var(--sk-tertiary)" stroke="var(--sk-surface-container-low)" strokeWidth="2" />
    </svg>
  );
}

/* ----------------------------------------------------------------- BarChart */
export interface BarDatum {
  label: string;
  value: number;
  /** Highlight this bar in gold (e.g. today / peak). */
  highlight?: boolean;
}

export interface BarChartProps {
  data: BarDatum[];
  formatValue?: (value: number) => ReactNode;
  'aria-label'?: string;
  className?: string;
}

export function BarChart({ data, formatValue, className, ...rest }: BarChartProps) {
  const max = Math.max(...data.map((d) => d.value), 1);
  return (
    <div
      className={['sk-bars', className].filter(Boolean).join(' ')}
      role="img"
      aria-label={rest['aria-label'] ?? data.map((d) => `${d.label}: ${d.value}`).join('، ')}
    >
      {data.map((datum, i) => (
        <div key={i} className="sk-bar-col">
          <div
            className={`sk-bar${datum.highlight ? ' sk-bar--gold' : ''}`}
            style={{ height: `${Math.max(4, (datum.value / max) * 78)}%` }}
          >
            <span className="sk-bar__value sk-numeric">
              {formatValue ? formatValue(datum.value) : datum.value}
            </span>
          </div>
          <span className="sk-bar__label">{datum.label}</span>
        </div>
      ))}
    </div>
  );
}

/* --------------------------------------------------------------- DonutChart */
export interface DonutSlice {
  label: string;
  value: number;
  color?: string;
}

export interface DonutChartProps {
  data: DonutSlice[];
  size?: number;
  /** Center label (e.g. total). */
  centerLabel?: ReactNode;
  centerSub?: ReactNode;
  showLegend?: boolean;
  className?: string;
}

export function DonutChart({
  data, size = 190, centerLabel, centerSub, showLegend = true, className,
}: DonutChartProps) {
  const total = data.reduce((sum, slice) => sum + slice.value, 0) || 1;
  const strokeWidth = size * 0.145;
  const radius = (size - strokeWidth) / 2;
  const circumference = 2 * Math.PI * radius;
  let offset = 0;
  return (
    <div className={className} style={{ display: 'flex', alignItems: 'center', gap: 26, flexWrap: 'wrap' }}>
      <span className="sk-ring-progress" style={{ width: size, height: size }} role="img"
        aria-label={data.map((s) => `${s.label}: ${Math.round((s.value / total) * 100)}%`).join('، ')}>
        <svg width={size} height={size} aria-hidden="true">
          <circle className="sk-ring-progress__track" cx={size / 2} cy={size / 2} r={radius} strokeWidth={strokeWidth} />
          {data.map((slice, i) => {
            const fraction = slice.value / total;
            const dash = Math.max(0, fraction * circumference - 3);
            const el = (
              <circle
                key={i}
                cx={size / 2} cy={size / 2} r={radius} fill="none"
                stroke={slice.color ?? PALETTE[i % PALETTE.length]}
                strokeWidth={strokeWidth} strokeLinecap="round"
                strokeDasharray={`${dash} ${circumference - dash}`}
                strokeDashoffset={-offset * circumference}
              />
            );
            offset += fraction;
            return el;
          })}
        </svg>
        {centerLabel ? (
          <span className="sk-ring-progress__label" style={{ textAlign: 'center' }}>
            <span style={{ display: 'block', fontSize: size * 0.17 }}>{centerLabel}</span>
            {centerSub ? (
              <span style={{ display: 'block', fontSize: 12.5, fontWeight: 600, color: 'var(--sk-on-surface-variant)' }}>
                {centerSub}
              </span>
            ) : null}
          </span>
        ) : null}
      </span>
      {showLegend ? (
        <div className="sk-legend" style={{ flexDirection: 'column', gap: 10 }}>
          {data.map((slice, i) => (
            <span key={i}>
              <span className="sk-legend__dot" style={{ background: slice.color ?? PALETTE[i % PALETTE.length] }} />
              {slice.label}
              <strong className="sk-numeric" style={{ marginInlineStart: 8, color: 'var(--sk-on-surface)' }}>
                {Math.round((slice.value / total) * 100)}%
              </strong>
            </span>
          ))}
        </div>
      ) : null}
    </div>
  );
}
