import type { ButtonHTMLAttributes, CSSProperties, ReactNode } from 'react';

/**
 * Sukoon brand & programming-language icons for the web.
 *
 * Every glyph is an original, simplified inline-SVG rendering (letters,
 * geometric shapes, brand colors) — no official logo artwork is bundled.
 * Brand names/marks belong to their owners and are referenced
 * nominatively so an app can identify the service it connects to.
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

/* ------------------------------------------------------------ glyph art */
/* Simplified original shapes on a 48×48 grid, mirroring the Flutter set. */

function T({ x, y, size, fill, children, italic }: {
  x: number; y: number; size: number; fill: string; children: string; italic?: boolean;
}) {
  return (
    <text x={x} y={y} fontSize={size} fontWeight={800} fill={fill}
      fontStyle={italic ? 'italic' : undefined}
      textAnchor="middle" dominantBaseline="central"
      fontFamily="system-ui, sans-serif">{children}</text>
  );
}

const shield = 'M9 6h30l-2.5 29L24 43 11.5 35z';
const hexagon = 'M24 5 40.5 14.5v19L24 43 7.5 33.5v-19z';
const applePath =
  'M25 13c0-5 3-8.5 8-9 0 5-3 8.5-8 9zM24 16c-2.5-3.5-8-4.5-11-.5C8 20 9 30 12.5 37c2 4 4 5 6 5 2 0 3.5-1 5.5-1s3.5 1 5.5 1c2.5 0 4.5-2.5 6.5-6-4-1.5-6-4.5-6-8.5 0-4 2.5-7 6-8.5-2-4-6.5-5-9-3.5-1 .7-2 1.5-3 1z';

