import type { ButtonHTMLAttributes, CSSProperties } from 'react';
import { BRAND_SVG } from './brand-svg-data';

/**
 * Sukoon brand & programming-language icons for the web.
 *
 * The logos are the real brand marks (v9.1), from the CC0-1.0 Iconify
 * "SVG Logos" collection and Simple Icons — see `brand-svg-data.ts`
 * and the repo's `docs/BRAND_ICONS.md`. Brand names/marks belong to
 * their owners and are referenced nominatively so an app can identify
 * the service it connects to.
 *
 * ```tsx
 * <BrandIcon brand="gmail" size={28} />
 * <ConnectButton brand="gmail" onClick={connect} />   // «ربط حساب Gmail» in RTL/ar
 * <LanguageChip fileName="main.py" />
 * ```
 */

export type SukoonBrand =
  | 'gmail' | 'google' | 'github' | 'gitlab' | 'apple' | 'microsoft'
  | 'facebook' | 'instagram' | 'x' | 'whatsapp' | 'telegram' | 'youtube'
  | 'spotify' | 'netflix' | 'amazon' | 'paypal' | 'visa' | 'mastercard'
  | 'python' | 'html5' | 'css3' | 'javascript' | 'typescript' | 'java'
  | 'kotlin' | 'swift' | 'dart' | 'flutter' | 'react' | 'vue' | 'angular'
  | 'node' | 'php' | 'ruby' | 'go' | 'rust' | 'cpp' | 'csharp' | 'docker'
  | 'firebase' | 'figma' | 'vscode' | 'android' | 'ios';

export interface BrandMeta {
  label: string;
  arabicLabel: string;
  color: string;
  onColor: string;
}

