import {
  useEffect,
  useMemo,
  useRef,
  useState,
  type HTMLAttributes,
  type ReactNode,
} from 'react';

/* -------------------------------------------------------------- BottomSheet */
export interface BottomSheetProps {
  open: boolean;
  onClose: () => void;
  title?: ReactNode;
  children?: ReactNode;
  className?: string;
}

/** Web twin of Flutter's SukoonBottomSheet: petal top corners, drag handle. */
export function BottomSheet({ open, onClose, title, children, className }: BottomSheetProps) {
  useEffect(() => {
    if (!open) return;
    const onKey = (e: KeyboardEvent) => { if (e.key === 'Escape') onClose(); };
    document.addEventListener('keydown', onKey);
    return () => document.removeEventListener('keydown', onKey);
  }, [open, onClose]);

  if (!open) return null;
  return (
    <>
      <div className="sk-scrim" onClick={onClose} aria-hidden="true" />
      <div
        role="dialog"
        aria-modal="true"
        aria-label={typeof title === 'string' ? title : undefined}
        className={['sk-sheet', className].filter(Boolean).join(' ')}
      >
        {title ? <h2 className="sk-title" style={{ marginBottom: 16 }}>{title}</h2> : null}
        {children}
      </div>
    </>
  );
}

/* ---------------------------------------------------------------- Accordion */
export interface AccordionItemData {
  title: ReactNode;
  content: ReactNode;
}

export interface AccordionProps {
  items: AccordionItemData[];
  /** Allow several panels open at once. Default false. */
  multiple?: boolean;
  defaultOpen?: number[];
  className?: string;
}

export function Accordion({ items, multiple = false, defaultOpen = [], className }: AccordionProps) {
  const [open, setOpen] = useState<number[]>(defaultOpen);
  const toggle = (index: number) =>
    setOpen((prev) =>
      prev.includes(index)
        ? prev.filter((i) => i !== index)
        : multiple ? [...prev, index] : [index],
    );
  return (
    <div className={['sk-accordion', className].filter(Boolean).join(' ')}>
      {items.map((item, i) => {
        const isOpen = open.includes(i);
        return (
          <div key={i} className="sk-accordion__item" data-open={isOpen}>
            <button
              type="button"
              className="sk-accordion__trigger"
              aria-expanded={isOpen}
              onClick={() => toggle(i)}
            >
              {item.title}
              <span className="sk-accordion__chevron" aria-hidden="true">▾</span>
            </button>
            {isOpen ? <div className="sk-accordion__panel">{item.content}</div> : null}
          </div>
        );
      })}
    </div>
  );
}

/* ----------------------------------------------------------- CommandPalette */
export interface CommandItem {
  id: string;
  label: string;
  group?: string;
  icon?: ReactNode;
  hint?: ReactNode;
  keywords?: string;
  onSelect: () => void;
}

export interface CommandPaletteProps {
  open: boolean;
  onClose: () => void;
  items: CommandItem[];
  placeholder?: string;
}

/**
 * Cmd-K palette. Wire the shortcut with `useCommandPaletteShortcut` or your
 * own listener; filtering, arrow keys and Enter are built in.
 */
