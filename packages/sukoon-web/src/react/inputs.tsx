import {
  useId,
  useState,
  type InputHTMLAttributes,
  type ReactNode,
  type SelectHTMLAttributes,
  type TextareaHTMLAttributes,
} from 'react';
import { Toggle } from './controls';

/* -------------------------------------------------------------------- Field */
export interface FieldProps {
  label?: ReactNode;
  hint?: ReactNode;
  error?: ReactNode;
  htmlFor?: string;
  children: ReactNode;
  className?: string;
}

export function Field({ label, hint, error, htmlFor, children, className }: FieldProps) {
  return (
    <div className={['sk-field', className].filter(Boolean).join(' ')}>
      {label ? <label className="sk-field__label" htmlFor={htmlFor}>{label}</label> : null}
      {children}
      {error ? (
        <span className="sk-field__error" role="alert">{error}</span>
      ) : hint ? (
        <span className="sk-field__hint">{hint}</span>
      ) : null}
    </div>
  );
}

/* ------------------------------------------------------------------- Select */
export interface SelectOption {
  value: string;
  label: string;
  disabled?: boolean;
}

export interface SelectProps extends Omit<SelectHTMLAttributes<HTMLSelectElement>, 'children'> {
  label?: ReactNode;
  hint?: ReactNode;
  error?: ReactNode;
  options: SelectOption[];
  placeholder?: string;
}

export function Select({ label, hint, error, options, placeholder, id, className, ...rest }: SelectProps) {
  const autoId = useId();
  const selectId = id ?? autoId;
  return (
    <Field label={label} hint={hint} error={error} htmlFor={selectId}>
      <select
        id={selectId}
        className={['sk-select', className].filter(Boolean).join(' ')}
        aria-invalid={error ? true : undefined}
        {...rest}
      >
        {placeholder ? <option value="">{placeholder}</option> : null}
        {options.map((option) => (
          <option key={option.value} value={option.value} disabled={option.disabled}>
            {option.label}
          </option>
        ))}
      </select>
    </Field>
  );
}

/* ----------------------------------------------------------------- Textarea */
export interface TextareaProps extends TextareaHTMLAttributes<HTMLTextAreaElement> {
  label?: ReactNode;
  hint?: ReactNode;
  error?: ReactNode;
}

export function Textarea({ label, hint, error, id, className, rows = 4, ...rest }: TextareaProps) {
  const autoId = useId();
  const areaId = id ?? autoId;
  return (
    <Field label={label} hint={hint} error={error} htmlFor={areaId}>
      <textarea
        id={areaId}
        rows={rows}
        className={['sk-textarea', className].filter(Boolean).join(' ')}
        aria-invalid={error ? true : undefined}
        {...rest}
      />
    </Field>
  );
}

/* ------------------------------------------------------- Checkbox / Radio */
export interface ChoiceProps extends Omit<InputHTMLAttributes<HTMLInputElement>, 'type'> {
  label: ReactNode;
  description?: ReactNode;
  /** Render inside a selectable petal card row. */
  card?: boolean;
}

function Choice({ kind, label, description, card, className, id, ...rest }: ChoiceProps & { kind: 'checkbox' | 'radio' }) {
  const autoId = useId();
  const inputId = id ?? autoId;
  const body = (
    <>
      <input
        id={inputId}
        type={kind}
        className={[kind === 'checkbox' ? 'sk-check' : 'sk-radio', className].filter(Boolean).join(' ')}
        {...rest}
      />
      <span style={{ flex: 1 }}>
        <span style={{ display: 'block', fontWeight: 600, fontSize: 14.5 }}>{label}</span>
        {description ? (
          <span style={{ display: 'block', fontSize: 13, color: 'var(--sk-on-surface-variant)', marginTop: 2 }}>
            {description}
          </span>
        ) : null}
      </span>
    </>
  );
  return card ? (
    <label className="sk-choice-row" htmlFor={inputId}>{body}</label>
  ) : (
    <label className="sk-switch-row" htmlFor={inputId} style={{ cursor: 'pointer' }}>{body}</label>
  );
}

export function Checkbox(props: ChoiceProps) {
  return <Choice kind="checkbox" {...props} />;
}

export function Radio(props: ChoiceProps) {
  return <Choice kind="radio" {...props} />;
}

/* --------------------------------------------------------------- Switch row */
export interface SwitchRowProps {
  label: ReactNode;
  description?: ReactNode;
  checked?: boolean;
  defaultChecked?: boolean;
  onChange?: (checked: boolean) => void;
  disabled?: boolean;
  className?: string;
}

export function SwitchRow({ label, description, checked, defaultChecked, onChange, disabled, className }: SwitchRowProps) {
  const [state, setState] = useState(defaultChecked ?? false);
  const value = checked ?? state;
  return (
    <div className={['sk-switch-row', className].filter(Boolean).join(' ')}>
      <span style={{ flex: 1 }}>
        <span style={{ display: 'block', fontWeight: 600, fontSize: 14.5 }}>{label}</span>
        {description ? (
          <span style={{ display: 'block', fontSize: 13, color: 'var(--sk-on-surface-variant)', marginTop: 2 }}>
            {description}
          </span>
        ) : null}
      </span>
      <Toggle
        checked={value}
        disabled={disabled}
        aria-label={typeof label === 'string' ? label : undefined}
        onChange={(next) => { setState(next); onChange?.(next); }}
      />
    </div>
  );
}
