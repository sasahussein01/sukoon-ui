import {
  useEffect,
  useMemo,
  useRef,
  useState,
  type CSSProperties,
  type FormEvent,
  type ReactNode,
} from 'react';
import { BRANDS, BrandIcon, type SukoonBrand } from './brand-icons';

/**
 * Sukoon UI v71 (web) — composition parity with Flutter v70
 * (`lib/src/sukoon/v70/sukoon_composition_v70.dart`) and
 * `skills/sukoon-composition/SKILL.md`.
 *
 * One hue world, tinted hero scene with an animated route arc,
 * one big human question, one input, ONE saturated primary,
 * a quiet trust row of real logos, and a floating logo-sheet
 * dialog over a blurred backdrop (functional glass only).
 * Solid calm surfaces, gold seed micro, petal corner, Arabic RTL
 * first, no glow, no gradient, no emoji icons.
 *
 * Styles live in `sukoon.css` (`.sk-world`, `.sk-hero-scene`,
 * `.sk-composer`, `.sk-trust-row`, `.sk-logo-sheet`).
 */

/* ---------------------------------------------------------- hue worlds */

export type SukoonHueWorldName = 'sand' | 'sage' | 'clay' | 'night';

export interface SukoonHueWorld {
  name: SukoonHueWorldName | (string & {});
  background: string;
  tint: string;
  tintDeep: string;
  primary: string;
  onPrimary: string;
  ink: string;
  muted: string;
  surface: string;
  /** Gold micro-seed. Micro only — never a surface. */
  seed: string;
  dark: boolean;
}

/** Exact token values of the Flutter v70 `SukoonHueWorld` worlds. */
export const SUKOON_HUE_WORLDS: Record<SukoonHueWorldName, SukoonHueWorld> = {
  sand: {
    name: 'sand', background: '#FBF7EE', tint: '#F6E2A4', tintDeep: '#E8CD7E',
    primary: '#F0C33C', onPrimary: '#1D1A10', ink: '#201D12', muted: '#6E6752',
    surface: '#FFFFFF', seed: '#C9A227', dark: false,
  },
  sage: {
    name: 'sage', background: '#F7F5EE', tint: '#DDE8D6', tintDeep: '#B9CFA9',
    primary: '#4F6B4C', onPrimary: '#FFFFFF', ink: '#1C241B', muted: '#5F6B5C',
    surface: '#FFFFFF', seed: '#C9A227', dark: false,
  },
  clay: {
    name: 'clay', background: '#FBF4EE', tint: '#F3D8C4', tintDeep: '#E3B894',
    primary: '#B85C33', onPrimary: '#FFFFFF', ink: '#271A12', muted: '#7A6355',
    surface: '#FFFFFF', seed: '#C9A227', dark: false,
  },
  // Flutter name: nightSage.
  night: {
    name: 'night', background: '#121713', tint: '#22301F', tintDeep: '#31452C',
    primary: '#A9C49B', onPrimary: '#14200F', ink: '#F1EEE2', muted: '#A9B3A2',
    surface: '#1C231C', seed: '#C9A227', dark: true,
  },
};

export type SukoonWorldProp = SukoonHueWorldName | SukoonHueWorld;

export function resolveSukoonWorld(world: SukoonWorldProp = 'sage'): SukoonHueWorld {
  return typeof world === 'string' ? SUKOON_HUE_WORLDS[world] : world;
}

/** CSS custom properties for a world (also in sukoon.css per data attr). */
export function sukoonWorldCssVars(world: SukoonWorldProp = 'sage'): CSSProperties {
  const w = resolveSukoonWorld(world);
  return {
    '--sk-world-background': w.background,
    '--sk-world-tint': w.tint,
    '--sk-world-tint-deep': w.tintDeep,
    '--sk-world-primary': w.primary,
    '--sk-world-on-primary': w.onPrimary,
    '--sk-world-ink': w.ink,
    '--sk-world-muted': w.muted,
    '--sk-world-surface': w.surface,
    '--sk-world-seed': w.seed,
    colorScheme: w.dark ? 'dark' : 'light',
  } as CSSProperties;
}

function worldAttrs(world: SukoonWorldProp | undefined, className: string, style?: CSSProperties) {
  const w = resolveSukoonWorld(world);
  return {
    className: `sk-world ${className}`,
    'data-sukoon-world': w.name,
    style: { ...sukoonWorldCssVars(w), ...style },
  };
}