export const BRANDS: Record<SukoonBrand, BrandMeta> = {
  gmail: { label: 'Gmail', arabicLabel: 'جيميل', color: '#EA4335', onColor: '#fff' },
  google: { label: 'Google', arabicLabel: 'جوجل', color: '#4285F4', onColor: '#fff' },
  github: { label: 'GitHub', arabicLabel: 'جيت هاب', color: '#181717', onColor: '#fff' },
  gitlab: { label: 'GitLab', arabicLabel: 'جيت لاب', color: '#FC6D26', onColor: '#fff' },
  apple: { label: 'Apple', arabicLabel: 'آبل', color: '#000', onColor: '#fff' },
  microsoft: { label: 'Microsoft', arabicLabel: 'مايكروسوفت', color: '#00A4EF', onColor: '#fff' },
  facebook: { label: 'Facebook', arabicLabel: 'فيسبوك', color: '#1877F2', onColor: '#fff' },
  instagram: { label: 'Instagram', arabicLabel: 'إنستجرام', color: '#E4405F', onColor: '#fff' },
  x: { label: 'X', arabicLabel: 'إكس', color: '#000', onColor: '#fff' },
  whatsapp: { label: 'WhatsApp', arabicLabel: 'واتساب', color: '#25D366', onColor: '#fff' },
  telegram: { label: 'Telegram', arabicLabel: 'تيليجرام', color: '#26A5E4', onColor: '#fff' },
  youtube: { label: 'YouTube', arabicLabel: 'يوتيوب', color: '#FF0000', onColor: '#fff' },
  spotify: { label: 'Spotify', arabicLabel: 'سبوتيفاي', color: '#1DB954', onColor: '#000' },
  netflix: { label: 'Netflix', arabicLabel: 'نتفليكس', color: '#E50914', onColor: '#fff' },
  amazon: { label: 'Amazon', arabicLabel: 'أمازون', color: '#FF9900', onColor: '#131921' },
  paypal: { label: 'PayPal', arabicLabel: 'باي بال', color: '#003087', onColor: '#fff' },
  visa: { label: 'Visa', arabicLabel: 'فيزا', color: '#1A1F71', onColor: '#fff' },
  mastercard: { label: 'Mastercard', arabicLabel: 'ماستركارد', color: '#EB001B', onColor: '#fff' },
  python: { label: 'Python', arabicLabel: 'بايثون', color: '#3776AB', onColor: '#fff' },
  html5: { label: 'HTML5', arabicLabel: 'HTML5', color: '#E34F26', onColor: '#fff' },
  css3: { label: 'CSS3', arabicLabel: 'CSS3', color: '#1572B6', onColor: '#fff' },
  javascript: { label: 'JavaScript', arabicLabel: 'جافا سكريبت', color: '#F7DF1E', onColor: '#000' },
  typescript: { label: 'TypeScript', arabicLabel: 'تايب سكريبت', color: '#3178C6', onColor: '#fff' },
  java: { label: 'Java', arabicLabel: 'جافا', color: '#ED8B00', onColor: '#fff' },
  kotlin: { label: 'Kotlin', arabicLabel: 'كوتلن', color: '#7F52FF', onColor: '#fff' },
  swift: { label: 'Swift', arabicLabel: 'سويفت', color: '#F05138', onColor: '#fff' },
  dart: { label: 'Dart', arabicLabel: 'دارت', color: '#0175C2', onColor: '#fff' },
  flutter: { label: 'Flutter', arabicLabel: 'فلاتر', color: '#02569B', onColor: '#fff' },
  react: { label: 'React', arabicLabel: 'ريأكت', color: '#61DAFB', onColor: '#20232A' },
  vue: { label: 'Vue', arabicLabel: 'فيو', color: '#42B883', onColor: '#fff' },
  angular: { label: 'Angular', arabicLabel: 'أنجولار', color: '#DD0031', onColor: '#fff' },
  node: { label: 'Node.js', arabicLabel: 'نود', color: '#339933', onColor: '#fff' },
  php: { label: 'PHP', arabicLabel: 'PHP', color: '#777BB4', onColor: '#fff' },
  ruby: { label: 'Ruby', arabicLabel: 'روبي', color: '#CC342D', onColor: '#fff' },
  go: { label: 'Go', arabicLabel: 'جو', color: '#00ADD8', onColor: '#fff' },
  rust: { label: 'Rust', arabicLabel: 'راست', color: '#DEA584', onColor: '#000' },
  cpp: { label: 'C++', arabicLabel: 'C++', color: '#00599C', onColor: '#fff' },
  csharp: { label: 'C#', arabicLabel: 'C#', color: '#68217A', onColor: '#fff' },
  docker: { label: 'Docker', arabicLabel: 'دوكر', color: '#2496ED', onColor: '#fff' },
  firebase: { label: 'Firebase', arabicLabel: 'فايربيس', color: '#FFCA28', onColor: '#5D4037' },
  figma: { label: 'Figma', arabicLabel: 'فيجما', color: '#F24E1E', onColor: '#fff' },
  vscode: { label: 'VS Code', arabicLabel: 'VS Code', color: '#007ACC', onColor: '#fff' },
  android: { label: 'Android', arabicLabel: 'أندرويد', color: '#3DDC84', onColor: '#073042' },
  ios: { label: 'iOS', arabicLabel: 'iOS', color: '#000', onColor: '#fff' },
};

const EXTENSIONS: Record<string, SukoonBrand> = {
  py: 'python', html: 'html5', htm: 'html5', css: 'css3', scss: 'css3',
  js: 'javascript', mjs: 'javascript', cjs: 'javascript', jsx: 'react',
  ts: 'typescript', tsx: 'typescript', java: 'java', kt: 'kotlin',
  kts: 'kotlin', swift: 'swift', dart: 'dart', vue: 'vue', php: 'php',
  rb: 'ruby', go: 'go', rs: 'rust', cpp: 'cpp', cc: 'cpp', cxx: 'cpp',
  hpp: 'cpp', c: 'cpp', h: 'cpp', cs: 'csharp',
};

