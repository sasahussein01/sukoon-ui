/**
 * Sukoon Premium Emoji (web) — Telegram-style emoji picker over the
 * bundled Fluent Emoji 3D subset (MIT, © Microsoft Corporation; see
 * assets/emoji/LICENSE-FluentEmoji.txt). Serve the PNG files from
 * `assets/emoji/` (copy them to your public dir / CDN) and pass their
 * base URL as `assetBaseUrl`. Arabic + English search, category row,
 * recents — mirroring the Flutter SukoonEmojiPicker.
 */
import { useMemo, useState, type CSSProperties } from 'react';
import { SUKOON_EMOJI, type SukoonEmojiData } from './emoji-data';

export type { SukoonEmojiData };

export const SUKOON_EMOJI_CATEGORIES: { id: string; arabic: string; english: string }[] = [
  { id: 'smileys', arabic: 'الوجوه والمشاعر', english: 'Smileys & emotion' },
  { id: 'people', arabic: 'الأشخاص والأيدي', english: 'People & body' },
  { id: 'animals', arabic: 'الحيوانات والطبيعة', english: 'Animals & nature' },
  { id: 'food', arabic: 'الطعام والشراب', english: 'Food & drink' },
  { id: 'travel', arabic: 'السفر والأماكن', english: 'Travel & places' },
  { id: 'activities', arabic: 'الأنشطة', english: 'Activities' },
  { id: 'objects', arabic: 'الأشياء', english: 'Objects' },
  { id: 'symbols', arabic: 'الرموز', english: 'Symbols' },
  { id: 'flags', arabic: 'الأعلام', english: 'Flags' },
];

/** Arabic-aware search normalization (diacritics, ة/ه, ى/ي, hamza). */
export function normalizeEmojiQuery(input: string): string {
  return input
    .toLowerCase()
    .replace(/[ً-ْٰـ]/g, '')
    .replace(/[آأإ]/g, 'ا')
    .replace(/ة/g, 'ه')
    .replace(/ى/g, 'ي')
    .replace(/ؤ/g, 'و')
    .replace(/ئ/g, 'ي')
    .trim();
}

/** Search the bundled subset by Arabic/English name or keyword. */
export function searchSukoonEmoji(query: string): SukoonEmojiData[] {
  const q = normalizeEmojiQuery(query);
  if (!q) return SUKOON_EMOJI;
  const exact: SukoonEmojiData[] = [];
  const prefix: SukoonEmojiData[] = [];
  const contains: SukoonEmojiData[] = [];
  for (const e of SUKOON_EMOJI) {
    const nameFields = [normalizeEmojiQuery(e.arabicName), e.name.toLowerCase(), e.slug.replace(/_/g, ' ')];
    const fields = [...nameFields, ...e.keywords];
    if (e.unicode === query.trim() || nameFields.some((f) => f === q)) exact.push(e);
    else if (fields.some((f) => f.startsWith(q))) prefix.push(e);
    else if (fields.some((f) => f.includes(q))) contains.push(e);
  }
  return [...exact, ...prefix, ...contains];
}

export interface EmojiImageProps {
  emoji: SukoonEmojiData;
  /** Base URL the bundled PNGs are served from (trailing slash ok). */
  assetBaseUrl: string;
  size?: number;
}

export function EmojiImage({ emoji, assetBaseUrl, size = 32 }: EmojiImageProps) {
  const base = assetBaseUrl.endsWith('/') ? assetBaseUrl : `${assetBaseUrl}/`;
  return (
    <img
      src={`${base}${emoji.file}`}
      alt={emoji.arabicName}
      title={`${emoji.arabicName} · ${emoji.name}`}
      width={size}
      height={size}
      loading="lazy"
      draggable={false}
      style={{ display: 'block' }}
    />
  );
}

export interface EmojiPickerProps {
  /** Base URL the bundled PNGs are served from, e.g. `/emoji/`. */
  assetBaseUrl: string;
  onPick: (emoji: SukoonEmojiData) => void;
  /** Arabic UI (default) or English. */
  arabic?: boolean;
  columns?: number;
  style?: CSSProperties;
  className?: string;
}

const gold = 'var(--sk-gold, #e4b96e)';

