import type { HTMLAttributes, ReactNode } from 'react';
import { Button } from './controls';
import { Progress } from './surfaces';

/**
 * Wallet + marketing surfaces — web twins of Flutter's SukoonBalanceHero,
 * action tiles, earn/rewards cards, pricing cards and hero sections.
 */

/* -------------------------------------------------------------- BalanceHero */
export interface BalanceHeroProps extends HTMLAttributes<HTMLDivElement> {
  label?: ReactNode;
  amount: ReactNode;
  currency?: ReactNode;
  sub?: ReactNode;
  actions?: ReactNode;
}

export function BalanceHero({
  label = 'الرصيد الإجمالي', amount, currency, sub, actions, className, ...rest
}: BalanceHeroProps) {
  return (
    <div className={['sk-balance-hero', className].filter(Boolean).join(' ')} {...rest}>
      <div className="sk-balance-hero__label">{label}</div>
      <div className="sk-balance-hero__amount sk-numeric">
        {amount} {currency ? <small>{currency}</small> : null}
      </div>
      {sub ? <div className="sk-balance-hero__sub">{sub}</div> : null}
      {actions ? (
        <div className="sk-row" style={{ marginTop: 22, position: 'relative', zIndex: 1 }}>{actions}</div>
      ) : null}
    </div>
  );
}

/* -------------------------------------------------------------- ActionTiles */
export interface ActionTile {
  label: ReactNode;
  icon: ReactNode;
  gold?: boolean;
  onClick?: () => void;
  href?: string;
}

export function ActionTiles({ tiles, className }: { tiles: ActionTile[]; className?: string }) {
  return (
    <div className={['sk-action-tiles', className].filter(Boolean).join(' ')}>
      {tiles.map((tile, i) => {
        const cls = `sk-action-tile${tile.gold ? ' sk-action-tile--gold' : ''}`;
        const inner = (
          <>
            <span className="sk-action-tile__icon" aria-hidden="true">{tile.icon}</span>
            {tile.label}
          </>
        );
        return tile.href ? (
          <a key={i} href={tile.href} className={cls} style={{ textDecoration: 'none' }} onClick={tile.onClick}>
            {inner}
          </a>
        ) : (
          <button key={i} type="button" className={cls} onClick={tile.onClick}>{inner}</button>
        );
      })}
    </div>
  );
}

/* ----------------------------------------------------------------- EarnCard */
export interface EarnCardProps extends Omit<HTMLAttributes<HTMLDivElement>, 'title'> {
  title: ReactNode;
  description?: ReactNode;
  /** 0..100 progress toward the reward. */
  progress?: number;
  progressLabel?: ReactNode;
  action?: ReactNode;
}

export function EarnCard({
  title, description, progress, progressLabel, action, className, children, ...rest
}: EarnCardProps) {
  return (
    <div className={['sk-earn-card', className].filter(Boolean).join(' ')} {...rest}>
      <div className="sk-eyebrow">المكافآت</div>
      <h3 className="sk-title" style={{ margin: '10px 0 6px' }}>{title}</h3>
      {description ? <p className="sk-muted" style={{ margin: 0, lineHeight: 1.7 }}>{description}</p> : null}
      {progress !== undefined ? (
        <div style={{ marginTop: 18 }}>
          <Progress value={progress} aria-label={typeof progressLabel === 'string' ? progressLabel : 'تقدم المكافأة'} />
          {progressLabel ? <div className="sk-caption" style={{ marginTop: 8 }}>{progressLabel}</div> : null}
        </div>
      ) : null}
      {children}
      {action ? <div style={{ marginTop: 18 }}>{action}</div> : null}
    </div>
  );
}

/* ----------------------------------------------------------------- BankCard */
export interface BankCardProps extends HTMLAttributes<HTMLDivElement> {
  brand?: ReactNode;
  number?: string;
  holder?: ReactNode;
  expiry?: ReactNode;
}

export function BankCard({
  brand = 'سكون', number = '•••• •••• •••• ٢٠٢٦', holder, expiry, className, ...rest
}: BankCardProps) {
  return (
    <div className={['sk-bank-card', className].filter(Boolean).join(' ')} {...rest}>
      <div className="sk-row sk-row--between" style={{ position: 'relative' }}>
        <span style={{ fontWeight: 800, fontSize: 19 }}>{brand}</span>
        <span className="sk-seed-dot" aria-hidden="true" />
      </div>
      <div className="sk-bank-card__number">{number}</div>
      <div className="sk-row sk-row--between" style={{ position: 'relative', fontSize: 13.5, opacity: 0.85 }}>
        <span>{holder}</span>
        <span className="sk-numeric">{expiry}</span>
      </div>
    </div>
  );
}