/** Resolve a file extension (`py`, `.py`) to a brand, if any. */
export function brandForExtension(extension: string): SukoonBrand | null {
  return EXTENSIONS[extension.trim().toLowerCase().replace(/^\./, '')] ?? null;
}

/** Resolve a file name/path (`src/main.py`, `Dockerfile`) to a brand. */
export function brandForFileName(fileName: string): SukoonBrand | null {
  const base = fileName.split(/[/\\]/).pop()?.toLowerCase() ?? '';
  if (base === 'dockerfile' || base.startsWith('docker-compose.')) return 'docker';
  if (base === 'pubspec.yaml' || base === 'pubspec.yml') return 'flutter';
  if (base === 'package.json') return 'node';
  if (base === 'gemfile') return 'ruby';
  if (base === 'go.mod') return 'go';
  if (base === 'cargo.toml') return 'rust';
  const dot = base.lastIndexOf('.');
  return dot > 0 ? brandForExtension(base.slice(dot + 1)) : null;
}

/* ------------------------------------------------------------- components */

export interface BrandIconProps {
  brand: SukoonBrand;
  size?: number;
  /** `color` (default), `mono` (currentColor), or `tile` (petal tile). */
  variant?: 'color' | 'mono' | 'tile';
  className?: string;
  style?: CSSProperties;
  title?: string;
}

export function BrandIcon({ brand, size = 24, variant = 'color', className, style, title }: BrandIconProps) {
  const meta = BRANDS[brand];
  const data = BRAND_SVG[brand];
  const logo = (edge: number, x = 0, y = 0) => (
    <svg x={x} y={y} width={edge} height={edge} viewBox={data.viewBox}
      preserveAspectRatio="xMidYMid meet" aria-hidden="true"
      dangerouslySetInnerHTML={{ __html: data.body }} />
  );
  if (variant === 'tile') {
    return (
      <svg
        className={['sk-brand-icon', 'sk-brand-icon--tile', className].filter(Boolean).join(' ')}
        width={size} height={size} viewBox="0 0 48 48" style={style}
        role={title ? 'img' : undefined} aria-label={title} aria-hidden={title ? undefined : true}
        data-brand={brand}
      >
        <path d="M16 1h31v31a15 15 0 0 1-15 15H16A15 15 0 0 1 1 32V16A15 15 0 0 1 16 1z"
          fill="#fff" stroke={meta.color} strokeOpacity=".35" strokeWidth="1.1" />
        {logo(33.6, 7.2, 7.2)}
        <circle cx="8.5" cy="40.5" r="2.1" fill="var(--sk-tertiary, #C9A227)" />
      </svg>
    );
  }
  return (
    <svg
      className={['sk-brand-icon', `sk-brand-icon--${variant}`, className].filter(Boolean).join(' ')}
      width={size} height={size} viewBox={data.viewBox}
      preserveAspectRatio="xMidYMid meet" style={style}
      role={title ? 'img' : undefined} aria-label={title} aria-hidden={title ? undefined : true}
      data-brand={brand}
      dangerouslySetInnerHTML={{ __html: data.body }}
    />
  );
}

export interface ConnectButtonProps extends ButtonHTMLAttributes<HTMLButtonElement> {
  brand: SukoonBrand;
  /** Defaults to «ربط حساب X» when `lang="ar"`, else "Continue with X". */
  label?: string;
  lang?: 'ar' | 'en';
  variant?: 'tonal' | 'filled' | 'outline';
  block?: boolean;
}