function usePrefersReducedMotion(): boolean {
  const [reduced, setReduced] = useState(false);
  useEffect(() => {
    const mq = window.matchMedia('(prefers-reduced-motion: reduce)');
    setReduced(mq.matches);
    const onChange = (e: MediaQueryListEvent) => setReduced(e.matches);
    mq.addEventListener('change', onChange);
    return () => mq.removeEventListener('change', onChange);
  }, []);
  return reduced;
}

/* ---------------------------------------------------------- hero scene */

export interface SukoonHeroSceneProps {
  world?: SukoonWorldProp;
  appName: string;
  appTagline: string;
  /** A real recent event, not a slogan. */
  statusPill: string;
  heroTitle: string;
  heroSub: string;
  fromLabel: string;
  toLabel: string;
  /** Optional object mark shown on the route (icon node, never emoji). */
  objectIcon?: ReactNode;
  stampLabel?: string;
  actionLabel?: string;
  onAction?: () => void;
  /** Animate the route arc + traveling seed. Default true; always
   *  disabled under `prefers-reduced-motion`. */
  animated?: boolean;
  className?: string;
  style?: CSSProperties;
}

/**
 * Tinted hero scene (~40% of the screen): app row, status pill,
 * painted spatial scene with a dashed route arc between two labeled
 * endpoints and a traveling gold seed, hero title, stamp corner mark.
 */
export function SukoonHeroScene(props: SukoonHeroSceneProps) {
  const {
    world = 'sage', appName, appTagline, statusPill, heroTitle, heroSub,
    fromLabel, toLabel, objectIcon, stampLabel = 'سكون',
    actionLabel, onAction, animated = true, className = '', style,
  } = props;
  const reduced = usePrefersReducedMotion();
  const motion = animated && !reduced;
  // Spatial scene coordinates (physical, like the Flutter painter):
  // start at 80% width, end at 22%, control point high in the middle.
  const arc = 'M 320 94 Q 208 34 88 83';
  return (
    <section {...worldAttrs(world, `sk-hero-scene ${className}`, style)}>
      <div className="sk-hero-scene__app-row">
        <span className="sk-hero-scene__mark" aria-hidden="true">
          <span className="sk-hero-scene__seed" />
        </span>
        <span className="sk-hero-scene__app-text">
          <strong>{appName}</strong>
          <small>{appTagline}</small>
        </span>
        {actionLabel ? (
          <button type="button" className="sk-hero-scene__action" onClick={onAction}>
            {actionLabel}
          </button>
        ) : null}
      </div>

      <p className="sk-hero-scene__status">
        <span className="sk-hero-scene__status-dot" aria-hidden="true" />
        {statusPill}
      </p>

      <div className="sk-hero-scene__stage" aria-hidden="true">
        <svg
          className="sk-hero-scene__svg"
          viewBox="0 0 400 180"
          preserveAspectRatio="none"
          focusable="false"
        >
          <path className="sk-hero-scene__land" d="M0 150 Q90 96 190 128 T400 118 V180 H0 Z" />
          <path className="sk-hero-scene__land sk-hero-scene__land--far" d="M0 66 Q120 22 240 52 T400 40 V0 H0 Z" />
          <path className="sk-hero-scene__arc-track" d={arc} />
          <path
            className={`sk-hero-scene__arc${motion ? ' is-animated' : ''}`}
            d={arc}
            pathLength={100}
          />
          <circle className="sk-hero-scene__endpoint" cx={320} cy={94} r={6} />
          <circle className="sk-hero-scene__endpoint" cx={88} cy={83} r={6} />
          <circle className="sk-hero-scene__seed-dot" r={5} cx={motion ? undefined : 88} cy={motion ? undefined : 83}>
            {motion ? (
              <animateMotion dur="3.6s" repeatCount="indefinite" path={arc} />
            ) : null}
          </circle>
        </svg>
        {objectIcon ? <span className="sk-hero-scene__object">{objectIcon}</span> : null}
        <span className="sk-hero-scene__endpoint-label sk-hero-scene__endpoint-label--from">
          {fromLabel}
        </span>
        <span className="sk-hero-scene__endpoint-label sk-hero-scene__endpoint-label--to">
          {toLabel}
        </span>
      </div>

      <div className="sk-hero-scene__title-block">
        <h2 className="sk-hero-scene__title">{heroTitle}</h2>
        <p className="sk-hero-scene__sub">{heroSub}</p>
      </div>

      <span className="sk-hero-scene__stamp" aria-hidden="true">
        <span className="sk-hero-scene__seed" />
        {stampLabel}
      </span>
    </section>
  );
}

