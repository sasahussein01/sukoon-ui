import { useMemo, useState, type CSSProperties } from 'react';

/**
 * Sukoon Fonts for the web — registry + picker mirroring the Flutter
 * `SukoonFonts` / `SukoonFontPicker`. Import the faces once:
 * `import '@sukoon/ui-web/fonts.css'`, then apply a choice with
 * `document.documentElement.style.setProperty('--sk-font-family', …)`
 * or the `cssVar` of the picked font.
 *
 * Apple SF Pro / SF Arabic are proprietary and are NEVER bundled; the
 * `iphone-like` entry only names the Apple system font (provided legally
 * by Apple devices) and falls back to open Inter + IBM Plex Sans Arabic.
 */

export type SukoonFontCategory = 'arabic' | 'latin' | 'display' | 'mono';

export interface SukoonFontInfo {
  id: string;
  /** CSS font-family name declared in fonts.css. */
  family: string;
  displayName: string;
  arabicName: string;
  category: SukoonFontCategory;
  supportsArabic: boolean;
  weights: number[];
  license: string;
  /** CSS variable holding the full stack, e.g. `var(--sk-font-cairo)`. */
  cssVar: string;
}

const OFL = 'SIL OFL 1.1';

export const SUKOON_FONTS: SukoonFontInfo[] = [
  { id: 'ibm-plex-sans-arabic', family: 'IBM Plex Sans Arabic', displayName: 'IBM Plex Sans Arabic', arabicName: 'آي بي إم بلكس عربي', category: 'arabic', supportsArabic: true, weights: [300, 400, 500, 600, 700], license: OFL, cssVar: 'var(--sk-font-ibm-plex-sans-arabic)' },
  { id: 'cairo', family: 'Cairo', displayName: 'Cairo', arabicName: 'القاهرة', category: 'arabic', supportsArabic: true, weights: [300, 400, 500, 600, 700, 800], license: OFL, cssVar: 'var(--sk-font-cairo)' },
  { id: 'tajawal', family: 'Tajawal', displayName: 'Tajawal', arabicName: 'تجوال', category: 'arabic', supportsArabic: true, weights: [400, 500, 700], license: OFL, cssVar: 'var(--sk-font-tajawal)' },
  { id: 'almarai', family: 'Almarai', displayName: 'Almarai', arabicName: 'المراعي', category: 'arabic', supportsArabic: true, weights: [400, 700], license: OFL, cssVar: 'var(--sk-font-almarai)' },
  { id: 'rubik', family: 'Rubik', displayName: 'Rubik', arabicName: 'روبيك', category: 'arabic', supportsArabic: true, weights: [400, 500, 600, 700], license: OFL, cssVar: 'var(--sk-font-rubik)' },
  { id: 'readex-pro', family: 'Readex Pro', displayName: 'Readex Pro', arabicName: 'ريدكس برو', category: 'arabic', supportsArabic: true, weights: [300, 400, 500, 600, 700], license: OFL, cssVar: 'var(--sk-font-readex-pro)' },
  { id: 'el-messiri', family: 'El Messiri', displayName: 'El Messiri', arabicName: 'المسيري', category: 'display', supportsArabic: true, weights: [400, 500, 600, 700], license: OFL, cssVar: 'var(--sk-font-el-messiri)' },
  { id: 'changa', family: 'Changa', displayName: 'Changa', arabicName: 'تشانغا', category: 'display', supportsArabic: true, weights: [300, 400, 500, 600, 700], license: OFL, cssVar: 'var(--sk-font-changa)' },
  { id: 'lemonada', family: 'Lemonada', displayName: 'Lemonada', arabicName: 'ليمونادة', category: 'display', supportsArabic: true, weights: [300, 400, 500, 600, 700], license: OFL, cssVar: 'var(--sk-font-lemonada)' },
  { id: 'amiri', family: 'Amiri', displayName: 'Amiri', arabicName: 'أميري', category: 'display', supportsArabic: true, weights: [400, 700], license: OFL, cssVar: 'var(--sk-font-amiri)' },
  { id: 'aref-ruqaa', family: 'Aref Ruqaa', displayName: 'Aref Ruqaa', arabicName: 'عارف رقعة', category: 'display', supportsArabic: true, weights: [400, 700], license: OFL, cssVar: 'var(--sk-font-aref-ruqaa)' },
  { id: 'inter', family: 'Inter', displayName: 'Inter', arabicName: 'إنتر', category: 'latin', supportsArabic: false, weights: [400, 500, 600, 700, 800], license: OFL, cssVar: 'var(--sk-font-inter)' },
  { id: 'manrope', family: 'Manrope', displayName: 'Manrope', arabicName: 'مانروب', category: 'latin', supportsArabic: false, weights: [400, 500, 600, 700, 800], license: OFL, cssVar: 'var(--sk-font-manrope)' },
  { id: 'plus-jakarta-sans', family: 'Plus Jakarta Sans', displayName: 'Plus Jakarta Sans', arabicName: 'بلس جاكرتا', category: 'latin', supportsArabic: false, weights: [400, 500, 600, 700, 800], license: OFL, cssVar: 'var(--sk-font-plus-jakarta-sans)' },
  { id: 'space-grotesk', family: 'Space Grotesk', displayName: 'Space Grotesk', arabicName: 'سبيس غروتسك', category: 'latin', supportsArabic: false, weights: [300, 400, 500, 600, 700], license: OFL, cssVar: 'var(--sk-font-space-grotesk)' },
  { id: 'poppins', family: 'Poppins', displayName: 'Poppins', arabicName: 'بوبينز', category: 'latin', supportsArabic: false, weights: [400, 500, 700], license: OFL, cssVar: 'var(--sk-font-poppins)' },
  { id: 'montserrat', family: 'Montserrat', displayName: 'Montserrat', arabicName: 'مونتسرات', category: 'latin', supportsArabic: false, weights: [400, 500, 600, 700, 800], license: OFL, cssVar: 'var(--sk-font-montserrat)' },
  { id: 'playfair-display', family: 'Playfair Display', displayName: 'Playfair Display', arabicName: 'بلايفير', category: 'display', supportsArabic: false, weights: [400, 500, 600, 700, 800], license: OFL, cssVar: 'var(--sk-font-playfair-display)' },
  { id: 'jetbrains-mono', family: 'JetBrains Mono', displayName: 'JetBrains Mono', arabicName: 'جيت برينز مونو', category: 'mono', supportsArabic: false, weights: [400, 500, 600, 700], license: OFL, cssVar: 'var(--sk-font-jetbrains-mono)' },
  { id: 'fira-code', family: 'Fira Code', displayName: 'Fira Code', arabicName: 'فيرا كود', category: 'mono', supportsArabic: false, weights: [300, 400, 500, 600, 700], license: OFL, cssVar: 'var(--sk-font-fira-code)' },
];

