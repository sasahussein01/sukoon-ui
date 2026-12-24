import {
  useState,
  type FormEvent,
  type KeyboardEvent,
  type ReactNode,
} from 'react';
import { Avatar } from './surfaces';

/**
 * Agent UI — web twins of Flutter's SukoonAgent* widgets: tool-call rows
 * with +/− diff pills, reasoning blocks, code blocks and the composer.
 */

/* --------------------------------------------------------------- AgentMessage */
export interface AgentMessageProps {
  role: 'user' | 'agent';
  name?: string;
  children: ReactNode;
  className?: string;
}

export function AgentMessage({ role, name, children, className }: AgentMessageProps) {
  return (
    <div className={['sk-msg', role === 'user' ? 'sk-msg--user' : '', className].filter(Boolean).join(' ')}>
      <Avatar size="sm" name={name ?? (role === 'user' ? 'أنت' : 'سكون')} status={role === 'agent'} />
      <div className="sk-msg__bubble">{children}</div>
    </div>
  );
}

/* ---------------------------------------------------------------- ToolCall */
export interface ToolCallProps {
  /** Tool name, shown in mono (e.g. "edit_file"). */
  name: string;
  icon?: ReactNode;
  status?: 'running' | 'done' | 'error';
  statusLabel?: ReactNode;
  /** Lines added/removed — renders the +/− diff pills. */
  added?: number;
  removed?: number;
  children?: ReactNode;
  defaultOpen?: boolean;
  className?: string;
}

export function ToolCall({
  name, icon = '⚙', status = 'done', statusLabel, added, removed, children, defaultOpen = false, className,
}: ToolCallProps) {
  const [open, setOpen] = useState(defaultOpen);
  const statusText =
    statusLabel ?? (status === 'running' ? 'يعمل الآن…' : status === 'error' ? 'حدث خطأ' : 'اكتمل');
  return (
    <div className={['sk-tool-call', className].filter(Boolean).join(' ')}>
      <button
        type="button"
        className="sk-tool-call__head"
        aria-expanded={children ? open : undefined}
        onClick={() => children && setOpen((prev) => !prev)}
      >
        <span className="sk-tool-call__icon" aria-hidden="true">{icon}</span>
        <span className="sk-tool-call__name">{name}</span>
        {added !== undefined || removed !== undefined ? (
          <span className="sk-diff-pill" aria-label={`أضيف ${added ?? 0} وحذف ${removed ?? 0}`}>
            <span className="sk-diff-pill__add">+{added ?? 0}</span>
            <span className="sk-diff-pill__del">−{removed ?? 0}</span>
          </span>
        ) : null}
        <span className="sk-tool-call__status">
          {status === 'running' ? <span className="sk-pulse-dot" aria-hidden="true" /> : null}
          {statusText}
          {children ? <span aria-hidden="true">{open ? '▴' : '▾'}</span> : null}
        </span>
      </button>
      {children && open ? <div className="sk-tool-call__body">{children}</div> : null}
    </div>
  );
}

/* --------------------------------------------------------------- Reasoning */
export interface ReasoningBlockProps {
  title?: ReactNode;
  /** Shimmering "thinking" state. */
  thinking?: boolean;
  children: ReactNode;
  className?: string;
}

export function ReasoningBlock({ title = 'التفكير', thinking, children, className }: ReasoningBlockProps) {
  return (
    <div className={['sk-reasoning', className].filter(Boolean).join(' ')}>
      <div className="sk-reasoning__title">
        <span className="sk-seed-dot" aria-hidden="true" />
        {thinking ? <span className="sk-shimmer-text">{title}…</span> : title}
      </div>
      <div style={{ marginTop: 6 }}>{children}</div>
    </div>
  );
}

/* ---------------------------------------------------------------- CodeBlock */
export interface CodeBlockProps {
  code: string;
  language?: string;
  fileName?: string;
  className?: string;
}

/** Lightweight tokenizer: keywords, strings, numbers, comments. */
function highlight(code: string): ReactNode[] {
  const pattern =
    /(\/\/[^\n]*|#[^\n]*)|('(?:[^'\\]|\\.)*'|"(?:[^"\\]|\\.)*"|`(?:[^`\\]|\\.)*`)|\b(const|let|var|function|return|if|else|for|while|class|extends|import|from|export|new|await|async|void|final|override|Widget|build|true|false|null|this|super|switch|case|break|try|catch|throw|in|of|typeof)\b|\b(\d+(?:\.\d+)?)\b/g;
  const nodes: ReactNode[] = [];
  let last = 0;
  let match: RegExpExecArray | null;
  let key = 0;
  while ((match = pattern.exec(code)) !== null) {
    if (match.index > last) nodes.push(code.slice(last, match.index));
    const cls = match[1] ? 'tok-com' : match[2] ? 'tok-str' : match[3] ? 'tok-kw' : 'tok-num';
    nodes.push(<span key={key++} className={cls}>{match[0]}</span>);
    last = match.index + match[0].length;
  }
  if (last < code.length) nodes.push(code.slice(last));
  return nodes;
}

export function CodeBlock({ code, language, fileName, className }: CodeBlockProps) {
  const [copied, setCopied] = useState(false);
  const copy = async () => {
    try {
      await navigator.clipboard.writeText(code);
      setCopied(true);
      window.setTimeout(() => setCopied(false), 1800);
    } catch {
      /* clipboard unavailable — stay silent */
    }
  };
  return (
    <div className={className}>
      <div className="sk-code__head">
        <span className="sk-seed-dot" aria-hidden="true" />
        <span>{fileName ?? language ?? 'code'}</span>
        <button
          type="button"
          onClick={copy}
          style={{
            marginInlineStart: 'auto', background: 'none', border: 'none', cursor: 'pointer',
            color: 'inherit', font: 'inherit', fontWeight: 700,
          }}
        >
          {copied ? '✓ تم النسخ' : 'نسخ'}
        </button>
      </div>
      <pre className="sk-code"><code>{highlight(code)}</code></pre>
    </div>
  );
}

/* ----------------------------------------------------------------- Composer */
export interface ComposerProps {
  placeholder?: string;
  onSend: (text: string) => void;
  disabled?: boolean;
  /** Extra buttons before the input (attach, mic…). */
  leading?: ReactNode;
  className?: string;
}

export function Composer({
  placeholder = 'اكتب رسالتك…', onSend, disabled, leading, className,
}: ComposerProps) {
  const [text, setText] = useState('');
  const submit = (event?: FormEvent) => {
    event?.preventDefault();
    const trimmed = text.trim();
    if (!trimmed || disabled) return;
    onSend(trimmed);
    setText('');
  };
  const onKeyDown = (event: KeyboardEvent<HTMLTextAreaElement>) => {
    if (event.key === 'Enter' && !event.shiftKey) {
      event.preventDefault();
      submit();
    }
  };
  return (
    <form className={['sk-composer', className].filter(Boolean).join(' ')} onSubmit={submit}>
      {leading}
      <textarea
        className="sk-composer__input"
        value={text}
        rows={1}
        placeholder={placeholder}
        aria-label={placeholder}
        disabled={disabled}
        onChange={(e) => setText(e.target.value)}
        onKeyDown={onKeyDown}
      />
      <button type="submit" className="sk-composer__send" disabled={disabled || !text.trim()} aria-label="إرسال">
        ↑
      </button>
    </form>
  );
}

/* ------------------------------------------------------------------- Typing */
export function TypingIndicator({ label = 'يكتب الآن' }: { label?: string }) {
  return (
    <span className="sk-typing" role="status" aria-label={label}>
      <span /><span /><span />
    </span>
  );
}