/* ----------------------------------------------------- question composer */

export interface SukoonComposerChip {
  label: string;
  icon?: ReactNode;
  /** Value placed in the field when tapped. Defaults to `label`. */
  value?: string;
}

export interface SukoonQuestionComposerProps {
  world?: SukoonWorldProp;
  /** The sentence a person would say: «فين شحنتي؟» */
  question: string;
  sub: string;
  hint: string;
  buttonLabel: string;
  buttonIcon?: ReactNode;
  value?: string;
  defaultValue?: string;
  onValueChange?: (value: string) => void;
  onSubmit?: (value: string) => void;
  /** Quiet secondary paths — chips, never rival buttons. */
  chips?: SukoonComposerChip[];
  chipsCaption?: string;
  onChip?: (chip: SukoonComposerChip) => void;
  /** When the field is empty, the primary first tries to paste from
   *  the clipboard (paste-first domains). Default true. */
  pasteFirst?: boolean;
  inputId?: string;
  className?: string;
  style?: CSSProperties;
}

/** One big human question, one-line sub, ONE input, ONE saturated primary. */
export function SukoonQuestionComposer(props: SukoonQuestionComposerProps) {
  const {
    world = 'sage', question, sub, hint, buttonLabel, buttonIcon,
    value, defaultValue = '', onValueChange, onSubmit,
    chips = [], chipsCaption, onChip, pasteFirst = true,
    inputId, className = '', style,
  } = props;
  const [inner, setInner] = useState(defaultValue);
  const current = value ?? inner;
  const setValue = (next: string) => {
    if (value === undefined) setInner(next);
    onValueChange?.(next);
  };

  const submit = async (e: FormEvent) => {
    e.preventDefault();
    let text = current.trim();
    if (!text && pasteFirst && typeof navigator !== 'undefined' && navigator.clipboard?.readText) {
      try {
        text = (await navigator.clipboard.readText()).trim();
        if (text) setValue(text);
      } catch {
        /* clipboard denied — submit empty, host decides */
      }
    }
    onSubmit?.(text);
  };

  return (
    <form
      {...worldAttrs(world, `sk-composer ${className}`, style)}
      onSubmit={submit}
    >
      <h2 className="sk-composer__question">
        <label htmlFor={inputId}>{question}</label>
      </h2>
      <p className="sk-composer__sub">{sub}</p>
      <input
        id={inputId}
        className="sk-composer__input"
        type="text"
        value={current}
        placeholder={hint}
        onChange={(e) => setValue(e.target.value)}
        autoComplete="off"
      />
      <button type="submit" className="sk-composer__primary">
        {buttonIcon ? <span className="sk-composer__primary-icon" aria-hidden="true">{buttonIcon}</span> : null}
        {buttonLabel}
      </button>
      {chips.length > 0 ? (
        <div className="sk-composer__chips">
          {chipsCaption ? <span className="sk-composer__chips-caption">{chipsCaption}</span> : null}
          {chips.map((chip) => (
            <button
              key={chip.label}
              type="button"
              className="sk-composer__chip"
              onClick={() => {
                setValue(chip.value ?? chip.label);
                onChip?.(chip);
              }}
            >
              {chip.icon ? <span aria-hidden="true">{chip.icon}</span> : null}
              {chip.label}
            </button>
          ))}
        </div>
      ) : null}
    </form>
  );
}

/* ------------------------------------------------------------ trust row */

export interface SukoonTrustRowProps {
  world?: SukoonWorldProp;
  /** One honest caption. No invented metrics, no fake numbers. */
  caption: string;
  /** Real brand logos (bundled open-licensed marks). */
  brands: SukoonBrand[];
  className?: string;
  style?: CSSProperties;
}

