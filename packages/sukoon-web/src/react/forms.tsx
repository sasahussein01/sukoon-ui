import {
  useId,
  useRef,
  useState,
  type InputHTMLAttributes,
  type ReactNode,
} from 'react';

/* --------------------------------------------------------------- TextField */
export interface TextFieldProps
  extends Omit<InputHTMLAttributes<HTMLInputElement>, 'className'> {
  label?: ReactNode;
  hint?: ReactNode;
  error?: ReactNode;
  className?: string;
  inputClassName?: string;
}

export function TextField({
  label,
  hint,
  error,
  className,
  inputClassName,
  id: idProp,
  ...rest
}: TextFieldProps) {
  const autoId = useId();
  const id = idProp ?? autoId;
  const describedBy = error ? `${id}-error` : hint ? `${id}-hint` : undefined;
  return (
    <div className={['sk-field', className].filter(Boolean).join(' ')}>
      {label ? (
        <label className="sk-field__label" htmlFor={id}>
          {label}
        </label>
      ) : null}
      <input
        id={id}
        className={['sk-input', inputClassName].filter(Boolean).join(' ')}
        aria-invalid={error ? true : undefined}
        aria-describedby={describedBy}
        {...rest}
      />
      {error ? (
        <span className="sk-field__error" id={`${id}-error`} role="alert">
          {error}
        </span>
      ) : hint ? (
        <span className="sk-field__hint" id={`${id}-hint`}>
          {hint}
        </span>
      ) : null}
    </div>
  );
}

/* --------------------------------------------------------------- SearchBar */
export interface SearchBarProps
  extends Omit<InputHTMLAttributes<HTMLInputElement>, 'className' | 'type' | 'onChange' | 'value'> {
  value?: string;
  defaultValue?: string;
  onChange?: (value: string) => void;
  className?: string;
}

export function SearchBar({
  value: valueProp,
  defaultValue = '',
  onChange,
  className,
  placeholder = 'ابحث…',
  ...rest
}: SearchBarProps) {
  const [state, setState] = useState(defaultValue);
  const value = valueProp ?? state;
  return (
    <div className={['sk-search', className].filter(Boolean).join(' ')}>
      <span className="sk-search__icon" aria-hidden="true">
        <svg width="19" height="19" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round">
          <circle cx="11" cy="11" r="7" />
          <path d="m20 20-3.5-3.5" />
        </svg>
      </span>
      <input
        type="search"
        value={value}
        placeholder={placeholder}
        onChange={(e) => {
          setState(e.target.value);
          onChange?.(e.target.value);
        }}
        {...rest}
      />
    </div>
  );
}

/* ---------------------------------------------------------------- OtpInput */
export interface OtpInputProps {
  length?: number;
  value?: string;
  defaultValue?: string;
  onChange?: (value: string) => void;
  onComplete?: (value: string) => void;
  'aria-label'?: string;
  className?: string;
}

/** One-time-code cells: auto-advance, backspace walks back, paste fills. */
export function OtpInput({
  length = 4,
  value: valueProp,
  defaultValue = '',
  onChange,
  onComplete,
  className,
  ...rest
}: OtpInputProps) {
  const [state, setState] = useState(defaultValue);
  const value = (valueProp ?? state).slice(0, length);
  const refs = useRef<(HTMLInputElement | null)[]>([]);

  const commit = (next: string) => {
    const clean = next.replace(/\D/g, '').slice(0, length);
    setState(clean);
    onChange?.(clean);
    if (clean.length === length) onComplete?.(clean);
    return clean;
  };

  return (
    <div
      className={['sk-otp', className].filter(Boolean).join(' ')}
      role="group"
      aria-label={rest['aria-label'] ?? 'رمز التحقق'}
    >
      {Array.from({ length }, (_, i) => (
        <input
          key={i}
          ref={(el) => {
            refs.current[i] = el;
          }}
          className={`sk-otp__cell${value[i] ? ' sk-otp__cell--filled' : ''}`}
          inputMode="numeric"
          autoComplete={i === 0 ? 'one-time-code' : 'off'}
          aria-label={`${i + 1}`}
          value={value[i] ?? ''}
          onFocus={(e) => e.target.select()}
          onChange={(e) => {
            const digit = e.target.value.replace(/\D/g, '').slice(-1);
            const chars = value.split('');
            chars[i] = digit;
            commit(chars.join(''));
            if (digit && i < length - 1) refs.current[i + 1]?.focus();
          }}
          onKeyDown={(e) => {
            if (e.key === 'Backspace' && !value[i] && i > 0) {
              refs.current[i - 1]?.focus();
            }
          }}
          onPaste={(e) => {
            e.preventDefault();
            const pasted = commit(e.clipboardData.getData('text'));
            refs.current[Math.min(pasted.length, length - 1)]?.focus();
          }}
        />
      ))}
    </div>
  );
}