/** "Connect / continue with" button — the logo appears automatically. */
export function ConnectButton({
  brand, label, lang = 'en', variant = 'tonal', block = true,
  className, type = 'button', style, ...rest
}: ConnectButtonProps) {
  const meta = BRANDS[brand];
  const text = label ?? (lang === 'ar' ? `ربط حساب ${meta.label}` : `Continue with ${meta.label}`);
  const cls = [
    'sk-connect-btn', `sk-connect-btn--${variant}`,
    block ? 'sk-connect-btn--block' : '', className,
  ].filter(Boolean).join(' ');
  const vars = {
    '--sk-brand': meta.color,
    '--sk-brand-on': meta.onColor,
    ...style,
  } as CSSProperties;
  return (
    <button type={type} className={cls} style={vars} {...rest}>
      {variant === 'filled'
        ? <span className="sk-connect-btn__disc"><BrandIcon brand={brand} size={22} /></span>
        : <BrandIcon brand={brand} size={24} />}
      <span>{text}</span>
    </button>
  );
}

const FORMAT_NAMES: Record<string, { name: string; color: string }> = {
  json: { name: 'JSON', color: '#B8860B' },
  md: { name: 'Markdown', color: '#083FA1' },
  markdown: { name: 'Markdown', color: '#083FA1' },
  txt: { name: 'Text', color: '#607D8B' },
  yml: { name: 'YAML', color: '#CB171E' },
  yaml: { name: 'YAML', color: '#CB171E' },
  toml: { name: 'TOML', color: '#9C4221' },
  xml: { name: 'XML', color: '#F16529' },
  sql: { name: 'SQL', color: '#336791' },
  sh: { name: 'Shell', color: '#4EAA25' },
};

export interface LanguageChipProps {
  fileName?: string;
  extension?: string;
  showExtension?: boolean;
  selected?: boolean;
  className?: string;
  onClick?: () => void;
}

/** Pill identifying a file's language: `<LanguageChip fileName="main.py" />`. */
export function LanguageChip({ fileName, extension, showExtension, selected, className, onClick }: LanguageChipProps) {
  const ext = (extension ?? fileName?.split('.').pop() ?? '')
    .trim().toLowerCase().replace(/^\./, '');
  const brand = fileName ? brandForFileName(fileName) : brandForExtension(ext);
  const format = FORMAT_NAMES[ext];
  const name = format?.name ?? (brand ? BRANDS[brand].label : ext ? ext.toUpperCase() : 'File');
  const color = format?.color ?? (brand ? BRANDS[brand].color : '#607D8B');
  const vars = { '--sk-brand': color } as CSSProperties;
  const cls = ['sk-lang-chip', selected ? 'sk-lang-chip--selected' : '', className]
    .filter(Boolean).join(' ');
  const content = (
    <>
      {brand
        ? <BrandIcon brand={brand} size={18} />
        : (
          <svg width="18" height="18" viewBox="0 0 48 48" aria-hidden="true">
            <path d="M13 5h16l8 8v30H13z" fill={color} fillOpacity=".18" stroke={color} strokeWidth="3" strokeLinejoin="round" />
            <path d="M19 24h12M19 32h8" stroke={color} strokeWidth="3.4" strokeLinecap="round" />
          </svg>
        )}
      <span>{showExtension && ext ? `${name} · .${ext}` : name}</span>
    </>
  );
  return onClick
    ? <button type="button" className={cls} style={vars} onClick={onClick}>{content}</button>
    : <span className={cls} style={vars}>{content}</span>;
}

/** Grid of every brand tile with EN/AR names (demo / picker use). */
export function BrandGallery({ onSelect, className }: {
  onSelect?: (brand: SukoonBrand) => void;
  className?: string;
}) {
  const brands = Object.keys(BRANDS) as SukoonBrand[];
  return (
    <div className={['sk-brand-gallery', className].filter(Boolean).join(' ')}>
      {brands.map((brand) => (
        <button key={brand} type="button" className="sk-brand-gallery__cell"
          onClick={onSelect ? () => onSelect(brand) : undefined}>
          <BrandIcon brand={brand} size={52} variant="tile" />
          <span className="sk-brand-gallery__name">{BRANDS[brand].label}</span>
          <span className="sk-brand-gallery__ar">{BRANDS[brand].arabicLabel}</span>
        </button>
      ))}
    </div>
  );
}