export function CommandPalette({ open, onClose, items, placeholder = 'ابحث أو اكتب أمرًا…' }: CommandPaletteProps) {
  const [query, setQuery] = useState('');
  const [active, setActive] = useState(0);
  const inputRef = useRef<HTMLInputElement>(null);

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    if (!q) return items;
    return items.filter((item) =>
      `${item.label} ${item.keywords ?? ''} ${item.group ?? ''}`.toLowerCase().includes(q),
    );
  }, [items, query]);

  useEffect(() => {
    if (open) {
      setQuery('');
      setActive(0);
      inputRef.current?.focus();
    }
  }, [open ]);
  useEffect(() => { setActive(0); }, [query]);

  if (!open) return null;

  const choose = (item: CommandItem | undefined) => {
    if (!item) return;
    onClose();
    item.onSelect();
  };

  let lastGroup: string | undefined;
  return (
    <div className="sk-palette-scrim" onClick={onClose}>
      <div
        className="sk-palette"
        role="dialog"
        aria-modal="true"
        aria-label="لوحة الأوامر"
        onClick={(e) => e.stopPropagation()}
      >
        <input
          ref={inputRef}
          className="sk-palette__input"
          value={query}
          placeholder={placeholder}
          aria-label={placeholder}
          onChange={(e) => setQuery(e.target.value)}
          onKeyDown={(e) => {
            if (e.key === 'Escape') onClose();
            else if (e.key === 'ArrowDown') { e.preventDefault(); setActive((a) => Math.min(a + 1, filtered.length - 1)); }
            else if (e.key === 'ArrowUp') { e.preventDefault(); setActive((a) => Math.max(a - 1, 0)); }
            else if (e.key === 'Enter') choose(filtered[active]);
          }}
        />
        <div className="sk-palette__list" role="listbox">
          {filtered.length === 0 ? (
            <div className="sk-empty" style={{ padding: 32 }}>
              <p className="sk-muted">لا توجد نتائج مطابقة</p>
            </div>
          ) : (
            filtered.map((item, i) => {
              const groupHeader =
                item.group && item.group !== lastGroup ? (
                  <div className="sk-palette__group">{item.group}</div>
                ) : null;
              lastGroup = item.group;
              return (
                <div key={item.id}>
                  {groupHeader}
                  <button
                    type="button"
                    role="option"
                    aria-selected={i === active}
                    data-active={i === active}
                    className="sk-palette__item"
                    onMouseEnter={() => setActive(i)}
                    onClick={() => choose(item)}
                  >
                    {item.icon ? <span aria-hidden="true">{item.icon}</span> : null}
                    {item.label}
                    {item.hint ? <span className="sk-palette__hint">{item.hint}</span> : null}
                  </button>
                </div>
              );
            })
          )}
        </div>
      </div>
    </div>
  );
}

/** Opens a palette on Cmd-K / Ctrl-K. Returns [open, setOpen]. */
export function useCommandPaletteShortcut(): [boolean, (open: boolean) => void] {
  const [open, setOpen] = useState(false);
  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      if ((e.metaKey || e.ctrlKey) && e.key.toLowerCase() === 'k') {
        e.preventDefault();
        setOpen((prev) => !prev);
      }
    };
    document.addEventListener('keydown', onKey);
    return () => document.removeEventListener('keydown', onKey);
  }, []);
  return [open, setOpen];
}

/* --------------------------------------------------------------------- Menu */
export interface MenuItemData {
  label: ReactNode;
  icon?: ReactNode;
  danger?: boolean;
  href?: string;
  onClick?: () => void;
}

export function Menu({ items, className, ...rest }: { items: MenuItemData[] } & HTMLAttributes<HTMLDivElement>) {
  return (
    <div role="menu" className={['sk-menu', className].filter(Boolean).join(' ')} {...rest}>
      {items.map((item, i) =>
        item.href ? (
          <a key={i} role="menuitem" href={item.href} onClick={item.onClick}
            className={`sk-menu__item${item.danger ? ' sk-menu__item--danger' : ''}`}>
            {item.icon ? <span aria-hidden="true">{item.icon}</span> : null}
            {item.label}
          </a>
        ) : (
          <button key={i} type="button" role="menuitem" onClick={item.onClick}
            className={`sk-menu__item${item.danger ? ' sk-menu__item--danger' : ''}`}>
            {item.icon ? <span aria-hidden="true">{item.icon}</span> : null}
            {item.label}
          </button>
        ),
      )}
    </div>
  );
}

/* -------------------------------------------------------------------- Alert */
export interface AlertProps extends HTMLAttributes<HTMLDivElement> {
  tone?: 'info' | 'success' | 'warning' | 'error';
  icon?: ReactNode;
}

const ALERT_ICONS = { info: 'ⓘ', success: '✓', warning: '⚠', error: '✕' } as const;

export function Alert({ tone = 'info', icon, className, children, ...rest }: AlertProps) {
  return (
    <div
      role={tone === 'error' ? 'alert' : 'status'}
      className={['sk-alert', tone !== 'info' ? `sk-alert--${tone}` : '', className].filter(Boolean).join(' ')}
      {...rest}
    >
      <span className="sk-alert__icon" aria-hidden="true">{icon ?? ALERT_ICONS[tone]}</span>
      <div>{children}</div>
    </div>
  );
}