/** Quiet trust row: honest caption + real logos in white petal tiles. */
export function SukoonTrustRow(props: SukoonTrustRowProps) {
  const { world = 'sage', caption, brands, className = '', style } = props;
  return (
    <div {...worldAttrs(world, `sk-trust-row ${className}`, style)}>
      <p className="sk-trust-row__caption">{caption}</p>
      <ul className="sk-trust-row__logos">
        {brands.map((brand) => (
          <li key={brand} className="sk-trust-row__tile" title={BRANDS[brand].label}>
            <BrandIcon brand={brand} size={24} />
            <span className="sk-visually-hidden">{BRANDS[brand].label}</span>
          </li>
        ))}
      </ul>
    </div>
  );
}

/* -------------------------------------------------------------- hero app */

export interface SukoonHeroAppProps
  extends Omit<SukoonHeroSceneProps, 'className' | 'style'> {
  question: string;
  questionSub: string;
  hint: string;
  buttonLabel: string;
  buttonIcon?: ReactNode;
  onSubmit?: (value: string) => void;
  chips?: SukoonComposerChip[];
  chipsCaption?: string;
  onChip?: (chip: SukoonComposerChip) => void;
  trustCaption?: string;
  trustBrands?: SukoonBrand[];
  className?: string;
  style?: CSSProperties;
}

/**
 * The whole v70 recipe composed: hero scene → human question →
 * one input → ONE saturated primary → quiet chips → trust row.
 * Start flagship/home screens from here, not from zero.
 */
export function SukoonHeroApp(props: SukoonHeroAppProps) {
  const {
    world = 'sage', question, questionSub, hint, buttonLabel, buttonIcon,
    onSubmit, chips, chipsCaption, onChip, trustCaption, trustBrands = [],
    className = '', style, ...scene
  } = props;
  return (
    <div {...worldAttrs(world, `sk-hero-app ${className}`, style)}>
      <SukoonHeroScene world={world} {...scene} />
      <SukoonQuestionComposer
        world={world}
        question={question}
        sub={questionSub}
        hint={hint}
        buttonLabel={buttonLabel}
        buttonIcon={buttonIcon}
        onSubmit={onSubmit}
        chips={chips}
        chipsCaption={chipsCaption}
        onChip={onChip}
      />
      {trustCaption && trustBrands.length > 0 ? (
        <SukoonTrustRow world={world} caption={trustCaption} brands={trustBrands} />
      ) : null}
    </div>
  );
}

/* ------------------------------------------------------- logo sheet dialog */

export interface SukoonWorkspaceItem {
  brand: SukoonBrand;
  name: string;
  /** Domain or quiet subtitle, e.g. `gmail.com`. */
  subtitle: string;
  id?: string;
}

export interface SukoonLogoSheetDialogProps {
  world?: SukoonWorldProp;
  title: string;
  subtitle: string;
  items: SukoonWorkspaceItem[];
  /** Controlled visibility. Omit to render inline/always. */
  open?: boolean;
  onClose?: () => void;
  initialGrid?: boolean;
  /** Multi-select with count badge + one confirm primary. Default true. */
  multiSelect?: boolean;
  initialSelected?: string[];
  onSelectionChange?: (selectedIds: string[]) => void;
  onConfirm?: (selected: SukoonWorkspaceItem[]) => void;
  confirmLabel?: string;
  /** Fired on every row tap (Flutter `onSelect` parity, by index). */
  onSelect?: (index: number, item: SukoonWorkspaceItem) => void;
  onAdd?: () => void;
  addLabel?: string;
  searchPlaceholder?: string;
  emptyLabel?: string;
  /** Items per page; page dots appear when items exceed it. Default 8. */
  pageSize?: number;
  className?: string;
  style?: CSSProperties;
}

const itemId = (item: SukoonWorkspaceItem, index: number) =>
  item.id ?? `${item.brand}-${index}`;

/**
 * Floating logo sheet: real backdrop blur + dim over the actual
 * screen (functional glass), petal corners, search, segmented
 * grid/list pill, multi-select with count badge, rows of REAL brand
 * logos in rounded white tiles, page dots with a gold-seed active
 * dot, one add button, ONE confirm primary. Never a flat alert box.
 */