/** Id of the special «آيفون (نظامي/مشابه)» entry (not a bundled family). */
export const SUKOON_IPHONE_FONT_ID = 'iphone-like';

/**
 * iPhone stack: real Apple system font on Apple devices (named, never
 * bundled — SF is proprietary), open Inter + IBM Plex Sans Arabic else.
 */
export const SUKOON_IPHONE_FONT_STACK =
  "-apple-system, BlinkMacSystemFont, 'SF Pro Text', 'SF Arabic', " +
  "'IBM Plex Sans Arabic', 'Readex Pro', Inter, system-ui, 'Segoe UI', sans-serif";

export const SUKOON_FONT_PAIRINGS = [
  { id: 'luxury', nameAr: 'فاخر هادئ', nameEn: 'Luxury', displayFontId: 'el-messiri', bodyFontId: 'tajawal' },
  { id: 'editorial', nameAr: 'تحريري', nameEn: 'Editorial', displayFontId: 'playfair-display', bodyFontId: 'ibm-plex-sans-arabic' },
  { id: 'tech', nameAr: 'تقني', nameEn: 'Tech', displayFontId: 'space-grotesk', bodyFontId: 'readex-pro' },
  { id: 'soft', nameAr: 'ناعم ودود', nameEn: 'Soft', displayFontId: 'lemonada', bodyFontId: 'rubik' },
  { id: 'royal', nameAr: 'ملكي تراثي', nameEn: 'Royal', displayFontId: 'aref-ruqaa', bodyFontId: 'amiri' },
  { id: SUKOON_IPHONE_FONT_ID, nameAr: 'آيفون (نظامي/مشابه)', nameEn: 'iPhone (system / alike)', displayFontId: 'inter', bodyFontId: 'ibm-plex-sans-arabic' },
] as const;

const CATEGORY_LABELS: Record<SukoonFontCategory, string> = {
  arabic: 'عربي',
  latin: 'لاتيني',
  display: 'عرض',
  mono: 'أحادي',
};

