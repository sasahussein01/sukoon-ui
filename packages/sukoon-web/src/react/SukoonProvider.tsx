import {
  createContext,
  useCallback,
  useContext,
  useMemo,
  useRef,
  useState,
  type CSSProperties,
  type ReactNode,
} from 'react';

export type SukoonPresetName =
  | 'sukoon' | 'ocean' | 'sunset' | 'violet' | 'rose'
  | 'mono' | 'aurora' | 'pearl' | 'midnight' | 'onyxOlive'
  // v14 Glass Island presets (frosted matte glass, black island).
  | 'ivoryGlass' | 'sageGlass' | 'onyxOliveGlass' | 'midnightGlass';

export type SukoonMode = 'light' | 'dark' | 'system';

export interface SukoonToast {
  id: number;
  message: string;
  tone: 'default' | 'success' | 'error';
}

interface SukoonContextValue {
  preset: SukoonPresetName;
  setPreset: (preset: SukoonPresetName) => void;
  mode: SukoonMode;
  setMode: (mode: SukoonMode) => void;
  dir: 'rtl' | 'ltr';
  toast: (message: string, tone?: SukoonToast['tone']) => void;
}

const SukoonContext = createContext<SukoonContextValue | null>(null);

export function useSukoon(): SukoonContextValue {
  const ctx = useContext(SukoonContext);
  if (!ctx) throw new Error('useSukoon must be used inside <SukoonProvider>');
  return ctx;
}

export interface SukoonProviderProps {
  children: ReactNode;
  /** Controlled preset. Omit for uncontrolled (default 'sukoon'). */
  preset?: SukoonPresetName;
  defaultPreset?: SukoonPresetName;
  onPresetChange?: (preset: SukoonPresetName) => void;
  /** 'system' follows prefers-color-scheme via the CSS. Default 'system'. */
  mode?: SukoonMode;
  defaultMode?: SukoonMode;
  onModeChange?: (mode: SukoonMode) => void;
  /** Arabic RTL is first-class: default 'rtl'. */
  dir?: 'rtl' | 'ltr';
  lang?: string;
  className?: string;
  style?: CSSProperties;
}

/**
 * Applies the preset/mode/direction to a wrapper element; every Sukoon
 * component inside reads the CSS custom properties from sukoon.css.
 * Import the stylesheet once in your app: `import '@sukoon/ui-web/css'`.
 */
export function SukoonProvider({
  children,
  preset: presetProp,
  defaultPreset = 'sukoon',
  onPresetChange,
  mode: modeProp,
  defaultMode = 'system',
  onModeChange,
  dir = 'rtl',
  lang = 'ar',
  className,
  style,
}: SukoonProviderProps) {
  const [presetState, setPresetState] = useState(defaultPreset);
  const [modeState, setModeState] = useState(defaultMode);
  const [toasts, setToasts] = useState<SukoonToast[]>([]);
  const nextId = useRef(1);

  const preset = presetProp ?? presetState;
  const mode = modeProp ?? modeState;

  const setPreset = useCallback(
    (next: SukoonPresetName) => {
      setPresetState(next);
      onPresetChange?.(next);
    },
    [onPresetChange],
  );
  const setMode = useCallback(
    (next: SukoonMode) => {
      setModeState(next);
      onModeChange?.(next);
    },
    [onModeChange],
  );
  const toast = useCallback((message: string, tone: SukoonToast['tone'] = 'default') => {
    const id = nextId.current++;
    setToasts((prev) => [...prev.slice(-2), { id, message, tone }]);
    window.setTimeout(() => {
      setToasts((prev) => prev.filter((t) => t.id !== id));
    }, 3600);
  }, []);

  const value = useMemo<SukoonContextValue>(
    () => ({ preset, setPreset, mode, setMode, dir, toast }),
    [preset, setPreset, mode, setMode, dir, toast],
  );

  const modeClass = mode === 'dark' ? 'dark' : mode === 'light' ? 'light' : '';

  return (
    <SukoonContext.Provider value={value}>
      <div
        className={['sk-root', modeClass, className].filter(Boolean).join(' ')}
        data-sukoon-preset={preset}
        data-preset={preset}
        data-sukoon-mode={mode === 'system' ? undefined : mode}
        data-theme={mode === 'system' ? undefined : mode}
        dir={dir}
        lang={lang}
        style={style}
      >
        {children}
        <div className="sk-toast-stack" aria-live="polite">
          {toasts.map((t) => (
            <div
              key={t.id}
              className={`sk-toast${t.tone !== 'default' ? ` sk-toast--${t.tone}` : ''}`}
              role="status"
            >
              {t.message}
            </div>
          ))}
        </div>
      </div>
    </SukoonContext.Provider>
  );
}
