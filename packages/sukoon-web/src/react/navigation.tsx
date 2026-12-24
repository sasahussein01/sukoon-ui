import {
  useState,
  type AnchorHTMLAttributes,
  type HTMLAttributes,
  type ReactNode,
} from 'react';

/* --------------------------------------------------------------------- Logo */
export interface LogoProps extends AnchorHTMLAttributes<HTMLAnchorElement> {
  /** Brand name next to the petal mark. Default 'سكون'. */
  name?: ReactNode;
  /** Glyph inside the petal mark. Default 'س'. */
  mark?: ReactNode;
}

export function Logo({ name = 'سكون', mark = 'س', className, ...rest }: LogoProps) {
  return (
    <a className={['sk-logo', className].filter(Boolean).join(' ')} {...rest}>
      <span className="sk-logo__mark" aria-hidden="true">{mark}</span>
      {name}
    </a>
  );
}

/* ------------------------------------------------------------------- TopNav */
export interface TopNavLink {
  label: ReactNode;
  href: string;
  current?: boolean;
}

export interface TopNavProps extends HTMLAttributes<HTMLElement> {
  logo?: ReactNode;
  links?: TopNavLink[];
  /** Actions at the end (buttons, avatar…). */
  actions?: ReactNode;
  /** Floating pill bar instead of a full-width sticky bar. */
  floating?: boolean;
}

export function TopNav({ logo, links = [], actions, floating, className, children, ...rest }: TopNavProps) {
  return (
    <header
      className={['sk-topnav', floating ? 'sk-topnav--floating' : '', className].filter(Boolean).join(' ')}
      {...rest}
    >
      {logo ?? <Logo href="#" />}
      {links.length > 0 ? (
        <nav className="sk-topnav__links" aria-label="التنقل الرئيسي">
          {links.map((link, i) => (
            <a
              key={i}
              href={link.href}
              className="sk-topnav__link"
              aria-current={link.current ? 'page' : undefined}
            >
              {link.label}
            </a>
          ))}
        </nav>
      ) : null}
      {children}
      {actions}
    </header>
  );
}

/* ------------------------------------------------------------------ Sidebar */
export interface SidebarItem {
  label: ReactNode;
  icon?: ReactNode;
  href?: string;
  current?: boolean;
  count?: ReactNode;
  onClick?: () => void;
}

export interface SidebarSection {
  title?: ReactNode;
  items: SidebarItem[];
}

export interface SidebarProps extends HTMLAttributes<HTMLElement> {
  logo?: ReactNode;
  sections: SidebarSection[];
  footer?: ReactNode;
}

export function Sidebar({ logo, sections, footer, className, ...rest }: SidebarProps) {
  return (
    <aside className={['sk-sidebar', className].filter(Boolean).join(' ')} {...rest}>
      {logo ?? <Logo href="#" />}
      {sections.map((section, si) => (
        <div key={si}>
          {section.title ? <div className="sk-sidebar__section">{section.title}</div> : null}
          {section.items.map((item, ii) => {
            const inner = (
              <>
                {item.icon ? <span aria-hidden="true">{item.icon}</span> : null}
                {item.label}
                {item.count !== undefined ? <span className="sk-sidebar__count">{item.count}</span> : null}
              </>
            );
            const current = item.current ? ('page' as const) : undefined;
            return item.href ? (
              <a key={ii} href={item.href} className="sk-sidebar__item" aria-current={current} onClick={item.onClick}>
                {inner}
              </a>
            ) : (
              <button key={ii} type="button" className="sk-sidebar__item" aria-current={current} onClick={item.onClick}>
                {inner}
              </button>
            );
          })}
        </div>
      ))}
      {footer ? <div style={{ marginTop: 'auto' }}>{footer}</div> : null}
    </aside>
  );
}

/* --------------------------------------------------------------------- Tabs */
export interface TabItem<T extends string = string> {
  value: T;
  label: ReactNode;
}

export interface TabsProps<T extends string = string> {
  items: TabItem<T>[];
  value?: T;
  defaultValue?: T;
  onChange?: (value: T) => void;
  variant?: 'underline' | 'pill';
  'aria-label'?: string;
  className?: string;
}