export function SukoonLogoSheetDialog(props: SukoonLogoSheetDialogProps) {
  const {
    world = 'sage', title, subtitle, items, open, onClose,
    initialGrid = false, multiSelect = true, initialSelected = [],
    onSelectionChange, onConfirm, confirmLabel = 'تأكيد الاختيار',
    onSelect, onAdd, addLabel = 'إضافة', searchPlaceholder = 'ابحث بالاسم أو النطاق…',
    emptyLabel = 'لا نتائج مطابقة', pageSize = 8, className = '', style,
  } = props;
  const [query, setQuery] = useState('');
  const [grid, setGrid] = useState(initialGrid);
  const [page, setPage] = useState(0);
  const [selected, setSelected] = useState<ReadonlySet<string>>(
    () => new Set(initialSelected),
  );
  const searchRef = useRef<HTMLInputElement>(null);
  const visible = open !== false;

  useEffect(() => {
    if (!visible) return;
    searchRef.current?.focus();
    const onKey = (e: KeyboardEvent) => {
      if (e.key === 'Escape') onClose?.();
    };
    document.addEventListener('keydown', onKey);
    return () => document.removeEventListener('keydown', onKey);
  }, [visible, onClose]);

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    return items
      .map((item, index) => ({ item, index, id: itemId(item, index) }))
      .filter(({ item }) =>
        !q ||
        item.name.toLowerCase().includes(q) ||
        item.subtitle.toLowerCase().includes(q) ||
        BRANDS[item.brand].label.toLowerCase().includes(q) ||
        BRANDS[item.brand].arabicLabel.includes(q),
      );
  }, [items, query]);

  const pageCount = Math.max(1, Math.ceil(filtered.length / pageSize));
  const safePage = Math.min(page, pageCount - 1);
  const pageItems = filtered.slice(safePage * pageSize, safePage * pageSize + pageSize);

  if (!visible) return null;

  const toggle = (id: string, index: number, item: SukoonWorkspaceItem) => {
    onSelect?.(index, item);
    const next = new Set(multiSelect ? selected : []);
    if (next.has(id)) next.delete(id);
    else next.add(id);
    setSelected(next);
    onSelectionChange?.([...next]);
  };

  const selectedItems = items.filter((item, i) => selected.has(itemId(item, i)));

  return (
    <div
      className="sk-logo-sheet-backdrop"
      onMouseDown={(e) => {
        if (e.target === e.currentTarget) onClose?.();
      }}
    >
      <div
        {...worldAttrs(world, `sk-logo-sheet ${className}`, style)}
        role="dialog"
        aria-modal="true"
        aria-label={title}
      >
        <header className="sk-logo-sheet__head">
          <div className="sk-logo-sheet__titles">
            <h2 className="sk-logo-sheet__title">{title}</h2>
            <p className="sk-logo-sheet__subtitle">{subtitle}</p>
          </div>
          {selected.size > 0 ? (
            <span className="sk-logo-sheet__count" aria-label={`${selected.size} مختار`}>
              {selected.size}
            </span>
          ) : null}
          {onClose ? (
            <button type="button" className="sk-logo-sheet__close" onClick={onClose} aria-label="إغلاق">
              <svg viewBox="0 0 16 16" width="15" height="15" aria-hidden="true">
                <path d="M3 3l10 10M13 3L3 13" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" fill="none" />
              </svg>
            </button>
          ) : null}
        </header>

        <div className="sk-logo-sheet__toolbar">
          <label className="sk-logo-sheet__search">
            <svg viewBox="0 0 16 16" width="15" height="15" aria-hidden="true">
              <circle cx="7" cy="7" r="4.6" stroke="currentColor" strokeWidth="1.7" fill="none" />
              <path d="M10.6 10.6L14 14" stroke="currentColor" strokeWidth="1.7" strokeLinecap="round" />
            </svg>
            <input
              ref={searchRef}
              type="search"
              value={query}
              placeholder={searchPlaceholder}
              onChange={(e) => {
                setQuery(e.target.value);
                setPage(0);
              }}
            />
          </label>
          <div className="sk-logo-sheet__segmented" role="group" aria-label="طريقة العرض">
            <button
              type="button"
              className={!grid ? 'is-active' : ''}
              aria-pressed={!grid}
              onClick={() => setGrid(false)}
            >
              قائمة
            </button>
            <button
              type="button"
              className={grid ? 'is-active' : ''}
              aria-pressed={grid}
              onClick={() => setGrid(true)}
            >
              شبكة
            </button>
          </div>
          {onAdd ? (
            <button type="button" className="sk-logo-sheet__add" onClick={onAdd}>
              + {addLabel}
            </button>
          ) : null}
        </div>

        {pageItems.length === 0 ? (
          <p className="sk-logo-sheet__empty">{emptyLabel}</p>
        ) : (
          <ul className={grid ? 'sk-logo-sheet__grid' : 'sk-logo-sheet__list'}>
            {pageItems.map(({ item, index, id }) => {
              const isSelected = selected.has(id);
              return (
                <li key={id}>
                  <button
                    type="button"
                    className={`sk-logo-sheet__row${isSelected ? ' is-selected' : ''}`}
                    aria-pressed={isSelected}
                    onClick={() => toggle(id, index, item)}
                  >
                    <span className="sk-logo-sheet__tile">
                      <BrandIcon brand={item.brand} size={grid ? 30 : 26} />
                    </span>
                    <span className="sk-logo-sheet__row-text">
                      <strong>{item.name}</strong>
                      <small dir="ltr">{item.subtitle}</small>
                    </span>
                    <span className="sk-logo-sheet__check" aria-hidden="true">
                      {isSelected ? (
                        <svg viewBox="0 0 16 16" width="13" height="13">
                          <path d="M2.5 8.5l3.5 3.5L13.5 4" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" fill="none" />
                        </svg>
                      ) : null}
                    </span>
                  </button>
                </li>
              );
            })}
          </ul>
        )}

        {pageCount > 1 ? (
          <div className="sk-logo-sheet__dots" role="group" aria-label="الصفحات">
            {Array.from({ length: pageCount }, (_, i) => (
              <button
                key={i}
                type="button"
                className={i === safePage ? 'is-active' : ''}
                aria-label={`صفحة ${i + 1}`}
                aria-current={i === safePage || undefined}
                onClick={() => setPage(i)}
              />
            ))}
          </div>
        ) : null}

        {onConfirm ? (
          <button
            type="button"
            className="sk-logo-sheet__confirm"
            disabled={selected.size === 0}
            onClick={() => onConfirm(selectedItems)}
          >
            {confirmLabel}
            {selected.size > 0 ? ` (${selected.size})` : ''}
          </button>
        ) : null}
      </div>
    </div>
  );
}