export function EmojiPicker({
  assetBaseUrl,
  onPick,
  arabic = true,
  columns = 8,
  style,
  className,
}: EmojiPickerProps) {
  const [query, setQuery] = useState('');
  const [category, setCategory] = useState('smileys');
  const [recent, setRecent] = useState<SukoonEmojiData[]>([]);

  const items = useMemo(() => {
    if (query.trim()) return searchSukoonEmoji(query);
    return SUKOON_EMOJI.filter((e) => e.category === category);
  }, [query, category]);

  const pick = (emoji: SukoonEmojiData) => {
    setRecent((prev) => [emoji, ...prev.filter((e) => e.slug !== emoji.slug)].slice(0, 24));
    onPick(emoji);
  };

  const cell = (emoji: SukoonEmojiData) => (
    <button
      key={emoji.slug}
      type="button"
      aria-label={emoji.arabicName}
      onClick={() => pick(emoji)}
      style={{
        border: 'none',
        background: 'transparent',
        borderRadius: 12,
        padding: 4,
        cursor: 'pointer',
        display: 'grid',
        placeItems: 'center',
      }}
    >
      <EmojiImage emoji={emoji} assetBaseUrl={assetBaseUrl} size={34} />
    </button>
  );

  return (
    <div
      className={className}
      dir={arabic ? 'rtl' : 'ltr'}
      style={{
        background: 'var(--sk-surface, #16201b)',
        color: 'var(--sk-on-surface, #edf3ee)',
        borderRadius: 'var(--sk-radius-xl, 36px)',
        padding: 16,
        fontFamily: 'var(--sk-font-family, system-ui, sans-serif)',
        ...style,
      }}
    >
      <input
        value={query}
        onChange={(e) => setQuery(e.target.value)}
        placeholder={arabic ? 'ابحث عن إيموجي… نار، قلب، ضحك' : 'Search emoji… fire, heart, laugh'}
        aria-label={arabic ? 'بحث الإيموجي' : 'Search emoji'}
        style={{
          width: '100%',
          boxSizing: 'border-box',
          border: 'none',
          outline: 'none',
          borderRadius: 999,
          padding: '10px 16px',
          background: 'var(--sk-surface-container-highest, rgba(255,255,255,0.08))',
          color: 'inherit',
          font: 'inherit',
        }}
      />
      {!query.trim() && (
        <div style={{ display: 'flex', gap: 4, overflowX: 'auto', padding: '10px 0 4px' }}>
          {SUKOON_EMOJI_CATEGORIES.map((c) => {
            const rep = SUKOON_EMOJI.find((e) => e.category === c.id);
            const active = category === c.id;
            return (
              <button
                key={c.id}
                type="button"
                aria-label={arabic ? c.arabic : c.english}
                aria-pressed={active}
                onClick={() => setCategory(c.id)}
                style={{
                  border: `1px solid ${active ? gold : 'transparent'}`,
                  background: active ? 'rgba(228,185,110,0.22)' : 'transparent',
                  borderRadius: 14,
                  padding: 6,
                  cursor: 'pointer',
                  flex: '0 0 auto',
                }}
              >
                {rep && <EmojiImage emoji={rep} assetBaseUrl={assetBaseUrl} size={24} />}
              </button>
            );
          })}
        </div>
      )}
      {!query.trim() && category === 'smileys' && recent.length > 0 && (
        <>
          <div style={{ fontSize: 12.5, fontWeight: 700, opacity: 0.75, padding: '8px 4px 2px' }}>
            {arabic ? 'الأخيرة' : 'Recent'}
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: `repeat(${columns}, 1fr)` }}>
            {recent.map(cell)}
          </div>
        </>
      )}
      <div
        style={{
          display: 'grid',
          gridTemplateColumns: `repeat(${columns}, 1fr)`,
          maxHeight: 320,
          overflowY: 'auto',
          paddingTop: 6,
        }}
      >
        {items.map(cell)}
      </div>
      {items.length === 0 && (
        <div style={{ textAlign: 'center', opacity: 0.7, padding: 24 }}>
          {arabic ? 'لا نتائج' : 'No results'}
        </div>
      )}
    </div>
  );
}