export function Tabs<T extends string = string>({
  items, value: valueProp, defaultValue, onChange, variant = 'underline', className, ...rest
}: TabsProps<T>) {
  const [state, setState] = useState<T | undefined>(defaultValue ?? items[0]?.value);
  const value = valueProp ?? state;
  return (
    <div
      role="tablist"
      className={['sk-tabs', variant === 'pill' ? 'sk-tabs--pill' : '', className].filter(Boolean).join(' ')}
      {...rest}
    >
      {items.map((item) => (
        <button
          key={item.value}
          type="button"
          role="tab"
          aria-selected={item.value === value}
          className="sk-tab"
          onClick={() => { setState(item.value); onChange?.(item.value); }}
        >
          {item.label}
        </button>
      ))}
    </div>
  );
}

/* --------------------------------------------------------------- Breadcrumb */
export interface BreadcrumbItem {
  label: ReactNode;
  href?: string;
}

export function Breadcrumb({ items, className }: { items: BreadcrumbItem[]; className?: string }) {
  return (
    <nav aria-label="مسار التنقل" className={['sk-breadcrumb', className].filter(Boolean).join(' ')}>
      {items.map((item, i) => {
        const last = i === items.length - 1;
        return (
          <span key={i} style={{ display: 'inline-flex', alignItems: 'center', gap: 8 }}>
            {item.href && !last ? (
              <a href={item.href}>{item.label}</a>
            ) : (
              <span aria-current={last ? 'page' : undefined}>{item.label}</span>
            )}
            {!last ? <span aria-hidden="true">‹</span> : null}
          </span>
        );
      })}
    </nav>
  );
}

/* ------------------------------------------------------------------ Stepper */
export interface StepperProps {
  steps: ReactNode[];
  /** Index of the current step (0-based). Earlier steps render as done. */
  current: number;
  className?: string;
}

export function Stepper({ steps, current, className }: StepperProps) {
  return (
    <div className={['sk-stepper', className].filter(Boolean).join(' ')} role="list" aria-label="خطوات التقدم">
      {steps.map((step, i) => (
        <span key={i} style={{ display: 'contents' }}>
          <span
            role="listitem"
            aria-current={i === current ? 'step' : undefined}
            className={`sk-step${i < current ? ' sk-step--done' : i === current ? ' sk-step--current' : ''}`}
          >
            <span className="sk-step__dot">{i < current ? '✓' : i + 1}</span>
            <span className="sk-hide-mobile">{step}</span>
          </span>
          {i < steps.length - 1 ? <span className="sk-step__line" aria-hidden="true" /> : null}
        </span>
      ))}
    </div>
  );
}

/* --------------------------------------------------------------- Pagination */
export interface PaginationProps {
  page: number;
  totalPages: number;
  onChange: (page: number) => void;
  className?: string;
}

export function Pagination({ page, totalPages, onChange, className }: PaginationProps) {
  const pages: (number | '…')[] = [];
  for (let p = 1; p <= totalPages; p++) {
    if (p === 1 || p === totalPages || Math.abs(p - page) <= 1) pages.push(p);
    else if (pages[pages.length - 1] !== '…') pages.push('…');
  }
  return (
    <nav className={['sk-pagination', className].filter(Boolean).join(' ')} aria-label="الصفحات">
      <button type="button" className="sk-pagination__btn" disabled={page <= 1}
        aria-label="السابق" onClick={() => onChange(page - 1)}>›</button>
      {pages.map((p, i) =>
        p === '…' ? (
          <span key={i} aria-hidden="true">…</span>
        ) : (
          <button key={i} type="button" className="sk-pagination__btn"
            aria-current={p === page ? 'page' : undefined} onClick={() => onChange(p)}>
            {p}
          </button>
        ),
      )}
      <button type="button" className="sk-pagination__btn" disabled={page >= totalPages}
        aria-label="التالي" onClick={() => onChange(page + 1)}>‹</button>
    </nav>
  );
}