/* --------------------------------------------------- composition audit */

export interface SukoonCompositionInput {
  primaryActions?: number;
  heroRatio?: number;
  hueFamilies?: number;
  equalCardStack?: number;
  hasGradient?: boolean;
  hasGlow?: boolean;
  emojiIcons?: number;
  questionHeadline?: boolean;
  trustRowRealLogos?: boolean;
}

export interface SukoonCompositionResult {
  score: number;
  findings: string[];
  passes: boolean;
}

/** Web twin of Flutter `SukoonCompositionAudit`. Ship at score ≤ 5. */
export function sukoonCompositionAudit(
  input: SukoonCompositionInput = {},
): SukoonCompositionResult {
  const {
    primaryActions = 1, heroRatio = 0.42, hueFamilies = 1, equalCardStack = 0,
    hasGradient = false, hasGlow = false, emojiIcons = 0,
    questionHeadline = true, trustRowRealLogos = true,
  } = input;
  const findings: string[] = [];
  let score = 0;
  if (primaryActions !== 1) { score += 4; findings.push('exactly ONE saturated primary action'); }
  if (heroRatio < 0.3 || heroRatio > 0.55) { score += 3; findings.push('hero scene should be 30–55% of the screen'); }
  if (hueFamilies !== 1) { score += 4; findings.push('one hue world only'); }
  if (equalCardStack > 0) { score += 3; findings.push('no equal card stack'); }
  if (hasGradient) { score += 3; findings.push('no gradients'); }
  if (hasGlow) { score += 3; findings.push('no glow'); }
  if (emojiIcons > 0) { score += 2; findings.push('no emoji icons'); }
  if (!questionHeadline) { score += 3; findings.push('headline must be a human question'); }
  if (!trustRowRealLogos) { score += 2; findings.push('trust row needs real logos'); }
  return { score, findings, passes: score <= 5 };
}