export interface SukoonFontPickerProps {
  /** Selected font id, or `iphone-like`. */
  selectedId: string;
  onChange: (id: string) => void;
  showIphoneEntry?: boolean;
  maxHeight?: number;
  className?: string;
  style?: CSSProperties;
}

/** Search + category chips + live «سكون هادئ ١٢٣» / “Sukoon 123” previews. */
export function SukoonFontPicker({
  selectedId,
  onChange,
  showIphoneEntry = true,
  maxHeight = 520,
  className,
  style,
}: SukoonFontPickerProps) {
  const [query, setQuery] = useState('');
  const [category, setCategory] = useState<SukoonFontCategory | null>(null);

  const fonts = useMemo(() => {
    const q = query.trim().toLowerCase();
    return SUKOON_FONTS.filter((f) => {
      if (category && f.category !== category) return false;
      if (!q) return true;
      return (
        f.id.includes(q) ||
        f.displayName.toLowerCase().includes(q) ||
        f.arabicName.includes(query.trim())
      );
    });
  }, [query, category]);

  const showIphone =
    showIphoneEntry &&
    category === null &&
    (query.trim() === '' ||
      'iphone'.includes(query.trim().toLowerCase()) ||
      'آيفون'.includes(query.trim()) ||
      'نظامي'.includes(query.trim()));

  return (
    <div className={['sk-font-picker', className].filter(Boolean).join(' ')} style={style}>
      <input
        className="sk-input"
        type="search"
        value={query}
        onChange={(e) => setQuery(e.target.value)}
        placeholder="ابحث عن خط… Cairo / القاهرة"
        aria-label="ابحث عن خط"
      />
      <div className="sk-font-picker__chips" role="group" aria-label="تصنيف الخط">
        <button
          type="button"
          className={category === null ? 'sk-chip sk-chip--selected' : 'sk-chip'}
          aria-pressed={category === null}
          onClick={() => setCategory(null)}
        >
          الكل
        </button>
        {(Object.keys(CATEGORY_LABELS) as SukoonFontCategory[]).map((c) => (
          <button
            key={c}
            type="button"
            className={category === c ? 'sk-chip sk-chip--selected' : 'sk-chip'}
            aria-pressed={category === c}
            onClick={() => setCategory(c)}
          >
            {CATEGORY_LABELS[c]}
          </button>
        ))}
      </div>
      <div className="sk-font-picker__list" style={{ maxHeight }}>
        {showIphone && (
          <button
            type="button"
            className="sk-font-card"
            aria-pressed={selectedId === SUKOON_IPHONE_FONT_ID}
            onClick={() => onChange(SUKOON_IPHONE_FONT_ID)}
          >
            <span className="sk-font-card__title">
              <span className="sk-font-card__seed" />
              آيفون (نظامي/مشابه) · iPhone (system / alike)
            </span>
            <span className="sk-font-card__meta">
              على أجهزة آبل: خط النظام الحقيقي. غيرها: إنتر + بلكس عربي. لا يُضمَّن SF أبدًا.
            </span>
            <span
              className="sk-font-card__sample-ar sk-font-iphone"
              style={{ display: 'block', fontFamily: SUKOON_IPHONE_FONT_STACK }}
            >
              سكون هادئ ١٢٣
            </span>
            <span
              className="sk-font-card__sample-en"
              style={{ display: 'block', fontFamily: SUKOON_IPHONE_FONT_STACK }}
            >
              Sukoon 123
            </span>
          </button>
        )}
        {fonts.map((font) => (
          <button
            key={font.id}
            type="button"
            className="sk-font-card"
            aria-pressed={selectedId === font.id}
            onClick={() => onChange(font.id)}
          >
            <span className="sk-font-card__title">
              <span className="sk-font-card__seed" />
              {font.arabicName} · {font.displayName}
            </span>
            <span className="sk-font-card__meta">
              {CATEGORY_LABELS[font.category]} · {font.license} · أوزان {font.weights.join('، ')}
            </span>
            <span
              className="sk-font-card__sample-ar"
              style={{ display: 'block', fontFamily: font.cssVar }}
            >
              سكون هادئ ١٢٣
            </span>
            <span
              className="sk-font-card__sample-en"
              style={{ display: 'block', fontFamily: font.cssVar }}
            >
              Sukoon 123
            </span>
          </button>
        ))}
        {fonts.length === 0 && !showIphone && (
          <p className="sk-font-card__meta">لا خطوط مطابقة — جرّب اسمًا آخر</p>
        )}
      </div>
    </div>
  );
}
