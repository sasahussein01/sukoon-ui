import {
  useState,
  type ButtonHTMLAttributes,
  type CSSProperties,
  type InputHTMLAttributes,
  type ReactNode,
} from 'react';

/* ------------------------------------------------------------------ Button */
export interface ButtonProps extends ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: 'primary' | 'secondary' | 'ghost' | 'gold' | 'danger' | 'tonal';
  size?: 'md' | 'sm' | 'lg';
  block?: boolean;
  loading?: boolean;
}

export function Button({
  variant = 'primary',
  size = 'md',
  block = false,
  loading = false,
  className,
  type = 'button',
  disabled,
  ...rest
}: ButtonProps) {
  const cls = [
    'sk-btn',
    `sk-btn--${variant}`,
    size !== 'md' ? `sk-btn--${size}` : '',
    block ? 'sk-btn--block' : '',
    loading ? 'sk-btn--loading' : '',
    className,
  ]
    .filter(Boolean)
    .join(' ');
  return (
    <button type={type} className={cls} disabled={disabled || loading} aria-busy={loading || undefined} {...rest} />
  );
}

/* --------------------------------------------------------------- IconButton */
export interface IconButtonProps extends ButtonHTMLAttributes<HTMLButtonElement> {
  tone?: 'surface' | 'primary' | 'gold';
  /** Required for accessibility — icon-only buttons need a label. */
  'aria-label': string;
}

export function IconButton({ tone = 'surface', className, type = 'button', ...rest }: IconButtonProps) {
  return (
    <button
      type={type}
      className={['sk-icon-btn', tone !== 'surface' ? `sk-icon-btn--${tone}` : '', className]
        .filter(Boolean)
        .join(' ')}
      {...rest}
    />
  );
}

/* ------------------------------------------------------------------ Toggle */
export interface ToggleProps {
  checked?: boolean;
  defaultChecked?: boolean;
  onChange?: (checked: boolean) => void;
  disabled?: boolean;
  'aria-label'?: string;
  className?: string;
}

export function Toggle({
  checked: checkedProp,
  defaultChecked = false,
  onChange,
  disabled,
  className,
  ...rest
}: ToggleProps) {
  const [state, setState] = useState(defaultChecked);
  const checked = checkedProp ?? state;
  return (
    <button
      type="button"
      role="switch"
      aria-checked={checked}
      disabled={disabled}
      className={['sk-toggle', className].filter(Boolean).join(' ')}
      onClick={() => {
        setState(!checked);
        onChange?.(!checked);
      }}
      {...rest}
    />
  );
}

/* ------------------------------------------------------------------ Slider */
export interface SliderProps
  extends Omit<InputHTMLAttributes<HTMLInputElement>, 'type' | 'onChange' | 'value'> {
  value?: number;
  defaultValue?: number;
  min?: number;
  max?: number;
  onChange?: (value: number) => void;
}

export function Slider({
  value: valueProp,
  defaultValue = 50,
  min = 0,
  max = 100,
  onChange,
  className,
  style,
  ...rest
}: SliderProps) {
  const [state, setState] = useState(defaultValue);
  const value = valueProp ?? state;
  const fill = max === min ? 0 : ((value - min) / (max - min)) * 100;
  return (
    <input
      type="range"
      className={['sk-slider', className].filter(Boolean).join(' ')}
      min={min}
      max={max}
      value={value}
      style={{ '--sk-slider-fill': `${fill}%`, ...style } as CSSProperties}
      onChange={(e) => {
        const next = Number(e.target.value);
        setState(next);
        onChange?.(next);
      }}
      {...rest}
    />
  );
}

/* -------------------------------------------------------------------- Chip */
export interface ChipProps extends ButtonHTMLAttributes<HTMLButtonElement> {
  selected?: boolean;
  defaultSelected?: boolean;
  onSelectedChange?: (selected: boolean) => void;
}

export function Chip({
  selected: selectedProp,
  defaultSelected = false,
  onSelectedChange,
  onClick,
  className,
  type = 'button',
  ...rest
}: ChipProps) {
  const [state, setState] = useState(defaultSelected);
  const selected = selectedProp ?? state;
  return (
    <button
      type={type}
      aria-pressed={selected}
      className={['sk-chip', selected ? 'sk-chip--selected' : '', className]
        .filter(Boolean)
        .join(' ')}
      onClick={(e) => {
        setState(!selected);
        onSelectedChange?.(!selected);
        onClick?.(e);
      }}
      {...rest}
    />
  );
}

/* --------------------------------------------------------------- Segmented */
export interface SegmentedOption<T extends string = string> {
  value: T;
  label: ReactNode;
}

export interface SegmentedProps<T extends string = string> {
  options: SegmentedOption<T>[];
  value?: T;
  defaultValue?: T;
  onChange?: (value: T) => void;
  'aria-label'?: string;
  className?: string;
}

export function Segmented<T extends string = string>({
  options,
  value: valueProp,
  defaultValue,
  onChange,
  className,
  ...rest
}: SegmentedProps<T>) {
  const [state, setState] = useState<T | undefined>(defaultValue ?? options[0]?.value);
  const value = valueProp ?? state;
  return (
    <div
      role="tablist"
      className={['sk-segmented', className].filter(Boolean).join(' ')}
      {...rest}
    >
      {options.map((option) => (
        <button
          key={option.value}
          type="button"
          role="tab"
          aria-selected={option.value === value}
          className={`sk-segmented__option${
            option.value === value ? ' sk-segmented__option--active' : ''
          }`}
          onClick={() => {
            setState(option.value);
            onChange?.(option.value);
          }}
        >
          {option.label}
        </button>
      ))}
    </div>
  );
}

/* ------------------------------------------------------------------ Rating */
export interface RatingProps {
  value?: number;
  defaultValue?: number;
  max?: number;
  onChange?: (value: number) => void;
  readOnly?: boolean;
  'aria-label'?: string;
  className?: string;
}

export function Rating({
  value: valueProp,
  defaultValue = 0,
  max = 5,
  onChange,
  readOnly = false,
  className,
  ...rest
}: RatingProps) {
  const [state, setState] = useState(defaultValue);
  const [hover, setHover] = useState<number | null>(null);
  const value = valueProp ?? state;
  const shown = hover ?? value;
  return (
    <div
      role={readOnly ? 'img' : 'radiogroup'}
      aria-label={rest['aria-label'] ?? `${value} / ${max}`}
      className={['sk-rating', readOnly ? 'sk-rating--readonly' : '', className]
        .filter(Boolean)
        .join(' ')}
      onMouseLeave={() => setHover(null)}
    >
      {Array.from({ length: max }, (_, i) => i + 1).map((star) => (
        <button
          key={star}
          type="button"
          role={readOnly ? undefined : 'radio'}
          aria-checked={readOnly ? undefined : star === value}
          aria-label={`${star}`}
          tabIndex={readOnly ? -1 : 0}
          className={`sk-rating__star${star <= shown ? ' sk-rating__star--filled' : ''}`}
          onMouseEnter={() => setHover(star)}
          onClick={() => {
            setState(star);
            onChange?.(star);
          }}
        >
          ★
        </button>
      ))}
    </div>
  );
}