const GLYPHS: Record<SukoonBrand, ReactNode> = {
  gmail: (<>
    <path d="M8 38V14" stroke="#4285F4" strokeWidth="6.5" strokeLinecap="round" />
    <path d="M8 13l16 14L40 13" fill="none" stroke="#EA4335" strokeWidth="6.5" strokeLinecap="round" strokeLinejoin="round" />
    <path d="M40 14v24" stroke="#FBBC04" strokeWidth="6.5" strokeLinecap="round" />
    <path d="M11 39h26" stroke="#34A853" strokeWidth="5" strokeLinecap="round" />
  </>),
  google: (<>
    <path d="M38.5 13.5A16 16 0 0 0 12 15" fill="none" stroke="#EA4335" strokeWidth="7" strokeLinecap="round" />
    <path d="M9.5 19A16 16 0 0 0 14 36" fill="none" stroke="#FBBC04" strokeWidth="7" strokeLinecap="round" />
    <path d="M15 37.5A16 16 0 0 0 38 34" fill="none" stroke="#34A853" strokeWidth="7" strokeLinecap="round" />
    <path d="M24 24h17" stroke="#4285F4" strokeWidth="7" strokeLinecap="round" />
  </>),
  github: (<>
    <circle cx="24" cy="24" r="20" fill="#181717" />
    <path d="M13 20 12 10l8 5M35 20l1-10-8 5" fill="#fff" />
    <circle cx="24" cy="25" r="11.5" fill="#fff" />
    <circle cx="19.5" cy="24" r="1.9" fill="#181717" />
    <circle cx="28.5" cy="24" r="1.9" fill="#181717" />
    <path d="M19.5 29.5a6 4 0 0 0 9 0" fill="none" stroke="#181717" strokeWidth="2" strokeLinecap="round" />
  </>),
  gitlab: (<>
    <path d="M24 42 10 18h28z" fill="#FC6D26" />
    <path d="M10 18 6 8l12 10z" fill="#E24329" />
    <path d="M38 18l4-10-12 10z" fill="#FCA326" />
  </>),
  apple: <path d={applePath} fill="#000" />,
  microsoft: (<>
    <rect x="7" y="7" width="16" height="16" fill="#F25022" />
    <rect x="25" y="7" width="16" height="16" fill="#7FBA00" />
    <rect x="7" y="25" width="16" height="16" fill="#00A4EF" />
    <rect x="25" y="25" width="16" height="16" fill="#FFB900" />
  </>),
  facebook: (<>
    <circle cx="24" cy="24" r="20" fill="#1877F2" />
    <T x={25} y={27} size={34} fill="#fff">f</T>
  </>),
  instagram: (<>
    <defs>
      <linearGradient id="sk-ig" x1="0" y1="1" x2="1" y2="0">
        <stop offset="0" stopColor="#FEDA75" /><stop offset=".35" stopColor="#FA7E1E" />
        <stop offset=".6" stopColor="#D62976" /><stop offset=".85" stopColor="#962FBF" />
        <stop offset="1" stopColor="#4F5BD5" />
      </linearGradient>
    </defs>
    <rect x="6" y="6" width="36" height="36" rx="11" fill="url(#sk-ig)" />
    <circle cx="24" cy="24" r="9" fill="none" stroke="#fff" strokeWidth="3.4" />
    <circle cx="35" cy="13" r="2.4" fill="#fff" />
  </>),
  x: (<>
    <path d="M10 8l28 32M38 8L10 40" stroke="#000" strokeWidth="7" strokeLinecap="round" />
  </>),
  whatsapp: (<>
    <circle cx="24" cy="23" r="18" fill="#25D366" />
    <path d="M12 35 8 44l11-4z" fill="#25D366" />
    <path d="M15.5 18a11 11 0 0 0 14.5 14.5" fill="none" stroke="#fff" strokeWidth="5" strokeLinecap="round" />
    <circle cx="15.5" cy="18" r="3.6" fill="#fff" />
    <circle cx="30" cy="32.5" r="3.6" fill="#fff" />
  </>),
  telegram: (<>
    <circle cx="24" cy="24" r="20" fill="#26A5E4" />
    <path d="M38 12 11 23l9 4 3 10 5-8z" fill="#fff" />
  </>),
  youtube: (<>
    <rect x="4" y="11" width="40" height="26" rx="8" fill="#FF0000" />
    <path d="M20 17v14l12-7z" fill="#fff" />
  </>),
  spotify: (<>
    <circle cx="24" cy="24" r="20" fill="#1DB954" />
    <path d="M12 21Q24 14 36 21M14.5 27Q24 21 33.5 27M17 33Q24 28 31 33" fill="none" stroke="#000" strokeWidth="3.6" strokeLinecap="round" />
  </>),
  netflix: (<>
    <rect x="8" y="4" width="32" height="40" rx="4" fill="#141414" />
    <path d="M16 10h5v28h-5zM27 10h5v28h-5z" fill="#B00610" />
    <path d="M16 10h5l11 28h-5z" fill="#E50914" />
  </>),
  amazon: (<>
    <T x={24} y={21} size={34} fill="#131921">a</T>
    <path d="M9 33a17 10 0 0 0 28-2" fill="none" stroke="#FF9900" strokeWidth="3.6" strokeLinecap="round" />
    <path d="M36 31l5-2-3 7z" fill="#FF9900" />
  </>),
  paypal: (<>
    <T x={20} y={24} size={32} fill="#003087" italic>P</T>
    <T x={29} y={24} size={32} fill="#0079C1" italic>P</T>
  </>),
  visa: <T x={24} y={24} size={15} fill="#1A1F71" italic>VISA</T>,
  mastercard: (<>
    <circle cx="18" cy="24" r="13" fill="#EB001B" />
    <circle cx="30" cy="24" r="13" fill="#F79E1B" fillOpacity=".85" />
  </>),
  python: (<>
    <rect x="14" y="19" width="24" height="24" rx="7" fill="#FFD343" />
    <rect x="10" y="5" width="24" height="24" rx="7" fill="#3776AB" />
    <circle cx="18" cy="13" r="2.4" fill="#fff" />
    <circle cx="30" cy="35" r="2.4" fill="#3776AB" />
  </>),
  html5: (<><path d={shield} fill="#E34F26" /><T x={24} y={24} size={28} fill="#fff">5</T></>),
  css3: (<><path d={shield} fill="#1572B6" /><T x={24} y={24} size={28} fill="#fff">3</T></>),
  javascript: (<>
    <rect x="5" y="5" width="38" height="38" rx="4" fill="#F7DF1E" />
    <T x={29} y={33} size={21} fill="#000">JS</T>
  </>),
  typescript: (<>
    <rect x="5" y="5" width="38" height="38" rx="4" fill="#3178C6" />
    <T x={29} y={33} size={21} fill="#fff">TS</T>
  </>),
  java: (<>
    <path d="M18.5 5a6 6 0 0 0 0 12M29.5 5a6 6 0 0 0 0 12" fill="none" stroke="#ED8B00" strokeWidth="3" strokeLinecap="round" />
    <path d="M11 22h24l-3 16H14z" fill="#ED8B00" />
    <path d="M35 24a6 6 0 0 1 0 11" fill="none" stroke="#ED8B00" strokeWidth="3.4" />
    <path d="M9 43h28" stroke="#5382A1" strokeWidth="3.4" strokeLinecap="round" />
  </>),
  kotlin: (<>
    <path d="M8 6h32L24 24z" fill="#C811E1" />
    <path d="M8 6l16 18L8 42z" fill="#7F52FF" />
    <path d="M24 24l16 18H8z" fill="#0095D5" />
  </>),
  swift: (<>
    <path d="M6 14Q24 4 42 10 28 14 20 24q8-2 16 2-12 12-26 10 10-8 8-16-6-2-12-6z" fill="#F05138" />
    <circle cx="36" cy="13" r="2" fill="#fff" />
  </>),
  dart: (<>
    <path d="M24 5l19 19-19 19L5 24z" fill="#0175C2" />
    <path d="M24 13l11 11-11 11L13 24z" fill="#13B9FD" />
    <circle cx="24" cy="24" r="4.5" fill="#fff" />
  </>),
  flutter: (<>
    <path d="M28 5 14 24l6 6L40 5z" fill="#47C5FB" />
    <path d="M20 30l8 8 12-12h-8z" fill="#02569B" />
    <path d="M28 38l-6 6-6-6z" fill="#13B9FD" />
  </>),
  react: (<>
    <g fill="none" stroke="#61DAFB" strokeWidth="2.8">
      <ellipse cx="24" cy="24" rx="20" ry="8" />
      <ellipse cx="24" cy="24" rx="20" ry="8" transform="rotate(60 24 24)" />
      <ellipse cx="24" cy="24" rx="20" ry="8" transform="rotate(120 24 24)" />
    </g>
    <circle cx="24" cy="24" r="4" fill="#61DAFB" />
  </>),
  vue: (<>
    <path d="M4 8h10l10 18L34 8h10L24 42z" fill="#42B883" />
    <path d="M14 8h5l5 9 5-9h5L24 26z" fill="#35495E" />
  </>),
  angular: (<><path d={shield} fill="#DD0031" /><T x={24} y={24} size={27} fill="#fff">A</T></>),
  node: (<><path d={hexagon} fill="#339933" /><T x={24} y={25} size={17} fill="#fff">JS</T></>),
  php: (<>
    <ellipse cx="24" cy="24" rx="21" ry="11" fill="#777BB4" />
    <T x={24} y={24} size={16} fill="#fff" italic>php</T>
  </>),
  ruby: (<>
    <path d="M13 8h22l8 12-19 22L5 20z" fill="#CC342D" />
    <path d="M13 8l11 34L5 20z" fill="#9B1B30" />
    <path d="M5 20h38" stroke="#fff" strokeWidth="1.6" />
  </>),
  go: (<>
    <circle cx="15" cy="10" r="3.4" fill="#00ADD8" />
    <circle cx="33" cy="10" r="3.4" fill="#00ADD8" />
    <T x={24} y={26} size={24} fill="#00ADD8">GO</T>
  </>),
  rust: (<>
    <circle cx="24" cy="24" r="15" fill="none" stroke="#000" strokeWidth="6" strokeDasharray="5.5 6.3" />
    <T x={24} y={24} size={19} fill="#000">R</T>
  </>),
  cpp: (<><path d={hexagon} fill="#00599C" /><T x={24} y={25} size={16} fill="#fff">C++</T></>),
  csharp: (<><path d={hexagon} fill="#68217A" /><T x={24} y={25} size={18} fill="#fff">C#</T></>),
  docker: (<>
    <g fill="#2496ED">
      <rect x="14" y="12" width="7" height="7" rx="1.2" />
      <rect x="22" y="12" width="7" height="7" rx="1.2" />
      <rect x="14" y="20" width="7" height="7" rx="1.2" />
      <rect x="22" y="20" width="7" height="7" rx="1.2" />
      <rect x="30" y="20" width="7" height="7" rx="1.2" />
    </g>
    <path d="M5 30q1 10 13 11h16q9-1 10-11-4 3-8 0z" fill="#2496ED" />
    <circle cx="12" cy="35" r="1.8" fill="#fff" />
  </>),
  firebase: (<>
    <path d="M24 4l14 24-8 14H16L10 26z" fill="#FFA000" />
    <path d="M24 16l9 14-5 12h-9l-4-13z" fill="#FFCA28" />
    <path d="M24 27l5 8-3 7h-5l-2-8z" fill="#FFF59D" />
  </>),
  figma: (<>
    <rect x="13" y="5" width="11" height="12" rx="5.5" fill="#F24E1E" />
    <rect x="24" y="5" width="11" height="12" rx="5.5" fill="#FF7262" />
    <rect x="13" y="17" width="11" height="12" rx="5.5" fill="#A259FF" />
    <circle cx="29.5" cy="23" r="5.5" fill="#1ABCFE" />
    <rect x="13" y="29" width="11" height="13" rx="5.5" fill="#0ACF83" />
  </>),
  vscode: (<>
    <path d="M34 5 14 20l20 15v8l8-5V10z" fill="#007ACC" />
    <path d="M14 20 6 14v20l8-6z" fill="#1F9CF0" />
  </>),
  android: (<>
    <path d="M15 12 11 5M33 12l4-7" stroke="#3DDC84" strokeWidth="3.4" strokeLinecap="round" />
    <path d="M9 30a15 15 0 0 1 30 0z" fill="#3DDC84" />
    <rect x="11" y="32" width="26" height="11" rx="3" fill="#3DDC84" />
    <circle cx="18" cy="23" r="2.2" fill="#fff" />
    <circle cx="30" cy="23" r="2.2" fill="#fff" />
  </>),
  ios: (<>
    <rect x="5" y="5" width="38" height="38" rx="10" fill="#000" />
    <path d={applePath} fill="#fff" transform="translate(24 25) scale(.78) translate(-24 -25)" />
  </>),
};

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
  const glyph = variant === 'tile'
    ? <g transform="translate(24 24) scale(.72) translate(-24 -24)">{GLYPHS[brand]}</g>
    : GLYPHS[brand];
  return (
    <svg
      className={['sk-brand-icon', `sk-brand-icon--${variant}`, className].filter(Boolean).join(' ')}
      width={size} height={size} viewBox="0 0 48 48" style={style}
      role={title ? 'img' : undefined} aria-label={title} aria-hidden={title ? undefined : true}
      data-brand={brand}
    >
      {variant === 'tile' && (
        <>
          <rect x="1" y="1" width="46" height="46" rx="15" fill={meta.color} fillOpacity=".13"
            stroke={meta.color} strokeOpacity=".28" strokeWidth="1.4" />
          <circle cx="8.5" cy="40.5" r="2.1" fill="var(--sk-tertiary, #C9A227)" />
        </>
      )}
      {variant === 'mono'
        ? <g className="sk-brand-icon__mono">{glyph}</g>
        : glyph}
    </svg>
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