/* -------------------------------------------------------------- PricingCard */
export interface PricingCardProps extends HTMLAttributes<HTMLDivElement> {
  name: ReactNode;
  price: ReactNode;
  period?: ReactNode;
  description?: ReactNode;
  features: ReactNode[];
  featured?: boolean;
  badge?: ReactNode;
  ctaLabel?: ReactNode;
  onCta?: () => void;
  ctaHref?: string;
}

export function PricingCard({
  name, price, period, description, features, featured, badge,
  ctaLabel = 'ابدأ الآن', onCta, ctaHref, className, ...rest
}: PricingCardProps) {
  return (
    <div
      className={['sk-pricing-card', featured ? 'sk-pricing-card--featured' : '', className].filter(Boolean).join(' ')}
      {...rest}
    >
      <div className="sk-row sk-row--between">
        <span className="sk-label" style={{ fontSize: 15 }}>{name}</span>
        {badge}
      </div>
      <div className="sk-pricing-card__price sk-numeric">
        {price} {period ? <small>{period}</small> : null}
      </div>
      {description ? <p style={{ margin: 0, lineHeight: 1.7, opacity: 0.82 }}>{description}</p> : null}
      <ul className="sk-pricing-card__features">
        {features.map((feature, i) => <li key={i}>{feature}</li>)}
      </ul>
      <div style={{ marginTop: 'auto', paddingTop: 8 }}>
        {ctaHref ? (
          <a href={ctaHref} className={`sk-btn sk-btn--block ${featured ? 'sk-btn--gold' : 'sk-btn--primary'}`}>
            {ctaLabel}
          </a>
        ) : (
          <Button block variant={featured ? 'primary' : 'secondary'} onClick={onCta}
            className={featured ? 'sk-btn--gold' : undefined}>
            {ctaLabel}
          </Button>
        )}
      </div>
    </div>
  );
}

/* --------------------------------------------------------------------- Hero */
export interface HeroProps extends Omit<HTMLAttributes<HTMLElement>, 'title'> {
  eyebrow?: ReactNode;
  title: ReactNode;
  lead?: ReactNode;
  actions?: ReactNode;
  /** Content under the actions (logos, stats, avatar stack…). */
  below?: ReactNode;
  align?: 'start' | 'center';
}

export function Hero({
  eyebrow, title, lead, actions, below, align = 'center', className, children, ...rest
}: HeroProps) {
  const centered = align === 'center';
  return (
    <section className={['sk-hero', className].filter(Boolean).join(' ')} {...rest}>
      <span className="sk-hero__orb" style={{ width: 220, height: 220, top: 40, insetInlineEnd: '8%' }} aria-hidden="true" />
      <span className="sk-hero__orb" style={{ width: 120, height: 120, bottom: 60, insetInlineStart: '6%', animationDelay: '1.6s' }} aria-hidden="true" />
      <div
        className="sk-container sk-hero__inner sk-stagger"
        style={centered ? { textAlign: 'center' } : undefined}
      >
        {eyebrow ? <div className="sk-eyebrow" style={centered ? { justifyContent: 'center' } : undefined}>{eyebrow}</div> : null}
        <h1 className="sk-display sk-display--xl" style={{ margin: '18px auto 0', maxWidth: 820 }}>{title}</h1>
        {lead ? (
          <p className="sk-lead" style={{ margin: '22px auto 0', maxWidth: 640 }}>{lead}</p>
        ) : null}
        {actions ? (
          <div className="sk-row" style={{ marginTop: 34, justifyContent: centered ? 'center' : 'flex-start' }}>
            {actions}
          </div>
        ) : null}
        {below ? <div style={{ marginTop: 44 }}>{below}</div> : null}
        {children}
      </div>
    </section>
  );
}

/* ------------------------------------------------------------------ Feature */
export interface FeatureProps extends Omit<HTMLAttributes<HTMLDivElement>, 'title'> {
  icon: ReactNode;
  title: ReactNode;
  children: ReactNode;
}

export function Feature({ icon, title, children, className, ...rest }: FeatureProps) {
  return (
    <div className={['sk-feature', className].filter(Boolean).join(' ')} {...rest}>
      <span className="sk-feature__icon" aria-hidden="true">{icon}</span>
      <h3 className="sk-title" style={{ fontSize: 18, marginBottom: 8 }}>{title}</h3>
      <p className="sk-muted" style={{ margin: 0, lineHeight: 1.75, fontSize: 14.5 }}>{children}</p>
    </div>
  );
}
