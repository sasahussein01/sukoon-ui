import { createContext, useContext, type ReactNode } from 'react';
import type {
  SukoonColors,
  SukoonColorSchemeName,
  SukoonPreset,
  SukoonPresetName,
} from './presets';
import {
  sukoonGlass,
  sukoonIsland,
  sukoonMotion,
  sukoonRadius,
  sukoonSpacing,
  sukoonTypography,
} from './tokens';

export interface SukoonTheme {
  presetName: SukoonPresetName;
  preset: SukoonPreset;
  scheme: SukoonColorSchemeName;
  isDark: boolean;
  colors: SukoonColors;
  /** Mirrors I18nManager.isRTL at provider mount. */
  isRTL: boolean;
  /** Optional custom font family applied by text-bearing components. */
  fontFamily?: string;
  spacing: typeof sukoonSpacing;
  radius: typeof sukoonRadius;
  typography: typeof sukoonTypography;
  motion: typeof sukoonMotion;
  /** Glass v5 tokens (v16 parity). */
  glass: typeof sukoonGlass;
  /** Island v5 tokens (v16 parity). */
  island: typeof sukoonIsland;
}

export interface IslandOptions {
  title: string;
  message?: string;
  /** Leading glyph — an emoji-free icon node, e.g. your icon component. */
  icon?: ReactNode;
  /** Trailing node (amount, timer, avatar…). */
  trailing?: ReactNode;
  /** Extra content revealed when the island expands. */
  expandedContent?: ReactNode;
  /** Start expanded instead of as a compact pill. */
  expanded?: boolean;
  /** Auto-dismiss after ms. 0 = stay until hideIsland(). Default 3600. */
  duration?: number;
  onPress?: () => void;
}

export interface IslandState extends IslandOptions {
  id: number;
}

export type ToastVariant = 'neutral' | 'success' | 'error' | 'seed';

export interface ToastOptions {
  message: string;
  variant?: ToastVariant;
  icon?: ReactNode;
  actionLabel?: string;
  onAction?: () => void;
  /** Auto-dismiss after ms. Default 3200. */
  duration?: number;
}

export interface ToastState extends ToastOptions {
  id: number;
}

export interface SukoonContextValue {
  theme: SukoonTheme;
  island: IslandState | null;
  toast: ToastState | null;
  showIsland: (options: IslandOptions) => number;
  hideIsland: () => void;
  showToast: (options: ToastOptions) => number;
  hideToast: () => void;
}

export const SukoonContext = createContext<SukoonContextValue | null>(null);

function useSukoonContext(hook: string): SukoonContextValue {
  const ctx = useContext(SukoonContext);
  if (!ctx) {
    throw new Error(
      `${hook} must be used inside <SukoonProvider>. Wrap your app root with it.`,
    );
  }
  return ctx;
}

/** The active Sukoon theme: colors, preset, scheme, tokens. */
export function useSukoonTheme(): SukoonTheme {
  return useSukoonContext('useSukoonTheme').theme;
}

/** Imperative Sukoon Island: `const island = useIsland(); island.show({...})`. */
export function useIsland(): {
  show: (options: IslandOptions) => number;
  hide: () => void;
} {
  const ctx = useSukoonContext('useIsland');
  return { show: ctx.showIsland, hide: ctx.hideIsland };
}

/** Imperative toast: `const toast = useToast(); toast.show({ message })`. */
export function useToast(): {
  show: (options: ToastOptions) => number;
  hide: () => void;
} {
  const ctx = useSukoonContext('useToast');
  return { show: ctx.showToast, hide: ctx.hideToast };
}

/** Internal: full context for the overlay hosts. */
export function useSukoonOverlay(): SukoonContextValue {
  return useSukoonContext('useSukoonOverlay');
}
